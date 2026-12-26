## Shapes, sets and searching: what the referee's values do not say. What fails and when, what
## is a view and what is a new array, the backend of each answer, and what a backend that
## records knows before it runs. The values are the referee's business (tests/test_referee.nim).
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc sameInts(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    var k = 0
    while k < a.len:
      if a[k] != b[k]: result = false
      k = k + 1

proc main() {.canFail.} =
  for backend in Backend:
    if not held(dtInt8, backend): continue
    let table = asarray(@[@[3, 1, 2], @[6, 5, 4]], dtInt8, backend)
    let row = asarray(@[1, 2, 3], dtInt8, backend)
    let floats = asarray(@[0.5, 1.5, 2.5], dtFloat32, backend)

    # asarray: up to four levels, a rectangle at each, and an array given to it
    let cube = asarray(@[@[@[1, 2], @[3, 4], @[5, 6]], @[@[7, 8], @[9, 10], @[11, 12]]], dtInt16, backend)
    assert sameInts(shape(cube), @[2, 3, 2]) and dtype(cube) == dtInt16 and sameInts(toInts(cube), toInts(arange(1, 13)))
    assert sameInts(shape(asarray(@[@[@[@[0.5], @[1.5]]]], backend = backend)), @[1, 1, 2, 1])
    assert dtype(asarray(@[@[@[@[true]]]], backend)) == dtBool and dtype(asarray(@[@[@[true]]], backend)) == dtBool
    assert fails(asarray(@[@[@[1, 2]], @[@[1, 2], @[3, 4]]], backend = backend))   # one table has two rows
    assert fails(asarray(@[@[@[1, 2]], @[@[1]]], backend = backend))               # one row has one item
    let noTables: seq[seq[seq[float]]] = @[]
    assert sameInts(shape(asarray(noTables, backend = backend)), @[0, 0, 0])
    assert dtype(asarray(table, dtFloat64)) == dtFloat64 and fails(asarray(table, dtFloat64, copy = false))
    assert dtype(asarray(table, dtInt8, copy = false)) == dtInt8 and asarray(table, bkCpu).backend == bkCpu

    # creation
    assert dtype(eye(2, backend = backend)) == dtFloat64 and eye(2, backend = backend).backend == backend
    assert sameInts(shape(eye(2, 3, backend = backend)), @[2, 3]) and sameInts(shape(eye(0, backend = backend)), @[0, 0])
    assert fails(eye(-1, backend = backend)) and fails(eye(2, -1, backend = backend))
    assert dtype(tril(table)) == dtInt8 and triu(table).backend == backend
    assert fails(tril(row)) and fails(triu(row))
    let grid = meshgrid([row, floats])
    assert grid.len == 2 and dtype(grid[0]) == dtInt8 and dtype(grid[1]) == dtFloat32 and grid[1].backend == backend
    assert fails(meshgrid([row], indexing = "yx"))
    let none: seq[Array] = @[]
    assert meshgrid(none).len == 0 and broadcastArrays(none).len == 0

    # manipulation: every answer keeps the dtype and the backend
    assert fails(moveaxis(table, 2, 0)) and fails(moveaxis(table, @[0, 1], @[0])) and fails(moveaxis(table, @[0, 0], @[0, 1]))
    assert fails(moveaxis(table, @[0, 1], @[1, 1])) and fails(flip(table, @[0, 0])) and fails(flip(table, @[2]))
    assert dtype(roll(table, 1)) == dtInt8 and roll(table, 1, axis = 0).backend == backend
    assert fails(roll(table, 1, axis = 2)) and fails(roll(table, @[1, 2], @[0, 1, 1]))
    assert sameInts(toInts(roll(table, 2, axis = @[1])), toInts(roll(table, 2, axis = 1)))
    assert sameInts(shape(tile(table, @[2, 1, 2])), @[2, 2, 6]) and fails(tile(table, @[-1]))
    assert unstack(table).len == 2 and unstack(table, axis = -1).len == 3 and fails(unstack(sum(table)))
    assert dtype(unstack(table)[0]) == dtInt8 and unstack(table)[1].backend == backend
    assert fails(broadcastArrays([table, asarray(@[1, 2], dtInt8, backend)]))
    assert fails(diff(table, prepend = asarray(@[1, 2], backend = backend)))      # one axis beside two
    assert dtype(diff(row, append = asarray(0.5, backend = backend))) == dtFloat64

    # sets
    let u = uniqueAll(table)
    assert dtype(u.values) == dtInt8 and dtype(u.indices) == dtInt64 and dtype(u.inverseIndices) == dtInt64
    assert dtype(u.counts) == dtInt64 and u.counts.backend == backend and sameInts(shape(u.inverseIndices), shape(table))
    assert sameInts(toInts(take(u.values, u.inverseIndices, 0)), toInts(table))   # the way back
    assert sameInts(toInts(take(table, u.indices)), toInts(u.values))
    assert dtype(isin(table, row)) == dtBool and isin(table, floats).backend == backend
    assert fails(isin(table, asarray(@[1, 2], dtUint64, backend)))                # no dtype holds both

    # a number on either side of `where`
    assert dtype(where(table > 2, table, 0)) == dtInt8 and dtype(where(table > 2, 0.5, table)) == dtFloat64
    assert dtype(where(table > 2, floats, 0.5)) == dtFloat32 and dtype(where(table > 2, 1, 0)) == dtInt64
    assert dtype(where(table > 2, 1.0, 0)) == dtFloat64 and dtype(where(table > 2, true, false)) == dtBool
    assert where(table > 2, 1, 0).backend == backend and fails(where(table > 2, table, 300))

    # taking along an axis
    assert dtype(takeAlongAxis(table, argsort(table))) == dtInt8
    assert sameInts(toInts(takeAlongAxis(table, argsort(table))), toInts(sort(table)))
    assert fails(takeAlongAxis(table, asarray(@[0], backend = backend)))          # one axis for two
    assert fails(takeAlongAxis(table, zeros(@[2, 1], backend = backend)))         # an index is a whole number
    assert fails(takeAlongAxis(table, zeros(@[4, 1], dtInt64, backend)))          # four rows beside two
    # an index past the end of its row, though not of the array, is refused all the same
    assert fails(values(takeAlongAxis(table, full(@[2, 1], 3, backend = backend))))
    assert fails(values(takeAlongAxis(table, full(@[2, 1], -4, backend = backend))))

    # products
    assert dtype(vecdot(table, table)) == dtInt8 and sameInts(shape(vecdot(table, table)), @[2])
    assert dtype(tensordot(table, floats, axes = 1)) == dtFloat32 and shape(tensordot(table, table)).len == 0
    assert fails(vecdot(table, asarray(@[1, 2], dtInt8, backend))) and fails(vecdot(sum(table), row))
    assert fails(vecdot(table, asarray(@[1], dtInt8, backend)))                   # the axis does not broadcast
    assert fails(tensordot(table, table, axes = 1)) and fails(tensordot(table, table, axes = 3)) and fails(tensordot(table, table, axes = -1))
    assert fails(tensordot(table, table, axes = (@[0, 1], @[0]))) and fails(tensordot(table, table, axes = (@[0, 0], @[0, 1])))

    # nothing changed its arguments (decision 0014)
    assert sameInts(toInts(table), @[3, 1, 2, 6, 5, 4]) and sameInts(toInts(row), @[1, 2, 3])

  # on the CPU backend: what is a view, and what is a new array that can be written to
  let a = asarray(@[@[3, 1, 2], @[6, 5, 4]])
  assert sharesMemory(a, asarray(a)) and not sharesMemory(a, asarray(a, copy = true)) and sharesMemory(a, asarray(a, copy = false))
  assert not sharesMemory(a, asarray(a, dtInt64, copy = true)) and sharesMemory(a, asarray(a, dtInt64))
  assert sharesMemory(a, moveaxis(a, 0, 1)) and sharesMemory(a, flip(a, @[0, 1])) and sharesMemory(a, unstack(a)[1])
  assert sharesMemory(a, broadcastArrays([a])[0]) and not writeable(broadcastArrays([a])[0])
  # also when there is nothing to move, to repeat or to leave out
  assert not sharesMemory(a, roll(a, 0)) and not sharesMemory(a, roll(a, 3, axis = 1)) and not sharesMemory(a, tile(a, 1))
  let noAxes: seq[int] = @[]
  assert not sharesMemory(a, roll(a, 1, axis = noAxes)) and not sharesMemory(a, tile(a, noAxes))
  let one = meshgrid([asarray(@[1, 2])])
  assert writeable(one[0]) and writeable(meshgrid([a, a])[0]) and not sharesMemory(a, triu(a, k = -9))

  # on the tape: the shape and the dtype are known before anything runs. The sets have to run
  let t = asarray(@[@[3, 1, 2], @[6, 5, 4]], dtInt8, bkTape)
  let later = tensordot(tile(roll(t, 1), @[1, 2]), takeAlongAxis(t, argsort(t)), axes = (@[0], @[0]))
  assert sameInts(shape(later), @[6, 3]) and dtype(later) == dtInt8
  assert sameInts(shape(isin(t, t)), @[2, 3]) and sameInts(shape(uniqueAll(t).values), @[6])
  # an index out of range is found when the tape runs, not before
  let tooFar = takeAlongAxis(t, full(@[2, 1], 3, backend = bkTape))
  assert sameInts(shape(tooFar), @[2, 1]) and fails(values(tooFar))

try:
  main()
except ArrayError as e:
  assert false, e.msg
