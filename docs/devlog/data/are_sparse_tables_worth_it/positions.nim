## Categories turned into columns, without making the columns: every row has one 1 for each category, so it is enough to keep where the ones are.
## The same two products as the sparse table's, with nothing to multiply. A toy of this post, not a part of the library.
import narry

type OneHot* = object
  rows*, cols*, categories*: int
  places*: seq[int32]     ## row after row, for each category the column where the 1 would be

proc shape*(s: OneHot): seq[int] = @[s.rows, s.cols]
proc astype*(s: OneHot; dtype: DType): OneHot = s
proc checkRows*(s: OneHot) = discard

proc withFunctions*(places, w: Array): Array {.raises: ArrayError.} =
  ## The first product below with narry's functions alone: `take` and a sum, category by category.
  result = take(w, places[_, 0], axis = 0)
  for c in 1 ..< shape(places)[1]: result += take(w, places[_, c], axis = 0)

when not defined(nimony): {.push boundChecks: off, overflowChecks: off, rangeChecks: off.}
proc `∙`*(s: OneHot; w: Array): Array {.raises: ArrayError.} =
  ## A row of the answer is the sum of the rows of `w` it points at.
  let k = shape(w)[1]
  let v = values(w).f
  var o = newSeq[float](s.rows * k)
  for i in 0 ..< s.rows:
    for c in 0 ..< k:
      var sum = 0.0
      for n in i * s.categories ..< (i + 1) * s.categories: sum += v[int(s.places[n]) * k + c]
      o[i * k + c] = sum
  reshape(asarray(o), [s.rows, k])

proc `∙`*(w: Array; s: OneHot): Array {.raises: ArrayError.} =
  ## Every number of `w` is added where its row points. The standard has no function that adds at positions.
  let k = shape(w)[0]
  let v = values(w).f
  var o = newSeq[float](k * s.cols)
  for r in 0 ..< k:
    for i in 0 ..< s.rows:
      for n in i * s.categories ..< (i + 1) * s.categories: o[r * s.cols + int(s.places[n])] += v[r * s.rows + i]
  reshape(asarray(o), [k, s.cols])
when not defined(nimony): {.pop.}
