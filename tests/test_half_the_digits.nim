## What happens with `float32` numbers, and on a backend that has nothing wider (decision 0115): the examples of
## examples/ answer in `float32` when they are given it, on every backend; and a backend with no 64 bits, such as
## tests/outside/half.nim (`--path:tests/outside -d:narryBackends=half`), says its own default dtypes, uses them wherever nobody named
## one, and refuses by name the ones it lacks.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../tools/conformance
import ../reference/scikit_learn/logistic_regression as fits
import ../reference/scikit_learn/linear_regression as lines
import ../reference/scikit_learn/pca as directions
import ../examples/scikit_learn/logistic_regression
import ../examples/scikit_learn/linear_regression
import ../examples/scikit_learn/pca
import ../examples/scipy/optimize
import ../examples/scipy/elementwise
import ../examples/scipy/special
import answers

when defined(nimony):
  import std/syncio

proc single(a: RefArray; backend: Backend): Array {.raises: ArrayError.} =
  ## The numbers of a case, floats as `float32`.
  var ok = true
  var v = toValues(a, ok)
  assert ok
  if v.dtype == dtFloat64: v.dtype = dtFloat32
  settled(v, backend)
  result = asarray(v, backend)

proc near(label: string; got, want: Array; within: float) {.raises: ArrayError.} =
  ## `got` is float32, and `want` to within a part of the largest number of `want`.
  let off = number(max(abs(got - want))) / number(max(abs(want)))
  when defined(showUlps): echo label & ": " & $off
  if dtype(got) != dtFloat32 or not (off <= within):
    echo "ERROR " & name(backend(got)) & " " & label & ": " & name(dtype(got)) & ", " & $off & " away, " & $within & " allowed"
    assert false

proc testFits(backend: Backend) {.raises: ArrayError.} =
  for c in parseReference(logisticRegressionCases).cases:
    let X = single(arrayArg(c, "X"), backend)
    let y = single(arrayArg(c, "y"), backend)
    let m = logisticRegression(alpha = arg(c, "alpha").floatValue, fitIntercept = arg(c, "intercept").boolValue,
                               tol = arg(c, "tol").floatValue, maxIter = arg(c, "maxSteps").intValue).fit(X, y)
    let new = single(arrayArg(c, "new"), backend)
    # uneven columns: the loss is flat for a float32 long before the ground is, and scikit-learn stops 3 parts in 1000 from the lowest
    # point. Ours goes on by the slopes (the post A model that learns on a GPU), as near as it gets with float64
    let flat = c.label == "uneven-columns"
    when defined(showUlps): echo c.label & " " & $m.nIter & " steps, scikit-learn " & $answer(c, "steps").i[0] & ", " & $m.why
    near(c.label & " coef", m.coef, single(answer(c, "coef"), backend), 1.0e-3)
    if flat:
      near(c.label & " lowest", m.coef, single(answer(c, "lowestCoef"), backend), 2.0e-4)
      assert m.why == slope
    near(c.label & " probabilities", m.predictProba(new), single(answer(c, "probabilities"), backend), 1.0e-3)
    assert dtype(m.intercept) == dtFloat32 and dtype(m.predict(new)) == dtype(y)

proc testLines(backend: Backend) {.raises: ArrayError.} =
  for c in parseReference(linearRegressionCases).cases:
    if c.label == "a-loose-tolerance" or c.label == "whole-numbers": continue
    let m = linearRegression(fitIntercept = arg(c, "fitIntercept").boolValue).fit(single(arrayArg(c, "X"), backend), single(arrayArg(c, "y"), backend))
    near(c.label & " predictions", m.predict(single(arrayArg(c, "new"), backend)), single(answer(c, "predictions"), backend), 1.0e-3)
    assert dtype(m.coef) == dtFloat32

proc testDirections(backend: Backend) {.raises: ArrayError.} =
  for c in parseReference(pcaCases).cases:
    let m = pca().fit(single(arrayArg(c, "X"), backend))
    assert dtype(m.components) == dtFloat32 and dtype(m.mean) == dtFloat32
    near(c.label & " mean", m.mean, single(answer(c, "mean"), backend), 1.0e-5)
    let wanted = single(answer(c, "explainedVariance"), backend)
    near(c.label & " spread", m.explainedVariance[0 ..< shape(wanted)[0]], wanted, 1.0e-4)
    # the directions themselves, beside those of the CPU backend in float32
    let there = pca().fit(single(arrayArg(c, "X"), bkCpu))
    near(c.label & " directions", m.components, to(there.components, backend), 1.0e-3)

proc cubic(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = x * x * x - 2 * x - args[0]
proc valley(x: Array; args: seq[Array]): Array {.raises: ArrayError.} = (x - args[0]) * (x - args[0]) + 2

proc testScipy(backend: Backend) {.raises: ArrayError.} =
  let k = asarray([1.0, 2.0, 5.0], dtFloat32, backend)
  if has(backend, capIndexed):
    let zero = findRoot(cubic, (left: zeros(3, like = k) + 1.5, right: zeros(3, like = k) + 3.0), args = @[k]).x
    assert dtype(zero) == dtFloat32 and number(max(abs(cubic(zero, @[k])))) < 1.0e-5
    let low = findMinimum(valley, (left: k - 3.0, middle: k + 0.5, right: k + 2.0), args = @[k]).x
    assert dtype(low) == dtFloat32 and number(max(abs(low - k))) < 1.0e-2           # the bottom is flat: half of the seven digits
  assert dtype(expit(k)) == dtFloat32 and dtype(logExpit(k)) == dtFloat32 and dtype(logsumexp(k)) == dtFloat32
  assert dtype(softmax(k, axis = 0)) == dtFloat32
  var w = lbfgs(k)
  while w.why == walking: w.tell(number(sum((w.x - 3.0) ^ 2)), 2.0 * (w.x - 3.0))
  assert w.success and dtype(w.x) == dtFloat32 and number(max(abs(w.x - 3.0))) < 1.0e-5
  # whole numbers become the floats of the backend they are on
  assert dtype(lbfgs(asarray([1, 2], backend = backend)).x) == fitted(dtFloat64, backend)

proc testDefaults(backend: Backend) {.raises: ArrayError.} =
  ## Wherever nobody named a dtype, a backend with no 64 bits uses its own.
  let all = arrayNamespaceInfo().defaultDtypes(backend)
  let floats = all.realFloating
  let ints = all.integral
  assert floats == fitted(dtFloat64, backend) and ints == fitted(dtInt64, backend) and all.indexing == ints
  let whole = asarray([3, 1, 2], backend = backend)
  let bits = asarray([true, false], backend)
  assert dtype(whole) == ints and dtype(asarray([1.5], backend = backend)) == floats
  assert dtype(zeros(3, backend = backend)) == floats and dtype(full([2], 7, backend = backend)) == ints and dtype(eye(2, backend = backend)) == floats
  assert dtype(arange(4, backend = backend)) == ints and dtype(arange(0.0, 1.0, 0.25, backend = backend)) == floats
  assert dtype(linspace(0.0, 1.0, 5, backend = backend)) == floats
  assert dtype(whole / 2) == floats and dtype(whole / whole) == floats and dtype(whole + 0.5) == floats and dtype(bits + 1) == ints
  assert dtype(mean(whole)) == floats and dtype(sum(bits)) == ints and dtype(sum(whole)) == ints and dtype(cumulativeSum(whole)) == ints
  assert dtype(argsort(whole)) == ints and dtype(argmax(whole)) == ints and dtype(nonzero(whole)[0]) == ints and dtype(countNonzero(whole)) == ints
  assert dtype(searchsorted(sort(whole), whole)) == ints and dtype(uniqueCounts(whole).counts) == ints
  assert dtype(inv(asarray([[2, 1], [1, 1]], backend = backend))) == floats
  assert dtype(randomState(0).randomSample(3, backend)) == floats and dtype(randomState(0).randint(9, [3], backend = backend)) == ints
  assert resultType(whole, asarray([1.0], dtFloat32, backend)) == floats
  # a dtype somebody names never changes
  assert dtype(zeros(3, dtFloat32, backend)) == dtFloat32 and dtype(astype(whole, dtFloat32)) == dtFloat32
  if held(dtFloat64, backend): return
  assert arrayNamespaceInfo().dtypes(backend) == @[dtBool, dtInt32, dtUint32, dtFloat32] and floats == dtFloat32 and ints == dtInt32
  assert fails(zeros(3, dtFloat64, backend)) and fails(astype(whole, dtInt64)) and fails(asarray([1.0], dtFloat64, backend))
  assert fails(asarray([1 + 2'j], backend = backend)) and fails(to(asarray([1.0]), backend))
  assert $to(astype(asarray([1.5]), dtFloat32), backend) == "[1.5]"
  var big = 1 shl 30
  assert $asarray(@[big], backend = backend) == "[1073741824]"
  if int64(high(int)) > 4294967296'i64:
    big = big * 8
    assert fails(asarray(@[big], backend = backend))                    # it does not fit, and no digit is lost in silence
  when failuresCanBeCaught:
    var said = ""
    try: discard zeros(3, dtFloat64, backend)
    except ArrayError as e: said = e.msg
    assert said == "the backend " & name(backend) & " has no float64. It holds bool, int32, uint32, float32"

proc main() {.raises: ArrayError.} =
  for backend in Backend:
    testDefaults(backend)
    testFits(backend)
    testLines(backend)
    testDirections(backend)
    testScipy(backend)

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
