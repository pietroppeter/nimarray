## Times of indexing with nimarray, best of seven rounds, one line `name<tab>nanoseconds` each. A line
## that this commit cannot compile is left out, so the same file times the library before the step.
## measure.sh runs it.
import nimarray, std/[times, monotimes]
template t(title: string; n: int; body: untyped) =
  var best = 1e18
  for r in 0 .. 6:
    let s = getMonoTime()
    for q in 0 ..< n: body
    best = min(best, float((getMonoTime() - s).inNanoseconds) / float(n))
  echo title, "\t", int(best + 0.5)
let m = reshape(arange(12.0), @[3, 4])
let big = randomSample(randomState(1), @[1_000_000]) - 0.5
t "m[1, 2]", 20000: discard m[1, 2]
t "m[_, 0]", 20000: discard m[_, 0]
t "m[1, _] = 3", 20000: m[1, _] = 3
t "m[1, _] += 1", 20000: m[1, _] += 1
when declared(ellipsis):
  t "mask, 1e6", 5: discard big < 0.0
  let k = big < 0.0
  t "big[k]", 5: discard big[k]
  t "where(k, 0, big)", 5: discard where(k, zerosLike(big), big)
  let w = copy(big)
  t "w[k] = 0", 5: w[k] = 0
  t "w[k] += 1", 5: w[k] += 1
  let p = argsort(big)
  t "big[p]", 3: discard big[p]
  t "w[p] = big", 3: w[p] = big
