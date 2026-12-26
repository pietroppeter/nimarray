## How long `eigvals` and `eig` take on random tables: columns, function, microseconds (the best of many runs). `speed.sh` builds it on the library before and after.
import std/[monotimes, times, strutils]
import nimarray
for n in [3, 10, 50, 200]:
  let a = randomSample(randomState(1), [n, n])
  for vectors in [false, true]:
    var best = 1e18
    let runs = max(1, 2000 div (n * n))
    for turn in 0 ..< (if n < 100: 60 else: 7):
      let start = getMonoTime()
      for k in 0 ..< runs:
        if vectors: discard eig(a)
        else: discard eigvals(a)
      best = min(best, float((getMonoTime() - start).inNanoseconds) / 1e3 / float(runs))
    echo n, " ", (if vectors: "eig" else: "eigvals"), " ", formatFloat(best, ffDecimal, 1)
