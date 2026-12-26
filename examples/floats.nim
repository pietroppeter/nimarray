## The dtype a program computes in, taken from what it is given: `float32` stays `float32`, and whole numbers become the floats of
## the backend they are on, `float64` where it has them (decision 0115).
import narry

proc floatOf*(d: DType; b: Backend): DType {.raises: ArrayError.} =
  ## The dtype itself when it is a real float, or else the float the backend gives to what names no dtype.
  if isdtype(d, "real floating"): d else: arrayNamespaceInfo().defaultDtypes(b).realFloating

proc floatOf*(x: Array): DType {.raises: ArrayError.} =
  ## The float to compute in with the numbers of `x`.
  floatOf(dtype(x), backend(x))
