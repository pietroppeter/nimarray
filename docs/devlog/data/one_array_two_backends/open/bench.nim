## The prototype's timing: an addition of two arrays of 4 numbers, 5 million times, best of 7.
import std/[monotimes, times]
when defined(hand): import hand
else: import backend
proc run(): float =
  let x = asarray(Values(f: @[1.0, 2.0, 3.0, 4.0]), bkToy)
  var acc = x
  var s = 0.0
  for i in 0 ..< 5_000_000:
    acc = binary(bAdd, x, x)
    s += values(acc).f[3]
  s
var best = 1e18
for r in 0 ..< 7:
  let t = getMonoTime()
  discard run()
  best = min(best, float((getMonoTime() - t).inNanoseconds) / 5e6)
echo best
