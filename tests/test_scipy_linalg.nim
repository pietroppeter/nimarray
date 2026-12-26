## A triangle, a Cholesky factor and a least squares, from examples/scipy/linalg.nim, beside SciPy's answers and beside the
## exact ones (reference/scipy/linalg.nim), on every backend. How far each number may be is worked out with the exact answer: a few
## roundings times how much it moves when the numbers given move.
import std/assertions
import narry except solveTriangular, choSolve
import narry/defaults
import ../tools/referee
import ../reference/scipy/linalg as theirs
import ../examples/scipy/linalg
import answers

when defined(nimony):
  import std/syncio

proc apartFrom(c: RefCase; got: Array; backend: Backend): float {.raises: ArrayError.} =
  ## How far from the exact answer, in roundings of what was given.
  let exact = wanted(c, "exact", backend)
  if shape(got) != shape(exact) or dtype(got) != dtype(exact):
    echo "ERROR " & c.function & " " & c.label & ": " & $shape(got) & " " & name(dtype(got))
    assert false
  if size(got) == 0: return 0.0
  let off = abs(got - exact)
  let reach = wanted(c, "reach", backend) * finfo(dtype(got)).eps
  result = toFloat(max(where(off == 0.0, 0.0, off / where(reach == 0.0, 1e-300, reach))))

proc near(c: RefCase; got: Array; backend: Backend) {.raises: ArrayError.} =
  let ours = apartFrom(c, got, backend)
  let his = apartFrom(c, wanted(c, "x", backend), backend)
  when defined(showUlps): echo c.function & " " & c.label & ": " & $ours & ", SciPy " & $his
  if not (ours <= 4.0):
    echo "ERROR " & c.function & " " & c.label & ": " & $ours & " roundings away, SciPy " & $his
    assert false

proc triangleOf(c: RefCase; a, b: Array): Array {.raises: ArrayError.} =
  let trans = if hasArg(c, "trans"): arg(c, "trans").intValue else: 0
  let lower = hasArg(c, "lower") and arg(c, "lower").boolValue
  let ones = hasArg(c, "unitDiagonal") and arg(c, "unitDiagonal").boolValue
  result = solveTriangular(a, b, trans = trans, lower = lower, unitDiagonal = ones)

proc testLeastSquares(c: RefCase; backend: Backend) {.raises: ArrayError.} =
  let a = given(c, "a", backend)
  let b = given(c, "b", backend)
  let got = if hasArg(c, "cond"): lstsq(a, b, arg(c, "cond").floatValue) else: lstsq(a, b)
  near(c, got.x, backend)
  assert int64(got.rank) == answer(c, "rank").i[0]
  let eps = finfo(dtype(got.x)).eps
  let s = wanted(c, "s", backend)
  assert shape(got.s) == shape(s) and dtype(got.s) == dtype(s)
  if size(s) > 0: assert toFloat(max(abs(got.s - s))) <= 16.0 * eps * toFloat(max(s))
  # a sum of squares is a real number; SciPy gives it as a complex one when the table is complex
  let told = wanted(c, "exactResidues", backend)
  let residues = if isdtype(dtype(told), "complex floating"): real(told) else: told
  assert shape(got.residues) == shape(residues) and dtype(got.residues) == dtype(residues)
  if size(residues) > 0 and size(a) > 0:
    if toBool(all(isnan(residues))): assert toBool(all(isnan(got.residues)))
    else:
      # what is missed moves by a few roundings of what is taken away
      let whole = toFloat(sum(abs(b) ^ 2)) + toFloat(sum(abs(a) ^ 2)) * toFloat(sum(abs(got.x) ^ 2))
      let off = toFloat(max(abs(got.residues - residues)))
      if not (off <= 16.0 * eps * whole): echo "ERROR lstsq " & c.label & ": the residues are " & $off & " away"
      assert off <= 16.0 * eps * whole

proc testCases(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(linalgCases)
  assert file.problems.len == 0 and file.cases.len == 53
  for c in file.cases:
    if c.function == "solveTriangular":
      let a = given(c, "a", backend)
      let b = given(c, "b", backend)
      if answerText(c, "refused") == "yes": assert fails(triangleOf(c, a, b))
      else:
        near(c, triangleOf(c, a, b), backend)
        assert toBool(all(a == given(c, "a", backend))) and toBool(all(b == given(c, "b", backend)))
    elif c.function == "choSolve":
      let b = given(c, "b", backend)
      let lower = arg(c, "lower").boolValue
      near(c, choSolve((c: given(c, "c", backend), lower: lower), b), backend)
      # from the table itself: put back, it gives the right side
      let table = given(c, "table", backend)
      let x = choSolve(choFactor(table, lower), b)
      let left = toFloat(max(abs(table ∙ x - b)))
      assert left <= 64.0 * finfo(dtype(x)).eps * (toFloat(sum(abs(table))) * toFloat(max(abs(x))) + toFloat(max(abs(b))))
    else: testLeastSquares(c, backend)

proc testManners(backend: Backend) {.raises: ArrayError.} =
  let two = ones(2, backend = backend)
  assert fails(solveTriangular(ones([2, 3], backend = backend), two))
  assert fails(solveTriangular(eye(3, backend = backend), two))
  assert fails(solveTriangular(eye(2, backend = backend) / 0.0, two))
  assert fails(solveTriangular(eye(2, backend = backend), two, trans = 3))
  assert fails(lstsq(two, two))
  assert fails(lstsq(eye(2, backend = backend), two / 0.0))
  assert fails(choFactor(-eye(2, backend = backend)))

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    if not held(dtFloat64, backend): continue            # tests/test_half_the_digits.nim has the examples in float32
    testCases(backend)
    testManners(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
