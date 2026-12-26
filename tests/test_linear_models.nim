## The linear regression and the PCA of examples/scikit_learn/ beside scikit-learn's, on every backend. What a decomposition decides (the
## coefficients, the directions) is compared with the exact answer of reference/scikit_learn/, within a few roundings times how much that answer
## moves when the rows do; the rest follows from it, and is compared with scikit-learn's.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../reference/scikit_learn/linear_regression as theirLines
import ../reference/scikit_learn/pca as theirDirections
import ../examples/scikit_learn/linear_regression
import ../examples/scikit_learn/pca
import answers

when defined(nimony):
  import std/syncio

const eps = 2.220446049250313e-16
const allowed = 8.0          ## roundings; scikit-learn's own farthest answer is 1.6

proc near(c: RefCase; what: string; got, want, within: Array) {.raises: ArrayError.} =
  ## `got` is `want`, each number as near as `within` says.
  if shape(got) != shape(want) or dtype(got) != dtype(want):
    echo "ERROR " & c.label & " " & what & ": " & $shape(got) & " " & name(dtype(got)) & ", not " & $shape(want) & " " & name(dtype(want))
    assert false
  let off = abs(got - want) / within
  when defined(showUlps): echo c.label & " " & what & ": " & $toFloat(max(off)) & " of what is allowed"
  if not toBool(all(off <= 1.0)):
    echo "ERROR " & c.label & " " & what & ": " & $toFloat(max(off)) & " times what is allowed"
    assert false

proc near(c: RefCase; what: string; got, want: Array; within: float) {.raises: ArrayError.} =
  near(c, what, got, want, asarray(within, backend = backend(got)))

proc largest(x: Array): float {.raises: ArrayError.} = toFloat(max(abs(astype(x, dtFloat64))))

proc testLines(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(linearRegressionCases)
  assert file.problems.len == 0 and file.cases.len == 11
  for c in file.cases:
    let X = given(c, "X", backend)
    let y = given(c, "y", backend)
    let new = given(c, "new", backend)
    let settings =
      if c.label == "a-loose-tolerance": linearRegression(tol = 0.1) else: linearRegression(fitIntercept = arg(c, "fitIntercept").boolValue)
    let m = settings.fit(X, y)
    let far = allowed * eps * answer(c, "reach").f[0]
    near(c, "coef", m.coef, wanted(c, "exactCoef", backend), far)
    let intercept = wanted(c, "exactIntercept", backend)
    near(c, "intercept", m.intercept, intercept, far * (1.0 + float(shape(X)[1]) * largest(X)) + allowed * eps * largest(y))
    assert int64(m.rank) == answer(c, "rank").i[0]
    near(c, "singular", m.singular, wanted(c, "singular", backend), 64.0 * eps * toFloat(vectorNorm(astype(X, dtFloat64))))
    let further = 2.0 * far * (1.0 + float(shape(X)[1]) * (largest(X) + largest(new))) + 2.0 * allowed * eps * largest(y)
    near(c, "predictions", m.predict(new), wanted(c, "predictions", backend), further)
    let score = answer(c, "score").f[0]
    assert abs(m.score(X, y) - score) <= 1e-12

proc solverNamed(s: string): SvdSolver =
  if s == "full": fullSvd elif s == "covariance_eigh": covarianceEigh else: autoSolver

proc settingsOf(c: RefCase): PCA =
  let whiten = hasArg(c, "whiten") and arg(c, "whiten").boolValue
  let solver = if hasArg(c, "svdSolver"): solverNamed(arg(c, "svdSolver").str) else: autoSolver
  result = pca(whiten = whiten, svdSolver = solver)
  if hasArg(c, "nComponents"):
    if arg(c, "nComponents").kind == "float": result = pca(share = arg(c, "nComponents").floatValue, whiten = whiten, svdSolver = solver)
    else: result = pca(nComponents = arg(c, "nComponents").intValue, whiten = whiten, svdSolver = solver)

proc testDirections(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(pcaCases)
  assert file.problems.len == 0 and file.cases.len == 11
  for c in file.cases:
    let X = given(c, "X", backend)
    let m = settingsOf(c).fit(X)
    assert int64(m.nComponents) == answer(c, "n").i[0] and m.svdSolver == solverNamed(answerText(c, "solver"))
    let reach = wanted(c, "reach", backend) * (allowed * eps)
    let whole = toFloat(vectorNorm(X))
    near(c, "components", m.components, wanted(c, "exactComponents", backend), expandDims(reach, axis = 1))
    let singular = wanted(c, "exactSingularValues", backend)
    # from the covariances a singular value is a square root: what is off is off beside the square of the largest
    near(c, "singularValues", m.singularValues, singular, (if m.svdSolver == fullSvd: singular * 0.0 + 32.0 * eps * whole else: 32.0 * eps * whole * whole / singular))
    let top = 64.0 * eps * whole * whole
    near(c, "explainedVariance", m.explainedVariance, wanted(c, "explainedVariance", backend), top)
    near(c, "explainedVarianceRatio", m.explainedVarianceRatio, wanted(c, "explainedVarianceRatio", backend), 1e-13)
    near(c, "mean", m.mean, wanted(c, "mean", backend), 4.0 * eps * largest(X))
    assert abs(m.noiseVariance - answer(c, "noiseVariance").f[0]) <= top
    let Z = m.transform(given(c, "new", backend))
    near(c, "transformed", Z, wanted(c, "transformed", backend), 1e-12 * whole)
    near(c, "back", m.inverseTransform(Z), wanted(c, "back", backend), 1e-12 * whole)

proc testManners(backend: Backend) {.raises: ArrayError.} =
  let X = asarray([[0.0, 1.0], [1.0, 3.0], [2.0, 5.5], [3.0, 7.0]], backend = backend)
  let y = asarray([1.0, 2.0, 3.0, 4.5], backend = backend)
  let line = linearRegression()
  assert fails(line.fit(X, y[0 .. 2]))
  assert fails(line.fit(X[_, 0], y))
  assert fails(line.fit(X / 0.0, y))
  assert fails(line.fit(X, y).predict(X[_, 0 .. 0]))
  assert fails(line.fit(X, y).score(X, expandDims(y, axis = 1)))
  assert line.fit(X, y * 0.0 + 2.0).score(X, y * 0.0 + 2.0) == 1.0                   # it never changes, and the answer is right
  assert fails(pca(nComponents = 3).fit(X))
  assert fails(pca(share = 1.5).fit(X))
  assert fails(pca().fit(X[0 .. 0, _]))
  assert fails(pca(nComponents = 1).fit(X).transform(X[_, 0 .. 0]))
  # nothing is lost when every direction is kept, whitened or not, and floats of half the width stay so
  for whiten in [false, true]:
    let m = pca(whiten = whiten).fit(X)
    assert toFloat(max(abs(m.inverseTransform(m.transform(X)) - X))) < 1e-14
  assert dtype(pca().fit(astype(X, dtFloat32)).components) == dtFloat32
  assert dtype(line.fit(astype(X, dtFloat32), y).predict(astype(X, dtFloat32))) == dtFloat32

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    if not held(dtFloat64, backend): continue            # tests/test_half_the_digits.nim has the examples in float32
    testLines(backend)
    testDirections(backend)
    testManners(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
