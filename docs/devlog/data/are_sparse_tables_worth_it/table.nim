## A sparse table on narry, as small as it can be: it keeps the numbers that are not zero, row after row, with the column of each. It knows
## the two products a model that learns by steps asks for, and nothing else. A toy of this post, not a part of the library.
import narry

type SparseTable* = object
  rows*, cols*: int
  starts*: seq[int32]     ## where each row starts in the two lists below, and the end of the last
  places*: seq[int32]     ## the column of each number
  numbers*: seq[float]    ## the numbers that are not zero

proc sparse*(x: Array): SparseTable {.raises: ArrayError.} =
  ## The numbers of `x` that are not zero.
  let v = values(x).f
  result = SparseTable(rows: shape(x)[0], cols: shape(x)[1], starts: @[0'i32])
  for i in 0 ..< result.rows:
    for j in 0 ..< result.cols:
      if v[i * result.cols + j] != 0.0:
        result.places.add int32(j)
        result.numbers.add v[i * result.cols + j]
    result.starts.add int32(result.numbers.len)

proc bytes*(s: SparseTable): int = 4 * s.starts.len + 12 * s.numbers.len

when not defined(nimony): {.push boundChecks: off, overflowChecks: off, rangeChecks: off.}
proc `∙`*(s: SparseTable; w: Array): Array {.raises: ArrayError.} =
  ## The table times a full one: a row of the answer adds up the rows of `w` that the numbers of this row point at.
  if ndim(w) != 2 or shape(w)[0] != s.cols: fail("the sizes do not fit")
  let k = shape(w)[1]
  let v = values(w).f
  var o = newSeq[float](s.rows * k)
  if k == 1:
    for i in 0 ..< s.rows:
      var sum = 0.0
      for n in s.starts[i] ..< s.starts[i + 1]: sum += s.numbers[n] * v[s.places[n]]
      o[i] = sum
  else:
    for i in 0 ..< s.rows:
      for n in s.starts[i] ..< s.starts[i + 1]:
        let (x, at) = (s.numbers[n], int(s.places[n]) * k)
        for c in 0 ..< k: o[i * k + c] += x * v[at + c]
  reshape(asarray(o), [s.rows, k])

proc `∙`*(w: Array; s: SparseTable): Array {.raises: ArrayError.} =
  ## A full table times this one, which walks it in the same order: every number is added where its column says.
  if ndim(w) != 2 or shape(w)[1] != s.rows: fail("the sizes do not fit")
  let k = shape(w)[0]
  let v = values(w.T).f
  var o = newSeq[float](s.cols * k)
  for i in 0 ..< s.rows:
    for n in s.starts[i] ..< s.starts[i + 1]:
      let (x, at) = (s.numbers[n], int(s.places[n]) * k)
      for c in 0 ..< k: o[at + c] += x * v[i * k + c]
  reshape(asarray(o), [s.cols, k]).T
when not defined(nimony): {.pop.}

# ---- what the regression also asks of its table

proc shape*(s: SparseTable): seq[int] = @[s.rows, s.cols]
proc astype*(s: SparseTable; dtype: DType): SparseTable = s
proc checkRows*(s: SparseTable) {.raises: ArrayError.} =
  for x in s.numbers:
    if x - x != 0.0: fail("the table has a NaN or an infinity")
