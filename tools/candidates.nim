## What difftest runs against NumPy's values today: Nim's own operations on one number at a
## time, the kernels a backend is made of. There is no array yet; the step `cpu-backend`
## replaces this file with calls to the library, and the cases stay the same.
##
## It compiles on Nim, on Nimony and with `nim js`. What it had to do to return NumPy's values
## on the three is the first finding of the referee (the post *The referee*):
## - a float32 is computed as a float64 and then rounded to a float32, because JavaScript has
##   no float32 arithmetic and `nim js` does not round one (`toSingle`);
## - integers wrap around as NumPy's do, where Nim's `+` would raise an overflow;
## - an integer divided by zero is 0, and division rounds down, not towards zero.
import std/math
import referee

when defined(js):
  proc fround(x: float): float {.importjs: "Math.fround(#)".}

proc toSingle*(x: float): float =
  ## `x` rounded to the nearest float32, as a float64.
  when defined(js): result = fround(x)
  else: result = float(float32(x))

proc binaryFloat(function: string; a, b: float; known: var bool): float =
  result = 0.0
  if function == "add": result = a + b
  elif function == "subtract": result = a - b
  elif function == "multiply": result = a * b
  elif function == "divide": result = a / b
  else: known = false

proc unaryFloat(function: string; a: float; known: var bool): float =
  result = 0.0
  if function == "negative": result = -a
  elif function == "abs": result = (if isNegative(a): -a else: a)
  elif function == "sqrt": result = sqrt(a)
  elif function == "floor": result = floor(a)
  elif function == "ceil": result = ceil(a)
  elif function == "trunc": result = trunc(a)
  elif function == "exp": result = exp(a)
  elif function == "log": result = ln(a)
  elif function == "sin": result = sin(a)
  elif function == "cos": result = cos(a)
  else: known = false

proc compareFloat(function: string; a, b: float; known: var bool): bool =
  result = false
  if function == "equal": result = a == b
  elif function == "less": result = a < b
  else: known = false

# --- signed integers, held in an int64 -------------------------------------------------------

proc bitsOf(dtype: string): int =
  if dtype == "int8" or dtype == "uint8": result = 8
  elif dtype == "int16" or dtype == "uint16": result = 16
  elif dtype == "int32" or dtype == "uint32": result = 32
  else: result = 64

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

proc binarySigned(function: string; a, b: int64; bits: int; known: var bool): int64 =
  result = 0'i64
  if function == "add": result = wrapSigned(a +% b, bits)
  elif function == "subtract": result = wrapSigned(a -% b, bits)
  elif function == "multiply": result = wrapSigned(a *% b, bits)
  elif function == "floor_divide":
    if b == 0'i64: result = 0'i64                             # NumPy: 0, with a warning
    # dividing by -1 is negating, and the one quotient that overflows wraps around. (It is
    # written apart also because `high(int64) div -1` raises on Nim's JavaScript backend.)
    elif b == -1'i64: result = wrapSigned(0'i64 -% a, bits)
    else:
      result = a div b
      if a mod b != 0'i64 and ((a < 0'i64) != (b < 0'i64)): result = result - 1'i64
  elif function == "remainder":
    if b == 0'i64 or b == -1'i64: result = 0'i64
    else:
      result = a mod b
      if result != 0'i64 and ((result < 0'i64) != (b < 0'i64)): result = result + b
  else: known = false

proc unarySigned(function: string; a: int64; bits: int; known: var bool): int64 =
  result = 0'i64
  if function == "negative": result = wrapSigned(0'i64 -% a, bits)
  elif function == "abs": result = (if a < 0'i64: wrapSigned(0'i64 -% a, bits) else: a)
  else: known = false

# --- unsigned integers, held in a uint64 (which wraps around by itself) ----------------------

proc wrapUnsigned(x: uint64; bits: int): uint64 =
  if bits == 64: result = x
  else: result = x mod uint64(pow2i(bits))

proc binaryUnsigned(function: string; a, b: uint64; bits: int; known: var bool): uint64 =
  result = 0'u64
  if function == "add": result = wrapUnsigned(a + b, bits)
  elif function == "subtract": result = wrapUnsigned(a - b, bits)
  elif function == "multiply": result = wrapUnsigned(a * b, bits)
  elif function == "floor_divide": result = (if b == 0'u64: 0'u64 else: a div b)
  elif function == "remainder": result = (if b == 0'u64: 0'u64 else: a mod b)
  else: known = false

proc unaryUnsigned(function: string; a: uint64; bits: int; known: var bool): uint64 =
  result = 0'u64
  if function == "negative": result = wrapUnsigned(0'u64 - a, bits)
  elif function == "abs": result = a
  else: known = false

proc binaryBool(function: string; a, b: bool; known: var bool): bool =
  result = false
  if function == "logical_and": result = a and b
  elif function == "logical_or": result = a or b
  elif function == "logical_xor": result = a != b
  else: known = false

# ---------------------------------------------------------------------------------------------

proc isComparison(function: string): bool = function == "equal" or function == "less"

proc isElementwise(function: string): bool =
  ## The functions this file has: one number in (or two), one number out.
  for name in ["add", "subtract", "multiply", "divide", "floor_divide", "remainder", "negative",
               "abs", "sqrt", "floor", "ceil", "trunc", "exp", "log", "sin", "cos", "equal",
               "less", "logical_and", "logical_or", "logical_xor", "logical_not"]:
    if name == function: return true
  result = false

proc candidate*(c: RefCase; got: var RefArray): bool =
  ## Computes the answer to a case with Nim's own operations. False when there is nothing
  ## here for the function, or for the dtype: the case is then counted as not yet compared.
  var known = true
  let f = c.function
  if not isElementwise(f): return false
  let binary = hasArg(c, "x1") and hasArg(c, "x2")
  let x = if binary: arrayArg(c, "x1") else: arrayArg(c, "x")
  let y = if binary: arrayArg(c, "x2") else: x
  if not binary and not hasArg(c, "x"): return false
  if c.args.len != (if binary: 2 else: 1): return false     # keyword arguments: not here
  if binary and (x.dtype != y.dtype or x.shape != y.shape): return false
  let dtype = x.dtype
  let bits = bitsOf(dtype)
  var bools: seq[bool] = @[]
  got = RefArray(dtype: dtype, shape: x.shape, f: @[], i: @[], u: @[])
  var k = 0
  if isFloatDtype(dtype):
    let single = isSingle(dtype)
    while k < x.f.len and known:
      if isComparison(f): bools.add compareFloat(f, x.f[k], y.f[k], known)
      else:
        let v = if binary: binaryFloat(f, x.f[k], y.f[k], known) else: unaryFloat(f, x.f[k], known)
        got.f.add (if single: toSingle(v) else: v)
      k = k + 1
  elif isSignedDtype(dtype):
    while k < x.i.len and known:
      if isComparison(f):
        if f == "equal": bools.add x.i[k] == y.i[k]
        else: bools.add x.i[k] < y.i[k]
      elif binary: got.i.add binarySigned(f, x.i[k], y.i[k], bits, known)
      else: got.i.add unarySigned(f, x.i[k], bits, known)
      k = k + 1
  elif isUnsignedDtype(dtype):
    while k < x.u.len and known:
      if isComparison(f):
        if f == "equal": bools.add x.u[k] == y.u[k]
        else: bools.add x.u[k] < y.u[k]
      elif binary: got.u.add binaryUnsigned(f, x.u[k], y.u[k], bits, known)
      else: got.u.add unaryUnsigned(f, x.u[k], bits, known)
      k = k + 1
  elif dtype == "bool":
    while k < x.i.len and known:
      if f == "logical_not": bools.add x.i[k] == 0'i64
      elif binary: bools.add binaryBool(f, x.i[k] != 0'i64, y.i[k] != 0'i64, known)
      else: known = false
      k = k + 1
  else:
    known = false
  if isComparison(f) or dtype == "bool":
    got = boolArray(x.shape, bools)
  result = known
