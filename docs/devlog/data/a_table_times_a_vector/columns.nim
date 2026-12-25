## Times a table times a few columns, for more and more columns: a line per product, `rows | columns of the table |
## columns on the right | nanoseconds a multiplication`, the best of fifteen. `columns.sh` builds it three times: with
## the library as it was, as it is, and with a sum for each item whatever the columns, to see where that stops paying.
import std/[monotimes, cmdline, strutils]
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail

var kept = 0

proc main() {.canFail.} =
  let n = parseInt(paramStr(1))
  let k = parseInt(paramStr(2))
  let rng = randomState(1)
  let X = rng.uniform(0.0, 100.0, @[n, k])
  for m in [1, 2, 3, 4, 6, 8, 12, 16, 32, 128]:
    let W = rng.uniform(0.0, 100.0, @[k, m])
    var fastest = 1e30
    for round in 0 ..< 15:
      let start = getMonoTime()
      kept += ndim(X ∙ W)
      let each = float(ticks(getMonoTime()) - ticks(start)) / float(n * k * m)
      if each < fastest: fastest = each
    echo n, " | ", k, " | ", m, " | ", fastest
  if kept == 0: echo "nothing"

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo e.msg
else: main()
