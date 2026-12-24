## A toy of names for axes, for the post Labels and chunks: a small array of floats that knows
## what each axis is called, and uses the names to pick, to reduce and to do arithmetic.
## It is not xarray's code and not part of nimarray: only the idea, small enough to read.
import std/[sequtils, math]

type Named* = object
  dims*: seq[string]   ## a name for each axis
  shape*: seq[int]     ## the length of each axis
  data*: seq[float]    ## the numbers, row by row

func named*(dims: openArray[string]; shape: openArray[int]; data: openArray[float]): Named =
  doAssert dims.len == shape.len and data.len == shape.prod
  Named(dims: @dims, shape: @shape, data: @data)

func axis*(a: Named; dim: string): int =
  ## The number of the axis with this name: the one place where a name becomes a position.
  result = a.dims.find(dim)
  doAssert result >= 0, "no axis is called " & dim & ": the axes are " & $a.dims

func position(flat: int; shape: seq[int]): seq[int] =
  ## Where the value number `flat` is, as one position along each axis.
  result = newSeq[int](shape.len)
  var rest = flat
  for i in countdown(shape.high, 0):
    result[i] = rest mod shape[i]
    rest = rest div shape[i]

func flat(position, shape: seq[int]): int =
  for i in 0 ..< shape.len: result = result * shape[i] + position[i]

func take*(a: Named; dim: string; positions: openArray[int]): Named =
  ## The array with only those positions along the axis called `dim`, in that order.
  let k = a.axis(dim)
  result = Named(dims: a.dims, shape: a.shape)
  result.shape[k] = positions.len
  result.data = newSeq[float](result.shape.prod)
  for i in 0 ..< result.data.len:
    var p = position(i, result.shape)
    p[k] = positions[p[k]]
    result.data[i] = a.data[flat(p, a.shape)]

func pick*(a: Named; dim: string; at: int): Named =
  ## One position along the axis called `dim`. That axis is gone from the answer.
  let k = a.axis(dim)
  let one = a.take(dim, [at])
  result = Named(dims: one.dims, shape: one.shape, data: one.data)
  result.dims.delete k
  result.shape.delete k

func mean*(a: Named; dim: string): Named =
  ## The mean along the axis called `dim`, wherever that axis is.
  let k = a.axis(dim)
  result = a.pick(dim, 0)
  for at in 1 ..< a.shape[k]:
    let slice = a.pick(dim, at)
    for i in 0 ..< result.data.len: result.data[i] += slice.data[i]
  for v in result.data.mitems: v = v / a.shape[k].float

func `-`*(a, b: Named): Named =
  ## Subtraction that pairs the axes by name. An axis that only one side has is repeated
  ## along the other; two axes with the same name must have the same length.
  result = Named(dims: a.dims, shape: a.shape)
  for i, dim in b.dims:
    if dim in a.dims:
      doAssert a.shape[a.axis(dim)] == b.shape[i], dim & " has two lengths"
    else:
      result.dims.add dim
      result.shape.add b.shape[i]
  result.data = newSeq[float](result.shape.prod)
  for i in 0 ..< result.data.len:
    let p = position(i, result.shape)
    let pa = a.dims.mapIt(p[result.axis(it)])
    let pb = b.dims.mapIt(p[result.axis(it)])
    result.data[i] = a.data[flat(pa, a.shape)] - b.data[flat(pb, b.shape)]

func minusByPosition*(a, b: Named): Named =
  ## What an array without names does (NumPy's rule, and the standard's): the axes are paired
  ## from the last one backwards, by position. The names are ignored.
  doAssert b.shape.len <= a.shape.len
  let skip = a.shape.len - b.shape.len
  for i in 0 ..< b.shape.len: doAssert b.shape[i] == a.shape[skip + i], "the shapes do not fit"
  result = Named(dims: a.dims, shape: a.shape, data: a.data)
  for i in 0 ..< result.data.len:
    let p = position(i, a.shape)
    result.data[i] -= b.data[flat(p[skip .. ^1], b.shape)]

func rows*(a: Named): string =
  ## The numbers, a line for each position along the first axis.
  if a.shape.len < 2: return $a.data
  let width = a.data.len div a.shape[0]
  for r in 0 ..< a.shape[0]:
    if r > 0: result.add "\n"
    result.add $a.data[r * width ..< (r + 1) * width]
