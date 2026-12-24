## The kernels: each elementwise operation on one number at a time, with NumPy's answers, and
## the plain loops over `Values` that the toy backends are made of.
##
## They were the referee's candidates (the post *The referee*). What they do to return NumPy's
## values on Nim, on Nimony and on JavaScript:
## - a float32 is computed as a float64 and then rounded to a float32 (`toSingle`);
## - integers wrap around as NumPy's do, where Nim's `+` would raise an overflow;
## - an integer divided by zero is 0, and division rounds down, not towards zero.
##
## The loops here choose what to do for every element (a `case` on the operation inside the
## loop). That is the slow way, and fine for a toy: the reference backend chooses once per
## call (the post *One array, two backends* measures the difference).
import std/math
import dtypes, values, ops
import compat/[failing, single]
include compat/canfail

proc isNegative(x: float): bool =
  ## The sign bit, also of a zero: 1 / -0.0 is minus infinity.
  if x == 0.0: result = 1.0 / x < 0.0
  else: result = x < 0.0

proc binaryFloat(op: BinaryOp; a, b: float): float =
  case op
  of bAdd: result = a + b
  of bSubtract: result = a - b
  of bMultiply: result = a * b
  of bDivide: result = a / b
  else: result = 0.0

proc unaryFloat(op: UnaryOp; a: float): float =
  case op
  of uNegative: result = -a
  of uAbs: result = (if isNegative(a): -a else: a)
  of uSqrt: result = sqrt(a)
  of uFloor: result = floor(a)
  of uCeil: result = ceil(a)
  of uTrunc: result = trunc(a)
  of uExp: result = exp(a)
  of uLog: result = ln(a)
  of uSin: result = sin(a)
  of uCos: result = cos(a)
  of uLogicalNot: result = 0.0

# --- signed integers, held in an int64 -------------------------------------------------------

proc pow2i(bits: int): int64 =
  result = 1'i64
  var k = 0
  while k < bits:
    result = result * 2'i64
    k = k + 1

proc wrapSigned(x: int64; bits: int): int64 =
  ## `x` as an integer of `bits` bits that wraps around (two's complement).
  if bits == 64: return x
  let span = pow2i(bits)
  let half = pow2i(bits - 1)
  result = (x + half) mod span
  if result < 0'i64: result = result + span
  result = result - half

proc binarySigned(op: BinaryOp; a, b: int64; bits: int): int64 =
  case op
  of bAdd: result = wrapSigned(a +% b, bits)
  of bSubtract: result = wrapSigned(a -% b, bits)
  of bMultiply: result = wrapSigned(a *% b, bits)
  of bFloorDivide:
    if b == 0'i64: result = 0'i64                             # NumPy: 0, with a warning
    # dividing by -1 is negating, and the one quotient that overflows wraps around. (It is
    # written apart also because `high(int64) div -1` raises on Nim's JavaScript backend.)
    elif b == -1'i64: result = wrapSigned(0'i64 -% a, bits)
    else:
      result = a div b
      if a mod b != 0'i64 and ((a < 0'i64) != (b < 0'i64)): result = result - 1'i64
  of bRemainder:
    if b == 0'i64 or b == -1'i64: result = 0'i64
    else:
      result = a mod b
      if result != 0'i64 and ((result < 0'i64) != (b < 0'i64)): result = result + b
  else: result = 0'i64

proc unarySigned(op: UnaryOp; a: int64; bits: int): int64 =
  case op
  of uNegative: result = wrapSigned(0'i64 -% a, bits)
  of uAbs: result = (if a < 0'i64: wrapSigned(0'i64 -% a, bits) else: a)
  else: result = 0'i64

# --- unsigned integers, held in a uint64 (which wraps around by itself) ----------------------

proc wrapUnsigned(x: uint64; bits: int): uint64 =
  if bits == 64: result = x
  else: result = x mod uint64(pow2i(bits))

proc binaryUnsigned(op: BinaryOp; a, b: uint64; bits: int): uint64 =
  case op
  of bAdd: result = wrapUnsigned(a + b, bits)
  of bSubtract: result = wrapUnsigned(a - b, bits)
  of bMultiply: result = wrapUnsigned(a * b, bits)
  of bFloorDivide: result = (if b == 0'u64: 0'u64 else: a div b)
  of bRemainder: result = (if b == 0'u64: 0'u64 else: a mod b)
  else: result = 0'u64

proc unaryUnsigned(op: UnaryOp; a: uint64; bits: int): uint64 =
  case op
  of uNegative: result = wrapUnsigned(0'u64 - a, bits)
  of uAbs: result = a
  else: result = 0'u64

proc binaryBool(op: BinaryOp; a, b: bool): bool =
  case op
  of bLogicalAnd: result = a and b
  of bLogicalOr: result = a or b
  of bLogicalXor: result = a != b
  else: result = false

proc truth(b: bool): int64 = (if b: 1'i64 else: 0'i64)

# --- the loops ---------------------------------------------------------------------------------

proc unaryValues*(op: UnaryOp; x: Values): Values {.canFail.} =
  ## `op` on every element of `x`.
  ##
  ## ```nim
  ## echo values(apply(uNegative, asarray(@[1, -2], dtInt8)))
  ## ```
  ## ```text
  ## [-1, 2]
  ## ```
  if not supports(op, x.dtype):
    fail(name(op) & " is not here for " & name(x.dtype))
  result = emptyValues(x.dtype, x.shape)
  let nbits = bits(x.dtype)
  var k = 0
  case kind(x.dtype)
  of dkFloat:
    let single = x.dtype == dtFloat32
    while k < x.f.len:
      let v = unaryFloat(op, x.f[k])
      result.f.add (if single: toSingle(v) else: v)
      k = k + 1
  of dkSigned:
    while k < x.i.len:
      result.i.add unarySigned(op, x.i[k], nbits)
      k = k + 1
  of dkUnsigned:
    while k < x.u.len:
      result.u.add unaryUnsigned(op, x.u[k], nbits)
      k = k + 1
  of dkBool:
    while k < x.i.len:
      result.i.add truth(x.i[k] == 0'i64)
      k = k + 1
  of dkComplex: fail("complex values are not here yet")

proc binaryValues*(op: BinaryOp; x, y: Values): Values {.canFail.} =
  ## `op` on every pair of elements. The two have the same dtype and the same shape: who calls
  ## has promoted them. (Broadcasting comes with the reference backend.)
  ##
  ## ```nim
  ## echo values(binary(bAdd, asarray(@[127], dtInt8), asarray(@[1], dtInt8)))
  ## ```
  ## ```text
  ## [-128]
  ## ```
  if x.dtype != y.dtype:
    fail(name(op) & " of " & name(x.dtype) & " and " & name(y.dtype) & " without promotion")
  if not sameShape(x.shape, y.shape):
    fail(name(op) & " of shapes " & shapeText(x.shape) & " and " & shapeText(y.shape) &
         ": broadcasting is not here yet")
  if not supports(op, x.dtype):
    fail(name(op) & " is not here for " & name(x.dtype))
  result = emptyValues(resultDType(op, x.dtype), x.shape)
  let nbits = bits(x.dtype)
  let comparison = isComparison(op)
  var k = 0
  case kind(x.dtype)
  of dkFloat:
    let single = x.dtype == dtFloat32
    while k < x.f.len:
      if op == bEqual: result.i.add truth(x.f[k] == y.f[k])
      elif op == bLess: result.i.add truth(x.f[k] < y.f[k])
      else:
        let v = binaryFloat(op, x.f[k], y.f[k])
        result.f.add (if single: toSingle(v) else: v)
      k = k + 1
  of dkSigned:
    while k < x.i.len:
      if op == bEqual: result.i.add truth(x.i[k] == y.i[k])
      elif op == bLess: result.i.add truth(x.i[k] < y.i[k])
      else: result.i.add binarySigned(op, x.i[k], y.i[k], nbits)
      k = k + 1
  of dkUnsigned:
    while k < x.u.len:
      if op == bEqual: result.i.add truth(x.u[k] == y.u[k])
      elif op == bLess: result.i.add truth(x.u[k] < y.u[k])
      else: result.u.add binaryUnsigned(op, x.u[k], y.u[k], nbits)
      k = k + 1
  of dkBool:
    while k < x.i.len:
      result.i.add truth(binaryBool(op, x.i[k] != 0'i64, y.i[k] != 0'i64))
      k = k + 1
  of dkComplex: fail("complex values are not here yet")
  if comparison and result.i.len != len(x): fail("a comparison lost elements")

proc castValues*(x: Values; to: DType): Values {.canFail.} =
  ## The elements of `x` as dtype `to`: the conversions promotion needs (a bool or an integer
  ## to a wider integer or to a float, a float32 to a float64), and between integers, which
  ## wrap around. A float to an integer is not here yet.
  ##
  ## ```nim
  ## echo values(astype(asarray(@[-1, 2], dtInt8), dtUint8))
  ## ```
  ## ```text
  ## [255, 2]
  ## ```
  if x.dtype == to: return x
  result = emptyValues(to, x.shape)
  let nbits = bits(to)
  let from0 = kind(x.dtype)
  let to0 = kind(to)
  if from0 == dkComplex or to0 == dkComplex: fail("complex values are not here yet")
  if from0 == dkFloat and to0 != dkFloat:
    fail("astype from " & name(x.dtype) & " to " & name(to) & " is not here yet")
  var k = 0
  let n = len(x)
  while k < n:
    case from0
    of dkFloat:
      result.f.add (if to == dtFloat32: toSingle(x.f[k]) else: x.f[k])
    of dkBool, dkSigned:
      let v = x.i[k]
      case to0
      of dkBool: result.i.add truth(v != 0'i64)
      of dkSigned: result.i.add wrapSigned(v, nbits)
      of dkUnsigned:
        # a negative number wraps around: -1 is the largest unsigned
        if v >= 0'i64: result.u.add wrapUnsigned(uint64(v), nbits)
        else: result.u.add wrapUnsigned(high(uint64) - uint64(-(v + 1'i64)), nbits)
      of dkFloat: result.f.add (if to == dtFloat32: toSingle(float(v)) else: float(v))
      of dkComplex: discard
    of dkUnsigned:
      let v = x.u[k]
      case to0
      of dkBool: result.i.add truth(v != 0'u64)
      of dkSigned:
        if v <= uint64(high(int64)): result.i.add wrapSigned(int64(v), nbits)
        else: result.i.add wrapSigned(int64(v - 9223372036854775808'u64) +% low(int64), nbits)
      of dkUnsigned: result.u.add wrapUnsigned(v, nbits)
      of dkFloat: result.f.add (if to == dtFloat32: toSingle(float(v)) else: float(v))
      of dkComplex: discard
    of dkComplex: discard
    k = k + 1
