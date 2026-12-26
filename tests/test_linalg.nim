## Products, diagonals and norms: what the referee's values do not say. That a diagonal is a view and is written
## through, what fails and when, and identities on tables larger than the stored cases, whose two sides are
## computed in different ways. The values are the referee's business (tests/test_referee.nim).
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc small(rng: RandomState; rows, columns: int; backend: Backend): Array {.canFail.} =
  ## A table of whole numbers from -9 to 9, whose products and sums are exact also as floats.
  result = reshape(asarray(rng.randint(-9, 10, rows * columns), backend = backend), @[rows, columns])

proc same(a, b: Array): bool {.canFail.} =
  result = sameShape(shape(a), shape(b)) and dtype(a) == dtype(b) and toBool(all(a == b))

proc written() {.canFail.} =
  ## A diagonal is a view, whatever the array is a view of, and a write into it is seen.
  let a = reshape(arange(12), @[3, 4])
  assert sharesMemory(diagonal(a), a) and strides(diagonal(a)) == @[5] and offset(diagonal(a, offset = -1)) == 4
  assert sharesMemory(diagonal(a.T), a) and strides(diagonal(a.T)) == @[5]
  diagonal(a) += 100
  assert $a == "[[100, 1, 2, 3], [4, 105, 6, 7], [8, 9, 110, 11]]"
  diagonal(a, offset = 1)[_] = 0
  assert $a == "[[100, 0, 2, 3], [4, 105, 0, 7], [8, 9, 110, 0]]"
  diagonal(a[1 .. 2, _])[0] = -1                 # of a part: the item (1, 0)
  diagonal(a[1 .. 2, _].T) *= 2
  assert $a == "[[100, 0, 2, 3], [-2, 105, 0, 7], [8, 18, 110, 0]]"
  diagonal(a)[asarray(@[true, false, true])] = 7
  assert toInts(diagonal(a)) == @[7, 105, 7]
  # each table of a stack has its own
  let cube = zeros(@[2, 3, 3], dtInt64)
  diagonal(cube) += asarray(@[@[1], @[2]])
  assert same(cube[1], 2 * eye(3, dtype = dtInt64)) and same(cube[0], eye(3, dtype = dtInt64))
  # no write into a copy is lost, and a read-only array stays so
  assert refuses((diagonal(a[asarray(@[0, 1])])[0] = 1))
  assert not diagonal(broadcastTo(arange(3), @[3, 3])).writeable
  var locked = zeros(@[2, 2])
  locked.writeable = false
  assert refuses((diagonal(locked)[0] = 1.0)) and refuses((diagonal(locked) += 1.0))
  # the others give new arrays, also where nothing is computed
  let square = a[_, 0 .. 2]
  assert not sharesMemory(matrixPower(square, 1), a) and matrixPower(square, 0).writeable

proc main() {.canFail.} =
  written()
  for backend in Backend:
    if not held(dtInt8, backend): continue
    let rng = randomState(3)
    let row = asarray(@[1, 2, 3], dtInt8, backend)
    let table = asarray(@[@[3, 1, 2], @[6, 5, 4]], dtInt8, backend)

    # what fails
    assert fails(diagonal(row)) and fails(trace(row))
    assert fails(outer(table, row)) and fails(outer(row, sum(row)))
    assert fails(cross(table, row, axis = 0)) and fails(cross(row, row, axis = 1)) and fails(cross(row, row[0 .. 1]))
    assert fails(matrixPower(table, 2)) and fails(matrixPower(row, 2)) and fails(matrixPower(ones([2, 2], backend = backend), -1))
    assert fails(vectorNorm(table, axis = 2)) and fails(vectorNorm(table, axis = @[0, 0])) and fails(matrixNorm(row))
    assert fails(matrixNorm(table, ord = 3)) and fails(matrixNorm(row, ord = 2)) and fails(matrixNorm(row, ord = "nuc"))
    assert fails(matrixNorm(table, ord = "frob")) and fails(matrixNorm(row, ord = 1))

    # the dtype and the backend of the answers
    assert dtype(diagonal(table)) == dtInt8 and dtype(trace(table)) == dtInt64 and dtype(outer(row, row)) == dtInt8
    assert dtype(vectorNorm(table)) == dtFloat64 and dtype(matrixNorm(astype(table, dtFloat32), ord = 1)) == dtFloat32
    for x in [diagonal(table), trace(table), outer(row, row), cross(row, row), matrixPower(outer(row, row), 0),
              vectorNorm(row, ord = 3), matrixNorm(table)]: assert x.backend == backend

    # identities. The sizes are past the 8 and the 128 items that a sum adds together
    let (a, b) = (small(rng, 40, 150, backend), small(rng, 150, 40, backend))
    assert same(trace(a ∙ b), trace(b ∙ a)) and same(trace(a ∙ b), sum(a * b.T))
    assert same(diagonal(a, offset = 3), diagonal(a.T, offset = -3))
    assert same(diagonal(a ∙ b), vecdot(a, b.T))
    let s = a[_, 0 .. 39] % 3
    assert same(matrixPower(s, 5), s ∙ s ∙ s ∙ s ∙ s) and same(matrixPower(s, 6), matrixPower(matrixPower(s, 3), 2))
    assert same(outer(a[0], b[_, 0]).T, outer(b[_, 0], a[0])) and same(outer(a[0], b[_, 0]), tensordot(a[0], b[_, 0], axes = 0))
    let (u, v) = (small(rng, 200, 3, backend), small(rng, 200, 3, backend))
    let w = cross(u, v)
    assert same(w, -cross(v, u)) and same(w.T, cross(u.T, v.T, axis = 0)) and toInt(sum(abs(vecdot(w, u)) + abs(vecdot(w, v)))) == 0
    let f = astype(a, dtFloat64)                 # whole numbers: every sum is exact
    assert same(matrixNorm(f), vectorNorm(f)) and same(matrixNorm(f), sqrt(astype(trace(a ∙ a.T), dtFloat64)))
    assert same(matrixNorm(f, ord = 1), matrixNorm(f.T, ord = inf)) and same(matrixNorm(f, ord = -1), matrixNorm(f.T, ord = -inf))
    assert same(vectorNorm(f, axis = @[0, 1], ord = 1, keepdims = true), reshape(sum(abs(f)), @[1, 1]))

try:
  main()
except ArrayError as e:
  assert false, e.msg
