## Times the candidates, on C and on JavaScript: the best of a few runs, in milliseconds. measure.sh runs it.
import std/[times, math, strutils]
import nimarray
import roots, orbits, gamma, questions

const quick = 0.6      # seconds for each line

template best(name: string; body: untyped) =
  block:
    var least = Inf
    var runs = 0
    let began = epochTime()
    while runs < 3 or epochTime() - began < quick:
      let t = epochTime()
      body
      least = min(least, epochTime() - t)
      inc runs
    echo name, " | ", formatFloat(least * 1000, ffDecimal, 4)

for n in [1, 100, 100_000]:
  let M = linspace(0.05, 3.1, n)
  best "roots " & $n: discard findRoot(kepler, asarray(0.0), asarray(PI), @[M, asarray(0.5)])
best "orbit 12": discard solveIvp(threeBodies, 0.0, 6.32591398, eight(), rtol = 1e-9, atol = 1e-12)
let many = concat([linspace(0.1, 3.0, 50_000), zeros(50_000)])
best "orbit 100000": discard solveIvp(swings, 0.0, 5.0, many)
for n in [100, 100_000]:
  let x = linspace(0.01, 45.0, n)
  let a = asarray(4.0)
  best "gamma " & $n: discard gammainc(a, x)
  best "gamma, a loop " & $n: discard gammaincLoop(a, x)
