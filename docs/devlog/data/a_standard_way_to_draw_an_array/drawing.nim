## The program of plain.nim, with one drawing: sizes.sh compiles both, and the difference
## is what the drawing module adds to a program.
when defined(nimony):
  import std/syncio
import nimarray
import nimarray/draw
include nimarray/compat/canfail

proc main() {.canFail.} =
  let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  echo $matrixTranspose(a)
  echo draw(matrixTranspose(a), memory = true, notes = true).len

try: main()
except ArrayError as e: echo e.msg
