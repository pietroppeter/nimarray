## Times the whole fit of examples/scikit_learn/logistic_regression.nim, from a hundred rows to a hundred thousand: a line
## per case, `classes columns rows seconds steps`. The fastest of a few runs. `fits 10000` stops at that many rows.
import std/[monotimes, times, os, strutils]
import nimarray
import points
import examples/scikit_learn/logistic_regression

let most = if paramCount() > 0: parseInt(paramStr(1)) else: 100_000
for (classes, columns, rows) in cases:
  if rows > most: continue
  let (X, y) = points(rows, columns, classes)
  var (fastest, spent, runs, steps) = (1e30, 0.0, 0, 0)
  while runs == 0 or (runs < 20 and spent < 1.0):
    let start = getMonoTime()
    let model = logisticRegression().fit(X, y)
    let took = float((getMonoTime() - start).inNanoseconds) / 1e9
    fastest = min(fastest, took)
    spent += took
    inc runs
    steps = model.nIter
  echo classes, " ", columns, " ", rows, " ", formatFloat(fastest, ffDecimal, 6), " ", steps
