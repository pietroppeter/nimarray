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
  ("median-centre", "a median, which the standard does not have"),
]
  ## The formulas of `formulas/formulas.json` that nimarray cannot write yet, each with what
  ## it waits for.

# formula: linear-predictor
proc linearPredictor*(X, w, b: Array): Array {.canFail.} =
  result = X ∙ w + b

# formula: sigmoid
proc sigmoid*(z: Array): Array {.canFail.} =
  result = 1 / (1 + exp(-z))

# formula: log-loss
proc logLoss*(y, p: Array): Array {.canFail.} =
  result = -mean(y * log(p) + (1 - y) * log(1 - p))

# formula: logistic-gradient
proc logisticGradient*(X, y, w: Array): Array {.canFail.} =
  let p = 1 / (1 + exp(-(X ∙ w)))
  result = X.T ∙ (p - y) / shape(y)[0]

# formula: gradient-step
proc gradientStep*(w, grad, rate: Array): Array {.canFail.} =
  result = copy(w)
  result -= rate * grad

# formula: least-squares-step
proc leastSquaresStep*(X, y, w, rate: Array): Array {.canFail.} =
  result = w - rate * 2 / shape(y)[0] * X.T ∙ (X ∙ w - y)

# formula: mean-squared-error
proc meanSquaredError*(y, pred: Array): Array {.canFail.} =
  result = mean((y - pred) ^ 2)

# formula: softmax
proc softmax*(Z: Array): Array {.canFail.} =
  let e = exp(Z - max(Z, axis = 1, keepdims = true))
  result = e / sum(e, axis = 1, keepdims = true)

# formula: logsumexp
proc logsumexp*(a: Array): Array {.canFail.} =
  let m = max(a)
  result = m + log(sum(exp(a - m)))

# formula: standardize
proc standardize*(X: Array): Array {.canFail.} =
  result = (X - mean(X, axis = 0)) / std(X, axis = 0)

# formula: min-max
proc minMax*(X: Array): Array {.canFail.} =
  let low = min(X, axis = 0)
  result = (X - low) / (max(X, axis = 0) - low)

# formula: normalize-rows
proc normalizeRows*(X: Array): Array {.canFail.} =
  let norms = sqrt(sum(X * X, axis = 1))
  result = X / norms[_, newaxis]

# formula: distances-expanded
proc distancesExpanded*(X, Y: Array): Array {.canFail.} =
  let XX = sum(X * X, axis = 1)[_, newaxis]
  let YY = sum(Y * Y, axis = 1)[newaxis, _]
  result = XX - 2 * X ∙ Y.T + YY

# formula: distances-broadcast
proc distancesBroadcast*(X, Y: Array): Array {.canFail.} =
  result = sqrt(sum((X[_, newaxis, _] - Y[newaxis, _, _]) ^ 2, axis = -1))

# formula: rbf-kernel
proc rbfKernel*(D, gamma: Array): Array {.canFail.} =
  result = exp(-gamma * D)

# formula: cosine-similarity
proc cosineSimilarity*(X, Y: Array): Array {.canFail.} =
  let nx = sqrt(sum(X * X, axis = 1))
  let ny = sqrt(sum(Y * Y, axis = 1))
  result = X ∙ Y.T / (nx[_, newaxis] * ny[newaxis, _])

# formula: covariance
proc covariance*(X: Array): Array {.canFail.} =
  let Xc = X - mean(X, axis = 0)
  result = Xc.T ∙ Xc / (shape(X)[0] - 1)

# formula: moving-average
proc movingAverage*(a: Array): Array {.canFail.} =
  let n = 3
  let c = cumulativeSum(a)
  c[n .. _] = c[n .. _] - c[_ ..< ^n]
  result = c[n - 1 .. _] / n

# formula: trapezoid
proc trapezoid*(x, y: Array): Array {.canFail.} =
  let d = x[1 .. _] - x[_ .. ^2]
  result = sum(d * (y[1 .. _] + y[_ .. ^2]) / 2.0)

# formula: central-difference
proc centralDifference*(f, h: Array): Array {.canFail.} =
  result = (f[2 .. _] - f[_ .. ^3]) / (2 * h)

# formula: relu
proc relu*(z: Array): Array {.canFail.} =
  result = maximum(z, 0)

# formula: hinge-loss
proc hingeLoss*(y, z: Array): Array {.canFail.} =
  result = mean(maximum(0, 1 - y * z))

# formula: clip-probabilities
proc clipProbabilities*(p, eps: Array): Array {.canFail.} =
  result = clip(p, eps, 1 - eps)

# formula: accuracy
proc accuracy*(y, pred: Array): Array {.canFail.} =
  result = mean(y == pred)

# formula: one-hot
proc oneHot*(y: Array): Array {.canFail.} =
  result = astype(y[_, newaxis] == arange(3, like = y), dtFloat64)

# formula: predict-class
proc predictClass*(P: Array): Array {.canFail.} =
  result = argmax(P, axis = 1)

# formula: nearest-centre
proc nearestCentre*(X, C: Array): Array {.canFail.} =
  result = argmin(sum((X[_, newaxis, _] - C[newaxis, _, _]) ^ 2, axis = -1), axis = 1)

# formula: power-iteration
proc powerIteration*(A, v: Array): Array {.canFail.} =
  let u = A ∙ v
  result = u / sqrt(u ∙ u)

# formula: normal-equations
proc normalEquations*(X, y: Array): Array {.canFail.} =
  result = solve(X.T ∙ X, X.T ∙ y)

# formula: conjugate-gradient-step
proc conjugateGradientStep*(A, x, r, p: Array): Array {.canFail.} =
  let alpha = r ∙ r / (p ∙ A ∙ p)
  result = x + alpha * p

# formula: reverse-and-last
proc reverseAndLast*(a: Array): Array {.canFail.} =
  result = a[^1 .. 0 | -1] - a[^1]

# formula: every-other-row
proc everyOtherRow*(X: Array): Array {.canFail.} =
  result = X[_ | 2, 1 .. _]

# formula: relu-mask
proc reluMask*(z: Array): Array {.canFail.} =
  result = copy(z)
  result[result < 0] = 0

# formula: floor-small
proc floorSmall*(W, eps: Array): Array {.canFail.} =
  result = copy(W)
  result[result < eps] = 0

# formula: floor-small-recorded
proc floorSmallRecorded*(W, eps: Array): Array {.canFail.} =
  result = where(W < eps, zerosLike(W), W)

# formula: step-gains
proc stepGains*(gains, update, grad: Array): Array {.canFail.} =
  let inc = update * grad < 0.0
  let dec = not inc
  result = copy(gains)
  result[inc] += 0.2
  result[dec] *= 0.8

# formula: two-branches
proc twoBranches*(x: Array): Array {.canFail.} =
  let pos = x >= 0
  let neg = not pos
  result = zerosLike(x)
  result[pos] = exp(x[pos]) - 1
  result[neg] = 1 - exp(-x[neg])

# formula: two-branches-recorded
proc twoBranchesRecorded*(x: Array): Array {.canFail.} =
  result = where(x >= 0, exp(x) - 1, 1 - exp(-x))

# formula: mean-of-finite
proc meanOfFinite*(x: Array): Array {.canFail.} =
  result = mean(x[isfinite(x)])

# formula: mean-of-finite-recorded
proc meanOfFiniteRecorded*(x: Array): Array {.canFail.} =
  let ok = isfinite(x)
  result = sum(where(ok, x, zerosLike(x))) / countNonzero(ok)

# formula: class-mean
proc classMean*(X, y: Array): Array {.canFail.} =
  result = mean(X[y == 1], axis = 0)

# formula: bins-in-use
proc binsInUse*(hits, total: Array): Array {.canFail.} =
  let used = total != 0
  result = hits[used] / total[used]

# formula: drop-null-space
proc dropNullSpace*(V, w: Array): Array {.canFail.} =
  result = V[_, w > 0]

# formula: sort-eigenvectors
proc sortEigenvectors*(V, w: Array): Array {.canFail.} =
  result = V[_, argsort(w)[_ | -1]]

# formula: decode-labels
proc decodeLabels*(classes, codes: Array): Array {.canFail.} =
  result = classes[codes]

# formula: some-columns
proc someColumns*(X: Array): Array {.canFail.} =
  result = X[_, @[2, 0]]

# formula: marginal-covariance
proc marginalCovariance*(C, dims: Array): Array {.canFail.} =
  result = C.blockAt(dims, dims)

# formula: cross-entropy
proc crossEntropy*(P, y: Array): Array {.canFail.} =
  let rows = arange(shape(P)[0], backend(P))
  result = -mean(log(P.pointsAt(rows, y)))

# formula: responsibilities
proc responsibilities*(R, y: Array): Array {.canFail.} =
  result = zerosLike(R)
  result.setPointsAt(arange(shape(R)[0]), y, 1)

# formula: last-axis-steps
proc lastAxisSteps*(w: Array): Array {.canFail.} =
  result = w[…, 1 .. ^1] - w[…, 0 .. ^2]

# formula: columns-of-points
proc columnsOfPoints*(x: Array): Array {.canFail.} =
  result = x[ellipsis, newaxis] * asarray([1.0, 10.0], like = x)

# formula: analytic-signal
proc analyticSignal*(Xf: Array): Array {.canFail.} =
  let n = shape(Xf)[ndim(Xf) - 1]
  result = copy(Xf)
  result[…, 1 .. n div 2 - 1] *= 2.0
  result[…, n div 2 + 1 .. ^1] = 0.0

# formula: low-pass
proc lowPass*(w: Array): Array {.canFail.} =
  let s = 1'j * w
  result = abs(1 / (1 + s))

# formula: roots-of-unity
proc rootsOfUnity*(n: Array): Array {.canFail.} =
  let k = arange(toInt(n), like = n)
  result = exp(2'j * pi * k / n)

# formula: fourier-by-definition
proc fourierByDefinition*(x: Array): Array {.canFail.} =
  let n = arange(size(x), like = x)
  let turns = exp(-2'j * pi * (n[_, newaxis] * n) / size(x))
  result = sum(turns * x, axis = 1)

# formula: cross-spectrum
proc crossSpectrum*(X, Y: Array): Array {.canFail.} =
  result = mean(conj(X) * Y, axis = 0)

# ---- By name

proc writes*(name: string): bool =
  ## Whether the formula writes into an array (an in-place operator, a write through the
  ## brackets) and needs a backend that can be written to (`capIndexed`). One value written
  ## through a mask, as in `relu-mask`, does not: a backend that records can take it.
  result = name == "gradient-step" or name == "moving-average" or name == "two-branches" or
           name == "responsibilities" or name == "analytic-signal"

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
  elif name == "predict-class": result = predictClass(x[0])
  elif name == "nearest-centre": result = nearestCentre(x[0], x[1])
  elif name == "power-iteration": result = powerIteration(x[0], x[1])
  elif name == "conjugate-gradient-step": result = conjugateGradientStep(x[0], x[1], x[2], x[3])
  elif name == "normal-equations": result = normalEquations(x[0], x[1])
  elif name == "reverse-and-last": result = reverseAndLast(x[0])
  elif name == "every-other-row": result = everyOtherRow(x[0])
  elif name == "relu-mask": result = reluMask(x[0])
  elif name == "floor-small": result = floorSmall(x[0], x[1])
  elif name == "floor-small-recorded": result = floorSmallRecorded(x[0], x[1])
  elif name == "step-gains": result = stepGains(x[0], x[1], x[2])
  elif name == "two-branches": result = twoBranches(x[0])
  elif name == "two-branches-recorded": result = twoBranchesRecorded(x[0])
  elif name == "mean-of-finite": result = meanOfFinite(x[0])
  elif name == "mean-of-finite-recorded": result = meanOfFiniteRecorded(x[0])
  elif name == "class-mean": result = classMean(x[0], x[1])
  elif name == "bins-in-use": result = binsInUse(x[0], x[1])
  elif name == "drop-null-space": result = dropNullSpace(x[0], x[1])
  elif name == "sort-eigenvectors": result = sortEigenvectors(x[0], x[1])
  elif name == "decode-labels": result = decodeLabels(x[0], x[1])
  elif name == "some-columns": result = someColumns(x[0])
  elif name == "marginal-covariance": result = marginalCovariance(x[0], x[1])
  elif name == "cross-entropy": result = crossEntropy(x[0], x[1])
  elif name == "responsibilities": result = responsibilities(x[0], x[1])
  elif name == "last-axis-steps": result = lastAxisSteps(x[0])
  elif name == "columns-of-points": result = columnsOfPoints(x[0])
  elif name == "analytic-signal": result = analyticSignal(x[0])
  elif name == "low-pass": result = lowPass(x[0])
  elif name == "roots-of-unity": result = rootsOfUnity(x[0])
  elif name == "fourier-by-definition": result = fourierByDefinition(x[0])
  elif name == "cross-spectrum": result = crossSpectrum(x[0], x[1])
  else: known = false
