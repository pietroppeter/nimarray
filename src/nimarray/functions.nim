## The functions of the standard, written once, for every backend: none of them names a
## backend (decision 0015). Each promotes its arguments (decision 0012) and asks the array's
## backend for one operation.
##
## These are the elementwise functions the referee has cases for. They do not broadcast yet:
## two arrays must have the same shape.
import dtypes, values, ops, backend

# ---- By operation

proc apply*(op: BinaryOp; x1, x2: Array): Array =
  ## The function of two arrays that `op` names: the arrays are promoted to one dtype, then
  ## their backend computes. `add(x1, x2)` is `apply(bAdd, x1, x2)`.
  let t = resultType(dtype(x1), dtype(x2))
  result = binary(op, astype(x1, t), astype(x2, t))

proc apply*(op: UnaryOp; x: Array): Array =
  ## The function of one array that `op` names.
  result = unary(op, x)

# ---- Arithmetic

proc add*(x1, x2: Array): Array = apply(bAdd, x1, x2)
proc subtract*(x1, x2: Array): Array = apply(bSubtract, x1, x2)
proc multiply*(x1, x2: Array): Array = apply(bMultiply, x1, x2)
proc divide*(x1, x2: Array): Array = apply(bDivide, x1, x2)
proc floorDivide*(x1, x2: Array): Array = apply(bFloorDivide, x1, x2)
proc remainder*(x1, x2: Array): Array = apply(bRemainder, x1, x2)
proc negative*(x: Array): Array = apply(uNegative, x)
proc abs*(x: Array): Array = apply(uAbs, x)

proc `+`*(x1, x2: Array): Array = add(x1, x2)
proc `-`*(x1, x2: Array): Array = subtract(x1, x2)
proc `*`*(x1, x2: Array): Array = multiply(x1, x2)
proc `/`*(x1, x2: Array): Array = divide(x1, x2)
proc `-`*(x: Array): Array = negative(x)

# ---- Maths

proc sqrt*(x: Array): Array = apply(uSqrt, x)
proc exp*(x: Array): Array = apply(uExp, x)
proc log*(x: Array): Array = apply(uLog, x)
proc sin*(x: Array): Array = apply(uSin, x)
proc cos*(x: Array): Array = apply(uCos, x)
proc floor*(x: Array): Array = apply(uFloor, x)
proc ceil*(x: Array): Array = apply(uCeil, x)
proc trunc*(x: Array): Array = apply(uTrunc, x)

# ---- Comparisons and logic

proc equal*(x1, x2: Array): Array = apply(bEqual, x1, x2)
proc less*(x1, x2: Array): Array = apply(bLess, x1, x2)
proc logicalAnd*(x1, x2: Array): Array = apply(bLogicalAnd, x1, x2)
proc logicalOr*(x1, x2: Array): Array = apply(bLogicalOr, x1, x2)
proc logicalXor*(x1, x2: Array): Array = apply(bLogicalXor, x1, x2)
proc logicalNot*(x: Array): Array = apply(uLogicalNot, x)

# ---- Creation

proc asarray*(x: seq[float]; dtype: DType = dtFloat64; backend: Backend = defaultBackend): Array =
  ## A one-dimensional array of floats.
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[int]; dtype: DType = dtInt64; backend: Backend = defaultBackend): Array =
  ## A one-dimensional array of integers.
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[bool]; backend: Backend = defaultBackend): Array =
  ## A one-dimensional array of booleans.
  result = asarray(valuesOf(x), backend)
