## The guide's worked example: a logistic regression trained by gradient descent, each line a
## formula from formulas/formulas.nim.
import nimarray

# ---- data
let X = asarray(@[@[0.5, 1.0], @[1.0, 2.0], @[1.5, 0.5], @[3.0, 2.5], @[3.5, 3.0], @[4.0, 2.0]])
let y = asarray(@[0.0, 0.0, 0.0, 1.0, 1.0, 1.0])
let w = zeros(2)
let b = zeros(1)

# ---- train
for step in 1 .. 200:
  let p = 1 / (1 + exp(-(X ∙ w + b)))
  w -= 0.5 * (X.T ∙ (p - y)) / size(y)
  b -= 0.5 * mean(p - y)
  if step mod 50 == 0:
    let loss = -mean(y * log(p) + (1 - y) * log(1 - p))
    echo step, " ", round(loss * 1000) / 1000

# ---- predict
let p = 1 / (1 + exp(-(X ∙ w + b)))
echo round(p * 100) / 100
echo toBool(all((p > 0.5) == (y > 0.5)))
