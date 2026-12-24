## The kernels: each elementwise operation on one number at a time, with NumPy's answers, and
## the plain loops over `Values` that the toy backends are made of.
##
## They were the referee's candidates (the post *The referee*). What they do to return NumPy's
## values on Nim, on Nimony and on JavaScript:
## - a float32 is computed as a float64 and then rounded to a float32 (`toSingle`);
## - integers wrap around as NumPy's do, where Nim's `+` would raise an overflow;
## - an integer divided by zero is 0, and division rounds down, not towards zero.
##
## The loops over `Values` here choose what to do for every element (a `case` on the operation
## inside the loop). That is the slow way: they are kept for the tests and for the posts that
## show them, and no backend uses them now (the tape runs on the CPU backend). The CPU
## backend (`backends/cpu.nim`) calls the same kernels with the operation written as a
## constant, one loop per operation and per dtype, chosen once per call.
import std/math
import dtypes, values, ops, shapes
import compat/[failing, single]
include compat/canfail

proc isNegative(x: float): bool =
  ## The sign bit, also of a zero: 1 / -0.0 is minus infinity.
  if x == 0.0: result = 1.0 / x < 0.0
  else: result = x < 0.0

proc binaryFloat*(op: BinaryOp; a, b: float): float {.inline.} =
  ## One arithmetic operation on two floats. With the operation written as a constant, the
  ## compiler keeps only its branch: that is how a backend gets one loop per operation.
  ##
  ## ```nim
  ## echo add(asarray(@[0.1]), asarray(@[0.2]))
  ## ```
  ## ```text
  ## [0.30000000000000004]
  ## ```
  case op
  of bAdd: result = a + b
  of bSubtract: result = a - b
  of bMultiply: result = a * b
  of bDivide: result = a / b
  # the larger and the smaller of two, as NumPy's: a NaN on either side wins, and of two that
  # are equal (a zero and a minus zero) the second is kept
  of bMaximum: result = (if a > b or a != a: a else: b)
  of bMinimum: result = (if a < b or a != a: a else: b)
  else: result = 0.0

proc roundHalfEven*(a: float): float {.inline.} =
  ## The nearest whole number, and of two that are as near, the even one: 0.5 becomes 0, 1.5
  ## becomes 2, 2.5 becomes 2. It is how NumPy and Python round, and not how Nim's `round`
  ## does (away from zero). The sign of a zero is kept: -0.2 becomes -0.0.
  ##
  ## ```nim
  ## echo round(asarray(@[0.5, 1.5, 2.5, -0.2]))
  ## ```
  ## ```text
  ## [0.0, 2.0, 2.0, -0.0]
  ## ```
  let down = floor(a)
  let rest = a - down
  if rest > 0.5: result = down + 1.0
  elif rest == 0.5:
    # a half: the even neighbour. Half of an even number is whole.
    if floor(down / 2.0) * 2.0 == down: result = down
    else: result = down + 1.0
  else: result = down          # also a NaN and the infinities, whose rest is a NaN
  if result == 0.0 and isNegative(a): result = -0.0

proc unaryFloat*(op: UnaryOp; a: float): float {.inline.} =
  ## One function of one float.
  ##
  ## ```nim
  ## echo abs(asarray(@[-0.0, -2.5]))
  ## ```
  ## ```text
  ## [0.0, 2.5]
  ## ```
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
  of uRound: result = roundHalfEven(a)
  of uLogicalNot, uIsnan, uIsfinite: result = 0.0

proc askFloat*(op: UnaryOp; a: float): bool {.inline.} =
  ## A question about one float: `isnan`, `isfinite`.
  ##
  ## ```nim
  ## echo isnan(asarray(@[1.0, 0.0]) / asarray(@[0.0, 0.0]))
  ## ```
  ## ```text
  ## [false, true]
  ## ```
  if op == uIsnan: result = a != a
  else: result = a - a == 0.0          # an infinity minus itself is a NaN, and so is a NaN

# --- signed integers, held in an int64 -------------------------------------------------------

proc pow2i(bits: int): int64 {.inline.} =
  ## Two to the `bits`, for the widths there are below 64. Written so that with `bits` a
  ## constant nothing is left to compute.
  if bits == 8: result = 256'i64
  elif bits == 16: result = 65536'i64
  elif bits == 32: result = 4294967296'i64
  else: result = 2'i64

proc wrapSigned*(x: int64; bits: int): int64 {.inline.} =
  ## `x` as an integer of `bits` bits that wraps around (two's complement).
  ##
  ## ```nim
  ## echo astype(asarray(@[128, -129]), dtInt8)
  ## ```
  ## ```text
  ## [-128, 127]
  ## ```
  if bits == 64: return x
  let span = pow2i(bits)
  let half = span div 2'i64
  # the remainder of (x + half), brought between 0 and span, then moved back by half. The
  # sum wraps around at 64 bits (`+%`), which leaves the remainder by a power of two alone.
  result = (x +% half) mod span
  if result < 0'i64: result = result + span
  result = result - half

proc binarySigned*(op: BinaryOp; a, b: int64; bits: int): int64 {.inline.} =
  ## One operation on two signed integers of `bits` bits, held in an `int64`: it wraps around
  ## as NumPy's does, and its division rounds down.
  ##
  ## ```nim
  ## echo floorDivide(asarray(@[-7], dtInt8), asarray(@[2], dtInt8))
  ## ```
  ## ```text
  ## [-4]
  ## ```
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
  of bMaximum: result = (if a >= b: a else: b)
  of bMinimum: result = (if a <= b: a else: b)
  else: result = 0'i64

proc unarySigned*(op: UnaryOp; a: int64; bits: int): int64 {.inline.} =
  ## One function of one signed integer of `bits` bits.
  ##
  ## ```nim
  ## echo negative(asarray(@[-128, 5], dtInt8))
  ## ```
  ## ```text
  ## [-128, -5]
  ## ```
  case op
  of uNegative: result = wrapSigned(0'i64 -% a, bits)
  of uAbs: result = (if a < 0'i64: wrapSigned(0'i64 -% a, bits) else: a)
  of uRound: result = a
  else: result = 0'i64

# --- unsigned integers, held in a uint64 (which wraps around by itself) ----------------------

proc wrapUnsigned*(x: uint64; bits: int): uint64 {.inline.} =
  ## `x` as an unsigned integer of `bits` bits: what is above is cut off.
  ##
  ## ```nim
  ## echo astype(asarray(@[257]), dtUint8)
  ## ```
  ## ```text
  ## [1]
  ## ```
  if bits == 64: result = x
  else: result = x mod uint64(pow2i(bits))

proc binaryUnsigned*(op: BinaryOp; a, b: uint64; bits: int): uint64 {.inline.} =
  ## One operation on two unsigned integers of `bits` bits, held in a `uint64`.
  ##
  ## ```nim
  ## echo subtract(asarray(@[0], dtUint8), asarray(@[1], dtUint8))
  ## ```
  ## ```text
  ## [255]
  ## ```
  case op
  of bAdd: result = wrapUnsigned(a + b, bits)
  of bSubtract: result = wrapUnsigned(a - b, bits)
  of bMultiply: result = wrapUnsigned(a * b, bits)
  of bFloorDivide: result = (if b == 0'u64: 0'u64 else: a div b)
  of bRemainder: result = (if b == 0'u64: 0'u64 else: a mod b)
  of bMaximum: result = (if a >= b: a else: b)
  of bMinimum: result = (if a <= b: a else: b)
  else: result = 0'u64

proc unaryUnsigned*(op: UnaryOp; a: uint64; bits: int): uint64 {.inline.} =
  ## One function of one unsigned integer of `bits` bits.
  ##
  ## ```nim
  ## echo negative(asarray(@[1], dtUint8))
  ## ```
  ## ```text
  ## [255]
  ## ```
  case op
  of uNegative: result = wrapUnsigned(0'u64 - a, bits)
  of uAbs, uRound: result = a
  else: result = 0'u64

proc binaryBool*(op: BinaryOp; a, b: bool): bool {.inline.} =
  ## One operation of logic on two bools.
  ##
  ## ```nim
  ## echo logicalXor(asarray(@[true]), asarray(@[false]))
  ## ```
  ## ```text
  ## [true]
  ## ```
  case op
  of bLogicalAnd: result = a and b
  of bLogicalOr: result = a or b
  of bLogicalXor: result = a != b
  of bMaximum: result = a or b
  of bMinimum: result = a and b
  of bEqual: result = a == b
  of bLess: result = not a and b          # false is less than true
  of bLessEqual: result = not a or b
  else: result = false

proc signedToUnsigned*(v: int64; bits: int): uint64 {.inline.} =
  ## A signed integer as an unsigned one of `bits` bits: a negative number wraps around, so
  ## -1 is the largest.
  ##
  ## ```nim
  ## echo astype(asarray(@[-1, 2], dtInt8), dtUint16)
  ## ```
  ## ```text
  ## [65535, 2]
  ## ```
  if v >= 0'i64: result = wrapUnsigned(uint64(v), bits)
  else: result = wrapUnsigned(high(uint64) - uint64(-(v + 1'i64)), bits)

proc unsignedToSigned*(v: uint64; bits: int): int64 {.inline.} =
  ## An unsigned integer as a signed one of `bits` bits: what does not fit wraps around.
  ##
  ## ```nim
  ## echo astype(asarray(@[255, 2], dtUint8), dtInt8)
  ## ```
  ## ```text
  ## [-1, 2]
  ## ```
  if v <= uint64(high(int64)): result = wrapSigned(int64(v), bits)
  else: result = wrapSigned(int64(v - 9223372036854775808'u64) +% low(int64), bits)

proc floatToSigned*(v: float; bits: int): int64 {.inline.} =
  ## A float as a signed integer of `bits` bits: its fraction is cut off. A float the integer
  ## cannot hold becomes the nearest one it can, and a NaN becomes 0 (decision 0047): C leaves
  ## those undefined, and NumPy's answers for them move.
  ##
  ## ```nim
  ## echo astype(asarray(@[1.9, -1.9, 300.0, -inf, nan]), dtInt8)
  ## ```
  ## ```text
  ## [1, -1, 127, -128, 0]
  ## ```
  let half = (if bits == 64: 9223372036854775808.0 else: float(pow2i(bits) div 2'i64))
  if v != v: result = 0'i64
  elif v >= half: result = (if bits == 64: high(int64) else: pow2i(bits) div 2'i64 - 1'i64)
  elif v <= -half: result = (if bits == 64: low(int64) else: -(pow2i(bits) div 2'i64))
  else: result = int64(v)

proc floatToUnsigned*(v: float; bits: int): uint64 {.inline.} =
  ## A float as an unsigned integer of `bits` bits: its fraction is cut off. A negative float
  ## and a NaN become 0, one that is too large becomes the largest integer (decision 0047).
  ##
  ## ```nim
  ## echo astype(asarray(@[1.9, -1.9, 300.0, inf, nan]), dtUint8)
  ## ```
  ## ```text
  ## [1, 0, 255, 255, 0]
  ## ```
  let span = (if bits == 64: 18446744073709551616.0 else: float(pow2i(bits)))
  if v >= span: result = (if bits == 64: high(uint64) else: uint64(pow2i(bits) - 1'i64))
  elif v >= 1.0: result = uint64(v)
  else: result = 0'u64          # also a NaN, which is not larger than anything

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
  result = emptyValues(resultDType(op, x.dtype), x.shape)
  let nbits = bits(x.dtype)
  let asks = op == uIsnan or op == uIsfinite
  var k = 0
  case kind(x.dtype)
  of dkFloat:
    let single = x.dtype == dtFloat32
    while k < x.f.len:
      if asks: result.i.add truth(askFloat(op, x.f[k]))
      else:
        let v = unaryFloat(op, x.f[k])
        result.f.add (if single: toSingle(v) else: v)
      k = k + 1
  of dkSigned:
    while k < x.i.len:
      if asks: result.i.add truth(op == uIsfinite)      # a whole number is never a NaN
      else: result.i.add unarySigned(op, x.i[k], nbits)
      k = k + 1
  of dkUnsigned:
    while k < x.u.len:
      if asks: result.i.add truth(op == uIsfinite)
      else: result.u.add unaryUnsigned(op, x.u[k], nbits)
      k = k + 1
  of dkBool:
    while k < x.i.len:
      if asks: result.i.add truth(op == uIsfinite)
      else: result.i.add truth(x.i[k] == 0'i64)
      k = k + 1
  of dkComplex: fail("complex values are not here yet")

proc broadcastValues*(v: Values; shape: seq[int]): Values {.canFail.} =
  ## The values repeated to fill a larger shape, by the standard's broadcasting: a copy, the
  ## plain way. (The CPU backend does it without copying, with a stride of 0.)
  ##
  ## ```nim
  ## let column = to(reshape(asarray(@[10, 20]), @[2, 1]), bkTape)
  ## echo column + asarray(@[1, 2], dtInt64, bkTape)
  ## ```
  ## ```text
  ## [[11, 12], [21, 22]]
  ## ```
  if sameShape(v.shape, shape): return v
  var ok = false
  let strides = broadcastStrides(v.shape, rowStrides(v.shape), shape, ok)
  if not ok:
    fail("the shape " & shapeText(v.shape) & " does not broadcast to " & shapeText(shape))
  result = emptyValues(v.dtype, shape)
  let n = size(shape)
  var index = newSeq[int](shape.len)
  var count = 0
  while count < n:
    var at = 0
    var k = 0
    while k < shape.len:
      at = at + index[k] * strides[k]
      k = k + 1
    case kind(v.dtype)
    of dkFloat: result.f.add v.f[at]
    of dkBool, dkSigned: result.i.add v.i[at]
    of dkUnsigned: result.u.add v.u[at]
    of dkComplex: fail("complex values are not here yet")
    # the next index: the last axis moves fastest, like the digits of a counter
    k = shape.len - 1
    while k >= 0:
      index[k] = index[k] + 1
      if index[k] < shape[k]: break
      index[k] = 0
      k = k - 1
    count = count + 1

proc binaryValues*(op: BinaryOp; x0, y0: Values): Values {.canFail.} =
  ## `op` on every pair of elements. The two have the same dtype (who calls has promoted
  ## them), and shapes that broadcast.
  ##
  ## ```nim
  ## echo values(binary(bAdd, asarray(@[127], dtInt8), asarray(@[1], dtInt8)))
  ## ```
  ## ```text
  ## [-128]
  ## ```
  if x0.dtype != y0.dtype:
    fail(name(op) & " of " & name(x0.dtype) & " and " & name(y0.dtype) & " without promotion")
  if not supports(op, x0.dtype):
    fail(name(op) & " is not here for " & name(x0.dtype))
  let shape = broadcastShapes(x0.shape, y0.shape)
  let x = broadcastValues(x0, shape)
  let y = broadcastValues(y0, shape)
  result = emptyValues(resultDType(op, x.dtype), shape)
  let nbits = bits(x.dtype)
  let comparison = isComparison(op)
  var k = 0
  case kind(x.dtype)
  of dkFloat:
    let single = x.dtype == dtFloat32
    while k < x.f.len:
      if op == bEqual: result.i.add truth(x.f[k] == y.f[k])
      elif op == bLess: result.i.add truth(x.f[k] < y.f[k])
      elif op == bLessEqual: result.i.add truth(x.f[k] <= y.f[k])
      else:
        let v = binaryFloat(op, x.f[k], y.f[k])
        result.f.add (if single: toSingle(v) else: v)
      k = k + 1
  of dkSigned:
    while k < x.i.len:
      if op == bEqual: result.i.add truth(x.i[k] == y.i[k])
      elif op == bLess: result.i.add truth(x.i[k] < y.i[k])
      elif op == bLessEqual: result.i.add truth(x.i[k] <= y.i[k])
      else: result.i.add binarySigned(op, x.i[k], y.i[k], nbits)
      k = k + 1
  of dkUnsigned:
    while k < x.u.len:
      if op == bEqual: result.i.add truth(x.u[k] == y.u[k])
      elif op == bLess: result.i.add truth(x.u[k] < y.u[k])
      elif op == bLessEqual: result.i.add truth(x.u[k] <= y.u[k])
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
  ## to a wider integer or to a float, a float32 to a float64), between integers, which
  ## wrap around, and from a float to an integer (`floatToSigned`).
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
  var k = 0
  let n = len(x)
  while k < n:
    case from0
    of dkFloat:
      case to0
      of dkBool: result.i.add truth(x.f[k] != 0.0)
      of dkSigned: result.i.add floatToSigned(x.f[k], nbits)
      of dkUnsigned: result.u.add floatToUnsigned(x.f[k], nbits)
      of dkFloat: result.f.add (if to == dtFloat32: toSingle(x.f[k]) else: x.f[k])
      of dkComplex: discard
    of dkBool, dkSigned:
      let v = x.i[k]
      case to0
      of dkBool: result.i.add truth(v != 0'i64)
      of dkSigned: result.i.add wrapSigned(v, nbits)
      of dkUnsigned: result.u.add signedToUnsigned(v, nbits)
      of dkFloat: result.f.add (if to == dtFloat32: toSingle(float(v)) else: float(v))
      of dkComplex: discard
    of dkUnsigned:
      let v = x.u[k]
      case to0
      of dkBool: result.i.add truth(v != 0'u64)
      of dkSigned: result.i.add unsignedToSigned(v, nbits)
      of dkUnsigned: result.u.add wrapUnsigned(v, nbits)
      of dkFloat: result.f.add (if to == dtFloat32: toSingle(float(v)) else: float(v))
      of dkComplex: discard
    of dkComplex: discard
    k = k + 1

proc roundSingles*(x: Values): Values =
  ## Values of float32 with each number rounded to a float32, as a backend holds them:
  ## `valuesOf` does not round.
  ##
  ## ```nim
  ## echo asarray(@[0.1], dtFloat32, bkTape)
  ## ```
  ## ```text
  ## [0.10000000149011612]
  ## ```
  result = x
  var k = 0
  while k < result.f.len:
    result.f[k] = toSingle(result.f[k])
    k = k + 1

# --- sums, in NumPy's order --------------------------------------------------------------------

proc pairwiseSum*(a: seq[float]; at, step, n: int; single: bool): float =
  ## The sum of `n` floats of `a`, the first at `at` and each next one `step` further, added in
  ## the order NumPy adds them: not left to right, but in pairs. Fewer than 8 are added in
  ## order. Up to 128 go into eight running sums, one item in turn to each, which are added
  ## two by two at the end. More than that are cut in two halves, each summed this way. The
  ## rounding errors of a long sum then grow much more slowly than left to right, and the
  ## answer has NumPy's bits. With `single`, every sum is rounded to a float32.
  ##
  ## ```nim
  ## var tenths: seq[float] = @[]
  ## for k in 0 ..< 10: tenths.add 0.1
  ## var inOrder = 0.0
  ## for x in tenths: inOrder = inOrder + x
  ## echo inOrder, " ", sum(asarray(tenths))
  ## ```
  ## ```text
  ## 0.9999999999999999 1.0
  ## ```
  if n < 8:
    result = 0.0
    var k = 0
    while k < n:
      result = result + a[at + k * step]
      if single: result = toSingle(result)
      k = k + 1
  elif n <= 128:
    var r0 = a[at]
    var r1 = a[at + step]
    var r2 = a[at + 2 * step]
    var r3 = a[at + 3 * step]
    var r4 = a[at + 4 * step]
    var r5 = a[at + 5 * step]
    var r6 = a[at + 6 * step]
    var r7 = a[at + 7 * step]
    let whole = n - n mod 8
    var k = 8
    while k < whole:
      let p = at + k * step
      r0 = r0 + a[p]
      r1 = r1 + a[p + step]
      r2 = r2 + a[p + 2 * step]
      r3 = r3 + a[p + 3 * step]
      r4 = r4 + a[p + 4 * step]
      r5 = r5 + a[p + 5 * step]
      r6 = r6 + a[p + 6 * step]
      r7 = r7 + a[p + 7 * step]
      if single:
        r0 = toSingle(r0)
        r1 = toSingle(r1)
        r2 = toSingle(r2)
        r3 = toSingle(r3)
        r4 = toSingle(r4)
        r5 = toSingle(r5)
        r6 = toSingle(r6)
        r7 = toSingle(r7)
      k = k + 8
    if single:
      result = toSingle(toSingle(toSingle(r0 + r1) + toSingle(r2 + r3)) +
                        toSingle(toSingle(r4 + r5) + toSingle(r6 + r7)))
    else:
      result = ((r0 + r1) + (r2 + r3)) + ((r4 + r5) + (r6 + r7))
    while k < n:
      result = result + a[at + k * step]
      if single: result = toSingle(result)
      k = k + 1
  else:
    var half = n div 2
    half = half - half mod 8
    result = pairwiseSum(a, at, step, half, single) +
             pairwiseSum(a, at + half * step, step, n - half, single)
    if single: result = toSingle(result)
