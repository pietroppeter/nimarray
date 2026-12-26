## Three functions of `scipy.linalg` that the standard does not have and scikit-learn calls, written with narry: a system whose table is a
## triangle (`solveTriangular`), a system from its Cholesky factor (`choSolve`, with `choFactor`), and the answer that misses
## the least when a system has none (`lstsq`). Names and answers are SciPy's, in camelCase (tests/test_scipy_linalg.nim).
##
## ```nim
## let L = cholesky(K)                          # once
## let weights = choSolve((L, true), y)         # as often as there are right sides
## ```
import narry except solveTriangular, choSolve       # the library has them now; these are the plain versions they are tested against
import ../floats

proc checkTable(a: Array; name: string) {.raises: ArrayError.} =
  if ndim(a) != 2: fail(name & ": the table has " & $ndim(a) & " axes, and must have two")
  if not toBool(all(isfinite(a))): fail(name & ": the table has a NaN or an infinity")

proc rightSides(b: Array; rows: int; name: string): Array {.raises: ArrayError.} =
  ## `b` as a table with a right side in each column.
  if ndim(b) != 1 and ndim(b) != 2: fail(name & ": the right side has " & $ndim(b) & " axes, and must have one or two")
  if shape(b)[0] != rows: fail(name & ": the table has " & $rows & " rows, and the right side " & $shape(b)[0])
  if not toBool(all(isfinite(b))): fail(name & ": the right side has a NaN or an infinity")
  result = if ndim(b) == 1: expandDims(b, axis = 1) else: b

proc common(a, b: Array): DType {.raises: ArrayError.} =
  ## The dtype of the answer: whole numbers are divided as floats.
  result = resultType(a, b)
  if isdtype(result, "integral") or isdtype(result, "bool"): result = floatOf(result, backend(a))

# ---- a triangle

proc substitute(t, b: Array; lower, ones: bool): Array {.raises: ArrayError.} =
  ## The X for which t ∙ X = b, one half after the other: the unknowns found first are taken out of the equations of the others.
  ## The other half of `t` is never read.
  let n = shape(t)[0]
  if n <= 1:
    return if ones or n == 0: b else: b / t[0, 0]
  let h = n div 2
  if lower:
    let first = substitute(t[0 ..< h, 0 ..< h], b[0 ..< h, _], lower, ones)
    let rest = substitute(t[h .. _, h .. _], b[h .. _, _] - t[h .. _, 0 ..< h] ∙ first, lower, ones)
    result = concat([first, rest], axis = 0)
  else:
    let last = substitute(t[h .. _, h .. _], b[h .. _, _], lower, ones)
    let rest = substitute(t[0 ..< h, 0 ..< h], b[0 ..< h, _] - t[0 ..< h, h .. _] ∙ last, lower, ones)
    result = concat([rest, last], axis = 0)

proc solveTriangular*(a, b: Array; trans = 0; lower = false; unitDiagonal = false): Array {.raises: ArrayError.} =
  ## The x for which a ∙ x = b, when `a` is a triangle: only its upper half is read, or only its lower one with `lower`.
  ## `trans = 1` solves with `a` on its side, `a.T ∙ x = b`, and `trans = 2` with its conjugate too. With `unitDiagonal` the
  ## diagonal is taken as ones, whatever is written there. `b` is one right side, or a table with one in each column.
  checkTable(a, "solveTriangular")
  let n = shape(a)[0]
  if shape(a)[1] != n: fail("solveTriangular: the table is " & $n & " by " & $shape(a)[1] & ", and must be square")
  if trans < 0 or trans > 2: fail("solveTriangular: trans is " & $trans & ", and must be 0, 1 or 2")
  let sides = rightSides(b, n, "solveTriangular")
  if not unitDiagonal and toBool(any(diagonal(a) == 0)):
    fail("solveTriangular: there is a zero on the diagonal: the system has no answer or many")
  let d = common(a, b)
  var t = astype(a, d, copy = false)
  if trans > 0: t = t.T
  if trans == 2: t = conj(t)
  result = substitute(t, astype(sides, d), lower xor trans > 0, unitDiagonal)
  if ndim(b) == 1: result = squeeze(result, axis = 1)

# ---- a Cholesky factor

proc choFactor*(a: Array; lower = false): tuple[c: Array, lower: bool] {.raises: ArrayError.} =
  ## The half of a symmetric positive table that `choSolve` takes: `cholesky`, and which half it is.
  result = (c: cholesky(a, upper = not lower), lower: lower)

proc choSolve*(factor: tuple[c: Array, lower: bool]; b: Array): Array {.raises: ArrayError.} =
  ## The x for which a ∙ x = b, from the Cholesky factor of `a`: two triangles, one after the other. The factor is made once, and
  ## each new right side costs little.
  let (c, lower) = factor
  if lower: result = solveTriangular(c, solveTriangular(c, b, lower = true), trans = 2, lower = true)
  else: result = solveTriangular(c, solveTriangular(c, b, trans = 2))

# ---- a least squares

type LeastSquares* = tuple
  ## What `lstsq` answers.
  x: Array            ## the answer: a number for each column of the table, or a column of them for each right side
  residues: Array     ## the sum of the squares of what is missed, for each right side; NaN when some column adds nothing, and no numbers at
                      ## all when the table has no more rows than columns
  rank: int           ## how many columns add something
  s: Array            ## the singular values of the table

proc lstsq*(a, b: Array; cond: float): LeastSquares {.raises: ArrayError.} =
  ## The x for which a ∙ x misses `b` by least, summing the squares; when many do as well, the shortest of them. The singular values below
  ## `cond` times the largest count as nothing.
  checkTable(a, "lstsq")
  let (m, n) = (shape(a)[0], shape(a)[1])
  let d = common(a, b)
  let sides = astype(rightSides(b, m, "lstsq"), d, copy = false)
  let table = astype(a, d, copy = false)
  let (U, s, Vh) = svd(table, fullMatrices = false)
  let kept = if size(s) == 0: s > 0.0 else: s > cond * max(s)
  let rank = toInt(countNonzero(kept))
  # along the directions that are kept: how much of b there is in each, divided by how much the table stretches it
  let parts = conj(U).T ∙ sides / expandDims(where(kept, s, 1.0), axis = 1)
  let x = conj(Vh).T ∙ where(expandDims(kept, axis = 1), parts, 0.0)
  var residues = zeros(0, like = s)
  if m > n:
    residues = if rank == n: sum(abs(sides - table ∙ x) ^ 2, axis = 0) else: full([shape(sides)[1]], NaN, like = s)
  result = (x: x, residues: residues, rank: rank, s: s)
  if ndim(b) == 1:
    result.x = squeeze(x, axis = 1)
    if m > n: result.residues = squeeze(residues, axis = 0)

proc lstsq*(a, b: Array): LeastSquares {.raises: ArrayError.} =
  ## The same, where a singular value counts as nothing when it is a rounding beside the largest.
  result = lstsq(a, b, finfo(common(a, b)).eps)
