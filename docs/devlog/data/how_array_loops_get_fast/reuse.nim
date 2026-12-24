## The toy of the post *How array loops get fast* that writes an answer over an operand
## nobody else holds, without reading the program's text. The two operands of an operator are
## `sink` parameters, so the compiler hands over an array that is not used again and adds one
## to the count of references of an array that is; then the count tells a temporary from an
## array somebody still has. `reuse_check.nim` runs it on the cases that could go wrong.
## For Nim 2 on C and for Nimony; on JavaScript there is no count,
## `alone` answers false, and every operation makes a new array, as today.

type
  Buffer = ref object
    items: seq[float]
  Shared* = ref object
    ## An array that shares, as nimarray's `Array` does: `b = a` is the same array, and a
    ## view is another one on the same buffer.
    buffer: Buffer
    len: int

when defined(js):
  proc alone[T](x: ref T): bool {.inline.} = false
elif defined(nimony):
  proc alone[T](x: ref T): bool {.inline.} =
    ## Nimony at the pin keeps the count in the first word of the cell, 0 for one owner
    ## (`arcIsUnique` in its lib/std/system/arc.nim), and has no public name for the question.
    cast[ptr int](x)[] == 0
else:
  proc alone[T](x: ref T): bool {.inline.} = isUniqueRef(x)

proc free(a: Shared): bool {.inline.} =
  ## Nobody else has this array, and no view reads its numbers.
  alone(a) and alone(a.buffer)

var made* {.threadvar.}: int      ## how many new buffers the operators asked for
var reused* {.threadvar.}: int    ## how many answers were written over an operand

proc fresh(n: int): Shared =
  var items: seq[float]
  newSeq(items, n)
  Shared(buffer: Buffer(items: items), len: n)

proc shared*(items: seq[float]): Shared = Shared(buffer: Buffer(items: items), len: items.len)
proc view*(a: Shared): Shared = Shared(buffer: a.buffer, len: a.len)
proc itemsOf*(a: Shared): seq[float] = a.buffer.items

# The loops, over plain rows of numbers: `z` new, or the answer over one of the operands.

proc addInto(z: var openArray[float]; x, y: openArray[float]) =
  for i in 0 ..< z.len: z[i] = x[i] + y[i]
proc addOver(z: var openArray[float]; y: openArray[float]) =
  for i in 0 ..< z.len: z[i] = z[i] + y[i]
proc timesInto(z: var openArray[float]; x, y: openArray[float]) =
  for i in 0 ..< z.len: z[i] = x[i] * y[i]
proc timesOver(z: var openArray[float]; y: openArray[float]) =
  for i in 0 ..< z.len: z[i] = z[i] * y[i]

proc `+`*(a, b: sink Shared): Shared =
  if free(a):
    inc reused
    addOver(a.buffer.items, b.buffer.items)
    result = a
  elif free(b):
    inc reused
    addOver(b.buffer.items, a.buffer.items)   # a sum does not care which side is which
    result = b
  else:
    inc made
    result = fresh(a.len)
    addInto(result.buffer.items, a.buffer.items, b.buffer.items)

proc `*`*(a, b: sink Shared): Shared =
  if free(a):
    inc reused
    timesOver(a.buffer.items, b.buffer.items)
    result = a
  elif free(b):
    inc reused
    timesOver(b.buffer.items, a.buffer.items)
    result = b
  else:
    inc made
    result = fresh(a.len)
    timesInto(result.buffer.items, a.buffer.items, b.buffer.items)
