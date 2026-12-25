## Which requests a fit spends its time in. The same fits as fits.nim, on the backend that holds a stopwatch (watch.nim): the
## loop is the one of `fit`, written out so that it can say which part is running. A line per kind of request:
## `classes columns rows part request calls nanoseconds items`, and the whole fit on the library's own backend as
## `classes columns rows fit whole 1 nanoseconds steps`. Built with -d:nimarrayBackends=watch.
import std/[monotimes, times, os, strutils]
import nimarray
import points, watch
import examples/scipy/optimize
import examples/scikit_learn/logistic_regression {.all.}

proc nsOf(start: MonoTime): float = float((getMonoTime() - start).inNanoseconds)

proc watched(X0, y0: Array): int =
  ## What `fit` does, part by part. The steps it took.
  part = "setup"
  let (X, y) = (to(X0, bkWatch), to(y0, bkWatch))
  spent = @[]
  let s = logisticRegression()
  checkRows(X)
  let labels = uniqueInverse(y)
  let found = shape(labels.values)[0]
  let rows = astype(X, dtFloat64)
  let first = if found == 2: 1 else: 0
  let Y = astype(expandDims(labels.inverseIndices, axis = 1) == arange(first, found, backend = bkWatch), dtFloat64)
  let (k, p) = (found - first, shape(X)[1] + 1)
  part = "optimiser"
  var w = lbfgs(zeros(@[k * p], backend = bkWatch), gtol = s.tol, ftol = 64.0 * 2.220446049250313e-16, maxiter = s.maxIter, maxls = 50)
  while w.why == walking:
    part = "loss"
    let (value, slopes) = lossAndSlope(rows, Y, reshape(w.x, @[k, p]), s)
    part = "optimiser"
    w.tell(value, reshape(slopes, @[k * p]))
  w.nit

let most = if paramCount() > 0: parseInt(paramStr(1)) else: 100_000
for (classes, columns, rows) in cases:
  if rows > most: continue
  let (X, y) = points(rows, columns, classes)
  var (whole, asked, total) = (1e30, 0.0, 0.0)
  var best: seq[Spent]
  var leastAsked = 1e30
  var steps, runs = 0
  # the two take turns, and the fastest of each counts
  while runs == 0 or (runs < 20 and total < 1.5e9):
    var start = getMonoTime()
    let model = logisticRegression().fit(X, y)
    whole = min(whole, nsOf(start))
    start = getMonoTime()
    steps = watched(X, y)
    total += nsOf(start) + whole
    asked = 0.0
    for s in spent: asked += s.ns
    if asked < leastAsked: (leastAsked, best) = (asked, spent)
    doAssert steps == model.nIter
    inc runs
  let head = $classes & " " & $columns & " " & $rows & " "
  echo head, "fit whole 1 ", formatFloat(whole, ffDecimal, 0), " ", steps
  for s in best:
    echo head, s.part, " ", s.what.replace(" ", "_"), " ", s.calls, " ", formatFloat(s.ns, ffDecimal, 0), " ", formatFloat(s.items, ffDecimal, 0)
