## The same toy vector as nimarray does it on Nimony since the step *No temporaries*: an operand that
## is not used again is handed over (`sink`), and written over when it has no other owner.
type Vec* = ref object
  items*: seq[float]
include vecbody

proc alone(x: Vec): bool = cast[ptr int](x)[] == 0

proc over(op: Op; x, y: sink Vec): Vec =
  if alone(x):
    run(op, row(x), row(x), row(y), x.items.len)
    result = x
  elif alone(y):
    run(op, row(y), row(x), row(y), x.items.len)
    result = y
  else: result = onNew(op, x, y)

proc `+`*(x, y: sink Vec): Vec = over(opAdd, x, y)
proc `-`*(x, y: sink Vec): Vec = over(opSubtract, x, y)
proc `*`*(x, y: sink Vec): Vec = over(opMultiply, x, y)
