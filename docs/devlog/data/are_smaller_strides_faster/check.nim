## Runs the toy cache of cache.nim on the walks cachegrind counted (misses.json), with the
## two levels of the machine that took the timings, and prints its counts in one line.
## targets.sh runs it on Nim (C and JavaScript) and on Nimony: the three print the same.
when defined(nimony):
  import std/syncio
import cache

proc machine(walk: Walk; n: int): Counts =
  var l1 = newCache(8, 64, 12)       # 48 KB: 64 shelves of 12 lines of 8 float64
  var l2 = newCache(8, 2048, 16)     # 2 MB: 2048 shelves of 16
  fillBlock(n * n, 7, l1, l2)
  walkSquare(walk, n, n, 7, l1, l2)

proc machineStride(stride: int): Counts =
  var l1 = newCache(8, 64, 12)
  var l2 = newCache(8, 2048, 16)
  fillBlock(20_000 * stride, 7, l1, l2)
  walkStride(20_000, stride, 7, 2, l1, l2)

var line = ""
for n in [125, 1000, 1024]:
  for walk in [wRows, wColumns]:
    let c = machine(walk, n)
    line.add $n & " " & $walk & ": " & $c.first & " " & $c.second & "; "
for s in [1, 8, 16, 32, 33, 64, 67]:
  let c = machineStride(s)
  line.add "stride " & $s & ": " & $c.first & " " & $c.second & "; "
echo line
