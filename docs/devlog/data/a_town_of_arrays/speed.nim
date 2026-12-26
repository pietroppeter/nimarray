## How long the trades take, for speed.json: the best of a few rounds, on C and in JavaScript. measure.sh runs it.
import std/[monotimes, times, strutils]
import narry except round
import town, view

proc ms(rounds: int; body: proc ()): string =
  var best = 1e9
  for r in 1 .. rounds:
    let start = getMonoTime()
    body()
    best = min(best, float((getMonoTime() - start).inMicroseconds) / 1000.0)
  formatFloat(best, ffDecimal, 1)

let t = buildTown(7)
let s = sceneOf(t)
let g = repeat("808080 ", 20)      # the colours change nothing here, only how many there are
let p = paletteOf(g, g, g, g, g, g, g)
echo "{\"build\": ", ms(10, proc () = discard buildTown(7)), ", \"light\": ", ms(20, proc () = discard lit(t, s, p, 17.3, 1.0)),
     ", \"turn\": ", ms(60, proc () = discard seen(s, 0.4)), "}"
