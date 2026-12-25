## What the first lines of a program cost, before and after: compile it with the `src` of each. The lists
## are seqs here, because the old library took nothing else. Nanoseconds a call, the quickest of nine rounds.
##     nim r -d:release --path:src making.nim
import nimarray
import std/[monotimes, times, strutils]
var kept = 0
template ns(what: string; reps: int; body: untyped) =
  var best = 1e18
  for round in 1 .. 9:
    let t = getMonoTime()
    for i in 1 .. reps: kept += size(body)
    best = min(best, float((getMonoTime() - t).inNanoseconds) / float(reps))
  echo alignLeft(what, 28), align(formatFloat(best, ffDecimal, 0), 12)
var small = @[1.0, 2.0, 3.0]
var rows = @[@[1.0, 2.0], @[3.0, 4.0]]
var many = newSeq[float](1_000_000)
var table = newSeq[seq[float]](1000)
for r in table.mitems: r = newSeq[float](1000)
var ints = newSeq[int](1_000_000)
let a = arange(6)
ns "asarray, 3 floats", 200_000: asarray(small)
ns "asarray, 2 rows of 2", 200_000: asarray(rows)
ns "asarray, a million floats", 20: asarray(many)
ns "asarray, a million ints", 20: asarray(ints)
ns "asarray, 1000 rows of 1000", 20: asarray(table)
ns "zeros of 2 by 3", 200_000: zeros(@[2, 3])
ns "reshape into 2 by 3", 200_000: reshape(a, @[2, 3])
ns "sum over two axes", 200_000: sum(a, @[0])
