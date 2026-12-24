## The R-pentomino, five cells that take 1103 generations to settle: run with nimarray on
## a board wide enough that its gliders never reach the border, and counted. Prints one line
## of JSON: the cells alive at generation 1103, which the books give as 116, and the seconds
## it took. Run once by measure.sh, on C.
import std/[monotimes, times]
import nimarray
import life

proc main() {.raises: ArrayError.} =
  const side = 640
  var b = board(side, side)
  place(b, rPentomino, side div 2, side div 2)
  let start = getMonoTime()
  for generation in 1 .. 1103: b = step(b)
  let seconds = float((getMonoTime() - start).inMilliseconds) / 1000.0
  # nothing may have touched the border's neighbours: the world was wide enough
  let edge = toInt(sum(b[1, _])) + toInt(sum(b[^2, _])) + toInt(sum(b[_, 1])) + toInt(sum(b[_, ^2]))
  echo "{\"side\": ", side, ", \"generations\": 1103, \"alive\": ", population(b), ", \"on_the_edge\": ", edge,
    ", \"seconds\": ", seconds, "}"

try: main()
except ArrayError as e: echo e.msg
