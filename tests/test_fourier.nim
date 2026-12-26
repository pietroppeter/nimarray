## The Fourier transforms beyond NumPy's cases (reference/values/, which test_referee runs): the definition, the way back, and what
## holds whatever the numbers are, at every length to 130 and at a few long ones, on every backend.
import std/assertions
import std/math
import narry
import narry/defaults
when defined(nimony): import std/syncio
include narry/compat/canfail

proc largest(x: Array): float {.canFail.} = (if size(x) == 0: 0.0 else: toFloat(max(abs(x))))

proc near(got, want: Array; epsilons: float = 16.0): bool {.canFail.} =
  ## The same shape and dtype, and every number within some roundings of the largest.
  if dtype(got) != dtype(want) or shape(got) != shape(want): return false
  let eps = (if dtype(want) == dtFloat32 or dtype(want) == dtComplex64: 1.2e-7 else: 2.3e-16)
  result = largest(got - want) <= epsilons * eps * largest(want)

proc same(a, b: Array): bool {.canFail.} =
  ## The same bits (no NaN here).
  result = dtype(a) == dtype(b) and shape(a) == shape(b) and toBool(all(a == b))

proc byDefinition(x: Array): Array {.canFail.} =
  ## The table of all the turns, times the signal.
  let n = shape(x)[0]
  var re: seq[float] = @[]
  var im: seq[float] = @[]
  for k in 0 ..< n:
    for j in 0 ..< n:
      let angle = 2.0 * PI * float((j * k) mod n) / float(n)
      re.add cos(angle)
      im.add -sin(angle)
  let turns = complex(reshape(asarray(re), [n, n]), reshape(asarray(im), [n, n]))
  result = turns ∙ astype(x, dtComplex128)

proc lengths() {.canFail.} =
  let r = randomState(7)
  for n in 1 .. 130:
    let x = r.uniform(-1.0, 1.0, [n])
    let z = complex(x, r.uniform(-1.0, 1.0, [n]))
    let waves = fft(z)
    if n <= 40 or n in [53, 59, 64, 97, 101, 106, 121, 127, 128]:
      assert near(waves, byDefinition(z), 40.0), $n
      assert near(fft(x), byDefinition(x), 40.0), $n
    assert near(ifft(waves), z), $n
    # the half of a real signal, and all of it
    let half = rfft(x)
    assert shape(half) == @[n div 2 + 1]
    assert same(half, fft(x)[0 .. n div 2]), $n
    assert near(fft(x), fft(astype(x, dtComplex128))), $n
    assert near(irfft(half, n), x), $n
    assert toFloat(imag(half)[0]) == 0.0, $n
    # the waves of a real spectrum
    assert near(ihfft(hfft(half, n)), half, 24.0), $n
    # the energy of a signal is that of its waves
    assert near(sum(abs(waves) ^ 2) / float(n), sum(abs(z) ^ 2)), $n
  for n in [1000, 1009, 1024, 2 * 1009, 4096, 6561, 10000]:
    let z = complex(r.uniform(-1.0, 1.0, [n]), r.uniform(-1.0, 1.0, [n]))
    assert near(ifft(fft(z)), z), $n
    assert near(irfft(rfft(real(z)), n), real(z)), $n
    # one wave, in one place
    let t = arange(n) * (2.0 * PI * 3.0 / float(n))
    assert toInt(argmax(abs(rfft(cos(t))))) == 3

proc stacks() {.canFail.} =
  ## A signal among others has the bits it has alone, on whichever axis: the groups change, the arithmetic does not.
  let r = randomState(8)
  for n in [1, 6, 7, 16, 53, 60]:
    let many = complex(r.uniform(-1.0, 1.0, [37, n]), r.uniform(-1.0, 1.0, [37, n]))
    let waves = fft(many)
    let half = rfft(real(many))
    let back = irfft(many, n)
    for k in [0, 15, 16, 36]:
      assert same(waves[k], fft(many[k]))
      assert same(half[k], rfft(real(many)[k]))
      assert same(back[k], irfft(many[k], n))
    assert same(fft(many.T, axis = 0), waves.T)
    assert same(rfft(real(many).T, axis = 0), half.T)
    assert same(irfft(many.T, n, axis = 0), back.T)
  # and one that is not a number spoils only itself
  let x = ones([5, 12])
  x[3, 2] = 0.0 / 0.0
  assert $any(isnan(abs(rfft(x))), axis = 1) == "[false, false, false, true, false]"
  # the order of the axes, and a stack of pictures
  let cube = r.uniform(-1.0, 1.0, [3, 8, 10])
  assert near(fftn(cube, axes = [0, 2]), fft(fft(cube, axis = 0), axis = 2))
  assert near(fftn(cube, axes = [1, 0]), fftn(cube, axes = [0, 1]))
  assert same(fftn(cube, axes = [1, 2], s = [4, 4]), fftn(cube, s = [4, 4], axes = [1, 2]))
  assert near(irfftn(rfftn(cube)), cube)
  assert near(irfftn(rfftn(cube, axes = [2, 1, 0]), [2, 1, 0], [10, 8, 3]), cube)
  assert near(ifftn(fftn(cube, axes = [1, 2], s = [4, 4]), axes = [1, 2]), astype(cube[_, 0 .. 3, 0 .. 3], dtComplex128))
  assert same(fftn(cube, axes = @[]), astype(cube, dtFloat64))

proc edges() {.canFail.} =
  # dtypes
  assert dtype(fft(ones([4], dtFloat32))) == dtComplex64
  assert dtype(rfft(ones([4], dtInt8))) == dtComplex128
  assert dtype(irfft(ones([4], dtComplex64))) == dtFloat32
  assert dtype(hfft(ones([4], dtBool))) == dtFloat64
  # shapes with nothing in them
  assert shape(fft(zeros([0, 4]))) == @[0, 4]
  assert shape(rfft(zeros([4, 0]), axis = 0)) == @[3, 0]
  assert $fft(zeros([0]), n = 2) == "[0.0+0.0j, 0.0+0.0j]"
  # the exact corners: no dust where the answer is a whole number
  assert $fft([1, 0, 0, 0].asarray) == "[1.0+0.0j, 1.0+0.0j, 1.0+0.0j, 1.0+0.0j]"
  assert $rfft(asarray([0, 1, 0, -1])) == "[0.0+0.0j, 0.0-2.0j, 0.0+0.0j]"
  # frequencies
  assert $fftfreq(4) == "[0.0, 0.25, -0.5, -0.25]"
  assert $fftfreq(4, 2.0, dtype = dtFloat32) == "[0.0, 0.125, -0.25, -0.125]"
  let like = zeros([1], dtFloat32, bkTape)
  assert dtype(fftfreq(4, like = like)) == dtFloat32 and backend(fftfreq(4, like = like)) == bkTape
  assert dtype(rfftfreq(4, like = like)) == dtFloat32 and backend(rfftfreq(4, backend = bkTape)) == bkTape
  # what fails, and says so
  assert fails(fft(zeros([0])))
  assert fails(fft(ones([4]), n = 0))
  assert fails(fft(ones([4]), n = -1))
  assert fails(fft(ones([4]), axis = 1))
  assert fails(fft(ones([4]), norm = "both"))
  assert fails(fft(asarray(1.0)))
  assert fails(irfft(ones([1])))
  assert fails(rfft(ones([4], dtComplex128)))
  assert fails(ihfft(ones([4], dtComplex64)))
  assert fails(rfftn(ones([4], dtComplex64)))
  assert fails(fftn(ones([4, 4]), axes = [0, 0]))
  assert fails(fftn(ones([4, 4]), s = [4], axes = [0, 1]))
  assert fails(fftn(ones([2, 2]), axes = [4, 4]))
  assert fails(fftfreq(0))
  assert fails(rfftfreq(4, dtype = dtInt64))
  assert fails(fftshift(ones([4]), axes = 1))

proc backends() {.canFail.} =
  let x = randomState(9).uniform(-1.0, 1.0, [3, 10])
  for b in Backend:
    if not held(dtComplex128, b): continue
    let y = asarray(x, backend = b)
    assert backend(fft(y)) == b and backend(irfftn(rfftn(y))) == b and backend(fftshift(y)) == b
    assert same(asarray(rfft(y), backend = bkCpu), rfft(x))

try:
  lengths()
  stacks()
  edges()
  backends()
except ArrayError as e:
  echo e.msg
  assert false, "a transform failed"
