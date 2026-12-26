## What the tests of the examples share: the arrays of a case of scikit-learn's or SciPy's
## (reference/scikit_learn/, reference/scipy/), the functions the optimiser
## walks down, and a logistic regression with its fit. Not a test.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../tools/conformance
import ../examples/scipy/optimize


proc number*(a: Array): float {.raises: ArrayError.} = values(a).f[0]

proc toArray*(a: RefArray; backend: Backend): Array {.raises: ArrayError.} =
  var ok = true
  result = asarray(toValues(a, ok), backend)
  assert ok

proc given*(c: RefCase; name: string; backend: Backend): Array {.raises: ArrayError.} =
  toArray(arrayArg(c, name), backend)

proc heldBy*(c: RefCase; backend: Backend): bool =
  ## Does the backend have the dtype of every array the case gives?
  result = true
  var ok = true
  for a in c.args:
    if a.kind == "array" and not held(dtypeNamed(a.arr.dtype, ok), backend): result = false

proc wanted*(c: RefCase; name: string; backend: Backend): Array {.raises: ArrayError.} =
  ## An answer, rounded to 32 bits for a backend that has no more.
  var ok = true
  var v = toValues(answer(c, name), ok)
  assert ok
  settled(v, backend)
  result = asarray(v, backend)

proc toRef*(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc columnsOfOnes*(y, classes: Array): Array {.raises: ArrayError.} =
  ## A column for each class, with 1 where the row is of that class; for two classes, only the second's.
  let all = astype(expandDims(y, axis = 1) == classes, dtFloat64)
  result = if shape(classes)[0] == 2: all[_, 1 .. 1] else: all

proc lossAndSlope*(X, Y, w: Array; alpha: float; intercept: bool): (Array, Array) {.raises: ArrayError.} =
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

proc withIntercept*(c: RefCase; coef, intercept: string; backend: Backend): Array {.raises: ArrayError.} =
  result = wanted(c, coef, backend)
  if arg(c, "intercept").boolValue:
    result = concat(@[result, expandDims(wanted(c, intercept, backend), axis = 1)], axis = 1)

proc end1(x: Array): Array {.raises: ArrayError.} = zeros(@[1], backend = backend(x))

proc functionAt*(name: string; x: Array): (float, Array) {.raises: ArrayError.} =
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

proc fitOf*(c: RefCase; tol: float; maxiter: int; backend: Backend): (Descent, Array) {.raises: ArrayError.} =
  ## The regression of a case fitted with the optimiser of examples/scipy/, at scikit-learn's own settings: the descent, and
  ## the coefficients as `lossAndSlope` has them.
  let X = given(c, "X", backend)
  let Y = columnsOfOnes(given(c, "y", backend), wanted(c, "classes", backend))
  let alpha = arg(c, "alpha").floatValue
  let intercept = arg(c, "intercept").boolValue
  let (k, d) = (shape(Y)[1], shape(X)[1])
  let p = if intercept: d + 1 else: d
  var w = lbfgs(zeros(@[k * p], backend = backend), gtol = tol, ftol = 64.0 * 2.220446049250313e-16,
                maxiter = maxiter, maxls = 50)
  while w.why == walking:
    let (value, slopes) = lossAndSlope(X, Y, reshape(w.x, @[k, p]), alpha, intercept)
    w.tell(number(value), reshape(slopes, @[k * p]))
  var fit = reshape(w.x, @[k, p])
  if k > 1 and intercept:                          # adding a number to every intercept changes nothing
    fit = concat(@[fit[_, 0 ..< d], fit[_, d .. _] - mean(fit[_, d .. _])], axis = 1)
  result = (w, fit)
