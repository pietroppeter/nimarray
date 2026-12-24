## The functions of the standard, written once, for every backend: none of them names a
## backend (decision 0015). Each promotes its arguments (decision 0012) and asks the array's
## backend for one operation. None changes its arguments (decision 0014).
##
## These are the functions the referee has cases for: the elementwise ones, whose arguments
## broadcast, and the ones that read an array another way (the views are in `backend.nim`,
## because each is one request to the backend: `reshape`, `permuteDims`, `slice`,
## `broadcastTo`).
import dtypes, values, scalars, shapes, ops, backend
import compat/failing
include compat/canfail

# ---- By operation

proc apply*(op: BinaryOp; x1, x2: Array): Array {.canFail.} =
  ## The function that `op` names. For two arrays: they are promoted to one dtype, then their
  ## backend computes, on shapes that broadcast; `add(x1, x2)` is `apply(bAdd, x1, x2)`. For one array: `sqrt(x)` is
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
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2: result = binary(op, x1, x2)
  else:
    let t = resultType(d1, d2)
    result = binary(op, astype(x1, t, copy = false), astype(x2, t, copy = false))

proc apply*(op: UnaryOp; x: Array): Array {.canFail.} =
  result = unary(op, x)

# ---- Arithmetic

proc add*(x1, x2: Array): Array {.canFail.} =
  ## The sum of each pair of elements. Integers wrap around, as NumPy's do. Two shapes that
  ## differ broadcast, as in every function of two arrays: a column and a row make a table.
  ##
  ## ```nim
  ## echo add(asarray(@[1.0, 2.0]), asarray(@[0.5, 0.5]))
  ## echo add(asarray(@[127], dtInt8), asarray(@[1], dtInt8))
  ## echo add(reshape(asarray(@[10, 20]), @[2, 1]), asarray(@[1, 2, 3]))
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## [-128]
  ## [[11, 12, 13], [21, 22, 23]]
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
  ## An array from a seq, or a table from a seq of seqs, in one call: of floats (`float64`
  ## unless a dtype is given), of integers (`int64`) or of bools. The standard's `asarray`.
  ## The numbers are copied in. Rows of different lengths fail: an array is a rectangle.
  ##
  ## ```nim
  ## echo asarray(@[1.0, 2.5])
  ## echo asarray(@[1, 2, 3], dtUint8)
  ## echo asarray(@[@[1, 2, 3], @[4, 5, 6]])
  ## echo fails(asarray(@[@[1, 2, 3], @[4, 5]]))
  ## echo backend(asarray(@[true, false], bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.5]
  ## [1, 2, 3]
  ## [[1, 2, 3], [4, 5, 6]]
  ## true
  ## bkTape
  ## ```
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[int]; dtype: DType = dtInt64; backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(valuesOf(x, dtype), backend)

proc asarray*(x: seq[bool]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = asarray(valuesOf(x), backend)

proc rowsLength(count, first, this: int) {.canFail.} =
  if this != first:
    fail("row " & $count & " has " & $this & " items and the first row has " & $first &
         ": an array is a rectangle")

proc asarray*(x: seq[seq[float]]; dtype: DType = dtFloat64; backend: Backend = defaultBackend): Array {.canFail.} =
  var flat: seq[float] = @[]
  let width = (if x.len > 0: x[0].len else: 0)
  var r = 0
  while r < x.len:
    rowsLength(r, width, x[r].len)
    for v in x[r]: flat.add v
    r = r + 1
  var v = valuesOf(flat, dtype)
  v.shape = @[x.len, width]
  result = asarray(v, backend)

proc asarray*(x: seq[seq[int]]; dtype: DType = dtInt64; backend: Backend = defaultBackend): Array {.canFail.} =
  var flat: seq[int] = @[]
  let width = (if x.len > 0: x[0].len else: 0)
  var r = 0
  while r < x.len:
    rowsLength(r, width, x[r].len)
    for v in x[r]: flat.add v
    r = r + 1
  var v = valuesOf(flat, dtype)
  v.shape = @[x.len, width]
  result = asarray(v, backend)

proc asarray*(x: seq[seq[bool]]; backend: Backend = defaultBackend): Array {.canFail.} =
  var flat: seq[bool] = @[]
  let width = (if x.len > 0: x[0].len else: 0)
  var r = 0
  while r < x.len:
    rowsLength(r, width, x[r].len)
    for v in x[r]: flat.add v
    r = r + 1
  var v = valuesOf(flat)
  v.shape = @[x.len, width]
  result = asarray(v, backend)

# ---- Back to Nim

proc toFloats*(x: Array): seq[float] {.canFail.} =
  ## The numbers of the array as a seq of Nim floats, in reading order, whatever its dtype
  ## and shape. Going back to a seq is one call, as coming from one is.
  ##
  ## ```nim
  ## echo toFloats(asarray(@[@[1, 2], @[3, 4]]))
  ## ```
  ## ```text
  ## @[1.0, 2.0, 3.0, 4.0]
  ## ```
  let v = values(x)
  result = @[]
  case kind(v.dtype)
  of dkFloat: result = v.f
  of dkBool, dkSigned:
    for e in v.i: result.add float(e)
  of dkUnsigned:
    for e in v.u: result.add float(e)
  of dkComplex: fail("complex values are not here yet")

proc toInts*(x: Array): seq[int] {.canFail.} =
  ## The numbers of an array of integers or of bools as a seq of Nim ints, in reading order.
  ## Fails for an array of floats: say how to round first.
  ##
  ## ```nim
  ## echo toInts(asarray(@[1, 2, 3], dtUint8)), " ", fails(toInts(asarray(@[1.5])))
  ## ```
  ## ```text
  ## @[1, 2, 3] true
  ## ```
  let v = values(x)
  result = @[]
  case kind(v.dtype)
  of dkBool, dkSigned:
    for e in v.i: result.add toInt(Scalar(dtype: dtInt64, f: 0.0, i: e, u: 0'u64))
  of dkUnsigned:
    for e in v.u: result.add toInt(Scalar(dtype: dtUint64, f: 0.0, i: 0'i64, u: e))
  of dkFloat, dkComplex: fail("toInts of an array of " & name(v.dtype))

proc toBools*(x: Array): seq[bool] {.canFail.} =
  ## The elements of an array of bools as a seq of Nim bools, in reading order.
  ##
  ## ```nim
  ## echo toBools(less(asarray(@[1, 5]), asarray(@[3, 3])))
  ## ```
  ## ```text
  ## @[true, false]
  ## ```
  let v = values(x)
  result = @[]
  if v.dtype != dtBool: fail("toBools of an array of " & name(v.dtype))
  for e in v.i: result.add e != 0'i64

proc toRows*(x: Array): seq[seq[float]] {.canFail.} =
  ## A table (an array with two axes) as a seq of rows of Nim floats.
  ##
  ## ```nim
  ## echo toRows(asarray(@[@[1, 2], @[3, 4]]))
  ## ```
  ## ```text
  ## @[@[1.0, 2.0], @[3.0, 4.0]]
  ## ```
  let s = shape(x)
  if s.len != 2: fail("toRows of an array with " & $s.len & " axes: it takes two")
  let flat = toFloats(x)
  result = @[]
  var r = 0
  while r < s[0]:
    var row: seq[float] = @[]
    var c = 0
    while c < s[1]:
      row.add flat[r * s[1] + c]
      c = c + 1
    result.add row
    r = r + 1

# ---- The array object

proc ndim*(x: Array): int =
  ## How many axes the array has: the standard's `ndim` attribute.
  ##
  ## ```nim
  ## echo ndim(asarray(@[@[1, 2], @[3, 4]]))
  ## ```
  ## ```text
  ## 2
  ## ```
  result = shape(x).len

proc size*(x: Array): int =
  ## How many elements the array has: the standard's `size` attribute.
  ##
  ## ```nim
  ## echo size(asarray(@[@[1, 2, 3], @[4, 5, 6]]))
  ## ```
  ## ```text
  ## 6
  ## ```
  result = size(shape(x))

# ---- Manipulation

proc matrixTranspose*(x: Array): Array {.canFail.} =
  ## The last two axes swapped: rows become columns. The standard's `matrix_transpose`. A view.
  ##
  ## ```nim
  ## echo matrixTranspose(asarray(@[@[1, 2, 3], @[4, 5, 6]]))
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]]
  ## ```
  let n = ndim(x)
  if n < 2: fail("matrixTranspose of an array with " & $n & " axes: it takes at least two")
  var axes: seq[int] = @[]
  var k = 0
  while k < n:
    axes.add k
    k = k + 1
  axes[n - 1] = n - 2
  axes[n - 2] = n - 1
  result = permuteDims(x, axes)

proc flip*(x: Array): Array {.canFail.} =
  ## The array read backwards, along every axis, or along the one given: the standard's
  ## `flip`. A view: the stride of the axis changes sign.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
  ## echo flip(a)
  ## echo flip(a, 1)
  ## ```
  ## ```text
  ## [[6, 5, 4], [3, 2, 1]]
  ## [[3, 2, 1], [6, 5, 4]]
  ## ```
  result = x
  var k = 0
  let n = ndim(x)
  while k < n:
    result = slice(result, k, step = -1)
    k = k + 1

proc flip*(x: Array; axis: int): Array {.canFail.} =
  result = slice(x, axis, step = -1)
