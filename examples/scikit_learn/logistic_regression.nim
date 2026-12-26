## `sklearn.linear_model.LogisticRegression`, written with narry: learns from rows of numbers and their classes
## to tell the class of a new row. The same loss, the same penalty and the same optimiser with the same settings, so
## it takes scikit-learn's steps and stops where scikit-learn stops (decisions 0067 and 0069).
##
## ```nim
## let model = logisticRegression(alpha = 0.1).fit(X, y)
## echo model.predict(new)
## ```
##
## `fit` gives back the fitted model, and does not change the settings it was called on (decision 0078). Names are
## scikit-learn's in camelCase, without the underscore at the end of what was learnt: `coef_` is `coef`.
import narry
import ../floats
import ../scipy/optimize
import ../scipy/special

type
  LogisticRegression* = object
    ## The settings of a regression, before it has seen anything. Made by `logisticRegression`.
    alpha*: float             ## how strongly large coefficients are discouraged; 0 is not at all
    fitIntercept*: bool       ## whether each class has a number of its own, added to every row
    tol*: float               ## it stops when no slope is over this
    maxIter*: int             ## or after so many steps

  FittedLogisticRegression* = object
    ## What a regression has learnt. Made by `fit`.
    settings*: LogisticRegression
    classes*: Array           ## the different classes, sorted
    coef*: Array              ## a row for each class, a number for each column; for two classes, only the second's row
    intercept*: Array         ## a number for each row of `coef`; zeros without `fitIntercept`
    nIter*: int               ## the steps it took
    why*: Why                 ## why it stopped

proc logisticRegression*(alpha = 1.0; fitIntercept = true; tol = 1e-4; maxIter = 100): LogisticRegression =
  ## A regression that has not learnt yet, with scikit-learn's options and defaults.
  LogisticRegression(alpha: alpha, fitIntercept: fitIntercept, tol: tol, maxIter: maxIter)

proc converged*(m: FittedLogisticRegression): bool = m.why == slope or m.why == loss
  ## Whether it arrived. scikit-learn warns when it did not.

# ---- the loss

proc slopesAndLoss(X, Y, w: Array; s: LogisticRegression): Array {.raises: ArrayError.} =
  ## How surprised the coefficients `w` are by the classes, plus the penalty: the slope along each of them, and the loss
  ## itself last. In one array, because on a GPU each array that is read is a wait. `Y` has a 1 where a row
  ## is of a class; `w` has a row for each column of `Y`, the intercept last.
  let n = float(shape(X)[0])
  let d = shape(X)[1]
  let coef = w[_, 0 ..< d]
  var z = X ∙ coef.T
  if s.fitIntercept: z = z + w[_, d]
  # the logarithm for the loss and the probabilities for the slope, from the same exponentials
  let two = shape(Y)[1] == 1
  let (total, chances) = if two: logaddexpAndExpit(z) else: logsumexpAndSoftmax(z, axis = 1)
  let surprise = total - (if two: Y * z else: sum(Y * z, axis = 1, keepdims = true))
  let off = chances - Y
  let value = sum(surprise) / n + s.alpha / (2.0 * n) * sum(coef * coef)
  var slopes = (off.T ∙ X + s.alpha * coef) / n
  if s.fitIntercept:
    slopes = concat([slopes, sum(off, axis = 0, keepdims = true).T / n], axis = 1)
  result = concat([reshape(slopes, [-1]), reshape(value, [1])])

# ---- learning

proc checkRows(X: Array) {.raises: ArrayError.} =
  if ndim(X) != 2: fail("X has " & $ndim(X) & " axes, and must have two: rows and columns")
  if not toBool(all(isfinite(X))): fail("X has a NaN or an infinity")

proc fit*(s: LogisticRegression; X, y: Array): FittedLogisticRegression {.raises: ArrayError.} =
  ## Learns from the rows of `X` and their classes `y`: whole numbers or bools, in any order and with any gaps.
  checkRows(X)
  if ndim(y) != 1: fail("y has " & $ndim(y) & " axes, and must have one: a class for each row")
  if shape(y)[0] != shape(X)[0]: fail("X has " & $shape(X)[0] & " rows, and y has " & $shape(y)[0] & " classes")
  if isdtype(dtype(y), "real floating") and not toBool(all(y == round(y))): fail("y has fractions: these are not classes")
  let classes = uniqueValues(y)
  let found = shape(classes)[0]
  if found < 2: fail("y must have two classes or more, and has " & $found)
  let rows = astype(X, floatOf(X))
  # a column for each class, with a 1 in the rows of that class; two classes need only one, the second's
  let first = if found == 2: 1 else: 0
  let Y = astype(expandDims(y, axis = 1) == classes[first .. _], dtype(rows))
  let d = shape(X)[1]
  let (k, p) = (found - first, if s.fitIntercept: d + 1 else: d)

  # the optimiser reads its few numbers all the time, so they stay with the processor; the rows stay where they are
  var w = lbfgs(zeros(k * p, dtype(rows), bkCpu), gtol = s.tol, ftol = 64.0 * 2.220446049250313e-16,
                maxiter = s.maxIter, maxls = 50)
  while w.why == walking:
    let seen = to(slopesAndLoss(rows, Y, to(reshape(w.x, [k, p]), backend(rows)), s), bkCpu)
    w.tell(toFloat(seen[^1]), seen[0 ..< k * p])

  let learnt = to(reshape(w.x, [k, p]), backend(rows))
  var intercept = zeros(k, like = rows)
  if s.fitIntercept:
    intercept = learnt[_, d]
    if k > 1: intercept = intercept - mean(intercept)      # the same number added to every class changes nothing
  result = FittedLogisticRegression(settings: s, classes: classes, coef: learnt[_, 0 ..< d], intercept: intercept,
                                    nIter: w.nit, why: w.why)

# ---- answering

proc scores(m: FittedLogisticRegression; X: Array): Array {.raises: ArrayError.} =
  ## A column for each row of `coef`.
  checkRows(X)
  if shape(X)[1] != shape(m.coef)[1]:
    fail("X has " & $shape(X)[1] & " columns, and the regression learnt from " & $shape(m.coef)[1])
  result = X ∙ m.coef.T + m.intercept

proc isTwo(m: FittedLogisticRegression): bool {.raises: ArrayError.} = shape(m.classes)[0] == 2

proc decisionFunction*(m: FittedLogisticRegression; X: Array): Array {.raises: ArrayError.} =
  ## The score of each row for each class. For two classes there is one score: over 0 is the second class.
  result = scores(m, X)
  if m.isTwo: result = squeeze(result, axis = 1)

proc predict*(m: FittedLogisticRegression; X: Array): Array {.raises: ArrayError.} =
  ## The class of each row.
  let z = m.decisionFunction(X)
  let which = if m.isTwo: where(z > 0.0, 1, 0) else: argmax(z, axis = 1)
  result = take(m.classes, which, axis = 0)

proc predictProba*(m: FittedLogisticRegression; X: Array): Array {.raises: ArrayError.} =
  ## How likely each class is for each row: a column for each class, in the order of `classes`.
  let z = scores(m, X)
  result = if m.isTwo: expit(concat([-z, z], axis = 1)) else: softmax(z, axis = 1)

proc predictLogProba*(m: FittedLogisticRegression; X: Array): Array {.raises: ArrayError.} =
  ## The logarithm of `predictProba`, computed without it: it stays finite where a probability is too small for a float.
  let z = scores(m, X)
  result = if m.isTwo: logExpit(concat([-z, z], axis = 1)) else: z - logsumexp(z, axis = 1, keepdims = true)

proc score*(m: FittedLogisticRegression; X, y: Array): float {.raises: ArrayError.} =
  ## The part of the rows whose class it gets right.
  let answers = m.predict(X)
  if shape(answers) != shape(y): fail("X has " & $shape(X)[0] & " rows, and y has the shape " & $shape(y))
  result = toFloat(mean(answers == y))
