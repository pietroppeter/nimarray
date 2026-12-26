## Checks what the post *A picture in few numbers* says of its parts: against NumPy (expected.nim), against the definition, and
## against three hundred attempts to do better. Prints one line. targets.sh runs it on Nim, on JavaScript and on
## Nimony; the post runs it when the page is built.
when defined(nimony): import std/syncio
import nimarray
import pictures, parts, expected

proc sure(condition: bool; what: string) {.raises: ArrayError.} =
  if not condition: fail("check failed: " & what)

proc apart(a, b: Array): float {.raises: ArrayError.} = toFloat(max(abs(a - b)))

proc checkParts*(): string {.raises: ArrayError.} =
  let all = [bay(), mosaic(), plaid(), noise(), noisyBay(), bar(30.0)]
  for picture in all:
    let p = takeApart(picture)
    # the parts add up to the picture, one by one or as a product
    sure apart(p.first(p.count), picture) < 1e-12, "the sum of all the parts"
    var sum = zeros([rows, columns])
    for k in 0 ..< 6: sum = sum + p.part(k)
    sure apart(sum, p.first(6)) < 1e-12, "six parts, one by one"
    # what is left can be read from the weights
    for k in [1, 5, 30]: sure abs(off(p.first(k), picture) - p.offAfter(k)) < 1e-9, "how far, from the weights"
  # NumPy
  sure apart(takeApart(mosaic()).weights, asarray(mosaicWeights)) < 1e-12, "the mosaic beside NumPy"
  sure apart(takeApart(noise()).weights, asarray(noiseWeights)) < 1e-12, "the noise beside NumPy"
  sure apart(takeApart(bar(30.0)).weights, asarray(barWeights)) < 1e-12, "the bar beside NumPy"
  sure apart(takeApart(noise()).first(5)[10], asarray(noiseFive)) < 1e-12, "five parts of the noise beside NumPy"
  # nobody does better: other tables that are a sum of three columns times rows, near the best and far from it
  let p = takeApart(bay())
  let best = p.offAfter(3)
  let rng = randomState(5)
  for attempt in 1 .. 300:
    let size = if attempt mod 3 == 0: 0.1 elif attempt mod 3 == 1: 0.001 else: 0.00001
    let c = p.columns[_, 0 ..< 3] + size * rng.standardNormal([rows, 3])
    let r = p.rows[0 ..< 3] + size * rng.standardNormal([3, columns])
    sure off(c ∙ r, bay()) > best, "three parts that come closer"
  # the walk without svd arrives at the first part
  let one = simplest(bay(), 12)
  sure apart(outer(one.column, one.row), p.part(0)) < 1e-12, "the first part, found by hand"
  result = "parts: ok (6 pictures; NumPy; 300 attempts to do better; the first part without svd)"

when isMainModule:
  proc main() {.raises: ArrayError.} = echo checkParts()
  try: main()
  except ArrayError as e: echo e.msg
