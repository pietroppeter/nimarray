## port-part-of: numpy/random/src/mt19937/mt19937.c
## Random numbers, the same as NumPy's: a generator that, given a seed, draws the numbers
## NumPy's `np.random.RandomState` draws with that seed. It is the generator scikit-learn's
## code and tests are written with (`random_state=0`), so a port of them can be checked
## number by number.
##
## Also ports parts of numpy/random/src/mt19937/mt19937.h (a word, a float),
## numpy/random/src/distributions/distributions.c (integers under a mask),
## numpy/random/src/legacy/legacy-distributions.c (the normal draw) and
## numpy/random/mtrand.pyx (`shuffle`, `choice`). NumPy is BSD-3-Clause and the Mersenne
## Twister is Makoto Matsumoto and Takuji Nishimura's: see NOTICE at the root.
##
## A generator is made with a seed, `randomState(42)`, and every draw is a call on it:
## `rng.randn(2, 3)`. There is no generator hidden in the module: two parts of a program
## never share one by accident. The names are NumPy's, in camelCase (`random_sample` is
## `randomSample`); a draw without a size gives one number, a float or an int.
##
## What is the same as NumPy, and how it is checked (`reference/values/random_*`):
## - the stream of 32-bit words, and what is made from it with arithmetic that every machine
##   rounds the same way, is the same to the bit: `randomSample`, `rand`, `uniform`,
##   `randint`, `permutation`, `shuffle`, `choice`;
## - `standardNormal`, `randn`, `normal` and `exponential` go through a logarithm, which
##   the maths library of each target rounds in its own way: the same draws, and numbers
##   within 4 units in the last place of NumPy's, 2 for `exponential` (decisions 0009 and
##   0041). Compiled to C on the machine the values were stored on, they are the same bits.
##
## The numbers are made here, in plain Nim, and handed to the backend whole: a backend needs
## nothing new to hold random numbers.
import std/math
import dtypes, values, backend, defaults
import compat/failing
include compat/canfail

const
  stateLen = 624          # the words of the state
  middle = 397
  upperMask = 0x80000000'u32
  lowerMask = 0x7fffffff'u32
  matrixA = 0x9908b0df'u32

type
  RandomState* = ref object
    ## A generator of random numbers: NumPy's `RandomState`, the Mersenne Twister MT19937
    ## with NumPy's legacy ways of making floats, integers and normal numbers from it. It is
    ## a reference: `let other = rng` is the same generator, and a procedure that is given
    ## one draws from it.
    key: seq[uint32]      # the state: 624 words
    pos: int              # the next word to hand out; 624 when the state must be remade
    hasGauss: bool        # a normal draw makes two numbers: the second waits here
    gauss: float

  Pieces = object
    ## A word handed out a piece at a time (16, 8 or 1 bits), for the small dtypes.
    buf: uint32
    left: int

# ---- The generator

proc seedWord(rng: RandomState; seed: uint32) =
  # mt19937_seed: Knuth's generator fills the state from one word
  var s = seed
  var k = 0
  while k < stateLen:
    rng.key[k] = s
    s = 1812433253'u32 * (s xor (s shr 30)) + uint32(k + 1)
    k = k + 1
  rng.pos = stateLen
  rng.hasGauss = false
  rng.gauss = 0.0

proc seedWords(rng: RandomState; words: seq[uint32]) =
  # mt19937_init_by_array: the state from several words
  rng.key[0] = 19650218'u32
  var k = 1
  while k < stateLen:
    rng.key[k] = 1812433253'u32 * (rng.key[k - 1] xor (rng.key[k - 1] shr 30)) + uint32(k)
    k = k + 1
  var i = 1
  var j = 0
  var left = stateLen
  if words.len > left: left = words.len
  while left > 0:
    rng.key[i] = (rng.key[i] xor ((rng.key[i - 1] xor (rng.key[i - 1] shr 30)) * 1664525'u32)) +
                 words[j] + uint32(j)
    i = i + 1
    j = j + 1
    if i >= stateLen:
      rng.key[0] = rng.key[stateLen - 1]
      i = 1
    if j >= words.len: j = 0
    left = left - 1
  left = stateLen - 1
  while left > 0:
    rng.key[i] = (rng.key[i] xor ((rng.key[i - 1] xor (rng.key[i - 1] shr 30)) * 1566083941'u32)) -
                 uint32(i)
    i = i + 1
    if i >= stateLen:
      rng.key[0] = rng.key[stateLen - 1]
      i = 1
    left = left - 1
  rng.key[0] = 0x80000000'u32
  rng.pos = stateLen
  rng.hasGauss = false
  rng.gauss = 0.0

proc twist(u, v, far: uint32): uint32 =
  let y = (u and upperMask) or (v and lowerMask)
  result = far xor (y shr 1)
  if (y and 1'u32) != 0'u32: result = result xor matrixA

proc remake(rng: RandomState) =
  # mt19937_gen: every word of the state from the one after it and the one 397 further on
  var i = 0
  while i < stateLen - middle:
    rng.key[i] = twist(rng.key[i], rng.key[i + 1], rng.key[i + middle])
    i = i + 1
  while i < stateLen - 1:
    rng.key[i] = twist(rng.key[i], rng.key[i + 1], rng.key[i + middle - stateLen])
    i = i + 1
  rng.key[stateLen - 1] = twist(rng.key[stateLen - 1], rng.key[0], rng.key[middle - 1])
  rng.pos = 0

proc next32(rng: RandomState): uint32 =
  # mt19937_next: the next word of the state, tempered
  if rng.pos == stateLen: remake(rng)
  var y = rng.key[rng.pos]
  rng.pos = rng.pos + 1
  y = y xor (y shr 11)
  y = y xor ((y shl 7) and 0x9d2c5680'u32)
  y = y xor ((y shl 15) and 0xefc60000'u32)
  y = y xor (y shr 18)
  result = y

proc next64(rng: RandomState): uint64 =
  # mt19937_next64: two words, the first is the high half
  let high = uint64(next32(rng))
  let low = uint64(next32(rng))
  result = (high shl 32) or low

proc nextFloat(rng: RandomState): float =
  # mt19937_next_double: 27 bits of one word and 26 of the next make the 53 bits of a float
  # in [0, 1)
  let a = next32(rng) shr 5
  let b = next32(rng) shr 6
  result = (float(a) * 67108864.0 + float(b)) / 9007199254740992.0

proc below32(rng: RandomState; span: uint32): uint32 =
  # A whole number from 0 to `span`, both included: words are cut to the bits `span` needs
  # (a mask) and thrown away until one is not above it. With a span of 0 nothing is drawn.
  if span == 0'u32: return 0'u32
  var mask = span
  mask = mask or (mask shr 1)
  mask = mask or (mask shr 2)
  mask = mask or (mask shr 4)
  mask = mask or (mask shr 8)
  mask = mask or (mask shr 16)
  result = next32(rng) and mask
  while result > span: result = next32(rng) and mask

proc below64(rng: RandomState; span: uint64): uint64 =
  # The same for a span that may need more than 32 bits: then two words are drawn at a time.
  if span <= 0xFFFFFFFF'u64: return uint64(below32(rng, uint32(span)))
  var mask = span
  mask = mask or (mask shr 1)
  mask = mask or (mask shr 2)
  mask = mask or (mask shr 4)
  mask = mask or (mask shr 8)
  mask = mask or (mask shr 16)
  mask = mask or (mask shr 32)
  result = next64(rng) and mask
  while result > span: result = next64(rng) and mask

proc belowInt(rng: RandomState; span: int): int =
  # random_interval, for a shuffle: a place from 0 to `span`
  result = int(below64(rng, uint64(span)))

proc piece(rng: RandomState; p: var Pieces; bits: int): uint32 =
  # buffered_uint16, buffered_uint8, buffered_bounded_bool: a word is handed out `bits` at a
  # time, from its low end, and a new one is drawn when it is used up
  if p.left == 0:
    p.buf = next32(rng)
    p.left = 32 div bits - 1
  else:
    p.buf = p.buf shr bits
    p.left = p.left - 1
  result = p.buf and ((1'u32 shl bits) - 1'u32)

proc belowPiece(rng: RandomState; p: var Pieces; bits: int; span: uint32): uint32 =
  # A whole number from 0 to `span`, from pieces of `bits` bits. One bit is never thrown away.
  if span == 0'u32: return 0'u32
  if bits == 1: return piece(rng, p, 1)
  var mask = span
  mask = mask or (mask shr 1)
  mask = mask or (mask shr 2)
  mask = mask or (mask shr 4)
  mask = mask or (mask shr 8)
  result = piece(rng, p, bits) and mask
  while result > span: result = piece(rng, p, bits) and mask

proc nextGauss(rng: RandomState): float =
  # legacy_gauss: the polar method. A point is drawn in the square until it falls inside the
  # circle; it gives two normal numbers, and the second is kept for the next call.
  if rng.hasGauss:
    result = rng.gauss
    rng.hasGauss = false
    rng.gauss = 0.0
  else:
    var x1 = 0.0
    var x2 = 0.0
    var r2 = 0.0
    while true:
      x1 = 2.0 * nextFloat(rng) - 1.0
      x2 = 2.0 * nextFloat(rng) - 1.0
      r2 = x1 * x1 + x2 * x2
      if r2 < 1.0 and r2 != 0.0: break
    let f = sqrt(-2.0 * ln(r2) / r2)
    rng.gauss = f * x1
    rng.hasGauss = true
    result = f * x2

proc emptyState(): RandomState =
  result = RandomState(key: newSeq[uint32](stateLen), pos: stateLen, hasGauss: false, gauss: 0.0)

proc seed*(rng: RandomState; seed: int) {.canFail.} =
  ## Starts the generator again from a seed, a whole number from 0 to 4294967295 (32 bits):
  ## NumPy's `RandomState.seed`. The numbers that follow are those of a new
  ## `randomState(seed)`.
  ##
  ## ```nim
  ## let rng = randomState(7)
  ## let first = rng.randint(0, 100, 3)
  ## rng.seed(7)
  ## echo first, " ", rng.randint(0, 100, 3)
  ## ```
  ## ```text
  ## [47, 68, 25] [47, 68, 25]
  ## ```
  if seed < 0 or int64(seed) > 4294967295'i64: fail("a seed is between 0 and 4294967295, not " & $seed)
  seedWord(rng, uint32(seed))

proc randomState*(seed: int): RandomState {.canFail.} =
  ## A generator of random numbers that draws what NumPy's `np.random.RandomState(seed)`
  ## draws. The seed is a whole number from 0 to 4294967295 (32 bits), or several of them
  ## in a seq; a `uint32` is taken too, for a seed above what an `int` holds in a browser.
  ## A generator always has a seed: the same program draws the same numbers every time.
  ##
  ## ```nim
  ## let rng = randomState(42)
  ## echo rng.randomSample(3)
  ## echo rng.randint(0, 10, 5)
  ## ```
  ## ```text
  ## [0.3745401188473625, 0.9507143064099162, 0.7319939418114051]
  ## [4, 6, 9, 2, 6]
  ## ```
  result = emptyState()
  seed(result, seed)

proc randomState*(seed: uint32): RandomState =
  result = emptyState()
  seedWord(result, seed)

proc randomState*(seed: openArray[int]): RandomState {.canFail.} =
  if seed.len == 0: fail("a seed of several numbers has at least one")
  var words: seq[uint32] = @[]
  for s in seed:
    if s < 0 or int64(s) > 4294967295'i64: fail("a seed is between 0 and 4294967295, not " & $s)
    words.add uint32(s)
  result = emptyState()
  seedWords(result, words)

# ---- Floats

proc count(shape: openArray[int]): int {.canFail.} =
  result = 1
  for n in shape:
    if n < 0: fail("a size has no negative length: " & shapeText(@shape))
    result = result * n

proc randomSample*(rng: RandomState): float =
  ## Floats spread evenly from 0 up to 1, which is left out: NumPy's `random_sample`. Without
  ## a size, one float; with a size (a seq, or one length), a float64 array of that shape.
  ## Each float takes two words of the generator: 53 random bits. The same bits as NumPy.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.randomSample()
  ## echo rng.randomSample([2, 2])
  ## ```
  ## ```text
  ## 0.5488135039273248
  ## [[0.7151893663724195, 0.6027633760716439], [0.5448831829968969, 0.4236547993389047]]
  ## ```
  result = nextFloat(rng)

proc randomSample*(rng: RandomState; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  let n = count(size)
  var v = emptyValues(dtFloat64, @size)
  var k = 0
  while k < n:
    v.f.add nextFloat(rng)
    k = k + 1
  settled(v, backend)
  result = asarray(v, backend)

proc randomSample*(rng: RandomState; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = randomSample(rng, @[size], backend)

proc rand*(rng: RandomState): float =
  ## `randomSample` with the lengths written one after the other: NumPy's `rand`. Without
  ## a length, one float.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.rand(2, 2)
  ## ```
  ## ```text
  ## [[0.5488135039273248, 0.7151893663724195], [0.6027633760716439, 0.5448831829968969]]
  ## ```
  result = nextFloat(rng)

proc rand*(rng: RandomState; n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = randomSample(rng, @[n], backend)

proc rand*(rng: RandomState; rows, columns: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = randomSample(rng, @[rows, columns], backend)

proc rand*(rng: RandomState; shape: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = randomSample(rng, shape, backend)

proc uniform*(rng: RandomState; low: float = 0.0; high: float = 1.0): float {.canFail.} =
  ## Floats spread evenly from `low` up to `high`: NumPy's `uniform`. Each is
  ## `low + (high - low) * x`, with `x` a float of `randomSample`. The same bits as NumPy.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.uniform(-1.0, 1.0)
  ## echo rng.uniform(10.0, 20.0, 3)
  ## ```
  ## ```text
  ## 0.0976270078546495
  ## [17.151893663724195, 16.02763376071644, 15.448831829968968]
  ## ```
  let range = high - low
  if range != range or range - range != 0.0: fail("uniform from " & $low & " to " & $high & ": the range is not finite")
  result = low + range * nextFloat(rng)

proc uniform*(rng: RandomState; low, high: float; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  let range = high - low
  if range != range or range - range != 0.0: fail("uniform from " & $low & " to " & $high & ": the range is not finite")
  let n = count(size)
  var v = emptyValues(dtFloat64, @size)
  var k = 0
  while k < n:
    v.f.add low + range * nextFloat(rng)
    k = k + 1
  settled(v, backend)
  result = asarray(v, backend)

proc uniform*(rng: RandomState; low, high: float; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = uniform(rng, low, high, @[size], backend)

# ---- Normal and exponential

proc standardNormal*(rng: RandomState): float =
  ## Numbers from the normal distribution of mean 0 and deviation 1 (the bell curve):
  ## NumPy's `standard_normal`. Without a size, one float. NumPy's legacy way: a point drawn
  ## in a circle gives two numbers, and the second is kept for the next call, whatever is
  ## drawn in between. The same draws as NumPy; the numbers go through a logarithm, so they
  ## are NumPy's to the bit where the program uses the same maths library as NumPy (C on
  ## Linux), and within 4 units in the last place elsewhere.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo round(rng.standardNormal(3) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [1.764, 0.4, 0.979]
  ## ```
  result = nextGauss(rng)

proc standardNormal*(rng: RandomState; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  let n = count(size)
  var v = emptyValues(dtFloat64, @size)
  var k = 0
  while k < n:
    v.f.add nextGauss(rng)
    k = k + 1
  settled(v, backend)
  result = asarray(v, backend)

proc standardNormal*(rng: RandomState; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = standardNormal(rng, @[size], backend)

proc randn*(rng: RandomState): float =
  ## `standardNormal` with the lengths written one after the other: NumPy's `randn`, the
  ## draw scikit-learn's tests use most. Without a length, one float.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo round(rng.randn(2, 2) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [[1.764, 0.4], [0.979, 2.241]]
  ## ```
  result = nextGauss(rng)

proc randn*(rng: RandomState; n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = standardNormal(rng, @[n], backend)

proc randn*(rng: RandomState; rows, columns: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = standardNormal(rng, @[rows, columns], backend)

proc randn*(rng: RandomState; shape: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = standardNormal(rng, shape, backend)

proc normal*(rng: RandomState; loc: float = 0.0; scale: float = 1.0): float {.canFail.} =
  ## Numbers from the normal distribution of mean `loc` and deviation `scale`: NumPy's
  ## `normal`. Each is `loc + scale * x`, with `x` a number of `standardNormal`.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo round(rng.normal(170.0, 8.0, 3) * 10.0) / 10.0, " ", rng.normal(5.0, 0.0)
  ## ```
  ## ```text
  ## [184.1, 173.2, 177.8] 5.0
  ## ```
  if scale < 0.0 or scale != scale: fail("normal with a deviation of " & $scale)
  result = loc + scale * nextGauss(rng)

proc normal*(rng: RandomState; loc, scale: float; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  if scale < 0.0 or scale != scale: fail("normal with a deviation of " & $scale)
  let n = count(size)
  var v = emptyValues(dtFloat64, @size)
  var k = 0
  while k < n:
    v.f.add loc + scale * nextGauss(rng)
    k = k + 1
  settled(v, backend)
  result = asarray(v, backend)

proc normal*(rng: RandomState; loc, scale: float; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = normal(rng, loc, scale, @[size], backend)

proc exponential*(rng: RandomState; scale: float = 1.0): float {.canFail.} =
  ## Numbers from the exponential distribution of mean `scale` (the wait for something that
  ## happens at a steady rate): NumPy's `exponential`. Each is `-scale * log(1 - x)`, with
  ## `x` a float of `randomSample`: NumPy's within 2 units in the last place.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo round(rng.exponential(2.0, 3) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [1.592, 2.512, 1.846]
  ## ```
  if scale < 0.0 or scale != scale: fail("exponential with a mean of " & $scale)
  result = scale * (-ln(1.0 - nextFloat(rng)))

proc exponential*(rng: RandomState; scale: float; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  if scale < 0.0 or scale != scale: fail("exponential with a mean of " & $scale)
  let n = count(size)
  var v = emptyValues(dtFloat64, @size)
  var k = 0
  while k < n:
    v.f.add scale * (-ln(1.0 - nextFloat(rng)))
    k = k + 1
  settled(v, backend)
  result = asarray(v, backend)

proc exponential*(rng: RandomState; scale: float; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = exponential(rng, scale, @[size], backend)

# ---- Whole numbers

proc lowest(dtype: DType): int64 =
  case dtype
  of dtInt8: result = -128'i64
  of dtInt16: result = -32768'i64
  of dtInt32: result = -2147483648'i64
  of dtInt64: result = low(int64)
  else: result = 0'i64

proc endOf(dtype: DType): int64 =
  # one past the largest number of the dtype; for the 64-bit ones, the largest an int64 holds
  case dtype
  of dtBool: result = 2'i64
  of dtInt8: result = 128'i64
  of dtInt16: result = 32768'i64
  of dtInt32: result = 2147483648'i64
  of dtUint8: result = 256'i64
  of dtUint16: result = 65536'i64
  of dtUint32: result = 4294967296'i64
  else: result = high(int64)

proc spanOf(low, high: int64): uint64 =
  # high - 1 - low, which may not fit an int64: counted on the two sides of zero
  if low < 0'i64 and high > 0'i64: result = uint64(high - 1'i64) + uint64(-(low + 1'i64)) + 1'u64
  else: result = uint64(high - 1'i64 - low)

proc shifted(low: int64; value: uint64): int64 =
  # low + value, where value may be above what an int64 holds
  if low < 0'i64:
    let below = uint64(-(low + 1'i64))          # how many numbers from low up to -1, less one
    if value > below: result = int64(value - below - 1'u64)
    else: result = low + int64(value)
  else: result = low + int64(value)

proc integers(rng: RandomState; low, high: int64; size: seq[int]; dtype: DType): Values {.canFail.} =
  # random_bounded_<type>_fill, with the mask: the legacy way
  let k = kind(dtype)
  if k != dkBool and k != dkSigned and k != dkUnsigned: fail("randint draws whole numbers, not " & name(dtype))
  if low >= high: fail("randint from " & $low & " to " & $high & ": nothing to draw from")
  if low < lowest(dtype): fail("randint: " & $low & " is below what " & name(dtype) & " holds")
  if high > endOf(dtype): fail("randint: " & $high & " is above what " & name(dtype) & " holds")
  let n = count(size)
  let span = spanOf(low, high)
  let width = bits(dtype)
  var pieces = Pieces(buf: 0'u32, left: 0)
  result = emptyValues(dtype, size)
  var done = 0
  while done < n:
    var value = 0'u64
    if k == dkBool: value = uint64(belowPiece(rng, pieces, 1, uint32(span)))
    elif width == 8: value = uint64(belowPiece(rng, pieces, 8, uint32(span)))
    elif width == 16: value = uint64(belowPiece(rng, pieces, 16, uint32(span)))
    else: value = below64(rng, span)
    if k == dkUnsigned: result.u.add uint64(low) + value
    else: result.i.add shifted(low, value)
    done = done + 1

proc randint*(rng: RandomState; low, high: int): int {.canFail.} =
  ## Whole numbers from `low` up to `high`, which is left out, each as likely as the others:
  ## NumPy's `randint`. With one number, from 0 up to it. Without a size, one int; with a
  ## size, an array of `dtype` (`int64` unless said; any integer dtype, or bool). NumPy's
  ## legacy way: random bits are cut to the width the range needs and thrown away until a
  ## number falls inside it. The same numbers as NumPy, for every dtype.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.randint(0, 10, 8)
  ## echo rng.randint(1, 7), " ", rng.randint(100)
  ## echo rng.randint(0, 2, [2, 3], dtype = dtBool)
  ## ```
  ## ```text
  ## [5, 0, 3, 3, 7, 9, 3, 5]
  ## 3 36
  ## [[true, true, true], [false, true, false]]
  ## ```
  let v = integers(rng, int64(low), int64(high), @[], dtInt64)
  result = int(v.i[0])

proc randint*(rng: RandomState; high: int): int {.canFail.} =
  result = randint(rng, 0, high)

proc randint*(rng: RandomState; low, high: int; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  var v = integers(rng, int64(low), int64(high), @size, dtInt64)
  settled(v, backend)
  result = asarray(v, backend)

proc randint*(rng: RandomState; low, high: int; size: openArray[int]; dtype: DType;
              backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(integers(rng, int64(low), int64(high), @size, dtype), backend)

proc randint*(rng: RandomState; low, high: int; size: int; backend: Backend = defaultBackend): Array {.canFail.} =
  var v = integers(rng, int64(low), int64(high), @[size], dtInt64)
  settled(v, backend)
  result = asarray(v, backend)

proc randint*(rng: RandomState; low, high: int; size: int; dtype: DType;
              backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(integers(rng, int64(low), int64(high), @[size], dtype), backend)

proc randint*(rng: RandomState; high: int; size: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  var v = integers(rng, 0'i64, int64(high), @size, dtInt64)
  settled(v, backend)
  result = asarray(v, backend)

proc randint*(rng: RandomState; high: int; size: openArray[int]; dtype: DType;
              backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(integers(rng, 0'i64, int64(high), @size, dtype), backend)

# ---- Orders

proc order(rng: RandomState; n: int): seq[int] =
  # The numbers 0 .. n-1 shuffled as NumPy shuffles: from the last place down, each place
  # swaps with one drawn at or before it.
  result = newSeq[int](n)
  var k = 0
  while k < n:
    result[k] = k
    k = k + 1
  var i = n - 1
  while i >= 1:
    let j = belowInt(rng, i)
    let t = result[i]
    result[i] = result[j]
    result[j] = t
    i = i - 1

proc indexArray(places: seq[int]; backend: Backend): Array {.canFail.} =
  var v = emptyValues(dtInt64, @[places.len])
  for p in places: v.i.add int64(p)
  settled(v, backend)
  result = asarray(v, backend)

proc permutation*(rng: RandomState; n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  ## The numbers from 0 up to `n` in a random order, or a copy of an array with its first
  ## axis in a random order (the rows of a matrix): NumPy's `permutation`. The same order
  ## as NumPy.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.permutation(8)
  ## echo rng.permutation(asarray([[1, 2], [3, 4], [5, 6]]))
  ## ```
  ## ```text
  ## [6, 2, 1, 7, 3, 0, 5, 4]
  ## [[5, 6], [1, 2], [3, 4]]
  ## ```
  if n < 0: fail("a permutation of " & $n & " numbers")
  result = indexArray(order(rng, n), backend)

proc permutation*(rng: RandomState; x: Array): Array {.canFail.} =
  let s = shape(x)
  if s.len == 0: fail("a permutation of an array with no axis")
  result = take(x, indexArray(order(rng, s[0]), backend(x)), 0)

proc shuffle*(rng: RandomState; x: Array) {.canFail.} =
  ## Puts the first axis of an array in a random order, in place: NumPy's `shuffle`. Every
  ## array that shares `x`'s numbers sees it. The same order as NumPy, and as `permutation`
  ## with the same generator. It needs a backend that can be written to.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## let x = arange(8)
  ## rng.shuffle(x)
  ## echo x
  ## ```
  ## ```text
  ## [6, 2, 1, 7, 3, 0, 5, 4]
  ## ```
  let s = shape(x)
  if s.len == 0: fail("a shuffle of an array with no axis")
  if not has(backend(x), capIndexed): fail("shuffle writes in place: the backend " & name(backend(x)) & " is not indexed")
  write(x, take(x, indexArray(order(rng, s[0]), backend(x)), 0))

# ---- Choices

proc runningTotal(p: seq[float]): seq[float] =
  # the cumulative distribution: the running total of p, divided by its last
  result = newSeq[float](p.len)
  var total = 0.0
  var k = 0
  while k < p.len:
    total = total + p[k]
    result[k] = total
    k = k + 1
  k = 0
  while k < p.len:
    result[k] = result[k] / total
    k = k + 1

proc placeIn(cdf: seq[float]; x: float): int =
  # how many entries of the running total are at or below x: searchsorted, side right
  var lo = 0
  var hi = cdf.len
  while lo < hi:
    let mid = (lo + hi) div 2
    if cdf[mid] <= x: lo = mid + 1
    else: hi = mid
  result = lo

proc checked(p: Array; population: int): seq[float] {.canFail.} =
  if shape(p).len != 1: fail("choice: p has one axis")
  if shape(p)[0] != population: fail("choice: p has " & $shape(p)[0] & " numbers for " & $population & " to choose from")
  if not isRealFloat(dtype(p)): fail("choice: p holds floats, not " & name(dtype(p)))
  result = values(p).f
  # Kahan's sum, as NumPy's check
  var sum = 0.0
  var carry = 0.0
  for x in result:
    if x != x: fail("choice: p holds a NaN")
    if x < 0.0: fail("choice: p holds a negative number")
    let y = x - carry
    let t = sum + y
    carry = (t - sum) - y
    sum = t
  if abs(sum - 1.0) > 1.4901161193847656e-08: fail("choice: p does not sum to 1")

proc chosen(rng: RandomState; population, wanted: int; replace: bool; p: seq[float]; withP: bool): seq[int] {.canFail.} =
  # RandomState.choice: the places chosen, flat
  if population <= 0 and wanted != 0: fail("choice: nothing to choose from")
  result = @[]
  if replace:
    if withP:
      let cdf = runningTotal(p)
      var k = 0
      while k < wanted:
        result.add placeIn(cdf, nextFloat(rng))
        k = k + 1
    else:
      var k = 0
      while k < wanted:
        result.add int(below64(rng, uint64(population - 1)))
        k = k + 1
  else:
    if wanted > population: fail("choice: " & $wanted & " different ones among " & $population)
    if withP:
      var positive = 0
      for x in p:
        if x > 0.0: positive = positive + 1
      if positive < wanted: fail("choice: p has fewer numbers above 0 than the " & $wanted & " asked for")
      var weights = p
      while result.len < wanted:
        # draw as many as are missing, drop those already found and the repeats, go again
        var draws: seq[float] = @[]
        var k = result.len
        while k < wanted:
          draws.add nextFloat(rng)
          k = k + 1
        for found in result: weights[found] = 0.0
        let cdf = runningTotal(weights)
        var fresh: seq[int] = @[]
        for x in draws:
          let place = placeIn(cdf, x)
          var seen = false
          for f in fresh:
            if f == place: seen = true
          if not seen: fresh.add place
        for f in fresh: result.add f
    else:
      let all = order(rng, population)
      var k = 0
      while k < wanted:
        result.add all[k]
        k = k + 1

proc choice*(rng: RandomState; a: int; replace: bool = true): int {.canFail.} =
  ## Draws among the numbers from 0 up to `a`, or among the items of an array with one
  ## axis: NumPy's `choice`. Without a size, one (an int, or an array with no axis). With
  ## `replace = false` no item is drawn twice. With `p`, an array of one probability for
  ## each item that sum to 1, some are more likely than others. The same choices as NumPy,
  ## the four ways.
  ##
  ## ```nim
  ## let rng = randomState(0)
  ## echo rng.choice(10, 5)
  ## echo rng.choice(10, 5, replace = false)
  ## echo rng.choice(3, 8, p = asarray([0.8, 0.1, 0.1]))
  ## echo rng.choice(asarray([1.5, 2.5, 3.5]), 4)
  ## ```
  ## ```text
  ## [5, 0, 3, 3, 7]
  ## [1, 6, 8, 7, 0]
  ## [0, 1, 0, 0, 1, 0, 0, 0]
  ## [2.5, 3.5, 1.5, 3.5]
  ## ```
  result = chosen(rng, a, 1, replace, @[], false)[0]

proc choice*(rng: RandomState; a: int; p: Array; replace: bool = true): int {.canFail.} =
  result = chosen(rng, a, 1, replace, checked(p, a), true)[0]

proc choice*(rng: RandomState; a: int; size: openArray[int]; replace: bool = true;
             backend: Backend = defaultBackend): Array {.canFail.} =
  result = reshape(indexArray(chosen(rng, a, count(size), replace, @[], false), backend), @size)

proc choice*(rng: RandomState; a: int; size: openArray[int]; p: Array; replace: bool = true): Array {.canFail.} =
  result = reshape(indexArray(chosen(rng, a, count(size), replace, checked(p, a), true), backend(p)), @size)

proc choice*(rng: RandomState; a: int; size: int; replace: bool = true;
             backend: Backend = defaultBackend): Array {.canFail.} =
  result = choice(rng, a, @[size], replace, backend)

proc choice*(rng: RandomState; a: int; size: int; p: Array; replace: bool = true): Array {.canFail.} =
  result = choice(rng, a, @[size], p, replace)

proc among(x: Array): int {.canFail.} =
  if shape(x).len != 1: fail("choice: the array to choose from has one axis")
  result = shape(x)[0]

proc choice*(rng: RandomState; x: Array; replace: bool = true): Array {.canFail.} =
  let places = chosen(rng, among(x), 1, replace, @[], false)
  result = reshape(take(x, indexArray(places, backend(x)), 0), @[])

proc choice*(rng: RandomState; x: Array; p: Array; replace: bool = true): Array {.canFail.} =
  let places = chosen(rng, among(x), 1, replace, checked(p, among(x)), true)
  result = reshape(take(x, indexArray(places, backend(x)), 0), @[])

proc choice*(rng: RandomState; x: Array; size: openArray[int]; replace: bool = true): Array {.canFail.} =
  let places = chosen(rng, among(x), count(size), replace, @[], false)
  result = reshape(take(x, indexArray(places, backend(x)), 0), @size)

proc choice*(rng: RandomState; x: Array; size: openArray[int]; p: Array; replace: bool = true): Array {.canFail.} =
  let places = chosen(rng, among(x), count(size), replace, checked(p, among(x)), true)
  result = reshape(take(x, indexArray(places, backend(x)), 0), @size)

proc choice*(rng: RandomState; x: Array; size: int; replace: bool = true): Array {.canFail.} =
  result = choice(rng, x, @[size], replace)

proc choice*(rng: RandomState; x: Array; size: int; p: Array; replace: bool = true): Array {.canFail.} =
  result = choice(rng, x, @[size], p, replace)

when defined(nimony):
  # the last overloads have every argument's name, so that `size = [2, 3]` compiles beside one:
  # `compat/lastnames.nim` says why
  type Nothing = object
  proc randint*(rng, low, high, size, dtype, backend: Nothing) = discard
  proc choice*(rng, a, size, replace, backend, p, x: Nothing) = discard
