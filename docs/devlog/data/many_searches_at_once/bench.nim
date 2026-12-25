## Times the four searches on C and on JavaScript: the best of a few runs, in milliseconds. measure.sh runs it.
import std/[times, math, strutils]
import nimarray
import ../../../../examples/scipy/elementwise

template best(name: string; body: untyped) =
  block:
    var least = Inf
    var runs = 0
    let began = epochTime()
    while runs < 3 or epochTime() - began < 0.6:
      let t = epochTime()
      body
      least = min(least, epochTime() - t)
      inc runs
    echo name, " | ", formatFloat(least * 1000, ffDecimal, 4)

proc kepler(x: Array; args: seq[Array]): Array = x - args[1] * sin(x) - args[0]
proc cubic(x: Array; args: seq[Array]): Array = x * x * x - 2 * x - args[0]
proc quartic(x: Array; args: seq[Array]): Array = x * x * x * x - args[0] * x * x + x
proc parabola(x: Array; args: seq[Array]): Array = (x - args[0]) * (x - args[0]) + 2

let zero = asarray(0.0)
for n in [1, 100, 100_000]:
  let M = linspace(0.05, 3.1, n)
  let c = linspace(3.0, 7.0, n)
  let far = linspace(3.0, 1000.0, n)
  best "findRoot " & $n: discard findRoot(kepler, (left: zero, right: asarray(PI)), @[M, asarray(0.5)])
  best "findMinimum " & $n: discard findMinimum(quartic, (left: zero, middle: asarray(1.4), right: asarray(4.0)), @[c])
  best "bracketRoot " & $n: discard bracketRoot(cubic, zero, args = @[far])
  best "bracketMinimum " & $n: discard bracketMinimum(parabola, zero, args = @[far])
