## The toy backend: the smallest backend that computes. Its array is `Values` and nothing
## else, and its loops are the kernels. It is the stand-in for the reference CPU backend until
## the step *The reference CPU backend* replaces it (strides, views, broadcasting, typed
## buffers). Internal: a program reaches it through `Array`, with `bkToy`, and the examples
## here do the same.
import ../dtypes, ../values, ../ops, ../kernels
import ../compat/failing
include ../compat/canfail

type
  ToyArray* = object
    ## The toy backend's array: the values, as they are.
    data: Values

proc dtype*(a: ToyArray): DType =
  ## The dtype of the array.
  ##
  ## ```nim
  ## echo dtype(asarray(@[1, 2], dtInt16, bkToy))
  ## ```
  ## ```text
  ## dtInt16
  ## ```
  result = a.data.dtype

proc shape*(a: ToyArray): seq[int] =
  ## The shape of the array.
  ##
  ## ```nim
  ## echo shape(asarray(@[1.0, 2.0, 3.0], dtFloat64, bkToy))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  result = a.data.shape

proc load*(a: var ToyArray; v: Values) {.canFail.} =
  ## Fills the array with values. A float32 is rounded on the way in.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[0.1], dtFloat32), bkToy)
  ## ```
  ## ```text
  ## [0.10000000149011612]
  ## ```
  if v.dtype == dtFloat32: a.data = castValues(castValues(v, dtFloat64), dtFloat32)
  else: a.data = v

proc values*(a: ToyArray): Values =
  ## The numbers of the array.
  ##
  ## ```nim
  ## echo values(asarray(@[true, false], bkToy))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = a.data

proc unary*(op: UnaryOp; a: ToyArray): ToyArray {.canFail.} =
  ## `op` on every element, computed at once.
  ##
  ## ```nim
  ## echo unary(uSqrt, asarray(@[4.0, 9.0], dtFloat64, bkToy))
  ## ```
  ## ```text
  ## [2.0, 3.0]
  ## ```
  result = ToyArray(data: unaryValues(op, a.data))

proc binary*(op: BinaryOp; a, b: ToyArray): ToyArray {.canFail.} =
  ## `op` on every pair of elements, computed at once.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2], dtInt64, bkToy)
  ## echo binary(bMultiply, a, a)
  ## ```
  ## ```text
  ## [1, 4]
  ## ```
  result = ToyArray(data: binaryValues(op, a.data, b.data))

proc astype*(a: ToyArray; to: DType): ToyArray {.canFail.} =
  ## The array converted to another dtype.
  ##
  ## ```nim
  ## echo astype(asarray(@[1, 2], dtInt8, bkToy), dtFloat64)
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## ```
  result = ToyArray(data: castValues(a.data, to))

proc item*(a: ToyArray; index: seq[int]): Values {.canFail.} =
  ## One element.
  ##
  ## ```nim
  ## echo item(asarray(@[5, 6, 7], dtInt64, bkToy), @[2])
  ## ```
  ## ```text
  ## 7
  ## ```
  result = elementAt(a.data, flatIndex(a.data.shape, index))

proc setItem*(a: var ToyArray; index: seq[int]; v: Values) {.canFail.} =
  ## Writes one element, in place.
  ##
  ## ```nim
  ## var a = asarray(@[5, 6, 7], dtInt64, bkToy)
  ## setItem(a, @[0], item(a, @[2]))
  ## echo a
  ## ```
  ## ```text
  ## [7, 6, 7]
  ## ```
  setElementAt(a.data, flatIndex(a.data.shape, index), v)
