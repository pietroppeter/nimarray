## The toy backend: the smallest backend that computes. Its array is `Values` and nothing
## else, and its loops are the kernels. It is the stand-in for the reference CPU backend until
## the step *The reference CPU backend* replaces it (strides, views, broadcasting, typed
## buffers).
import ../dtypes, ../values, ../ops, ../kernels

type
  ToyArray* = object
    data: Values

proc dtype*(a: ToyArray): DType = a.data.dtype
proc shape*(a: ToyArray): seq[int] = a.data.shape
proc load*(a: var ToyArray; v: Values) =
  # the values are stored as their dtype holds them: a float32 is rounded on the way in
  a.data = castValues(v, v.dtype)
  if v.dtype == dtFloat32: a.data = castValues(castValues(v, dtFloat64), dtFloat32)
proc values*(a: ToyArray): Values = a.data

proc unary*(op: UnaryOp; a: ToyArray): ToyArray =
  result = ToyArray(data: unaryValues(op, a.data))
proc binary*(op: BinaryOp; a, b: ToyArray): ToyArray =
  result = ToyArray(data: binaryValues(op, a.data, b.data))
proc astype*(a: ToyArray; to: DType): ToyArray =
  result = ToyArray(data: castValues(a.data, to))

proc item*(a: ToyArray; index: seq[int]): Values =
  result = elementAt(a.data, flatIndex(a.data.shape, index))
proc setItem*(a: var ToyArray; index: seq[int]; v: Values) =
  setElementAt(a.data, flatIndex(a.data.shape, index), v)
