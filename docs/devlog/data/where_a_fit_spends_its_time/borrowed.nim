## The same fits with the matrix product or `exp` answered by somebody else (lent.nim): a line per case and way,
## `classes columns rows product exp seconds steps seconds-in-products seconds-in-exp largest-difference`, the last from the
## coefficients of the library's own. `borrowed 1000 2` stops at that many rows and runs only the way number 2: in JavaScript each
## way has a process of its own, since an engine compiles a loop for what it has seen it do. Built with -d:nimarrayBackends=watch -d:lent, and -d:mancer for Arraymancer's.
import std/[monotimes, times, os, strutils]
import nimarray
import points, watch, lent
import examples/scikit_learn/logistic_regression

proc f(x: float): string = formatFloat(x / 1e9, ffDecimal, 6)
let most = if paramCount() > 0: parseInt(paramStr(1)) else: 100_000
let only = if paramCount() > 1: parseInt(paramStr(2)) else: -1
when defined(js):
  const ways = [(ownProduct, ownExp), (wasmProduct, ownExp), (wasmProduct, wasmExp)]
else:
  openOpenblas()
  const ways = [(ownProduct, ownExp), (openblas, ownExp), (arraymancer, ownExp), (ownProduct, plainNimExp),
                (ownProduct, libmvec), (openblas, plainNimExp), (openblas, libmvec)]
for (classes, columns, rows) in cases:
  if rows > most: continue
  let (X0, y0) = points(rows, columns, classes)
  let (X, y) = (to(X0, bkWatch), to(y0, bkWatch))
  var fastest, inProducts, inExp = newSeq[float](ways.len)
  var steps = newSeq[int](ways.len)
  var coef = newSeq[Array](ways.len)
  for i in 0 ..< ways.len: fastest[i] = 1e30
  var (total, runs) = (0.0, 0)
  # the ways take turns, and the fastest run of each counts
  while runs == 0 or (runs < 20 and total < (if only >= 0: 1e9 else: 4e9)):
    for i, way in ways:
      if only >= 0 and i != only: continue
      (product, lent.exponential) = way
      when not defined(mancer):
        if product == arraymancer: continue
      spent = @[]
      let start = getMonoTime()
      let model = logisticRegression().fit(X, y)
      let took = float((getMonoTime() - start).inNanoseconds)
      total += took
      steps[i] = model.nIter
      coef[i] = model.coef
      if took < fastest[i]:
        fastest[i] = took
        (inProducts[i], inExp[i]) = (0.0, 0.0)
        for s in spent:
          if s.what.startsWith("product"): inProducts[i] += s.ns
          elif s.what == "uExp": inExp[i] += s.ns
    inc runs
  for i, way in ways:
    if steps[i] == 0: continue
    echo classes, " ", columns, " ", rows, " ", way[0], " ", way[1], " ", f(fastest[i]), " ", steps[i], " ", f(inProducts[i]), " ", f(inExp[i]), " ",
      (if only >= 0: "-" else: formatFloat(toFloat(max(abs(coef[i] - coef[0]))), ffScientific, 1))
