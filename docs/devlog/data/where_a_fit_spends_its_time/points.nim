## The rows the fits learn from: made from a seed, so that nimarray and scikit-learn learn from the same ones
## (nimarray's random numbers are NumPy's, decision 0041). fits.py makes them the same way.
import nimarray, nimarray/random
from docs/devlog/data/a_logistic_regression_like_scikit_learns/digits import nil

const cases* = [(2, 20, 100), (2, 20, 1000), (2, 20, 10_000), (2, 20, 100_000), (10, 64, 100), (10, 64, 1000), (10, 64, 1797),
                (10, 64, 10_000), (10, 64, 100_000)]
  ## How many classes, columns and rows. The one with 1797 rows is not made: it is the handwritten digits, all of them.

const written = staticRead("../a_logistic_regression_like_scikit_learns/digits.txt")

proc points*(rows, columns, classes: int): tuple[X, y: Array] =
  ## Rows of numbers between -1 and 1, and a class for each: the one with the highest score, by coefficients drawn first and
  ## with some noise, so that no line parts the classes and a fit has something to weigh.
  if rows == 1797: return digits.digits(written)
  var g = randomState(42)
  let truth = g.uniform(-1.0, 1.0, @[columns, classes])
  let X = g.uniform(-1.0, 1.0, @[rows, columns])
  let noise = g.uniform(-2.0, 2.0, @[rows, classes])
  (X, argmax(X.matmul(truth) + noise, axis = 1))
