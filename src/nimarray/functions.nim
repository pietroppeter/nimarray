## The functions of the standard, written once, for every backend: none of them names a
## backend (decision 0015). Each promotes its arguments (decision 0012) and asks the array's
## backend for one operation. None changes its arguments (decision 0014).
##
## These are the elementwise functions the referee has cases for. They do not broadcast yet:
## two arrays must have the same shape.
import dtypes, values, ops, backend
import compat/failing
include compat/canfail

# ---- By operation

proc apply*(op: BinaryOp; x1, x2: Array): Array {.canFail.} =
  ## The function that `op` names. For two arrays: they are promoted to one dtype, then their
  ## backend computes; `add(x1, x2)` is `apply(bAdd, x1, x2)`. For one array: `sqrt(x)` is
  ## `apply(uSqrt, x)`.
  ##
  ## ```nim
  ## echo apply(bAdd, asarray(@[1, 2], dtInt8), asarray(@[0.5, 0.5]))
  ## echo apply(uNegative, asarray(@[1, 2]))
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## [-1, -2]
  ## ```
  let t = resultType(dtype(x1), dtype(x2))
  result = binary(op, astype(x1, t), astype(x2, t))

proc apply*(op: UnaryOp; x: Array): Array {.canFail.} =
  result = unary(op, x)

# ---- Arithmetic

proc add*(x1, x2: Array): Array {.canFail.} =
  ## The sum of each pair of elements. Integers wrap around, as NumPy's do.
  ##
  ## ```nim
  ## echo add(asarray(@[1.0, 2.0]), asarray(@[0.5, 0.5]))
  ## echo add(asarray(@[127], dtInt8), asarray(@[1], dtInt8))
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## [-128]
  ## ```
  result = apply(bAdd, x1, x2)

proc subtract*(x1, x2: Array): Array {.canFail.} =
  ## The difference of each pair of elements.
  ##
  ## ```nim
  ## echo subtract(asarray(@[1.0, 2.0]), asarray(@[0.5, 0.5]))
  ## ```
  ## ```text
  ## [0.5, 1.5]
  ## ```
  result = apply(bSubtract, x1, x2)

proc multiply*(x1, x2: Array): Array {.canFail.} =
  ## The product of each pair of elements.
  ##
  ## ```nim
  ## echo multiply(asarray(@[1.0, 2.0]), asarray(@[3, 4]))
  ## ```
  ## ```text
  ## [3.0, 8.0]
  ## ```
  result = apply(bMultiply, x1, x2)

proc divide*(x1, x2: Array): Array {.canFail.} =
  ## The quotient of each pair of elements. For floats, as the standard says; NumPy also divides
  ## integers, into a `float64`: that is not here yet.
  ##
  ## ```nim
  ## echo divide(asarray(@[1.0, 2.0]), asarray(@[4.0, 0.0]))
  ## ```
  ## ```text
  ## [0.25, inf]
  ## ```
  result = apply(bDivide, x1, x2)

proc floorDivide*(x1, x2: Array): Array {.canFail.} =
  ## The quotient of each pair of integers, rounded down (not towards zero). Dividing by zero
  ## gives 0, as in NumPy. The standard's `floor_divide`; floats are not here yet.
  ##
  ## ```nim
  ## echo floorDivide(asarray(@[7, -7, 7]), asarray(@[2, 2, 0]))
  ## ```
  ## ```text
  ## [3, -4, 0]
  ## ```
  result = apply(bFloorDivide, x1, x2)

proc remainder*(x1, x2: Array): Array {.canFail.} =
  ## The remainder of each division of integers, with the sign of the divisor, as Python's `%`.
  ## Floats are not here yet.
  ##
  ## ```nim
  ## echo remainder(asarray(@[7, -7]), asarray(@[3, 3]))
  ## ```
  ## ```text
  ## [1, 2]
  ## ```
  result = apply(bRemainder, x1, x2)

proc negative*(x: Array): Array {.canFail.} =
  ## Each element with its sign changed.
  ##
  ## ```nim
  ## echo negative(asarray(@[1.5, -2.0]))
  ## ```
  ## ```text
  ## [-1.5, 2.0]
  ## ```
  result = apply(uNegative, x)

proc abs*(x: Array): Array {.canFail.} =
  ## The absolute value of each element.
  ##
  ## ```nim
  ## echo abs(asarray(@[1.5, -2.0]))
  ## ```
  ## ```text
  ## [1.5, 2.0]
  ## ```
  result = apply(uAbs, x)

proc `+`*(x1, x2: Array): Array {.canFail.} =
  ## `add`, as an operator.
  ##
  ## ```nim
  ## echo asarray(@[1.0, 2.0]) + asarray(@[1, 1])
  ## ```
  ## ```text
  ## [2.0, 3.0]
  ## ```
  result = add(x1, x2)

proc `-`*(x1, x2: Array): Array {.canFail.} =
  ## `subtract`, as an operator; with one array, `negative`.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a - a
  ## echo -a
  ## ```
  ## ```text
  ## [0.0, 0.0]
  ## [-1.0, -2.0]
  ## ```
  result = subtract(x1, x2)

proc `-`*(x: Array): Array {.canFail.} =
  result = negative(x)

proc `*`*(x1, x2: Array): Array {.canFail.} =
  ## `multiply`, as an operator: element by element, not a matrix product.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a * a
  ## ```
  ## ```text
  ## [1.0, 4.0]
  ## ```
  result = multiply(x1, x2)

proc `/`*(x1, x2: Array): Array {.canFail.} =
  ## `divide`, as an operator.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a / (a + a)
  ## ```
  ## ```text
  ## [0.5, 0.5]
  ## ```
  result = divide(x1, x2)

# ---- Maths

proc sqrt*(x: Array): Array {.canFail.} =
  ## The square root of each element. For floats.
  ##
  ## ```nim
  ## echo sqrt(asarray(@[4.0, 9.0]))
  ## ```
  ## ```text
  ## [2.0, 3.0]
  ## ```
  result = apply(uSqrt, x)

proc exp*(x: Array): Array {.canFail.} =
  ## e to the power of each element. For floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo exp(asarray(@[0.0]))
  ## ```
  ## ```text
  ## [1.0]
  ## ```
  result = apply(uExp, x)

proc log*(x: Array): Array {.canFail.} =
  ## The natural logarithm of each element. For floats. Within 2 units in the last place of
  ## NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo log(asarray(@[1.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uLog, x)

proc sin*(x: Array): Array {.canFail.} =
  ## The sine of each element, in radians. For floats. Within 2 units in the last place of
  ## NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo sin(asarray(@[0.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uSin, x)

proc cos*(x: Array): Array {.canFail.} =
  ## The cosine of each element, in radians. For floats. Within 2 units in the last place of
  ## NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo cos(asarray(@[0.0]))
  ## ```
  ## ```text
  ## [1.0]
  ## ```
  result = apply(uCos, x)

proc floor*(x: Array): Array {.canFail.} =
  ## Each element rounded down. For floats; integers are not here yet.
  ##
  ## ```nim
  ## echo floor(asarray(@[1.5, -1.5]))
  ## ```
  ## ```text
  ## [1.0, -2.0]
  ## ```
  result = apply(uFloor, x)

proc ceil*(x: Array): Array {.canFail.} =
  ## Each element rounded up. For floats; integers are not here yet.
  ##
  ## ```nim
  ## echo ceil(asarray(@[1.5, -1.5]))
  ## ```
  ## ```text
  ## [2.0, -1.0]
  ## ```
  result = apply(uCeil, x)

proc trunc*(x: Array): Array {.canFail.} =
  ## Each element rounded towards zero. For floats; integers are not here yet.
  ##
  ## ```nim
  ## echo trunc(asarray(@[1.5, -1.5]))
  ## ```
  ## ```text
  ## [1.0, -1.0]
  ## ```
  result = apply(uTrunc, x)

# ---- Comparisons and logic

proc equal*(x1, x2: Array): Array {.canFail.} =
  ## Whether each pair of elements is equal: an array of bools.
  ##
  ## ```nim
  ## echo equal(asarray(@[1, 2]), asarray(@[1.0, 3.0]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bEqual, x1, x2)

proc less*(x1, x2: Array): Array {.canFail.} =
  ## Whether each element of the first is less than that of the second: an array of bools.
  ##
  ## ```nim
  ## echo less(asarray(@[1, 2]), asarray(@[2, 2]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bLess, x1, x2)

proc logicalAnd*(x1, x2: Array): Array {.canFail.} =
  ## Whether both elements of each pair are true. For bools. The standard's `logical_and`.
  ##
  ## ```nim
  ## echo logicalAnd(asarray(@[true, true]), asarray(@[true, false]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bLogicalAnd, x1, x2)

proc logicalOr*(x1, x2: Array): Array {.canFail.} =
  ## Whether one element of each pair is true. For bools. The standard's `logical_or`.
  ##
  ## ```nim
  ## echo logicalOr(asarray(@[false, true]), asarray(@[false, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(bLogicalOr, x1, x2)

proc logicalXor*(x1, x2: Array): Array {.canFail.} =
  ## Whether exactly one element of each pair is true. For bools. The standard's `logical_xor`.
  ##
  ## ```nim
  ## echo logicalXor(asarray(@[true, true]), asarray(@[true, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(bLogicalXor, x1, x2)

proc logicalNot*(x: Array): Array {.canFail.} =
  ## Each bool turned around. The standard's `logical_not`.
  ##
  ## ```nim
  ## echo logicalNot(asarray(@[true, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(uLogicalNot, x)

# ---- Creation

proc asarray*(x: seq[float]; dtype: DType = dtFloat64; backend: Backend = defaultBackend): Array {.canFail.} =
  ## A one-dimensional array from a seq: of floats (`float64` unless a dtype is given), of
  ## integers (`int64`) or of bools. The standard's `asarray`.
  ##
  ## ```nim
  ## echo asarray(@[1.0, 2.5])
  ## echo asarray(@[1, 2, 3], dtUint8)
  ## echo backend(asarray(@[true, false], bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.5]
  ## [1, 2, 3]
  ## bkTape
  ## ```
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[int]; dtype: DType = dtInt64; backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[bool]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(valuesOf(x), backend)
