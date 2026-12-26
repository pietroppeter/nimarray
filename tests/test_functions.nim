## The first thirty functions: what the referee's values do not say. The dtype and the shape
## of each answer, what fails and when, that nothing changes its arguments, and what a backend
## that records knows before it runs. The values are the referee's business
## (tests/test_referee.nim), on every backend.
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
    let floats = asarray(@[@[0.5, 1.5], @[2.5, 3.5]], dtFloat32, backend)

    # creation: the dtype follows what is asked, the backend is the one asked
    assert dtype(zeros(@[2, 2], backend = backend)) == dtFloat64 and backend(zeros(3, dtInt8, backend)) == backend
    assert dtype(full(@[2], 7, backend = backend)) == dtInt64 and dtype(full(@[2], 7.0, backend = backend)) == dtFloat64
    assert dtype(full(@[2], true, backend = backend)) == dtBool
    assert dtype(arange(5, backend = backend)) == dtInt64 and dtype(arange(0.0, 1.0, 0.5, backend = backend)) == dtFloat64
    assert sameInts(shape(linspace(0.0, 1.0, 7, backend = backend)), @[7])
    assert backend(zerosLike(table)) == backend and dtype(onesLike(table)) == dtInt8
    assert sameInts(shape(emptyLike(table)), @[2, 3])
    assert fails(full(@[3], 300, dtInt8, backend)) and fails(full(@[3], 2.5, dtInt8, backend))
    assert fails(zeros(@[2, -1], backend = backend)) and fails(arange(0, 5, 0, backend = backend))
    assert fails(linspace(0.0, 1.0, -1, backend = backend))

    # reductions: the dtypes of NumPy, the shapes, and what an empty array gives
    assert dtype(sum(table)) == dtInt64 and dtype(sum(asarray(@[1, 2], dtUint8, backend))) == dtUint64
    assert dtype(sum(floats)) == dtFloat32 and dtype(prod(table)) == dtInt64
    assert dtype(max(table)) == dtInt8 and dtype(min(floats)) == dtFloat32
    assert dtype(mean(table)) == dtFloat64 and dtype(mean(floats)) == dtFloat32
    assert dtype(any(table)) == dtBool and dtype(all(floats)) == dtBool
    assert dtype(countNonzero(table)) == dtInt64
    assert shape(sum(table)).len == 0 and sameInts(shape(sum(table, axis = 0)), @[3])
    assert sameInts(shape(sum(table, axis = 1, keepdims = true)), @[2, 1])
    assert sameInts(shape(sum(table, axis = @[0, 1], keepdims = true)), @[1, 1])
    assert sameInts(shape(max(table, axis = -1)), @[2])
    assert toInt(item(to(sum(table), bkCpu), newSeq[int](0))) == 21
    let none = zeros(0, backend = backend)
    assert values(sum(none)).f[0] == 0.0 and values(prod(none)).f[0] == 1.0
    assert values(any(none)).i[0] == 0 and values(all(none)).i[0] == 1
    assert fails(max(none)) and fails(min(none))
    assert fails(sum(table, axis = 2)) and fails(sum(table, axis = @[0, 0]))
    # an empty table with rows of nothing: the largest of each column is nothing, and fine
    assert sameInts(shape(max(zeros(@[0, 3], backend = backend), axis = 1)), @[0])

    # elementwise
    assert dtype(isnan(floats)) == dtBool and dtype(isfinite(table)) == dtBool
    assert dtype(round(floats)) == dtFloat32 and dtype(round(table)) == dtInt8
    # `round` around 2 to the 52, where a float64 stops having halves, and at the smallest that are not 0
    let edges = asarray(@[4503599627370495.5, 4503599627370494.5, 4503599627370497.0, 9007199254740991.0, 1e300, 5e-324, 0.49999999999999994, -0.5], backend = backend)
    let whole = asarray(@[4503599627370496.0, 4503599627370494.0, 4503599627370497.0, 9007199254740991.0, 1e300, 0.0, 0.0, -0.0], backend = backend)
    assert toBool(all(round(edges) == whole)) and toBool(all(signbit(round(edges)) == signbit(whole)))
    assert toBool(all(round(-edges) == -whole)) and toBool(all(signbit(round(-edges)) == signbit(-whole)))
    assert dtype(clip(table, 2, 5)) == dtInt8 and dtype(clip(table, 2.5, 5.5)) == dtFloat64
    assert dtype(clip(floats, 1, 2)) == dtFloat32 and dtype(clip(table, max = 4)) == dtInt8
    assert fails(clip(table, 0, 300))                     # 300 is not an int8
    assert dtype(where(less(table, table), table, asarray(@[0.5, 1.5, 2.5], dtFloat64, backend))) == dtFloat64
    assert fails(where(table, table, table))              # the condition holds bools
    assert dtype(maximum(table, asarray(@[0.5, 1.5, 2.5], dtFloat32, backend))) == dtFloat32

    # running totals and differences
    assert dtype(cumulativeSum(table, axis = 0)) == dtInt64
    assert sameInts(shape(cumulativeSum(table, axis = 1, includeInitial = true)), @[2, 4])
    assert fails(cumulativeSum(table))                    # two axes: which one?
    assert sameInts(shape(diff(table)), @[2, 2]) and sameInts(shape(diff(table, axis = 0, n = 2)), @[0, 3])
    assert fails(diff(less(table, table))) and fails(diff(table, n = -1))

    # joining
    assert sameInts(shape(concat([table, table])), @[4, 3]) and sameInts(shape(concat([table, table], axis = 1)), @[2, 6])
    assert sameInts(shape(stack([table, table])), @[2, 2, 3]) and sameInts(shape(stack([table, table], axis = -1)), @[2, 3, 2])
    assert dtype(concat([table, asarray(@[@[0.5, 0.5, 0.5]], dtFloat32, backend)])) == dtFloat32
    assert fails(concat([table, asarray(@[1, 2], dtInt8, backend)]))
    assert fails(concat([table, asarray(@[@[1, 2]], dtInt8, backend)]))
    assert fails(stack([table, asarray(@[@[1, 2]], dtInt8, backend)]))
    assert sameInts(shape(repeat(table, 2)), @[12]) and sameInts(shape(repeat(table, 3, axis = 1)), @[2, 9])
    assert fails(repeat(table, -1)) and fails(repeat(table, asarray(@[1, 2], dtInt64, backend), axis = 1))
    assert sameInts(shape(expandDims(table, 1)), @[2, 1, 3]) and sameInts(shape(squeeze(expandDims(table, -1), 2)), @[2, 3])
    assert fails(squeeze(table, 0))

    # sorting and searching: a new array, the argument as it was
    let ordered = sort(table)
    assert values(ordered).i[0] == 1 and values(table).i[0] == 3
    assert dtype(argsort(table)) == dtInt64 and dtype(sort(table)) == dtInt8
    assert sameInts(shape(sort(table, axis = 0)), @[2, 3])
    assert dtype(searchsorted(sort(reshape(table, @[-1])), floats)) == dtInt64
    assert sameInts(shape(searchsorted(sort(reshape(table, @[-1])), floats)), @[2, 2])
    assert fails(searchsorted(table, table)) and fails(searchsorted(sort(reshape(table, @[-1])), table, side = "middle"))
    let found = nonzero(table)
    assert found.len == 2 and dtype(found[0]) == dtInt64 and backend(found[1]) == backend
    assert fails(nonzero(sum(table)))
    assert dtype(uniqueValues(table)) == dtInt8 and sameInts(shape(uniqueValues(concat([table, table]))), @[6])
    assert backend(uniqueValues(table)) == backend

    # taking by index
    assert sameInts(shape(take(table, @[2, 0, 0, 1], axis = 1)), @[2, 4])
    assert sameInts(shape(take(table, asarray(@[@[0, 1], @[1, 0]], dtInt64, backend), axis = 0)), @[2, 2, 3])
    assert fails(take(table, floats, axis = 0))           # an index is a whole number
    # an index out of range is found where the numbers are: at once, or when the tape runs
    assert fails(values(take(table, @[3], axis = 1))) and fails(values(take(table, @[-4], axis = 1)))

    # the matrix product
    assert sameInts(shape(matmul(table, permuteDims(table, @[1, 0]))), @[2, 2])
    assert shape(matmul(asarray(@[1, 2, 3], dtInt8, backend), asarray(@[1, 2, 3], dtInt8, backend))).len == 0
    assert dtype(matmul(table, asarray(@[0.5, 0.5, 0.5], dtFloat32, backend))) == dtFloat32
    assert fails(matmul(table, table)) and fails(matmul(sum(table), table))

    # nothing changed its arguments (decision 0014)
    assert values(table).i[0] == 3 and values(table).i[5] == 4 and values(floats).f[3] == 3.5

  # the constants, spelled as Python does
  assert values(isnan(full(@[2], nan))).i[0] == 1 and values(isfinite(full(@[1], -inf))).i[0] == 0
  assert values(sin(full(@[1], pi / 2.0))).f[0] == 1.0

  # the kinds of dtypes
  assert isdtype(dtUint8, "unsigned integer") and not isdtype(dtUint8, "signed integer")
  assert isdtype(dtBool, ["numeric", "bool"]) and not isdtype(dtBool, "numeric")
  assert isdtype(dtComplex64, "complex floating") and isdtype(dtFloat32, dtFloat32)
  assert fails(isdtype(dtInt8, "integer"))

  # on the CPU backend: what is a view and what is a new array
  let a = asarray(@[@[3, 1, 2], @[6, 5, 4]])
  assert sharesMemory(a, expandDims(a)) and sharesMemory(a, squeeze(expandDims(a), 0))
  assert not sharesMemory(a, sort(a)) and not sharesMemory(a, concat([a])) and not sharesMemory(a, sum(a, axis = 0))
  assert not sharesMemory(a, take(a, @[0, 1], axis = 0)) and not sharesMemory(a, cumulativeSum(a, axis = 0))
  # an answer can be written to, also when the argument is read-only
  var locked = asarray(@[3, 1, 2])
  locked.writeable = false
  var again = sort(locked)
  setItem(again, @[0], scalar(9))
  assert values(again).i[0] == 9 and values(locked).i[0] == 3

  # on the tape: the dtype and the shape of an answer are known before anything runs, and a
  # function whose shape depends on the numbers runs the tape
  let t = asarray(@[@[3, 1, 2], @[6, 5, 4]], dtInt8, bkTape)
  let later = matmul(cumulativeSum(sort(t), axis = 1), permuteDims(t, @[1, 0]))
  assert dtype(later) == dtInt64 and sameInts(shape(later), @[2, 2]) and backend(later) == bkTape
  assert sameInts(shape(mean(concat([t, t]), axis = 0)), @[3]) and dtype(mean(t)) == dtFloat64
  assert values(later).i.len == 4
  assert sameInts(shape(uniqueValues(t)), @[6]) and nonzero(t)[0].shape.len == 1

try:
  main()
except ArrayError as e:
  assert false, e.msg
