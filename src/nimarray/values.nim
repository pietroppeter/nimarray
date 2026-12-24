## Values: an array's numbers outside any backend, as plainly as they can be written. A dtype,
## a shape, and the elements in a flat seq in row-major order. It is how numbers enter a
## backend (`load`) and leave it (`values`), so every backend can be filled and read the same
## way: by a test, by the referee, by a page.
##
## The elements are held wide, as the referee's files hold them: `f` has those of a float dtype
## (a float32 as the float64 of the same value, which is exact); `i` those of a signed integer
## and of a bool (0 or 1); `u` those of an unsigned integer. Complex dtypes have no values yet.
import dtypes
import compat/failing

type
  Values* = object
    dtype*: DType
    shape*: seq[int]
    f*: seq[float]
    i*: seq[int64]
    u*: seq[uint64]

proc size*(shape: seq[int]): int =
  ## How many elements a shape holds. A shape with no axis holds one.
  result = 1
  for n in shape: result = result * n

proc len*(v: Values): int = size(v.shape)

proc emptyValues*(dtype: DType; shape: seq[int]): Values =
  result = Values(dtype: dtype, shape: shape, f: @[], i: @[], u: @[])

proc sameShape*(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    var k = 0
    while k < a.len:
      if a[k] != b[k]: result = false
      k = k + 1

proc shapeText*(shape: seq[int]): string =
  result = "("
  var k = 0
  while k < shape.len:
    if k > 0: result.add ", "
    result.add $shape[k]
    k = k + 1
  result.add ")"

proc flatIndex*(shape, index: seq[int]): int =
  ## Where the element at `index` is in the flat seq. Fails when the index does not fit the
  ## shape.
  if index.len != shape.len:
    fail("an index of " & $index.len & " numbers into a shape of " & $shape.len & " axes")
  result = 0
  var k = 0
  while k < shape.len:
    if index[k] < 0 or index[k] >= shape[k]:
      fail("index " & $index[k] & " is out of range on an axis of length " & $shape[k])
    result = result * shape[k] + index[k]
    k = k + 1

proc valuesOf*(x: seq[float]; dtype: DType = dtFloat64): Values =
  ## A one-dimensional array of floats. (float32 values are not rounded here: a backend does.)
  result = emptyValues(dtype, @[x.len])
  result.f = x

proc valuesOf*(x: seq[int]; dtype: DType = dtInt64): Values =
  result = emptyValues(dtype, @[x.len])
  for v in x:
    if kind(dtype) == dkUnsigned: result.u.add uint64(v)
    else: result.i.add int64(v)

proc valuesOf*(x: seq[bool]): Values =
  result = emptyValues(dtBool, @[x.len])
  for v in x: result.i.add (if v: 1'i64 else: 0'i64)

proc elementAt*(v: Values; k: int): Values =
  ## The element at the flat position `k`, as values of a shape with no axis.
  result = emptyValues(v.dtype, @[])
  case kind(v.dtype)
  of dkFloat: result.f.add v.f[k]
  of dkBool, dkSigned: result.i.add v.i[k]
  of dkUnsigned: result.u.add v.u[k]
  of dkComplex: fail("complex values are not here yet")

proc setElementAt*(v: var Values; k: int; x: Values) =
  ## Writes the one element of `x` at the flat position `k`.
  if x.dtype != v.dtype:
    fail("an element of " & name(x.dtype) & " into an array of " & name(v.dtype))
  if len(x) != 1: fail("one element is written at a time")
  case kind(v.dtype)
  of dkFloat: v.f[k] = x.f[0]
  of dkBool, dkSigned: v.i[k] = x.i[0]
  of dkUnsigned: v.u[k] = x.u[0]
  of dkComplex: fail("complex values are not here yet")
