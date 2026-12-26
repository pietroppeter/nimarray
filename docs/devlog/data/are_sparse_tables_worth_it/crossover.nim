## How empty must a table be before the sparse one is faster? Both products, by one column and by twenty, on tables of 2,000 by 2,000 filled more or less.
## Prints: columns, part that is filled, milliseconds of the full product, of the sparse one, and the same two for the product from the left.
import std/[monotimes, math, strutils]
import narry
import table
proc fastest(body: proc () {.raises: ArrayError.}): float {.raises: ArrayError.} =
  result = Inf
  for round in 1 .. 9:
    let start = getMonoTime().ticks
    body()
    result = min(result, float(getMonoTime().ticks - start) / 1e6)
let rng = randomState(1)
let full = randomSample(rng, [2000, 2000]) + 0.5
let lots = randomSample(rng, [2000, 2000])
for k in [1, 20]:
  let w = randomSample(rng, [2000, k])
  let r = randomSample(rng, [k, 2000])
  for filled in [1.0, 0.5, 0.3, 0.2, 0.15, 0.1, 0.05, 0.02, 0.01, 0.001]:
    let x = full * astype(lots < filled, dtFloat64)
    let s = sparse(x)
    doAssert toFloat(max(abs(x ∙ w - s ∙ w))) < 1e-9 and toFloat(max(abs(r ∙ x - r ∙ s))) < 1e-9
    echo k, " ", filled, " ", formatFloat(fastest(proc () = discard x ∙ w), ffDecimal, 4), " ", formatFloat(fastest(proc () = discard s ∙ w), ffDecimal, 4), " ",
      formatFloat(fastest(proc () = discard r ∙ x), ffDecimal, 4), " ", formatFloat(fastest(proc () = discard r ∙ s), ffDecimal, 4), " ", s.bytes
