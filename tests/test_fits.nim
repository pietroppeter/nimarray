## scikit-learn's and SciPy's answers (reference/scikit_learn/ and reference/scipy/, written by
## tools/fits.py) are read, and agree with themselves: narry draws the same data from the same
## seed, computes the same loss and slope at a given point, finds no slope at the lowest point, and
## the same probabilities from the same coefficients. Nothing is fitted here: tests/test_optimize.nim
## and tests/test_logistic_regression.nim do. The functions of examples/scipy/special.nim are compared with SciPy's.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../reference/scikit_learn/logistic_regression
import answers
import ../reference/scipy/special as scipysSpecial
import ../examples/scipy/special


when defined(nimony):
  import std/syncio

proc truth(a: Array): bool {.raises: ArrayError.} = values(a).i[0] != 0

proc says(c: RefCase; name: string; got: Array; within: float) {.raises: ArrayError.} =
  ## `got` is the answer called `name`, as near as `within` (`apart`).
  let d = apart(toRef(values(got)), answer(c, name))
  when defined(showUlps): echo c.label & " " & name & " " & $d
  if not (d <= within):
    echo "ERROR " & c.label & " " & name & ": " & $d & " away, " & $within & " allowed"
    assert false

proc probabilities(X, coef, intercept: Array): Array {.raises: ArrayError.} =
  let z = X ∙ coef.T + intercept
  if shape(coef)[0] == 1:
    let p = 1.0 / (1.0 + exp(-z))
    result = concat([1.0 - p, p], axis = 1)
  else:
    let e = exp(z - max(z, axis = 1, keepdims = true))
    result = e / sum(e, axis = 1, keepdims = true)

proc testRegressions(backend: Backend) {.raises: ArrayError.} =
  let file = parseReference(logisticRegressionCases)
  assert file.problems.len == 0 and file.cases.len == 9 and file.scikitLearn.len > 0
  for c in file.cases:
    let X = given(c, "X", backend)
    let alpha = arg(c, "alpha").floatValue
    let intercept = arg(c, "intercept").boolValue
    # the data is the seed's: nothing else has to be known to make it again
    let rng = randomState(arg(c, "seed").intValue)
    var again = randomSample(rng, shape(X), backend) * 4.0 - 2.0
    if c.label == "uneven-columns": again = again * asarray(@[1.0, 100.0, 0.01], backend = backend)
    assert truth(all(again == X))
    # the formula, at a point that is no answer
    let classes = wanted(c, "classes", backend)
    let Y = columnsOfOnes(given(c, "y", backend), classes)
    let (loss, slope) = lossAndSlope(X, Y, given(c, "at", backend), alpha, intercept)
    says(c, "lossAt", loss, 1e-13)
    says(c, "slopeAt", slope, 1e-13)
    # where scikit-learn stopped, and the lowest point: there the slope is nothing beside the one above
    let stopped = withIntercept(c, "coef", "intercept", backend)
    let lowest = withIntercept(c, "lowestCoef", "lowestIntercept", backend)
    let (bottom, flat) = lossAndSlope(X, Y, lowest, alpha, intercept)
    says(c, "lowestLoss", bottom, 1e-13)
    assert number(max(abs(flat))) <= 1e-13 * number(max(abs(slope)))
    assert answer(c, "lowestLoss").f[0] <= answer(c, "loss").f[0] + 1e-15
    # the slope that is left says how far the lowest point can be
    let (ours, left) = lossAndSlope(X, Y, stopped, alpha, intercept)
    says(c, "loss", ours, 1e-13)
    let slopeLeft = answer(c, "slopeLeft").f[0]
    assert abs(number(max(abs(left))) - slopeLeft) <= 1e-13 * number(max(abs(slope)))
    let steps = answer(c, "steps").i[0]
    if answerText(c, "stop") == "steps": assert steps == int64(arg(c, "maxSteps").intValue)
    else:
      assert answerText(c, "stop") != "slope" or slopeLeft <= arg(c, "tol").floatValue
      assert number(max(abs(stopped - lowest))) <= 1.1 * answer(c, "reach").f[0] * slopeLeft
    # asked for more, scikit-learn comes closer
    let close = withIntercept(c, "closeCoef", "closeIntercept", backend)
    says(c, "closeLoss", lossAndSlope(X, Y, close, alpha, intercept)[0], 1e-13)
    assert apart(toRef(values(close)), toRef(values(lowest))) < 1e-7
    # what the fit is for
    let P = probabilities(given(c, "new", backend), wanted(c, "coef", backend), wanted(c, "intercept", backend))
    says(c, "probabilities", P, 1e-13)
    assert truth(all(take(classes, argmax(P, axis = 1)) == wanted(c, "predictions", backend)))

proc testSpecial(backend: Backend) {.raises: ArrayError.} =
  ## The functions of examples/scipy/special.nim, on ordinary numbers and on the hard ones.
  let file = parseReference(specialCases)
  assert file.problems.len == 0 and file.cases.len == 10
  for c in file.cases:
    let x = given(c, "x", backend)
    var got = x
    if c.function == "expit": got = expit(x)
    elif c.function == "logExpit": got = logExpit(x)
    elif hasArg(c, "axis"): got = logsumexp(x, axis = arg(c, "axis").intValue, keepdims = hasArg(c, "keepdims"))
    else: got = logsumexp(x)
    let verdict = compare(c, toRef(values(got)))
    for m in verdict.messages: echo "ERROR " & c.label & ": " & m
    assert verdict.ok
    if ndim(x) == 2: assert number(max(abs(softmax(x, axis = 0) - exp(x - logsumexp(x, axis = 0))))) < 1e-15

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    if not held(dtFloat64, backend): continue            # tests/test_half_the_digits.nim has the examples in float32
    testRegressions(backend)
    testSpecial(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
