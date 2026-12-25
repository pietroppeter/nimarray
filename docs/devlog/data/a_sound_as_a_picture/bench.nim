## Times the Fourier transforms of the post *A sound as a picture*, in nanoseconds for one
## number of one signal: by the definition, in halves, all together (sound.nim), and with loops
## (plain.nim). Prints one line of JSON. measure.sh runs it on C and in a browser.
import std/[strutils, math]
import nimarray
import sound, plain
when defined(js):
  proc now(): float {.importjs: "performance.now() * 1e6".}
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks)

template time(line: var string; name: string; points: int; body: untyped) =
  ## Adds the fastest of five rounds of at least 20 ms.
  var best = 1e30
  for round in 0 ..< 5:
    var reps = 0
    let start = now()
    var took = 0.0
    while took < 20e6:
      body
      inc reps
      took = now() - start
    best = min(best, took / float(reps))
  line.add ", \"" & name & "\": " & formatFloat(best / float(points), ffDecimal, 1)

var rows: seq[string]
for (signals, n) in [(1, 512), (125, 128), (125, 512), (125, 2048)]:
  let x = randomState(1).uniform(-1.0, 1.0, @[signals, n])
  let points = signals * n
  let samples = toFloats(x)
  let factors = turnsFor(n)
  var line = "{\"signals\": " & $signals & ", \"n\": " & $n
  line.time("loops", points):
    var re = samples
    var im = newSeq[float](points)
    for s in 0 ..< signals: plainFourier(re, im, s * n, n, factors)
  line.time("together", points): discard fourier(x)
  if n <= 512:
    line.time("halves", points): discard fourierInHalves(x)
    line.time("definition", points): discard fourierByDefinition(x)
  rows.add line & "}"
let target = when defined(js): "JavaScript in a browser" else: "C"
echo "{\"target\": \"" & target & "\", \"sizes\": [" & rows.join(", ") & "]}"
