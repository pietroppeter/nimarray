## A small program that uses nimarray and draws nothing: sizes.sh compiles it to see what a
## program carries when it does not import the drawing module.
when defined(nimony):
  import std/syncio
import nimarray
include nimarray/compat/canfail

proc main() {.canFail.} =
  let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  echo $matrixTranspose(a)

try: main()
except ArrayError as e: echo e.msg
