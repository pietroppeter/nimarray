## Four functions that NumPy or SciPy have and the standard does not, written with what a program can call of narry, and timed. Prints milliseconds.
import std/monotimes
import narry
import ../../../../src/narry/[systems, factors]     # only to time the LU that `solve` keeps to itself

proc median(x: Array): Array =
  let s = sort(x)
  let n = size(x)
  (s[(n - 1) div 2] + s[n div 2]) / 2.0

proc bincount(at, weights: Array; n: int): Array =
  ## The weights in the order of their bins, a running sum, and its steps.
  let order = argsort(at)
  let running = cumulativeSum(take(weights, order, axis = 0), includeInitial = true)
  let ends = searchsorted(take(at, order, axis = 0), arange(n), side = "right")
  diff(concat(@[zeros([1]), take(running, ends, axis = 0)], axis = 0))

proc lu(a: Array): tuple[LU: Array; order: seq[int]] =
  ## A column at a time, with the largest number of the column brought up.
  let n = shape(a)[0]
  let m = copy(a)
  for i in 0 ..< n: result.order.add i
  for k in 0 ..< n - 1:
    let p = k + toInt(argmax(abs(m[k .. _, k])))
    if p != k:
      let above = copy(m[k])
      m[k] = m[p]
      m[p] = above
      swap(result.order[k], result.order[p])
    m[k + 1 .. _, k] /= m[k, k]
    let below = m[k + 1 .. _, k .. k]
    m[k + 1 .. _, k + 1 .. _] -= below * m[k .. k, k + 1 .. _]
  result.LU = m

proc cov(x: Array): Array =
  let c = x - mean(x, axis = 0, keepdims = true)
  c.T ∙ c / float(shape(x)[0] - 1)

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
doAssert toFloat(abs(sum(bincount(bins, v, 100)) - sum(v))) < 1e-6
fastest("median"): discard median(v)
fastest("bincount"): discard bincount(bins, v, 100)
fastest("lu"): discard lu(M)
fastest("lu inside"): discard triangles(Grid(rows: 200, cols: 200, w: 1, at: values(M).f))
let B = randomSample(rng, [2000, 50])
fastest("cov"): discard cov(B)
