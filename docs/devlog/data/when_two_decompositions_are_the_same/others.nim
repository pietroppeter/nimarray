## How the tests of other projects would judge an answer: the same comparisons with the same limits, written
## again in Nim from their sources (the post links the lines), so that they can be asked about our tables and our wrong
## answers. Each was written for the few tables its own project tests, mostly random ones, and is right for those.
import ../../../../tools/[referee, decompositions]

type Told* = enum
  passes, fails

proc number(a: RefArray; k: int): (float, float) =
  if isComplexDtype(a.dtype): (a.f[2 * k], a.f[2 * k + 1]) else: (a.f[k], 0.0)

type Plain = object           ## one table of numbers, row after row, always complex
  rows, cols: int
  at: seq[(float, float)]

proc plain(a: RefArray; k, rows, cols: int): Plain =
  result = Plain(rows: rows, cols: cols)
  for j in 0 ..< rows * cols: result.at.add number(a, k * rows * cols + j)

proc `*`(a, b: Plain): Plain =
  result = Plain(rows: a.rows, cols: b.cols)
  for i in 0 ..< a.rows:
    for j in 0 ..< b.cols:
      var t = (0.0, 0.0)
      for k in 0 ..< a.cols:
        let (x, y) = (a.at[i * a.cols + k], b.at[k * b.cols + j])
        t[0] += x[0] * y[0] - x[1] * y[1]
        t[1] += x[0] * y[1] + x[1] * y[0]
      result.at.add t

proc over(a: Plain): Plain =
  result = Plain(rows: a.cols, cols: a.rows)
  for j in 0 ..< a.cols:
    for i in 0 ..< a.rows: result.at.add (a.at[i * a.cols + j][0], -a.at[i * a.cols + j][1])

proc times(a: Plain; s: RefArray; k: int): Plain =
  result = a
  for i in 0 ..< a.rows:
    for j in 0 ..< a.cols:
      let v = s.f[k * a.cols + j]
      result.at[i * a.cols + j] = (a.at[i * a.cols + j][0] * v, a.at[i * a.cols + j][1] * v)

proc eye(n: int): Plain =
  result = Plain(rows: n, cols: n)
  for i in 0 ..< n:
    for j in 0 ..< n: result.at.add (if i == j: (1.0, 0.0) else: (0.0, 0.0))

proc near(got, want: Plain; relative, absolute: float): bool =
  ## NumPy's assert_allclose: every number by itself, within a part of its own size plus a fixed distance.
  for k in 0 ..< got.at.len:
    let d = abs(got.at[k][0] - want.at[k][0]) + abs(got.at[k][1] - want.at[k][1])
    if not (d <= absolute + relative * (abs(want.at[k][0]) + abs(want.at[k][1]))): return false
  true

proc partOf(got: seq[RefArg]; name: string): RefArray =
  for g in got:
    if g.name == name: return g.arr

proc sameShapes(c: RefCase; got: seq[RefArg]): bool =
  for want in c.answers:
    let g = partOf(got, want.name)
    if g.dtype != want.arr.dtype or g.shape != want.arr.shape: return false
  true

proc standard*(c: RefCase; got: seq[RefArg]): Told =
  ## array-api-tests: dtypes and shapes, and for `svd` the order of the values.
  if not sameShapes(c, got): return fails
  if c.function == "svd":
    let s = partOf(got, "S")
    let n = s.shape[^1]
    for k in 0 ..< s.f.len:
      if k mod max(n, 1) != 0 and not (s.f[k - 1] >= s.f[k]): return fails
  passes

template eachTable(c: RefCase; body: untyped) =
  let x {.inject.} = arrayArg(c, "x")
  let m {.inject.} = x.shape[^2]
  let n {.inject.} = x.shape[^1]
  var many = 1
  for d in x.shape[0 .. ^3]: many *= d
  for k {.inject.} in 0 ..< many:
    let a {.inject.} = plain(x, k, m, n)
    body

proc numpy*(c: RefCase; got: seq[RefArg]): Told =
  ## numpy/linalg/tests/test_linalg.py: `a v` and `v w` for `eigh`, with the values to twelve decimals; `u s vh` for `svd`. Each number within
  ## 1e-11 of its own size (1e-5 for float32).
  if not sameShapes(c, got): return fails
  let single = isSingle(arrayArg(c, "x").dtype)
  let relative = if single: 1e-5 else: 1e-11
  result = passes
  if c.function == "eigh":
    let w = partOf(got, "eigenvalues")
    for k, v in answer(c, "eigenvalues").f:
      if not (abs(w.f[k] - v) < 1.5 * (if single: 1e-6 else: 1e-12)): return fails
    eachTable(c):
      let v = plain(partOf(got, "eigenvectors"), k, n, n)
      if not near(a * v, times(v, w, k), relative, 0.0): return fails
  else:
    eachTable(c):
      let u = plain(partOf(got, "U"), k, m, min(m, n))
      let vh = plain(partOf(got, "Vh"), k, min(m, n), n)
      if not near(a, times(u, partOf(got, "S"), k) * vh, relative, 0.0): return fails

proc scipy*(c: RefCase; got: seq[RefArg]): Told =
  ## scipy/linalg/tests/test_decomp.py: `a v - v w` within 1000 epsilons for `eigh`; right angles and the product to six
  ## decimals for `svd`. Fixed distances, whatever the size of the table.
  if not sameShapes(c, got): return fails
  result = passes
  if c.function == "eigh":
    let eps = if isSingle(arrayArg(c, "x").dtype): 1.1920928955078125e-07 else: 2.220446049250313e-16
    eachTable(c):
      let v = plain(partOf(got, "eigenvectors"), k, n, n)
      if not near(a * v, times(v, partOf(got, "eigenvalues"), k), 0.0, 1000 * eps): return fails
  else:
    eachTable(c):
      let r = min(m, n)
      let u = plain(partOf(got, "U"), k, m, r)
      let vh = plain(partOf(got, "Vh"), k, r, n)
      if not near(over(u) * u, eye(r), 0.0, 1.5e-6) or not near(vh * over(vh), eye(r), 0.0, 1.5e-6) or
         not near(times(u, partOf(got, "S"), k) * vh, a, 0.0, 1.5e-6): return fails

proc ours*(c: RefCase; got: seq[RefArg]): Told =
  if judge(c, got).ok: passes else: fails

proc comparable*(c: RefCase): bool =
  ## The tables the tests above can be asked about: symmetric as a whole, finite, the short form of an `svd`.
  if c.function notin ["eigh", "svd"] or c.label in ["only-the-lower-half", "holds-inf", "holds-nan"]: return false
  not (c.function == "svd" and arg(c, "full_matrices").boolValue)
