## The Fourier transforms of the standard's `fft` extension: a signal written as a sum of waves, and back.
## `fft` and `ifft` for complex numbers, `rfft` and `irfft` for real ones, `hfft` and `ihfft` for the waves of
## a real spectrum, the same along several axes, and what goes with them: the pitch of each wave (`fftfreq`, `rfftfreq`), and zero moved to
## the middle (`fftshift`, `ifftshift`).
##
## The names are the standard's, which NumPy has in `np.fft`; here `import narry` gives them, and none needs a prefix.
##
## They are plain Nim, the same on every backend and on the three targets: the numbers leave the backend, `waves.nim`
## works on them, and the answer goes back. Any length has a fast way, also a prime. Whole numbers and bools are taken as
## `float64`, as NumPy does; `float32` gives `complex64`, computed with `float64` and rounded at the end.
##
## Every number of an answer is a sum over the whole signal, so its last digits are not NumPy's: it is within a few
## roundings of the largest number of the answer (decision 0009).
import dtypes, values, shapes, backend, functions, operators, waves, defaults
import compat/[failing, handing]
from std/math import sqrt
include compat/canfail

# ---- One axis

proc scaleOf(norm: string; n: int; back: bool): float {.canFail.} =
  ## What the sums are multiplied by: `backward` divides on the way back, `forward` on the way there, `ortho` a part each.
  if norm == "ortho": result = 1.0 / sqrt(float(n))
  elif norm != "backward" and norm != "forward":
    fail("norm = \"" & norm & "\" in a Fourier transform: it is \"backward\", \"ortho\" or \"forward\"")
  elif (norm == "backward") == back: result = 1.0 / float(n)
  else: result = 1.0

proc given(x: Array; complexNumbers: bool): Values {.canFail.} =
  ## The numbers of a signal, as floats, or as pairs of them.
  var d = dtype(x)
  if not isRealFloat(d) and not isComplex(d): d = fitted(dtFloat64, backend(x))
  if complexNumbers and not isComplex(d): d = resultType(d, dtComplex64)
  hand(result, values(astype(x, d, copy = false)))

proc turn(v: var Values; n, axis: int; way: Way; norm: string; name: string) {.canFail.} =
  ## One axis of `v` transformed. `n` is `unset` for the length there is.
  let k = axisIndex(axis, v.shape.len)
  let had = v.shape[k]
  let toReal = way == wToReal
  var long = n
  if n == unset: long = (if toReal: 2 * (had - 1) else: had)
  if long < 1: fail(name & " of " & $long & " numbers: a signal has at least one")
  var outer = 1
  var inner = 1
  var j = 0
  while j < v.shape.len:
    if j < k: outer = outer * v.shape[j]
    if j > k: inner = inner * v.shape[j]
    j = j + 1
  hand(v.f, transformed(v.f, outer, had, inner, long, way, scaleOf(norm, long, way == wBack or toReal)))
  v.shape[k] = (if way == wReal: long div 2 + 1 else: long)
  if toReal: v.dtype = realDType(v.dtype)
  elif not isComplex(v.dtype): v.dtype = resultType(v.dtype, dtComplex64)

proc realOnly(x: Array; name: string) {.canFail.} =
  if isComplex(dtype(x)): fail(name & " of " & dtypes.name(dtype(x)) & ": it takes real numbers (fft takes complex ones)")

proc fft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The Fourier transform of a signal: how much of each wave is in it. The standard's `fft`. Number `k` of the answer is
  ## the sum of `x[j] * exp(-2πi j k / n)`: its size says how strong the wave is that goes around `k` times in the length of
  ## the signal, and its angle where that wave starts. The answer is always complex.
  ##
  ## `axis` is the one the signals are along, the last by default: every other axis is many signals, transformed in one call. With
  ## `n` each is cut to its first `n` numbers, or filled with zeros up to them. `norm` says where the sum is divided by `n`:
  ## `"backward"`, the default, in `ifft`; `"forward"` here; `"ortho"` in both, by the square root. For a real signal `rfft` gives the
  ## half that says everything.
  ##
  ## ```nim
  ## # two waves in eight numbers: one that goes around once, and one, half as strong, that goes around twice
  ## let t = arange(8) * (2.0 * pi / 8.0)
  ## let x = cos(t) + 0.5 * cos(2.0 * t)
  ## echo round(abs(fft(x)) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [0.0, 4.0, 2.0, 0.0, 0.0, 0.0, 2.0, 4.0]
  ## ```
  var v = given(x, false)
  turn(v, n, axis, (if isComplex(v.dtype): wForward else: wRealWhole), norm, "fft")
  result = asarray(v, backend(x))

proc ifft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The way back from `fft`: the signal that has these waves. The standard's `ifft`. The arguments are those of `fft`. The answer
  ## is complex, also when the signal was real: `irfft` gives a real one.
  ##
  ## ```nim
  ## let waves = fft(asarray([1.0, 2.0, 4.0]))
  ## echo round(real(ifft(waves)) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [1.0, 2.0, 4.0]
  ## ```
  var v = given(x, true)
  turn(v, n, axis, wBack, norm, "ifft")
  result = asarray(v, backend(x))

proc rfft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The Fourier transform of a real signal, the half of it that says everything: the standard's `rfft`. The other half
  ## of `fft`'s answer is the same numbers mirrored, so of `n` numbers this gives `n div 2 + 1`, in half the time. Complex numbers fail.
  ##
  ## ```nim
  ## let x = asarray([1.0, 0.0, -1.0, 0.0])
  ## echo rfft(x)
  ## echo rfft(ones([2, 8])).shape
  ## ```
  ## ```text
  ## [0.0+0.0j, 2.0+0.0j, 0.0+0.0j]
  ## @[2, 5]
  ## ```
  realOnly(x, "rfft")
  var v = given(x, false)
  turn(v, n, axis, wReal, norm, "rfft")
  result = asarray(v, backend(x))

proc irfft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The way back from `rfft`: a real signal. The standard's `irfft`. `n` is the length of the signal, and is needed when it is odd: of
  ## `m` waves the default is `2 * (m - 1)` numbers.
  ##
  ## ```nim
  ## let x = asarray([1.0, 2.0, 4.0])
  ## echo round(irfft(rfft(x), n = 3) * 1000.0) / 1000.0
  ## echo irfft(rfft(x)).shape          # an even length, unless it is told
  ## ```
  ## ```text
  ## [1.0, 2.0, 4.0]
  ## @[2]
  ## ```
  var v = given(x, true)
  turn(v, n, axis, wToReal, norm, "irfft")
  result = asarray(v, backend(x))

proc otherWay(norm: string): string =
  if norm == "backward": result = "forward"
  elif norm == "forward": result = "backward"
  else: result = norm

proc conjugated(v: var Values) =
  if isComplex(v.dtype):
    var k = 1
    while k < v.f.len:
      v.f[k] = -v.f[k]
      k = k + 2

proc hfft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The Fourier transform of a signal whose second half mirrors the first (`x[n - j]` is the conjugate of `x[j]`), of which only the
  ## first half is given: the standard's `hfft`. Its waves are real numbers. It is `rfft` seen from the other side: there the signal
  ## is real, here the waves are. `n` is the length of the answer, `2 * (m - 1)` by default.
  ##
  ## ```nim
  ## echo hfft(asarray([1.0, 2.0, 3.0]))
  ## echo real(fft(asarray([1.0, 2.0, 3.0, 2.0])))
  ## ```
  ## ```text
  ## [8.0, -2.0, 0.0, -2.0]
  ## [8.0, -2.0, 0.0, -2.0]
  ## ```
  var v = given(x, true)
  conjugated(v)
  turn(v, n, axis, wToReal, otherWay(norm), "hfft")
  result = asarray(v, backend(x))

proc ihfft*(x: Array; n: int = unset; axis: int = -1; norm: string = "backward"): Array {.canFail.} =
  ## The way back from `hfft`: the first half of the signal whose waves are these real numbers. The standard's `ihfft`.
  ##
  ## ```nim
  ## echo real(ihfft(asarray([8.0, -2.0, 0.0, -2.0])))
  ## ```
  ## ```text
  ## [1.0, 2.0, 3.0]
  ## ```
  realOnly(x, "ihfft")
  var v = given(x, false)
  turn(v, n, axis, wReal, otherWay(norm), "ihfft")
  conjugated(v)
  result = asarray(v, backend(x))

# ---- Several axes

proc allAxes(x: Array): seq[int] =
  result = @[]
  while result.len < ndim(x): result.add result.len

proc overAxes(x: Array; s, axes: seq[int]; back, halved: bool; norm, name: string): Array {.canFail.} =
  ## A transform along each of the axes: the last one real when `halved`, first on the way there and last on the way back.
  if s.len > 0 and s.len != axes.len: fail(name & " with " & $s.len & " lengths for " & $axes.len & " axes")
  discard axesOf(axes, ndim(x))                                  # each is there, and named once
  if axes.len == 0:
    if halved: fail(name & " along no axis: it halves the last one it is given")
    return copy(x)
  var v = given(x, back or not halved)
  let last = axes.len - 1
  template lengthOf(k: int): int = (if s.len > 0: s[k] else: unset)
  if halved and not back: turn(v, lengthOf(last), axes[last], wReal, norm, name)
  var k = (if halved: last - 1 else: last)
  while k >= 0:
    turn(v, lengthOf(k), axes[k], (if back: wBack else: wForward), norm, name)
    k = k - 1
  if halved and back: turn(v, lengthOf(last), axes[last], wToReal, norm, name)
  result = asarray(v, backend(x))

proc fftn*(x: Array; norm: string = "backward"): Array {.canFail.} =
  ## The Fourier transform along several axes, one after the other: the standard's `fftn`. Of a picture, how much there is of each wave that
  ## crosses it, in every direction. All the axes, or the ones given in `axes`; with `s` after them, each is cut or filled with
  ## zeros to its length there. (NumPy has `s` before `axes`; the standard takes both by name only.) The order of the axes changes nothing but the last digits.
  ##
  ## ```nim
  ## # stripes from left to right: one wave, across the columns
  ## let picture = broadcastTo(cos(arange(4) * (pi / 2.0)), [4, 4])
  ## echo round(abs(fftn(picture)))
  ## echo fftn(ones([2, 3, 4]), axes = [1, 2], s = [8, 8]).shape
  ## ```
  ## ```text
  ## [[0.0, 8.0, 0.0, 8.0], [0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 0.0, 0.0]]
  ## @[2, 8, 8]
  ## ```
  result = overAxes(x, @[], allAxes(x), false, false, norm, "fftn")

proc fftn*(x: Array; axes: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @[], @axes, false, false, norm, "fftn")

proc fftn*(x: Array; axes, s: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @s, @axes, false, false, norm, "fftn")

proc ifftn*(x: Array; norm: string = "backward"): Array {.canFail.} =
  ## The way back from `fftn`: the standard's `ifftn`, with the same arguments. The answer is complex.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 5.0]])
  ## echo real(ifftn(fftn(a)))
  ## ```
  ## ```text
  ## [[1.0, 2.0], [3.0, 5.0]]
  ## ```
  result = overAxes(x, @[], allAxes(x), true, false, norm, "ifftn")

proc ifftn*(x: Array; axes: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @[], @axes, true, false, norm, "ifftn")

proc ifftn*(x: Array; axes, s: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @s, @axes, true, false, norm, "ifftn")

proc rfftn*(x: Array; norm: string = "backward"): Array {.canFail.} =
  ## The Fourier transform of real numbers along several axes: the standard's `rfftn`. The last of the axes keeps the half that
  ## says everything, as in `rfft`, and the others are whole. Complex numbers fail.
  ##
  ## ```nim
  ## echo rfftn(asarray([[1.0, 2.0], [3.0, 5.0]]))
  ## echo rfftn(ones([8, 8])).shape
  ## ```
  ## ```text
  ## [[11.0+0.0j, -3.0+0.0j], [-5.0+0.0j, 1.0+0.0j]]
  ## @[8, 5]
  ## ```
  realOnly(x, "rfftn")
  result = overAxes(x, @[], allAxes(x), false, true, norm, "rfftn")

proc rfftn*(x: Array; axes: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  realOnly(x, "rfftn")
  result = overAxes(x, @[], @axes, false, true, norm, "rfftn")

proc rfftn*(x: Array; axes, s: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  realOnly(x, "rfftn")
  result = overAxes(x, @s, @axes, false, true, norm, "rfftn")

proc irfftn*(x: Array; norm: string = "backward"): Array {.canFail.} =
  ## The way back from `rfftn`: real numbers. The standard's `irfftn`. When the last axis had an odd length, `s` has to say so,
  ## as `n` does in `irfft`.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 5.0]])
  ## echo irfftn(rfftn(a))
  ## ```
  ## ```text
  ## [[1.0, 2.0], [3.0, 5.0]]
  ## ```
  result = overAxes(x, @[], allAxes(x), true, true, norm, "irfftn")

proc irfftn*(x: Array; axes: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @[], @axes, true, true, norm, "irfftn")

proc irfftn*(x: Array; axes, s: openArray[int]; norm: string = "backward"): Array {.canFail.} =
  result = overAxes(x, @s, @axes, true, true, norm, "irfftn")

# ---- Pitches, and zero in the middle

proc pitches(first, last, n: int; d: float; dtype: DType): Values {.canFail.} =
  ## `first`, ..., `last`, each over `n d`.
  if n < 1: fail("the frequencies of a transform of " & $n & " numbers: it takes one or more")
  if kind(dtype) != dkFloat: fail("frequencies in " & name(dtype) & ": they are floats")
  hand(result, emptyValues(dtype, @[last - first + 1]))
  let by = 1.0 / (float(n) * d)
  var k = first
  while k <= last:
    result.f.add float(k) * by
    k = k + 1

proc bothSides(n: int; d: float; dtype: DType; backend: Backend): Array {.canFail.} =
  var v = pitches(0, (n - 1) div 2, n, d, dtype)
  let below = pitches(-(n div 2), -1, n, d, dtype)
  for x in below.f: v.f.add x
  v.shape[0] = n
  result = asarray(v, backend)

proc oneSide(n: int; d: float; dtype: DType; backend: Backend): Array {.canFail.} =
  result = asarray(pitches(0, n div 2, n, d, dtype), backend)

proc fftfreq*(n: int; d: float = 1.0; backend: Backend = defaultBackend): Array {.canFail.} =
  ## The pitch of each number of `fft`'s answer, in turns per unit of time: the standard's `fftfreq`. `d` is the time between two numbers of the
  ## signal, so with `d = 1.0 / 44100.0` they are in hertz. From zero up through the first half, then the negative ones, up to
  ## just below zero.
  ##
  ## ```nim
  ## echo fftfreq(5), " ", fftfreq(4, d = 0.5)
  ## echo fftfreq(4, dtype = dtFloat32).dtype
  ## ```
  ## ```text
  ## [0.0, 0.2, 0.4, -0.4, -0.2] [0.0, 0.5, -1.0, -0.5]
  ## dtFloat32
  ## ```
  result = bothSides(n, d, fitted(dtFloat64, backend), backend)

proc fftfreq*(n: int; d: float = 1.0; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = bothSides(n, d, dtype, backend)

proc fftfreq*(n: int; d: float = 1.0; like: Array): Array {.canFail.} =
  result = bothSides(n, d, dtype(like), backend(like))

proc rfftfreq*(n: int; d: float = 1.0; backend: Backend = defaultBackend): Array {.canFail.} =
  ## The pitch of each number of `rfft`'s answer: the standard's `rfftfreq`. `n` is the length of the signal, not of the
  ## answer, and `d` the time between two of its numbers.
  ##
  ## ```nim
  ## echo rfftfreq(8), " ", rfftfreq(5)
  ## ```
  ## ```text
  ## [0.0, 0.125, 0.25, 0.375, 0.5] [0.0, 0.2, 0.4]
  ## ```
  result = oneSide(n, d, fitted(dtFloat64, backend), backend)

proc rfftfreq*(n: int; d: float = 1.0; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = oneSide(n, d, dtype, backend)

proc rfftfreq*(n: int; d: float = 1.0; like: Array): Array {.canFail.} =
  result = oneSide(n, d, dtype(like), backend(like))

proc moved(x: Array; axes: openArray[int]; back: bool): Array {.canFail.} =
  var by: seq[int] = @[]
  for a in axes:
    let n = shape(x)[axisIndex(a, ndim(x))]
    by.add (if back: -(n div 2) else: n div 2)
  result = roll(x, by, axes)

proc fftshift*(x: Array): Array {.canFail.} =
  ## The answer of a transform with pitch zero in the middle, the negative ones before it: the standard's `fftshift`. Along every
  ## axis, or the axis or the axes given. It is how a picture of a transform is usually drawn.
  ##
  ## ```nim
  ## echo fftshift(fftfreq(5))
  ## echo fftshift(asarray([[1, 2, 3], [4, 5, 6]]), axes = 1)
  ## ```
  ## ```text
  ## [-0.4, -0.2, 0.0, 0.2, 0.4]
  ## [[3, 1, 2], [6, 4, 5]]
  ## ```
  result = moved(x, allAxes(x), false)

proc fftshift*(x: Array; axes: int): Array {.canFail.} =
  result = moved(x, @[axes], false)

proc fftshift*(x: Array; axes: openArray[int]): Array {.canFail.} =
  result = moved(x, axes, false)

proc ifftshift*(x: Array): Array {.canFail.} =
  ## The way back from `fftshift`: the standard's `ifftshift`. For an odd length the two are not the same.
  ##
  ## ```nim
  ## echo ifftshift(fftshift(arange(5))), " ", fftshift(fftshift(arange(5)))
  ## ```
  ## ```text
  ## [0, 1, 2, 3, 4] [1, 2, 3, 4, 0]
  ## ```
  result = moved(x, allAxes(x), true)

proc ifftshift*(x: Array; axes: int): Array {.canFail.} =
  result = moved(x, @[axes], true)

proc ifftshift*(x: Array; axes: openArray[int]): Array {.canFail.} =
  result = moved(x, axes, true)
