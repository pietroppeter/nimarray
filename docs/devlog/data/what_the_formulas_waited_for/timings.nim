## Times the CPU backend for the post *What the formulas waited for*: adding two transposed
## arrays, and argmax against one loop by hand. Best of 9 runs, in nanoseconds an item.
##   nim r -d:release --path:src docs/devlog/data/what_the_formulas_waited_for/timings.nim
import std/[monotimes, times, strformat]
import nimarray

template best(items: int; body: untyped): float =
  var low = 1e300
  for attempt in 1 .. 9:
    let start = getMonoTime()
    body
    low = min(low, float(inNanoseconds(getMonoTime() - start)) / float(items))
  low

proc byHand(x: seq[float]; rows, columns: int): seq[int64] =
  result = newSeq[int64](rows)
  for r in 0 ..< rows:
    var at = 0
    for c in 1 ..< columns:
      if x[r * columns + c] > x[r * columns + at]: at = c
    result[r] = at

for side in [100, 1000, 1024, 2000]:
  let a = reshape(arange(side * side) * 7919 % 1009 / 1000.0, @[side, side])
  let t = a.T
  var sink = 0
  let plain = best(side * side): sink += size(a + a)
  let turned = best(side * side): sink += size(t + t)
  echo &"add side {side}: a + a {plain:.2f}, a.T + a.T {turned:.2f} (ns an item)"

for (rows, columns) in [(100_000, 10), (1000, 1000)]:
  let a = reshape(arange(rows * columns) * 7919 % 1009 / 1000.0, @[rows, columns])
  let numbers = toFloats(a)
  let ours = best(rows * columns): discard argmax(a, axis = 1)
  let largest = best(rows * columns): discard max(a, axis = 1)
  let hand = best(rows * columns): discard byHand(numbers, rows, columns)
  echo &"argmax {rows}x{columns} axis 1: argmax {ours:.2f}, max {largest:.2f}, one loop by hand {hand:.2f} (ns an item)"
