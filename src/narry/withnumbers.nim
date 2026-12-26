## The functions of two arrays with a plain number in place of one of them: `remainder(x, 360)`,
## `maximum(0, x)`, `where(x < 0, 0, x)`. The standard allows a number in each of them, and the number takes
## the dtype it takes beside an operator: the array's own, `float64` for a float beside whole numbers
## or bools, `int64` for a whole number beside bools.
import dtypes, scalars, complexnumbers, ops, backend, functions, beside, defaults
import compat/failing
include compat/canfail

# ---- Arithmetic

proc add*(x1: Array; x2: float): Array {.canFail.} =
  ## `add` with a number on either side. The number takes the array's dtype, as beside an operator:
  ## `add(x, 1)` is `x + 1`, and every function here answers what its operator does.
  ##
  ## ```nim
  ## let x = asarray([1, 2], dtInt8)
  ## echo add(x, 1), " ", dtype(add(x, 1)), " ", add(0.5, x)
  ## echo fails(add(x, 300))
  ## ```
  ## ```text
  ## [2, 3] dtInt8 [1.5, 2.5]
  ## true
  ## ```
  result = add(x1, beside(x1, x2))

proc add*(x1: Array; x2: int): Array {.canFail.} =
  result = add(x1, beside(x1, x2))

proc add*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = add(x1, beside(x1, x2))

proc add*(x1: float; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)

proc add*(x1: int; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)

proc add*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)


proc subtract*(x1: Array; x2: float): Array {.canFail.} =
  ## `subtract` with a number on either side.
  ##
  ## ```nim
  ## echo subtract(asarray([1, 2]), 1), " ", subtract(1, asarray([1, 2]))
  ## ```
  ## ```text
  ## [0, 1] [0, -1]
  ## ```
  result = subtract(x1, beside(x1, x2))

proc subtract*(x1: Array; x2: int): Array {.canFail.} =
  result = subtract(x1, beside(x1, x2))

proc subtract*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = subtract(x1, beside(x1, x2))

proc subtract*(x1: float; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)

proc subtract*(x1: int; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)

proc subtract*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)


proc multiply*(x1: Array; x2: float): Array {.canFail.} =
  ## `multiply` with a number on either side.
  ##
  ## ```nim
  ## echo multiply(asarray([1.0, 2.0]), 3)
  ## ```
  ## ```text
  ## [3.0, 6.0]
  ## ```
  result = multiply(x1, beside(x1, x2))

proc multiply*(x1: Array; x2: int): Array {.canFail.} =
  result = multiply(x1, beside(x1, x2))

proc multiply*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = multiply(x1, beside(x1, x2))

proc multiply*(x1: float; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)

proc multiply*(x1: int; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)

proc multiply*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)


proc divide*(x1: Array; x2: float): Array {.canFail.} =
  ## `divide` with a number on either side. An array of integers is divided as floats, so there
  ## the number need not fit its dtype.
  ##
  ## ```nim
  ## echo divide(asarray([1, 2]), 4), " ", divide(1, asarray([2.0, 4.0]))
  ## ```
  ## ```text
  ## [0.25, 0.5] [0.5, 0.25]
  ## ```
  result = divide(x1, beside(bDivide, x1, x2))

proc divide*(x1: Array; x2: int): Array {.canFail.} =
  result = divide(x1, beside(bDivide, x1, x2))

proc divide*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = divide(x1, beside(x1, x2))

proc divide*(x1: float; x2: Array): Array {.canFail.} =
  result = divide(beside(bDivide, x2, x1), x2)

proc divide*(x1: int; x2: Array): Array {.canFail.} =
  result = divide(beside(bDivide, x2, x1), x2)

proc divide*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = divide(beside(x2, x1), x2)


proc floorDivide*(x1: Array; x2: float): Array {.canFail.} =
  ## `floorDivide` with a number on either side.
  ##
  ## ```nim
  ## echo floorDivide(asarray([7, -7]), 2)
  ## ```
  ## ```text
  ## [3, -4]
  ## ```
  result = floorDivide(x1, beside(x1, x2))

proc floorDivide*(x1: Array; x2: int): Array {.canFail.} =
  result = floorDivide(x1, beside(x1, x2))

proc floorDivide*(x1: float; x2: Array): Array {.canFail.} =
  result = floorDivide(beside(x2, x1), x2)

proc floorDivide*(x1: int; x2: Array): Array {.canFail.} =
  result = floorDivide(beside(x2, x1), x2)


proc remainder*(x1: Array; x2: float): Array {.canFail.} =
  ## `remainder` with a number on either side: an angle in degrees, brought back to one turn.
  ##
  ## ```nim
  ## echo remainder(asarray([370.0, -10.0]), 360)
  ## ```
  ## ```text
  ## [10.0, 350.0]
  ## ```
  result = remainder(x1, beside(x1, x2))

proc remainder*(x1: Array; x2: int): Array {.canFail.} =
  result = remainder(x1, beside(x1, x2))

proc remainder*(x1: float; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)

proc remainder*(x1: int; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)


proc pow*(x1: Array; x2: float): Array {.canFail.} =
  ## `pow` with a number on either side. An array of real numbers to the power 2 is a product, to 0.5 a
  ## square root and to -1 a division, as in NumPy: exact, and faster than a power. Complex numbers take
  ## that way with `x ^ 2` only, as they do with Python's `**`.
  ##
  ## ```nim
  ## echo pow(asarray([1.0, 2.0, 3.0]), 2), " ", pow(2, asarray([1, 2, 3]))
  ## ```
  ## ```text
  ## [1.0, 4.0, 9.0] [2, 4, 8]
  ## ```
  if isComplex(dtype(x1)): result = pow(x1, beside(x1, x2))
  elif holdsFloats(x1): result = powerOf(x1, x2)
  else: result = powerOf(astype(x1, fitted(dtFloat64, backend(x1))), x2)

proc pow*(x1: Array; x2: int): Array {.canFail.} =
  if holdsFloats(x1): result = pow(x1, float(x2))
  elif x2 < 0: fail(negativePower)
  else: result = pow(x1, beside(x1, x2))

proc pow*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = pow(x1, beside(x1, x2))

proc pow*(x1: float; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)

proc pow*(x1: int; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)

proc pow*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)


# ---- Comparisons

proc equal*(x1: Array; x2: float): Array {.canFail.} =
  ## `equal` with a number on either side. A whole number that the array's dtype cannot hold is
  ## compared all the same, here and in the five functions that follow.
  ##
  ## ```nim
  ## let x = asarray([1, 2], dtInt8)
  ## echo equal(x, 2), " ", equal(x, 300)
  ## ```
  ## ```text
  ## [false, true] [false, false]
  ## ```
  result = equal(x1, beside(x1, x2))

proc equal*(x1: Array; x2: int): Array {.canFail.} =
  result = equal(x1, beside(x1, x2, comparing = true))

proc equal*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = equal(x1, beside(x1, x2))

proc equal*(x1: Array; x2: bool): Array {.canFail.} =
  result = equal(x1, beside(x1, x2))

proc equal*(x1: float; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1), x2)

proc equal*(x1: int; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1, comparing = true), x2)

proc equal*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1), x2)

proc equal*(x1: bool; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1), x2)


proc notEqual*(x1: Array; x2: float): Array {.canFail.} =
  ## `notEqual` with a number on either side.
  ##
  ## ```nim
  ## echo notEqual(asarray([1, 2]), 2)
  ## ```
  ## ```text
  ## [true, false]
  ## ```
  result = notEqual(x1, beside(x1, x2))

proc notEqual*(x1: Array; x2: int): Array {.canFail.} =
  result = notEqual(x1, beside(x1, x2, comparing = true))

proc notEqual*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = notEqual(x1, beside(x1, x2))

proc notEqual*(x1: Array; x2: bool): Array {.canFail.} =
  result = notEqual(x1, beside(x1, x2))

proc notEqual*(x1: float; x2: Array): Array {.canFail.} =
  result = notEqual(beside(x2, x1), x2)

proc notEqual*(x1: int; x2: Array): Array {.canFail.} =
  result = notEqual(beside(x2, x1, comparing = true), x2)

proc notEqual*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = notEqual(beside(x2, x1), x2)

proc notEqual*(x1: bool; x2: Array): Array {.canFail.} =
  result = notEqual(beside(x2, x1), x2)


proc less*(x1: Array; x2: float): Array {.canFail.} =
  ## `less` with a number on either side.
  ##
  ## ```nim
  ## let x = asarray([1, 2])
  ## echo less(x, 1.5), " ", less(1, x)
  ## ```
  ## ```text
  ## [true, false] [false, true]
  ## ```
  result = less(x1, beside(x1, x2))

proc less*(x1: Array; x2: int): Array {.canFail.} =
  result = less(x1, beside(x1, x2, comparing = true))

proc less*(x1: float; x2: Array): Array {.canFail.} =
  result = less(beside(x2, x1), x2)

proc less*(x1: int; x2: Array): Array {.canFail.} =
  result = less(beside(x2, x1, comparing = true), x2)


proc lessEqual*(x1: Array; x2: float): Array {.canFail.} =
  ## `lessEqual` with a number on either side.
  ##
  ## ```nim
  ## let x = asarray([1, 2])
  ## echo lessEqual(x, 1.5), " ", lessEqual(1, x)
  ## ```
  ## ```text
  ## [true, false] [true, true]
  ## ```
  result = lessEqual(x1, beside(x1, x2))

proc lessEqual*(x1: Array; x2: int): Array {.canFail.} =
  result = lessEqual(x1, beside(x1, x2, comparing = true))

proc lessEqual*(x1: float; x2: Array): Array {.canFail.} =
  result = lessEqual(beside(x2, x1), x2)

proc lessEqual*(x1: int; x2: Array): Array {.canFail.} =
  result = lessEqual(beside(x2, x1, comparing = true), x2)


proc greater*(x1: Array; x2: float): Array {.canFail.} =
  ## `greater` with a number on either side.
  ##
  ## ```nim
  ## let x = asarray([1, 2])
  ## echo greater(x, 1.5), " ", greater(1, x)
  ## ```
  ## ```text
  ## [false, true] [false, false]
  ## ```
  result = greater(x1, beside(x1, x2))

proc greater*(x1: Array; x2: int): Array {.canFail.} =
  result = greater(x1, beside(x1, x2, comparing = true))

proc greater*(x1: float; x2: Array): Array {.canFail.} =
  result = greater(beside(x2, x1), x2)

proc greater*(x1: int; x2: Array): Array {.canFail.} =
  result = greater(beside(x2, x1, comparing = true), x2)


proc greaterEqual*(x1: Array; x2: float): Array {.canFail.} =
  ## `greaterEqual` with a number on either side.
  ##
  ## ```nim
  ## let x = asarray([1, 2])
  ## echo greaterEqual(x, 1.5), " ", greaterEqual(1, x)
  ## ```
  ## ```text
  ## [false, true] [true, false]
  ## ```
  result = greaterEqual(x1, beside(x1, x2))

proc greaterEqual*(x1: Array; x2: int): Array {.canFail.} =
  result = greaterEqual(x1, beside(x1, x2, comparing = true))

proc greaterEqual*(x1: float; x2: Array): Array {.canFail.} =
  result = greaterEqual(beside(x2, x1), x2)

proc greaterEqual*(x1: int; x2: Array): Array {.canFail.} =
  result = greaterEqual(beside(x2, x1, comparing = true), x2)


# ---- Logic and bits

proc logicalAnd*(x1: Array; x2: bool): Array {.canFail.} =
  ## `logicalAnd` with one bool on either side.
  ##
  ## ```nim
  ## let mask = asarray([true, false])
  ## echo logicalAnd(mask, true), " ", logicalAnd(false, mask)
  ## ```
  ## ```text
  ## [true, false] [false, false]
  ## ```
  result = logicalAnd(x1, beside(x1, x2))

proc logicalAnd*(x1: bool; x2: Array): Array {.canFail.} =
  result = logicalAnd(beside(x2, x1), x2)


proc logicalOr*(x1: Array; x2: bool): Array {.canFail.} =
  ## `logicalOr` with one bool on either side.
  ##
  ## ```nim
  ## let mask = asarray([true, false])
  ## echo logicalOr(mask, true), " ", logicalOr(false, mask)
  ## ```
  ## ```text
  ## [true, true] [true, false]
  ## ```
  result = logicalOr(x1, beside(x1, x2))

proc logicalOr*(x1: bool; x2: Array): Array {.canFail.} =
  result = logicalOr(beside(x2, x1), x2)


proc logicalXor*(x1: Array; x2: bool): Array {.canFail.} =
  ## `logicalXor` with one bool on either side.
  ##
  ## ```nim
  ## let mask = asarray([true, false])
  ## echo logicalXor(mask, true), " ", logicalXor(false, mask)
  ## ```
  ## ```text
  ## [false, true] [true, false]
  ## ```
  result = logicalXor(x1, beside(x1, x2))

proc logicalXor*(x1: bool; x2: Array): Array {.canFail.} =
  result = logicalXor(beside(x2, x1), x2)


proc bitwiseAnd*(x1: Array; x2: int): Array {.canFail.} =
  ## `bitwiseAnd` with a whole number on either side, or a bool beside an array of bools.
  ##
  ## ```nim
  ## echo bitwiseAnd(asarray([6, 5]), 2), " ", bitwiseAnd(asarray([true, false]), true)
  ## ```
  ## ```text
  ## [2, 0] [true, false]
  ## ```
  result = bitwiseAnd(x1, beside(x1, x2))

proc bitwiseAnd*(x1: Array; x2: bool): Array {.canFail.} =
  result = bitwiseAnd(x1, beside(x1, x2))

proc bitwiseAnd*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseAnd(beside(x2, x1), x2)

proc bitwiseAnd*(x1: bool; x2: Array): Array {.canFail.} =
  result = bitwiseAnd(beside(x2, x1), x2)


proc bitwiseOr*(x1: Array; x2: int): Array {.canFail.} =
  ## `bitwiseOr` with a whole number on either side, or a bool beside an array of bools.
  ##
  ## ```nim
  ## echo bitwiseOr(asarray([6, 5]), 2), " ", bitwiseOr(asarray([true, false]), true)
  ## ```
  ## ```text
  ## [6, 7] [true, true]
  ## ```
  result = bitwiseOr(x1, beside(x1, x2))

proc bitwiseOr*(x1: Array; x2: bool): Array {.canFail.} =
  result = bitwiseOr(x1, beside(x1, x2))

proc bitwiseOr*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseOr(beside(x2, x1), x2)

proc bitwiseOr*(x1: bool; x2: Array): Array {.canFail.} =
  result = bitwiseOr(beside(x2, x1), x2)


proc bitwiseXor*(x1: Array; x2: int): Array {.canFail.} =
  ## `bitwiseXor` with a whole number on either side, or a bool beside an array of bools.
  ##
  ## ```nim
  ## echo bitwiseXor(asarray([6, 5]), 2), " ", bitwiseXor(asarray([true, false]), true)
  ## ```
  ## ```text
  ## [4, 7] [false, true]
  ## ```
  result = bitwiseXor(x1, beside(x1, x2))

proc bitwiseXor*(x1: Array; x2: bool): Array {.canFail.} =
  result = bitwiseXor(x1, beside(x1, x2))

proc bitwiseXor*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseXor(beside(x2, x1), x2)

proc bitwiseXor*(x1: bool; x2: Array): Array {.canFail.} =
  result = bitwiseXor(beside(x2, x1), x2)


proc bitwiseLeftShift*(x1: Array; x2: int): Array {.canFail.} =
  ## `bitwiseLeftShift` with a whole number on either side.
  ##
  ## ```nim
  ## echo bitwiseLeftShift(asarray([1, 3]), 2), " ", bitwiseLeftShift(1, asarray([1, 2]))
  ## ```
  ## ```text
  ## [4, 12] [2, 4]
  ## ```
  result = bitwiseLeftShift(x1, beside(x1, x2))

proc bitwiseLeftShift*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseLeftShift(beside(x2, x1), x2)


proc bitwiseRightShift*(x1: Array; x2: int): Array {.canFail.} =
  ## `bitwiseRightShift` with a whole number on either side.
  ##
  ## ```nim
  ## echo bitwiseRightShift(asarray([1, 3]), 2), " ", bitwiseRightShift(64, asarray([1, 2]))
  ## ```
  ## ```text
  ## [0, 0] [32, 16]
  ## ```
  result = bitwiseRightShift(x1, beside(x1, x2))

proc bitwiseRightShift*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseRightShift(beside(x2, x1), x2)


# ---- The other functions

proc maximum*(x1: Array; x2: float): Array {.canFail.} =
  ## The larger of each element and a number, which takes the dtype it would take beside an
  ## operator: `maximum(z, 0)` is what a neural network calls ReLU. The number may come first.
  ##
  ## ```nim
  ## echo maximum(asarray([-1.5, 0.5]), 0), " ", maximum(0.5, asarray([0, 1])), " ", minimum(asarray([1, 5]), 3)
  ## ```
  ## ```text
  ## [0.0, 0.5] [0.5, 1.0] [1, 3]
  ## ```
  result = maximum(x1, beside(x1, x2))

proc maximum*(x1: Array; x2: int): Array {.canFail.} =
  result = maximum(x1, beside(x1, x2))

proc maximum*(x1: float; x2: Array): Array {.canFail.} =
  result = maximum(beside(x2, x1), x2)

proc maximum*(x1: int; x2: Array): Array {.canFail.} =
  result = maximum(beside(x2, x1), x2)

proc minimum*(x1: Array; x2: float): Array {.canFail.} =
  ## The smaller of each element and a number, as `maximum` does the larger.
  ##
  ## ```nim
  ## echo minimum(asarray([1.5, 0.5]), 1), " ", minimum(2, asarray([1, 5]))
  ## ```
  ## ```text
  ## [1.0, 0.5] [1, 2]
  ## ```
  result = minimum(x1, beside(x1, x2))

proc minimum*(x1: Array; x2: int): Array {.canFail.} =
  result = minimum(x1, beside(x1, x2))

proc minimum*(x1: float; x2: Array): Array {.canFail.} =
  result = minimum(beside(x2, x1), x2)

proc minimum*(x1: int; x2: Array): Array {.canFail.} =
  result = minimum(beside(x2, x1), x2)

proc atan2*(x1: Array; x2: float): Array {.canFail.} =
  ## The angle of each point where the height or the distance to the right is one number.
  ##
  ## ```nim
  ## echo atan2(asarray([0.0, 2.0]), 0) / pi
  ## ```
  ## ```text
  ## [0.0, 0.5]
  ## ```
  result = atan2(x1, beside(x1, x2))

proc atan2*(x1: Array; x2: int): Array {.canFail.} =
  result = atan2(x1, beside(x1, x2))

proc atan2*(x1: float; x2: Array): Array {.canFail.} =
  result = atan2(beside(x2, x1), x2)

proc atan2*(x1: int; x2: Array): Array {.canFail.} =
  result = atan2(beside(x2, x1), x2)

proc hypot*(x1: Array; x2: float): Array {.canFail.} =
  ## The long side of each right triangle where one of the others is one number.
  ##
  ## ```nim
  ## echo hypot(asarray([3.0, 0.0]), 4)
  ## ```
  ## ```text
  ## [5.0, 4.0]
  ## ```
  result = hypot(x1, beside(x1, x2))

proc hypot*(x1: Array; x2: int): Array {.canFail.} =
  result = hypot(x1, beside(x1, x2))

proc hypot*(x1: float; x2: Array): Array {.canFail.} =
  result = hypot(beside(x2, x1), x2)

proc hypot*(x1: int; x2: Array): Array {.canFail.} =
  result = hypot(beside(x2, x1), x2)

proc logaddexp*(x1: Array; x2: float): Array {.canFail.} =
  ## `logaddexp` where one of the two is one number.
  ##
  ## ```nim
  ## echo logaddexp(asarray([0.0]), -inf)
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = logaddexp(x1, beside(x1, x2))

proc logaddexp*(x1: Array; x2: int): Array {.canFail.} =
  result = logaddexp(x1, beside(x1, x2))

proc logaddexp*(x1: float; x2: Array): Array {.canFail.} =
  result = logaddexp(beside(x2, x1), x2)

proc logaddexp*(x1: int; x2: Array): Array {.canFail.} =
  result = logaddexp(beside(x2, x1), x2)

proc copysign*(x1: Array; x2: float): Array {.canFail.} =
  ## `copysign` where one of the two is one number: `copysign(x, -1)` makes every element negative.
  ##
  ## ```nim
  ## echo copysign(asarray([1.5, -2.0]), -1)
  ## ```
  ## ```text
  ## [-1.5, -2.0]
  ## ```
  result = copysign(x1, beside(x1, x2))

proc copysign*(x1: Array; x2: int): Array {.canFail.} =
  result = copysign(x1, beside(x1, x2))

proc copysign*(x1: float; x2: Array): Array {.canFail.} =
  result = copysign(beside(x2, x1), x2)

proc copysign*(x1: int; x2: Array): Array {.canFail.} =
  result = copysign(beside(x2, x1), x2)

proc nextafter*(x1: Array; x2: float): Array {.canFail.} =
  ## `nextafter` where one of the two is one number: `nextafter(x, inf)` is the next float up.
  ##
  ## ```nim
  ## echo nextafter(asarray([1.0]), inf)
  ## ```
  ## ```text
  ## [1.0000000000000002]
  ## ```
  result = nextafter(x1, beside(x1, x2))

proc nextafter*(x1: Array; x2: int): Array {.canFail.} =
  result = nextafter(x1, beside(x1, x2))

proc nextafter*(x1: float; x2: Array): Array {.canFail.} =
  result = nextafter(beside(x2, x1), x2)

proc nextafter*(x1: int; x2: Array): Array {.canFail.} =
  result = nextafter(beside(x2, x1), x2)

proc isin*(x1: Array; x2: int; invert: bool = false): Array {.canFail.} =
  ## `isin` with a whole number on either side, as the standard allows: `isin(x, 3)` is
  ## `x == 3`, and `isin(3, x)` is whether 3 is one of the elements, as an array with no axis.
  ##
  ## ```nim
  ## let x = asarray([1, 3, 5])
  ## echo isin(x, 3), " ", toBool(isin(3, x)), " ", toBool(isin(4, x))
  ## ```
  ## ```text
  ## [false, true, false] true false
  ## ```
  result = isin(x1, beside(x1, x2, comparing = true), invert)

proc isin*(x1: int; x2: Array; invert: bool = false): Array {.canFail.} =
  result = isin(beside(x2, x1, comparing = true), x2, invert)

proc where*(condition, x1: Array; x2: float): Array {.canFail.} =
  ## `where` with a number on either side, or on both. Beside an array the number takes the
  ## dtype it would take beside an operator; two numbers give what `full` would: floats
  ## `float64`, whole numbers `int64`.
  ##
  ## ```nim
  ## let x = asarray([-2.0, 3.0, -1.0])
  ## echo where(x < 0, 0, x), " ", where(x < 0, -1, 1)
  ## ```
  ## ```text
  ## [0.0, 3.0, 0.0] [-1, 1, -1]
  ## ```
  result = where(condition, x1, beside(x1, x2))

proc where*(condition, x1: Array; x2: int): Array {.canFail.} =
  result = where(condition, x1, beside(x1, x2))

proc where*(condition, x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = where(condition, x1, beside(x1, x2))

proc where*(condition: Array; x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition, x1: Array; x2: bool): Array {.canFail.} =
  result = where(condition, x1, asarray(x2, backend(x1)))

proc where*(condition: Array; x1: float; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition: Array; x1: int; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition: Array; x1: bool; x2: Array): Array {.canFail.} =
  result = where(condition, asarray(x1, backend(x2)), x2)

proc where*(condition: Array; x1, x2: float): Array {.canFail.} =
  result = where(condition, asarray(x1, backend = backend(condition)), asarray(x2, backend = backend(condition)))

proc where*(condition: Array; x1, x2: int): Array {.canFail.} =
  result = where(condition, asarray(x1, backend = backend(condition)), asarray(x2, backend = backend(condition)))

proc where*(condition: Array; x1, x2: bool): Array {.canFail.} =
  result = where(condition, asarray(x1, backend(condition)), asarray(x2, backend(condition)))

proc clip*(x: Array; min: float; max: int = high(int)): Array {.canFail.} =
  ## `clip` with one bound left out, with a whole number and a float, or with an array and a number.
  ## A float bound beside whole numbers gives floats, whichever of the two bounds it is.
  ##
  ## ```nim
  ## let x = asarray([0.5, 2.0, 9.0])
  ## echo clip(x, 1.5), " ", clip(x, max = 1.5), " ", clip(x, 1, 2.5)
  ## echo clip(x, asarray([1.0, 3.0, 5.0]), 6), " ", clip(asarray([1, 5, 9]), 2, 7.5)
  ## ```
  ## ```text
  ## [1.5, 2.0, 9.0] [0.5, 1.5, 1.5] [1.0, 2.0, 2.5]
  ## [1.0, 3.0, 6.0] [2.0, 5.0, 7.5]
  ## ```
  result = maximum(x, min)
  if max != high(int): result = minimum(result, max)

proc clip*(x: Array; min: int = low(int); max: float): Array {.canFail.} =
  result = x
  if min != low(int): result = maximum(result, min)
  result = minimum(result, max)

proc clip*(x: Array; min: Array; max: float): Array {.canFail.} =
  result = minimum(maximum(x, min), max)

proc clip*(x: Array; min: Array; max: int = high(int)): Array {.canFail.} =
  result = maximum(x, min)
  if max != high(int): result = minimum(result, max)

proc clip*(x: Array; min: float; max: Array): Array {.canFail.} =
  # both arrays decide the dtype before the number does: a float beside whole numbers alone is a float64
  result = minimum(maximum(astype(x, fitted(resultType(dtype(x), dtype(max)), backend(x)), copy = false), min), max)

proc clip*(x: Array; min: int = low(int); max: Array): Array {.canFail.} =
  result = astype(x, fitted(resultType(dtype(x), dtype(max)), backend(x)), copy = false)
  if min != low(int): result = maximum(result, min)
  result = minimum(result, max)

proc searchsorted*(x1: Array; x2: float; side: string = "left"): Array {.canFail.} =
  ## `searchsorted` for one number: where it would go, as an array with no axis.
  ##
  ## ```nim
  ## let marks = asarray([10, 20, 20, 30])
  ## echo toInt(searchsorted(marks, 20)), " ", toInt(searchsorted(marks, 20, side = "right")), " ", toInt(searchsorted(marks, 25.5))
  ## ```
  ## ```text
  ## 1 3 3
  ## ```
  result = searchsorted(x1, beside(x1, x2), side)

proc searchsorted*(x1: Array; x2: int; side: string = "left"): Array {.canFail.} =
  result = searchsorted(x1, beside(x1, x2, comparing = true), side)

proc searchsorted*(x1: Array; x2: float; sorter: Array; side: string = "left"): Array {.canFail.} =
  result = searchsorted(x1, beside(x1, x2), sorter, side)

proc searchsorted*(x1: Array; x2: int; sorter: Array; side: string = "left"): Array {.canFail.} =
  result = searchsorted(x1, beside(x1, x2, comparing = true), sorter, side)

# ---- Parts of complex numbers

proc complex*(re: Array; im: float): Array {.canFail.} =
  ## The complex numbers with these parts, one of them the same number for all.
  ##
  ## ```nim
  ## echo complex(asarray([1.0, 2.0]), 1)
  ## ```
  ## ```text
  ## [1.0+1.0j, 2.0+1.0j]
  ## ```
  result = complex(re, beside(re, im))

proc complex*(re: Array; im: int): Array {.canFail.} =
  result = complex(re, beside(re, im))

proc complex*(re: float; im: Array): Array {.canFail.} =
  result = complex(beside(im, re), im)

proc complex*(re: int; im: Array): Array {.canFail.} =
  result = complex(beside(im, re), im)
