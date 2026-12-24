## Real formulas, written with nimarray: from scikit-learn, from SciPy and from textbooks.
## The same formulas in NumPy, with NumPy's values, come from `tools/formulas.py`
## (`formulas/formulas.json`, `reference/formulas.nim`), and `tests/test_formulas.nim` compares
## the two on every backend, on Nim, Nimony and JavaScript.
##
## The collection is meant to be reused: the user guide can show a formula from here, and the
## usage phase can start from it. To add one: write it in `tools/formulas.py`, run the script,
## then write it here under a line `# formula: <its name>`, and add its branch to `compute`.
##
## A line `# detour:` says what the formula would be with something nimarray does not have
## yet; `notYet` lists the formulas that cannot be written at all, and what each waits for.
## The post *How array formulas are written* reads this file and shows each formula beside
## NumPy's.
import nimarray

include nimarray/compat/canfail

const notYet* = [
  ("relu-mask", "writing through a mask: `z[z < 0] = 0`"),
  ("predict-class", "`argmax`"),
  ("nearest-centre", "`argmin`"),
  ("normal-equations", "`linalg.solve`"),
  ("median-centre", "`sort` as a function, and a median"),
]
  ## The formulas of `formulas/formulas.json` that nimarray cannot write yet, each with what
  ## it waits for.

# formula: linear-predictor
proc linearPredictor*(X, w, b: Array): Array {.canFail.} =
  result = (X @ w) + b

# formula: sigmoid
proc sigmoid*(z: Array): Array {.canFail.} =
  result = 1 / (1 + exp(-z))

# formula: log-loss
proc logLoss*(y, p: Array): Array {.canFail.} =
  result = -mean(y * log(p) + (1 - y) * log(1 - p))

# formula: logistic-gradient
# detour: X.T is matrixTranspose(X)
proc logisticGradient*(X, y, w: Array): Array {.canFail.} =
  let p = 1 / (1 + exp(-(X @ w)))
  result = (matrixTranspose(X) @ (p - y)) / shape(y)[0]

# formula: gradient-step
proc gradientStep*(w, grad, rate: Array): Array {.canFail.} =
  result = copy(w)
  result -= rate * grad

# formula: least-squares-step
# detour: X.T is matrixTranspose(X)
proc leastSquaresStep*(X, y, w, rate: Array): Array {.canFail.} =
  result = w - ((rate * 2 / shape(y)[0] * matrixTranspose(X)) @ ((X @ w) - y))

# formula: mean-squared-error
# detour: no power yet, so the square is a product
proc meanSquaredError*(y, pred: Array): Array {.canFail.} =
  let d = y - pred
  result = mean(d * d)

# formula: softmax
proc softmax*(Z: Array): Array {.canFail.} =
  let e = exp(Z - max(Z, axis = 1, keepdims = true))
  result = e / sum(e, axis = 1, keepdims = true)

# formula: logsumexp
proc logsumexp*(a: Array): Array {.canFail.} =
  let m = max(a)
  result = m + log(sum(exp(a - m)))

# formula: standardize
# detour: no std yet, so it is the root of the mean of the squares
proc standardize*(X: Array): Array {.canFail.} =
  let d = X - mean(X, axis = 0)
  result = d / sqrt(mean(d * d, axis = 0))

# formula: min-max
proc minMax*(X: Array): Array {.canFail.} =
  let low = min(X, axis = 0)
  result = (X - low) / (max(X, axis = 0) - low)

# formula: normalize-rows
proc normalizeRows*(X: Array): Array {.canFail.} =
  let norms = sqrt(sum(X * X, axis = 1))
  result = X / norms[_, newaxis]

# formula: distances-expanded
# detour: Y.T is matrixTranspose(Y)
proc distancesExpanded*(X, Y: Array): Array {.canFail.} =
  let XX = sum(X * X, axis = 1)[_, newaxis]
  let YY = sum(Y * Y, axis = 1)[newaxis, _]
  result = XX - ((2 * X) @ matrixTranspose(Y)) + YY

# formula: distances-broadcast
# detour: no power yet, so the square is a product
proc distancesBroadcast*(X, Y: Array): Array {.canFail.} =
  let d = X[_, newaxis, _] - Y[newaxis, _, _]
  result = sqrt(sum(d * d, axis = -1))

# formula: rbf-kernel
proc rbfKernel*(D, gamma: Array): Array {.canFail.} =
  result = exp(-gamma * D)

# formula: cosine-similarity
# detour: Y.T is matrixTranspose(Y)
proc cosineSimilarity*(X, Y: Array): Array {.canFail.} =
  let nx = sqrt(sum(X * X, axis = 1))
  let ny = sqrt(sum(Y * Y, axis = 1))
  result = (X @ matrixTranspose(Y)) / (nx[_, newaxis] * ny[newaxis, _])

# formula: covariance
# detour: Xc.T is matrixTranspose(Xc)
proc covariance*(X: Array): Array {.canFail.} =
  let Xc = X - mean(X, axis = 0)
  result = (matrixTranspose(Xc) @ Xc) / (shape(X)[0] - 1)

# formula: moving-average
proc movingAverage*(a: Array): Array {.canFail.} =
  let n = 3
  let c = cumulativeSum(a)
  c[n .. ^1] = c[n .. ^1] - c[0 .. ^(n + 1)]
  result = c[n - 1 .. ^1] / n

# formula: trapezoid
proc trapezoid*(x, y: Array): Array {.canFail.} =
  let d = x[1 .. ^1] - x[0 .. ^2]
  result = sum(d * (y[1 .. ^1] + y[0 .. ^2]) / 2.0)

# formula: central-difference
proc centralDifference*(f, h: Array): Array {.canFail.} =
  result = (f[2 .. ^1] - f[0 .. ^3]) / (2 * h)

# formula: relu
# detour: maximum takes two arrays, not an array and a number
proc relu*(z: Array): Array {.canFail.} =
  result = maximum(z, zerosLike(z))

# formula: hinge-loss
# detour: maximum takes two arrays, not an array and a number
proc hingeLoss*(y, z: Array): Array {.canFail.} =
  let losses = 1 - y * z
  result = mean(maximum(zerosLike(losses), losses))

# formula: clip-probabilities
proc clipProbabilities*(p, eps: Array): Array {.canFail.} =
  result = clip(p, eps, 1 - eps)

# formula: accuracy
proc accuracy*(y, pred: Array): Array {.canFail.} =
  result = mean(y == pred)

# formula: one-hot
proc oneHot*(y: Array): Array {.canFail.} =
  result = astype(y[_, newaxis] == arange(3, backend = backend(y)), dtFloat64)

# formula: power-iteration
proc powerIteration*(A, v: Array): Array {.canFail.} =
  let u = A @ v
  result = u / sqrt(u @ u)

# formula: conjugate-gradient-step
proc conjugateGradientStep*(A, x, r, p: Array): Array {.canFail.} =
  let alpha = (r @ r) / ((p @ A) @ p)
  result = x + alpha * p

# formula: reverse-and-last
proc reverseAndLast*(a: Array): Array {.canFail.} =
  result = a[^1 .. 0 | -1] - a[^1]

# formula: every-other-row
proc everyOtherRow*(X: Array): Array {.canFail.} =
  result = X[_ | 2, 1 .. ^1]

# ---- By name

proc writes*(name: string): bool =
  ## Whether the formula writes into an array (an in-place operator, a write through the
  ## brackets): it then needs a backend that can be written to (`capIndexed`).
  result = name == "gradient-step" or name == "moving-average"

proc compute*(name: string; x: seq[Array]; known: var bool): Array {.canFail.} =
  ## The formula of that name on its arguments, in the order `formulas/formulas.json` gives
  ## them. `known` is false, and the answer is the first argument, when no formula here has
  ## the name: it is in `notYet`, or it is new.
  known = true
  result = x[0]
  if name == "linear-predictor": result = linearPredictor(x[0], x[1], x[2])
  elif name == "sigmoid": result = sigmoid(x[0])
  elif name == "log-loss": result = logLoss(x[0], x[1])
  elif name == "logistic-gradient": result = logisticGradient(x[0], x[1], x[2])
  elif name == "gradient-step": result = gradientStep(x[0], x[1], x[2])
  elif name == "least-squares-step": result = leastSquaresStep(x[0], x[1], x[2], x[3])
  elif name == "mean-squared-error": result = meanSquaredError(x[0], x[1])
  elif name == "softmax": result = softmax(x[0])
  elif name == "logsumexp": result = logsumexp(x[0])
  elif name == "standardize": result = standardize(x[0])
  elif name == "min-max": result = minMax(x[0])
  elif name == "normalize-rows": result = normalizeRows(x[0])
  elif name == "distances-expanded": result = distancesExpanded(x[0], x[1])
  elif name == "distances-broadcast": result = distancesBroadcast(x[0], x[1])
  elif name == "rbf-kernel": result = rbfKernel(x[0], x[1])
  elif name == "cosine-similarity": result = cosineSimilarity(x[0], x[1])
  elif name == "covariance": result = covariance(x[0])
  elif name == "moving-average": result = movingAverage(x[0])
  elif name == "trapezoid": result = trapezoid(x[0], x[1])
  elif name == "central-difference": result = centralDifference(x[0], x[1])
  elif name == "relu": result = relu(x[0])
  elif name == "hinge-loss": result = hingeLoss(x[0], x[1])
  elif name == "clip-probabilities": result = clipProbabilities(x[0], x[1])
  elif name == "accuracy": result = accuracy(x[0], x[1])
  elif name == "one-hot": result = oneHot(x[0])
  elif name == "power-iteration": result = powerIteration(x[0], x[1])
  elif name == "conjugate-gradient-step": result = conjugateGradientStep(x[0], x[1], x[2], x[3])
  elif name == "reverse-and-last": result = reverseAndLast(x[0])
  elif name == "every-other-row": result = everyOtherRow(x[0])
  else: known = false
