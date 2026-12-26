## Times and compares, for the post: `inv` beside Gauss and Jordan's elimination as Iverson wrote it in 1967, and `solve` on the largest system
## that scikit-learn's examples ask for. Prints JSON.
##   nim c -r -d:release docs/devlog/data/solving_a_system_by_halves/beside.nim > docs/devlog/data/solving_a_system_by_halves/measured.json
import std/[monotimes, strformat, strutils]
import nimarray
import ../iversons_examples_run_again/iverson

template fastest(body: untyped): float =
  ## Milliseconds, the fastest of several runs.
  var best = Inf
  var total = 0.0
  var runs = 0
  while runs < 1 or (total < 500.0 and runs < 1000):
    let start = getMonoTime().ticks
    body
    let took = float(getMonoTime().ticks - start) / 1e6
    best = min(best, took)
    total += took
    inc runs
  best

var lines: seq[string]
for n in [10, 50, 200]:
  let a = randomState(n).uniform(-1.0, 1.0, [n, n])
  var x, y: Array
  let ours = fastest: x = inv(a)
  let his = fastest: y = inverse(a)
  let apart = toFloat(max(abs(x - y)) / max(abs(x)))
  lines.add &"""  {{"n": {n}, "inv": {ours:.5f}, "iverson": {his:.5f}, "apart": {apart}}}"""
var large: seq[string]
for n in [1000, 6309]:
  let rng = randomState(n)
  let a = rng.uniform(-1.0, 1.0, [n, n])
  let b = rng.uniform(-1.0, 1.0, n)
  var x: Array
  let ms = fastest: x = solve(a, b)
  large.add &"""  {{"n": {n}, "ms": {ms:.1f}, "left": {toFloat(max(abs(a ∙ x - b)))}}}"""
echo "{\"about\": \"Printed by beside.nim: milliseconds of inv and of Iverson's inverse, how far apart they are, and the largest systems.\","
echo "\"inverse\": [\n", lines.join(",\n"), "],\n\"large\": [\n", large.join(",\n"), "]}"
