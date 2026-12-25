## port-part-of: numpy/linalg/_linalg.py
## Linear algebra beyond the matrix product: the functions of the standard's `linalg` extension
## that are sums and products (`outer`, `cross`, `trace`, `matrixPower`) and the norms. Each is
## written once, with the functions and the requests there are, so every backend has them.
##
## The others of the extension that need no decomposition are elsewhere: `matmul`, `tensordot` and `vecdot` in
## `functions.nim`, `matrixTranspose` too, and `diagonal`, a view that a backend gives, in `backend.nim`.
##
## The order of the sums and the products is NumPy's, so that the bits are: which axes a norm reads as one row,
## which products a power takes (`norm`, `vector_norm` and `matrix_power` there, and `cross` of
## `numpy/_core/numeric.py`). NumPy is BSD-3-Clause: see NOTICE at the root.
import dtypes, values, shapes, ops, backend, functions, decompositions
import compat/failing
include compat/canfail

# ---- Products

proc outer*(x1, x2: Array): Array {.canFail.} =
  ## Every item of a row times every item of another: the standard's `outer`. The answer has a row for each item of
  ## `x1` and a column for each of `x2`. Both have one axis; for more, `tensordot(x1, x2, axes = 0)`.
  ##
  ## ```nim
  ## echo outer(asarray(@[1, 2, 3]), asarray(@[10, 1]))
  ## ```
  ## ```text
  ## [[10, 1], [20, 2], [30, 3]]
  ## ```
  if ndim(x1) != 1 or ndim(x2) != 1:
    fail("outer of arrays with " & $ndim(x1) & " and " & $ndim(x2) & " axes: it takes two rows, one axis each")
  result = multiply(expandDims(x1, 1), x2)

proc cross*(x1, x2: Array; axis: int = -1): Array {.canFail.} =
  ## The cross product of vectors of three numbers: the vector at right angles to both, as long as the area between
  ## them. The standard's `cross`. `axis` is the one the three numbers are along, in both arrays and in the answer; the
  ## other axes broadcast.
  ##
  ## ```nim
  ## echo cross(asarray(@[1, 0, 0]), asarray(@[0, 1, 0]))
  ## echo cross(asarray(@[@[1, 2, 3], @[4, 5, 6]]), asarray(@[1, 1, 1]))
  ## ```
  ## ```text
  ## [0, 0, 1]
  ## [[-1, 2, -1], [-1, 2, -1]]
  ## ```
  let p1 = axisIndex(axis, ndim(x1))
  let p2 = axisIndex(axis, ndim(x2))
  if shape(x1)[p1] != 3 or shape(x2)[p2] != 3:
    fail("cross of the shapes " & shapeText(shape(x1)) & " and " & shapeText(shape(x2)) & " along axis " & $axis &
         ": it is for vectors of three numbers")
  let (a0, a1, a2) = (pick(x1, p1, 0), pick(x1, p1, 1), pick(x1, p1, 2))
  let (b0, b1, b2) = (pick(x2, p2, 0), pick(x2, p2, 1), pick(x2, p2, 2))
  let c0 = subtract(multiply(a1, b2), multiply(a2, b1))
  let c1 = subtract(multiply(a2, b0), multiply(a0, b2))
  let c2 = subtract(multiply(a0, b1), multiply(a1, b0))
  result = moveaxis(stack([c0, c1, c2], axis = -1), -1, axis)

proc trace*(x: Array; offset: int = 0): Array {.canFail.} =
  ## The sum of the diagonal: the standard's `trace`. With more than two axes, one for each table of the last two.
  ## `offset` is the diagonal's, as in `diagonal`, and the numbers are added as in `sum`: small integers as `int64`, or
  ## in `dtype` when it is given.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2, 3], @[4, 5, 6], @[7, 8, 9]])
  ## echo trace(a), " ", trace(a, offset = 1), " ", trace(a, dtype = dtFloat32)
  ## ```
  ## ```text
  ## 15 8 15.0
  ## ```
  result = sum(diagonal(x, offset), axis = -1)

proc trace*(x: Array; dtype: DType; offset: int = 0): Array {.canFail.} =
  result = sum(diagonal(x, offset), axis = -1, dtype = dtype)

proc matrixPower*(x: Array; n: int): Array {.canFail.} =
  ## A square table times itself, `n` times: the standard's `matrix_power`. The power 0 is the table with ones on its
  ## diagonal. With more than two axes, each table of the last two. It takes few products: the power 8 is three, each
  ## the square of the one before. (`x ^ n` is the power of each item.) A negative power needs the inverse, which is not
  ## here yet.
  ##
  ## ```nim
  ## let step = asarray(@[@[1, 1], @[1, 0]])
  ## echo matrixPower(step, 10), " ", matrixPower(step, 0)     # Fibonacci's numbers
  ## ```
  ## ```text
  ## [[89, 55], [55, 34]] [[1, 0], [0, 1]]
  ## ```
  let s = shape(x)
  if s.len < 2 or s[s.len - 1] != s[s.len - 2]:
    fail("matrixPower of the shape " & shapeText(s) & ": it takes square tables")
  if n < 0: fail("matrixPower with " & $n & ": a negative power needs the inverse, which is not here yet")
  if n == 0: result = copy(broadcastTo(eye(s[s.len - 1], dtype = dtype(x), backend = backend(x)), s))
  elif n == 1: result = copy(x)
  elif n == 3: result = matmul(matmul(x, x), x)
  else:
    # the bits of n, from the smallest: x, x^2, x^4, ..., and the product of those n has. In NumPy's order
    var power = x
    var left = n
    while left mod 2 == 0:
      power = matmul(power, power)
      left = left div 2
    result = power
    left = left div 2
    while left > 0:
      power = matmul(power, power)
      if left mod 2 == 1: result = matmul(result, power)
      left = left div 2

# ---- Norms

proc inFloats(x: Array): Array {.canFail.} =
  ## A norm is a float: whole numbers and bools become float64 first.
  if kind(dtype(x)) == dkFloat or kind(dtype(x)) == dkComplex: result = x
  else: result = astype(x, dtFloat64)

proc squares(x: Array): Array {.canFail.} =
  ## The square of each modulus.
  if isComplex(dtype(x)): result = real(multiply(conj(x), x))
  else: result = multiply(x, x)

proc largestOf(x: Array; axis: int): Array {.canFail.} =
  ## The largest along an axis of numbers that are not negative; of none, 0.
  if shape(x)[axisIndex(axis, ndim(x))] == 0: result = sum(x, axis)
  else: result = max(x, axis)

proc normAlong(x: Array; axis: int; ord: float): Array {.canFail.} =
  if ord == 2.0: result = sqrt(sum(squares(x), axis))
  elif ord == 1.0: result = sum(abs(x), axis)
  elif ord == inf: result = largestOf(abs(x), axis)
  elif ord == -inf: result = min(abs(x), axis)
  elif ord == 0.0: result = sum(astype(notEqual(x, zerosLike(x)), realDType(dtype(x))), axis)
  else:
    let p = asarray(ord, realDType(dtype(x)), backend(x))
    result = pow(sum(pow(abs(x), p), axis), reciprocal(p))

proc vectorNorm*(x: Array; ord: float = 2.0; keepdims: bool = false): Array {.canFail.} =
  ## How long a vector is: the standard's `vector_norm`. Of all the items, or along the axis or the axes given. `ord`
  ## says which length: 2, the default, is the square root of the sum of the squares; 1 the sum of the absolute values;
  ## `inf` the largest of them and `-inf` the smallest; 0 how many are not zero; any other `p` the sum of their powers
  ## `p`, to the power `1/p`. Whole numbers are read as `float64`.
  ##
  ## As in NumPy, the squares of very large numbers overflow: the length of `[1e200, 0]` is `inf`.
  ##
  ## ```nim
  ## let v = asarray(@[3.0, 0.0, -4.0])
  ## echo vectorNorm(v), " ", vectorNorm(v, ord = 1), " ", vectorNorm(v, ord = inf), " ", vectorNorm(v, ord = 0)
  ## echo vectorNorm(asarray(@[@[3, 4], @[6, 8]]), axis = 1)
  ## ```
  ## ```text
  ## 5.0 7.0 4.0 2.0
  ## [5.0, 10.0]
  ## ```
  result = normAlong(reshape(inFloats(x), @[-1]), 0, ord)
  if keepdims:
    var ones: seq[int] = @[]
    while ones.len < ndim(x): ones.add 1
    result = reshape(result, ones)

proc vectorNorm*(x: Array; axis: int; ord: float = 2.0; keepdims: bool = false): Array {.canFail.} =
  result = normAlong(inFloats(x), axis, ord)
  if keepdims: result = expandDims(result, axisIndex(axis, ndim(x)))

proc vectorNorm*(x: Array; axis: seq[int]; ord: float = 2.0; keepdims: bool = false): Array {.canFail.} =
  # the axes of the vector first, in the order given, then read as one: NumPy's order of adding
  let s = shape(x)
  let folded = axesOf(axis, s.len)
  var order: seq[int] = @[]
  var length = 1
  for a in axis:
    let k = axisIndex(a, s.len)
    order.add k
    length = length * s[k]
  var target = @[length]
  var k = 0
  while k < s.len:
    if not folded[k]:
      order.add k
      target.add s[k]
    k = k + 1
  result = normAlong(reshape(permuteDims(inFloats(x), order), target), 0, ord)
  if keepdims: result = reshape(result, reducedShape(s, folded, true))

proc tablesOnly(x: Array) {.canFail.} =
  if ndim(x) < 2: fail("matrixNorm of an array with " & $ndim(x) & " axes: it takes at least two (vectorNorm takes any)")

proc matrixNorm*(x: Array; ord: string = "fro"; keepdims: bool = false): Array {.canFail.} =
  ## How large a table is: the standard's `matrix_norm`, of each table of the last two axes. `ord` says how it is
  ## measured: `"fro"`, the default, is the square root of the sum of all the squares (Frobenius); `1` the largest sum of
  ## absolute values of a column and `inf` of a row, `-1` and `-inf` the smallest; `2` is the largest singular value of the
  ## table, `-2` the smallest and `"nuc"` their sum (the nuclear norm). Those three compute the singular values, and are NumPy's within rounding.
  ##
  ## ```nim
  ## let a = asarray(@[@[1.0, -2.0], @[2.0, 4.0]])
  ## echo matrixNorm(a), " ", matrixNorm(a, ord = 1), " ", matrixNorm(a, ord = inf), " ", round(matrixNorm(a, ord = 2) * 1000.0) / 1000.0
  ## ```
  ## ```text
  ## 5.0 6.0 6.0 4.702
  ## ```
  tablesOnly(x)
  if ord == "nuc":
    result = sum(svdvals(x), axis = -1)
    if keepdims: result = expandDims(expandDims(result, -1), -1)
  elif ord != "fro": fail("matrixNorm with ord = \"" & ord & "\": it is \"fro\", \"nuc\", or a number")
  else: result = sqrt(sum(squares(inFloats(x)), axis = @[-2, -1], keepdims = keepdims))

proc matrixNorm*(x: Array; ord: float; keepdims: bool = false): Array {.canFail.} =
  tablesOnly(x)
  let sizes = abs(inFloats(x))
  if ord == 2.0: result = max(svdvals(x), axis = -1)
  elif ord == -2.0: result = min(svdvals(x), axis = -1)
  elif ord == 1.0: result = largestOf(sum(sizes, axis = -2), -1)
  elif ord == inf: result = largestOf(sum(sizes, axis = -1), -1)
  elif ord == -1.0: result = min(sum(sizes, axis = -2), axis = -1)
  elif ord == -inf: result = min(sum(sizes, axis = -1), axis = -1)
  else: fail("matrixNorm with an ord that is not one of 1, -1, 2, -2, inf, -inf (or \"fro\", \"nuc\")")
  if keepdims: result = expandDims(expandDims(result, -1), -1)
