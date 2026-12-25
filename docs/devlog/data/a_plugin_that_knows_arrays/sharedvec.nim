## The same toy vector with the plugin on its type: the operators are the plain ones, and the
## plugin calls `overFirst` and `overSecond` in their place where an operand is new.
type Vec* {.plugin: "overfirst".} = ref object
  items*: seq[float]
include vecbody

proc `+`*(x, y: Vec): Vec = onNew(opAdd, x, y)
proc `-`*(x, y: Vec): Vec = onNew(opSubtract, x, y)
proc `*`*(x, y: Vec): Vec = onNew(opMultiply, x, y)

proc overFirst*(op: Op; x, y: Vec): Vec =
  run(op, row(x), row(x), row(y), x.items.len)
  result = x
proc overSecond*(op: Op; x, y: Vec): Vec =
  run(op, row(y), row(x), row(y), x.items.len)
  result = y
