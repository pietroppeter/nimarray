## The decompositions of the standard's linalg extension: a table written as the product of simpler ones. `qr`,
## `eigh`, `svd`, `eig` and `cholesky`, the values alone (`eigvalsh`, `svdvals`, `eigvals`), what stands on singular values: `pinv` and
## `matrixRank`, and what stands on two triangles: `solve`, `inv`, `det` and `slogdet`. Two more, `solveTriangular` and `choSolve`, are SciPy's: the standard
## has `cholesky`, and nothing to solve with what it gives (decision 0111).
##
## They are plain Nim, the same on every backend and on the three targets: the numbers leave the backend, `factors.nim`, `schur.nim` and
## `systems.nim` work on them, and the answer goes back. A table is the last two axes of an array, and an array with more axes is a stack of
## tables, each decomposed by itself. Whole numbers are taken as `float64`, as NumPy does, and `float32` is computed with `float64`
## and rounded at the end.
##
## **A decomposition has more than one right answer** (decision 0092): a vector may point either way, and equal values leave the
## choice of a whole plane. So the vectors here are not NumPy's number by number, and may differ between two versions
## of narry. What holds is what the decomposition says: the parts give the table back. The eigenvalues and the singular
## values are NumPy's, within rounding.
import dtypes, values, shapes, backend, functions, factors, schur, systems, defaults
import compat/[rows, failing, handing]
from std/math import sqrt, ln, round
include compat/canfail

# ---- Decompositions

type
  Stack = object
    ## The tables of an array, out of its backend.
    v: Values
    dtype: DType
    backend: Backend
    lead: seq[int]
    rows, cols, w, count: int
    finite: bool

proc stackOf(x: Array; name: string; square: bool): Stack {.canFail.} =
  let s = shape(x)
  if s.len < 2: fail(name & " wants a table, or a stack of tables: this array has " & $s.len & " axes")
  let kept = dtype(x)
  let working = if isRealFloat(kept) or isComplex(kept): kept else: fitted(dtFloat64, backend(x))
  hand(result, Stack(v: values(astype(x, working, copy = false)), dtype: working, backend: backend(x), lead: @[],
                     rows: s[s.len - 2], cols: s[s.len - 1], w: (if isComplex(working): 2 else: 1), count: 1, finite: true))
  if square and result.rows != result.cols:
    fail(name & " wants a square table: this one has " & $result.rows & " rows and " & $result.cols & " columns")
  var k = 0
  while k < s.len - 2:
    result.lead.add s[k]
    result.count = result.count * s[k]
    k = k + 1
  for x in result.v.f:
    if x - x != 0.0: result.finite = false

proc tableAt(s: Stack; k: int; by: var float): Grid =
  ## Table `k`, divided by a power of two, `by`, that brings its largest number near one: no digit changes, and no
  ## square of a number of it is infinite, or nothing.
  hand(result, newGrid(s.rows, s.cols, s.w))
  let n = s.rows * s.cols * s.w
  var top = 0.0
  var j = 0
  while j < n:
    let x = s.v.f[k * n + j]
    result.at[j] = x
    if x > top: top = x
    if -x > top: top = -x
    j = j + 1
  by = 1.0
  if top > 0.0 and s.finite:
    while top >= 2.0:
      top = top * 0.5
      by = by * 2.0
    while top < 1.0:
      top = top * 2.0
      by = by * 0.5
    j = 0
    while j < n:
      result.at[j] = result.at[j] / by
      j = j + 1

proc widened(a: Grid): Grid =
  ## A real table as a complex one.
  hand(result, newGrid(a.rows, a.cols, 2))
  var k = 0
  while k < a.at.len:
    result.at[2 * k] = a.at[k]
    k = k + 1

proc part(s: Stack; dtype: DType; last: seq[int]): Values =
  ## An answer to fill: the stack's leading axes, then `last`.
  var shape = s.lead
  for n in last: shape.add n
  result = emptyValues(dtype, shape)

proc put(v: var Values; g: Grid; by: float) =
  for x in g.at: v.f.add x * by

proc put(v: var Values; numbers: seq[float]; by: float) =
  for x in numbers: v.f.add x * by

proc notNumbers(v: var Values) =
  ## Fills an answer with NaN: what there is to say of a table that holds one.
  let n = size(v.shape) * (if isComplex(v.dtype): 2 else: 1)
  v.f = @[]
  var k = 0
  while k < n:
    v.f.add NaN
    k = k + 1

proc qr*(x: Array; mode: string = "reduced"): tuple[Q, R: Array] {.canFail.} =
  ## A table as the product of `Q`, whose columns have length one and stand at right angles, and `R`, which is zero
  ## under its diagonal: the standard's `qr`. With `mode = "reduced"` `Q` has as many columns as the smaller side of
  ## the table; with `"complete"` it is square. The signs are free: a column of `Q` and its row of `R` may both change theirs.
  ## A table that holds a NaN or an infinity gives NaN, as in NumPy.
  ##
  ## ```nim
  ## let a = asarray(@[@[3.0, 1.0], @[4.0, 2.0]])
  ## let (q, r) = qr(a)
  ## echo round(abs(r) * 1000.0) / 1000.0
  ## echo round(matmul(q, r) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [[5.0, 2.2], [0.0, 0.4]]
  ## [[3.0, 1.0], [4.0, 2.0]]
  ## ```
  if mode != "reduced" and mode != "complete": fail("qr: mode is \"reduced\" or \"complete\", not \"" & mode & "\"")
  let s = stackOf(x, "qr", false)
  let inner = if mode == "complete": s.rows else: min(s.rows, s.cols)
  var qs = part(s, s.dtype, @[s.rows, inner])
  var rs = part(s, s.dtype, @[inner, s.cols])
  if not s.finite:
    notNumbers(qs)
    notNumbers(rs)
  else:
    var k = 0
    while k < s.count:
      var by = 1.0
      let a = tableAt(s, k, by)
      var q = newGrid(0, 0, s.w)
      var r = newGrid(0, 0, s.w)
      qrOf(a, mode == "complete", q, r)
      put(qs, q, 1.0)
      put(rs, r, by)
      k = k + 1
  result = (Q: asarray(qs, s.backend), R: asarray(rs, s.backend))

proc symmetric(x: Array; name: string; vectors: bool): tuple[eigenvalues, eigenvectors: Array] {.canFail.} =
  let s = stackOf(x, name, true)
  var ws = part(s, realDType(s.dtype), @[s.rows])
  var vs = part(s, s.dtype, @[s.rows, s.rows])
  if not s.finite:
    notNumbers(ws)
    notNumbers(vs)
  else:
    var k = 0
    while k < s.count:
      var by = 1.0
      let a = tableAt(s, k, by)
      var w: seq[float] = @[]
      var v = newGrid(0, 0, s.w)
      eighOf(a, vectors, w, v)
      put(ws, w, by)
      if vectors: put(vs, v, 1.0)
      k = k + 1
  let values = asarray(ws, s.backend)
  result = (eigenvalues: values, eigenvectors: (if vectors: asarray(vs, s.backend) else: values))

proc eigh*(x: Array): tuple[eigenvalues, eigenvectors: Array] {.canFail.} =
  ## The eigenvalues of a symmetric table (for complex numbers: one equal to its conjugate transpose), the smallest first,
  ## and its eigenvectors, one in each column: the standard's `eigh`. The table times a column is that column times
  ## its value. Only the lower half of the table is read, as in NumPy. A vector may point either way, and
  ## vectors of equal values may be any pair at right angles in their plane (decision 0092).
  ##
  ## ```nim
  ## let a = asarray(@[@[2.0, 1.0], @[1.0, 2.0]])
  ## let e = eigh(a)
  ## echo round(e.eigenvalues * 1000.0) / 1000.0
  ## echo round(abs(e.eigenvectors) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [1.0, 3.0]
  ## [[0.707, 0.707], [0.707, 0.707]]
  ## ```
  result = symmetric(x, "eigh", true)

proc eigvalsh*(x: Array): Array {.canFail.} =
  ## The eigenvalues of a symmetric table, the smallest first, without its eigenvectors, which is faster: the standard's `eigvalsh`.
  ##
  ## ```nim
  ## echo round(eigvalsh(asarray(@[@[2.0, 1.0], @[1.0, 2.0]])) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [1.0, 3.0]
  ## ```
  result = symmetric(x, "eigvalsh", false).eigenvalues

proc singular(x: Array; name: string; vectors, full: bool): tuple[U, S, Vh: Array] {.canFail.} =
  let s = stackOf(x, name, false)
  if not s.finite: fail(name & ": the table holds a NaN or an infinity")
  let small = min(s.rows, s.cols)
  var us = part(s, s.dtype, @[s.rows, (if full: s.rows else: small)])
  var ss = part(s, realDType(s.dtype), @[small])
  var vs = part(s, s.dtype, @[(if full: s.cols else: small), s.cols])
  var k = 0
  while k < s.count:
    var by = 1.0
    let a = tableAt(s, k, by)
    var values: seq[float] = @[]
    var u = newGrid(0, 0, s.w)
    var vh = newGrid(0, 0, s.w)
    svdOf(a, vectors, full, values, u, vh)
    put(ss, values, by)
    if vectors:
      put(us, u, 1.0)
      put(vs, vh, 1.0)
    k = k + 1
  let stretch = asarray(ss, s.backend)
  result = (U: (if vectors: asarray(us, s.backend) else: stretch), S: stretch,
            Vh: (if vectors: asarray(vs, s.backend) else: stretch))

proc svd*(x: Array; fullMatrices: bool = true): tuple[U, S, Vh: Array] {.canFail.} =
  ## The singular value decomposition: any table as a turn, `Vh`, a stretch along the axes, `S`, and another turn, `U`.
  ## The standard's `svd`. `S` has the singular values, the largest first, none below zero. With `fullMatrices = false` `U` and `Vh`
  ## have only the vectors that go with a value; otherwise they are square. A pair of vectors may change sign together (decision 0092). Fails for a
  ## table that holds a NaN or an infinity, as NumPy does.
  ##
  ## ```nim
  ## let a = asarray(@[@[3.0, 0.0], @[4.0, 5.0], @[0.0, 0.0]])
  ## let d = svd(a, fullMatrices = false)
  ## echo round(d.S * 1000.0) / 1000.0, " ", shape(d.U), " ", shape(d.Vh)
  ## echo round(matmul(d.U * d.S, d.Vh) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [6.708, 2.236] @[3, 2] @[2, 2]
  ## [[3.0, 0.0], [4.0, 5.0], [0.0, 0.0]]
  ## ```
  result = singular(x, "svd", true, fullMatrices)

proc svdvals*(x: Array): Array {.canFail.} =
  ## The singular values of a table, the largest first, without the vectors, which is faster: the standard's `svdvals`.
  ##
  ## ```nim
  ## echo round(svdvals(asarray(@[@[3.0, 0.0], @[4.0, 5.0]])) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [6.708, 2.236]
  ## ```
  result = singular(x, "svdvals", false, false).S

proc general(x: Array; name: string; vectors: bool): tuple[eigenvalues, eigenvectors: Array] {.canFail.} =
  let s = stackOf(x, name, true)
  if not s.finite: fail(name & ": the table holds a NaN or an infinity")
  let n = s.rows
  let complexDType = if s.dtype == dtFloat32 or s.dtype == dtComplex64: dtComplex64 else: dtComplex128
  var ws = part(s, complexDType, @[n])
  var vs = part(s, complexDType, @[n, n])
  var k = 0
  while k < s.count:
    var by = 1.0
    let a = tableAt(s, k, by)
    var w: seq[float] = @[]
    var sizes: seq[float] = @[]
    var v = newGrid(0, 0, 2)
    eigOf(a, vectors, w, sizes, v)
    if s.w == 1:
      # A real table has real eigenvalues, or pairs of conjugates. The walk is in complex numbers, and leaves a real one with an imaginary
      # part of a few roundings: that dust is swept, and so is the dust of its vector, whose largest number is real already. A rounding is
      # one of the part of the table that the value was found in, once balanced: beside the whole table a small pair would be swept too.
      var j = 0
      while j < n:
        if abs(w[2 * j + 1]) <= 4.0 * 2.220446049250313e-16 * float(n) * sizes[j]:
          w[2 * j + 1] = 0.0
          if vectors:
            var length = 0.0
            var i = 0
            while i < n:
              v.at[2 * (i * n + j) + 1] = 0.0
              length = length + v.at[2 * (i * n + j)] * v.at[2 * (i * n + j)]
              i = i + 1
            length = sqrt(length)
            i = 0
            while i < n:
              if length > 0.0: v.at[2 * (i * n + j)] = v.at[2 * (i * n + j)] / length
              i = i + 1
        j = j + 1
    put(ws, w, by)
    if vectors: put(vs, v, 1.0)
    k = k + 1
  let values = asarray(ws, s.backend)
  result = (eigenvalues: values, eigenvectors: (if vectors: asarray(vs, s.backend) else: values))

proc eig*(x: Array): tuple[eigenvalues, eigenvectors: Array] {.canFail.} =
  ## The eigenvalues and eigenvectors of any square table: the standard's `eig`. A table that is not symmetric can turn as well as stretch, so
  ## the answers are complex numbers, always, also when every eigenvalue turns out real. The table times a column of `eigenvectors` is
  ## that column times its value. The values come in no order. A vector has length one and its largest number is real and above zero; for equal
  ## values the choice is free (decision 0092). For a symmetric table `eigh` is faster, gives real numbers, and puts them in order. Fails for a
  ## table that holds a NaN or an infinity, as NumPy does.
  ##
  ## ```nim
  ## let turn = asarray(@[@[0.0, -1.0], @[1.0, 0.0]])        # a quarter turn stretches no direction
  ## let e = eig(turn)
  ## echo round(sort(imag(e.eigenvalues)) * 1000.0) / 1000.0, " ", sum(abs(real(e.eigenvalues)))
  ## echo round(abs(matmul(astype(turn, dtComplex128), e.eigenvectors) - e.eigenvectors * e.eigenvalues) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [-1.0, 1.0] 0.0
  ## [[0.0, 0.0], [0.0, 0.0]]
  ## ```
  result = general(x, "eig", true)

proc eigvals*(x: Array): Array {.canFail.} =
  ## The eigenvalues of any square table, without its eigenvectors, which is faster: the standard's `eigvals`. Complex numbers, in no order.
  ##
  ## ```nim
  ## let a = asarray(@[@[2.0, 0.0], @[1.0, 3.0]])
  ## echo sort(real(eigvals(a))), " ", name(dtype(eigvals(a)))
  ## ```
  ## ```text
  ## [2.0, 3.0] complex128
  ## ```
  result = general(x, "eigvals", false).eigenvalues

# ---- What stands on singular values

proc floor(x: Array; rtol: float; given: bool): float {.canFail.} =
  ## The part of the largest singular value under which a value counts as zero: the standard's default is the epsilon of
  ## the dtype times the larger side of the table.
  if given: return rtol
  let s = shape(x)
  let d = dtype(x)
  let eps = if d == dtFloat32 or d == dtComplex64: 1.1920928955078125e-07 else: 2.220446049250313e-16
  result = eps * float(max(s[s.len - 2], s[s.len - 1]))

proc counted(x: Array; rtol: float; given: bool): Array {.canFail.} =
  let s = svdvals(x)
  let n = shape(s)
  if n[n.len - 1] == 0: return zeros(n[0 ..< n.len - 1], fitted(dtInt64, backend(x)), backend(x))
  let least = multiply(max(s, n.len - 1, true), asarray(floor(x, rtol, given), dtype(s), backend(x)))
  result = countNonzero(greater(s, least), n.len - 1)

proc matrixRank*(x: Array): Array {.canFail.} =
  ## How many directions a table really has: the number of its singular values that are not nothing beside the largest. The
  ## standard's `matrix_rank`. With `rtol`, a value counts when it is more than `rtol` times the largest; without, `rtol` is the
  ## epsilon of the dtype times the larger side of the table.
  ##
  ## ```nim
  ## echo matrixRank(asarray(@[@[1.0, 2.0], @[2.0, 4.0]])), " ", matrixRank(eye(3))
  ## echo matrixRank(asarray(@[@[1.0, 0.0], @[0.0, 0.001]]), rtol = 0.01)
  ## ```
  ## ```text
  ## 1 3
  ## 1
  ## ```
  result = counted(x, 0.0, false)

proc matrixRank*(x: Array; rtol: float): Array {.canFail.} =
  result = counted(x, rtol, true)

proc inverted(x: Array; rtol: float; given: bool): Array {.canFail.} =
  let d = svd(x, fullMatrices = false)
  let n = shape(d.S)
  let last = n.len - 1
  var turned = shape(x)
  let rows = turned[turned.len - 2]
  turned[turned.len - 2] = turned[turned.len - 1]
  turned[turned.len - 1] = rows
  if n[last] == 0: return zeros(turned, dtype(d.U), backend(x))
  let least = multiply(max(d.S, last, true), asarray(floor(x, rtol, given), dtype(d.S), backend(x)))
  let one = asarray(1.0, dtype(d.S), backend(x))
  let kept = greater(d.S, least)
  let back = where(kept, divide(one, where(kept, d.S, one)), zerosLike(d.S))
  let v = matrixTranspose(conj(d.Vh))
  result = matmul(multiply(v, expandDims(back, last)), matrixTranspose(conj(d.U)))

proc pinv*(x: Array): Array {.canFail.} =
  ## The pseudo-inverse of a table: for a square table that has an inverse, that inverse; for any other, the table that comes
  ## nearest to one, which solves a least squares problem. The standard's `pinv`. It is made from the singular value decomposition, with
  ## the values that are nothing beside the largest left out: those below `rtol` times the largest (without `rtol`: the epsilon of the
  ## dtype times the larger side of the table).
  ##
  ## ```nim
  ## let a = asarray(@[@[1.0, 2.0], @[3.0, 4.0], @[5.0, 6.0]])
  ## echo shape(pinv(a)), " ", round(matmul(pinv(a), a) * 1000.0) / 1000.0 + 0.0
  ## ```
  ## ```text
  ## @[2, 3] [[1.0, 0.0], [0.0, 1.0]]
  ## ```
  result = inverted(x, 0.0, false)

proc pinv*(x: Array; rtol: float): Array {.canFail.} =
  result = inverted(x, rtol, true)

# ---- Systems of equations

proc needsAnInverse(name: string; s: Stack; k: int) {.canFail.} =
  var which = ""
  if s.count > 1: which = " (table " & $k & " of the stack)"
  fail(name & ": the table has no inverse" & which & ": one of its rows is a sum of multiples of the others, so a system has no answer or many. " &
       "`pinv` gives the nearest thing to an inverse")

type
  Sides = object
    ## A stack of tables and one of right sides, broadcast with each other: what every solver below takes apart in the same way.
    s: Stack                      ## the tables
    b: Values                     ## the right sides
    dtype: DType                  ## of the answer
    n, m, w, count: int           ## rows, right sides in each table of them, floats in a number, tables in the answer
    lead, tables, sides, last: seq[int]

proc sidesOf(x1, x2: Array; name: string): Sides {.canFail.} =
  let bs = shape(x2)
  if bs.len == 0: fail(name & ": the right side is one number: it takes a row of them, or a table")
  hand(result, Sides(s: stackOf(x1, name, true), b: emptyValues(dtFloat64, @[0]), dtype: dtFloat64, n: 0, m: 1, w: 1, count: 1,
                     lead: @[], tables: @[], sides: @[], last: @[]))
  let n = result.s.rows
  let one = bs.len == 1
  let given = if one: bs[0] else: bs[bs.len - 2]
  if given != n:
    fail(name & ": the table has " & $n & " rows and the right side " & $given & ": each equation wants one")
  result.n = n
  if not one: result.m = bs[bs.len - 1]
  let kept = dtype(x2)
  result.dtype = resultType(result.s.dtype, (if isRealFloat(kept) or isComplex(kept): kept else: fitted(dtFloat64, backend(x1))))
  if isComplex(result.dtype): result.w = 2
  hand(result.b, values(astype(x2, result.dtype, copy = false)))
  var sideLead: seq[int] = @[]
  var k = 0
  while k < bs.len - 2:
    sideLead.add bs[k]
    k = k + 1
  let lead = broadcastShapes(result.s.lead, sideLead)
  var fits = true
  result.tables = broadcastStrides(result.s.lead, rowStrides(result.s.lead), lead, fits)
  result.sides = broadcastStrides(sideLead, rowStrides(sideLead), lead, fits)
  result.last = lead
  result.last.add n
  if not one: result.last.add result.m
  result.count = size(lead)
  result.lead = lead

proc placed(q: Sides; k: int; table, side: var int) =
  ## Which table and which right side answer `k` is made of.
  table = 0
  side = 0
  var left = k
  var axis = q.lead.len - 1
  while axis >= 0:
    let i = left mod q.lead[axis]
    left = left div q.lead[axis]
    table = table + i * q.tables[axis]
    side = side + i * q.sides[axis]
    axis = axis - 1

proc sideAt(q: Sides; side: int): Grid =
  hand(result, newGrid(q.n, q.m, q.w))
  let many = q.n * q.m * q.w
  var j = 0
  while j < many:
    result.at[j] = q.b.f[side * many + j]
    j = j + 1

proc solve*(x1, x2: Array): Array {.canFail.} =
  ## The `x` for which `x1 ∙ x` is `x2`: a system of equations, one in each row of the square table `x1`. The standard's `solve`. `x2` with
  ## one axis is one right side; with more, its last two axes are a table with a right side in each column, and the axes before
  ## them broadcast with those of `x1`. It is faster than `inv(x1) ∙ x2`, and loses fewer digits. Fails for a table that has no inverse.
  ## With a table that almost has none, many digits of the answer are lost: `matrixNorm(x1, ord = 2) / matrixNorm(x1, ord = -2)` says how many times larger
  ## than a rounding the error may be.
  ##
  ## ```nim
  ## # two coffees and a cake are 7, a coffee and three cakes are 11
  ## let orders = asarray([[2.0, 1.0], [1.0, 3.0]])
  ## let prices = solve(orders, asarray([7.0, 11.0]))
  ## echo round(prices * 1000.0) / 1000.0, " ", round(orders ∙ prices * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## [2.0, 3.0] [7.0, 11.0]
  ## ```
  let q = sidesOf(x1, x2, "solve")
  var xs = emptyValues(q.dtype, q.last)
  var known = -1
  var by = 1.0
  var f = triangles(newGrid(0, 0, q.w))
  var k = 0
  while k < q.count:
    var t = 0
    var side = 0
    placed(q, k, t, side)
    if t != known:
      known = t
      let a = tableAt(q.s, t, by)
      if q.w == q.s.w: hand(f, triangles(a))
      else: hand(f, triangles(widened(a)))
      if f.broken: needsAnInverse("solve", q.s, t)
    let x = solved(f, sideAt(q, side))
    for number in x.at: xs.f.add number / by
    k = k + 1
  result = asarray(xs, q.s.backend)

proc triangleAt(q: Sides; t: int; lower, ones: bool; name: string): Grid {.canFail.} =
  ## Table `t` as its lower half alone, or its upper one: what the other holds is not looked at. Fails for a zero on the diagonal, unless
  ## the diagonal is taken as ones.
  hand(result, newGrid(q.n, q.n, q.w))
  let w = q.s.w
  let x = rowOf(q.s.v.f)
  let y = rowToWrite(result.at)
  var r = 0
  while r < q.n:
    let first = t * q.n * q.n + r * q.n
    var c = if lower: 0 else: r
    let stop = if lower: r + 1 else: q.n
    if w == q.w:
      c = c * w
      while c < stop * w:
        y[r * q.n * w + c] = x[first * w + c]
        c = c + 1
    else:                                   # a real triangle and complex right sides
      while c < stop:
        y[2 * (r * q.n + c)] = x[first + c]
        c = c + 1
    let d = (r * q.n + r) * q.w
    if not ones and result.at[d] == 0.0 and (q.w == 1 or result.at[d + 1] == 0.0):
      var which = ""
      if q.s.count > 1: which = " (table " & $t & " of the stack)"
      fail(name & ": there is a zero on the diagonal" & which & ", so the system has no answer or many")
    r = r + 1

proc solveTriangular*(a, b: Array; upper: bool = false; trans: int = 0; unitDiagonal: bool = false): Array {.canFail.} =
  ## The `x` for which `a ∙ x` is `b`, for a triangle `a`: it is found an unknown at a time, in a small part of the time of `solve`, and small numbers beside large ones are
  ## not lost. Only the lower half of `a` is read, or only the upper one with `upper`. `trans = 1` solves with `a.T`, and `trans = 2` with
  ## its conjugate. With `unitDiagonal` the diagonal is taken as ones, whatever is written there. `b` is as in `solve`, and so are stacks. Fails when there is
  ## a zero on the diagonal.
  ##
  ## The standard has no such function: the name is SciPy's `solve_triangular`, which reads the *upper* half unless told otherwise, where this one follows
  ## `cholesky`.
  ##
  ## ```nim
  ## let L = asarray([[2.0, 0.0], [1.0, 4.0]])
  ## echo solveTriangular(L, asarray([2.0, 9.0])), " ", solveTriangular(L, asarray([4.0, 8.0]), trans = 1)
  ## ```
  ## ```text
  ## [1.0, 2.0] [1.0, 2.0]
  ## ```
  if trans < 0 or trans > 2: fail("solveTriangular: trans is " & $trans & ", and must be 0, 1 or 2")
  let q = sidesOf(a, b, "solveTriangular")
  var xs = emptyValues(q.dtype, q.last)
  var known = -1
  var t = newGrid(0, 0, q.w)
  var k = 0
  while k < q.count:
    var table = 0
    var side = 0
    placed(q, k, table, side)
    if table != known:
      known = table
      hand(t, triangleAt(q, table, not upper, unitDiagonal, "solveTriangular"))
      if trans > 0: hand(t, turnedOver(t, trans == 2))
    var x = sideAt(q, side)
    substituted(t, x, upper == (trans > 0), unitDiagonal)
    put(xs, x, 1.0)
    k = k + 1
  result = asarray(xs, q.s.backend)

proc choSolve*(L, b: Array; upper: bool = false): Array {.canFail.} =
  ## The `x` for which `a ∙ x` is `b`, from `L`, the Cholesky factor of `a`: `cholesky(a)`, or, with `upper`, `cholesky(a, upper = true)`. The factor is made once, and
  ## each new right side then costs a small part of a `solve`. `b` is as in `solve`, and so are stacks.
  ##
  ## The standard has no such function: the name is SciPy's `cho_solve`, which takes the factor and which half it is as a pair.
  ##
  ## ```nim
  ## let a = asarray([[4.0, 2.0], [2.0, 5.0]])
  ## let L = cholesky(a)
  ## echo choSolve(L, asarray([8.0, 12.0])), " ", choSolve(L, asarray([6.0, 7.0]))
  ## ```
  ## ```text
  ## [1.0, 2.0] [1.0, 1.0]
  ## ```
  let q = sidesOf(L, b, "choSolve")
  var xs = emptyValues(q.dtype, q.last)
  var known = -1
  var low = newGrid(0, 0, q.w)
  var high = newGrid(0, 0, q.w)
  var k = 0
  while k < q.count:
    var table = 0
    var side = 0
    placed(q, k, table, side)
    if table != known:
      known = table
      if upper:
        hand(high, triangleAt(q, table, false, false, "choSolve"))
        hand(low, turnedOver(high, true))
      else:
        hand(low, triangleAt(q, table, true, false, "choSolve"))
        hand(high, turnedOver(low, true))
    var x = sideAt(q, side)
    substituted(low, x, true, false)
    substituted(high, x, false, false)
    put(xs, x, 1.0)
    k = k + 1
  result = asarray(xs, q.s.backend)

proc inv*(x: Array): Array {.canFail.} =
  ## The inverse of a square table: the one that, times the table, gives ones on the diagonal and zeros elsewhere. The standard's `inv`. Fails for a table
  ## that has none. To solve a system, `solve` is faster and loses fewer digits.
  ##
  ## ```nim
  ## let a = asarray([[2.0, 1.0], [1.0, 1.0]])
  ## echo inv(a), " ", inv(a) ∙ a
  ## ```
  ## ```text
  ## [[1.0, -1.0], [-1.0, 2.0]] [[1.0, 0.0], [0.0, 1.0]]
  ## ```
  let s = stackOf(x, "inv", true)
  var xs = part(s, s.dtype, @[s.rows, s.rows])
  var k = 0
  while k < s.count:
    var by = 1.0
    let a = tableAt(s, k, by)
    var f = triangles(a)
    if f.broken: needsAnInverse("inv", s, k)
    put(xs, solved(f, onesDown(s.rows, s.rows, s.w)), 1.0 / by)
    k = k + 1
  result = asarray(xs, s.backend)

proc timesTwo(x: float; power: int): float =
  ## `x` times two to the `power`, as many times two at a time as a float holds.
  result = x
  var left = power
  while left > 0 and result - result == 0.0 and result != 0.0:
    let now = min(left, 1000)
    var by = 1.0
    var k = 0
    while k < now:
      by = by * 2.0
      k = k + 1
    result = result * by
    left = left - now
  while left < 0 and result - result == 0.0 and result != 0.0:
    let now = min(-left, 1000)
    var by = 1.0
    var k = 0
    while k < now:
      by = by * 0.5
      k = k + 1
    result = result * by
    left = left + now

proc determinantAt(s: Stack; k: int; re, im: var float; power: var int) {.canFail.} =
  var by = 1.0
  let a = tableAt(s, k, by)
  let f = triangles(a)
  determinant(f, re, im, power)
  var size = 0                      # by is two to the size
  while by >= 2.0:
    by = by * 0.5
    size = size + 1
  while by < 1.0:
    by = by * 2.0
    size = size - 1
  power = power + size * s.rows

proc det*(x: Array): Array {.canFail.} =
  ## The determinant of a square table: how many times larger an area, or a volume, becomes when every point of it is multiplied by the table,
  ## with a minus when it is turned over. The standard's `det`. It is zero when the table has no inverse, but the roundings on the way may leave a very small number in
  ## the place of that zero: ask `matrixRank` whether a table has an inverse. For a large table the determinant is often too large or too small for a float:
  ## `slogdet` gives its logarithm.
  ##
  ## ```nim
  ## echo det(asarray([[2.0, 0.0], [0.0, 3.0]])), " ", det(asarray([[0.0, 1.0], [1.0, 0.0]]))
  ## ```
  ## ```text
  ## 6.0 -1.0
  ## ```
  let s = stackOf(x, "det", true)
  var ds = part(s, s.dtype, @[])
  var k = 0
  while k < s.count:
    var re = 0.0
    var im = 0.0
    var power = 0
    determinantAt(s, k, re, im, power)
    ds.f.add timesTwo(re, power)
    if s.w == 2: ds.f.add timesTwo(im, power)
    k = k + 1
  result = asarray(ds, s.backend)

proc slogdet*(x: Array): tuple[sign, logabsdet: Array] {.canFail.} =
  ## The determinant of a square table as its sign and the logarithm of its size, which a float can hold for a table of any size: `sign * exp(logabsdet)`
  ## is `det(x)`. The standard's `slogdet`. For complex numbers `sign` is a number of size one. A table that has no inverse gives 0 and minus infinity.
  ##
  ## ```nim
  ## let d = slogdet(eye(400) * 0.1)          # the determinant is 1 with 400 zeros in front
  ## echo d.sign, " ", round(d.logabsdet), " ", det(eye(400) * 0.1)
  ## ```
  ## ```text
  ## 1.0 -921.0 0.0
  ## ```
  let s = stackOf(x, "slogdet", true)
  var signs = part(s, s.dtype, @[])
  var logs = part(s, realDType(s.dtype), @[])
  var k = 0
  while k < s.count:
    var re = 0.0
    var im = 0.0
    var power = 0
    determinantAt(s, k, re, im, power)
    let size = if s.w == 1: abs(re) else: sqrt(re * re + im * im)
    if size == 0.0:
      signs.f.add 0.0
      if s.w == 2: signs.f.add 0.0
      logs.f.add -Inf
    else:
      signs.f.add re / size
      if s.w == 2: signs.f.add im / size
      logs.f.add ln(size) + float(power) * 0.6931471805599453
    k = k + 1
  result = (sign: asarray(signs, s.backend), logabsdet: asarray(logs, s.backend))

proc cholesky*(x: Array; upper: bool = false): Array {.canFail.} =
  ## A symmetric positive table as a triangle times itself on its side: the `L` for which `L ∙ L.T` is the table (for complex numbers, times its conjugate
  ## transpose), or, with `upper`, the `U` for which `U.T ∙ U` is. The standard's `cholesky`, a square root for tables. Only that half of the table is read,
  ## the lower or the upper one. Fails for a table that is not positive, whose `eigvalsh` holds a number that is zero or less: it is also the quickest way to ask.
  ##
  ## ```nim
  ## let a = asarray([[4.0, 2.0], [2.0, 5.0]])
  ## echo cholesky(a), " ", cholesky(a, upper = true)
  ## ```
  ## ```text
  ## [[2.0, 0.0], [1.0, 2.0]] [[2.0, 1.0], [0.0, 2.0]]
  ## ```
  let s = stackOf(x, "cholesky", true)
  var ls = part(s, s.dtype, @[s.rows, s.rows])
  var k = 0
  while k < s.count:
    var by = 1.0
    var a = tableAt(s, k, by)
    if upper: hand(a, turnedOver(a, true))
    # the triangle is as large as the square root of the table, so `by` has to be the square of a power of two
    if sqrt(by) * sqrt(by) != by:
      by = by * 2.0
      for number in mitems(a.at): number = number * 0.5
    if not halved(a):
      var which = ""
      if s.count > 1: which = " (table " & $k & " of the stack)"
      fail("cholesky: the table is not positive" & which & ": it has an eigenvalue that is zero or less")
    if upper: hand(a, turnedOver(a, true))
    put(ls, a, sqrt(by))
    k = k + 1
  result = asarray(ls, s.backend)
