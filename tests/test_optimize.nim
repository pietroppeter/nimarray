## The optimiser of examples/scipy/ (L-BFGS) beside SciPy's: the same steps and the same looks on functions whose
## lowest point is known, and on the nine regressions of scikit-learn (decision 0069), on every backend. Then what SciPy
## does not do: go on where the function has no number (decision 0075).
import std/assertions
import std/math
import nimarray
import ../tools/referee
import ../reference/scikit_learn/logistic_regression
import ../reference/scipy/optimize as scipysOptimize
import ../examples/scipy/optimize
import ../examples/scipy/search
import answers

include nimarray/compat/canfail

when defined(nimony):
  import std/syncio

proc isNear(a, b, within: float): bool = abs(a - b) <= within * max(1.0, abs(b))

proc check(condition: bool; label, what: string) =
  if not condition: echo "ERROR " & label & ": " & what
  assert condition

proc end1(x: Array): Array {.canFail.} = zeros(@[1], backend = backend(x))

proc functionAt(name: string; x: Array): (float, Array) {.canFail.} =
  ## The functions of tools/fits.py and their gradients, by the name of the case.
  let n = shape(x)[0]
  if name == "bowl" or name == "at-the-bottom":
    let i = arange(n, backend = backend(x))
    let off = x - (i + 1)
    result = (toFloat(sum(10.0 ^ i * off ^ 2)), 2.0 * 10.0 ^ i * off)
  elif name == "quartic": result = (toFloat(sum(x ^ 4)), 4.0 * x ^ 3)
  elif name == "exponentials": result = (toFloat(sum(exp(x) - 3.0 * x)), exp(x) - 3.0)
  elif name == "waves": result = (toFloat(sum(sin(x) + x * x / 50.0)), cos(x) + x / 25.0)
  elif name == "barrier": result = (toFloat(sum(x - log(x))), 1.0 - 1.0 / x)      # NaN where SciPy was told infinity
  else:
    let a = x[0 .. ^2]
    let off = x[1 .. ^1] - a ^ 2
    result = (toFloat(sum(100.0 * off ^ 2 + (1.0 - a) ^ 2)),
              concat(@[-400.0 * a * off - 2.0 * (1.0 - a), end1(x)]) + concat(@[end1(x), 200.0 * off]))

proc intOption(c: RefCase; name: string; default: int): int =
  if hasArg(c, name): arg(c, name).intValue else: default

proc walkOf(c: RefCase; backend: Backend; heights: var seq[float]): Descent {.canFail.} =
  result = lbfgs(given(c, "start", backend), maxiter = intOption(c, "maxiter", 15000),
                 maxfun = intOption(c, "maxfun", 15000), maxls = intOption(c, "maxls", 20))
  while result.why == walking:
    let (value, slopes) = functionAt(c.label, result.x)
    let steps = result.nit
    result.tell(value, slopes)
    if result.nit > steps: heights.add value

proc testDescents(backend: Backend) {.canFail.} =
  let file = parseReference(optimizeCases)
  assert file.problems.len == 0 and file.cases.len == 44 and file.scipy.len > 0
  for c in file.cases:
    if c.function != "lbfgsb": continue
    let name = c.label
    var heights: seq[float] = @[]
    let w = walkOf(c, backend, heights)
    let x = wanted(c, "x", backend)
    let lowest = wanted(c, "lowest", backend)
    let off = number(max(abs(w.x - lowest)))
    if name == "barrier":
      # SciPy is told infinity, stops at 5 and calls it a success; the lowest point is 1
      check answerText(c, "stop") == "loss" and number(x[0]) == 5.0, name, "SciPy no longer stops at 5: see decision 0075"
      check w.why == slope and off < 1e-5, name, "it did not arrive"
      continue
    let stop = answerText(c, "stop")
    let why = if stop == "slope": slope elif stop == "loss": loss elif stop == "steps": steps elif stop == "looks": looks else: stuck
    when defined(showUlps): echo name & ": " & $number(max(abs(w.x - x))) & " from SciPy, " & $off & " from the lowest"
    check w.why == why, name, "stopped because " & $w.why & ", SciPy: " & stop
    check int64(w.nit) == answer(c, "steps").i[0], name, $w.nit & " steps"
    check int64(w.nfev) == answer(c, "evaluations").i[0], name, $w.nfev & " looks"
    let theirs = answer(c, "heights").f
    check heights.len == theirs.len, name, "heights"
    var worst = 0.0
    for i in 0 ..< theirs.len: worst = max(worst, abs(heights[i] - theirs[i]) / max(1.0, abs(theirs[i])))
    when defined(showUlps): echo "  heights at most " & $worst & " apart"
    check worst < 1e-6, name, "the heights are up to " & $worst & " apart"
    check number(max(abs(w.x - x))) < 1e-8, name, "it is not where SciPy is"
    check isNear(w.fun, answer(c, "value").f[0], 1e-12), name, "the value"
    if w.success and name != "quartic": check off < 1e-4, name, "far from the lowest point"
    assert w.success == (stop == "slope" or stop == "loss")

proc along(name: string; a: float): (float, float) =
  ## The functions of one variable that Moré and Thuente tried their search on, and two more.
  proc twoHills(a, b1, b2: float): (float, float) =
    let g1 = sqrt(1.0 + b1 * b1) - b1
    let g2 = sqrt(1.0 + b2 * b2) - b2
    let right = sqrt((1.0 - a) * (1.0 - a) + b2 * b2)
    let left = sqrt(a * a + b1 * b1)
    result = (g1 * right + g2 * left, g1 * (a - 1.0) / right + g2 * a / left)
  if name == "slow-return":
    let under = a * a + 2.0
    result = (-a / under, (a * a - 2.0) / (under * under))
  elif name == "flat-start":
    let b = a + 0.004
    let cube = b * b * b
    result = (cube * b * b - 2.0 * cube * b, 5.0 * cube * b - 8.0 * cube)
  elif name == "bumpy":
    let turns = 39.0 * PI / 2.0
    var (v, s) = (1.0 - a, -1.0)
    if a >= 1.01: (v, s) = (a - 1.0, 1.0)
    elif a > 0.99: (v, s) = ((a - 1.0) * (a - 1.0) / 0.02 + 0.005, (a - 1.0) / 0.01)
    result = (v + 1.98 / (39.0 * PI) * sin(turns * a), s + 0.99 * cos(turns * a))
  elif name == "two-hills": result = twoHills(a, 0.001, 0.001)
  elif name == "hill-on-the-right": result = twoHills(a, 0.01, 0.001)
  elif name == "hill-on-the-left": result = twoHills(a, 0.001, 0.01)
  elif name == "forever-down": result = (-a, -1.0)
  else: result = (a * a + a, -2.0 * a - 1.0)

proc testSearch() {.canFail.} =
  ## The search alone, on numbers: it looks where SciPy's does, every time.
  let file = parseReference(optimizeCases)
  var tried = 0
  for c in file.cases:
    if c.function != "search": continue
    inc tried
    let scale = arg(c, "scale").floatValue
    var name = c.label                                 # without the scale at its end
    while name[name.len - 1] != '-': name.setLen(name.len - 1)
    name.setLen(name.len - 1)
    let theirs = answer(c, "looks").f
    let (v0, slope0) = along(name, 0.0)
    let down = -scale * slope0                          # the direction: straight down
    var s = startSearch(v0, -down * down, 1.0 / abs(down))
    for i in 1 ..< theirs.len:
      let x = s.t * down
      check not s.done and abs(x - theirs[i]) <= 1e-9 * abs(theirs[i]), c.label, "look " & $i & " at " & $x & ", SciPy at " & $theirs[i]
      let (v, slope) = along(name, scale * x)
      s.tell(v, scale * slope * down)
    check s.done == (answer(c, "steps").i[0] == 1), c.label, "SciPy stopped looking, and it did not"
  assert tried == 32

proc testRegressions(backend: Backend) {.canFail.} =
  ## Decision 0069: scikit-learn's walk, and then the lowest point.
  let file = parseReference(logisticRegressionCases)
  for c in file.cases:
    let X = given(c, "X", backend)
    let Y = columnsOfOnes(given(c, "y", backend), wanted(c, "classes", backend))
    let alpha = arg(c, "alpha").floatValue
    let intercept = arg(c, "intercept").boolValue
    let (k, d) = (shape(Y)[1], shape(X)[1])
    let p = if intercept: d + 1 else: d
    for tol in [arg(c, "tol").floatValue, 1e-8]:
      let close = tol == 1e-8
      # scikit-learn's own settings
      var w = lbfgs(zeros(@[k * p], backend = backend), gtol = tol, ftol = 64.0 * 2.220446049250313e-16,
                    maxiter = (if close: 1000 else: arg(c, "maxSteps").intValue), maxls = 50)
      while w.why == walking:
        let (value, slopes) = lossAndSlope(X, Y, reshape(w.x, @[k, p]), alpha, intercept)
        w.tell(number(value), reshape(slopes, @[k * p]))
      var fit = reshape(w.x, @[k, p])
      if k > 1 and intercept:                          # adding a number to every intercept changes nothing
        fit = concat(@[fit[_, 0 ..< d], fit[_, d .. _] - mean(fit[_, d .. _])], axis = 1)
      let theirs = if close: withIntercept(c, "closeCoef", "closeIntercept", backend) else: withIntercept(c, "coef", "intercept", backend)
      let lowest = withIntercept(c, "lowestCoef", "lowestIntercept", backend)
      let largest = number(max(abs(lowest)))
      let theirSteps = answer(c, if close: "closeSteps" else: "steps").i[0]
      let apart = number(max(abs(fit - theirs)))
      let off = number(max(abs(fit - lowest)))
      let left = number(max(abs(w.jac)))
      when defined(showUlps): echo c.label & " " & $tol & ": " & $w.nit & " steps (" & $theirSteps & "), " & $apart & " apart, " & $off & " off, " & $w.why
      check abs(int64(w.nit) - theirSteps) <= 1, c.label, $w.nit & " steps, scikit-learn " & $theirSteps
      if not close and answerText(c, "stop") == "steps":
        check w.why == steps, c.label, "it did not run out of steps"
        continue
      check w.success, c.label, "stopped because " & $w.why
      check apart <= 1e-6 * largest, c.label, $apart & " from scikit-learn"
      if w.why == slope: check off <= 2.0 * left * answer(c, "reach").f[0] + 1e-9, c.label, $off & " from the lowest point"

proc testManners() {.canFail.} =
  ## What it refuses, and what it does not lose.
  assert fails(lbfgs(zeros(@[2, 2])))
  var w = lbfgs(asarray(@[3, 4]))                      # whole numbers are a start too
  assert dtype(w.x) == dtFloat64
  assert refuses(w.tell(1.0, zeros(@[1])))             # it would broadcast, and be wrong
  # a function that writes every gradient over the last one
  let slopes = zeros(@[2])
  while w.why == walking:
    slopes[_] = 2.0 * w.x * asarray(@[1.0, 30.0])
    w.tell(toFloat(sum(w.x * w.x * asarray(@[1.0, 30.0]))), slopes)
  assert w.success and toFloat(max(abs(w.x))) < 1e-5
  assert refuses(w.tell(0.0, slopes))                  # it is over
  # nowhere to start
  var lostOne = lbfgs(asarray(@[-1.0]))
  let (value, slope) = functionAt("barrier", lostOne.x)
  lostOne.tell(value, slope)
  assert lostOne.why == lost and not lostOne.success
  # a barrier with two variables, one of them far away: SciPy finds no way down
  var far = lbfgs(asarray(@[30.0, 2.0]))
  while far.why == walking:
    let (value, slopes) = functionAt("barrier", far.x)
    far.tell(value, slopes)
  assert far.success and toFloat(max(abs(far.x - 1.0))) < 1e-5

proc main() {.canFail.} =
  for backend in Backend:
    testDescents(backend)
    testRegressions(backend)
  testSearch()
  testManners()

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
