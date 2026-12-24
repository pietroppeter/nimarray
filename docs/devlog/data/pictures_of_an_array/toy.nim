## A toy strided array, for the post *Pictures of an array*. It is not nimarray: it is the
## smallest thing that has a buffer, a shape, strides and an offset, so that the post can draw
## them. Items are integers and strides count items, not bytes. It compiles on Nim 2, on
## Nimony and with `nim js`.
import std/assertions
import reshape_rule

type
  Buffer* = ref object
    ## The memory: one row of items. A `ref`, so that two arrays can look at the same one.
    items*: seq[int]
  Toy* = object
    ## An array is a way to read a buffer: where to start, how many steps along each axis,
    ## and how far each step goes.
    buffer*: Buffer
    shape*: seq[int]
    strides*: seq[int]
    offset*: int

const none* = low(int)   ## a part of a slice left out, as in Python's `a[::2]`

proc product(s: seq[int]): int =
  result = 1
  for d in s: result = result * d

proc size*(a: Toy): int = product(a.shape)

proc rowStrides*(shape: seq[int]): seq[int] =
  ## The strides of a fresh array (C order): the last axis steps by one item, and each axis
  ## before it steps over everything after it.
  result = newSeq[int](shape.len)
  var step = 1
  var k = shape.len - 1
  while k >= 0:
    result[k] = step
    step = step * shape[k]
    dec k

proc arange*(n: int): Toy =
  ## `np.arange(n)`: a new buffer holding 0, 1, ... n-1, read as one row.
  var items = newSeq[int](n)
  for i in 0 ..< n: items[i] = i
  result = Toy(buffer: Buffer(items: items), shape: @[n], strides: @[1], offset: 0)

proc position*(a: Toy; index: seq[int]): int =
  ## Where in the buffer the item at `index` is: the whole of strided indexing is this sum.
  result = a.offset
  for k in 0 ..< index.len:
    result = result + index[k] * a.strides[k]

proc positions*(a: Toy): seq[int] =
  ## The position of every item, in the order the array reads them (the last index moves
  ## fastest, like the digits of a counter).
  result = @[]
  let n = a.size
  var index = newSeq[int](a.shape.len)
  for count in 0 ..< n:
    result.add a.position(index)
    var k = a.shape.len - 1
    while k >= 0:
      inc index[k]
      if index[k] < a.shape[k]: break
      index[k] = 0
      dec k

proc values*(a: Toy): seq[int] =
  ## The items, in the order the array reads them.
  result = @[]
  for p in a.positions: result.add a.buffer.items[p]

proc sharesMemory*(a, b: Toy): bool = a.buffer == b.buffer

proc isContiguous*(a: Toy): bool =
  ## True when reading the array in order is one walk through memory, one item at a time
  ## (NumPy's `C_CONTIGUOUS`).
  var step = 1
  var k = a.shape.len - 1
  while k >= 0:
    if a.shape[k] != 1 and a.strides[k] != step: return false
    step = step * a.shape[k]
    dec k
  result = true

proc copy*(a: Toy): Toy =
  ## A new buffer with the items in reading order: the only operation here that moves data.
  result = Toy(buffer: Buffer(items: a.values), shape: a.shape,
               strides: rowStrides(a.shape), offset: 0)

proc transpose*(a: Toy): Toy =
  ## `a.T`: the axes in reverse order. Nothing moves: the shape and the strides are reversed.
  result = a
  let n = a.shape.len
  for k in 0 ..< n:
    result.shape[k] = a.shape[n - 1 - k]
    result.strides[k] = a.strides[n - 1 - k]

proc slice*(a: Toy; axis: int; start = none; stop = none; step = 1): Toy =
  ## `a[start:stop:step]` along one axis, with Python's rules. Nothing moves: the offset goes
  ## to the first item kept, the stride is multiplied by the step, the shape shrinks.
  let n = a.shape[axis]
  var first = start
  var last = stop
  if step > 0:
    if first == none: first = 0
    elif first < 0: first = max(first + n, 0)
    else: first = min(first, n)
    if last == none: last = n
    elif last < 0: last = max(last + n, 0)
    else: last = min(last, n)
  else:
    if first == none: first = n - 1
    elif first < 0: first = max(first + n, -1)
    else: first = min(first, n - 1)
    if last == none: last = -1
    elif last < 0: last = max(last + n, -1)
    else: last = min(last, n - 1)
  var count = 0
  if step > 0 and last > first: count = (last - first + step - 1) div step
  if step < 0 and last < first: count = (first - last - step - 1) div (-step)
  result = a
  result.offset = a.offset + first * a.strides[axis]
  result.strides[axis] = a.strides[axis] * step
  result.shape[axis] = count

proc reshape*(a: Toy; shape: seq[int]): Toy =
  ## `a.reshape(shape)`: the same items in the same reading order, in another shape. A view
  ## when some strides can read the memory that way (NumPy's rule, in reshape_rule.nim), a
  ## copy when none can.
  assert product(shape) == a.size, "cannot reshape: the sizes differ"
  var ok = false
  let strides = reshapedStrides(a.shape, a.strides, shape, ok)
  if ok:
    result = Toy(buffer: a.buffer, shape: shape, strides: strides, offset: a.offset)
  else:
    result = Toy(buffer: Buffer(items: a.values), shape: shape,
                 strides: rowStrides(shape), offset: 0)

proc broadcastTo*(a: Toy; shape: seq[int]): Toy =
  ## `np.broadcast_to(a, shape)`: an axis of length 1, or one that is missing on the left, is
  ## read again and again. Nothing moves: its stride is 0.
  let extra = shape.len - a.shape.len
  assert extra >= 0, "cannot broadcast to fewer axes"
  result = Toy(buffer: a.buffer, shape: shape, strides: newSeq[int](shape.len), offset: a.offset)
  for k in 0 ..< a.shape.len:
    if a.shape[k] == shape[k + extra]:
      result.strides[k + extra] = a.strides[k]
    else:
      assert a.shape[k] == 1, "cannot broadcast: an axis is neither equal nor 1"

proc windows*(a: Toy; width: int): Toy =
  ## Every run of `width` neighbours of a row, as the rows of a table
  ## (`sliding_window_view`). Nothing moves: both axes step by the row's stride.
  assert a.shape.len == 1 and width <= a.shape[0]
  result = Toy(buffer: a.buffer, shape: @[a.shape[0] - width + 1, width],
               strides: @[a.strides[0], a.strides[0]], offset: a.offset)

proc put*(a: Toy; index: seq[int]; value: int) =
  ## `a[index] = value`: writes into the buffer, so every array that reads it sees it.
  a.buffer.items[a.position(index)] = value
