## The largest, the smallest and the sum of each row, for rows of 1 to 40 numbers and tables read in several
## ways (transposed, backwards, every second row, folded over two axes), against a loop that goes one number at a time.
## The CPU backend folds many short rows at once, and on JavaScript adds whole numbers as floats: a mistake at the end of a
## block or in a stride shows here. Numbers with NaNs and zeros of both signs, and whole numbers at the ends
## of their range.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc sameFloat(a, b: float): bool = a == b or (a != a and b != b)

proc hard(rows, columns: int; backend: Backend): Array {.canFail.} =
  ## Numbers without a pattern, with a NaN, an infinity and zeros here and there.
  let nan = 0.0 / 0.0
  var v: seq[float] = @[]
  var seed = 7
  for k in 0 ..< rows * columns:
    seed = (seed * 1103 + 12289) mod 1048576
    if seed mod 97 == 0: v.add nan
    elif seed mod 13 == 0: v.add 0.0
    elif seed mod 17 == 0: v.add -0.0
    else: v.add float(seed mod 2001 - 1000) / 8.0
  result = reshape(asarray(v, backend = backend), [rows, columns])

proc checkFloats(table: Array) {.canFail.} =
  let rows = shape(table)[0]
  let columns = shape(table)[1]
  let v = values(table)
  let high = values(max(table, axis = 1))
  let low = values(min(table, axis = 1))
  for r in 0 ..< rows:
    var largest = v.f[r * columns]
    var smallest = largest
    for c in 1 ..< columns:
      let x = v.f[r * columns + c]
      if largest == largest and (x > largest or x != x): largest = x
      if smallest == smallest and (x < smallest or x != x): smallest = x
    assert sameFloat(high.f[r], largest) and sameFloat(low.f[r], smallest)

proc checkWhole(table: Array) {.canFail.} =
  ## The sums of the rows and of the columns: they are int64 or uint64, compared as floats, which hold them exactly here.
  ## On a backend with no 64 bits a sum wraps around at 32, so only numbers that are small stay in the question.
  let rows = shape(table)[0]
  let columns = shape(table)[1]
  let float = fitted(dtFloat64, backend(table))
  let v = values(astype(table, float))
  let across = values(astype(sum(table, axis = 1), float))
  let down = values(astype(sum(table, axis = 0), float))
  var everything = 0.0
  for r in 0 ..< rows:
    var total = 0.0
    for c in 0 ..< columns: total = total + v.f[r * columns + c]
    assert across.f[r] == total
    everything = everything + total
  for c in 0 ..< columns:
    var total = 0.0
    for r in 0 ..< rows: total = total + v.f[r * columns + c]
    assert down.f[c] == total
  assert toFloat(astype(sum(table), float)) == everything

proc main() {.canFail.} =
  for backend in Backend:
    for columns in [1, 2, 3, 5, 10, 15, 16, 31, 32, 33, 40]:
      for rows in [1, 3, 4, 127, 128, 130]:
        let table = hard(rows, columns, backend)
        checkFloats(table)
        checkFloats(astype(table, dtFloat32))
        checkFloats(flip(table))
        checkFloats(table[_|2])
        checkFloats(hard(columns, rows, backend).T)
        let numbers = where(isnan(table), 0.0, table)
        if not held(dtInt64, backend):
          checkWhole(astype(numbers, dtInt32))
          checkWhole(astype(abs(numbers), dtUint32).T)
          continue
        checkWhole(astype(numbers * 200.0, dtInt16))
        checkWhole(astype(numbers * 10000000.0, dtInt32))
        checkWhole(astype(abs(numbers) * 30000000.0, dtUint32).T)
        checkWhole(astype(flip(numbers), dtInt8))
        checkWhole(astype(numbers, dtInt64))
    # two axes folded, one between them kept, and what comes back keeps its place
    let cube = astype(reshape(arange(6 * 5 * 7, backend = backend), [6, 5, 7]), dtInt32)
    assert toBool(all(max(cube, axis = [0, 2]) == max(max(cube, axis = 2), axis = 0)))
    assert toBool(all(sum(cube, axis = [0, 2]) == sum(sum(cube, axis = 2), axis = 0)))
    assert toBool(all(max(permuteDims(cube, [1, 0, 2]), axis = 2) == max(cube, axis = 2).T))
    assert toBool(all(min(cube, axis = 1, keepdims = true) == cube[_, 0 .. 0, _]))

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: assert false, e.msg
else: main()
