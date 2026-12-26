## The functions of the standard, written once, for every backend: none of them names a
## backend (decision 0015). Each promotes its arguments (decision 0012) and asks the array's
## backend for one operation. None changes its arguments (decision 0014).
##
## These are the functions the referee has cases for. A few are one request to the backend
## and are in `backend.nim` for that (`reshape`, `permuteDims`, `slice`, `broadcastTo`,
## `astype`, `take`, `sort`, `argsort`). The others are here, written with those requests:
## `mean` is a `reduce` and a division, `stack` a `reshape` and a `join`, `diff` two `slice`s
## and a subtraction. So a backend writes a few requests and gets every function.
import std/math
import dtypes, values, scalars, complexnumbers, shapes, ops, backend, defaults
import compat/[single, rows, handing]
import compat/failing
include compat/canfail

# A generic over the lists a user types goes down into them. Nimony checks a generic before it knows the
# type, and then there is nothing to go down into: `untyped` tells it to wait.
when defined(nimony):
  {.pragma: checkedLater, untyped.}
else:
  {.pragma: checkedLater.}

# ---- Constants

const
  nan* = NaN
    ## Not a number, as a float64: what 0.0 / 0.0 gives. It is not equal to anything, itself
    ## included; ask with `isnan`. Python writes `np.nan`; Nim's own spelling is `NaN`.
  inf* = Inf
    ## Positive infinity, as a float64; `-inf` is the negative one. Nim's own spelling is `Inf`.
  pi* = PI
    ## The ratio of a circle's circumference to its diameter, as a float64. Nim's own is `PI`.
  e* = E
    ## Euler's number, the base of the natural logarithm, as a float64. Nim's own is `E`. A name
    ## of your own called `e` takes its place where you declare it, as in `except ArrayError as e`.

# ---- By operation

proc apply*(op: BinaryOp; x1, x2: Array): Array {.canFail.} =
  ## The function that `op` names. For two arrays: they are promoted to one dtype, then their
  ## backend computes, on shapes that broadcast; `add(x1, x2)` is `apply(bAdd, x1, x2)`. For one array: `sqrt(x)` is
  ## `apply(uSqrt, x)`.
  ##
  ## ```nim
  ## echo apply(bAdd, asarray([1, 2], dtInt8), asarray([0.5, 0.5]))
  ## echo apply(uNegative, asarray([1, 2]))
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## [-1, -2]
  ## ```
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2 and operandDType(op, d1) == d1: result = binary(op, x1, x2)
  else:
    let t = fitted(operandDType(op, resultType(d1, d2)), backend(x1))
    result = binary(op, astype(x1, t, copy = false), astype(x2, t, copy = false))

proc apply*(op: UnaryOp; x: Array): Array {.canFail.} =
  result = unary(op, x)

# ---- Arithmetic

proc add*(x1, x2: Array): Array {.canFail.} =
  ## The sum of each pair of elements. Integers wrap around, as NumPy's do. Two shapes that
  ## differ broadcast, as in every function of two arrays: a column and a row make a table.
  ##
  ## ```nim
  ## echo add(asarray([1.0, 2.0]), asarray([0.5, 0.5]))
  ## echo add(asarray([127], dtInt8), asarray([1], dtInt8))
  ## echo add(reshape(asarray([10, 20]), [2, 1]), asarray([1, 2, 3]))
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
  ## echo subtract(asarray([1.0, 2.0]), asarray([0.5, 0.5]))
  ## ```
  ## ```text
  ## [0.5, 1.5]
  ## ```
  result = apply(bSubtract, x1, x2)

proc multiply*(x1, x2: Array): Array {.canFail.} =
  ## The product of each pair of elements.
  ##
  ## ```nim
  ## echo multiply(asarray([1.0, 2.0]), asarray([3, 4]))
  ## ```
  ## ```text
  ## [3.0, 8.0]
  ## ```
  result = apply(bMultiply, x1, x2)

proc divide*(x1, x2: Array): Array {.canFail.} =
  ## The quotient of each pair of elements. Two arrays of integers give floats (`float64`), as
  ## in NumPy: the standard leaves it open. For a whole quotient, `floorDivide`.
  ##
  ## ```nim
  ## echo divide(asarray([1.0, 2.0]), asarray([4.0, 0.0]))
  ## echo divide(asarray([7, 8]), asarray([2, 2]))
  ## ```
  ## ```text
  ## [0.25, inf]
  ## [3.5, 4.0]
  ## ```
  result = apply(bDivide, x1, x2)

proc floorDivide*(x1, x2: Array): Array {.canFail.} =
  ## The quotient of each pair of elements, rounded down (not towards zero). An integer divided
  ## by zero gives 0, as in NumPy; a float gives an infinity or a NaN. The standard's
  ## `floor_divide`.
  ##
  ## ```nim
  ## echo floorDivide(asarray([7, -7, 7]), asarray([2, 2, 0]))
  ## echo floorDivide(asarray([7.5, -7.5]), asarray([2.0, 2.0]))
  ## ```
  ## ```text
  ## [3, -4, 0]
  ## [3.0, -4.0]
  ## ```
  result = apply(bFloorDivide, x1, x2)

proc remainder*(x1, x2: Array): Array {.canFail.} =
  ## The remainder of each `floorDivide`, with the sign of the divisor, as Python's `%`.
  ##
  ## ```nim
  ## echo remainder(asarray([7, -7]), asarray([3, 3]))
  ## ```
  ## ```text
  ## [1, 2]
  ## ```
  result = apply(bRemainder, x1, x2)

proc negative*(x: Array): Array {.canFail.} =
  ## Each element with its sign changed.
  ##
  ## ```nim
  ## echo negative(asarray([1.5, -2.0]))
  ## ```
  ## ```text
  ## [-1.5, 2.0]
  ## ```
  result = apply(uNegative, x)

proc positive*(x: Array): Array {.canFail.} =
  ## Each element as it is, in a new array: what `+x` is. The standard has it beside
  ## `negative`. For numbers, not for bools.
  ##
  ## ```nim
  ## let x = asarray([1.5, -2.0])
  ## echo positive(x), " ", sharesMemory(positive(x), x)
  ## ```
  ## ```text
  ## [1.5, -2.0] false
  ## ```
  result = apply(uPositive, x)

proc abs*(x: Array): Array {.canFail.} =
  ## The absolute value of each element.
  ##
  ## ```nim
  ## echo abs(asarray([1.5, -2.0]))
  ## ```
  ## ```text
  ## [1.5, 2.0]
  ## ```
  result = apply(uAbs, x)

proc pow*(x1, x2: Array): Array {.canFail.} =
  ## Each element of `x1` to the power of its pair in `x2`: the operator `^`. For floats within 2
  ## units in the last place of NumPy's value (decision 0009). Integers wrap around as a product
  ## does, and an integer to a negative power fails, as in NumPy: its answer would not be an
  ## integer.
  ##
  ## ```nim
  ## echo pow(asarray([2.0, 3.0]), asarray([3, 2]))
  ## echo pow(asarray([2, 3]), asarray([10, 2])), " ", fails(pow(asarray([2]), asarray([-1])))
  ## ```
  ## ```text
  ## [8.0, 9.0]
  ## [1024, 9] true
  ## ```
  result = apply(bPow, x1, x2)

proc square*(x: Array): Array {.canFail.} =
  ## Each element times itself: `x * x`, and what `x ^ 2` computes.
  ##
  ## ```nim
  ## echo square(asarray([1.5, -2.0]))
  ## ```
  ## ```text
  ## [2.25, 4.0]
  ## ```
  result = multiply(x, x)

proc reciprocal*(x: Array): Array {.canFail.} =
  ## One divided by each element. For floats.
  ##
  ## ```nim
  ## echo reciprocal(asarray([4.0, -0.5]))
  ## ```
  ## ```text
  ## [0.25, -2.0]
  ## ```
  result = apply(uReciprocal, x)

proc sign*(x: Array): Array {.canFail.} =
  ## 1 for each element above zero, -1 for each below, 0 for a zero, and a NaN for a NaN, in the
  ## array's own dtype.
  ##
  ## ```nim
  ## echo sign(asarray([2.5, -0.1, 0.0])), " ", sign(asarray([-7, 7]))
  ## ```
  ## ```text
  ## [1.0, -1.0, 0.0] [-1, 1]
  ## ```
  result = apply(uSign, x)

# ---- Maths

proc sqrt*(x: Array): Array {.canFail.} =
  ## The square root of each element. For floats.
  ##
  ## ```nim
  ## echo sqrt(asarray([4.0, 9.0]))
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
  ## echo exp(asarray([0.0]))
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
  ## echo log(asarray([1.0]))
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
  ## echo sin(asarray([0.0]))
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
  ## echo cos(asarray([0.0]))
  ## ```
  ## ```text
  ## [1.0]
  ## ```
  result = apply(uCos, x)

proc expm1*(x: Array): Array {.canFail.} =
  ## e to the power of each element, minus 1, for floats: `exp(x) - 1` without losing the digits
  ## of a small `x`. Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## let x = asarray([1e-10])
  ## echo expm1(x), " ", exp(x) - 1
  ## ```
  ## ```text
  ## [1.00000000005e-10] [1.000000082740371e-10]
  ## ```
  result = apply(uExpm1, x)

proc log1p*(x: Array): Array {.canFail.} =
  ## The natural logarithm of 1 plus each element, for floats: `log(1 + x)` without losing the
  ## digits of a small `x`. Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo log1p(asarray([0.0, -1.0]))
  ## ```
  ## ```text
  ## [0.0, -inf]
  ## ```
  result = apply(uLog1p, x)

proc log2*(x: Array): Array {.canFail.} =
  ## The logarithm in base 2 of each element, for floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo log2(asarray([8.0, 0.25]))
  ## ```
  ## ```text
  ## [3.0, -2.0]
  ## ```
  result = apply(uLog2, x)

proc log10*(x: Array): Array {.canFail.} =
  ## The logarithm in base 10 of each element, for floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo log10(asarray([100.0, 1.0]))
  ## ```
  ## ```text
  ## [2.0, 0.0]
  ## ```
  result = apply(uLog10, x)

proc logaddexp*(x1, x2: Array): Array {.canFail.} =
  ## `log(exp(x1) + exp(x2))` for each pair of floats, computed without the two `exp`, which are
  ## infinite above 709: how probabilities kept as logarithms are added.
  ##
  ## ```nim
  ## echo logaddexp(asarray([1000.0]), asarray([1000.0]))
  ## echo log(exp(asarray([1000.0])) + exp(asarray([1000.0])))
  ## ```
  ## ```text
  ## [1000.6931471805599]
  ## [inf]
  ## ```
  result = apply(bLogaddexp, x1, x2)

proc tan*(x: Array): Array {.canFail.} =
  ## The tangent of each element, in radians, for floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo tan(asarray([0.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uTan, x)

proc asin*(x: Array): Array {.canFail.} =
  ## The angle, in radians, whose sine is each element, for floats: Nim's `arcsin`. Outside -1
  ## and 1 there is none: a NaN.
  ## Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo asin(asarray([0.0, 2.0]))
  ## ```
  ## ```text
  ## [0.0, nan]
  ## ```
  result = apply(uAsin, x)

proc acos*(x: Array): Array {.canFail.} =
  ## The angle, in radians, whose cosine is each element, for floats: Nim's `arccos`. Outside -1
  ## and 1 there is none: a NaN.
  ## Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo acos(asarray([1.0, 2.0]))
  ## ```
  ## ```text
  ## [0.0, nan]
  ## ```
  result = apply(uAcos, x)

proc atan*(x: Array): Array {.canFail.} =
  ## The angle, in radians, whose tangent is each element, for floats: Nim's `arctan`. For the
  ## angle of a point, `atan2`.
  ## Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo atan(asarray([0.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uAtan, x)

proc atan2*(x1, x2: Array): Array {.canFail.} =
  ## The angle, in radians between -pi and pi, of the point whose height is `x1` and whose
  ## distance to the right is `x2`: height first, as in every language. For floats. Within
  ## 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo atan2(asarray([0.0, 1.0, 0.0]), asarray([1.0, 0.0, -1.0])) / pi
  ## ```
  ## ```text
  ## [0.0, 0.5, 1.0]
  ## ```
  result = apply(bAtan2, x1, x2)

proc sinh*(x: Array): Array {.canFail.} =
  ## The hyperbolic sine of each element, for floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo sinh(asarray([0.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uSinh, x)

proc cosh*(x: Array): Array {.canFail.} =
  ## The hyperbolic cosine of each element, for floats. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo cosh(asarray([0.0]))
  ## ```
  ## ```text
  ## [1.0]
  ## ```
  result = apply(uCosh, x)

proc tanh*(x: Array): Array {.canFail.} =
  ## The hyperbolic tangent of each element, for floats: every number squeezed between -1 and 1. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo tanh(asarray([0.0, 100.0]))
  ## ```
  ## ```text
  ## [0.0, 1.0]
  ## ```
  result = apply(uTanh, x)

proc asinh*(x: Array): Array {.canFail.} =
  ## The number whose hyperbolic sine is each element, for floats: Nim's `arcsinh`. Within 2 units in the last place of NumPy's
  ## value (decision 0009).
  ##
  ## ```nim
  ## echo asinh(asarray([0.0]))
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = apply(uAsinh, x)

proc acosh*(x: Array): Array {.canFail.} =
  ## The number whose hyperbolic cosine is each element, for floats: Nim's `arccosh`. Below 1
  ## there is none: a NaN.
  ## Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo acosh(asarray([1.0, 0.5]))
  ## ```
  ## ```text
  ## [0.0, nan]
  ## ```
  result = apply(uAcosh, x)

proc atanh*(x: Array): Array {.canFail.} =
  ## The number whose hyperbolic tangent is each element, for floats: Nim's `arctanh`. At 1 it is
  ## infinite, and beyond it a NaN.
  ## Within 2 units in the last place of NumPy's value (decision 0009).
  ##
  ## ```nim
  ## echo atanh(asarray([0.0, 1.0, 2.0]))
  ## ```
  ## ```text
  ## [0.0, inf, nan]
  ## ```
  result = apply(uAtanh, x)

proc hypot*(x1, x2: Array): Array {.canFail.} =
  ## The length of the long side of a right triangle whose other sides are `x1` and `x2`:
  ## `sqrt(x1 ^ 2 + x2 ^ 2)`, without the squares, which can be too large to write. For floats.
  ##
  ## ```nim
  ## echo hypot(asarray([3.0, 1e200]), asarray([4.0, 0.0]))
  ## ```
  ## ```text
  ## [5.0, 1e+200]
  ## ```
  result = apply(bHypot, x1, x2)

proc copysign*(x1, x2: Array): Array {.canFail.} =
  ## Each element of `x1` with the sign of its pair in `x2`, a zero's sign included. For floats.
  ## A NaN in `x2` counts as positive (NumPy reads the bit of its sign, which not every target can).
  ##
  ## ```nim
  ## echo copysign(asarray([1.0, -2.0]), asarray([-0.0, 5.0]))
  ## ```
  ## ```text
  ## [-1.0, 2.0]
  ## ```
  result = apply(bCopysign, x1, x2)

proc nextafter*(x1, x2: Array): Array {.canFail.} =
  ## The float next to each element of `x1`, on the way to its pair in `x2`: there is no other
  ## between the two, in the array's own dtype.
  ##
  ## ```nim
  ## echo nextafter(asarray([1.0]), asarray([2.0]))
  ## echo nextafter(asarray([1.0], dtFloat32), asarray([2.0], dtFloat32))
  ## ```
  ## ```text
  ## [1.0000000000000002]
  ## [1.0000001192092896]
  ## ```
  result = apply(bNextafter, x1, x2)

proc floor*(x: Array): Array {.canFail.} =
  ## Each element rounded down, in the array's own dtype. Integers stay as they are.
  ##
  ## ```nim
  ## echo floor(asarray([1.5, -1.5]))
  ## ```
  ## ```text
  ## [1.0, -2.0]
  ## ```
  result = apply(uFloor, x)

proc ceil*(x: Array): Array {.canFail.} =
  ## Each element rounded up, in the array's own dtype. Integers stay as they are.
  ##
  ## ```nim
  ## echo ceil(asarray([1.5, -1.5]))
  ## ```
  ## ```text
  ## [2.0, -1.0]
  ## ```
  result = apply(uCeil, x)

proc trunc*(x: Array): Array {.canFail.} =
  ## Each element rounded towards zero, in the array's own dtype. Integers stay as they are.
  ##
  ## ```nim
  ## echo trunc(asarray([1.5, -1.5]))
  ## ```
  ## ```text
  ## [1.0, -1.0]
  ## ```
  result = apply(uTrunc, x)

proc round*(x: Array): Array {.canFail.} =
  ## Each element rounded to the nearest whole number, and a half to the even one, as NumPy
  ## and Python do: 0.5 becomes 0, 1.5 becomes 2. Integers stay as they are.
  ##
  ## ```nim
  ## echo round(asarray([0.5, 1.5, 2.5, -0.7]))
  ## ```
  ## ```text
  ## [0.0, 2.0, 2.0, -1.0]
  ## ```
  result = apply(uRound, x)

proc maximum*(x1, x2: Array): Array {.canFail.} =
  ## The larger of each pair of elements. A NaN on either side gives a NaN, as in NumPy.
  ##
  ## ```nim
  ## echo maximum(asarray([1, 5, 3]), asarray([4, 2, 3]))
  ## ```
  ## ```text
  ## [4, 5, 3]
  ## ```
  result = apply(bMaximum, x1, x2)

proc minimum*(x1, x2: Array): Array {.canFail.} =
  ## The smaller of each pair of elements. A NaN on either side gives a NaN, as in NumPy.
  ##
  ## ```nim
  ## echo minimum(asarray([1, 5, 3]), asarray([4, 2, 3]))
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## ```
  result = apply(bMinimum, x1, x2)

proc clip*(x: Array; min, max: Array): Array {.canFail.} =
  ## Each element kept between two bounds: below `min` it becomes `min`, above `max` it
  ## becomes `max`. The standard's `clip`. The bounds are arrays that broadcast, or two
  ## numbers. Two floats on an array of integers give floats, as in NumPy; with whole numbers
  ## the array keeps its dtype, and one bound may be left out: `clip(x, max = 9)`.
  ##
  ## ```nim
  ## let x = asarray([1, 5, 9])
  ## echo clip(x, 2, 7), " ", clip(x, max = 4), " ", clip(x, 2.5, 7.5)
  ## echo clip(asarray([0.2, 1.7]), asarray([0.5, 0.5]), asarray([1.0, 1.0]))
  ## ```
  ## ```text
  ## [2, 5, 7] [1, 4, 4] [2.5, 5.0, 7.5]
  ## [0.5, 1.0]
  ## ```
  result = minimum(maximum(x, min), max)

proc clip*(x: Array; min, max: float): Array {.canFail.} =
  let infinity = 1.0 / 0.0
  if isComplex(dtype(x)): fail(refusal("minimum", dtype(x)))
  result = x
  if kind(dtype(x)) != dkFloat: result = astype(x, fitted(dtFloat64, backend(x)), copy = false)
  let d = dtype(result)
  if min != -infinity: result = maximum(result, filled(d, @[], scalar(min), backend(x)))
  if max != infinity: result = minimum(result, filled(d, @[], scalar(max), backend(x)))

proc clip*(x: Array; min: int = low(int); max: int = high(int)): Array {.canFail.} =
  result = x
  let d = dtype(x)
  if min != low(int): result = maximum(result, filled(d, @[], scalar(min), backend(x)))
  if max != high(int): result = minimum(result, filled(d, @[], scalar(max), backend(x)))

# ---- Complex numbers

proc complex*(re, im: Array): Array {.canFail.} =
  ## The complex numbers with these real and imaginary parts, which broadcast: `complex64` from
  ## two arrays of `float32`, `complex128` from anything else. (Not in the standard, whose way
  ## to write it is `re + 1j * im`; that one goes wrong on infinities.) A number may stand on
  ## either side, and with two numbers it is one number, not an array.
  ##
  ## ```nim
  ## echo complex(asarray([1.0, 2.0]), asarray([0.5, -0.5]))
  ## echo dtype(complex(ones(2, dtFloat32), ones(2, dtFloat32)))
  ## ```
  ## ```text
  ## [1.0+0.5j, 2.0-0.5j]
  ## dtComplex64
  ## ```
  result = apply(bComplex, re, im)

proc real*(x: Array): Array {.canFail.} =
  ## The real parts, as floats. It is a view, so writing into it changes `x`; of an array that is
  ## not complex it is the array itself.
  ##
  ## ```nim
  ## let z = asarray([1 + 2'j, 3 - 4'j])
  ## real(z)[0] = 10
  ## echo real(z), " ", z
  ## ```
  ## ```text
  ## [10.0, 3.0] [10.0+2.0j, 3.0-4.0j]
  ## ```
  if isComplex(dtype(x)): result = apply(uReal, x)
  else: result = x

proc imag*(x: Array): Array {.canFail.} =
  ## The imaginary parts, as floats: a view, as `real` is. Of an array that is not complex they
  ## are zeros, which are read-only: a write into them could not change `x`.
  ##
  ## ```nim
  ## let z = asarray([1 + 2'j, 3 - 4'j])
  ## imag(z) *= 2
  ## echo imag(z), " ", z
  ## ```
  ## ```text
  ## [4.0, -8.0] [1.0+4.0j, 3.0-8.0j]
  ## ```
  if isComplex(dtype(x)): result = apply(uImag, x)
  else:
    result = filled(dtype(x), shape(x), scalar(0), backend(x))
    if has(backend(x), capIndexed) or has(backend(x), capMasked): result.writeable = false

proc conj*(x: Array): Array {.canFail.} =
  ## The conjugates: each number with the other sign on its imaginary part. Real numbers are their
  ## own, so of an array of them it is a copy.
  ##
  ## ```nim
  ## echo conj(asarray([1 + 2'j, 3 - 4'j]))
  ## ```
  ## ```text
  ## [1.0-2.0j, 3.0+4.0j]
  ## ```
  if isComplex(dtype(x)): result = apply(uConj, x)
  else: result = positive(x)

# ---- Comparisons and logic

proc equal*(x1, x2: Array): Array {.canFail.} =
  ## Whether each pair of elements is equal: an array of bools.
  ##
  ## ```nim
  ## echo equal(asarray([1, 2]), asarray([1.0, 3.0]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bEqual, x1, x2)

proc less*(x1, x2: Array): Array {.canFail.} =
  ## Whether each element of the first is less than that of the second: an array of bools.
  ##
  ## ```nim
  ## echo less(asarray([1, 2]), asarray([2, 2]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bLess, x1, x2)

proc lessEqual*(x1, x2: Array): Array {.canFail.} =
  ## Whether each element of `x1` is less than or equal to its pair in `x2`, as bools. A NaN
  ## is neither: so it is not `logicalNot(less(x2, x1))`.
  ##
  ## ```nim
  ## echo lessEqual(asarray([1.0, 2.0, nan]), asarray([2.0, 2.0, nan]))
  ## ```
  ## ```text
  ## [true, true, false]
  ## ```
  result = apply(bLessEqual, x1, x2)

proc greater*(x1, x2: Array): Array {.canFail.} =
  ## Whether each element of `x1` is greater than its pair in `x2`, as bools: `less`, the
  ## other way round.
  ##
  ## ```nim
  ## echo greater(asarray([1, 2, 3]), asarray([2, 2, 2]))
  ## ```
  ## ```text
  ## [false, false, true]
  ## ```
  result = apply(bLess, x2, x1)

proc greaterEqual*(x1, x2: Array): Array {.canFail.} =
  ## Whether each element of `x1` is greater than or equal to its pair in `x2`, as bools.
  ##
  ## ```nim
  ## echo greaterEqual(asarray([1, 2, 3]), asarray([2, 2, 2]))
  ## ```
  ## ```text
  ## [false, true, true]
  ## ```
  result = apply(bLessEqual, x2, x1)

proc notEqual*(x1, x2: Array): Array {.canFail.} =
  ## Whether each pair of elements differs, as bools. A NaN differs from everything, itself
  ## included.
  ##
  ## ```nim
  ## echo notEqual(asarray([1.0, 2.0, nan]), asarray([1.0, 3.0, nan]))
  ## ```
  ## ```text
  ## [false, true, true]
  ## ```
  result = apply(uLogicalNot, apply(bEqual, x1, x2))

proc logicalAnd*(x1, x2: Array): Array {.canFail.} =
  ## Whether both elements of each pair are true. For bools. The standard's `logical_and`.
  ##
  ## ```nim
  ## echo logicalAnd(asarray([true, true]), asarray([true, false]))
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = apply(bLogicalAnd, x1, x2)

proc logicalOr*(x1, x2: Array): Array {.canFail.} =
  ## Whether one element of each pair is true. For bools. The standard's `logical_or`.
  ##
  ## ```nim
  ## echo logicalOr(asarray([false, true]), asarray([false, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(bLogicalOr, x1, x2)

proc logicalXor*(x1, x2: Array): Array {.canFail.} =
  ## Whether exactly one element of each pair is true. For bools. The standard's `logical_xor`.
  ##
  ## ```nim
  ## echo logicalXor(asarray([true, true]), asarray([true, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(bLogicalXor, x1, x2)

proc logicalNot*(x: Array): Array {.canFail.} =
  ## Each bool turned around. The standard's `logical_not`.
  ##
  ## ```nim
  ## echo logicalNot(asarray([true, false]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  result = apply(uLogicalNot, x)

proc isnan*(x: Array): Array {.canFail.} =
  ## Whether each element is a NaN (not a number: what 0.0 / 0.0 gives): an array of bools.
  ## A NaN is not equal to itself, so `equal` cannot find one.
  ##
  ## ```nim
  ## let x = asarray([1.0, 0.0]) / asarray([0.0, 0.0])
  ## echo x, " ", isnan(x)
  ## ```
  ## ```text
  ## [inf, nan] [false, true]
  ## ```
  result = apply(uIsnan, x)

proc isfinite*(x: Array): Array {.canFail.} =
  ## Whether each element is a number that is not an infinity: an array of bools.
  ##
  ## ```nim
  ## echo isfinite(asarray([1.0, 0.0]) / asarray([0.0, 0.0]))
  ## echo isfinite(asarray([1, 2]))
  ## ```
  ## ```text
  ## [false, false]
  ## [true, true]
  ## ```
  result = apply(uIsfinite, x)

proc isinf*(x: Array): Array {.canFail.} =
  ## Whether each element is an infinity, of either sign: an array of bools.
  ##
  ## ```nim
  ## echo isinf(asarray([1.0, -inf, nan]))
  ## ```
  ## ```text
  ## [false, true, false]
  ## ```
  result = apply(uIsinf, x)

proc signbit*(x: Array): Array {.canFail.} =
  ## Whether each element has a minus sign, for floats: an array of bools. It is `x < 0`, but
  ## for -0.0, which has the sign and is not less than zero. A NaN counts as positive (NumPy
  ## reads the bit of its sign, which not every target can).
  ##
  ## ```nim
  ## let x = asarray([-1.5, -0.0, 0.0])
  ## echo signbit(x), " ", x < 0
  ## ```
  ## ```text
  ## [true, true, false] [true, false, false]
  ## ```
  result = apply(uSignbit, x)

proc where*(condition, x1, x2: Array): Array {.canFail.} =
  ## An array that takes each element from `x1` where the condition is true and from `x2`
  ## where it is false. The three shapes broadcast, and the answer has the dtype that holds
  ## `x1` and `x2`. The standard's `where`.
  ##
  ## ```nim
  ## let x = asarray([-2.0, 3.0, -1.0])
  ## echo where(less(x, asarray([0.0])), asarray([0.0]), x)
  ## ```
  ## ```text
  ## [0.0, 3.0, 0.0]
  ## ```
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2: result = select(condition, x1, x2)
  else:
    let t = fitted(resultType(d1, d2), backend(x1))
    result = select(condition, astype(x1, t, copy = false), astype(x2, t, copy = false))

# ---- Bits

proc bitwiseAnd*(x1, x2: Array): Array {.canFail.} =
  ## The bits that both integers of each pair have: `and` between arrays. Two bools give a bool.
  ## The standard's `bitwise_and`.
  ##
  ## ```nim
  ## echo bitwiseAnd(asarray([12, 5]), asarray([10, 1]))
  ## ```
  ## ```text
  ## [8, 1]
  ## ```
  result = apply(bBitwiseAnd, x1, x2)

proc bitwiseOr*(x1, x2: Array): Array {.canFail.} =
  ## The bits that either integer of each pair has: `or` between arrays. Two bools give a bool.
  ## The standard's `bitwise_or`.
  ##
  ## ```nim
  ## echo bitwiseOr(asarray([12, 5]), asarray([10, 1]))
  ## ```
  ## ```text
  ## [14, 5]
  ## ```
  result = apply(bBitwiseOr, x1, x2)

proc bitwiseXor*(x1, x2: Array): Array {.canFail.} =
  ## The bits that exactly one integer of each pair has: `xor` between arrays. Two bools give a
  ## bool. The standard's `bitwise_xor`.
  ##
  ## ```nim
  ## echo bitwiseXor(asarray([12, 5]), asarray([10, 1]))
  ## ```
  ## ```text
  ## [6, 4]
  ## ```
  result = apply(bBitwiseXor, x1, x2)

proc bitwiseInvert*(x: Array): Array {.canFail.} =
  ## Every bit of each integer turned around: `not` before an array. For a signed integer it is
  ## `-x - 1`; a bool is turned around. The standard's `bitwise_invert`.
  ##
  ## ```nim
  ## echo bitwiseInvert(asarray([0, 5])), " ", bitwiseInvert(asarray([0, 5], dtUint8))
  ## ```
  ## ```text
  ## [-1, -6] [255, 250]
  ## ```
  result = apply(uBitwiseInvert, x)

proc bitwiseLeftShift*(x1, x2: Array): Array {.canFail.} =
  ## The bits of each integer of `x1` moved to the left, towards the large end, by its pair in
  ## `x2`: `shl` between arrays. Each place doubles the number, until bits fall off the end. A
  ## distance below zero, or of the whole width and more, gives 0, as in NumPy. The standard's
  ## `bitwise_left_shift`.
  ##
  ## ```nim
  ## echo bitwiseLeftShift(asarray([1, 3, 1], dtInt8), asarray([2, 1, 7], dtInt8))
  ## ```
  ## ```text
  ## [4, 6, -128]
  ## ```
  result = apply(bBitwiseLeftShift, x1, x2)

proc bitwiseRightShift*(x1, x2: Array): Array {.canFail.} =
  ## The bits of each integer of `x1` moved to the right by its pair in `x2`: `shr` between
  ## arrays. Each place halves the number and rounds down, so a negative one stays negative. The
  ## standard's `bitwise_right_shift`.
  ##
  ## ```nim
  ## echo bitwiseRightShift(asarray([12, 7, -7]), asarray([2, 1, 1]))
  ## ```
  ## ```text
  ## [3, 3, -4]
  ## ```
  result = apply(bBitwiseRightShift, x1, x2)

# ---- Creation

proc positionsOn(places: seq[int]; backend: Backend): Array {.canFail.} =
  ## Positions, in the whole numbers the backend has for them.
  var v = valuesOf(places)
  settled(v, backend)
  result = asarray(v, backend)

# What a list of Nim's numbers holds, however deep the lists in it are: asked of the type, so an
# empty list has an answer too. A generic finds an overloaded name where a program uses it, so a program's own
# `size` would be called by mistake. These generics call few names, and none that a program would have.
proc heldByLists(T: typedesc[float]): DType = dtFloat64
proc heldByLists(T: typedesc[int]): DType = dtInt64
proc heldByLists(T: typedesc[bool]): DType = dtBool
proc heldByLists(T: typedesc[Complex[float]]): DType = dtComplex128
when not defined(nimony):
  proc heldByLists(T: typedesc): DType {.
    error: "asarray takes lists of float, int, bool or Complex[float], and lists of those (several arrays: stack)".}
proc heldByLists[E](T: typedesc[seq[E]]): DType {.checkedLater.} = heldByLists(E)
proc heldByLists[N, E](T: typedesc[array[N, E]]): DType {.checkedLater.} = heldByLists(E)

proc put(v: var Values; s: Scalar) {.canFail.} =
  # one number, as the dtype of the values: it fails when that cannot hold it
  let x = fit(s, v.dtype)
  case kind(v.dtype)
  of dkFloat: v.f.add x.f
  of dkUnsigned: v.u.add x.u
  of dkBool, dkSigned: v.i.add x.i
  of dkComplex:
    v.f.add x.f
    v.f.add x.im

proc putNumbers(v: var Values; x: openArray[float]) {.canFail.} =
  if kind(v.dtype) == dkFloat:
    if v.f.len == 0: v.f = @x
    else:
      for y in x: v.f.add y
  else:
    for y in x: put(v, scalar(y))

proc putNumbers(v: var Values; x: openArray[int]) {.canFail.} =
  if v.dtype == dtInt64:
    for y in x: v.i.add int64(y)
  else:
    for y in x: put(v, scalar(y))

proc putNumbers(v: var Values; x: openArray[bool]) {.canFail.} =
  for y in x: put(v, scalar(y))

proc putNumbers(v: var Values; x: openArray[Complex[float]]) {.canFail.} =
  for y in x: put(v, scalar(y))

proc notARectangle(row, length, first: int) {.canFail.} =
  fail("row " & $row & " has " & $length & " items and the first row has " & $first & ": an array is a rectangle")

proc noNumbersYet(dtype: DType): Values = emptyValues(dtype, @[])

proc arrayOfGathered(v: Values; backend: Backend): Array {.canFail.} =
  if size(v.shape) == 0: result = asarray(emptyValues(v.dtype, v.shape), backend)
  else: result = asarray(v, backend)

proc gatherLists[T](v: var Values; x: openArray[T]; axis: int) {.canFail, checkedLater.} =
  ## The numbers of a list, or of lists in it, one after the other, and the length of each axis.
  if axis == v.shape.len: v.shape.add x.len
  when T is float or T is int or T is bool or T is Complex[float]:
    putNumbers(v, x)
  else:
    if x.len == 0 and axis + 1 == v.shape.len:
      let none = default(T)               # no row to ask for its length: its type says how deep it is
      gatherLists(v, none, axis + 1)
    for k in 0 ..< x.len:
      if axis + 1 < v.shape.len and x[k].len != v.shape[axis + 1]:
        notARectangle(k, x[k].len, v.shape[axis + 1])
      gatherLists(v, x[k], axis + 1)

proc arrayOfLists[T](x: openArray[T]; dtype: DType; backend: Backend): Array {.canFail, checkedLater.} =
  var gathered = noNumbersYet(dtype)
  gatherLists(gathered, x, 0)
  result = arrayOfGathered(gathered, backend)

proc asarray*[T](x: openArray[T]; backend: Backend = defaultBackend): Array {.canFail, checkedLater.} =
  ## An array from a list of numbers, or a table from a list of rows, in one call: of floats
  ## (`float64`), of whole numbers (`int64`), of bools or of complex numbers. The standard's
  ## `asarray`. A list is what Nim writes in brackets, `[1.0, 2.5]`, or a seq; lists go as deep
  ## as the array has axes. The numbers are copied in. Rows of different lengths fail: an array
  ## is a rectangle.
  ##
  ## After the list comes a dtype, a backend, or both. A number the dtype cannot hold fails, as
  ## in `full`. `like = x` takes both from another array: it is how a function that is given
  ## `x` makes an array to put beside it, wherever `x` lives and whatever it holds.
  ##
  ## ```nim
  ## echo asarray([1.0, 2.5])
  ## echo asarray([1, 2, 3], dtUint8), " ", asarray([1, 2, 3], dtFloat32)
  ## echo asarray([[1, 2, 3], [4, 5, 6]])
  ## echo fails(asarray(@[@[1, 2, 3], @[4, 5]])), " ", fails(asarray([1, 300], dtInt8))
  ## echo backend(asarray([true, false], bkTape))
  ## let x = asarray([0.5, 1.5], dtFloat32, bkTape)
  ## let beside = asarray([10.0, 20.0], like = x)
  ## echo x + beside, " ", dtype(beside), " ", backend(beside)
  ## ```
  ## ```text
  ## [1.0, 2.5]
  ## [1, 2, 3] [1.0, 2.0, 3.0]
  ## [[1, 2, 3], [4, 5, 6]]
  ## true true
  ## bkTape
  ## [10.5, 21.5] dtFloat32 bkTape
  ## ```
  result = arrayOfLists(x, fitted(heldByLists(T), backend), backend)

proc asarray*[T](x: openArray[T]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail, checkedLater.} =
  result = arrayOfLists(x, dtype, backend)

proc asarray*[T](x: openArray[T]; like: Array): Array {.canFail, checkedLater.} =
  result = arrayOfLists(x, dtype(like), backend(like))

proc asarray*(x: float; backend: Backend = defaultBackend): Array {.canFail.} =
  ## One number as an array with no axes: of a float (`float64` unless a dtype is given), of a
  ## whole number (`int64`), of a bool or of a complex number. It is `full([], x)`. An operator and the functions
  ## of two arrays take the number itself: `a + 0.5`, `maximum(a, 0)`. A function of yours that
  ## wants an array is given `asarray(0.5, like = x)`: the dtype and the backend of `x`, so that a
  ## `float32` stays one.
  ##
  ## ```nim
  ## echo asarray(0.5), " ", shape(asarray(0.5)), " ", dtype(asarray(3)), " ", asarray(true)
  ## let x = asarray([1.0, 2.0], dtFloat32)
  ## echo dtype(x * asarray(0.5)), " ", dtype(x * asarray(0.5, like = x))
  ## ```
  ## ```text
  ## 0.5 @[] int64 true
  ## float64 float32
  ## ```
  result = filled(fitted(dtFloat64, backend), @[], scalar(x), backend)

proc asarray*(x: float; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[], scalar(x), backend)

proc asarray*(x: float; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[], scalar(x), backend(like))

proc asarray*(x: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtInt64, backend), @[], scalar(x), backend)

proc asarray*(x: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[], scalar(x), backend)

proc asarray*(x: int; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[], scalar(x), backend(like))

proc asarray*(x: bool; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtBool, @[], scalar(x), backend)

proc asarray*(x: bool; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[], scalar(x), backend)

proc asarray*(x: bool; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[], scalar(x), backend(like))

proc asarray*(x: Complex[float]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtComplex128, backend), @[], scalar(x), backend)

proc asarray*(x: Complex[float]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[], scalar(x), backend)

proc asarray*(x: Complex[float]; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[], scalar(x), backend(like))

proc apart(x: Array): Array {.canFail.} = result = copy(x)
proc holdsDtype(x: Array; d: DType): bool = result = dtype(x) == d

proc asarray*(x: Array): Array =
  ## An array given to `asarray` is that array, not a copy: a procedure can call it on what
  ## it is given. With a dtype it is converted when it has another one; with a backend it is
  ## moved when it is on another one. `copy = true` always makes a new array, and
  ## `copy = false` fails when one would be needed. (The numbers of a seq are always copied.)
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3])
  ## echo sharesMemory(a, asarray(a)), " ", sharesMemory(a, asarray(a, copy = true))
  ## echo asarray(a, dtFloat32), " ", fails(asarray(a, dtFloat32, copy = false))
  ## ```
  ## ```text
  ## true false
  ## [1.0, 2.0, 3.0] true
  ## ```
  result = x

proc asarray*(x: Array; copy: bool): Array {.canFail.} =
  result = x
  if copy: result = apart(x)

proc asarray*(x: Array; dtype: DType): Array {.canFail.} =
  result = astype(x, dtype, copy = false)

proc asarray*(x: Array; dtype: DType; copy: bool): Array {.canFail.} =
  if not copy and not holdsDtype(x, dtype):
    fail("asarray with copy = false: an array of another dtype than " & name(dtype) & " has to be copied")
  result = astype(x, dtype, copy)

proc asarray*(x: Array; backend: Backend): Array {.canFail.} =
  result = to(x, backend)

proc asarray*(x, like: Array): Array {.canFail.} =
  result = astype(to(x, backend(like)), dtype(like), copy = false)

proc zeros*(shape: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array of zeros of a shape: floats (`float64`) unless a dtype is given. The standard's
  ## `zeros`. For one axis, the length is enough: `zeros(3)`.
  ##
  ## ```nim
  ## echo zeros([2, 3])
  ## echo zeros(3, dtInt8)
  ## ```
  ## ```text
  ## [[0.0, 0.0, 0.0], [0.0, 0.0, 0.0]]
  ## [0, 0, 0]
  ## ```
  result = filled(fitted(dtFloat64, backend), @shape, scalar(0), backend)

proc zeros*(shape: openArray[int]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(0), backend)

proc zeros*(shape: openArray[int]; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(0), backend(like))

proc zeros*(n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtFloat64, backend), @[n], scalar(0), backend)

proc zeros*(n: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[n], scalar(0), backend)

proc zeros*(n: int; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[n], scalar(0), backend(like))

proc ones*(shape: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array of ones of a shape: floats (`float64`) unless a dtype is given. The standard's
  ## `ones`.
  ##
  ## ```nim
  ## echo ones([2, 2], dtInt32)
  ## echo ones(3)
  ## ```
  ## ```text
  ## [[1, 1], [1, 1]]
  ## [1.0, 1.0, 1.0]
  ## ```
  result = filled(fitted(dtFloat64, backend), @shape, scalar(1), backend)

proc ones*(shape: openArray[int]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(1), backend)

proc ones*(shape: openArray[int]; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(1), backend(like))

proc ones*(n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtFloat64, backend), @[n], scalar(1), backend)

proc ones*(n: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[n], scalar(1), backend)

proc ones*(n: int; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[n], scalar(1), backend(like))

proc empty*(shape: openArray[int]; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array of a shape to be written to: the standard's `empty`, which promises nothing
  ## about what it holds. NumPy leaves whatever was in memory; here it holds zeros, because
  ## Nim hands out memory zeroed, so it costs what `zeros` costs.
  ##
  ## ```nim
  ## echo shape(empty([2, 3])), " ", dtype(empty(4, dtUint8))
  ## ```
  ## ```text
  ## @[2, 3] dtUint8
  ## ```
  result = filled(fitted(dtFloat64, backend), @shape, scalar(0), backend)

proc empty*(shape: openArray[int]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(0), backend)

proc empty*(shape: openArray[int]; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(0), backend(like))

proc empty*(n: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtFloat64, backend), @[n], scalar(0), backend)

proc empty*(n: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @[n], scalar(0), backend)

proc empty*(n: int; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @[n], scalar(0), backend(like))

proc full*(shape: openArray[int]; fillValue: float; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array of a shape with every element the value given: the standard's `full`. The dtype
  ## follows the value, as in NumPy: a float gives `float64`, a whole number `int64`, a bool
  ## bools. A value that the dtype asked for cannot hold fails.
  ##
  ## ```nim
  ## echo full([2, 2], 2.5), " ", full([3], 7), " ", full([2], true)
  ## echo full([3], 7, dtFloat32), " ", fails(full([3], 300, dtInt8))
  ## ```
  ## ```text
  ## [[2.5, 2.5], [2.5, 2.5]] [7, 7, 7] [true, true]
  ## [7.0, 7.0, 7.0] true
  ## ```
  result = filled(fitted(dtFloat64, backend), @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: float; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: float; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(fillValue), backend(like))

proc full*(shape: openArray[int]; fillValue: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtInt64, backend), @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: int; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(fillValue), backend(like))

proc full*(shape: openArray[int]; fillValue: Complex[float]; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(fitted(dtComplex128, backend), @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: Complex[float]; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: Complex[float]; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(fillValue), backend(like))

proc full*(shape: openArray[int]; fillValue: bool; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtBool, @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: bool; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = filled(dtype, @shape, scalar(fillValue), backend)

proc full*(shape: openArray[int]; fillValue: bool; like: Array): Array {.canFail.} =
  result = filled(dtype(like), @shape, scalar(fillValue), backend(like))

proc zerosLike*(x: Array): Array {.canFail.} =
  ## An array of zeros with the shape, the dtype and the backend of `x`: the standard's
  ## `zeros_like`.
  ##
  ## ```nim
  ## echo zerosLike(asarray([[1, 2], [3, 4]], dtInt8))
  ## ```
  ## ```text
  ## [[0, 0], [0, 0]]
  ## ```
  result = filled(dtype(x), shape(x), scalar(0), backend(x))

proc onesLike*(x: Array): Array {.canFail.} =
  ## An array of ones with the shape, the dtype and the backend of `x`: the standard's
  ## `ones_like`.
  ##
  ## ```nim
  ## echo onesLike(asarray([1.5, 2.5]))
  ## ```
  ## ```text
  ## [1.0, 1.0]
  ## ```
  result = filled(dtype(x), shape(x), scalar(1), backend(x))

proc emptyLike*(x: Array): Array {.canFail.} =
  ## An array to be written to, with the shape, the dtype and the backend of `x`: the
  ## standard's `empty_like`. It holds zeros (see `empty`).
  ##
  ## ```nim
  ## let x = asarray([1, 2, 3], dtInt16)
  ## echo shape(emptyLike(x)), " ", dtype(emptyLike(x))
  ## ```
  ## ```text
  ## @[3] dtInt16
  ## ```
  result = filled(dtype(x), shape(x), scalar(0), backend(x))

proc fullLike*(x: Array; fillValue: float): Array {.canFail.} =
  ## An array with the shape, the dtype and the backend of `x` and every element the value
  ## given: the standard's `full_like`. The value takes the dtype of `x`, and fails if that
  ## cannot hold it.
  ##
  ## ```nim
  ## echo fullLike(asarray([1, 2, 3], dtInt8), 9), " ", fullLike(asarray([1.0, 2.0]), 0.5)
  ## ```
  ## ```text
  ## [9, 9, 9] [0.5, 0.5]
  ## ```
  result = filled(dtype(x), shape(x), scalar(fillValue), backend(x))

proc fullLike*(x: Array; fillValue: int): Array {.canFail.} =
  result = filled(dtype(x), shape(x), scalar(fillValue), backend(x))

proc fullLike*(x: Array; fillValue: Complex[float]): Array {.canFail.} =
  result = filled(dtype(x), shape(x), scalar(fillValue), backend(x))

proc fullLike*(x: Array; fillValue: bool): Array {.canFail.} =
  result = filled(dtype(x), shape(x), scalar(fillValue), backend(x))

# A row of numbers is written in one go, into memory of its length: its last number is known to fit
# before the loop starts, so nothing is checked for each.
when not defined(nimony):
  {.push checks: off.}

proc wholeSteps(start, step, n: int): seq[int64] =
  ## start, start + step, start + 2 * step, ...
  hand(result, unwritten[int64](n))
  let row = rowToWrite(result)
  var k = 0
  while k < n:
    row[k] = int64(start + k * step)
    k = k + 1

proc floatSteps(start, step: float; n: int): seq[float] =
  ## The same for floats: each is one product and one sum, so that no error is carried along.
  hand(result, unwritten[float](n))
  let row = rowToWrite(result)
  var k = 0
  while k < n:
    row[k] = start + float(k) * step
    k = k + 1

when not defined(nimony):
  {.pop.}

proc wholeRange(start, stop, step: int; dtype: DType; backend: Backend): Array {.canFail.} =
  if step == 0: fail("arange with a step of 0")
  var n = 0
  if step > 0 and stop > start: n = (stop - start + step - 1) div step
  if step < 0 and stop < start: n = (start - stop - step - 1) div (-step)
  var v = emptyValues(dtype, @[n])
  if kind(dtype) == dkSigned:
    hand(v.i, wholeSteps(start, step, n))
    return asarray(v, backend)
  var k = 0
  while k < n:
    let x = start + k * step
    case kind(dtype)
    of dkFloat: v.f.add float(x)
    of dkSigned: discard
    of dkBool: v.i.add (if x != 0: 1'i64 else: 0'i64)
    of dkUnsigned:
      if x < 0: fail("arange of " & $x & " into " & name(dtype))
      v.u.add uint64(x)
    of dkComplex:
      v.f.add float(x)
      v.f.add 0.0
    k = k + 1
  result = asarray(v, backend)

proc arange*(start, stop: int; step: int = 1; backend: Backend = defaultBackend): Array {.canFail.} =
  ## Evenly spaced numbers from `start` up to `stop`, which is left out, as Python's `range`:
  ## the standard's `arange`. With one number, from 0 up to it. Whole numbers give `int64`,
  ## floats `float64`. With floats the length is the ceiling of `(stop - start) / step`, and
  ## each element is `start + k * step`, where the step is the one the first two elements
  ## have (NumPy's rule): `linspace` is the safer way to a given number of floats.
  ##
  ## ```nim
  ## echo arange(5), " ", arange(2, 11, 3), " ", arange(5, 0, -1)
  ## echo arange(0.0, 1.0, 0.25)
  ## ```
  ## ```text
  ## [0, 1, 2, 3, 4] [2, 5, 8] [5, 4, 3, 2, 1]
  ## [0.0, 0.25, 0.5, 0.75]
  ## ```
  let d = fitted(dtInt64, backend)
  if d != dtInt64:                          # the ends are the farthest numbers of it
    discard fit(scalar(start), d)
    discard fit(scalar(stop), d)
  result = wholeRange(start, stop, step, d, backend)

proc arange*(start, stop: int; step: int = 1; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = wholeRange(start, stop, step, dtype, backend)

proc arange*(start, stop: int; step: int = 1; like: Array): Array {.canFail.} =
  result = arange(start, stop, step, dtype(like), backend(like))

proc arange*(stop: int; backend: Backend = defaultBackend): Array {.canFail.} =
  result = arange(0, stop, 1, backend)

proc arange*(stop: int; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = arange(0, stop, 1, dtype, backend)

proc arange*(stop: int; like: Array): Array {.canFail.} =
  result = arange(0, stop, 1, dtype(like), backend(like))

proc floatRange(start, stop, step: float; dtype: DType; backend: Backend): Array {.canFail.} =
  if step == 0.0: fail("arange with a step of 0")
  if isComplex(dtype): return astype(floatRange(start, stop, step, realDType(dtype), backend), dtype)
  if kind(dtype) != dkFloat: fail("arange of floats into " & name(dtype) & ": give whole numbers")
  let count = ceil((stop - start) / step)
  var n = 0
  if count > 0.0: n = int(count)
  let single = dtype == dtFloat32
  # NumPy writes the first two elements, takes their difference as the step, and fills the
  # rest with first + k * that step, all in the dtype of the array
  var first = start
  var second = start + step
  if single:
    first = toSingle(first)
    second = toSingle(second)
  var delta = second - first
  if single: delta = toSingle(delta)
  var v = emptyValues(dtype, @[n])
  if single:
    var k = 0
    while k < n:
      v.f.add toSingle(first + toSingle(float(k) * delta))
      k = k + 1
  else: hand(v.f, floatSteps(first, delta, n))
  if n > 0: v.f[0] = first
  if n > 1: v.f[1] = second
  result = asarray(v, backend)

proc arange*(start, stop: float; step: float = 1.0; backend: Backend = defaultBackend): Array {.canFail.} =
  result = floatRange(start, stop, step, fitted(dtFloat64, backend), backend)

proc arange*(start, stop: float; step: float = 1.0; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = floatRange(start, stop, step, dtype, backend)

proc arange*(start, stop: float; step: float = 1.0; like: Array): Array {.canFail.} =
  result = arange(start, stop, step, dtype(like), backend(like))

proc arange*(stop: float; backend: Backend = defaultBackend): Array {.canFail.} =
  result = arange(0.0, stop, 1.0, backend)

proc arange*(stop: float; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = arange(0.0, stop, 1.0, dtype, backend)

proc arange*(stop: float; like: Array): Array {.canFail.} =
  result = arange(0.0, stop, 1.0, dtype(like), backend(like))

proc evenly(start, stop: float; num: int; endpoint: bool; dtype: DType; backend: Backend): Array {.canFail.} =
  if num < 0: fail("linspace of " & $num & " numbers")
  if isComplex(dtype): return astype(evenly(start, stop, num, endpoint, realDType(dtype), backend), dtype)
  if dtype == dtBool: fail("linspace into " & name(dtype) & " is not here")
  let parts = (if endpoint: num - 1 else: num)
  let delta = stop - start
  var v = emptyValues(dtype, @[num])
  let even = (if parts > 0: delta / float(parts) else: 0.0)
  if kind(dtype) == dkFloat and even != 0.0:
    hand(v.f, floatSteps(start, even, num))
    if endpoint and num > 1: v.f[num - 1] = stop
    return asarray(v, backend)
  var k = 0
  while k < num:
    var y = 0.0
    if parts > 0:
      let step = delta / float(parts)
      if step == 0.0: y = float(k) / float(parts) * delta + start
      else: y = float(k) * step + start
    else: y = float(k) * delta + start
    if endpoint and num > 1 and k == num - 1: y = stop
    case kind(dtype)
    of dkFloat: v.f.add y
    of dkSigned: v.i.add int64(floor(y))
    of dkUnsigned:
      if y < 0.0: fail("linspace of " & $y & " into " & name(dtype))
      v.u.add uint64(floor(y))
    of dkBool, dkComplex: discard
    k = k + 1
  result = asarray(v, backend)

proc linspace*(start, stop: float; num: int; endpoint: bool = true; backend: Backend = defaultBackend): Array {.canFail.} =
  ## `num` evenly spaced numbers from `start` to `stop`, both included: the standard's
  ## `linspace`. With `endpoint = false` the last one is left out, and the step is
  ## `(stop - start) / num`. The last element is exactly `stop`.
  ##
  ## ```nim
  ## echo linspace(0.0, 1.0, 5)
  ## echo linspace(0.0, 1.0, 5, endpoint = false)
  ## ```
  ## ```text
  ## [0.0, 0.25, 0.5, 0.75, 1.0]
  ## [0.0, 0.2, 0.4, 0.6000000000000001, 0.8]
  ## ```
  result = evenly(start, stop, num, endpoint, fitted(dtFloat64, backend), backend)

proc linspace*(start, stop: float; num: int; endpoint: bool = true; dtype: DType;
               backend: Backend = defaultBackend): Array {.canFail.} =
  result = evenly(start, stop, num, endpoint, dtype, backend)

proc linspace*(start, stop: float; num: int; endpoint: bool = true; like: Array): Array {.canFail.} =
  result = linspace(start, stop, num, endpoint, dtype(like), backend(like))

proc diagonalOfOnes(nRows, nCols, k: int; dtype: DType; backend: Backend): Array {.canFail.} =
  let columns = (if nCols == unset: nRows else: nCols)
  if nRows < 0 or columns < 0: fail("eye of " & $nRows & " rows and " & $columns & " columns")
  # row r has its one in the column r + k
  let ones = reshape(arange(k, k + nRows, backend = backend), @[nRows, 1])
  result = astype(equal(ones, arange(columns, backend = backend)), dtype)

proc eye*(nRows: int; nCols: int = unset; k: int = 0; backend: Backend = defaultBackend): Array {.canFail.} =
  ## A table of zeros with ones on a diagonal: the identity matrix, when it is square. The
  ## standard's `eye`. With `k` the diagonal is moved: up and to the right by `k`, down when it
  ## is negative.
  ##
  ## ```nim
  ## echo eye(3, dtype = dtInt64)
  ## echo eye(2, 4, k = 1, dtype = dtInt64)
  ## ```
  ## ```text
  ## [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
  ## [[0, 1, 0, 0], [0, 0, 1, 0]]
  ## ```
  result = diagonalOfOnes(nRows, nCols, k, fitted(dtFloat64, backend), backend)

proc eye*(nRows: int; nCols: int = unset; k: int = 0; dtype: DType; backend: Backend = defaultBackend): Array {.canFail.} =
  result = diagonalOfOnes(nRows, nCols, k, dtype, backend)

proc eye*(nRows: int; nCols: int = unset; k: int = 0; like: Array): Array {.canFail.} =
  result = eye(nRows, nCols, k, dtype(like), backend(like))

proc triangle(x: Array; k: int; lower: bool): Array {.canFail.} =
  ## `x` where the column minus the row is at most `k` (or at least), and zeros elsewhere.
  let s = shape(x)
  if s.len < 2:
    fail((if lower: "tril" else: "triu") & " of an array with " & $s.len & " axes: it takes at least two")
  let on = backend(x)
  let edge = reshape(arange(k, k + s[s.len - 2], backend = on), @[s[s.len - 2], 1])
  let column = arange(s[s.len - 1], backend = on)
  let keep = (if lower: lessEqual(column, edge) else: greaterEqual(column, edge))
  result = select(keep, x, filled(dtype(x), @[], scalar(0), on))

proc tril*(x: Array; k: int = 0): Array {.canFail.} =
  ## The lower triangle: the elements on the diagonal and below it, and zeros above. The
  ## standard's `tril`. With `k` the diagonal kept last is another one: `k = -1` leaves the
  ## main one out. With more than two axes, each table of the last two.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6], [7, 8, 9]])
  ## echo tril(a), " ", tril(a, k = -1)
  ## ```
  ## ```text
  ## [[1, 0, 0], [4, 5, 0], [7, 8, 9]] [[0, 0, 0], [4, 0, 0], [7, 8, 0]]
  ## ```
  result = triangle(x, k, true)

proc triu*(x: Array; k: int = 0): Array {.canFail.} =
  ## The upper triangle: the elements on the diagonal and above it, and zeros below. The
  ## standard's `triu`. `k = 1` leaves the main diagonal out.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6], [7, 8, 9]])
  ## echo triu(a), " ", triu(a, k = 1)
  ## ```
  ## ```text
  ## [[1, 2, 3], [0, 5, 6], [0, 0, 9]] [[0, 2, 3], [0, 0, 6], [0, 0, 0]]
  ## ```
  result = triangle(x, k, false)

proc meshgrid*(arrays: openArray[Array]; indexing: string = "xy"): seq[Array] {.canFail.} =
  ## The coordinates of every point of a grid, one array for each axis: the standard's
  ## `meshgrid`. From the places along x and along y it gives the x and the y of each point.
  ## With `"xy"` the first array runs along the columns, as x does in a picture; with `"ij"`
  ## the first runs along the rows, as an index does. Each answer is a new array. A formula
  ## often needs no grid: `x[newaxis, _]` and `y[_, newaxis]` broadcast, and hold less.
  ##
  ## ```nim
  ## let grid = meshgrid([asarray([1, 2, 3]), asarray([10, 20])])
  ## echo grid[0], " ", grid[1]
  ## echo grid[0] + grid[1]
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] [[10, 10, 10], [20, 20, 20]]
  ## [[11, 12, 13], [21, 22, 23]]
  ## ```
  if indexing != "xy" and indexing != "ij":
    fail("indexing is \"xy\" or \"ij\", not \"" & indexing & "\"")
  let n = arrays.len
  var full = newSeq[int](n)
  var along = newSeq[int](n)               # the axis each array runs along
  var k = 0
  while k < n:
    along[k] = k
    if indexing == "xy" and n >= 2 and k < 2: along[k] = 1 - k
    full[along[k]] = size(shape(arrays[k]))
    k = k + 1
  result = @[]
  k = 0
  while k < n:
    var one = newSeq[int](n)
    var a = 0
    while a < n:
      one[a] = (if a == along[k]: full[a] else: 1)
      a = a + 1
    result.add copy(broadcastTo(reshape(arrays[k], one), full))
    k = k + 1

# ---- Back to Nim

proc toFloats*(x: Array): seq[float] {.canFail.} =
  ## The numbers of the array as a seq of Nim floats, in reading order, whatever its dtype
  ## and shape. Going back to a seq is one call, as coming from one is.
  ##
  ## ```nim
  ## echo toFloats(asarray([[1, 2], [3, 4]]))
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
  of dkComplex: fail(castRefusal(v.dtype, dtFloat64))

proc toComplexes*(x: Array): seq[Complex[float]] {.canFail.} =
  ## The elements as a flat seq of complex numbers, in reading order; a real number has nothing
  ## in its imaginary part.
  ##
  ## ```nim
  ## echo toComplexes(asarray([1 + 2'j, 3 - 4'j]))
  ## ```
  ## ```text
  ## @[1.0+2.0j, 3.0-4.0j]
  ## ```
  result = @[]
  if isComplex(dtype(x)):
    let v = values(x)
    var k = 0
    while k < len(v):
      result.add complex(v.f[2 * k], v.f[2 * k + 1])
      k = k + 1
  else:
    for e in toFloats(x): result.add complex(e, 0.0)

proc toInts*(x: Array): seq[int] {.canFail.} =
  ## The numbers of an array of integers or of bools as a seq of Nim ints, in reading order.
  ## Fails for an array of floats: say how to round first.
  ##
  ## ```nim
  ## echo toInts(asarray([1, 2, 3], dtUint8)), " ", fails(toInts(asarray([1.5])))
  ## ```
  ## ```text
  ## @[1, 2, 3] true
  ## ```
  let v = values(x)
  result = @[]
  case kind(v.dtype)
  of dkBool, dkSigned:
    for e in v.i: result.add toInt(Scalar(dtype: dtInt64, f: 0.0, im: 0.0, i: e, u: 0'u64))
  of dkUnsigned:
    for e in v.u: result.add toInt(Scalar(dtype: dtUint64, f: 0.0, im: 0.0, i: 0'i64, u: e))
  of dkFloat, dkComplex: fail("toInts of an array of " & name(v.dtype))

proc toBools*(x: Array): seq[bool] {.canFail.} =
  ## The elements of an array of bools as a seq of Nim bools, in reading order.
  ##
  ## ```nim
  ## echo toBools(less(asarray([1, 5]), asarray([3, 3])))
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
  ## echo toRows(asarray([[1, 2], [3, 4]]))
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

proc oneElement(x: Array; what: string): Scalar {.canFail.} =
  if size(shape(x)) != 1:
    fail(what & " of an array of shape " & shapeText(shape(x)) & ": it reads an array of one element")
  let v = values(x)
  result = Scalar(dtype: v.dtype, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  case kind(v.dtype)
  of dkFloat: result.f = v.f[0]
  of dkBool, dkSigned: result.i = v.i[0]
  of dkUnsigned: result.u = v.u[0]
  of dkComplex:
    result.f = v.f[0]
    result.im = v.f[1]

proc toFloat*(x: Array): float {.canFail.} =
  ## The one element of an array, as a Nim `float`: Python's `float(a)`. For an array with no
  ## axes, which is what `a[1, 2]` gives, or any array of one element; fails on the others.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]])
  ## echo toFloat(a[1, 0]) / 2.0, " ", toFloat(sum(a))
  ## ```
  ## ```text
  ## 1.5 10.0
  ## ```
  result = toFloat(oneElement(x, "toFloat"))

proc toComplex*(x: Array): Complex[float] {.canFail.} =
  ## An array of one element as a complex number: the standard's `__complex__`.
  ##
  ## ```nim
  ## let z = asarray([1 + 2'j, 3 - 4'j])
  ## echo toComplex(sum(z)), " ", toComplex(z[0]) * 2
  ## ```
  ## ```text
  ## 4.0-2.0j 2.0+4.0j
  ## ```
  result = toComplex(oneElement(x, "toComplex"))

proc toInt*(x: Array): int {.canFail.} =
  ## The one element of an array, as a Nim `int`: Python's `int(a)`. Fails for a float that
  ## is not a whole number, and on an array of more than one element.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]])
  ## echo toInt(a[1, 0]) + 1, " ", toInt(max(a))
  ## ```
  ## ```text
  ## 4 4
  ## ```
  result = toInt(oneElement(x, "toInt"))

proc toBool*(x: Array): bool {.canFail.} =
  ## The one element of an array, as a Nim `bool`: Python's `bool(a)`. An `if` needs one
  ## answer, so a comparison of arrays goes through `all` or `any` first.
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3])
  ## if toBool(all(a < 5)): echo "all below 5"
  ## echo toBool(any(a == 7))
  ## ```
  ## ```text
  ## all below 5
  ## false
  ## ```
  result = toBool(oneElement(x, "toBool"))

# ---- The array object

proc ndim*(x: Array): int =
  ## How many axes the array has: the standard's `ndim` attribute.
  ##
  ## ```nim
  ## echo ndim(asarray([[1, 2], [3, 4]]))
  ## ```
  ## ```text
  ## 2
  ## ```
  result = shape(x).len

proc size*(x: Array): int =
  ## How many elements the array has: the standard's `size` attribute.
  ##
  ## ```nim
  ## echo size(asarray([[1, 2, 3], [4, 5, 6]]))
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
  ## echo matrixTranspose(asarray([[1, 2, 3], [4, 5, 6]]))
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

proc mT*(x: Array): Array {.canFail.} =
  ## `matrixTranspose(x)`, written after the array as the standard's attribute `mT`: the last
  ## two axes swapped. A view.
  ##
  ## ```nim
  ## echo asarray([[1, 2, 3], [4, 5, 6]]).mT
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]]
  ## ```
  result = matrixTranspose(x)

proc T*(x: Array): Array {.canFail.} =
  ## The transpose of a table, written after the array as in NumPy: `x.T`. A view. The
  ## standard's attribute `T`, which is for arrays of two axes only: any other number fails
  ## (NumPy reverses all the axes instead; `mT` and `permuteDims` say which axes are meant).
  ##
  ## ```nim
  ## let x = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo x.T, " ", x.T.matmul(x.T.T), " ", fails(asarray([1, 2]).T)
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]] [[17, 22, 27], [22, 29, 36], [27, 36, 45]] true
  ## ```
  if ndim(x) != 2:
    fail("T of an array with " & $ndim(x) & " axes: it is for a table, two axes; use mT or permuteDims")
  result = matrixTranspose(x)

proc expandDims*(x: Array; axis: int = 0): Array {.canFail.} =
  ## The array with one more axis, of length 1, at the position given: the standard's
  ## `expand_dims`. A view. It is how a row becomes a table of one row, or of one column.
  ##
  ## ```nim
  ## let row = asarray([1, 2, 3])
  ## echo expandDims(row), " ", expandDims(row, 1)
  ## ```
  ## ```text
  ## [[1, 2, 3]] [[1], [2], [3]]
  ## ```
  var shape = shape(x)
  let at = axisIndex(axis, shape.len + 1)
  var target: seq[int] = @[]
  var k = 0
  while k <= shape.len:
    if k == at: target.add 1
    if k < shape.len: target.add shape[k]
    k = k + 1
  result = reshape(x, target)

proc squeeze*(x: Array; axis: int): Array {.canFail.} =
  ## The array without an axis of length 1: the standard's `squeeze`. A view. With a slice
  ## of one item, it is how a table gives one row: `squeeze(slice(table, 0, 1, 2), 0)`.
  ##
  ## ```nim
  ## let table = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo squeeze(slice(table, 0, 1, 2), 0)
  ## ```
  ## ```text
  ## [4, 5, 6]
  ## ```
  let shape = shape(x)
  let at = axisIndex(axis, shape.len)
  if shape[at] != 1: fail("squeeze of an axis of length " & $shape[at] & ": it takes one of length 1")
  var target: seq[int] = @[]
  var k = 0
  while k < shape.len:
    if k != at: target.add shape[k]
    k = k + 1
  result = reshape(x, target)

proc flip*(x: Array): Array {.canFail.} =
  ## The array read backwards, along every axis, or along the one or the ones given: the
  ## standard's `flip`. A view: the stride of the axis changes sign.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo flip(a)
  ## echo flip(a, 1), " ", flip(a, [0, 1])
  ## ```
  ## ```text
  ## [[6, 5, 4], [3, 2, 1]]
  ## [[3, 2, 1], [6, 5, 4]] [[6, 5, 4], [3, 2, 1]]
  ## ```
  result = x
  var k = 0
  let n = ndim(x)
  while k < n:
    result = slice(result, k, step = -1)
    k = k + 1

proc flip*(x: Array; axis: int): Array {.canFail.} =
  result = slice(x, axis, step = -1)

proc flip*(x: Array; axis: openArray[int]): Array {.canFail.} =
  let marks = axesOf(axis, ndim(x))
  result = x
  var k = 0
  while k < marks.len:
    if marks[k]: result = slice(result, k, step = -1)
    k = k + 1

proc moveaxis*(x: Array; source, destination: openArray[int]): Array {.canFail.} =
  ## Some axes moved to other places, the others staying in their order: the standard's
  ## `moveaxis`. A view. It says less than `permuteDims`, which names every axis: pictures kept
  ## as (picture, row, column, colour) become (picture, colour, row, column) with
  ## `moveaxis(x, 3, 1)`.
  ##
  ## ```nim
  ## let x = zeros([10, 32, 48, 3])
  ## echo shape(moveaxis(x, 3, 1)), " ", shape(moveaxis(x, [0, 1], [-1, -2]))
  ## ```
  ## ```text
  ## @[10, 3, 32, 48] @[48, 3, 32, 10]
  ## ```
  if source.len != destination.len:
    fail("moveaxis of " & $source.len & " axes to " & $destination.len & " places")
  let n = ndim(x)
  let moved = axesOf(source, n)
  let taken = axesOf(destination, n)
  var axes = newSeq[int](n)
  var k = 0
  while k < source.len:
    axes[axisIndex(destination[k], n)] = axisIndex(source[k], n)
    k = k + 1
  var free = 0                             # the next place no axis was moved to
  k = 0
  while k < n:
    if not moved[k]:
      while taken[free]: free = free + 1
      axes[free] = k
      free = free + 1
    k = k + 1
  result = permuteDims(x, axes)

proc moveaxis*(x: Array; source, destination: int): Array {.canFail.} =
  result = moveaxis(x, @[source], @[destination])

proc roll*(x: Array; shift, axis: int): Array {.canFail.} =
  ## The elements moved along an axis, and those pushed out at one end back in at the other:
  ## the standard's `roll`. A positive shift moves towards the end. Without an axis the array
  ## is read as one row, moved, and given its shape again. With several axes each has its
  ## shift, or one is for all. A new array: two slices, joined the other way round.
  ##
  ## ```nim
  ## echo roll(arange(5), 1), " ", roll(arange(5), -2)
  ## let a = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo roll(a, 1, axis = 1), " ", roll(a, [1, 1], axis = [0, 1])
  ## ```
  ## ```text
  ## [4, 0, 1, 2, 3] [2, 3, 4, 0, 1]
  ## [[3, 1, 2], [6, 4, 5]] [[6, 4, 5], [3, 1, 2]]
  ## ```
  let at = axisIndex(axis, ndim(x))
  let n = shape(x)[at]
  if n == 0: result = copy(x)
  else:
    var s = shift mod n
    if s < 0: s = s + n
    # the third part is empty: it is there to say how `x` lies in memory when the other two
    # are of one item, so that the answer lies the same way, as NumPy's does
    result = join([slice(x, at, n - s), slice(x, at, 0, n - s), slice(x, at, 0, 0)], at)

proc roll*(x: Array; shift: int): Array {.canFail.} =
  result = reshape(roll(reshape(x, @[size(x)]), shift, 0), shape(x))

proc roll*(x: Array; shift, axis: openArray[int]): Array {.canFail.} =
  if shift.len != axis.len and shift.len != 1:
    fail("roll by " & $shift.len & " shifts along " & $axis.len & " axes")
  if axis.len == 0: result = copy(x)
  else: result = x
  var k = 0
  while k < axis.len:
    result = roll(result, (if shift.len == 1: shift[0] else: shift[k]), axis[k])
    k = k + 1

proc roll*(x: Array; shift: int; axis: openArray[int]): Array {.canFail.} =
  result = roll(x, @[shift], axis)

# ---- Reductions
#
# Each folds axes away: all of them, the one given (`axis = 0`), or the ones given
# (`axis = @[0, 2]`). With `keepdims` the axes stay, with a length of 1, so that the answer
# still broadcasts against the array.

proc everyAxis(x: Array): seq[int] =
  result = @[]
  var k = 0
  while k < shape(x).len:
    result.add k
    k = k + 1

proc foldAs(op: ReduceOp; x: Array; axes: seq[int]; dtype: DType; keepdims: bool): Array {.canFail.} =
  ## A sum or a product computed in a dtype: the numbers are cast first, then folded.
  # NumPy casts the numbers 8192 at a time, and adds each part on its own: for floats the order
  # of the additions is in the last bits. An array of more, summed whole, is cut the same way
  const part = 8192
  let n = size(x)
  if op == rSum and kind(dtype) == dkFloat and dtype(x) != dtype and n > part and axes.len == ndim(x):
    let row = reshape(x, @[-1])
    var start = 0
    result = filled(dtype, @[], scalar(0.0), backend(x))
    while start < n:
      let numbers = astype(slice(row, 0, start, min(start + part, n)), dtype)
      result = add(result, reduce(op, numbers, @[0], false))
      start = start + part
    if keepdims:
      var ones: seq[int] = @[]
      for a in axes: ones.add 1
      result = reshape(result, ones)
  else:
    # a small integer is folded as an int64 and cast back: it wraps around to the same number
    result = astype(reduce(op, astype(x, dtype, copy = false), axes, keepdims), dtype, copy = false)

proc sum*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## The sum of the elements: of all of them, or along the axis or the axes given, and
  ## `keepdims` keeps those axes with a length of 1. The standard's `sum`. Small integers are
  ## added as `int64` (unsigned ones as `uint64`), as in NumPy, so the sum does not wrap
  ## around. Floats are added in NumPy's order, in pairs, and have its bits. With `dtype` the
  ## numbers are cast to it first, and the sum is of that dtype: `dtype = dtFloat64` adds an
  ## array of `float32` with less rounding.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo sum(a), " ", sum(a, axis = 0), " ", sum(a, axis = 1, keepdims = true)
  ## let small = asarray([100, 100], dtInt8)
  ## echo sum(small), " ", dtype(sum(small)), " ", sum(small, dtype = dtInt8)
  ## ```
  ## ```text
  ## 21 [5, 7, 9] [[6], [15]]
  ## 200 dtInt64 -56
  ## ```
  result = reduce(rSum, x, everyAxis(x), keepdims)

proc sum*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rSum, x, @[axis], keepdims)

proc sum*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rSum, x, @axis, keepdims)

proc sum*(x: Array; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rSum, x, everyAxis(x), dtype, keepdims)

proc sum*(x: Array; axis: int; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rSum, x, @[axis], dtype, keepdims)

proc sum*(x: Array; axis: openArray[int]; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rSum, x, @axis, dtype, keepdims)

proc prod*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## The product of the elements: of all of them, or along the axis or the axes given. The
  ## standard's `prod`. The dtype is the one `sum` has, unless `dtype` gives
  ## another, which the numbers are cast to first. The product of no element is 1.
  ##
  ## ```nim
  ## echo prod(asarray([[1, 2, 3], [4, 5, 6]]), axis = 1), " ", prod(asarray([2.0, 0.5]))
  ## ```
  ## ```text
  ## [6, 120] 1.0
  ## ```
  result = reduce(rProd, x, everyAxis(x), keepdims)

proc prod*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rProd, x, @[axis], keepdims)

proc prod*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rProd, x, @axis, keepdims)

proc prod*(x: Array; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rProd, x, everyAxis(x), dtype, keepdims)

proc prod*(x: Array; axis: int; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rProd, x, @[axis], dtype, keepdims)

proc prod*(x: Array; axis: openArray[int]; dtype: DType; keepdims: bool = false): Array {.canFail.} =
  result = foldAs(rProd, x, @axis, dtype, keepdims)

proc max*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## The largest element: of all of them, or along the axis or the axes given. The standard's
  ## `max`. A NaN among floats gives a NaN, as in NumPy. Fails for an array with no element.
  ##
  ## ```nim
  ## let a = asarray([[1, 7, 3], [4, 5, 6]])
  ## echo max(a), " ", max(a, axis = 0), " ", fails(max(zeros(0)))
  ## ```
  ## ```text
  ## 7 [4, 7, 6] true
  ## ```
  result = reduce(rMax, x, everyAxis(x), keepdims)

proc max*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rMax, x, @[axis], keepdims)

proc max*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rMax, x, @axis, keepdims)

proc min*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## The smallest element: of all of them, or along the axis or the axes given. The
  ## standard's `min`. A NaN among floats gives a NaN. Fails for an array with no element.
  ##
  ## ```nim
  ## let a = asarray([[1, 7, 3], [4, 5, 6]])
  ## echo min(a), " ", min(a, axis = 1)
  ## ```
  ## ```text
  ## 1 [1, 4]
  ## ```
  result = reduce(rMin, x, everyAxis(x), keepdims)

proc min*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rMin, x, @[axis], keepdims)

proc min*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rMin, x, @axis, keepdims)

proc any*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## Whether one element at least is true (or is not zero): for all of them, or along the
  ## axis or the axes given. The standard's `any`. False for an array with no element.
  ##
  ## ```nim
  ## let a = asarray([[0, 0, 3], [0, 0, 0]])
  ## echo any(a), " ", any(a, axis = 1)
  ## ```
  ## ```text
  ## true [true, false]
  ## ```
  result = reduce(rAny, x, everyAxis(x), keepdims)

proc any*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rAny, x, @[axis], keepdims)

proc any*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rAny, x, @axis, keepdims)

proc all*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## Whether every element is true (or is not zero): for all of them, or along the axis or
  ## the axes given. The standard's `all`. True for an array with no element.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 0, 6]])
  ## echo all(a), " ", all(a, axis = 0)
  ## ```
  ## ```text
  ## false [true, false, true]
  ## ```
  result = reduce(rAll, x, everyAxis(x), keepdims)

proc all*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rAll, x, @[axis], keepdims)

proc all*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rAll, x, @axis, keepdims)

proc countAlong(x: Array; axes: seq[int]): int {.canFail.} =
  ## How many elements a reduction over the axes takes for each number it gives.
  let marks = axesOf(axes, shape(x).len)
  result = 1
  var k = 0
  while k < marks.len:
    if marks[k]: result = result * shape(x)[k]
    k = k + 1

proc meanOf(x: Array; axes: seq[int]; keepdims: bool): Array {.canFail.} =
  ## The sum over the axes, divided by how many elements each sum added.
  var y = x
  if not isRealFloat(dtype(x)) and not isComplex(dtype(x)): y = astype(x, fitted(dtFloat64, backend(x)), copy = false)
  let count = countAlong(x, axes)
  let total = reduce(rSum, y, axes, keepdims)
  if dtype(y) == dtComplex64:
    # NumPy divides by a 64-bit integer, so in complex128
    let kept = fitted(dtComplex128, backend(x))
    let wide = astype(total, kept)
    return astype(divide(wide, filled(kept, @[], scalar(float(count)), backend(x))), dtComplex64)
  result = divide(total, filled(dtype(y), @[], scalar(float(count)), backend(x)))

proc mean*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## The mean of the elements: their sum divided by how many they are, for all of them or
  ## along the axis or the axes given. The standard's `mean`. Floats keep their dtype;
  ## integers and bools give a `float64`, as in NumPy (the standard leaves them out). The
  ## mean of no element is a NaN.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo mean(a), " ", mean(a, axis = 0), " ", mean(asarray([true, false]))
  ## ```
  ## ```text
  ## 3.5 [2.5, 3.5, 4.5] 0.5
  ## ```
  result = meanOf(x, everyAxis(x), keepdims)

proc mean*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = meanOf(x, @[axis], keepdims)

proc mean*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = meanOf(x, @axis, keepdims)

proc varianceOf(x: Array; axes: seq[int]; correction: float; keepdims: bool): Array {.canFail.} =
  ## The sum of the squares of what is left when the mean is taken away, divided by how many
  ## elements there are less the correction (by zero when the correction is larger).
  var y = x
  if not isRealFloat(dtype(x)) and not isComplex(dtype(x)): y = astype(x, fitted(dtFloat64, backend(x)), copy = false)
  let d = subtract(y, meanOf(y, axes, true))
  # of a complex number the square of the distance from the mean, which is a real number
  let squares = (if isComplex(dtype(y)): add(square(real(d)), square(imag(d))) else: multiply(d, d))
  let total = reduce(rSum, squares, axes, keepdims)
  var count = float(countAlong(x, axes)) - correction
  if count < 0.0: count = 0.0
  result = divide(total, filled(dtype(total), @[], scalar(count), backend(x)))

proc variance*(x: Array; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  ## The variance of the elements: the mean of the squares of their distances from the mean,
  ## for all of them or along the axis or the axes given. It is the standard's `var`, under
  ## another name because `var` is a word of Nim's (decision 0045). Floats keep their dtype;
  ## integers and bools give a `float64`, as in NumPy.
  ##
  ## The sum of the squares is divided by `n - correction`. The correction is 0 unless another
  ## is given, as in the standard and in NumPy, which also calls it `ddof`; with 1 it is the
  ## variance estimated from a sample, which is what pandas, R and Arraymancer give.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 6.0]])
  ## echo variance(a), " ", variance(a, axis = 0), " ", variance(a, axis = 0, correction = 1.0)
  ## ```
  ## ```text
  ## 3.5 [1.0, 4.0] [2.0, 8.0]
  ## ```
  result = varianceOf(x, everyAxis(x), correction, keepdims)

proc variance*(x: Array; axis: int; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  result = varianceOf(x, @[axis], correction, keepdims)

proc variance*(x: Array; axis: openArray[int]; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  result = varianceOf(x, @axis, correction, keepdims)

proc std*(x: Array; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  ## The standard deviation of the elements: the square root of their `variance`, for all of
  ## them or along the axis or the axes given. The standard's `std`. The correction is
  ## `variance`'s: 0 unless another is given, 1 for the estimate from a sample.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 6.0]])
  ## echo std(a, axis = 0), " ", std(asarray([2, 4, 4, 4, 5, 5, 7, 9]))
  ## ```
  ## ```text
  ## [1.0, 2.0] 2.0
  ## ```
  result = sqrt(varianceOf(x, everyAxis(x), correction, keepdims))

proc std*(x: Array; axis: int; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  result = sqrt(varianceOf(x, @[axis], correction, keepdims))

proc std*(x: Array; axis: openArray[int]; correction: float = 0.0; keepdims: bool = false): Array {.canFail.} =
  result = sqrt(varianceOf(x, @axis, correction, keepdims))

proc countNonzero*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## How many elements are not zero (or are true), as an `int64`: of all of them, or along
  ## the axis or the axes given. The standard's `count_nonzero`.
  ##
  ## ```nim
  ## let a = asarray([[0, 2, 0], [4, 5, 0]])
  ## echo countNonzero(a), " ", countNonzero(a, axis = 0)
  ## ```
  ## ```text
  ## 3 [1, 2, 0]
  ## ```
  result = reduce(rSum, astype(x, dtBool, copy = false), everyAxis(x), keepdims)

proc countNonzero*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rSum, astype(x, dtBool, copy = false), @[axis], keepdims)

proc countNonzero*(x: Array; axis: openArray[int]; keepdims: bool = false): Array {.canFail.} =
  result = reduce(rSum, astype(x, dtBool, copy = false), @axis, keepdims)

# ---- Running totals and differences

proc withInitial(op: ReduceOp; total: Array; axis: int): Array {.canFail.} =
  var first = shape(total)
  first[axisIndex(axis, first.len)] = 1
  result = join([filled(dtype(total), first, scalar(if op == rSum: 0 else: 1), backend(total)), total], axis)

proc cumulativeSum*(x: Array; axis: int; includeInitial: bool = false): Array {.canFail.} =
  ## The running total along an axis: each element is the sum of the elements up to it. The
  ## standard's `cumulative_sum` (NumPy's older name is `cumsum`). An array with one axis
  ## needs no `axis`. With `includeInitial` the answer starts with a 0 and is one longer. The
  ## dtype is the one `sum` has. Added in order, as NumPy does here.
  ##
  ## ```nim
  ## echo cumulativeSum(asarray([1, 2, 3, 4])), " ", cumulativeSum(asarray([1, 2, 3]), includeInitial = true)
  ## echo cumulativeSum(asarray([[1, 2], [3, 4]]), axis = 1)
  ## ```
  ## ```text
  ## [1, 3, 6, 10] [0, 1, 3, 6]
  ## [[1, 3], [3, 7]]
  ## ```
  result = scan(rSum, x, axis)
  if includeInitial: result = withInitial(rSum, result, axis)

proc cumulativeSum*(x: Array; includeInitial: bool = false): Array {.canFail.} =
  if shape(x).len != 1:
    fail("cumulativeSum of an array with " & $shape(x).len & " axes: say along which, with axis")
  result = cumulativeSum(x, 0, includeInitial)

proc cumulativeProd*(x: Array; axis: int; includeInitial: bool = false): Array {.canFail.} =
  ## The running product along an axis: each element is the product of the elements up to
  ## it. The standard's `cumulative_prod`. With `includeInitial` the answer starts with a 1.
  ##
  ## ```nim
  ## echo cumulativeProd(asarray([1, 2, 3, 4])), " ", cumulativeProd(asarray([2.0, 0.5]), includeInitial = true)
  ## ```
  ## ```text
  ## [1, 2, 6, 24] [1.0, 2.0, 1.0]
  ## ```
  result = scan(rProd, x, axis)
  if includeInitial: result = withInitial(rProd, result, axis)

proc cumulativeProd*(x: Array; includeInitial: bool = false): Array {.canFail.} =
  if shape(x).len != 1:
    fail("cumulativeProd of an array with " & $shape(x).len & " axes: say along which, with axis")
  result = cumulativeProd(x, 0, includeInitial)

proc diff*(x: Array; axis: int = -1; n: int = 1): Array {.canFail.} =
  ## The difference between each element and the one before it, along an axis (the last
  ## one, unless another is given): the answer is one shorter. The standard's `diff`. With
  ## `n`, the difference is taken `n` times. It is written with two slices and a
  ## subtraction: the array without its first element, minus the array without its last.
  ##
  ## ```nim
  ## echo diff(asarray([1, 4, 9, 16])), " ", diff(asarray([1, 4, 9, 16]), n = 2)
  ## echo diff(asarray([[1, 2], [10, 20]]), axis = 0)
  ## ```
  ## ```text
  ## [3, 5, 7] [2, 2]
  ## [[9, 18]]
  ## ```
  if n < 0: fail("diff taken " & $n & " times")
  if dtype(x) == dtBool: fail("diff is not here for bool")
  result = x
  var k = 0
  while k < n:
    result = subtract(slice(result, axis, 1), slice(result, axis, stop = -1))
    k = k + 1

# ---- Joining and repeating

proc concat*(arrays: openArray[Array]; axis: int = 0): Array {.canFail.} =
  ## The arrays one after the other along an axis (the first, unless another is given), in a
  ## new array: the standard's `concat` (NumPy's older name is `concatenate`). Their lengths
  ## along the other axes are the same, and the answer has the dtype that holds them all.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]])
  ## echo concat([a, a]), " ", concat([a, a], axis = 1)
  ## echo concat([asarray([1, 2]), asarray([0.5])])
  ## ```
  ## ```text
  ## [[1, 2], [3, 4], [1, 2], [3, 4]] [[1, 2, 1, 2], [3, 4, 3, 4]]
  ## [1.0, 2.0, 0.5]
  ## ```
  if arrays.len == 0: fail("concat of no array")
  var dtypes: seq[DType] = @[]
  for a in arrays: dtypes.add dtype(a)
  let t = fitted(resultType(dtypes), backend(arrays[0]))
  var parts: seq[Array] = @[]
  for a in arrays: parts.add astype(a, t, copy = false)
  result = join(parts, axis)

proc stack*(arrays: openArray[Array]; axis: int = 0): Array {.canFail.} =
  ## The arrays, all of one shape, along a new axis: two rows become a table of two rows
  ## (or, with `axis = 1`, of two columns). The standard's `stack`. Each array is given the
  ## new axis with a reshape, then they are joined along it.
  ##
  ## ```nim
  ## let r = asarray([1, 2, 3])
  ## echo stack([r, r]), " ", stack([r, r], axis = 1)
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] [[1, 1], [2, 2], [3, 3]]
  ## ```
  if arrays.len == 0: fail("stack of no array")
  let at = axisIndex(axis, shape(arrays[0]).len + 1)
  var parts: seq[Array] = @[]
  for a in arrays:
    if not sameShape(shape(a), shape(arrays[0])):
      fail("stack of the shapes " & shapeText(shape(arrays[0])) & " and " & shapeText(shape(a)) &
           ": they must be the same")
    parts.add expandDims(a, at)
  result = concat(parts, at)

proc anEnd(x, more: Array; axis: int): Array {.canFail.} =
  ## What `diff` puts before or after `x`: an array with no axis stands for a whole edge.
  result = more
  if ndim(more) == 0:
    var edge = shape(x)
    edge[axisIndex(axis, edge.len)] = 1
    result = broadcastTo(more, edge)

proc diff*(x: Array; prepend: Array; axis: int = -1; n: int = 1): Array {.canFail.} =
  ## `diff` with something put before the array (`prepend`), after it (`append`), or both,
  ## before the differences are taken. With one number in front the answer is as long as the
  ## array: `diff(cumulativeSum(x), prepend = asarray(0))` is `x` again. What is put there is
  ## an array that `concat` could join along the axis, or an array with no axis, one number
  ## for the whole edge. Give them by name.
  ##
  ## ```nim
  ## let total = cumulativeSum(asarray([3, 1, 4, 1, 5]))
  ## echo total, " ", diff(total, prepend = asarray(0))
  ## echo diff(total, append = asarray([14, 20])), " ", diff(total, prepend = asarray(0), append = asarray(0))
  ## ```
  ## ```text
  ## [3, 4, 8, 9, 14] [3, 1, 4, 1, 5]
  ## [1, 4, 1, 5, 0, 6] [3, 1, 4, 1, 5, -14]
  ## ```
  if n == 0: result = x
  else: result = diff(concat([anEnd(x, prepend, axis), x], axis), axis, n)

proc diff*(x: Array; axis: int = -1; n: int = 1; append: Array): Array {.canFail.} =
  if n == 0: result = x
  else: result = diff(concat([x, anEnd(x, append, axis)], axis), axis, n)

proc diff*(x: Array; prepend, append: Array; axis: int = -1; n: int = 1): Array {.canFail.} =
  if n == 0: result = x
  else: result = diff(concat([anEnd(x, prepend, axis), x, anEnd(x, append, axis)], axis), axis, n)

proc repeatedIndices(counts: seq[int]; length: int): seq[int] {.canFail.} =
  ## Each index of an axis, as many times as its count; one count stands for all.
  if counts.len != length and counts.len != 1:
    fail($counts.len & " counts to repeat an axis of length " & $length)
  result = @[]
  var k = 0
  while k < length:
    let times = (if counts.len == 1: counts[0] else: counts[k])
    if times < 0: fail("an element repeated " & $times & " times")
    var t = 0
    while t < times:
      result.add k
      t = t + 1
    k = k + 1

proc eachRepeated(x: Array; times, ax: int): Array {.canFail.} =
  ## Every element as many times: read `times` times over along an axis of its own, which takes no
  ## memory, then copied into numbers of its own.
  if times < 0: fail("an element repeated " & $times & " times")
  let each = expandDims(x, ax + 1)
  var s = shape(each)
  s[ax + 1] = times
  let read = copy(broadcastTo(each, s))
  s = shape(x)
  s[ax] = s[ax] * times
  result = reshape(read, s)

proc repeat*(x: Array; repeats: int; axis: int): Array {.canFail.} =
  ## Each element repeated, one after the other, along an axis: the standard's `repeat`.
  ## Without an axis the array is read as one row first, as in NumPy. `repeats` is one
  ## number for all, or an array with one count for each element along the axis.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]])
  ## echo repeat(a, 2), " ", repeat(a, 2, axis = 0)
  ## echo repeat(asarray([7, 8, 9]), asarray([2, 0, 1]))
  ## ```
  ## ```text
  ## [1, 1, 2, 2, 3, 3, 4, 4] [[1, 2], [1, 2], [3, 4], [3, 4]]
  ## [7, 7, 9]
  ## ```
  result = eachRepeated(x, repeats, axisIndex(axis, shape(x).len))

proc repeat*(x: Array; repeats: int): Array {.canFail.} =
  result = repeat(reshape(x, @[-1]), repeats, 0)

proc repeat*(x: Array; repeats: Array; axis: int): Array {.canFail.} =
  let ax = axisIndex(axis, shape(x).len)
  let at = repeatedIndices(toInts(repeats), shape(x)[ax])
  result = take(x, positionsOn(at, backend(x)), ax)

proc repeat*(x: Array; repeats: Array): Array {.canFail.} =
  result = repeat(reshape(x, @[-1]), repeats, 0)

proc tile*(x: Array; repetitions: openArray[int]): Array {.canFail.} =
  ## The whole array repeated, like tiles on a floor: `repetitions` says how many times along
  ## each axis, and one number is for the last axis. The standard's `tile`. An array with
  ## fewer axes than numbers gets axes of length 1 in front, and the other way round the
  ## missing numbers are 1. (`repeat` repeats each element instead.)
  ##
  ## ```nim
  ## echo tile(asarray([1, 2]), 3), " ", repeat(asarray([1, 2]), 3)
  ## echo tile(asarray([[1, 0], [0, 1]]), [1, 2])
  ## ```
  ## ```text
  ## [1, 2, 1, 2, 1, 2] [1, 1, 1, 2, 2, 2]
  ## [[1, 0, 1, 0], [0, 1, 0, 1]]
  ## ```
  # Each axis of length n becomes two, 1 and n; the 1 is stretched to the repetitions, which
  # costs nothing; reading the two as one axis again writes the tiles, in one pass.
  let s = shape(x)
  let n = max(s.len, repetitions.len)
  var pairs: seq[int] = @[]
  var stretched: seq[int] = @[]
  var target: seq[int] = @[]
  var k = 0
  while k < n:
    let length = (if k < n - s.len: 1 else: s[k - (n - s.len)])
    let times = (if k < n - repetitions.len: 1 else: repetitions[k - (n - repetitions.len)])
    if times < 0: fail("tile repeated " & $times & " times")
    pairs.add 1
    pairs.add length
    stretched.add times
    stretched.add length
    target.add times * length
    k = k + 1
  result = reshape(broadcastTo(reshape(x, pairs), stretched), target, copy = true)

proc tile*(x: Array; repetitions: int): Array {.canFail.} =
  result = tile(x, @[repetitions])

proc unstack*(x: Array; axis: int = 0): seq[Array] {.canFail.} =
  ## The parts of an array along an axis, without that axis: the rows of a table, or its
  ## columns with `axis = 1`. The standard's `unstack`; `stack` puts them together again. The
  ## parts are views.
  ##
  ## ```nim
  ## for row in unstack(asarray([[1, 2], [3, 4], [5, 6]])): echo row
  ## ```
  ## ```text
  ## [1, 2]
  ## [3, 4]
  ## [5, 6]
  ## ```
  let at = axisIndex(axis, ndim(x))
  result = @[]
  var k = 0
  while k < shape(x)[at]:
    result.add squeeze(slice(x, at, k, k + 1), at)
    k = k + 1

proc broadcastArrays*(arrays: openArray[Array]): seq[Array] {.canFail.} =
  ## The arrays read in the one shape they broadcast to together: the standard's
  ## `broadcast_arrays`. Views, and read-only, as `broadcastTo` gives. An operation on two
  ## arrays does this by itself.
  ##
  ## ```nim
  ## let both = broadcastArrays([asarray([1, 2, 3]), asarray([[10], [20]])])
  ## echo both[0], " ", both[1]
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] [[10, 10, 10], [20, 20, 20]]
  ## ```
  var shapes: seq[seq[int]] = @[]
  for a in arrays: shapes.add shape(a)
  let common = broadcastShapes(shapes)
  result = @[]
  for a in arrays: result.add broadcastTo(a, common)

# ---- Indexing

proc take*(x: Array; indices: Array): Array {.canFail.} =
  ## `take` with the indices as a seq of ints, or without an axis: the array is then read as
  ## one row first, as in NumPy.
  ##
  ## ```nim
  ## let a = asarray([[10, 11, 12], [20, 21, 22]])
  ## echo take(a, [-1, 0], axis = 1), " ", take(a, [5, 0]), " ", take(a, asarray([1, 2]))
  ## ```
  ## ```text
  ## [[12, 10], [22, 20]] [22, 10] [11, 12]
  ## ```
  result = take(reshape(x, @[-1]), indices, 0)

proc take*(x: Array; indices: openArray[int]): Array {.canFail.} =
  result = take(reshape(x, @[-1]), positionsOn(@indices, backend(x)), 0)

proc take*(x: Array; indices: openArray[int]; axis: int): Array {.canFail.} =
  result = take(x, positionsOn(@indices, backend(x)), axis)

proc alongOnly(axis, n, axes: int): seq[int] =
  ## The shape of a row of `n` along one of so many axes: 1 along the others.
  result = @[]
  var k = 0
  while k < axes:
    result.add (if k == axis: n else: 1)
    k = k + 1

proc stepsOf(n, step: int; on: Backend): Array {.canFail.} =
  ## 0, step, 2 * step, ...: `n` of them. A step of 0 is that of an array with no items.
  if step == 0: result = filled(fitted(dtInt64, on), @[n], scalar(0), on)
  else: result = arange(0, n * step, step, backend = on)

proc takeAlongAxis*(x, indices: Array; axis: int = -1): Array {.canFail.} =
  ## The elements at the indices along an axis, where each row (or column) has indices of its
  ## own: the standard's `take_along_axis`. It is how the answer of `argsort` or `argmax`,
  ## kept with `keepdims`, is read back; `take` picks the same places in every row instead.
  ## The indices are an array of integers with as many axes as `x`, and their other axes
  ## broadcast with those of `x`. A negative index counts from the end.
  ##
  ## ```nim
  ## let a = asarray([[30, 10, 20], [5, 6, 4]])
  ## echo takeAlongAxis(a, argsort(a, axis = 1), axis = 1)
  ## echo takeAlongAxis(a, argmax(a, axis = 1, keepdims = true), axis = 1)
  ## ```
  ## ```text
  ## [[10, 20, 30], [4, 5, 6]]
  ## [[30], [6]]
  ## ```
  let s = shape(x)
  let at = axisIndex(axis, s.len)
  if ndim(indices) != s.len:
    fail("takeAlongAxis of an array with " & $s.len & " axes and indices with " & $ndim(indices) &
         ": they must have as many")
  if s.len == 1: return take(x, indices, 0)
  let on = backend(x)
  # The place of each element in `x` read as one row: a sum with one part for each axis, which
  # broadcasts. Along the axis asked, the part is read from 0, 1, 2, ... at the indices, so
  # that `take` counts the negative ones from the end and refuses those that are too large.
  let steps = rowStrides(s)
  var place = take(stepsOf(s[at], steps[at], on), indices, 0)
  var k = 0
  while k < s.len:
    if k != at:
      place = add(place, reshape(stepsOf(s[k], steps[k], on), alongOnly(k, s[k], s.len)))
    k = k + 1
  result = take(reshape(x, @[-1]), place, 0)

# ---- Searching and sets

proc firstOf(op: ReduceOp; x: Array; axis: int; keepdims: bool): Array {.canFail.} =
  ## Where along an axis the largest (or the smallest) element is first met.
  let at = axisIndex(axis, shape(x).len)
  if shape(x)[at] == 0: fail(name(op) & " along an axis of length 0: there is no element")
  result = reduce(op, x, @[at], keepdims)

proc firstOfAll(op: ReduceOp; x: Array; keepdims: bool): Array {.canFail.} =
  ## The same with the array read as one row; the answer has no axes, or as many as `x`.
  result = firstOf(op, reshape(x, @[-1]), 0, false)
  if keepdims:
    var ones = newSeq[int](shape(x).len)
    var k = 0
    while k < ones.len:
      ones[k] = 1
      k = k + 1
    result = reshape(result, ones)

proc argmax*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## Where the largest element is: its index along the axis given, or its place in the array
  ## read as one row, as an `int64`. The standard's `argmax`. The first of several equal
  ## elements; the first NaN, if there is one, as in NumPy. Fails when there is no element.
  ##
  ## ```nim
  ## let p = asarray([[0.1, 0.7, 0.2], [0.5, 0.0, 0.5]])
  ## echo argmax(p, axis = 1), " ", argmax(p), " ", argmax(p, axis = 0)
  ## ```
  ## ```text
  ## [1, 0] 1 [1, 0, 1]
  ## ```
  result = firstOfAll(rArgmax, x, keepdims)

proc argmax*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = firstOf(rArgmax, x, axis, keepdims)

proc argmin*(x: Array; keepdims: bool = false): Array {.canFail.} =
  ## Where the smallest element is: its index along the axis given, or its place in the array
  ## read as one row, as an `int64`. The standard's `argmin`. The first of several equal
  ## elements; the first NaN, if there is one, as in NumPy. Fails when there is no element.
  ##
  ## ```nim
  ## let distances = asarray([[2.0, 0.5, 3.0], [1.0, 4.0, 1.0]])
  ## echo argmin(distances, axis = 1), " ", argmin(distances)
  ## ```
  ## ```text
  ## [1, 0] 1
  ## ```
  result = firstOfAll(rArgmin, x, keepdims)

proc argmin*(x: Array; axis: int; keepdims: bool = false): Array {.canFail.} =
  result = firstOf(rArgmin, x, axis, keepdims)

proc searchsorted*(x1, x2: Array; side: string = "left"): Array {.canFail.} =
  ## For each element of `x2`, the index at which it would go into `x1`, which is sorted and
  ## has one axis, so that `x1` stays sorted: the standard's `searchsorted`. With
  ## `side = "right"` it goes after the elements equal to it instead of before. With a
  ## `sorter` (what `argsort(x1)` gives), `x1` need not be sorted.
  ##
  ## ```nim
  ## let marks = asarray([10, 20, 20, 30])
  ## echo searchsorted(marks, asarray([20, 25, 5])), " ", searchsorted(marks, asarray([20]), side = "right")
  ## ```
  ## ```text
  ## [1, 3, 0] [3]
  ## ```
  if side != "left" and side != "right":
    fail("side is \"left\" or \"right\", not \"" & side & "\"")
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2: result = search(x1, x2, side == "right")
  else:
    let t = fitted(resultType(d1, d2), backend(x1))
    result = search(astype(x1, t, copy = false), astype(x2, t, copy = false), side == "right")

proc searchsorted*(x1, x2, sorter: Array; side: string = "left"): Array {.canFail.} =
  result = searchsorted(take(x1, sorter, 0), x2, side)

proc nonzero*(x: Array): seq[Array] {.canFail.} =
  ## Where the elements that are not zero (or are true) are: one array of indices (`int64`)
  ## for each axis, in reading order. The standard's `nonzero`. How many there are depends on
  ## the numbers, so the array is read out of its backend here, and a backend that records
  ## has to run.
  ##
  ## ```nim
  ## let found = nonzero(asarray([[0, 5], [7, 0]]))
  ## echo found[0], " ", found[1]
  ## ```
  ## ```text
  ## [0, 1] [1, 0]
  ## ```
  let s = shape(x)
  if s.len == 0: fail("nonzero of an array with no axis")
  let on = backend(x)
  let here = reshape(astype(x, dtBool, copy = false), @[-1])
  result = @[]
  if s.len == 1: result.add takeWhere(arange(s[0], backend = on), here, 0)
  else:
    var a = 0
    while a < s.len:
      # the index along this axis of every element, and then of those that are not zero
      let own = broadcastTo(reshape(arange(s[a], backend = on), alongOnly(a, s[a], s.len)), s)
      result.add takeWhere(reshape(own, @[-1]), here, 0)
      a = a + 1

proc firsts(ordered: Array): Array {.canFail.} =
  ## Of a sorted row, where a value is met for the first time: a mask. A NaN differs from
  ## everything, another NaN included.
  let n = size(ordered)
  let first = filled(dtBool, @[min(n, 1)], scalar(true), backend(ordered))
  if n < 2: result = first
  else: result = concat([first, notEqual(slice(ordered, 0, 1), slice(ordered, 0, 0, n - 1))])

proc uniqueValues*(x: Array): Array {.canFail.} =
  ## The different elements of the array, each once, sorted, with one axis: the standard's
  ## `unique_values` (NumPy's older name is `unique`). Every NaN stays, because a NaN is
  ## equal to nothing, as the standard says. The standard leaves the order open, and NumPy's
  ## `unique_values` gives them in no order one can count on (its hash table's); here they are
  ## always sorted, as `np.unique` gives them. It is a sort, then a look at each element and
  ## the one before it; how many are left depends on the numbers, so a backend that records
  ## has to run.
  ##
  ## ```nim
  ## echo uniqueValues(asarray([[3, 1, 3], [2, 1, 3]]))
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## ```
  let ordered = sort(reshape(x, @[-1]))
  result = takeWhere(ordered, firsts(ordered), 0)

type Grouped = object
  ## A row sorted, and where its different values start.
  order: Array                 # where the sorted elements come from
  first: Array                 # the mask of `firsts`
  values, counts: Array

proc grouped(flat: Array): Grouped {.canFail.} =
  let n = size(flat)
  let order = argsort(flat)              # stable: equal elements stay in reading order
  let ordered = take(flat, order, 0)
  let first = firsts(ordered)
  # a value has as many elements as there are from its first one to the next value's
  let starts = takeWhere(arange(n + 1, backend = backend(flat)), concat([first, filled(dtBool, @[1], scalar(true), backend(flat))]), 0)
  result = Grouped(order: order, first: first, values: takeWhere(ordered, first, 0), counts: diff(starts))

proc inverseOf(g: Grouped): Array {.canFail.} =
  ## Which value each element is: known in the sorted order, then put back where each came from.
  let on = backend(g.order)
  let label = subtract(cumulativeSum(astype(g.first, fitted(dtInt64, on))), filled(fitted(dtInt64, on), @[], scalar(1), on))
  if has(on, capIndexed):
    result = filled(fitted(dtInt64, on), shape(label), scalar(0), on)
    scatter(result, g.order, 0, 1, label)
  else: result = take(label, argsort(g.order), 0)       # sorting an order gives its inverse

proc uniqueAll*(x: Array): tuple[values, indices, inverseIndices, counts: Array] {.canFail.} =
  ## The different elements, sorted, and where they are: the standard's `unique_all`. Four
  ## arrays: the `values`; for each, the first of its `indices` in the array read as one row,
  ## and how many there are of it (`counts`); and the `inverseIndices`, in the shape of `x`:
  ## which value each element is, so that `take(values, inverseIndices, 0)` is `x` again. Each
  ## NaN is a value of its own.
  ##
  ## ```nim
  ## let u = uniqueAll(asarray([30, 10, 30, 20, 10, 30]))
  ## echo u.values, " ", u.counts
  ## echo u.indices, " ", u.inverseIndices
  ## ```
  ## ```text
  ## [10, 20, 30] [2, 1, 3]
  ## [1, 3, 0] [2, 0, 2, 1, 0, 2]
  ## ```
  let g = grouped(reshape(x, @[-1]))
  result = (values: g.values, indices: takeWhere(g.order, g.first, 0),
            inverseIndices: reshape(inverseOf(g), shape(x)), counts: g.counts)

proc uniqueCounts*(x: Array): tuple[values, counts: Array] {.canFail.} =
  ## The different elements, sorted, and how many there are of each: the standard's
  ## `unique_counts`.
  ##
  ## ```nim
  ## let (letters, times) = uniqueCounts(asarray([3, 1, 3, 2, 1, 3]))
  ## echo letters, " ", times
  ## ```
  ## ```text
  ## [1, 2, 3] [2, 1, 3]
  ## ```
  let g = grouped(reshape(x, @[-1]))
  result = (values: g.values, counts: g.counts)

proc uniqueInverse*(x: Array): tuple[values, inverseIndices: Array] {.canFail.} =
  ## The different elements, sorted, and which of them each element of `x` is: the standard's
  ## `unique_inverse`. It turns labels of any kind into 0, 1, 2, ..., as scikit-learn's
  ## `LabelEncoder` does.
  ##
  ## ```nim
  ## let u = uniqueInverse(asarray([50, 7, 50, 9]))
  ## echo u.values, " ", u.inverseIndices, " ", take(u.values, u.inverseIndices, 0)
  ## ```
  ## ```text
  ## [7, 9, 50] [2, 0, 2, 1] [50, 7, 50, 9]
  ## ```
  let g = grouped(reshape(x, @[-1]))
  result = (values: g.values, inverseIndices: reshape(inverseOf(g), shape(x)))

proc isin*(x1, x2: Array; invert: bool = false): Array {.canFail.} =
  ## Whether each element of `x1` is one of the elements of `x2`: an array of bools in the
  ## shape of `x1`. The standard's `isin`. With `invert`, whether it is none of them. A NaN is
  ## never in: it is equal to nothing. `x2` is sorted, then each element is looked for in it.
  ##
  ## ```nim
  ## let day = asarray([1, 6, 3, 7, 7])
  ## echo isin(day, asarray([6, 7])), " ", isin(day, asarray([6, 7]), invert = true)
  ## ```
  ## ```text
  ## [false, true, false, true, true] [true, false, true, false, false]
  ## ```
  let on = backend(x1)
  let t = fitted(resultType(dtype(x1), dtype(x2)), on)
  if size(x2) == 0: result = filled(dtBool, shape(x1), scalar(invert), on)
  else:
    let a = astype(x1, t, copy = false)
    let pool = sort(reshape(astype(x2, t, copy = false), @[-1]))
    # where each would go among the sorted ones: if it is there at all, it is there
    let last = filled(fitted(dtInt64, on), @[], scalar(size(x2) - 1), on)
    let at = minimum(search(pool, a, false), last)
    result = equal(take(pool, at, 0), a)
    if invert: result = logicalNot(result)

# ---- Linear algebra

proc matmul*(x1, x2: Array): Array {.canFail.} =
  ## The matrix product: each element of the answer is a row of `x1` times a column of
  ## `x2`. The standard's `matmul` (Python's `@`; NumPy's older name is `dot`). `(n, k)`
  ## times `(k, m)` is `(n, m)`; an array with one axis is a row on the left and a column on
  ## the right; axes before the last two broadcast. Whole numbers have NumPy's values. For
  ## other floats NumPy hands the work to a BLAS library, which adds in another order: the
  ## answers agree to a few units in the last place.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 4.0]])
  ## echo matmul(a, a), " ", matmul(a, asarray([1.0, 1.0])), " ", matmul(asarray([1, 2]), asarray([3, 4]))
  ## ```
  ## ```text
  ## [[7.0, 10.0], [15.0, 22.0]] [3.0, 7.0] 11
  ## ```
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2: result = matrixProduct(x1, x2)
  else:
    let t = fitted(resultType(d1, d2), backend(x1))
    result = matrixProduct(astype(x1, t, copy = false), astype(x2, t, copy = false))

proc contracted(x1, x2: Array; axes1, axes2: openArray[int]): Array {.canFail.} =
  ## The matrix product a tensordot is: the axes to sum over last in `x1` and first in `x2`,
  ## then each array read as a table.
  let s1 = shape(x1)
  let s2 = shape(x2)
  if axes1.len != axes2.len:
    fail("tensordot over " & $axes1.len & " axes of the first array and " & $axes2.len & " of the second")
  let summed1 = axesOf(axes1, s1.len)
  let summed2 = axesOf(axes2, s2.len)
  var order1: seq[int] = @[]
  var order2: seq[int] = @[]
  var answer: seq[int] = @[]
  var (rows, middle, columns) = (1, 1, 1)
  var k = 0
  while k < s1.len:
    if not summed1[k]:
      order1.add k
      answer.add s1[k]
      rows = rows * s1[k]
    k = k + 1
  k = 0
  while k < axes1.len:
    let a = axisIndex(axes1[k], s1.len)
    let b = axisIndex(axes2[k], s2.len)
    if s1[a] != s2[b]:
      fail("tensordot of the shapes " & shapeText(s1) & " and " & shapeText(s2) & ": axis " & $axes1[k] &
           " of the first has length " & $s1[a] & " and axis " & $axes2[k] & " of the second " & $s2[b])
    order1.add a
    order2.add b
    middle = middle * s1[a]
    k = k + 1
  k = 0
  while k < s2.len:
    if not summed2[k]:
      order2.add k
      answer.add s2[k]
      columns = columns * s2[k]
    k = k + 1
  let left = reshape(permuteDims(x1, order1), @[rows, middle])
  let right = reshape(permuteDims(x2, order2), @[middle, columns])
  result = reshape(matmul(left, right), answer)

proc tensordot*(x1, x2: Array; axes: int = 2): Array {.canFail.} =
  ## The products of the elements of two arrays, summed over some axes of both: the standard's
  ## `tensordot`. With a number, over the last axes of `x1` and the first of `x2`, so many of
  ## each: 1 is the matrix product, 0 every element times every element. With two seqs, over
  ## the axes they name, in pairs. The other axes of `x1` come first in the answer, then those
  ## of `x2`. Floats as in `matmul`, which does the work.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]])
  ## echo tensordot(a, a), " ", tensordot(a, a, axes = 1), " ", tensordot(asarray([1, 2]), asarray([3, 4]), axes = 0)
  ## echo tensordot(a, a, axes = ([0], [0]))     # the columns with the columns
  ## ```
  ## ```text
  ## 30 [[7, 10], [15, 22]] [[3, 4], [6, 8]]
  ## [[10, 14], [14, 20]]
  ## ```
  let n = ndim(x1)
  if axes < 0 or axes > n or axes > ndim(x2):
    fail("tensordot over " & $axes & " axes of arrays with " & $n & " and " & $ndim(x2))
  var last: seq[int] = @[]
  var first: seq[int] = @[]
  var k = 0
  while k < axes:
    last.add n - axes + k
    first.add k
    k = k + 1
  result = contracted(x1, x2, last, first)

proc tensordot*(x1, x2: Array; axes: (seq[int], seq[int])): Array {.canFail.} =
  result = contracted(x1, x2, axes[0], axes[1])

proc tensordot*[M, N](x1, x2: Array; axes: (array[M, int], array[N, int])): Array {.canFail, checkedLater.} =
  result = contracted(x1, x2, axes[0], axes[1])

proc vecdot*(x1, x2: Array; axis: int = -1): Array {.canFail.} =
  ## The dot product of the vectors along an axis of two arrays, whose other axes broadcast:
  ## the standard's `vecdot`. For two tables it is a number for each pair of rows, where a
  ## matrix product gives one for every row with every column. The dtype stays, as in
  ## `matmul`: small integers wrap around.
  ##
  ## ```nim
  ## let a = asarray([[1.0, 2.0], [3.0, 4.0]])
  ## echo vecdot(a, a), " ", vecdot(a, asarray([1.0, 1.0])), " ", vecdot(a, a, axis = 0)
  ## ```
  ## ```text
  ## [5.0, 25.0] [3.0, 7.0] [10.0, 20.0]
  ## ```
  let a = moveaxis((if isComplex(dtype(x1)): conj(x1) else: x1), axis, -1)
  let b = moveaxis(x2, axis, -1)
  let n = shape(a)[ndim(a) - 1]
  if shape(b)[ndim(b) - 1] != n:
    fail("vecdot of the shapes " & shapeText(shape(x1)) & " and " & shapeText(shape(x2)) &
         ": along the axis their lengths must be the same")
  # each vector of `x1` a table of one row, each of `x2` a table of one column
  let product = matmul(expandDims(a, -2), expandDims(b, -1))
  result = squeeze(squeeze(product, -1), -1)

# ---- Data types

proc isdtype*(dtype: DType; kind: string): bool {.canFail.} =
  ## Whether a dtype is of a kind, named as the standard names them: `"bool"`,
  ## `"signed integer"`, `"unsigned integer"`, `"integral"` (both kinds of integers),
  ## `"real floating"`, `"complex floating"`, `"numeric"` (everything but bool). The
  ## standard's `isdtype` (NumPy's older way is `issubdtype`). Several kinds, or a dtype, can
  ## be given instead.
  ##
  ## ```nim
  ## echo isdtype(dtInt8, "integral"), " ", isdtype(dtFloat32, "integral")
  ## echo isdtype(dtFloat32, ["bool", "real floating"]), " ", isdtype(dtInt8, dtInt8)
  ## ```
  ## ```text
  ## true false
  ## true true
  ## ```
  let k = kind(dtype)
  if kind == "bool": result = k == dkBool
  elif kind == "signed integer": result = k == dkSigned
  elif kind == "unsigned integer": result = k == dkUnsigned
  elif kind == "integral": result = k == dkSigned or k == dkUnsigned
  elif kind == "real floating": result = k == dkFloat
  elif kind == "complex floating": result = k == dkComplex
  elif kind == "numeric": result = k != dkBool
  else:
    result = false
    fail("no kind of dtype is called \"" & kind & "\": the kinds are bool, signed integer, " &
         "unsigned integer, integral, real floating, complex floating, numeric")

proc isdtype*(dtype: DType; kinds: openArray[string]): bool {.canFail.} =
  result = false
  for k in kinds:
    if isdtype(dtype, k): result = true

proc isdtype*(dtype: DType; other: DType): bool =
  result = dtype == other

when defined(nimony): include compat/lastnames
