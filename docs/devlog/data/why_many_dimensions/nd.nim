## What an array with many axes needs beyond the toy of *Pictures of an array*: taking one
## index along an axis (which drops the axis), moving an axis, and a sum or a mean along an
## axis. It is not nimarray: it is built on that post's toy.nim, a buffer, a shape, strides
## and an offset, with whole numbers as items. It compiles on Nim 2, on Nimony and with `nim js`.
import std/assertions
import ../pictures_of_an_array/toy
export toy

proc fromItems*(shape: seq[int]; items: seq[int]): Toy =
  ## A new array of that shape over those items, in reading order.
  result = Toy(buffer: Buffer(items: items), shape: shape, strides: rowStrides(shape), offset: 0)
  assert result.size == items.len, "the shape and the number of items differ"

proc at*(a: Toy; index: seq[int]): int =
  ## `a[i, j, ...]` with every index given: one item.
  a.buffer.items[a.position(index)]

proc pick*(a: Toy; axis, i: int): Toy =
  ## One index along one axis, as `clip[3]` or `picture[:, :, 0]`: the axis is gone from the
  ## shape, and the array has one axis less. Nothing moves: the start goes `i` steps along
  ## that axis, and the stride of the axis is dropped with it.
  assert i >= 0 and i < a.shape[axis], "the index is outside the axis"
  var shape: seq[int] = @[]
  var strides: seq[int] = @[]
  for k in 0 ..< a.shape.len:
    if k != axis:
      shape.add a.shape[k]
      strides.add a.strides[k]
  result = Toy(buffer: a.buffer, shape: shape, strides: strides,
               offset: a.offset + i * a.strides[axis])

proc moveAxis*(a: Toy; source, destination: int): Toy =
  ## `np.moveaxis(a, source, destination)`: the same items, with one axis taken out and put
  ## back at another place, as when a picture kept as (rows, columns, colours) is wanted as
  ## (colours, rows, columns). Nothing moves: the shape and the strides are reordered.
  var others: seq[int] = @[]
  for k in 0 ..< a.shape.len:
    if k != source: others.add k
  var order: seq[int] = @[]
  for k in 0 ..< a.shape.len:
    if k == destination: order.add source
    elif k < destination: order.add others[k]
    else: order.add others[k - 1]
  var shape: seq[int] = @[]
  var strides: seq[int] = @[]
  for k in order:
    shape.add a.shape[k]
    strides.add a.strides[k]
  result = Toy(buffer: a.buffer, shape: shape, strides: strides, offset: a.offset)

proc sumAxis*(a: Toy; axis: int): Toy =
  ## `a.sum(axis)`: the axis is folded away by adding along it. A new array, with one axis
  ## less: each of its items is the sum of the items that differed only along that axis.
  var items: seq[int] = @[]
  let first = a.pick(axis, 0)
  for v in first.values: items.add v
  for i in 1 ..< a.shape[axis]:
    let layer = a.pick(axis, i).values
    for j in 0 ..< items.len: items[j] = items[j] + layer[j]
  result = fromItems(first.shape, items)

proc floorDiv(a, b: int): int =
  ## Python's `//`: the division rounded down, also for a negative `a`.
  result = a div b
  if a mod b != 0 and (a < 0) != (b < 0): dec result

proc meanAxis*(a: Toy; axis: int): Toy =
  ## The mean along an axis in whole numbers, rounded down: `a.sum(axis) // a.shape[axis]`.
  result = a.sumAxis(axis)
  for j in 0 ..< result.buffer.items.len:
    result.buffer.items[j] = floorDiv(result.buffer.items[j], a.shape[axis])

proc stack*(parts: seq[Toy]): Toy =
  ## `np.stack(parts)`: arrays of one shape become one array with a new first axis, one step
  ## of it for each part. A new array: the items are written one part after the other.
  var items: seq[int] = @[]
  for p in parts:
    assert p.shape == parts[0].shape, "the parts must have one shape"
    for v in p.values: items.add v
  var shape = @[parts.len]
  for d in parts[0].shape: shape.add d
  result = fromItems(shape, items)
