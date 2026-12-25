## The two trial solvers of the plan (../the_plan_for_linear_algebra/eigen.nim: Jacobi's turns, and Householder's mirrors
## with QL) asked the hard tables, for the judge. It calls them as they are: what fails here is a finding for the step that builds `eigh`.
import std/[algorithm, math, sequtils]
import ../../../../tools/[referee, decompositions]
import ../the_plan_for_linear_algebra/eigen

type Way* = enum
  numpys = "NumPy", turns = "Jacobi", mirrors = "Householder"

proc power(a: seq[float]): float =
  ## The power of two just above the largest number of a table.
  var top = 0.0
  for x in a: top = max(top, abs(x))
  if top == 0.0 or top != top or top == Inf: 1.0 else: pow(2.0, float(frexp(top)[1] - 1))

proc solve*(c: RefCase; way: Way; scale = false): seq[RefArg] =
  ## The answer of one of the three to an `eigh` case, as the judge wants it. `scale` divides the table by a power of
  ## two first, so that its largest number is near one, and multiplies the values back.
  if way == numpys: return c.answers
  let x = arrayArg(c, "x")
  let n = x.shape[^1]
  var values, vectors: seq[float]
  for k in 0 ..< x.shape[0 .. ^3].foldl(a * b, 1):
    var a = Square(n: n, at: newSeq[float](n * n))
    for i in 0 ..< n:
      for j in 0 ..< n: a.at[i * n + j] = x.f[k * n * n + max(i, j) * n + min(i, j)]
    let by = if scale: power(a.at) else: 1.0
    for x in a.at.mitems: x = x / by
    let (d, v) = if way == turns: jacobi(a) else: householder(a)
    let order = toSeq(0 ..< n).sorted(proc (i, j: int): int = cmp(d[i], d[j]))
    for i in order: values.add d[i] * by
    for j in 0 ..< n:
      for i in order: vectors.add v.at[i * n + j]
  @[part("eigenvalues", floatArray("float64", x.shape[0 .. ^2], values)), part("eigenvectors", floatArray("float64", x.shape, vectors))]

proc realCases*(): seq[RefCase] =
  ## The `eigh` tables of float64 numbers.
  for c in parseReference(decompositionCases()[0]).cases:
    if arrayArg(c, "x").dtype == "float64": result.add c

proc flipped*(v: RefArray): RefArray =
  ## scikit-learn's svd_flip: the largest number of each column is made positive.
  result = v
  let n = v.shape[^1]
  for j in 0 ..< n:
    var top = 0
    for i in 1 ..< v.shape[0]:
      if abs(v.f[i * n + j]) > abs(v.f[top * n + j]): top = i
    if v.f[top * n + j] < 0.0:
      for i in 0 ..< v.shape[0]: result.f[i * n + j] = -v.f[i * n + j]
