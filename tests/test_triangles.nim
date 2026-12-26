## `solveTriangular` and `choSolve` of the library beside SciPy's cases and the exact answers (reference/scipy/linalg.nim), on every backend, and beside the plain
## version of examples/scipy/linalg.nim on tables large enough to be cut in blocks.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../reference/scipy/linalg as theirs
from ../examples/scipy/linalg as plain import nil
import answers

when defined(nimony):
  import std/syncio

proc near(c: RefCase; got: Array; backend: Backend) {.raises: ArrayError.} =
  ## Within 4 roundings of the exact answer, each counted as much as it moves the answer.
  let exact = wanted(c, "exact", backend)
  assert shape(got) == shape(exact) and dtype(got) == dtype(exact)
  if size(got) == 0: return
  let off = abs(got - exact)
  let reach = wanted(c, "reach", backend) * finfo(dtype(got)).eps
  let away = toFloat(max(where(off == 0.0, 0.0, off / where(reach == 0.0, 1e-300, reach))))
  if not (away <= 4.0):
    echo "ERROR " & c.function & " " & c.label & ": " & $away & " roundings away"
    assert false

proc said(c: RefCase; name: string): bool = hasArg(c, name) and arg(c, name).boolValue

proc testCases(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(linalgCases)
  var seen = 0
  for c in file.cases:
    if not heldBy(c, backend): continue
    if c.function == "solveTriangular":
      let a = given(c, "a", backend)
      let b = given(c, "b", backend)
      let trans = if hasArg(c, "trans"): arg(c, "trans").intValue else: 0
      if answerText(c, "refused") == "yes":
        if toBool(all(isfinite(a))) and toBool(all(isfinite(b))): assert fails(solveTriangular(a, b, upper = not said(c, "lower"), trans = trans))
      else: near(c, solveTriangular(a, b, upper = not said(c, "lower"), trans = trans, unitDiagonal = said(c, "unitDiagonal")), backend)
      seen = seen + 1
    elif c.function == "choSolve":
      near(c, choSolve(given(c, "c", backend), given(c, "b", backend), upper = not said(c, "lower")), backend)
      seen = seen + 1
  assert seen > 20 or not held(dtFloat64, backend)

proc apart(x, y: Array): float {.raises: ArrayError.} = toFloat(max(abs(x - y))) / toFloat(max(abs(y)))

proc testBlocks(backend: Backend) {.raises: ArrayError.} =
  ## Every way to ask, at sizes around and past where a table is cut in two, with one right side and with many. The half that is not read holds NaN.
  let rng = randomState(5)
  for n in [1, 2, 16, 17, 40]:
    let g = randomSample(rng, [n, n], backend = backend)
    let whole = g - 0.5 + 2.0 * float(n) * eye(n, like = g)
    for m in [0, 1, 3, 20]:
      let b = if m == 0: randomSample(rng, [n], backend = backend) else: randomSample(rng, [n, m], backend = backend)
      for upper in [false, true]:
        let half = if upper: triu(whole) else: tril(whole)
        let hidden = half + (if upper: tril(whole * NaN, k = -1) else: triu(whole * NaN, k = 1))
        let torn = where(isnan(hidden), NaN, half)
        for trans in 0 .. 1:
          for ones in [false, true]:
            let x = solveTriangular(torn, b, upper = upper, trans = trans, unitDiagonal = ones)
            assert apart(x, plain.solveTriangular(half, b, trans = trans, lower = not upper, unitDiagonal = ones)) < 1e-12
        let table = if upper: half.T ∙ half else: half ∙ half.T
        assert apart(table ∙ choSolve(torn, b, upper = upper), b) < 1e-11

proc testStacks(backend: Backend) {.raises: ArrayError.} =
  let rng = randomState(6)
  let g = randomSample(rng, [3, 1, 4, 4], backend = backend)
  let tables = g ∙ g.mT + eye(4, like = g)
  let L = cholesky(tables)
  let b = randomSample(rng, [2, 4, 5], backend = backend)
  let x = choSolve(L, b)
  assert shape(x) == [3, 2, 4, 5] and apart(tables ∙ x, broadcastTo(b, [3, 2, 4, 5])) < 1e-12
  assert toBool(all(x[1, 0] == choSolve(L[1, 0], b[0])))
  assert toBool(all(solveTriangular(L, b)[2, 1] == solveTriangular(L[2, 0], b[1])))
  # a real triangle and complex right sides
  let z = astype(b[0], dtComplex128) * (1.0 + 2'j)
  assert dtype(solveTriangular(L[0, 0], z)) == dtComplex128 and apart(L[0, 0] ∙ solveTriangular(L[0, 0], z), z) < 1e-12
  assert dtype(solveTriangular(astype(L[0, 0], dtFloat32), astype(b[0], dtFloat32))) == dtFloat32

proc testManners(backend: Backend) {.raises: ArrayError.} =
  let two = ones(2, backend = backend)
  assert fails(solveTriangular(ones([2, 3], backend = backend), two))
  assert fails(solveTriangular(eye(3, backend = backend), two))
  assert fails(solveTriangular(eye(2, backend = backend), two, trans = 3))
  assert fails(solveTriangular(zeros([2, 2], backend = backend), two))
  assert fails(choSolve(zeros([2, 2], backend = backend), two))
  assert toBool(all(solveTriangular(zeros([2, 2], backend = backend), two, unitDiagonal = true) == 1.0))

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    testCases(backend)
    testManners(backend)
    if not held(dtFloat64, backend): continue          # what follows asks for more digits than 32 bits have
    testBlocks(backend)
    testStacks(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
