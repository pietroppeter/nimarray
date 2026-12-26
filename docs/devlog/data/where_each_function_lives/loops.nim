## The functions of outside.nim again, as plain Nim loops: the numbers are taken out with `values`, and the answer put back with `asarray`. Prints milliseconds.
import std/monotimes
import narry
import ../../../../src/narry/[systems, factors]     # only to time the LU that `solve` keeps to itself

{.push boundChecks: off, overflowChecks: off, rangeChecks: off.}     # as narry has it in its own loops: a package may ask for it

proc median(x: Array): float =
  ## Quickselect: a sort that only follows the half the middle is in.
  var v = values(astype(x, dtFloat64)).f
  let n = v.len
  let middle = n div 2
  var (lo, hi) = (0, n - 1)
  while lo < hi:
    let pivot = v[(lo + hi) div 2]
    var (i, j) = (lo, hi)
    while i <= j:
      while v[i] < pivot: inc i
      while pivot < v[j]: dec j
      if i <= j:
        swap(v[i], v[j])
        inc i
        dec j
    if middle <= j: hi = j
    elif middle >= i: lo = i
    else: break
  if n mod 2 == 1: return v[middle]
  var below = v[0]
  for i in 1 ..< middle: below = max(below, v[i])
  (below + v[middle]) / 2.0

proc bincount(at, weights: Array; n: int): Array =
  let bins = values(at).i
  let w = values(weights).f
  var o = newSeq[float](n)
  for k in 0 ..< bins.len: o[int(bins[k])] += w[k]
  asarray(o)

proc lu(a: Array): tuple[LU: Array; order: seq[int]] =
  ## Row by row, as a textbook has it.
  let n = shape(a)[0]
  var m = values(a).f
  for i in 0 ..< n: result.order.add i
  for k in 0 ..< n:
    var p = k
    for i in k + 1 ..< n:
      if abs(m[i * n + k]) > abs(m[p * n + k]): p = i
    if p != k:
      for j in 0 ..< n: swap(m[k * n + j], m[p * n + j])
      swap(result.order[k], result.order[p])
    for i in k + 1 ..< n:
      let f = m[i * n + k] / m[k * n + k]
      m[i * n + k] = f
      for j in k + 1 ..< n: m[i * n + j] -= f * m[k * n + j]
  result.LU = reshape(asarray(m), [n, n])

{.pop.}

template fastest(name: string; body: untyped) =
  var best = Inf
  for round in 1 .. 7:
    let start = getMonoTime().ticks
    body
    best = min(best, float(getMonoTime().ticks - start) / 1e6)
  echo name, " ", best

let rng = randomState(1)
let v = randomSample(rng, [100000])
let bins = randint(rng, 0, 100, [100000])
let M = randomSample(rng, [200, 200])
let (LU, order) = lu(M)
doAssert toFloat(max(abs(take(M, asarray(order), axis = 0) - (tril(LU, k = -1) + eye(200)) ∙ triu(LU)))) < 1e-12
doAssert abs(toFloat(sum(bincount(bins, v, 100)) - sum(v))) < 1e-6
let s = sort(v)
doAssert median(v) == toFloat((s[49999] + s[50000]) / 2.0)
var seen = 0.0
fastest("median"): seen += median(v)
fastest("bincount"): discard bincount(bins, v, 100)
fastest("lu"): discard lu(M)
let large = randomSample(rng, [1000, 1000])
fastest("lu of 1000"): discard lu(large)
fastest("lu of 1000 inside"): discard triangles(Grid(rows: 1000, cols: 1000, w: 1, at: values(large).f))
doAssert seen > 0.0
