## `sklearn.linear_model.LinearRegression`, written with nimarray: the plane through a cloud of points that misses them least. One least
## squares does it (`lstsq` of examples/scipy/linalg.nim), once the means are taken out.
##
## ```nim
## let line = linearRegression().fit(X, y)
## echo line.coef, " ", line.intercept, " ", line.score(X, y)
## ```
##
## `fit` gives back the fitted model (decision 0078). Names are scikit-learn's in camelCase, without the underscore at the end of what was learnt.
import nimarray
import ../scipy/linalg
import checks

type
  LinearRegression* = object
    ## The settings of a regression, before it has seen anything. Made by `linearRegression`.
    fitIntercept*: bool       ## whether the plane may pass beside zero
    tol*: float               ## columns that add less than this beside the most useful direction count as nothing

  FittedLinearRegression* = object
    ## What a regression has learnt. Made by `fit`.
    settings*: LinearRegression
    coef*: Array              ## a number for each column of X; for a `y` with several columns, a row of them for each
    intercept*: Array         ## what is added to every row; one for each column of `y`, or 0
    rank*: int                ## how many columns add something
    singular*: Array          ## the singular values of X, without its means

proc linearRegression*(fitIntercept = true; tol = 1e-6): LinearRegression =
  ## A regression that has not learnt yet, with scikit-learn's options and defaults.
  LinearRegression(fitIntercept: fitIntercept, tol: tol)

proc fit*(s: LinearRegression; X, y: Array): FittedLinearRegression {.raises: ArrayError.} =
  ## Learns from the rows of `X` and the number, or the numbers, that go with each in `y`.
  let rows = checkedRows(X)
  if ndim(y) != 1 and ndim(y) != 2: fail("y has " & $ndim(y) & " axes, and must have one or two")
  if shape(y)[0] != shape(X)[0]: fail("X has " & $shape(X)[0] & " rows, and y has " & $shape(y)[0])
  let told = astype(y, dtype(rows), copy = false)
  # with the means taken out of both, the best plane passes through zero
  let (left, up) = if s.fitIntercept: (mean(rows, axis = 0), mean(told, axis = 0)) else: (zeros(shape(X)[1], like = rows), zeros([], like = rows))
  let found = lstsq(rows - left, told - up, s.tol)
  result = FittedLinearRegression(settings: s, rank: found.rank, singular: found.s,
                                  coef: (if ndim(y) == 2: found.x.T else: found.x),
                                  intercept: (if s.fitIntercept: up - left ∙ found.x else: up))

proc predict*(m: FittedLinearRegression; X: Array): Array {.raises: ArrayError.} =
  ## The number, or the numbers, of each row.
  let columns = shape(m.coef)[ndim(m.coef) - 1]
  let rows = checkedRows(X, columns)
  result = (if ndim(m.coef) == 2: rows ∙ m.coef.T else: rows ∙ m.coef) + m.intercept

proc score*(m: FittedLinearRegression; X, y: Array): float {.raises: ArrayError.} =
  ## How much of the ups and downs of `y` it explains: 1 is all, 0 is no better than always answering the mean, and below 0 is worse. With
  ## several columns, the mean over them.
  let guesses = m.predict(X)
  if shape(guesses) != shape(y): fail("y has the shape " & $shape(y) & ", and the answers " & $shape(guesses))
  let missed = sum((y - guesses) ^ 2, axis = 0)
  let whole = sum((y - mean(astype(y, dtype(guesses)), axis = 0)) ^ 2, axis = 0)
  # a column that never changes is explained by the right number, and by no other
  result = toFloat(mean(where(whole > 0.0, 1.0 - missed / where(whole > 0.0, whole, 1.0), where(missed > 0.0, 0.0, 1.0))))
