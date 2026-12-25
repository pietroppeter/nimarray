## Values: an array's numbers outside any backend, as plainly as they can be written. A dtype,
## a shape, and the elements in a flat seq in row-major order. It is how numbers enter a
## backend (`load`) and leave it (`values`), so every backend can be filled and read the same
## way: by a test, by the referee, by a page.
##
## The elements are held wide, as the referee's files hold them: `f` has those of a float dtype
## (a float32 as the float64 of the same value, which is exact); `i` those of a signed integer
## and of a bool (0 or 1); `u` those of an unsigned integer. A complex number is two floats that
## follow each other in `f`, the real part and the imaginary part.
import dtypes
import complexnumbers
import compat/[failing, floattext]
include compat/canfail

type
  Values* = object
    ## The numbers of an array, outside any backend: a dtype, a shape, and the elements in
    ## row-major order, in `f`, `i` or `u` by the family of the dtype (a complex one: two floats each).
    dtype*: DType
    shape*: seq[int]
    f*: seq[float]
    i*: seq[int64]
    u*: seq[uint64]

proc size*(shape: seq[int]): int =
  ## How many elements a shape holds. A shape with no axis holds one.
  ##
  ## ```nim
  ## echo size(@[2, 3]), " ", size(@[])
  ## ```
  ## ```text
  ## 6 1
  ## ```
  result = 1
  for n in shape: result = result * n

proc len*(v: Values): int =
  ## How many elements the values have.
  ##
  ## ```nim
  ## echo len(valuesOf(@[1.0, 2.0, 3.0]))
  ## ```
  ## ```text
  ## 3
  ## ```
  result = size(v.shape)

proc emptyValues*(dtype: DType; shape: seq[int]): Values =
  ## Values of a dtype and a shape, with no element yet: who calls adds them.
  ##
  ## ```nim
  ## var v = emptyValues(dtInt8, @[2])
  ## v.i.add 5
  ## v.i.add 7
  ## echo v
  ## ```
  ## ```text
  ## [5, 7]
  ## ```
  result = Values(dtype: dtype, shape: shape, f: @[], i: @[], u: @[])

proc sameShape*(a, b: seq[int]): bool =
  ## Whether two shapes are the same.
  ##
  ## ```nim
  ## echo sameShape(@[2, 3], @[2, 3]), " ", sameShape(@[2, 3], @[3, 2])
  ## ```
  ## ```text
  ## true false
  ## ```
  result = a.len == b.len
  if result:
    var k = 0
    while k < a.len:
      if a[k] != b[k]: result = false
      k = k + 1

proc shapeText*(shape: seq[int]): string =
  ## A shape as text, for messages.
  ##
  ## ```nim
  ## echo shapeText(@[2, 3])
  ## ```
  ## ```text
  ## (2, 3)
  ## ```
  result = "("
  var k = 0
  while k < shape.len:
    if k > 0: result.add ", "
    result.add $shape[k]
    k = k + 1
  result.add ")"

proc flatIndex*(shape, index: seq[int]): int {.canFail.} =
  ## Where the element at `index` is in the flat seq. Fails when the index does not fit the
  ## shape.
  ##
  ## ```nim
  ## echo flatIndex(@[2, 3], @[1, 2])
  ## ```
  ## ```text
  ## 5
  ## ```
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
  ## The values of a one-dimensional array, from a seq of floats, of integers,
  ## of bools or of complex numbers.
  ## (A float32 is not rounded here: a backend does it.)
  ##
  ## ```nim
  ## echo valuesOf(@[1.5, 2.5])
  ## echo valuesOf(@[1, 2, 3], dtUint8).dtype
  ## echo valuesOf(@[true, false])
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## dtUint8
  ## [true, false]
  ## ```
  result = emptyValues(dtype, @[x.len])
  if isComplex(dtype):
    for v in x:
      result.f.add v
      result.f.add 0.0
  else: result.f = x

proc valuesOf*(x: seq[Complex[float]]; dtype: DType = dtComplex128): Values =
  result = emptyValues(dtype, @[x.len])
  for v in x:
    result.f.add v.re
    result.f.add v.im

proc valuesOf*(x: seq[int]; dtype: DType = dtInt64): Values =
  result = emptyValues(dtype, @[x.len])
  for v in x:
    if kind(dtype) == dkUnsigned: result.u.add uint64(v)
    elif isComplex(dtype):
      result.f.add float(v)
      result.f.add 0.0
    else: result.i.add int64(v)

proc valuesOf*(x: seq[bool]): Values =
  result = emptyValues(dtBool, @[x.len])
  for v in x: result.i.add (if v: 1'i64 else: 0'i64)

proc elementAt*(v: Values; k: int): Values =
  ## The element at the flat position `k`, as values of a shape with no axis.
  ##
  ## ```nim
  ## echo elementAt(valuesOf(@[1.5, 2.5]), 1)
  ## ```
  ## ```text
  ## 2.5
  ## ```
  result = emptyValues(v.dtype, @[])
  case kind(v.dtype)
  of dkFloat: result.f.add v.f[k]
  of dkBool, dkSigned: result.i.add v.i[k]
  of dkUnsigned: result.u.add v.u[k]
  of dkComplex:
    result.f.add v.f[2 * k]
    result.f.add v.f[2 * k + 1]

proc setElementAt*(v: var Values; k: int; x: Values) {.canFail.} =
  ## Writes the one element of `x` at the flat position `k`.
  ##
  ## ```nim
  ## var v = valuesOf(@[1.5, 2.5])
  ## setElementAt(v, 0, elementAt(v, 1))
  ## echo v
  ## ```
  ## ```text
  ## [2.5, 2.5]
  ## ```
  if x.dtype != v.dtype:
    fail("an element of " & name(x.dtype) & " into an array of " & name(v.dtype))
  if len(x) != 1: fail("one element is written at a time")
  case kind(v.dtype)
  of dkFloat: v.f[k] = x.f[0]
  of dkBool, dkSigned: v.i[k] = x.i[0]
  of dkUnsigned: v.u[k] = x.u[0]
  of dkComplex:
    v.f[2 * k] = x.f[0]
    v.f[2 * k + 1] = x.f[1]

proc elementText(v: Values; k: int): string =
  case kind(v.dtype)
  of dkFloat: result = floatText(v.f[k])
  of dkBool: result = (if v.i[k] != 0'i64: "true" else: "false")
  of dkSigned: result = $v.i[k]
  of dkUnsigned: result = $v.u[k]
  of dkComplex: result = $complex(v.f[2 * k], v.f[2 * k + 1])

proc nestedText(v: Values; axis: int; start: var int): string =
  if axis == v.shape.len:
    result = elementText(v, start)
    start = start + 1
  else:
    result = "["
    var k = 0
    while k < v.shape[axis]:
      if k > 0: result.add ", "
      result.add nestedText(v, axis + 1, start)
      k = k + 1
    result.add "]"

proc `$`*(v: Values): string =
  ## The values as text: nested brackets, one level per axis. A float is
  ## written the same way on every target (`compat/floattext`).
  ##
  ## ```nim
  ## var v = valuesOf(@[1, 2, 3, 4, 5, 6])
  ## v.shape = @[2, 3]
  ## echo v
  ## ```
  ## ```text
  ## [[1, 2, 3], [4, 5, 6]]
  ## ```
  var start = 0
  result = nestedText(v, 0, start)
