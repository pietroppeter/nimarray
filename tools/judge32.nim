## What a right answer in float32 is (decision 0117): the numbers to ask a function for, how far an answer is from the right
## one, and how far it may be. The numbers are taken from all 4,294,967,296 float32 there are, one in every so many, with all the
## neighbours of the places where functions go wrong. The right answer is the CPU backend's in float64, which the referee compares with NumPy's.
##
## It knows no GPU and opens no file, and compiles on the three targets, as the referee does.
import narry

include narry/compat/canfail

type
  Judgement* = object
    ## What was found over many answers.
    worst*: float         ## the distance of the worst one, in units in the last place
    at*, atToo*: float    ## where (and the second argument there)
    everyday*: float      ## the worst one among arguments between 1/1000 and 100, of either sign
    total*: float         ## of all the distances
    judged*: int          ## how many answers were an ordinary number
    odd*: int             ## how many should have been infinite or not a number, or were and should not
    oddWrong*: int
    oddAt*, oddAtToo*, oddGot*: float
    tiny*, tinyLost*: int ## where something is below the smallest normal number: how many, and how many became 0
    zeros*, zerosWrong*: int   ## answers that are 0, and those with the other sign

proc powersOfTwo(): seq[float] =
  ## 2^-149 to 2^128.
  result = @[]
  var p = 1.0
  var k = 0
  while k < 149:
    p = p / 2.0
    k = k + 1
  k = -149
  while k <= 128:
    result.add p
    p = p * 2.0
    k = k + 1

let powers = powersOfTwo()

proc smallestNormal*(): float = powers[23]

proc single*(bits: uint32): float =
  ## The float32 with these bits, as a float.
  let e = int((bits shr 23'u32) and 255'u32)
  let m = float(int(bits and 0x7fffff'u32))
  if e == 255:
    result = 1.0e300 * 1.0e300
    if m != 0.0: result = result - result
  elif e == 0: result = m * powers[0]
  else: result = (m + 8388608.0) * powers[e - 1]
  if (bits shr 31'u32) == 1'u32: result = -result

proc unit*(y: float): float =
  ## The distance between two float32 around y, which is not infinite.
  let a = (if y < 0.0: -y else: y)
  var lo = 23                          # 2^-126: below it the distance stays
  var hi = powers.len - 1
  if a < powers[lo]: return powers[0]
  while hi - lo > 1:
    let mid = (lo + hi) div 2
    if powers[mid] <= a: lo = mid
    else: hi = mid
  result = powers[lo - 23]

# ---- What is asked

const places = [0x00000000'u32, 0x00800000'u32, 0x34000000'u32, 0x3e800000'u32, 0x3ed413cd'u32, 0x3eb17218'u32, 0x3f000000'u32, 0x3f3504f3'u32, 0x3f490fdb'u32,
  0x3f800000'u32, 0x3fb504f3'u32, 0x3fc90fdb'u32, 0x40000000'u32, 0x401a827a'u32, 0x40490fdb'u32, 0x40c90fdb'u32, 0x41200000'u32, 0x42b17218'u32, 0x42aeac50'u32,
  0x42cff1b5'u32, 0x4b000000'u32, 0x4b800000'u32, 0x7f7fffff'u32]
  ## Where functions change their way or go wrong: 0, the smallest normal number, 1/4, 1/2, 1, 2, quarter turns, where e^x overflows.

proc numbers*(every: uint32; around: int): seq[float] =
  ## One in `every` of all the float32, from 0 up and then the negative ones, and `around` neighbours on each side of the places.
  result = @[]
  var b = 0'u32
  while b <= 0xffffffff'u32 - every:
    result.add single(b)
    b = b + every
  for p in places:
    var k = -around
    while k <= around:
      let bits = int64(p) + int64(k)
      if bits >= 0:
        result.add single(uint32(bits))
        result.add -single(uint32(bits))
      k = k + 1

proc couples*(n: int; a, b: var seq[float]) =
  ## Pairs of numbers for a function of two: any with any, two of a like size, whole numbers and halves, and every one of a few odd ones with
  ## every other. The same pairs on every target.
  a = @[]
  b = @[]
  const odd = [0x00000000'u32, 0x80000000'u32, 0x3f800000'u32, 0xbf800000'u32, 0x40000000'u32, 0xc0000000'u32, 0x3f000000'u32, 0xbf000000'u32, 0x40400000'u32,
    0xc0400000'u32, 0x7f800000'u32, 0xff800000'u32, 0x7fc00000'u32, 0x7f7fffff'u32, 0xff7fffff'u32, 0x00800000'u32, 0x80800000'u32, 0x3f7fffff'u32, 0x3f800001'u32,
    0x4b800000'u32, 0xcb7fffff'u32]
  for x in odd:
    for y in odd:
      a.add single(x)
      b.add single(y)
  # xorshift: only shifts, which every target does alike
  var s = 2463534242'u32
  var k = 0
  while a.len < n:
    var w = [0'u32, 0'u32]
    for i in 0 .. 1:
      s = s xor (s shl 13'u32)
      s = s xor (s shr 17'u32)
      s = s xor (s shl 5'u32)
      w[i] = s
    case k mod 4
    of 0: discard
    of 1, 2:                                   # between 1/16 and 16, of either sign
      for i in 0 .. 1: w[i] = (w[i] and 0x807fffff'u32) or ((123'u32 + ((w[i] shr 23'u32) and 7'u32)) shl 23'u32)
    else: discard
    if k mod 4 == 3:
      a.add float(int(w[0] mod 2001'u32) - 1000) / 2.0
      b.add float(int(w[1] mod 41'u32) - 20) / 2.0
    else:
      a.add single(w[0])
      b.add single(w[1])
    k = k + 1

# ---- The right answer, and the distance

proc column(x: seq[float]): Array {.canFail.} = asarray(valuesOf(x), bkCpu)

proc right*(op: UnaryOp; x: seq[float]): seq[float] {.canFail.} =
  ## The answers in float64.
  result = values(astype(unary(op, column(x)), dtFloat64)).f

proc right*(op: BinaryOp; x, y: seq[float]): seq[float] {.canFail.} =
  if op == bNextafter:                         # the next float32, not the next float64
    result = values(astype(binary(op, astype(column(x), dtFloat32), astype(column(y), dtFloat32)), dtFloat64)).f
  else: result = values(astype(binary(op, column(x), column(y)), dtFloat64)).f

proc newJudgement*(): Judgement =
  result = Judgement(everyday: 0.0, worst: 0.0, at: 0.0, atToo: 0.0, total: 0.0, judged: 0, odd: 0, oddWrong: 0, oddAt: 0.0, oddAtToo: 0.0, oddGot: 0.0,
                     tiny: 0, tinyLost: 0, zeros: 0, zerosWrong: 0)

proc isNan(x: float): bool = x != x
proc isMinus(x: float): bool = (if x == 0.0: 1.0 / x < 0.0 else: x < 0.0)
proc isTiny(x: float): bool = x != 0.0 and x < powers[23] and x > -powers[23]

proc isEveryday(x: float): bool = (x >= 0.001 and x <= 100.0) or (x <= -0.001 and x >= -100.0)

proc judge*(j: var Judgement; got, want, x, y: float; loose = false) =
  ## One answer: `want` is the right one, in float64, and x and y what was asked (y is 1 for a function of one number). `loose` measures
  ## with the largest of the three numbers, for a sum whose parts may cancel (`isLoose`).
  let big = powers[powers.len - 1] - powers[powers.len - 1 - 25]       # from here on, the nearest float32 is infinite
  var w = want
  if w >= big: w = 1.0e300 * 1.0e300
  elif w <= -big: w = -1.0e300 * 1.0e300
  let infinite = 1.0e300 * 1.0e300
  if isTiny(x) or isTiny(y) or isTiny(w):
    j.tiny = j.tiny + 1
    if got == 0.0 and (w >= powers[0] or w <= -powers[0]): j.tinyLost = j.tinyLost + 1
    return
  if isNan(w) or isNan(got) or w == infinite or w == -infinite or got == infinite or got == -infinite:
    j.odd = j.odd + 1
    if not (got == w or (isNan(got) and isNan(w))):
      if j.oddWrong == 0:
        j.oddAt = x
        j.oddAtToo = y
        j.oddGot = got
      j.oddWrong = j.oddWrong + 1
    return
  if w == 0.0:
    j.zeros = j.zeros + 1
    if got == 0.0 and isMinus(got) != isMinus(w): j.zerosWrong = j.zerosWrong + 1
  j.judged = j.judged + 1
  var one = unit(w)
  if loose:
    if unit(x) > one: one = unit(x)
    if unit(y) > one: one = unit(y)
  var away = (got - w) / one
  if away < 0.0: away = -away
  j.total = j.total + away
  if away > j.everyday and isEveryday(x) and isEveryday(y): j.everyday = away
  if away > j.worst:
    j.worst = away
    j.at = x
    j.atToo = y

# ---- How far it may be

proc computesIn32Bits*(backend: Backend): bool = name(backend) == "gpu"
  ## Whether the backend has functions of its own, computed with 32 bits, reads and gives 0 for a number below 1.2e-38, and adds in an order of its own:
  ## a GPU. (`half` has no 64 bits either, and computes as the CPU backend does.)

proc limit*(op: UnaryOp): float =
  ## In units in the last place. Half of one is the nearest float32 there is.
  case op
  of uExp, uLog, uSin, uCos, uTan, uAsin, uAcos, uAtan, uSinh, uCosh, uTanh, uAsinh, uAcosh, uAtanh, uExpm1, uLog1p, uLog2, uLog10: result = 4.0
  else: result = 0.5

proc limit*(op: BinaryOp): float =
  case op
  of bPow, bAtan2, bHypot, bLogaddexp: result = 4.0
  of bFloorDivide: result = 2.0                # NumPy's own is one whole number away now and then
  else: result = 0.5

proc isLoose*(op: BinaryOp): bool =
  ## `logaddexp` adds two numbers that may nearly cancel, and NumPy's own answer is then far away in units of what is left.
  op == bLogaddexp
