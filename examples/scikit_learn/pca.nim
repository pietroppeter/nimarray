## `sklearn.decomposition.PCA`, written with nimarray: the directions in which a cloud of points spreads most, and the points seen along them.
## Many columns become a few, and as much as possible of the differences between the rows is kept.
##
## ```nim
## let two = pca(nComponents = 2).fit(X)
## let flat = two.transform(X)                  # a row for each row of X, with two numbers
## echo two.explainedVarianceRatio              # how much of the spread each of the two holds
## ```
##
## `fit` gives back the fitted model (decision 0078). Names are scikit-learn's in camelCase, without the underscore at the end of what was
## learnt. A direction may point either way: scikit-learn's rule is used, by which its largest number is positive.
import nimarray
import checks

type
  SvdSolver* = enum
    ## Which decomposition finds the directions.
    autoSolver                ## `covarianceEigh` for a table at least ten times taller than wide with up to 1000 columns, else `fullSvd`
    fullSvd                   ## the singular values of the table
    covarianceEigh            ## the eigenvectors of its covariances: faster for a tall table, with half the digits

  PCA* = object
    ## The settings, before it has seen anything. Made by `pca`.
    nComponents*: int         ## how many directions to keep; 0 is all there are
    share*: float             ## or: as many as hold more than this part of the spread; 0 when `nComponents` says it
    whiten*: bool             ## whether what is seen along a direction is divided by its spread
    svdSolver*: SvdSolver

  FittedPCA* = object
    ## What it has learnt. Made by `fit`.
    settings*: PCA
    components*: Array        ## the directions, one in each row, the one with the largest spread first
    explainedVariance*: Array ## how much the points spread along each
    explainedVarianceRatio*: Array   ## the same, as a part of the whole spread
    singularValues*: Array
    mean*: Array              ## the middle of the points
    noiseVariance*: float     ## the mean spread along the directions that were left out
    nComponents*: int         ## how many directions were kept
    svdSolver*: SvdSolver     ## which decomposition was used

proc pca*(nComponents = 0; whiten = false; svdSolver = autoSolver): PCA =
  ## Keeps `nComponents` directions, or all of them.
  PCA(nComponents: nComponents, share: 0.0, whiten: whiten, svdSolver: svdSolver)

proc pca*(share: float; whiten = false; svdSolver = autoSolver): PCA =
  ## Keeps as many directions as it takes to hold more than `share` of the spread, such as 0.9. In scikit-learn this is `n_components=0.9`.
  PCA(nComponents: 0, share: share, whiten: whiten, svdSolver: svdSolver)

proc pointed(directions: Array): Array {.raises: ArrayError.} =
  ## The rows, each turned so that its largest number is positive: scikit-learn's `svd_flip`.
  let largest = argmax(abs(directions), axis = 1, keepdims = true)
  result = directions * sign(takeAlongAxis(directions, largest, axis = 1))

proc fit*(s: PCA; X: Array): FittedPCA {.raises: ArrayError.} =
  ## Learns the directions of the rows of `X`.
  let rows = checkedRows(X)
  let (n, d) = (shape(X)[0], shape(X)[1])
  if n < 2: fail("X has one row, and one point has no spread")
  if s.nComponents < 0 or s.nComponents > min(n, d): fail("nComponents is " & $s.nComponents & ", and must be between 1 and " & $min(n, d) & ", or 0 for all")
  if s.share < 0.0 or s.share >= 1.0: fail("share is " & $s.share & ", and must be between 0 and 1")
  let middle = mean(rows, axis = 0)
  let solver = if s.svdSolver != autoSolver: s.svdSolver elif d <= 1000 and n >= 10 * d: covarianceEigh else: fullSvd

  var spread, singular, directions: Array
  if solver == fullSvd:
    let found = svd(rows - middle, fullMatrices = false)
    singular = found.S
    spread = singular ^ 2 / float(n - 1)
    directions = found.Vh
  else:
    let found = eigh((rows.T ∙ rows - float(n) * outer(middle, middle)) / float(n - 1))
    spread = maximum(flip(found.eigenvalues), 0.0)              # eigh gives the smallest first
    singular = sqrt(spread * float(n - 1))
    directions = flip(found.eigenvectors, axis = 1).T
  directions = pointed(directions)

  let part = spread / sum(spread)
  let all = shape(spread)[0]
  let k = if s.share > 0.0: min(all, toInt(countNonzero(cumulativeSum(part) <= s.share)) + 1)
          elif s.nComponents == 0: min(n, d) else: s.nComponents
  result = FittedPCA(settings: s, components: directions[0 ..< k, _], explainedVariance: spread[0 ..< k], explainedVarianceRatio: part[0 ..< k],
                     singularValues: singular[0 ..< k], mean: middle, noiseVariance: (if k < min(n, d): toFloat(mean(spread[k .. _])) else: 0.0),
                     nComponents: k, svdSolver: solver)

proc scale(m: FittedPCA): Array {.raises: ArrayError.} =
  ## What `whiten` divides by. A direction without any spread is divided by a rounding, and not by zero.
  result = maximum(sqrt(m.explainedVariance), finfo(dtype(m.explainedVariance)).eps)

proc transform*(m: FittedPCA; X: Array): Array {.raises: ArrayError.} =
  ## The rows of `X` seen along the directions: a column for each.
  let rows = checkedRows(X, shape(m.components)[1])
  result = rows ∙ m.components.T - m.mean ∙ m.components.T
  if m.settings.whiten: result = result / scale(m)

proc inverseTransform*(m: FittedPCA; Z: Array): Array {.raises: ArrayError.} =
  ## Back from what `transform` gives to the columns of `X`: what the directions left out held is lost.
  let rows = checkedRows(Z, m.nComponents)
  let stretched = if m.settings.whiten: rows * sqrt(m.explainedVariance) else: rows
  result = stretched ∙ m.components + m.mean
