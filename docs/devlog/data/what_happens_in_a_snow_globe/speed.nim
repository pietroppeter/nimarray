## How long a step of the globe takes, with its 1600 flakes. speed.txt has what it printed:
##   nim r -d:release --path:src docs/devlog/data/what_happens_in_a_snow_globe/speed.nim
##   nim js -d:nodejs -d:release --path:src -r docs/devlog/data/what_happens_in_a_snow_globe/speed.nim
import std/[math, times]
import narry except round
import water, globe

var g = newGlobe(usual())
g.water.complete()
let down = asarray([0.0, -1.0, 0.0])
for i in 1 .. 100: g.move(down)
let before = epochTime()
for i in 1 .. 200: g.move(down)
echo (when defined(js): "JavaScript on Node" else: "Nim, C"), " | ", round((epochTime() - before) * 1000.0 / 200.0, 1)
