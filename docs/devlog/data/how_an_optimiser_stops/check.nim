## Runs walk.nim on the fits of fits.py and in Rosenbrock's valley, and compares its answers with
## scikit-learn's and SciPy's (expected.nim). Prints a line for each fit and one that says it is all right.
## targets.sh runs it on Nim, on JavaScript and on Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import std/math
import nimarray, nimarray/random
import walk, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

type Fit* = object
  X*, y*: Array            ## for three classes, a column of `y` for each
  C*: float
  classes*: int

proc seeded(n, p, seed: int; C: float; sizes: seq[float]; twin: bool; classes = 2): Fit {.raises: ArrayError.} =
  ## The data of fits.py, bit for bit: only `randomSample` is drawn.
  let r = randomState(seed)
  var X = randomSample(r, @[n, p]) * 2.0 - 1.0
  if twin: X[_, 1] = X[_, 0] + 0.01 * X[_, 1]
  var y: Array
  if classes == 2:
    let w = randomSample(r, p) * 4.0 - 2.0
    let z = X ∙ w
    y = astype(randomSample(r, n) < 1.0 / (1.0 + exp(-z)), dtFloat64)
  else:
    let W = randomSample(r, @[p, classes]) * 6.0 - 3.0
    let z = X ∙ W - log(-log(randomSample(r, @[n, classes])))
    y = astype(z == max(z, axis = 1, keepdims = true), dtFloat64)
  if sizes.len > 0: X = X * asarray(sizes)
  Fit(X: X, y: y, C: C, classes: classes)

proc fits*(): seq[Fit] {.raises: ArrayError.} =
  @[seeded(200, 5, 1, 1.0, @[], false), seeded(200, 5, 1, 1e4, @[], false),
    seeded(200, 5, 1, 1.0, @[1.0, 10.0, 100.0, 1000.0, 10000.0], false), seeded(200, 5, 2, 1e4, @[], true),
    seeded(300, 4, 3, 1.0, @[], false, 3), seeded(5000, 50, 4, 1.0, @[], false)]

proc lossAndSlope*(f: Fit; w: Array): (float, Array) {.raises: ArrayError.} =
  ## scikit-learn's loss of a logistic regression, divided by the number of rows, and its gradient.
  ## The intercept is last, and carries no penalty.
  let n = f.X.shape[0]
  let p = f.X.shape[1]
  let l2 = 1.0 / (f.C * float(n))
  if f.classes == 2:
    let c = w[0 ..< p]
    let z = f.X ∙ c + w[p]
    let v = mean(logaddexp(0.0, z) - f.y * z) + l2 / 2.0 * (c ∙ c)
    let r = (1.0 / (1.0 + exp(-z)) - f.y) / float(n)
    result = (toFloat(v), concat(@[f.X.T ∙ r + l2 * c, reshape(sum(r), @[1])]))
  else:
    let W = reshape(w, @[p + 1, f.classes])          # scikit-learn's order: class after class, for each column
    let c = W[0 ..< p, _]
    let Z = f.X ∙ c + W[p, _]
    let top = max(Z, axis = 1, keepdims = true)
    let whole = top + log(sum(exp(Z - top), axis = 1, keepdims = true))
    let v = sum(whole - sum(f.y * Z, axis = 1, keepdims = true)) / float(n) + l2 / 2.0 * sum(c * c)
    let R = (exp(Z - whole) - f.y) / float(n)
    result = (toFloat(v), reshape(concat(@[f.X.T ∙ R + l2 * c, sum(R, axis = 0, keepdims = true)]), @[(p + 1) * f.classes]))

proc fit*(f: Fit; tol = 1e-4; most = 100): Walk {.raises: ArrayError.} =
  let size = if f.classes == 2: f.X.shape[1] + 1 else: (f.X.shape[1] + 1) * f.classes
  result = walkFrom(zeros(@[size]), tol, most = most)
  while result.why == walking:
    let (v, g) = lossAndSlope(f, result.x)
    tell(result, v, g)
  if f.classes > 2:                                  # the intercepts' sum is free: make it zero, as scikit-learn does
    let last = size - f.classes
    result.x = copy(result.x)
    result.x[last .. _] -= mean(result.x[last .. _])

proc valleyAt*(x: Array): (float, Array) {.raises: ArrayError.} =
  ## Rosenbrock's valley, written with floats.
  let a = toFloat(x[0])
  let b = toFloat(x[1])
  let off = b - a * a
  result = ((1.0 - a) * (1.0 - a) + 100.0 * off * off, asarray(@[-2.0 * (1.0 - a) - 400.0 * a * off, 200.0 * off]))

type Row* = object
  name*: string
  tol*: float
  steps*, theirs*: int
  apart*: float            ## the largest difference from scikit-learn's coefficients
  off*, theirOff*: float   ## the largest difference from the lowest point, ours and scikit-learn's
  slope*, reach*: float
  why*: Why

proc compare*(): seq[Row] {.raises: ArrayError.} =
  let data = fits()
  result = @[]
  for i in 0 ..< answers.len:
    let e = answers[i]
    let w = fit(data[i div 2], e.tol, 100)
    let lowest = asarray(e.lowest)
    result.add Row(name: e.name, tol: e.tol, steps: w.steps, theirs: e.steps, apart: largest(w.x - asarray(e.coef)),
                   off: largest(w.x - lowest), theirOff: largest(asarray(e.coef) - lowest),
                   slope: largest(w.g), reach: e.reach, why: w.why)

proc valleyWalk*(): (Walk, float) {.raises: ArrayError.} =
  ## The walk in the valley, and the largest difference from SciPy's at any step.
  var w = walkFrom(asarray(@[-1.2, 1.0]), tol = 1e-6)
  var worst = 0.0
  var step = 0
  while w.why == walking:
    let here = w.x
    let (v, g) = valleyAt(here)
    tell(w, v, g)
    if w.steps > step:
      sure step < valley.len, "more steps than SciPy in the valley"
      worst = max(worst, max(abs(toFloat(here[0]) - valley[step][0]), abs(toFloat(here[1]) - valley[step][1])))
      step = w.steps
  result = (w, worst)

proc checkWalk*(aloud = true): string {.raises: ArrayError.} =
  var worst = 0.0
  for r in compare():
    if aloud: echo r.name, ", tol ", $asarray(r.tol), ": ", $r.steps, " steps (", $r.theirs, "), apart ", $asarray(r.apart), ", off ", $asarray(r.off), " (", $asarray(r.theirOff), "), ", $r.why
    sure abs(r.steps - r.theirs) <= 1, "the steps of " & r.name
    if r.why == steps:                                # neither has arrived: nothing to compare but that
      sure r.steps == 100, "how many steps, " & r.name
      continue
    sure r.apart < 1e-6, "scikit-learn's coefficients, " & r.name
    if r.why == slope:
      sure r.off <= 2.0 * r.slope * r.reach, "how far from the lowest point, " & r.name
      worst = max(worst, r.apart)
  let (w, off) = valleyWalk()
  sure w.steps == valley.len and w.calls == valleyCalls, "the steps in the valley: " & $w.steps & ", " & $w.calls
  sure off < 1e-9, "SciPy's walk in the valley"
  var still = walkFrom(asarray(@[1.0, 1.0]))          # already at the bottom
  tell(still, valleyAt(still.x)[0], valleyAt(still.x)[1])
  sure still.why == slope and still.steps == 0, "a start at the bottom"
  result = "walk: ok, " & $w.steps & " steps in the valley, at most " & $asarray(off) & " from SciPy's; the fits at most " & $asarray(worst) & " from scikit-learn's"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkWalk()
  try: main()
  except ArrayError as e: echo e.msg
