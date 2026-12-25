## The decompositions of the standard's linalg extension: a table written as the product of simpler ones. `qr`,
## `eigh`, `svd` and `eig`, the values alone (`eigvalsh`, `svdvals`, `eigvals`), and what stands on singular values: `pinv` and `matrixRank`.
##
## They are plain Nim, the same on every backend and on the three targets: the numbers leave the backend, `factors.nim` works on
## them, and the answer goes back. A table is the last two axes of an array, and an array with more axes is a stack of
## tables, each decomposed by itself. Whole numbers are taken as `float64`, as NumPy does, and `float32` is computed with `float64`
## and rounded at the end.
##
## **A decomposition has more than one right answer** (decision 0092): a vector may point either way, and equal values leave the
## choice of a whole plane. So the vectors here are not NumPy's number by number, and may differ between two versions
## of nimarray. What holds is what the decomposition says: the parts give the table back. The eigenvalues and the singular
## values are NumPy's, within rounding.
import dtypes, values, backend, functions, factors, schur
import compat/[failing, handing]
from std/math import sqrt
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
  let working = if isRealFloat(kept) or isComplex(kept): kept else: dtFloat64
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
  if top > 0.0:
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
    var v = newGrid(0, 0, 2)
    eigOf(a, vectors, w, v)
    if s.w == 1:
      # A real table has real eigenvalues, or pairs of conjugates. The walk is in complex numbers, and leaves a real one with an imaginary
      # part of a few roundings: that dust is swept, and so is the dust of its vector, whose largest number is real already.
      var size = 0.0
      for number in a.at: size = size + number * number
      let dust = 4.0 * 2.220446049250313e-16 * float(n) * sqrt(size)
      var j = 0
      while j < n:
        if abs(w[2 * j + 1]) <= dust:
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
  if n[n.len - 1] == 0: return zeros(n[0 ..< n.len - 1], dtInt64, backend(x))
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
