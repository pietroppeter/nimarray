## A toy vector whose operators always make a new one.
type Vec* = ref object
  items*: seq[float]
include vecbody

proc `+`*(x, y: Vec): Vec = onNew(opAdd, x, y)
proc `-`*(x, y: Vec): Vec = onNew(opSubtract, x, y)
proc `*`*(x, y: Vec): Vec = onNew(opMultiply, x, y)
