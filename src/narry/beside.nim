## Internal: a plain number beside an array, as an array with no axes, of the dtype NumPy gives it. The
## operators and the functions that take a number (`withnumbers.nim`) make it here.
import dtypes, scalars, complexnumbers, ops, backend, functions, defaults
import compat/failing
include compat/canfail

proc holds(d: DType; v: int): bool =
  ## Whether the dtype can hold the whole number.
  let wide = int64(v)
  case kind(d)
  of dkSigned:
    if bits(d) == 64: result = true
    else:
      let half = 1'i64 shl (bits(d) - 1)
      result = wide >= -half and wide < half
  of dkUnsigned:
    if wide < 0'i64: result = false
    elif bits(d) >= 63: result = true
    else: result = wide < (1'i64 shl bits(d))
  of dkBool, dkFloat, dkComplex: result = true

proc holdsFloats*(x: Array): bool = isRealFloat(dtype(x)) or isComplex(dtype(x))
  ## Whether a float beside the array takes the array's dtype.

proc beside*(x: Array; v: float): Array {.canFail.} =
  ## The number as an array with no axes, of the dtype it takes beside `x`: `x`'s own when
  ## `x` holds floats, `float64` otherwise.
  if holdsFloats(x): result = filled(dtype(x), @[], scalar(v), backend(x))
  else: result = filled(fitted(dtFloat64, backend(x)), @[], scalar(v), backend(x))

proc beside*(x: Array; v: int; comparing: bool = false): Array {.canFail.} =
  ## The whole number as an array with no axes: of `x`'s dtype, or `int64` beside bools. It
  ## fails when the dtype cannot hold it; a comparison then compares as `int64` instead, as
  ## NumPy does (`a < 300` is true for every `uint8`).
  let d = dtype(x)
  if d == dtBool or (comparing and not holds(d, v)): result = filled(fitted(dtInt64, backend(x)), @[], scalar(v), backend(x))
  else: result = filled(d, @[], fit(scalar(v), d), backend(x))

proc beside*(x: Array; v: bool): Array {.canFail.} =
  ## A bool as an array with no axes. Beside an array of any other dtype it is a 0 or a 1.
  result = filled(dtBool, @[], scalar(v), backend(x))

proc beside*(x: Array; v: Complex[float]): Array {.canFail.} =
  ## A complex number, as an array with no axes that goes beside `x`: of `x`'s dtype when `x` is
  ## complex; `complex64` beside `float32`, `complex128` beside every other dtype.
  let d = (if isComplex(dtype(x)): dtype(x) else: fitted(complexDType(dtype(x)), backend(x)))
  result = filled(d, @[], scalar(v), backend(x))

proc beside*(op: BinaryOp; x: Array; v: float): Array {.canFail.} = beside(x, v)
proc beside*(op: BinaryOp; x: Array; v: int): Array {.canFail.} =
  ## The number that goes beside `x` in `op`. An array of integers is divided as floats, so
  ## there the number need not fit its dtype.
  if op == bDivide and not holdsFloats(x): result = beside(x, float(v))
  else: result = beside(x, v)

proc powerOf*(x: Array; n: float): Array {.canFail.} =
  ## An array of floats to the power of one number. Three exponents are not computed as powers,
  ## as in NumPy: 2 is a product, 0.5 a square root, -1 a division. They are exact and faster.
  if n == 2.0: result = square(x)
  elif n == 0.5: result = sqrt(x)
  elif n == -1.0: result = reciprocal(x)
  else: result = pow(x, beside(x, n))
