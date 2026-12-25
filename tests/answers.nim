## What the tests of the examples share: the arrays of a case of scikit-learn's or SciPy's
## (reference/scikit_learn/, reference/scipy/), and the loss of a logistic regression. Not a test.
import std/assertions
import nimarray
import ../tools/referee
import ../tools/conformance

include nimarray/compat/canfail

proc number*(a: Array): float {.canFail.} = values(a).f[0]

proc toArray*(a: RefArray; backend: Backend): Array {.canFail.} =
  var ok = true
  result = asarray(toValues(a, ok), backend)
  assert ok

proc given*(c: RefCase; name: string; backend: Backend): Array {.canFail.} =
  toArray(arrayArg(c, name), backend)

proc wanted*(c: RefCase; name: string; backend: Backend): Array {.canFail.} =
  toArray(answer(c, name), backend)

proc toRef*(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc columnsOfOnes*(y, classes: Array): Array {.canFail.} =
  ## A column for each class, with 1 where the row is of that class; for two classes, only the second's.
  let all = astype(expandDims(y, axis = 1) == classes, dtFloat64)
  result = if shape(classes)[0] == 2: all[_, 1 .. 1] else: all

proc lossAndSlope*(X, Y, w: Array; alpha: float; intercept: bool): (Array, Array) {.canFail.} =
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

proc withIntercept*(c: RefCase; coef, intercept: string; backend: Backend): Array {.canFail.} =
  result = wanted(c, coef, backend)
  if arg(c, "intercept").boolValue:
    result = concat(@[result, expandDims(wanted(c, intercept, backend), axis = 1)], axis = 1)
