## What the page *Benchmark* times, written with nimarray: a line per case, `group | name | size | nanoseconds an
## item | a number that sums up the answer`. `bench.py` has the same cases in NumPy, under the same names and on the
## same numbers (both draw them with `RandomState(1)`), and `run.py` compares the two answers and keeps the times.
##
##   bench SIZE GROUP [ROUNDS]     # such as: bench 1000 elementwise
##
## It compiles on Nim 2, on Nimony and with `nim js -d:nodejs`.
import std/[monotimes, cmdline]
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

const roundNs = 10_000_000      ## the shortest round
var kept {.threadvar.}: int     ## what uses the answers, so that no compiler leaves the work out

# what the command line asked for: a template of Nimony sees no variable of the procedure that calls it
var group {.threadvar.}: string
var size {.threadvar.}: int       ## items; the side of a matrix in the group `product`
var rounds {.threadvar.}: int

proc total(x: Array): float {.canFail.} =
  ## One number for a whole answer: the sum of its items, of their lengths when they are complex.
  let whole = if x.dtype == dtComplex64 or x.dtype == dtComplex128: abs(x) else: x
  result = toFloat(sum(astype(whole, dtFloat64)))

proc total(x: float): float = x

template clock(items: int; body: untyped): float =
  ## The fastest round, in nanoseconds an item. A round repeats the work for at least 10 ms and reads the clock
  ## after ten thousand items or more.
  let batch = if items >= 10_000: 1 else: 10_000 div items
  var fastest = 1e30
  for round in 0 ..< rounds:
    var runs = 0
    var elapsed = 0'i64
    let start = getMonoTime()
    while elapsed < roundNs:
      for again in 0 ..< batch: body
      runs += batch
      elapsed = ticks(getMonoTime()) - ticks(start)
    let each = float(elapsed) / float(runs)
    if each < fastest: fastest = each
  fastest / float(items)

template put(name: string; items: int; body: untyped) =
  ## Times `body`, an array, and sums up its answer.
  let each = clock(items, (kept += ndim(body)))
  echo group, " | ", name, " | ", size, " | ", each, " | ", total(body)

template putOnly(name: string; items: int; body: untyped) =
  ## Times what gives another answer each time, or no array: nothing to compare.
  let each = clock(items, body)
  echo group, " | ", name, " | ", size, " | ", each, " | -"

proc elementwise(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let s = rng.uniform(-2.0, 2.0, n)
  let u = rng.uniform(-0.9, 0.9, n)
  let c = a + 1.0
  put "a + b", n, a + b
  put "a + 1.0", n, a + 1.0
  put "a - b", n, a - b
  put "a * b", n, a * b
  put "a / b", n, a / b
  put "a // b", n, a // b
  put "a % b", n, a % b
  put "a ^ b", n, a ^ b
  put "-a", n, -a
  put "positive(a)", n, positive(a)
  put "abs(s)", n, abs(s)
  put "sign(s)", n, sign(s)
  put "square(a)", n, square(a)
  put "sqrt(a)", n, sqrt(a)
  put "reciprocal(a)", n, reciprocal(a)
  put "exp(s)", n, exp(s)
  put "expm1(s)", n, expm1(s)
  put "log(a)", n, log(a)
  put "log1p(a)", n, log1p(a)
  put "log2(a)", n, log2(a)
  put "log10(a)", n, log10(a)
  put "logaddexp(a, s)", n, logaddexp(a, s)
  put "sin(s)", n, sin(s)
  put "cos(s)", n, cos(s)
  put "tan(u)", n, tan(u)
  put "asin(u)", n, asin(u)
  put "acos(u)", n, acos(u)
  put "atan(s)", n, atan(s)
  put "atan2(s, a)", n, atan2(s, a)
  put "sinh(s)", n, sinh(s)
  put "cosh(s)", n, cosh(s)
  put "tanh(s)", n, tanh(s)
  put "asinh(s)", n, asinh(s)
  put "acosh(c)", n, acosh(c)
  put "atanh(u)", n, atanh(u)
  put "hypot(a, b)", n, hypot(a, b)
  put "copysign(a, s)", n, copysign(a, s)
  put "nextafter(a, b)", n, nextafter(a, b)
  put "floor(s)", n, floor(s)
  put "ceil(s)", n, ceil(s)
  put "trunc(s)", n, trunc(s)
  put "round(s)", n, round(s)
  put "maximum(a, b)", n, maximum(a, b)
  put "minimum(a, b)", n, minimum(a, b)
  put "clip(a, 0.8, 1.5)", n, clip(a, 0.8, 1.5)

proc comparisons(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let s = rng.uniform(-2.0, 2.0, n)
  let m = a > b
  let o = s > 0.0
  let i = rng.randint(1, 1000, n)
  let j = rng.randint(1, 10, n)
  put "a == b", n, equal(a, b)
  put "a != b", n, notEqual(a, b)
  put "a < b", n, a < b
  put "a <= b", n, a <= b
  put "a > b", n, a > b
  put "a >= b", n, a >= b
  put "a < 1.0", n, a < 1.0
  put "isnan(a)", n, isnan(a)
  put "isfinite(a)", n, isfinite(a)
  put "isinf(a)", n, isinf(a)
  put "signbit(s)", n, signbit(s)
  put "logicalAnd(m, o)", n, logicalAnd(m, o)
  put "logicalOr(m, o)", n, logicalOr(m, o)
  put "logicalXor(m, o)", n, logicalXor(m, o)
  put "logicalNot(m)", n, logicalNot(m)
  put "i and j", n, (i and j)
  put "i or j", n, (i or j)
  put "i xor j", n, (i xor j)
  put "not i", n, not i
  put "i shl j", n, i shl j
  put "i shr j", n, i shr j

proc reductions(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let near = rng.uniform(0.999, 1.001, n)
  let m = a > 1.0
  let yes = a > 0.0
  let no = a < 0.0
  let t = reshape(a, @[-1, 10])
  put "sum(a)", n, sum(a)
  put "prod(near)", n, prod(near)
  put "max(a)", n, max(a)
  put "min(a)", n, min(a)
  put "mean(a)", n, mean(a)
  put "variance(a)", n, variance(a)
  put "std(a)", n, std(a)
  put "all(yes)", n, all(yes)
  put "any(no)", n, any(no)
  put "countNonzero(m)", n, countNonzero(m)
  put "argmax(a)", n, argmax(a)
  put "argmin(a)", n, argmin(a)
  put "cumulativeSum(a)", n, cumulativeSum(a)
  put "cumulativeProd(near)", n, cumulativeProd(near)
  put "diff(a)", n, diff(a)
  put "sum(t, axis = 0)", n, sum(t, axis = 0)
  put "sum(t, axis = 1)", n, sum(t, axis = 1)
  put "mean(t, axis = 0)", n, mean(t, axis = 0)
  put "max(t, axis = 0)", n, max(t, axis = 0)
  put "max(t, axis = 1)", n, max(t, axis = 1)
  put "argmax(t, axis = 1)", n, argmax(t, axis = 1)
  put "cumulativeSum(t, axis = 0)", n, cumulativeSum(t, axis = 0)

proc setNone(w, m: Array): Array {.canFail.} =
  w[m] = 0.0
  result = w

proc picking(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let m = rng.uniform(-1.0, 1.0, n) > 0.0
  let x = rng.permutation(n)
  let w = copy(a)
  put "a[m]", n, a[m]
  put "a[x]", n, a[x]
  put "take(a, x)", n, take(a, x)
  put "takeAlongAxis(a, x)", n, takeAlongAxis(a, x)
  put "where(m, a, b)", n, where(m, a, b)
  put "nonzero(m)", n, nonzero(m)[0]
  put "w[m] = 0.0", n, setNone(w, m)
  putOnly "w[m] += 1.0", n, (w[m] += 1.0)

proc sorting(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let few = astype(rng.randint(0, 100, n), dtFloat64)
  let ordered = sort(a)
  let half = a[0 ..< n div 2]
  put "sort(a)", n, sort(a)
  put "argsort(a)", n, argsort(a)
  put "searchsorted(ordered, a)", n, searchsorted(ordered, a)
  put "uniqueValues(few)", n, uniqueValues(few)
  put "uniqueCounts(few)", n, uniqueCounts(few).counts
  put "uniqueInverse(few)", n, uniqueInverse(few).inverseIndices
  put "uniqueAll(few)", n, uniqueAll(few).counts
  put "uniqueValues(a)", n, uniqueValues(a)
  put "isin(a, half)", n, isin(a, half)

proc making(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let t = reshape(a, @[-1, 10])
  let rows = n div 10
  put "zeros(n)", n, zeros(n)
  put "ones(n)", n, ones(n)
  put "full(n, 7.0)", n, full(@[n], 7.0)
  put "zerosLike(a)", n, zerosLike(a)
  put "arange(n)", n, arange(n)
  put "linspace(0.0, 1.0, n)", n, linspace(0.0, 1.0, n)
  put "eye(rows, 10)", n, eye(rows, 10)
  put "copy(a)", n, copy(a)
  put "tril(t)", n, tril(t)
  put "triu(t)", n, triu(t)
  put "concat([a, b])", n, concat([a, b])
  put "stack([a, b])", n, stack([a, b])
  put "stack([a, b], axis = 1)", n, stack([a, b], axis = 1)
  put "roll(a, 3)", n, roll(a, 3)
  put "tile(a, 3)", n, tile(a, 3)
  put "repeat(a, 3)", n, repeat(a, 3)
  putOnly "rng.randomSample(n)", n, (kept += ndim(rng.randomSample(n)))
  putOnly "rng.standardNormal(n)", n, (kept += ndim(rng.standardNormal(n)))
  putOnly "rng.permutation(n)", n, (kept += ndim(rng.permutation(n)))

proc dtypes(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let f = astype(a, dtFloat32)
  let g = astype(b, dtFloat32)
  let i = rng.randint(1, 100, n)
  let j = rng.randint(1, 10, n)
  let k = astype(i, dtInt32)
  let l = astype(j, dtInt32)
  let p = astype(i, dtUint8)
  let q = astype(j, dtUint8)
  let m = a > b
  let z = complex(a, b)
  put "float32: f + g", n, f + g
  put "float32: f * g", n, f * g
  put "float32: f / g", n, f / g
  put "float32: f < g", n, f < g
  put "float32: sqrt(f)", n, sqrt(f)
  put "float32: exp(f)", n, exp(f)
  put "float32: sum(f)", n, sum(f)
  put "float32: max(f)", n, max(f)
  put "float32: sort(f)", n, sort(f)
  put "int64: i + j", n, i + j
  put "int64: i * j", n, i * j
  put "int64: i // j", n, i // j
  put "int64: i % j", n, i % j
  put "int64: i < j", n, i < j
  put "int64: sum(i)", n, sum(i)
  put "int64: max(i)", n, max(i)
  put "int64: sort(i)", n, sort(i)
  put "int32: k + l", n, k + l
  put "int32: sum(k)", n, sum(k)
  put "uint8: p + q", n, p + q
  put "uint8: p < q", n, p < q
  put "uint8: sum(p)", n, sum(p)
  put "bool: sum(m)", n, sum(m)
  put "complex128: z + z", n, z + z
  put "complex128: z * z", n, z * z
  put "complex128: z / z", n, z / z
  put "complex128: abs(z)", n, abs(z)
  put "complex128: conj(z)", n, conj(z)
  put "complex128: exp(z)", n, exp(z)
  put "complex128: sqrt(z)", n, sqrt(z)
  put "complex128: sum(real(z) + imag(z))", n, sum(real(z) + imag(z))
  put "float64 to float32", n, astype(a, dtFloat32)
  put "float32 to float64", n, astype(f, dtFloat64)
  put "float64 to int64", n, astype(a, dtInt64)
  put "int64 to float64", n, astype(i, dtFloat64)
  put "uint8 to float64", n, astype(p, dtFloat64)
  put "bool to int64", n, astype(m, dtInt64)

proc views(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let wide = rng.uniform(0.5, 2.0, 2 * n)
  let v = wide[0 .. _ | 2]
  let back = flip(a)
  let t = reshape(a, @[-1, 10])
  let row = t[0]
  let column = t[_, 0 .. 0]
  put "v + v", n, v + v
  put "sum(v)", n, sum(v)
  put "sqrt(v)", n, sqrt(v)
  put "back + a", n, back + a
  put "t.T + t.T", n, t.T + t.T
  put "copy(t.T)", n, copy(t.T)
  put "sum(t.T, axis = 0)", n, sum(t.T, axis = 0)
  put "t - row", n, t - row
  put "t - column", n, t - column

proc formulas(n: int) {.canFail.} =
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let c = rng.uniform(0.5, 2.0, n)
  let s = rng.uniform(-2.0, 2.0, n)
  let y = sign(rng.uniform(-1.0, 1.0, n))
  # two rows more, so that a column of the smallest table is not one number
  let t = reshape(rng.uniform(0.5, 2.0, n + 20), @[-1, 10])
  let centres = reshape(rng.uniform(0.5, 2.0, 50), @[5, 10])
  put "a + b * c", n, a + b * c
  put "standardise", n, (t - mean(t, axis = 0)) / std(t, axis = 0)
  put "softmax", n, exp(t) / sum(exp(t), axis = 1, keepdims = true)
  put "logistic loss", n, sum(logaddexp(asarray(0.0), -y * s)) / float(n)
  put "gaussian", n, exp(-0.5 * square((s - 0.1) / 0.7)) / 1.7546
  put "distances", n, sqrt(sum(square(expandDims(t, 1) - centres), axis = 2))

proc product(n: int) {.canFail.} =
  ## Here the size is a side, and an item is one multiplication and one addition.
  let rng = randomState(1)
  let s = reshape(rng.uniform(0.5, 2.0, n * n), @[n, n])
  let r = reshape(rng.uniform(0.5, 2.0, n * n), @[n, n])
  let x = rng.uniform(0.5, 2.0, n)
  let f = astype(s, dtFloat32)
  let cube = n * n * n
  put "matmul(s, r)", cube, matmul(s, r)
  put "matmul(s.T, r)", cube, matmul(s.T, r)
  put "float32: matmul(f, f)", cube, matmul(f, f)
  put "tensordot(s, r, axes = 1)", cube, tensordot(s, r, axes = 1)
  put "matmul(s, x)", n * n, matmul(s, x)
  put "vecdot(s, r)", n * n, vecdot(s, r)
  put "s + s.T", n * n, s + s.T
  put "outer(x, x)", n * n, outer(x, x)
  put "vectorNorm(s)", n * n, vectorNorm(s)
  put "vectorNorm(s, axis = 1)", n * n, vectorNorm(s, axis = 1)
  put "matrixNorm(s, ord = 1)", n * n, matrixNorm(s, ord = 1)
  put "matrixPower(s / n, 3)", 2 * cube, matrixPower(s / float(n), 3)
  put "trace(s)", n, trace(s)
  put "cross(s[_, 0 .. 2], r[_, 0 .. 2])", 3 * n, cross(s[_, 0 .. 2], r[_, 0 .. 2])

proc decompositions(n: int) {.canFail.} =
  ## The size is a side, and an item a cube of it, as in the product. A vector may point either way (decision 0092), so what is
  ## summed is what has one right answer: the values, or the numbers without their signs.
  let rng = randomState(1)
  let s = reshape(rng.uniform(0.5, 2.0, n * n), @[n, n])
  let h = s + s.T
  let cube = n * n * n
  put "qr(s)", cube, abs(qr(s).R)
  put "eigh(h)", cube, eigh(h).eigenvalues
  put "eigvalsh(h)", cube, eigvalsh(h)
  put "svd(s)", cube, svd(s).S
  put "svdvals(s)", cube, svdvals(s)
  put "eig(s)", cube, abs(eig(s).eigenvalues)
  put "eigvals(s)", cube, abs(eigvals(s))
  put "pinv(s)", cube, pinv(s)
  let p = matmul(s, s.T) + eye(n) * float(n)
  put "solve(p, x)", cube, solve(p, s[_, 0])
  put "solve(p, s)", cube, solve(p, s)
  put "inv(p)", cube, inv(p)
  put "slogdet(p)", cube, slogdet(p).logabsdet
  put "det(p / n)", cube, det(p / float(n))
  put "cholesky(p)", cube, cholesky(p)
  put "matrixRank(s)", cube, matrixRank(s)

proc transforms(n: int) {.canFail.} =
  ## One signal of `n` numbers, and `n` numbers as a table of ten columns.
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let z = complex(a, rng.uniform(0.5, 2.0, n))
  let t = reshape(a, [-1, 10])
  let w = reshape(z, [-1, 10])
  put "fft(z)", n, fft(z)
  put "ifft(z)", n, ifft(z)
  put "rfft(a)", n, rfft(a)
  put "irfft(z, n)", n, irfft(z, n)
  put "hfft(z, n)", n, hfft(z, n)
  put "ihfft(a)", n, ihfft(a)
  put "fft(w)", n, fft(w)
  put "rfft(t)", n, rfft(t)
  put "fftn(w)", n, fftn(w)
  put "ifftn(w)", n, ifftn(w)
  put "rfftn(t)", n, rfftn(t)
  put "irfftn(w)", n, irfftn(w)
  put "fftfreq(n)", n, abs(fftfreq(n))
  put "rfftfreq(n)", n, rfftfreq(n)
  put "fftshift(a)", n, fftshift(a)
  put "ifftshift(a)", n, ifftshift(a)

proc calls(n: int) {.canFail.} =
  ## What takes the same time whatever the size: views and single numbers. An item is a call.
  let rng = randomState(1)
  let t = reshape(rng.uniform(0.5, 2.0, 12), @[3, 4])
  put "t[1]", 1, t[1]
  put "t[1, 2]", 1, t[1, 2]
  put "t[_, 1]", 1, t[_, 1]
  put "t[0 .. 1, 1 .. 2]", 1, t[0 .. 1, 1 .. 2]
  put "t.T", 1, t.T
  put "diagonal(t)", 1, diagonal(t)
  put "reshape(t, [4, 3])", 1, reshape(t, @[4, 3])
  put "flip(t)", 1, flip(t)
  put "expandDims(t, 0)", 1, expandDims(t, 0)
  put "squeeze(t[0 .. 0], 0)", 1, squeeze(t[0 .. 0], 0)
  put "moveaxis(t, 0, 1)", 1, moveaxis(t, 0, 1)
  put "permuteDims(t, [1, 0])", 1, permuteDims(t, @[1, 0])
  put "broadcastTo(t, [2, 3, 4])", 1, broadcastTo(t, @[2, 3, 4])
  put "broadcastArrays(t, t[1])", 1, broadcastArrays([t, t[1]])[1]
  put "meshgrid(t[0], t[1])", 1, meshgrid([t[0], t[1]])[1]
  put "unstack(t)", 1, unstack(t)[2]
  putOnly "item(t, [1, 2])", 1, (if item(t, [1, 2]).f > 0.0: kept += 1)
  putOnly "empty(10)", 1, (kept += ndim(empty(10)))
  put "asarray of ten numbers", 1, asarray(@[1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0])

proc curves(n: int) {.canFail.} =
  ## Ten typical operations, at five sizes.
  let rng = randomState(1)
  let a = rng.uniform(0.5, 2.0, n)
  let b = rng.uniform(0.5, 2.0, n)
  let f = astype(a, dtFloat32)
  let m = rng.uniform(-1.0, 1.0, n) > 0.0
  let x = rng.permutation(n)
  let few = astype(rng.randint(0, 100, n), dtFloat64)
  let t = reshape(a, @[-1, 10])
  put "a + b", n, a + b
  put "exp(a)", n, exp(a)
  put "sum(a)", n, sum(a)
  put "float32: sum(f)", n, sum(f)
  put "cumulativeSum(a)", n, cumulativeSum(a)
  put "a[m]", n, a[m]
  put "a[x]", n, a[x]
  put "sort(a)", n, sort(a)
  put "uniqueValues(few)", n, uniqueValues(few)
  put "softmax", n, exp(t) / sum(exp(t), axis = 1, keepdims = true)

proc number(s: string): int =
  result = 0
  for c in s: result = result * 10 + (ord(c) - ord('0'))

proc run() {.canFail.} =
  case group
  of "elementwise": elementwise(size)
  of "comparisons": comparisons(size)
  of "reductions": reductions(size)
  of "picking": picking(size)
  of "sorting": sorting(size)
  of "making": making(size)
  of "dtypes": dtypes(size)
  of "views": views(size)
  of "formulas": formulas(size)
  of "product": product(size)
  of "decompositions": decompositions(size)
  of "transforms": transforms(size)
  of "calls": calls(size)
  of "curves": curves(size)
  of "backend": echo name(defaultBackend)   # which one the program times: run.py asks before it starts
  else: quit("no group " & group)

proc main() {.canFail.} =
  size = number(paramStr(1))
  group = paramStr(2)
  rounds = if paramCount() >= 3: number(paramStr(3)) else: 5
  run()

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: quit(e.msg)
else: main()
if kept < 0: quit("nothing was kept")
