## The example of one loop for a formula, as the user guide had it at 0.1.2 (guide/oneloop.nim).
## A module that asks for one loop per formula. On Nim 2 and in a browser the line does nothing.
import std/syncio
import nimarray, nimarray/oneloop
oneLoop()

proc bell(x, centre, width: Array): Array {.raises: ArrayError.} =
  result = exp(-(((x - centre) / width) ^ 2) / 2)

try:
  let x = asarray([-1.0, 0.0, 1.0, 2.0])
  echo round(bell(x, mean(x), std(x)) * 1000) / 1000
except ArrayError as e:
  echo e.msg
