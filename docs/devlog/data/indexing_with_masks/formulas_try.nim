## Real formulas that index with an array or an ellipsis, typed with the try-out `picks.nim`,
## and compared with NumPy's values (`numpy_values.nim`, which `formulas.py` writes with the
## NumPy side of each). On both backends where the formula does not write in place.
##
##   nim r formulas_try.nim · nim js -d:nodejs -r formulas_try.nim · nimony c -r, with --path to src/
when defined(nimony):
  import std/syncio
import nimarray except `[]`, `[]=`, toIndex, `…`, ellipsis
import picks, numpy_values
include nimarray/compat/canfail

# formula: floor-small
proc floorSmall(W, eps: Array): Array {.canFail.} =
  result = copy(W)
  result[result < eps] = 0

# formula: floor-small-recorded
proc floorSmallRecorded(W, eps: Array): Array {.canFail.} =
  result = where(W < eps, zerosLike(W), W)

# formula: step-gains
proc stepGains(gains, update, grad: Array): Array {.canFail.} =
  let inc = update * grad < 0.0
  let dec = logicalNot(inc)
  result = copy(gains)
  result[inc] = result[inc] + 0.2
  result[dec] = result[dec] * 0.8

# formula: two-branches
proc twoBranches(x: Array): Array {.canFail.} =
  let pos = x >= 0
  let neg = logicalNot(pos)
  result = zerosLike(x)
  result[pos] = exp(x[pos]) - 1
  result[neg] = 1 - exp(-x[neg])

# formula: two-branches-recorded
proc twoBranchesRecorded(x: Array): Array {.canFail.} =
  result = where(x >= 0, exp(x) - 1, 1 - exp(-x))

# formula: mean-of-finite
proc meanOfFinite(x: Array): Array {.canFail.} =
  result = mean(x[isfinite(x)])

# formula: mean-of-finite-recorded
proc meanOfFiniteRecorded(x: Array): Array {.canFail.} =
  let ok = isfinite(x)
  result = sum(where(ok, x, zerosLike(x))) / countNonzero(ok)

# formula: class-mean
proc classMean(X, y: Array): Array {.canFail.} =
  result = mean(X[y == 1], axis = 0)

# formula: bins-in-use
proc binsInUse(hits, total: Array): Array {.canFail.} =
  let used = total != 0
  result = hits[used] / total[used]

# formula: drop-null-space
proc dropNullSpace(V, w: Array): Array {.canFail.} =
  result = V[_, w > 0]

# formula: sort-eigenvectors
proc sortEigenvectors(V, w: Array): Array {.canFail.} =
  result = V[_, argsort(w)[_ | -1]]

# formula: decode-labels
proc decodeLabels(classes, codes: Array): Array {.canFail.} =
  result = classes[codes]

# formula: some-columns
proc someColumns(X: Array): Array {.canFail.} =
  result = X[_, @[2, 0]]

# formula: marginal-covariance
proc marginalCovariance(C, dims: Array): Array {.canFail.} =
  result = C[dims][_, dims]

# formula: cross-entropy
proc crossEntropy(P, y: Array): Array {.canFail.} =
  let rows = arange(shape(P)[0], backend = backend(P))
  result = -mean(log(P[rows, y]))

# formula: responsibilities
proc responsibilities(R, y: Array): Array {.canFail.} =
  result = zerosLike(R)
  result[arange(shape(R)[0]), y] = 1

# formula: last-axis-steps
proc lastAxisSteps(w: Array): Array {.canFail.} =
  result = w[…, 1 .. ^1] - w[…, 0 .. ^2]

# formula: columns-of-points
proc columnsOfPoints(x: Array): Array {.canFail.} =
  result = x[ellipsis, newaxis] * asarray(@[1.0, 10.0], backend = backend(x))

# formula: analytic-signal
proc analyticSignal(Xf: Array): Array {.canFail.} =
  let n = shape(Xf)[ndim(Xf) - 1]
  result = copy(Xf)
  result[…, 1 .. n div 2 - 1] *= 2.0
  result[…, n div 2 + 1 .. ^1] = 0.0

proc writes(name: string): bool =
  result = name == "floor-small" or name == "step-gains" or name == "two-branches" or
           name == "responsibilities" or name == "analytic-signal"

proc compute(name: string; x: seq[Array]): Array {.canFail.} =
  result = x[0]
  if name == "floor-small": result = floorSmall(x[0], x[1])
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
  else: fail("no formula " & name)

proc arrayOf(v: Numbers; backend: Backend): Array {.canFail.} =
  if v.whole: result = reshape(asarray(v.i, backend = backend), v.shape)
  else: result = reshape(asarray(v.f, backend = backend), v.shape)

proc distance(got, want: Array): float {.canFail.} =
  ## The largest difference, relative to NumPy's value.
  if shape(got) != shape(want): fail("the shapes differ: " & $shape(got) & " and " & $shape(want))
  result = 0.0
  let g = values(astype(got, dtFloat64)).f
  let w = values(astype(want, dtFloat64)).f
  var k = 0
  while k < g.len:
    var d = g[k] - w[k]
    if d < 0.0: d = -d
    var size = w[k]
    if size < 0.0: size = -size
    if size > 1.0: d = d / size
    if d > result: result = d
    k = k + 1

proc main() {.canFail.} =
  var wrong = 0
  for c in cases():
    for backend in Backend:
      if writes(c.name) and not has(backend, capIndexed): continue
      var x: seq[Array] = @[]
      for v in c.arguments: x.add arrayOf(v, backend)
      asked = 0
      let answer = compute(c.name, x)
      let d = distance(answer, arrayOf(c.answer, bkCpu))
      if d > 1e-15: wrong = wrong + 1
      echo c.name, "\t", name(backend), "\t", (if d == 0.0: "same" elif d <= 1e-15: "within 1e-15" else: "WRONG"), "\t", asked
  # an update through a mask changes a copy, and is lost
  let a = asarray(@[1.0, -2.0, 3.0])
  a[a < 0.0] += 10.0
  echo "update\tcpu\t", a, "\t0"
  if wrong > 0: echo "ERROR ", wrong, " formulas differ from NumPy"

try: main()
except ArrayError as e: echo "ERROR ", e.msg
