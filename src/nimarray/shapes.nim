## Shapes and strides: the arithmetic of reading one block of numbers as an array, with no
## number in sight. What two shapes become when they meet (broadcasting), the strides of a
## fresh array, Python's rules for a slice and for an axis counted from the end. A backend
## with strides is written with these; the tape uses the same broadcasting rule.
##
## Strides count items, not bytes (decision 0021): a stride of 3 is three numbers further.
import values
import compat/failing
include compat/canfail

type
  CopyMode* = enum
    ## What a reshape may do when it cannot be a view: Python's `copy=None`, `True`, `False`.
    copyIfNeeded, copyAlways, copyNever

const unset* = low(int)
  ## A part of a slice that is left out, as in Python's `a[::2]`: `slice(a, 0, unset, unset, 2)`.

proc rowStrides*(shape: seq[int]): seq[int] =
  ## The strides of a fresh array, in items: the last axis steps by one item, and each axis
  ## before it steps over everything after it (row-major, C order).
  ##
  ## ```nim
  ## echo rowStrides(@[2, 3, 4])
  ## ```
  ## ```text
  ## @[12, 4, 1]
  ## ```
  newSeq(result, shape.len)
  var step = 1
  var k = shape.len - 1
  while k >= 0:
    result[k] = step
    if shape[k] > 0: step = step * shape[k]
    k = k - 1

proc isContiguous*(shape, strides: seq[int]): bool =
  ## Whether reading in order is one walk through memory, one item at a time (NumPy's
  ## `C_CONTIGUOUS`).
  ##
  ## ```nim
  ## echo isContiguous(@[3, 4], @[4, 1]), " ", isContiguous(@[4, 3], @[1, 4])
  ## ```
  ## ```text
  ## true false
  ## ```
  result = true
  if size(shape) == 0: return
  var step = 1
  var k = shape.len - 1
  while k >= 0:
    if shape[k] != 1 and strides[k] != step: result = false
    step = step * shape[k]
    k = k - 1

proc broadcast*(a, b: seq[int]; ok: var bool): seq[int] =
  ## The shape two shapes become when they meet: the standard's broadcasting. The shapes are
  ## lined up at their last axis; two lengths fit when they are equal or one of them is 1,
  ## and an axis that one shape lacks is taken from the other. `ok` is false when they do not
  ## fit. It is `broadcastShapes` for code that wants to ask first.
  ##
  ## ```nim
  ## var ok = false
  ## echo broadcast(@[3, 1], @[4], ok), " ", ok
  ## discard broadcast(@[3], @[4], ok)
  ## echo ok
  ## ```
  ## ```text
  ## @[3, 4] true
  ## false
  ## ```
  ok = true
  let n = max(a.len, b.len)
  result = newSeq[int](n)
  var k = 0
  while k < n:
    # axis k counted from the end
    let la = (if k < a.len: a[a.len - 1 - k] else: 1)
    let lb = (if k < b.len: b[b.len - 1 - k] else: 1)
    if la == lb or lb == 1: result[n - 1 - k] = la
    elif la == 1: result[n - 1 - k] = lb
    else: ok = false
    k = k + 1

proc broadcastShapes*(a, b: seq[int]): seq[int] {.canFail.} =
  ## The shape that shapes become when their arrays meet: the standard's `broadcast_shapes`,
  ## for two of them or for a list. Fails when they do not fit.
  ##
  ## ```nim
  ## echo broadcastShapes(@[2, 1, 3], @[4, 1]), " ", broadcastShapes([@[5], @[3, 1], @[2, 1, 1]])
  ## echo fails(broadcastShapes(@[2, 3], @[2]))
  ## ```
  ## ```text
  ## @[2, 4, 3] @[2, 3, 5]
  ## true
  ## ```
  var ok = false
  result = broadcast(a, b, ok)
  if not ok:
    fail("the shapes " & shapeText(a) & " and " & shapeText(b) & " do not broadcast: " &
         "lined up at the last axis, two lengths must be equal or one of them 1")

proc broadcastShapes*(shapes: openArray[seq[int]]): seq[int] {.canFail.} =
  result = @[]
  for s in shapes: result = broadcastShapes(result, s)

proc broadcastStrides*(shape, strides, to: seq[int]; ok: var bool): seq[int] =
  ## The strides that read an array of `shape` as the larger shape `to`: an axis that is
  ## stretched, or missing, gets a stride of 0, so the same item is read again and again.
  ## `ok` is false when the shape does not broadcast to `to`.
  ##
  ## ```nim
  ## var ok = false
  ## echo broadcastStrides(@[3, 1], @[1, 1], @[2, 3, 4], ok), " ", ok
  ## ```
  ## ```text
  ## @[0, 1, 0] true
  ## ```
  ok = shape.len <= to.len
  result = newSeq[int](to.len)
  if not ok: return
  let extra = to.len - shape.len
  var k = 0
  while k < shape.len:
    if shape[k] == to[k + extra]: result[k + extra] = strides[k]
    elif shape[k] == 1: result[k + extra] = 0
    else: ok = false
    k = k + 1

proc axisIndex*(axis, ndim: int): int {.canFail.} =
  ## An axis as a position from 0, where a negative one counts from the end, as in Python.
  ## Fails when the array has no such axis.
  ##
  ## ```nim
  ## echo axisIndex(-1, 3), " ", axisIndex(1, 3), " ", fails(axisIndex(3, 3))
  ## ```
  ## ```text
  ## 2 1 true
  ## ```
  result = axis
  if axis < 0: result = axis + ndim
  if result < 0 or result >= ndim:
    fail("axis " & $axis & " of an array with " & $ndim & " axes")

proc sliceRange*(n, start, stop, step: int; first, count: var int) {.canFail.} =
  ## Python's rules for `start:stop:step` on an axis of length `n`: the position of the first
  ## item kept and how many are kept. A part that is `unset` takes Python's default, a negative
  ## one counts from the end, and one past the end is cut. Fails for a step of 0.
  ##
  ## ```nim
  ## var first, count = 0
  ## sliceRange(7, 1, unset, 2, first, count)      # 1::2
  ## echo first, " ", count
  ## sliceRange(7, unset, unset, -1, first, count)  # ::-1
  ## echo first, " ", count
  ## ```
  ## ```text
  ## 1 3
  ## 6 7
  ## ```
  if step == 0: fail("a slice with a step of 0")
  var s = step
  if step == unset: s = 1
  var a = start
  var b = stop
  if s > 0:
    if a == unset: a = 0
    elif a < 0: a = max(a + n, 0)
    else: a = min(a, n)
    if b == unset: b = n
    elif b < 0: b = max(b + n, 0)
    else: b = min(b, n)
  else:
    if a == unset: a = n - 1
    elif a < 0: a = max(a + n, -1)
    else: a = min(a, n - 1)
    if b == unset: b = -1
    elif b < 0: b = max(b + n, -1)
    else: b = min(b, n - 1)
  count = 0
  if s > 0 and b > a: count = (b - a + s - 1) div s
  if s < 0 and b < a: count = (a - b - s - 1) div (-s)
  first = a

proc reshapeTarget*(size: int; shape: seq[int]): seq[int] {.canFail.} =
  ## The shape a reshape asks for, with a `-1` replaced by the length that makes the sizes
  ## agree, as in NumPy. Fails when no length does, or with more than one `-1`.
  ##
  ## ```nim
  ## echo reshapeTarget(24, @[2, -1, 4])
  ## echo fails(reshapeTarget(24, @[5, -1]))
  ## ```
  ## ```text
  ## @[2, 3, 4]
  ## true
  ## ```
  result = shape
  var unknown = -1
  var known = 1
  var k = 0
  while k < shape.len:
    if shape[k] == -1:
      if unknown >= 0: fail("a reshape with more than one -1")
      unknown = k
    elif shape[k] < 0: fail("a reshape to a negative length")
    else: known = known * shape[k]
    k = k + 1
  if unknown >= 0:
    if known == 0 or size mod known != 0:
      fail("cannot reshape " & $size & " items into " & shapeText(shape))
    result[unknown] = size div known
  elif known != size:
    fail("cannot reshape " & $size & " items into " & shapeText(shape))

# ---- The shapes of the answers
#
# What shape a function answers with, worked out from the shapes it is given: every backend
# uses these, the one that computes and the one that only records.

proc axesOf*(axes: openArray[int]; ndim: int): seq[bool] {.canFail.} =
  ## Which axes a list names, as one bool per axis. A negative axis counts from the end; an
  ## axis named twice fails.
  ##
  ## ```nim
  ## echo axesOf(@[0, -1], 3)
  ## ```
  ## ```text
  ## @[true, false, true]
  ## ```
  result = newSeq[bool](ndim)
  for a in axes:
    let k = axisIndex(a, ndim)
    if result[k]: fail("axis " & $a & " is named twice")
    result[k] = true

proc reducedShape*(shape: seq[int]; reduced: seq[bool]; keepdims: bool): seq[int] =
  ## The shape left when the axes marked are folded away, or kept with a length of 1.
  ##
  ## ```nim
  ## echo reducedShape(@[2, 3, 4], @[false, true, false], false)
  ## echo reducedShape(@[2, 3, 4], @[false, true, false], true)
  ## ```
  ## ```text
  ## @[2, 4]
  ## @[2, 1, 4]
  ## ```
  result = @[]
  var k = 0
  while k < shape.len:
    if not reduced[k]: result.add shape[k]
    elif keepdims: result.add 1
    k = k + 1

proc concatShape*(shapes: seq[seq[int]]; axis: int): seq[int] {.canFail.} =
  ## The shape of arrays joined along an axis: their lengths along it add up, and the other
  ## lengths must be the same.
  ##
  ## ```nim
  ## echo concatShape(@[@[2, 3], @[5, 3]], 0)
  ## ```
  ## ```text
  ## @[7, 3]
  ## ```
  if shapes.len == 0: fail("concat of no array")
  result = shapes[0]
  let ax = axisIndex(axis, result.len)
  var p = 1
  while p < shapes.len:
    if shapes[p].len != result.len:
      fail("concat of an array with " & $shapes[p].len & " axes and one with " & $result.len)
    var k = 0
    while k < result.len:
      if k == ax: result[k] = result[k] + shapes[p][k]
      elif shapes[p][k] != result[k]:
        fail("concat along axis " & $axis & " of the shapes " & shapeText(shapes[0]) & " and " &
             shapeText(shapes[p]) & ": only that axis may differ")
      k = k + 1
    p = p + 1

proc takeShape*(shape, indices: seq[int]; axis: int): seq[int] {.canFail.} =
  ## The shape of `take`: the axis is replaced by the shape of the indices.
  ##
  ## ```nim
  ## echo takeShape(@[3, 4, 5], @[7], 1)
  ## ```
  ## ```text
  ## @[3, 7, 5]
  ## ```
  let ax = axisIndex(axis, shape.len)
  result = @[]
  var k = 0
  while k < shape.len:
    if k == ax:
      for n in indices: result.add n
    else: result.add shape[k]
    k = k + 1

proc diagonalShape*(shape: seq[int]; offset: int; row, column: var int): seq[int] {.canFail.} =
  ## The shape of the diagonals of the tables an array is made of (its last two axes): the axes before them stay, and
  ## the length of the diagonal comes last. `row` and `column` say where a diagonal starts: `offset` above the main one,
  ## or below it when negative. One outside the table has no items.
  ##
  ## ```nim
  ## var row, column = 0
  ## echo diagonalShape(@[5, 3, 4], 0, row, column), " ", diagonalShape(@[3, 4], -1, row, column), " ", row, " ", column
  ## ```
  ## ```text
  ## @[5, 3] @[2] 1 0
  ## ```
  let n = shape.len
  if n < 2: fail("diagonal of an array with " & $n & " axes: it takes at least two")
  row = max(-offset, 0)
  column = max(offset, 0)
  result = @[]
  var k = 0
  while k < n - 2:
    result.add shape[k]
    k = k + 1
  result.add max(min(shape[n - 2] - row, shape[n - 1] - column), 0)

proc matmulShape*(a, b: seq[int]): seq[int] {.canFail.} =
  ## The shape of a matrix product: the last two axes are the matrices, `(n, k)` times
  ## `(k, m)` is `(n, m)`, and the axes before them broadcast. An array with one axis is a
  ## row on the left and a column on the right, and that axis is not in the answer.
  ##
  ## ```nim
  ## echo matmulShape(@[2, 3], @[3, 4]), " ", matmulShape(@[3], @[3, 4]), " ", matmulShape(@[5, 2, 3], @[3])
  ## ```
  ## ```text
  ## @[2, 4] @[4] @[5, 2]
  ## ```
  if a.len == 0 or b.len == 0: fail("matmul of an array with no axis: use multiply")
  let ka = a[a.len - 1]
  let kb = (if b.len == 1: b[0] else: b[b.len - 2])
  if ka != kb:
    fail("matmul of the shapes " & shapeText(a) & " and " & shapeText(b) & ": " & $ka &
         " columns do not meet " & $kb & " rows")
  var batchA: seq[int] = @[]
  var batchB: seq[int] = @[]
  var k = 0
  while k < a.len - 2:
    batchA.add a[k]
    k = k + 1
  k = 0
  while k < b.len - 2:
    batchB.add b[k]
    k = k + 1
  result = broadcastShapes(batchA, batchB)
  if a.len >= 2: result.add a[a.len - 2]
  if b.len >= 2: result.add b[b.len - 1]
