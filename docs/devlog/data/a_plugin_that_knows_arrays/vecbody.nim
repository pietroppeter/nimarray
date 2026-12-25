## Included by the three toy vectors of the post *A plugin that knows arrays*, `sharedvec.nim`,
## `handedvec.nim` and `plainvec.nim`: what is the same in all three. `Vec` is a reference to its
## numbers, so `x = y` shares them, as an `Array` of nimarray does.
type Op* = enum opAdd, opSubtract, opMultiply

var made* {.threadvar.}: int   ## How many vectors were made.

proc vec*(numbers: seq[float]): Vec =
  inc made
  result = Vec(items: numbers)

proc newVec(n: int): Vec =
  inc made
  result = Vec(items: newSeq[float](n))

proc run(op: Op; z, x, y: ptr UncheckedArray[float]; n: int) {.noinline.} =
  ## The loops: `z` may be `x` or `y`.
  case op
  of opAdd:
    for i in 0 ..< n: z[i] = x[i] + y[i]
  of opSubtract:
    for i in 0 ..< n: z[i] = x[i] - y[i]
  of opMultiply:
    for i in 0 ..< n: z[i] = x[i] * y[i]

proc row(v: Vec): ptr UncheckedArray[float] = cast[ptr UncheckedArray[float]](addr v.items[0])

proc onNew(op: Op; x, y: Vec): Vec =
  result = newVec(x.items.len)
  run(op, row(result), row(x), row(y), x.items.len)
