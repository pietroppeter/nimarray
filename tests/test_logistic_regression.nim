## The logistic regression of examples/scikit_learn/ beside scikit-learn's: the nine fits of
## reference/scikit_learn/logistic_regression.nim, compared twice (decision 0069), on every backend; then what it answers
## for new rows, what it refuses, and rows so far away that a probability is too small for a float.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../reference/scikit_learn/logistic_regression as theirs
import ../examples/scikit_learn/logistic_regression
import ../examples/scipy/optimize
import answers


when defined(nimony):
  import std/syncio

proc check(condition: bool; label, what: string) =
  if not condition: echo "ERROR " & label & ": " & what
  assert condition

proc distance(a, b: Array): float {.raises: ArrayError.} =
  assert shape(a) == shape(b)
  result = number(max(abs(a - b)))

proc regressionOf(c: RefCase; tol: float; maxIter: int): LogisticRegression =
  logisticRegression(alpha = arg(c, "alpha").floatValue, fitIntercept = arg(c, "intercept").boolValue, tol = tol, maxIter = maxIter)

proc testFits(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(logisticRegressionCases)
  assert file.cases.len == 9
  var arrived = 0
  for c in file.cases:
    let X = given(c, "X", backend)
    let y = given(c, "y", backend)
    let new = given(c, "new", backend)
    let largest = number(max(abs(wanted(c, "lowestCoef", backend))))
    # as it comes: scikit-learn's steps, and scikit-learn's stopping place
    let m = regressionOf(c, arg(c, "tol").floatValue, arg(c, "maxSteps").intValue).fit(X, y)
    let apart = max(distance(m.coef, wanted(c, "coef", backend)), distance(m.intercept, wanted(c, "intercept", backend)))
    when defined(showUlps): echo c.label & ": " & $m.nIter & " steps, " & $apart & " apart, " & $m.why
    check int64(m.nIter) == answer(c, "steps").i[0], c.label, $m.nIter & " steps"
    check apart <= 1e-6 * largest, c.label, $apart & " from scikit-learn"
    check m.converged == (answerText(c, "stop") != "steps"), c.label, "stopped because " & $m.why
    if m.converged: inc arrived
    # no further from the lowest point than the slope that is left allows
    let left = answer(c, "slopeLeft").f[0]
    let off = max(distance(m.coef, wanted(c, "lowestCoef", backend)), distance(m.intercept, wanted(c, "lowestIntercept", backend)))
    if m.converged: check off <= 2.0 * left * answer(c, "reach").f[0], c.label, $off & " from the lowest point"
    # asked for more
    let close = regressionOf(c, 1e-8, 1000).fit(X, y)
    check distance(close.coef, wanted(c, "lowestCoef", backend)) <= 1e-6 * largest, c.label, "with a small tolerance, it is not at the lowest point"
    # what it is for
    assert toBool(all(m.classes == wanted(c, "classes", backend))) and dtype(m.classes) == dtype(y)
    assert toBool(all(m.predict(new) == wanted(c, "predictions", backend)))
    let P = m.predictProba(new)
    check distance(P, wanted(c, "probabilities", backend)) <= 1e-6, c.label, "the probabilities"
    assert distance(exp(m.predictLogProba(new)), P) <= 1e-14
    assert m.score(new, wanted(c, "predictions", backend)) == 1.0
  assert arrived == 8

proc testManners(backend: Backend) {.raises: ArrayError.} =
  let X = asarray(@[@[-2.0], @[-1.0], @[0.5], @[-0.5], @[1.0], @[2.0]], backend = backend)
  let y = asarray(@[0, 0, 0, 1, 1, 1], backend = backend)
  let plain = logisticRegression()
  let m = plain.fit(X, y)
  # the numbers scikit-learn 1.10.0 prints for these six points
  assert abs(number(m.coef) - 0.76050953) < 1e-8 and abs(number(m.intercept)) < 1e-8
  # the classes can be bools, floats without a fraction, or numbers with gaps; the rows can be whole numbers
  let asBools = plain.fit(X, y == 1)
  assert distance(asBools.coef, m.coef) == 0.0 and dtype(asBools.predict(X)) == dtBool
  assert toBool(all(plain.fit(X, y * -7).predict(X) == asarray(@[0, 0, -7, 0, -7, -7], backend = backend)))
  assert dtype(plain.fit(X, astype(y, dtFloat32)).predict(X)) == dtFloat32
  assert distance(plain.fit(astype(2.0 * X, dtInt64), y).coef, plain.fit(2.0 * X, y).coef) == 0.0
  # far from the points one probability is too small for a float next to 1, then for any float: its logarithm is not
  let far = asarray(@[@[60.0], @[-2000.0]], backend = backend)
  let z = m.decisionFunction(far)
  let logs = m.predictLogProba(far)
  assert toBool(all(isfinite(logs)))
  assert abs(toFloat(logs[0, 0] + z[0])) < 1e-12 and abs(toFloat(logs[1, 1] - z[1])) < 1e-9
  assert toFloat(m.predictProba(far)[0, 0]) > 0.0                     # scikit-learn says 0
  # what it refuses
  assert fails(plain.fit(X, y[0 .. 4]))
  assert fails(plain.fit(X[_, 0], y))
  assert fails(plain.fit(X, expandDims(y, axis = 1)))
  assert fails(plain.fit(X, y * 0))
  assert fails(plain.fit(X, y + 0.5 * y))
  assert fails(plain.fit(X / 0.0, y))
  assert fails(m.predict(concat([X, X], axis = 1)))
  assert fails(m.score(X, y[0 .. 0]))                                   # it would broadcast, and be wrong

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    if not held(dtFloat64, backend): continue            # tests/test_half_the_digits.nim has the examples in float32
    testFits(backend)
    testManners(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
