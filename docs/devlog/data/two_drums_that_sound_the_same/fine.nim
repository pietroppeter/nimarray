## The tones of the pair of 1992 on finer and finer grids, asked once (the finest has 3441 points, and takes most of a minute) and kept in fine.json.
##   nim r -d:release --path:src docs/devlog/data/two_drums_that_sound_the_same/fine.nim
import std/[json, os]
import nimarray
import drums, pairs, check

var grids = newJArray()
var last = newJArray()
for steps in [2, 4, 8, 16, 32]:
  let d = sevens(0, steps)
  let tones = d.tones
  # the other drum's tones, except on the finest grid
  let off = if steps < 32: apart(tones, sevens(1, steps).tones) else: 0.0
  grids.add %*{"steps": steps, "points": d.points, "lowest": toFloats(tones[0 ..< min(9, d.points)]), "apart": off}
  if steps == 32: last = %toFloats(tones[0 ..< 100])
  echo steps, " ", d.points, " ", tones[0 .. 2], " ", off
writeFile(currentSourcePath.parentDir / "fine.json", (%*{
  "about": "Tones (eigenvalues) of the drums of Gordon, Webb and Wolpert on five grids, written by fine.nim. apart: the largest difference between the two drums, not asked on the finest grid. finest: the 100 lowest on the finest grid.",
  "grids": grids, "finest": last}).pretty & "\n")
