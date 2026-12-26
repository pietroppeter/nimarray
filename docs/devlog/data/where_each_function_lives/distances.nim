## Distances between the rows of two tables, 2,000 by 2,000 of 50 columns, written five ways with what a program can call of narry. Prints milliseconds.
import std/[monotimes, math]
import narry
template fastest(name: string; body: untyped) =
  var best = Inf
  for round in 1 .. 5:
    let start = getMonoTime().ticks
    body
    best = min(best, float(getMonoTime().ticks - start) / 1e6)
  echo name, " ", best
let rng = randomState(1)
let B = randomSample(rng, [2000, 50])
let C = randomSample(rng, [2000, 50])
proc whole(x, y: Array): Array =
  let d = expandDims(x, axis = 1) - expandDims(y, axis = 0)
  sqrt(sum(d * d, axis = -1))
proc byRow(x, y: Array): Array =
  result = zeros([shape(x)[0], shape(y)[0]])
  for i in 0 ..< shape(x)[0]:
    let d = y - x[i]
    result[i] = sqrt(sum(d * d, axis = -1))
proc byColumn(x, y: Array): Array =
  result = zeros([shape(x)[0], shape(y)[0]])
  for k in 0 ..< shape(x)[1]:
    let d = expandDims(x[_, k], axis = 1) - expandDims(y[_, k], axis = 0)
    result += d * d
  result = sqrt(result)
proc opened(x, y: Array): Array =
  let s = sum(x * x, axis = 1, keepdims = true) + expandDims(sum(y * y, axis = 1), axis = 0) - 2.0 * (x ∙ y.T)
  sqrt(maximum(s, 0.0))
{.push boundChecks: off, overflowChecks: off, rangeChecks: off.}
proc loop(x, y: Array): Array =
  let a = values(x).f
  let b = values(y).f
  let (n, m, w) = (shape(x)[0], shape(y)[0], shape(x)[1])
  var o = newSeq[float](n * m)
  for i in 0 ..< n:
    for j in 0 ..< m:
      var s = 0.0
      for k in 0 ..< w:
        let d = a[i * w + k] - b[j * w + k]
        s += d * d
      o[i * m + j] = sqrt(s)
  reshape(asarray(o), [n, m])
{.pop.}
doAssert toFloat(max(abs(byRow(B, C) - loop(B, C)))) < 1e-12
doAssert toFloat(max(abs(opened(B, C) - loop(B, C)))) < 1e-9
fastest("whole"): discard whole(B, C)
fastest("byRow"): discard byRow(B, C)
fastest("byColumn"): discard byColumn(B, C)
fastest("opened"): discard opened(B, C)
fastest("loop"): discard loop(B, C)
