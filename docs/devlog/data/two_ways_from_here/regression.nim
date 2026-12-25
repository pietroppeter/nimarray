## How long one step of a logistic regression takes with nimarray today: the loss and its gradient on
## 20,000 rows of 50 numbers, the fastest of nine. Beside it, the product that is slow.
## Run: nim r -d:release --path:src docs/devlog/data/two_ways_from_here/regression.nim
import std/[monotimes, times, strutils]
import nimarray

template fastest(label: string; body: untyped) =
  var best = high(int64)
  for round in 1 .. 9:
    let start = getMonoTime()
    body
    best = min(best, (getMonoTime() - start).inNanoseconds)
  echo label, ": ", formatFloat(best.float / 1e6, ffDecimal, 2), " ms"

let rng = randomState(0)
let X = rng.randn(20000, 50)
let y = astype(X[_, 0] > 0.0, dtFloat64)
let w = full(@[50], 0.01)
var kept = 0.0

fastest "z = X ∙ w": kept += toFloat((X ∙ w)[0])
fastest "exp(z)": kept += toFloat(exp(X[_, 1])[0])
fastest "loss and gradient":
  let p = 1 / (1 + exp(-(X ∙ w)))
  let loss = -mean(y * log(p) + (1 - y) * log(1 - p))
  let gradient = X.T ∙ (p - y) / shape(y)[0]
  kept += toFloat(loss) + toFloat(gradient[0])
fastest "X.T ∙ X": kept += toFloat((X.T ∙ X)[0, 0])
doAssert kept != 0
