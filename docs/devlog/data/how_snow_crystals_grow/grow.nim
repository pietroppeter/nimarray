## Grows the crystals of recipes.nim on a floor of 301 tiles a side and writes each to crystals/<name>.txt. They take
## from a few seconds to a few minutes each, too long for a page that is built on every change, so the page reads the files.
##   nim r -d:release --path:src docs/devlog/data/how_snow_crystals_grow/grow.nim [name ...]
import std/[os, times, strutils]
import nimarray
import gravner_griffeath, recipes, stored

const
  edge = 150
  most = 120000

proc main() {.raises: [ArrayError, IOError, OSError].} =
  let folder = currentSourcePath().parentDir / "crystals"
  createDir folder
  for r in allRecipes:
    if paramCount() > 0 and r.name notin commandLineParams(): continue
    let start = epochTime()
    var s = snowfake(r.n, edge)
    let before = s.mass
    while s.steps < most and not s.done:
      for i in 1 .. 50: s.grow()
    doAssert abs(s.mass - before) < 1e-6 * before, r.name & ": mass was " & $before & " and is " & $s.mass
    doAssert s.isSixfold, r.name & " is not the same after a sixth of a turn"
    writeFile(folder / r.name & ".txt", s.store(r.name, r.air).text)
    echo r.name, ": ", s.steps, " steps, ", formatFloat(epochTime() - start, ffDecimal, 0), " s, mass ", before, " -> ", s.mass

when isMainModule: main()
