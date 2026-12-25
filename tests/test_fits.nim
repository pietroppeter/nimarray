## scikit-learn's and SciPy's answers (reference/scikit_learn/ and reference/scipy/, written by
## tools/fits.py) are read, and agree with themselves: nimarray draws the same data from the same
## seed, computes the same loss and slope at a given point, finds no slope at the lowest point, and
## the same probabilities from the same coefficients. Nothing is fitted here: that is for the
## examples (decision 0067), which compare their own answers with these files.
import std/assertions
import nimarray
import ../tools/referee
import ../tools/conformance
import ../reference/scikit_learn/logistic_regression
import ../reference/scipy/optimize
import ../reference/scipy/special

include nimarray/compat/canfail

when defined(nimony):
  import std/syncio

proc number(a: Array): float {.canFail.} = values(a).f[0]
proc truth(a: Array): bool {.canFail.} = values(a).i[0] != 0

proc toArray(a: RefArray; backend: Backend): Array {.canFail.} =
  var ok = true
  result = asarray(toValues(a, ok), backend)
  assert ok

proc given(c: RefCase; name: string; backend: Backend): Array {.canFail.} =
  toArray(arrayArg(c, name), backend)

proc wanted(c: RefCase; name: string; backend: Backend): Array {.canFail.} =
  toArray(answer(c, name), backend)

proc toRef(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc says(c: RefCase; name: string; got: Array; within: float) {.canFail.} =
  ## `got` is the answer called `name`, as near as `within` (`apart`).
  let d = apart(toRef(values(got)), answer(c, name))
  when defined(showUlps): echo c.label & " " & name & " " & $d
  if not (d <= within):
    echo "ERROR " & c.label & " " & name & ": " & $d & " away, " & $within & " allowed"
    assert false

proc columnsOfOnes(y, classes: Array): Array {.canFail.} =
  ## A column for each class, with 1 where the row is of that class; for two classes, only the second's.
  let all = astype(expandDims(y, axis = 1) == classes, dtFloat64)
  result = if shape(classes)[0] == 2: all[_, 1 .. 1] else: all

proc lossAndSlope(X, Y, w: Array; alpha: float; intercept: bool): (Array, Array) {.canFail.} =
  ## The loss scikit-learn minimises and its slope, at `w`: a row for each column of `Y`, the intercept last.
  let n = float(shape(X)[0])
  let d = shape(X)[1]
  let two = shape(Y)[1] == 1
  let coef = w[_, 0 ..< d]
  var z = X ∙ coef.T
  if intercept: z = z + w[_, d]
  # the log of a sum of exponentials, the largest taken out; for two classes one of them is exp(0)
  var top = max(z, axis = 1, keepdims = true)
  if two: top = maximum(top, 0.0)
  var total = sum(exp(z - top), axis = 1, keepdims = true)
  if two: total = total + exp(-top)
  let P = exp(z - top) / total
  let each = sum(top + log(total), axis = 1) - sum(Y * z, axis = 1)
  let loss = sum(each) / n + alpha / (2.0 * n) * sum(coef * coef)
  var slope = (P - Y).T ∙ X / n + alpha / n * coef
  if intercept: slope = concat([slope, expandDims(sum(P - Y, axis = 0) / n, axis = 1)], axis = 1)
  result = (loss, slope)

proc withIntercept(c: RefCase; coef, intercept: string; backend: Backend): Array {.canFail.} =
  result = wanted(c, coef, backend)
  if arg(c, "intercept").boolValue:
    result = concat([result, expandDims(wanted(c, intercept, backend), axis = 1)], axis = 1)

proc probabilities(X, coef, intercept: Array): Array {.canFail.} =
  let z = X ∙ coef.T + intercept
  if shape(coef)[0] == 1:
    let p = 1.0 / (1.0 + exp(-z))
    result = concat([1.0 - p, p], axis = 1)
  else:
    let e = exp(z - max(z, axis = 1, keepdims = true))
    result = e / sum(e, axis = 1, keepdims = true)

proc testRegressions(backend: Backend) {.canFail.} =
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

proc bowl(x: Array): Array {.canFail.} =
  let i = arange(shape(x)[0], backend = backend(x))
  result = sum(10.0 ^ i * (x - (i + 1)) ^ 2)

proc rosenbrock(x: Array): Array {.canFail.} =
  let a = x[0 .. ^2]
  let b = x[1 .. ^1]
  result = sum(100.0 * (b - a ^ 2) ^ 2 + (1.0 - a) ^ 2)

proc testDescents(backend: Backend) {.canFail.} =
  let file = parseReference(optimizeCases)
  assert file.problems.len == 0 and file.cases.len == 3 and file.scipy.len > 0
  for c in file.cases:
    let x = wanted(c, "x", backend)
    let lowest = wanted(c, "lowest", backend)
    let value = answer(c, "value").f[0]
    let ours = number(if c.label == "bowl": bowl(x) else: rosenbrock(x))
    assert abs(ours - value) <= 1e-13            # a value this small is what is left of larger numbers
    assert number(if c.label == "bowl": bowl(lowest) else: rosenbrock(lowest)) == 0.0
    says(c, "lowest", x, 1e-4)

proc testSpecial(backend: Backend) {.canFail.} =
  ## The textbook formulas where they hold: far from zero `logExpit` needs its two branches, and
  ## `logsumexp` its infinities, which are for whoever writes them.
  let file = parseReference(specialCases)
  assert file.problems.len == 0 and file.cases.len == 10
  var compared = 0
  for c in file.cases:
    let x = given(c, "x", backend)
    var got = x
    if c.function == "expit": got = 1.0 / (1.0 + exp(-x))
    elif c.function == "logExpit" and c.label == "numbers": got = -log1p(exp(-x))
    elif c.function == "logsumexp" and c.label in ["rows", "columns-kept"]:
      let axis = arg(c, "axis").intValue
      let top = max(x, axis = axis, keepdims = true)
      got = log(sum(exp(x - top), axis = axis, keepdims = true)) + top
      if not hasArg(c, "keepdims"): got = squeeze(got, axis = axis)
    else: continue
    let verdict = compare(c, toRef(values(got)))
    for m in verdict.messages: echo "ERROR " & m
    assert verdict.ok
    compared = compared + 1
  assert compared == 5

proc main() {.canFail.} =
  for backend in Backend:
    testRegressions(backend)
    testDescents(backend)
    testSpecial(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
