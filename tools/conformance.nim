## The conformance test: one test for every backend (decision 0015). It gives a backend the
## arguments of each case of the referee (reference/values/), calls the library, and compares
## the answer with NumPy's: the dtype, the shape and every value. A backend is in the set when
## it passes, on the targets it supports.
##
## It replaces the referee's candidates: what is compared now is the library, through the one
## array type, once per backend.
when defined(nimony):
  import std/syncio
import narry
import narry/compat/single
import referee
import ../reference/values/index

type
  Tally* = object
    functions*, compared*, withoutCandidate*: int
    cases*, casesCompared*, notYet*, lacking*, values*: int
    errors*: int

proc emptyTally*(): Tally =
  result = Tally(functions: 0, compared: 0, withoutCandidate: 0, cases: 0, casesCompared: 0,
                 notYet: 0, lacking: 0, values: 0, errors: 0)

proc toValues*(a: RefArray; ok: var bool): Values =
  result = emptyValues(dtypeNamed(a.dtype, ok), a.shape)
  result.f = a.f
  result.i = a.i
  result.u = a.u

proc toRef(v: Values): RefArray =
  result = RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc number(a: RefArg): Complex[float] = complex(a.floatValue, a.imagValue)

proc unaryNamed(function: string; ok: var bool): UnaryOp =
  result = uNegative
  ok = false
  for op in UnaryOp:
    if name(op) == function:
      result = op
      ok = true

proc binaryNamed(function: string; ok: var bool): BinaryOp =
  result = bAdd
  ok = false
  for op in BinaryOp:
    if name(op) == function:
      result = op
      ok = true

include narry/compat/canfail

proc intOr(a: RefArg; otherwise: int): int =
  ## An argument that is an integer, or `none`.
  if a.kind == "int": result = a.intValue
  else: result = otherwise

proc viewed(x: Array; c: RefCase): Array {.canFail.} =
  ## The view a case asks for, made before the call: NumPy made the same one.
  result = x
  let view = arg(c, "view")
  if view.kind == "str":
    if view.str == "reversed": result = flip(x, 0)
    elif view.str == "every-second": result = slice(x, 0, step = 2)
    elif view.str == "transposed":
      var axes: seq[int] = @[]
      var k = ndim(x) - 1
      while k >= 0:
        axes.add k
        k = k - 1
      result = permuteDims(x, axes)

proc input(c: RefCase; name: string; backend: Backend; ok: var bool): Array {.canFail.} =
  result = asarray(toValues(arrayArg(c, name), ok), backend)

proc several(c: RefCase; backend: Backend; ok: var bool): seq[Array] {.canFail.} =
  ## The arguments x0, x1, ... of a function of many arrays.
  result = @[]
  var k = 0
  while hasArg(c, "x" & $k):
    result.add input(c, "x" & $k, backend, ok)
    k = k + 1

proc reduction(c: RefCase; x: Array; ok: var bool): Array {.canFail.} =
  let f = c.function
  let axis = arg(c, "axis")
  let keep = arg(c, "keepdims").boolValue
  ok = true
  let inDtype = hasArg(c, "dtype")
  let d = (if inDtype: dtypeNamed(arg(c, "dtype").str, ok) else: dtBool)
  result = x
  if axis.kind == "int":
    let a = axis.intValue
    if f == "sum": result = (if inDtype: sum(x, a, d, keep) else: sum(x, a, keep))
    elif f == "prod": result = (if inDtype: prod(x, a, d, keep) else: prod(x, a, keep))
    elif f == "mean": result = mean(x, a, keep)
    elif f == "max": result = max(x, a, keep)
    elif f == "min": result = min(x, a, keep)
    elif f == "any": result = any(x, a, keep)
    elif f == "all": result = all(x, a, keep)
    elif f == "count_nonzero": result = countNonzero(x, a, keep)
    else: ok = false
  elif axis.kind == "ints":
    let a = axis.ints
    if f == "sum": result = (if inDtype: sum(x, a, d, keep) else: sum(x, a, keep))
    elif f == "prod": result = (if inDtype: prod(x, a, d, keep) else: prod(x, a, keep))
    elif f == "mean": result = mean(x, a, keep)
    elif f == "max": result = max(x, a, keep)
    elif f == "min": result = min(x, a, keep)
    elif f == "any": result = any(x, a, keep)
    elif f == "all": result = all(x, a, keep)
    elif f == "count_nonzero": result = countNonzero(x, a, keep)
    else: ok = false
  else:
    if f == "sum": result = (if inDtype: sum(x, d, keep) else: sum(x, keep))
    elif f == "prod": result = (if inDtype: prod(x, d, keep) else: prod(x, keep))
    elif f == "mean": result = mean(x, keep)
    elif f == "max": result = max(x, keep)
    elif f == "min": result = min(x, keep)
    elif f == "any": result = any(x, keep)
    elif f == "all": result = all(x, keep)
    elif f == "count_nonzero": result = countNonzero(x, keep)
    else: ok = false

# ---- operators and brackets (the step Operators and brackets)

proc wholeNumber(s: string; first, last: int): int =
  ## The integer written in `s[first .. last]`, with an optional minus.
  result = 0
  var k = first
  var negative = false
  if k <= last and s[k] == '-':
    negative = true
    k = k + 1
  while k <= last:
    result = result * 10 + (ord(s[k]) - ord('0'))
    k = k + 1
  if negative: result = -result

proc find(s: string; c: char; first, last: int): int =
  result = -1
  var k = first
  while k <= last:
    if s[k] == c and result < 0: result = k
    k = k + 1

proc oneIndex(s: string; first, last: int): Index {.canFail.} =
  ## One index as tools/reference.py writes it: `3`, `^1`, `0..^1`, `2.._`, `_`, `new`, and a
  ## step after a bar. The same values the brackets make of what a program writes.
  var stop = last
  var step = 1
  let bar = find(s, '|', first, last)
  if bar >= 0:
    step = wholeNumber(s, bar + 1, last)
    stop = bar - 1
  if s[first] == 'n': return newaxis
  let dots = find(s, '.', first, stop)
  if s[first] == '_' and dots < 0: result = wholeAxis
  elif dots >= 0 and (s[first] == '_' or s[dots + 2] == '_'):
    # an end left open
    let b = dots + 2
    if s[first] != '_':
      if s[first] == '^': result = startingAt(BackwardsIndex(wholeNumber(s, first + 1, dots - 1)))
      else: result = startingAt(wholeNumber(s, first, dots - 1))
    elif s[b] == '_': result = wholeAxis
    elif s[b] == '^': result = upTo(BackwardsIndex(wholeNumber(s, b + 1, stop)))
    else: result = upTo(wholeNumber(s, b, stop))
  else:
    if dots < 0:
      if s[first] == '^': result = toIndex(BackwardsIndex(wholeNumber(s, first + 1, stop)))
      else: result = toIndex(wholeNumber(s, first, stop))
    else:
      let b = dots + 2
      let aEnd = s[first] == '^'
      let bEnd = s[b] == '^'
      let x = wholeNumber(s, (if aEnd: first + 1 else: first), dots - 1)
      let y = wholeNumber(s, (if bEnd: b + 1 else: b), stop)
      if aEnd and bEnd: result = toIndex(BackwardsIndex(x) .. BackwardsIndex(y))
      elif aEnd: result = toIndex(BackwardsIndex(x) .. y)
      elif bEnd: result = toIndex(x .. BackwardsIndex(y))
      else: result = toIndex(x .. y)
  if bar >= 0: result = stepped(result, step)

proc indices(c: RefCase; backend: Backend; good: var bool): seq[Index] {.canFail.} =
  ## The indices of a case: `a` and `b` are its arrays, `rest` is the ellipsis. Two arrays are a
  ## block in the cases named so, and pairs in the others, which are NumPy's `x[a, b]`.
  let spec = arg(c, "index").str
  result = @[]
  var first = 0
  var k = 0
  while k <= spec.len:
    if k == spec.len or spec[k] == ',':
      case spec[first]
      of 'a': result.add toIndex(input(c, "a", backend, good))
      of 'b': result.add toIndex(input(c, "b", backend, good))
      of 'r': result.add ellipsis
      else: result.add oneIndex(spec, first, k - 1)
      first = k + 1
    k = k + 1
  if c.function == "block_at" or c.function == "set_block_at" or c.function == "iadd_block_at": result = inBlock(result)
  else: result = inPairs(result)

template byName(f: string; a, b: untyped; y: var Array; known: var bool) =
  ## The operator a function of two arguments is, on an array and a number or two arrays.
  if f == "add": y = a + b
  elif f == "subtract": y = a - b
  elif f == "multiply": y = a * b
  elif f == "divide": y = a / b
  elif f == "floor_divide": y = a // b
  elif f == "remainder": y = a % b
  elif f == "equal": y = a == b
  elif f == "not_equal": y = a != b
  elif f == "less": y = a < b
  elif f == "less_equal": y = a <= b
  elif f == "greater": y = a > b
  elif f == "greater_equal": y = a >= b
  elif f == "maximum": y = maximum(a, b)
  elif f == "minimum": y = minimum(a, b)
  elif f == "pow": y = a ^ b
  elif f == "atan2": y = atan2(a, b)
  elif f == "hypot": y = hypot(a, b)
  elif f == "logaddexp": y = logaddexp(a, b)
  elif f == "copysign": y = copysign(a, b)
  elif f == "nextafter": y = nextafter(a, b)
  else: known = false

template besideComplex(f: string; a, b: untyped; y: var Array; known: var bool) =
  ## The operators there are between an array and a complex number.
  if f == "add": y = a + b
  elif f == "subtract": y = a - b
  elif f == "multiply": y = a * b
  elif f == "divide": y = a / b
  elif f == "pow": y = a ^ b
  elif f == "equal": y = a == b
  elif f == "not_equal": y = not (a == b)
  else: known = false

template bitsByName(f: string; a, b: untyped; y: var Array; known: var bool) =
  ## The same for the operators of bits, which take whole numbers and no float.
  if f == "bitwise_and": y = a and b
  elif f == "bitwise_or": y = a or b
  elif f == "bitwise_xor": y = a xor b
  elif f == "bitwise_left_shift": y = a shl b
  elif f == "bitwise_right_shift": y = a shr b
  else: known = false

template nameOf(f: string; a, b: untyped; z: var Array; known: var bool) =
  ## The function itself, where `byName` has its operator.
  if f == "add": z = add(a, b)
  elif f == "subtract": z = subtract(a, b)
  elif f == "multiply": z = multiply(a, b)
  elif f == "divide": z = divide(a, b)
  elif f == "floor_divide": z = floorDivide(a, b)
  elif f == "remainder": z = remainder(a, b)
  elif f == "equal": z = equal(a, b)
  elif f == "not_equal": z = notEqual(a, b)
  elif f == "less": z = less(a, b)
  elif f == "less_equal": z = lessEqual(a, b)
  elif f == "greater": z = greater(a, b)
  elif f == "greater_equal": z = greaterEqual(a, b)
  elif f == "pow": z = pow(a, b)
  else: known = false

template nameOfBits(f: string; a, b: untyped; z: var Array; known: var bool) =
  if f == "bitwise_and": z = bitwiseAnd(a, b)
  elif f == "bitwise_or": z = bitwiseOr(a, b)
  elif f == "bitwise_xor": z = bitwiseXor(a, b)
  elif f == "bitwise_left_shift": z = bitwiseLeftShift(a, b)
  elif f == "bitwise_right_shift": z = bitwiseRightShift(a, b)
  else: known = false

template nameOfComplex(f: string; a, b: untyped; z: var Array; known: var bool) =
  if f == "add": z = add(a, b)
  elif f == "subtract": z = subtract(a, b)
  elif f == "multiply": z = multiply(a, b)
  elif f == "divide": z = divide(a, b)
  elif f == "pow": z = pow(a, b)
  elif f == "equal": z = equal(a, b)
  elif f == "not_equal": z = notEqual(a, b)
  else: known = false

template nameOfBool(f: string; a, b: untyped; z: var Array; known: var bool) =
  ## The functions that take one bool.
  if f == "logical_and": z = logicalAnd(a, b)
  elif f == "logical_or": z = logicalOr(a, b)
  elif f == "logical_xor": z = logicalXor(a, b)
  elif f == "bitwise_and": z = bitwiseAnd(a, b)
  elif f == "bitwise_or": z = bitwiseOr(a, b)
  elif f == "bitwise_xor": z = bitwiseXor(a, b)
  elif f == "equal": z = equal(a, b)
  elif f == "not_equal": z = notEqual(a, b)
  else: known = false

template boolByName(f: string; a, b: untyped; y: var Array; known: var bool) =
  ## Their operators; the three of logic have none.
  if f == "bitwise_and": y = a and b
  elif f == "bitwise_or": y = a or b
  elif f == "bitwise_xor": y = a xor b
  elif f == "equal": y = a == b
  elif f == "not_equal": y = not (a == b)
  else: known = false

proc byFunction(c: RefCase; backend: Backend; z: var Array): bool {.canFail.} =
  ## The answer of the function's own name, for a case with a number beside an array. False when
  ## the case is not one of those.
  let f = c.function
  result = false
  if c.args.len == 2 and hasArg(c, "x1") and hasArg(c, "x2"):
    let x1 = arg(c, "x1")
    let x2 = arg(c, "x2")
    let bits = f.len > 8 and f[0] == 'b' and f[1] == 'i'
    var good = true
    var known = true
    # NumPy's `power` and Python's `**`, whose answers the files hold, differ on complex numbers
    if f == "pow" and x1.kind == "array" and (x1.arr.dtype == "complex64" or x1.arr.dtype == "complex128"): return false
    if x1.kind == "array" and x2.kind != "array":
      let a = input(c, "x1", backend, good)
      if x2.kind == "int":
        if bits: nameOfBits(f, a, x2.intValue, z, known)
        else: nameOf(f, a, x2.intValue, z, known)
      elif x2.kind == "float": nameOf(f, a, x2.floatValue, z, known)
      elif x2.kind == "complex": nameOfComplex(f, a, number(x2), z, known)
      else: nameOfBool(f, a, x2.boolValue, z, known)
      result = good and known
    elif x1.kind != "array" and x2.kind == "array":
      let b = input(c, "x2", backend, good)
      if x1.kind == "int":
        if bits: nameOfBits(f, x1.intValue, b, z, known)
        else: nameOf(f, x1.intValue, b, z, known)
      elif x1.kind == "float": nameOf(f, x1.floatValue, b, z, known)
      elif x1.kind == "complex": nameOfComplex(f, number(x1), b, z, known)
      else: nameOfBool(f, x1.boolValue, b, z, known)
      result = good and known

template inPlaceByName(f: string; a, b: untyped; known: var bool) =
  if f == "iadd": a += b
  elif f == "isub": a -= b
  elif f == "imul": a *= b
  elif f == "itruediv": a /= b
  elif f == "ifloordiv": a //= b
  elif f == "imod": a %= b
  elif f == "ipow": a ^= b
  else: known = false

proc isMaskWrite(c: RefCase): bool =
  ## Whether the case writes one value through a mask of the whole array, which a backend that
  ## records can take (`capMasked`).
  result = false
  if hasArg(c, "a") and arg(c, "a").kind == "array" and arg(c, "a").arr.dtype == "bool":
    let value = arg(c, (if c.function == "setitem": "value" else: "x2"))
    let spec = arg(c, "index").str
    result = value.kind != "array" and (spec == "a" or spec == "_,a" or spec == "rest,a" or spec == "a,rest")

proc operators(c: RefCase; backend: Backend; y: var Array; ok, lacking: var bool): bool {.canFail.} =
  ## The cases of the step Operators and brackets: a number beside an array, the comparisons,
  ## the brackets read and written, the in-place operators. True when the case is one of
  ## them; `ok` then says whether its arguments were understood.
  let f = c.function
  result = true
  ok = true
  var good = true
  var known = true
  let updates = f.len > 1 and f[0] == 'i' and hasArg(c, "index")
  let writes = f == "setitem" or f == "set_block_at" or f == "setitem_overlap" or updates or (f.len > 1 and f[0] == 'i' and hasArg(c, "view") and hasArg(c, "x1"))
  if writes and not has(backend, capIndexed) and not (has(backend, capMasked) and isMaskWrite(c)):
    lacking = true
    return true
  if f == "getitem" or f == "block_at":
    y = index(input(c, "x", backend, good), indices(c, backend, good))
  elif f == "setitem" or f == "set_block_at":
    y = input(c, "x", backend, good)
    let at = indices(c, backend, good)
    let value = arg(c, "value")
    if value.kind == "int": assign(y, at, value.intValue)
    elif value.kind == "float": assign(y, at, value.floatValue)
    elif value.kind == "bool": assign(y, at, value.boolValue)
    elif value.kind == "complex": assign(y, at, number(value))
    else: assign(y, at, input(c, "value", backend, good))
  elif f == "setitem_overlap":
    y = input(c, "x", backend, good)
    if c.label == "int32/8/1..7=0..6": y[1 .. 7] = y[0 .. 6]
    else: y[0 .. 6] = y[1 .. 7]
  elif updates:
    y = input(c, "x", backend, good)
    let at = indices(c, backend, good)
    var op = bAdd
    if f == "isub": op = bSubtract
    elif f == "imul": op = bMultiply
    elif f == "ipow": op = bPow
    let x2 = arg(c, "x2")
    if x2.kind == "int": updatePart(op, y, at, x2.intValue)
    elif x2.kind == "float": updatePart(op, y, at, x2.floatValue)
    else: updatePart(op, y, at, input(c, "x2", backend, good))
  elif writes:
    y = viewed(input(c, "x1", backend, good), c)
    let x2 = arg(c, "x2")
    if x2.kind == "int": inPlaceByName(f, y, x2.intValue, known)
    elif x2.kind == "float": inPlaceByName(f, y, x2.floatValue, known)
    elif x2.kind == "complex":
      let z = number(x2)
      if f == "iadd": y += z
      elif f == "isub": y -= z
      elif f == "imul": y *= z
      elif f == "itruediv": y /= z
      else: known = false
    else: inPlaceByName(f, y, input(c, "x2", backend, good), known)
  elif c.args.len == 2 and hasArg(c, "x1") and hasArg(c, "x2"):
    let x1 = arg(c, "x1")
    let x2 = arg(c, "x2")
    if x1.kind == "bool" or x2.kind == "bool":
      if f.len > 7 and f[0] == 'l':          # the three of logic, which have no operator
        if not byFunction(c, backend, y): known = false
      elif x2.kind == "bool": boolByName(f, input(c, "x1", backend, good), x2.boolValue, y, known)
      else: boolByName(f, x1.boolValue, input(c, "x2", backend, good), y, known)
    elif f.len > 8 and f[0] == 'b' and f[1] == 'i':          # the bitwise functions
      if x2.kind == "int": bitsByName(f, input(c, "x1", backend, good), x2.intValue, y, known)
      elif x1.kind == "int": bitsByName(f, x1.intValue, input(c, "x2", backend, good), y, known)
      else: result = false
    elif x1.kind == "array" and x2.kind == "int": byName(f, input(c, "x1", backend, good), x2.intValue, y, known)
    elif x1.kind == "array" and x2.kind == "float": byName(f, input(c, "x1", backend, good), x2.floatValue, y, known)
    elif x1.kind == "int" and x2.kind == "array": byName(f, x1.intValue, input(c, "x2", backend, good), y, known)
    elif x1.kind == "array" and x2.kind == "complex":
      besideComplex(f, input(c, "x1", backend, good), number(x2), y, known)
    elif x1.kind == "complex" and x2.kind == "array":
      besideComplex(f, number(x1), input(c, "x2", backend, good), y, known)
    elif x1.kind == "float" and x2.kind == "array": byName(f, x1.floatValue, input(c, "x2", backend, good), y, known)
    elif f == "not_equal" or f == "greater" or f == "greater_equal" or f == "less_equal":
      byName(f, input(c, "x1", backend, good), input(c, "x2", backend, good), y, known)
    else: result = false
  else: result = false
  if not good or not known: ok = false

proc spaced(s: string): string =
  ## A kind of dtype as the standard writes it: the files have no space in an argument.
  result = ""
  for ch in s: result.add (if ch == '-': ' ' else: ch)

proc thirty(c: RefCase; backend: Backend; y: var Array; ok: var bool): bool {.canFail.} =
  ## The functions of the step The first thirty functions. True when the function is one of
  ## them; `ok` then says whether the arguments were understood.
  let f = c.function
  result = true
  ok = true
  var good = true
  if f == "zeros" or f == "ones" or f == "empty":
    let d = dtypeNamed(arg(c, "dtype").str, good)
    let shape = arg(c, "shape").ints
    if f == "zeros": y = zeros(shape, d, backend)
    elif f == "ones": y = ones(shape, d, backend)
    else: y = empty(shape, d, backend)
  elif f == "zeros_like": y = zerosLike(input(c, "x", backend, good))
  elif f == "ones_like": y = onesLike(input(c, "x", backend, good))
  elif f == "empty_like": y = emptyLike(input(c, "x", backend, good))
  elif f == "full" or f == "full_like":
    let value = arg(c, "fill_value")
    if f == "full_like":
      let x = input(c, "x", backend, good)
      if value.kind == "float": y = fullLike(x, value.floatValue)
      elif value.kind == "int": y = fullLike(x, value.intValue)
      else: y = fullLike(x, value.boolValue)
    elif hasArg(c, "dtype"):
      let d = dtypeNamed(arg(c, "dtype").str, good)
      let shape = arg(c, "shape").ints
      if value.kind == "float": y = full(shape, value.floatValue, d, backend)
      elif value.kind == "complex": y = full(shape, number(value), d, backend)
      elif value.kind == "int": y = full(shape, value.intValue, d, backend)
      else: y = full(shape, value.boolValue, d, backend)
    else:
      let shape = arg(c, "shape").ints
      if value.kind == "float": y = full(shape, value.floatValue, backend = backend)
      elif value.kind == "int": y = full(shape, value.intValue, backend = backend)
      else: y = full(shape, value.boolValue, backend = backend)
  elif f == "arange":
    let start = arg(c, "start")
    if start.kind == "int":
      if hasArg(c, "dtype"):
        let d = dtypeNamed(arg(c, "dtype").str, good)
        y = arange(start.intValue, arg(c, "stop").intValue, arg(c, "step").intValue, d, backend)
      else: y = arange(start.intValue, arg(c, "stop").intValue, arg(c, "step").intValue, backend = backend)
    elif hasArg(c, "dtype"):
      let d = dtypeNamed(arg(c, "dtype").str, good)
      y = arange(start.floatValue, arg(c, "stop").floatValue, arg(c, "step").floatValue, d, backend)
    else: y = arange(start.floatValue, arg(c, "stop").floatValue, arg(c, "step").floatValue, backend = backend)
  elif f == "linspace":
    let start = arg(c, "start")
    var a = start.floatValue
    var b = arg(c, "stop").floatValue
    if start.kind == "int":
      a = float(start.intValue)
      b = float(arg(c, "stop").intValue)
    let endpoint = (if hasArg(c, "endpoint"): arg(c, "endpoint").boolValue else: true)
    if hasArg(c, "dtype"):
      y = linspace(a, b, arg(c, "num").intValue, endpoint, dtypeNamed(arg(c, "dtype").str, good), backend)
    else: y = linspace(a, b, arg(c, "num").intValue, endpoint, backend)
  elif f == "sum" or f == "prod" or f == "mean" or f == "max" or f == "min" or f == "any" or
       f == "all" or f == "count_nonzero":
    y = reduction(c, viewed(input(c, "x", backend, good), c), ok)
  elif f == "clip":
    let x = input(c, "x", backend, good)
    let lo = arg(c, "min")
    let hi = arg(c, "max")
    if lo.kind == "array":
      let low = input(c, "min", backend, good)
      if hi.kind == "array": y = clip(x, low, input(c, "max", backend, good))
      elif hi.kind == "float": y = clip(x, low, hi.floatValue)
      elif hi.kind == "int": y = clip(x, low, hi.intValue)
      else: y = clip(x, low)
    elif hi.kind == "array":
      let high = input(c, "max", backend, good)
      if lo.kind == "float": y = clip(x, lo.floatValue, high)
      elif lo.kind == "int": y = clip(x, lo.intValue, high)
      else: y = clip(x, max = high)
    elif lo.kind == "float":
      if hi.kind == "float": y = clip(x, lo.floatValue, hi.floatValue)
      elif hi.kind == "int": y = clip(x, lo.floatValue, hi.intValue)
      else: y = clip(x, lo.floatValue)
    elif lo.kind == "int":
      if hi.kind == "float": y = clip(x, lo.intValue, hi.floatValue)
      elif hi.kind == "int": y = clip(x, lo.intValue, hi.intValue)
      else: y = clip(x, min = lo.intValue)
    elif hi.kind == "float": y = clip(x, max = hi.floatValue)
    else: y = clip(x, max = hi.intValue)
  elif f == "where":
    y = where(input(c, "condition", backend, good), input(c, "x1", backend, good), input(c, "x2", backend, good))
  elif f == "cumulative_sum" or f == "cumulative_prod":
    let x = viewed(input(c, "x", backend, good), c)
    let initial = arg(c, "include_initial").boolValue
    let axis = arg(c, "axis")
    if f == "cumulative_sum":
      if axis.kind == "int": y = cumulativeSum(x, axis.intValue, initial)
      else: y = cumulativeSum(x, initial)
    elif axis.kind == "int": y = cumulativeProd(x, axis.intValue, initial)
    else: y = cumulativeProd(x, initial)
  elif f == "diff":
    y = diff(input(c, "x", backend, good), intOr(arg(c, "axis"), -1), intOr(arg(c, "n"), 1))
  elif f == "concat":
    var parts = several(c, backend, good)
    if arg(c, "axis").kind == "int": y = concat(parts, arg(c, "axis").intValue)
    else:
      # NumPy's axis=None: every array read as one row first
      var k = 0
      while k < parts.len:
        parts[k] = reshape(parts[k], @[-1])
        k = k + 1
      y = concat(parts)
  elif f == "stack": y = stack(several(c, backend, good), arg(c, "axis").intValue)
  elif f == "repeat":
    let x = input(c, "x", backend, good)
    let times = arg(c, "repeats")
    let axis = arg(c, "axis")
    if times.kind == "int":
      if axis.kind == "int": y = repeat(x, times.intValue, axis.intValue)
      else: y = repeat(x, times.intValue)
    elif axis.kind == "int": y = repeat(x, input(c, "repeats", backend, good), axis.intValue)
    else: y = repeat(x, input(c, "repeats", backend, good))
  elif f == "sort" or f == "argsort":
    let x = viewed(input(c, "x", backend, good), c)
    let axis = intOr(arg(c, "axis"), -1)
    if f == "sort": y = sort(x, axis, arg(c, "descending").boolValue)
    else: y = argsort(x, axis, arg(c, "descending").boolValue)
  elif f == "searchsorted":
    let side = (if hasArg(c, "side"): arg(c, "side").str else: "left")
    let sorted = input(c, "x1", backend, good)
    let x2 = arg(c, "x2")
    if hasArg(c, "sorter"):
      let sorter = input(c, "sorter", backend, good)
      if x2.kind == "int": y = searchsorted(sorted, x2.intValue, sorter, side)
      elif x2.kind == "float": y = searchsorted(sorted, x2.floatValue, sorter, side)
      else: y = searchsorted(sorted, input(c, "x2", backend, good), sorter, side)
    elif x2.kind == "int": y = searchsorted(sorted, x2.intValue, side)
    elif x2.kind == "float": y = searchsorted(sorted, x2.floatValue, side)
    else: y = searchsorted(sorted, input(c, "x2", backend, good), side)
  elif f == "nonzero":
    let found = nonzero(input(c, "x", backend, good))
    y = stack(found)
  elif f == "unique_values": y = uniqueValues(input(c, "x", backend, good))
  elif f == "take":
    let x = input(c, "x", backend, good)
    if arg(c, "axis").kind == "int": y = take(x, input(c, "indices", backend, good), arg(c, "axis").intValue)
    else: y = take(x, input(c, "indices", backend, good))
  elif f == "matmul": y = matmul(input(c, "x1", backend, good), input(c, "x2", backend, good))
  elif f == "isdtype":
    let d = dtypeNamed(arrayArg(c, "x").dtype, good)
    y = full(@[], isdtype(d, spaced(arg(c, "kind").str)), backend = backend)
  else: result = false
  if not good: ok = false

proc aboutDtypes(c: RefCase; backend: Backend; got: var RefArray; ok: var bool): bool {.canFail.} =
  ## The cases of the step Casting, the limits of a dtype, and inspection. Most ask about a dtype,
  ## or answer with one: so the answer is written into `got` here.
  ## True when the case is one of them; `ok` then says whether its arguments were understood.
  let f = c.function
  result = true
  ok = true
  var good = true
  got = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
  if f == "astype":
    let to = dtypeNamed(arg(c, "dtype").str, good)
    got = toRef(values(astype(viewed(input(c, "x", backend, ok), c), to)))
  elif f == "index_array":
    got = toRef(values(input(c, "x", backend, ok)[input(c, "at", backend, good)]))
  elif f == "can_cast":
    got.dtype = "bool"
    let source = dtypeNamed(arrayArg(c, "x").dtype, ok)
    got.i.add (if canCast(source, dtypeNamed(arg(c, "dtype").str, good)): 1'i64 else: 0'i64)
  elif f == "finfo":
    let info = finfo(dtypeNamed(arrayArg(c, "x").dtype, ok))
    let field = arg(c, "field").str
    got.dtype = name(info.dtype)
    if field == "bits":
      got.dtype = "int64"
      got.i.add int64(info.bits)
    elif field == "eps": got.f.add info.eps
    elif field == "max": got.f.add info.max
    elif field == "min": got.f.add info.min
    elif field == "smallest_normal": got.f.add info.smallestNormal
    else: good = false
  elif f == "iinfo":
    let info = iinfo(dtypeNamed(arrayArg(c, "x").dtype, ok))
    let field = arg(c, "field").str
    if field == "bits":
      got.dtype = "int64"
      got.i.add int64(info.bits)
    else:
      let limit = (if field == "max": info.max else: info.min)
      got.dtype = name(info.dtype)
      if kind(info.dtype) == dkSigned: got.i.add limit.i
      else: got.u.add limit.u
  elif f == "result_type_many":
    var list: seq[DType] = @[]
    while good and hasArg(c, "x" & $list.len):
      list.add dtypeNamed(arrayArg(c, "x" & $list.len).dtype, good)
    got.dtype = name(resultType(list))
    got.shape = @[0]
  elif f == "result_type_number":
    let d = dtypeNamed(arrayArg(c, "x").dtype, ok)
    let number = arg(c, "number")
    got.shape = @[0]
    if number.kind == "int": got.dtype = name(resultType(d, number.intValue))
    elif number.kind == "float": got.dtype = name(resultType(d, number.floatValue))
    elif number.kind == "complex": got.dtype = name(resultType(d, number(number)))
    else: got.dtype = name(resultType(d, number.boolValue))
  elif f == "default_dtypes":
    let all = arrayNamespaceInfo().defaultDtypes(backend)
    let kind = spaced(arg(c, "kind").str)
    got.shape = @[0]
    if kind == "real floating": got.dtype = name(all.realFloating)
    elif kind == "complex floating": got.dtype = name(all.complexFloating)
    elif kind == "integral": got.dtype = name(all.integral)
    elif kind == "indexing": got.dtype = name(all.indexing)
    else: good = false
  elif f == "dtypes":
    let some = arrayNamespaceInfo().dtypes(spaced(arg(c, "kind").str), backend)
    got.dtype = "bool"
    for d in arrayNamespaceInfo().dtypes(backend):
      var found = 0'i64
      for s in some:
        if s == d: found = 1'i64
      got.i.add found
    got.shape = @[got.i.len]
  else: result = false
  if not good: ok = false

proc spreadAndPlaces(c: RefCase; backend: Backend; y: var Array; ok: var bool): bool {.canFail.} =
  ## The functions of the step What the formulas wait for: `var`, `std`, `argmax`, `argmin`.
  let f = c.function
  result = f == "var" or f == "std" or f == "argmax" or f == "argmin"
  if not result: return
  ok = true
  let x = viewed(input(c, "x", backend, ok), c)
  let axis = arg(c, "axis")
  let keep = arg(c, "keepdims").boolValue
  if f == "argmax":
    y = (if axis.kind == "int": argmax(x, axis.intValue, keep) else: argmax(x, keep))
  elif f == "argmin":
    y = (if axis.kind == "int": argmin(x, axis.intValue, keep) else: argmin(x, keep))
  else:
    let given = arg(c, "correction")
    var correction = 0.0
    if given.kind == "int": correction = float(given.intValue)
    elif given.kind == "float": correction = given.floatValue
    if axis.kind == "int": y = variance(x, axis.intValue, correction, keep)
    elif axis.kind == "ints": y = variance(x, axis.ints, correction, keep)
    else: y = variance(x, correction, keep)
    if f == "std":
      if axis.kind == "int": y = std(x, axis.intValue, correction, keep)
      elif axis.kind == "ints": y = std(x, axis.ints, correction, keep)
      else: y = std(x, correction, keep)

proc shapesAndSets(c: RefCase; backend: Backend; y: var Array; ok: var bool): bool {.canFail.} =
  ## The functions of the step Shapes, sets and searching. Where a function answers with
  ## several arrays, `part` says which one the case holds.
  let f = c.function
  result = true
  ok = true
  var good = true
  let part = arg(c, "part")
  if f == "eye":
    let d = dtypeNamed(arg(c, "dtype").str, good)
    y = eye(arg(c, "n_rows").intValue, intOr(arg(c, "n_cols"), unset), arg(c, "k").intValue, d, backend)
  elif f == "tril" or f == "triu":
    let x = viewed(input(c, "x", backend, good), c)
    let k = intOr(arg(c, "k"), 0)
    y = (if f == "tril": tril(x, k) else: triu(x, k))
  elif f == "meshgrid": y = meshgrid(several(c, backend, good), arg(c, "indexing").str)[part.intValue]
  elif f == "asarray":
    y = asarray(input(c, "x", backend, good), dtypeNamed(arg(c, "dtype").str, good))
  elif f == "moveaxis":
    let x = input(c, "x", backend, good)
    let source = arg(c, "source")
    let destination = arg(c, "destination")
    if source.kind == "int": y = moveaxis(x, source.intValue, destination.intValue)
    else: y = moveaxis(x, source.ints, destination.ints)
  elif f == "flip" and arg(c, "axis").kind == "ints":
    y = flip(input(c, "x", backend, good), arg(c, "axis").ints)
  elif f == "roll":
    let x = viewed(input(c, "x", backend, good), c)
    let shift = arg(c, "shift")
    let axis = arg(c, "axis")
    if axis.kind == "none" or not hasArg(c, "axis"): y = roll(x, shift.intValue)
    elif axis.kind == "int": y = roll(x, shift.intValue, axis.intValue)
    elif shift.kind == "int": y = roll(x, shift.intValue, axis.ints)
    else: y = roll(x, shift.ints, axis.ints)
  elif f == "tile":
    let x = viewed(input(c, "x", backend, good), c)
    let times = arg(c, "repetitions")
    y = (if times.kind == "int": tile(x, times.intValue) else: tile(x, times.ints))
  elif f == "unstack": y = unstack(input(c, "x", backend, good), arg(c, "axis").intValue)[part.intValue]
  elif f == "broadcast_arrays": y = broadcastArrays(several(c, backend, good))[part.intValue]
  elif f == "broadcast_shapes":
    var shapes: seq[seq[int]] = @[]
    while hasArg(c, "shape" & $shapes.len): shapes.add arg(c, "shape" & $shapes.len).ints
    y = asarray(broadcastShapes(shapes), backend = backend)
  elif f == "diff" and (hasArg(c, "prepend") or hasArg(c, "append")):
    let x = input(c, "x", backend, good)
    let axis = intOr(arg(c, "axis"), -1)
    let n = intOr(arg(c, "n"), 1)
    if not hasArg(c, "append"): y = diff(x, prepend = input(c, "prepend", backend, good), axis = axis, n = n)
    elif not hasArg(c, "prepend"): y = diff(x, append = input(c, "append", backend, good), axis = axis, n = n)
    else: y = diff(x, input(c, "prepend", backend, good), input(c, "append", backend, good), axis, n)
  elif f == "unique_all":
    let u = uniqueAll(input(c, "x", backend, good))
    if part.str == "values": y = u.values
    elif part.str == "indices": y = u.indices
    elif part.str == "inverse_indices": y = u.inverseIndices
    else: y = u.counts
  elif f == "unique_counts":
    let u = uniqueCounts(input(c, "x", backend, good))
    y = (if part.str == "values": u.values else: u.counts)
  elif f == "unique_inverse":
    let u = uniqueInverse(input(c, "x", backend, good))
    y = (if part.str == "values": u.values else: u.inverseIndices)
  elif f == "isin":
    let invert = arg(c, "invert").boolValue
    if arg(c, "x1").kind == "int": y = isin(arg(c, "x1").intValue, input(c, "x2", backend, good), invert)
    elif arg(c, "x2").kind == "int": y = isin(input(c, "x1", backend, good), arg(c, "x2").intValue, invert)
    else: y = isin(input(c, "x1", backend, good), input(c, "x2", backend, good), invert)
  elif f == "where" and not (arg(c, "x1").kind == "array" and arg(c, "x2").kind == "array"):
    let condition = input(c, "condition", backend, good)
    let x1 = arg(c, "x1")
    let x2 = arg(c, "x2")
    if x1.kind == "array":
      let x = input(c, "x1", backend, good)
      if x2.kind == "int": y = where(condition, x, x2.intValue)
      elif x2.kind == "float": y = where(condition, x, x2.floatValue)
      else: y = where(condition, x, x2.boolValue)
    elif x2.kind == "array":
      let x = input(c, "x2", backend, good)
      if x1.kind == "int": y = where(condition, x1.intValue, x)
      elif x1.kind == "float": y = where(condition, x1.floatValue, x)
      else: y = where(condition, x1.boolValue, x)
    elif x1.kind == "int": y = where(condition, x1.intValue, x2.intValue)
    elif x1.kind == "float": y = where(condition, x1.floatValue, x2.floatValue)
    else: y = where(condition, x1.boolValue, x2.boolValue)
  elif f == "take_along_axis":
    y = takeAlongAxis(viewed(input(c, "x", backend, good), c), input(c, "indices", backend, good), intOr(arg(c, "axis"), -1))
  elif f == "tensordot":
    let x1 = input(c, "x1", backend, good)
    let x2 = input(c, "x2", backend, good)
    if hasArg(c, "axes1"): y = tensordot(x1, x2, (arg(c, "axes1").ints, arg(c, "axes2").ints))
    else: y = tensordot(x1, x2, intOr(arg(c, "axes"), 2))
  elif f == "diagonal": y = diagonal(viewed(input(c, "x", backend, good), c), intOr(arg(c, "offset"), 0))
  elif f == "trace":
    let x = viewed(input(c, "x", backend, good), c)
    if hasArg(c, "dtype"): y = trace(x, dtypeNamed(arg(c, "dtype").str, good))
    else: y = trace(x, intOr(arg(c, "offset"), 0))
  elif f == "outer": y = outer(input(c, "x1", backend, good), input(c, "x2", backend, good))
  elif f == "cross":
    y = cross(input(c, "x1", backend, good), input(c, "x2", backend, good), intOr(arg(c, "axis"), -1))
  elif f == "matrix_power": y = matrixPower(input(c, "x", backend, good), arg(c, "n").intValue)
  elif f == "vector_norm" or f == "matrix_norm":
    let x = viewed(input(c, "x", backend, good), c)
    let keep = arg(c, "keepdims").boolValue
    let named = arg(c, "ord").kind == "str"
    var p = 2.0
    if arg(c, "ord").kind == "int": p = float(arg(c, "ord").intValue)
    elif arg(c, "ord").kind == "float": p = arg(c, "ord").floatValue
    let axis = arg(c, "axis")
    if named: y = matrixNorm(x, arg(c, "ord").str, keep)
    elif f == "matrix_norm": y = matrixNorm(x, p, keep)
    elif axis.kind == "int": y = vectorNorm(x, axis.intValue, p, keep)
    elif axis.kind == "ints": y = vectorNorm(x, axis.ints, p, keep)
    else: y = vectorNorm(x, p, keep)
  elif f == "vecdot":
    y = vecdot(input(c, "x1", backend, good), input(c, "x2", backend, good), intOr(arg(c, "axis"), -1))
  else: result = false
  if not good: ok = false

proc fitsInt(x: int64): bool = x >= int64(low(int)) and x <= int64(high(int))

proc sizeOf(c: RefCase; whole: var bool): seq[int] =
  ## The `size` of a random draw: `whole` is false when NumPy was given none (one number).
  let a = arg(c, "size")
  whole = a.kind == "ints"
  if whole: result = a.ints
  else: result = @[]

proc drawBefore(rng: RandomState; script: string) {.canFail.} =
  ## What a case draws before the call it records: `name:n` steps joined by commas, the same
  ## as `random_before` in tools/reference.py.
  var first = 0
  while first < script.len:
    var last = find(script, ',', first, script.len - 1)
    if last < 0: last = script.len
    let colon = find(script, ':', first, last - 1)
    var name = ""
    var k = first
    while k < colon:
      name.add script[k]
      k = k + 1
    let n = wholeNumber(script, colon + 1, last - 1)
    if name == "random_sample": discard rng.randomSample(n)
    elif name == "standard_normal": discard rng.standardNormal(n)
    elif name == "one_normal":
      var j = 0
      while j < n:
        discard rng.standardNormal()
        j = j + 1
    elif name == "randint": discard rng.randint(0, 100, n)
    elif name == "bytes8": discard rng.randint(0, 200, n, dtype = dtUint8)
    elif name == "shuffle": rng.shuffle(arange(n))
    else: fail("no step " & name)
    first = last + 1

proc randoms(c: RefCase; backend: Backend; y: var Array; ok, notYet, lacking: var bool): bool {.canFail.} =
  ## The cases of the step Random numbers: a seed, what is drawn before, then one call of the
  ## generator. True when the case is one of them. `notYet` when a number of the case does not
  ## fit an `int` of the target (JavaScript's has 32 bits).
  let f = c.function
  if not (f == "random_sample" or (f.len > 7 and f[0] == 'r' and f[1] == 'a' and f[2] == 'n' and
          f[3] == 'd' and f[4] == 'o' and f[5] == 'm' and f[6] == '_')):
    return false
  result = true
  ok = true
  var good = true
  if f == "random_shuffle" and not has(backend, capIndexed):
    lacking = true
    return true
  let s = arrayArg(c, "seed")
  var rng = randomState(0)
  if s.shape.len == 0: rng = randomState(uint32(s.u[0]))
  else:
    var words: seq[int] = @[]
    for x in s.i: words.add int(x)
    rng = randomState(words)
  if hasArg(c, "before"): drawBefore(rng, arg(c, "before").str)
  var whole = false
  var dims: seq[int] = @[]
  if hasArg(c, "size"): dims = sizeOf(c, whole)
  if f == "random_sample":
    if whole: y = rng.randomSample(dims, backend)
    else: y = asarray(rng.randomSample(), backend = backend)
  elif f == "random_uniform":
    let lo = arg(c, "low").floatValue
    let hi = arg(c, "high").floatValue
    if whole: y = rng.uniform(lo, hi, dims, backend)
    else: y = asarray(rng.uniform(lo, hi), backend = backend)
  elif f == "random_standard_normal":
    if whole: y = rng.standardNormal(dims, backend)
    else: y = asarray(rng.standardNormal(), backend = backend)
  elif f == "random_normal":
    let loc = arg(c, "loc").floatValue
    let scale = arg(c, "scale").floatValue
    if whole: y = rng.normal(loc, scale, dims, backend)
    else: y = asarray(rng.normal(loc, scale), backend = backend)
  elif f == "random_exponential":
    let scale = arg(c, "scale").floatValue
    if whole: y = rng.exponential(scale, dims, backend)
    else: y = asarray(rng.exponential(scale), backend = backend)
  elif f == "random_randint":
    let lo = arrayArg(c, "low").i[0]
    let hi = arrayArg(c, "high").i[0]
    if not fitsInt(lo) or not fitsInt(hi):
      notYet = true
      return true
    let d = dtypeNamed(arg(c, "dtype").str, good)
    if whole or d != dtInt64: y = rng.randint(int(lo), int(hi), dims, d, backend)
    else: y = asarray(rng.randint(int(lo), int(hi)), backend = backend)
  elif f == "random_permutation":
    if hasArg(c, "n"): y = rng.permutation(arg(c, "n").intValue, backend)
    else: y = rng.permutation(input(c, "x", backend, good))
  elif f == "random_shuffle":
    y = input(c, "x", backend, good)
    rng.shuffle(y)
  elif f == "random_choice":
    let replace = arg(c, "replace").boolValue
    if hasArg(c, "a"):
      let a = arg(c, "a").intValue
      if hasArg(c, "p"):
        let p = input(c, "p", backend, good)
        if whole: y = rng.choice(a, dims, p, replace)
        else: y = asarray(rng.choice(a, p, replace), backend = backend)
      elif whole: y = rng.choice(a, dims, replace, backend)
      else: y = asarray(rng.choice(a, replace), backend = backend)
    else:
      let x = input(c, "x", backend, good)
      if hasArg(c, "p"):
        let p = input(c, "p", backend, good)
        if whole: y = rng.choice(x, dims, p, replace)
        else: y = rng.choice(x, p, replace)
      elif whole: y = rng.choice(x, dims, replace)
      else: y = rng.choice(x, replace)
  else: result = false
  if not good: ok = false

proc ofParts(c: RefCase; backend: Backend; y: var Array; ok: var bool): bool {.canFail.} =
  ## The functions of the step Complex numbers.
  let f = c.function
  result = true
  ok = true
  if f == "complex": y = complex(input(c, "re", backend, ok), input(c, "im", backend, ok))
  elif f == "conj": y = conj(input(c, "x", backend, ok))
  elif f == "real": y = real(input(c, "x", backend, ok))
  elif f == "imag": y = imag(input(c, "x", backend, ok))
  elif f == "sum_tiled":
    # a long array, written short in the file
    let row = input(c, "x", backend, ok)
    let long = tile(row, @[arg(c, "times").intValue])
    let view = arg(c, "view").str
    if view == "whole": y = sum(long)
    elif view == "reversed": y = sum(flip(long))
    else: y = sum(slice(reshape(long, @[-1, size(row)]), 1, step = 2).T)
  else: result = false

proc alongAxes(c: RefCase; x: Array; norm: string): Array {.canFail.} =
  ## A transform along several axes, with the arguments a case has.
  let f = c.function
  let axes = arg(c, "axes").ints
  if hasArg(c, "s"):
    let s = arg(c, "s").ints
    if f == "fftn": result = fftn(x, axes, s, norm)
    elif f == "ifftn": result = ifftn(x, axes, s, norm)
    elif f == "rfftn": result = rfftn(x, axes, s, norm)
    else: result = irfftn(x, axes, s, norm)
  elif hasArg(c, "axes"):
    if f == "fftn": result = fftn(x, axes, norm)
    elif f == "ifftn": result = ifftn(x, axes, norm)
    elif f == "rfftn": result = rfftn(x, axes, norm)
    else: result = irfftn(x, axes, norm)
  elif f == "fftn": result = fftn(x, norm)
  elif f == "ifftn": result = ifftn(x, norm)
  elif f == "rfftn": result = rfftn(x, norm)
  else: result = irfftn(x, norm)

proc transforms(c: RefCase; backend: Backend; y: var Array; ok: var bool): bool {.canFail.} =
  ## The functions of the step Fourier transforms.
  let f = c.function
  result = true
  ok = true
  if f == "fftfreq": y = fftfreq(arg(c, "n").intValue, arg(c, "d").floatValue, backend)
  elif f == "rfftfreq": y = rfftfreq(arg(c, "n").intValue, arg(c, "d").floatValue, backend)
  elif f == "fft" or f == "ifft" or f == "rfft" or f == "irfft" or f == "hfft" or f == "ihfft":
    let x = viewed(input(c, "x", backend, ok), c)
    let n = intOr(arg(c, "n"), unset)
    let axis = intOr(arg(c, "axis"), -1)
    let norm = (if hasArg(c, "norm"): arg(c, "norm").str else: "backward")
    if f == "fft": y = fft(x, n, axis, norm)
    elif f == "ifft": y = ifft(x, n, axis, norm)
    elif f == "rfft": y = rfft(x, n, axis, norm)
    elif f == "irfft": y = irfft(x, n, axis, norm)
    elif f == "hfft": y = hfft(x, n, axis, norm)
    else: y = ihfft(x, n, axis, norm)
  elif f == "fftn" or f == "ifftn" or f == "rfftn" or f == "irfftn":
    y = alongAxes(c, input(c, "x", backend, ok), (if hasArg(c, "norm"): arg(c, "norm").str else: "backward"))
  elif f == "fftshift" or f == "ifftshift":
    let x = input(c, "x", backend, ok)
    let axes = arg(c, "axes")
    if f == "fftshift":
      if axes.kind == "int": y = fftshift(x, axes.intValue)
      elif axes.kind == "ints": y = fftshift(x, axes.ints)
      else: y = fftshift(x)
    elif axes.kind == "int": y = ifftshift(x, axes.intValue)
    elif axes.kind == "ints": y = ifftshift(x, axes.ints)
    else: y = ifftshift(x)
  else: result = false

proc compute(c: RefCase; backend: Backend; got: var RefArray; notYet, lacking: var bool): bool {.canFail.} =
  ## Computes a case on a backend. False when the library has no such function (or the case has
  ## arguments it does not read yet); `notYet` when it has the function and not for this dtype;
  ## `lacking` when the backend does not have the capability the function needs.
  result = false
  notYet = false
  lacking = false
  var ok = false
  let views = c.function == "reshape" or c.function == "permute_dims" or c.function == "flip" or
              c.function == "matrix_transpose" or c.function == "broadcast_to" or c.function == "slice"
  var answer = asarray(valuesOf(@[false]), backend)
  if randoms(c, backend, answer, ok, notYet, lacking):
    if lacking or notYet or not ok: return false
    got = toRef(values(answer))
    result = true
  elif aboutDtypes(c, backend, got, ok):
    result = ok
  elif shapesAndSets(c, backend, answer, ok):
    if ok: got = toRef(values(answer))
    result = ok
  elif operators(c, backend, answer, ok, lacking):
    if lacking or not ok: return false
    got = toRef(values(answer))
    var called = answer
    if byFunction(c, backend, called) and not compare(c, toRef(values(called))).ok:
      fail("the operator is right, and the function of the same case is not")
    result = true
  elif spreadAndPlaces(c, backend, answer, ok):
    if ok: got = toRef(values(answer))
    result = ok
  elif thirty(c, backend, answer, ok):
    if not ok: return false
    got = toRef(values(answer))
    result = true
  elif ofParts(c, backend, answer, ok):
    if ok: got = toRef(values(answer))
    result = ok
  elif transforms(c, backend, answer, ok):
    if ok: got = toRef(values(answer))
    result = ok
  elif views:
    if not has(backend, capShaped):
      lacking = true
      return false
    let v = toValues(arrayArg(c, "x"), ok)
    if not ok: return false
    let x = asarray(v, backend)
    var y = x
    if c.function == "reshape": y = reshape(x, arg(c, "shape").ints)
    elif c.function == "permute_dims": y = permuteDims(x, arg(c, "axes").ints)
    elif c.function == "matrix_transpose": y = matrixTranspose(x)
    elif c.function == "broadcast_to": y = broadcastTo(x, arg(c, "shape").ints)
    elif c.function == "flip":
      let axis = arg(c, "axis")
      if axis.kind == "none": y = flip(x)
      else: y = flip(x, axis.intValue)
    else:
      y = slice(x, arg(c, "axis").intValue, intOr(arg(c, "start"), unset),
                intOr(arg(c, "stop"), unset), intOr(arg(c, "step"), 1))
    got = toRef(values(y))
    result = true
  elif c.function == "square" or c.function == "reciprocal" or c.function == "positive":
    let x = asarray(toValues(arrayArg(c, "x"), ok), backend)      # written with other functions
    if c.function == "square": answer = square(x)
    elif c.function == "reciprocal": answer = reciprocal(x)
    else: answer = +x
    got = toRef(values(answer))
    result = true
  elif c.args.len == 1 and hasArg(c, "x"):
    let op = unaryNamed(c.function, ok)
    if not ok: return false
    let x = toValues(arrayArg(c, "x"), ok)
    if not ok: return false
    if not supports(op, x.dtype):
      notYet = true
      return false
    got = toRef(values(apply(op, asarray(x, backend))))
    result = true
  elif c.args.len == 2 and hasArg(c, "x1") and hasArg(c, "x2"):
    let op = binaryNamed(c.function, ok)
    if not ok: return false
    let x1 = toValues(arrayArg(c, "x1"), ok)
    if not ok: return false
    let x2 = toValues(arrayArg(c, "x2"), ok)
    if not ok: return false
    let t = promote(x1.dtype, x2.dtype, ok)
    if not ok or not supports(op, operandDType(op, t)):
      notYet = true
      return false
    got = toRef(values(apply(op, asarray(x1, backend), asarray(x2, backend))))
    result = true

proc held(name: string; backend: Backend): bool =
  var ok = false
  result = dtypeNamed(name, ok) in dtypes(arrayNamespaceInfo(), backend)

proc narrowed(a: var RefArray; backend: Backend): bool =
  ## Whole numbers of 64 bits as 32, for a backend that has only those: false when one does not fit, or the dtype is another one it lacks.
  result = true
  if held(a.dtype, backend): return
  if a.dtype == "int64":
    for x in a.i:
      if x < -2147483648'i64 or x > 2147483647'i64: return false
    a.dtype = "int32"
  elif a.dtype == "uint64":
    for x in a.u:
      if x > 4294967295'u64: return false
    a.dtype = "uint32"
  else: result = false

proc computesIn32Bits(backend: Backend): bool = name(backend) == "gpu"
  ## Whether the backend has functions of its own, computed with 32 bits, and adds in an order of its own: a GPU. (`half` has no 64 bits
  ## either, and computes as the CPU backend does.)

proc asked*(c: RefCase; backend: Backend; good: var bool): RefCase =
  ## The case as a backend without every dtype can be asked it. `good` is false when it cannot: the case is about a dtype the backend lacks.
  ## Whole numbers have 32 bits there, and where NumPy answers `float64` to numbers that are not, the answer is NumPy's rounded to `float32`,
  ## two units in the last place allowed for what was rounded on the way.
  result = c
  good = true
  let f = c.function
  if computesIn32Bits(backend):
    # 4 units from the exact answer (decision 0117), and NumPy's own are up to 2 from it
    if result.tol > 0: result.tol = 6
    # many numbers multiplied, or their squares added, in another order
    elif f == "prod" or f == "var" or f == "std" or f == "vector_norm" or f == "matrix_norm": result.tol = 4
  if held("int64", backend) and held("float64", backend) and held("complex128", backend): return
  if f == "finfo" or f == "iinfo" or f == "can_cast" or f == "result_type_many" or f == "result_type_number":
    return                                      # about dtypes alone, whatever backend there is
  if f == "dtypes" or ((f == "irfft" or f == "hfft") and not held("complex64", backend)):
    good = false                                # a list of all of them; a transform that starts from complex numbers
  for k in 0 ..< result.args.len:
    let name = result.args[k].name
    if result.args[k].kind == "array" and name != "seed" and name != "low" and name != "high":
      if not narrowed(result.args[k].arr, backend): good = false
    elif name == "dtype" and not held(result.args[k].str, backend): good = false
    elif result.args[k].kind == "complex": good = false
  if result.expected.dtype == "float64" and not held("float64", backend):
    result.expected.dtype = "float32"
    for k in 0 ..< result.expected.f.len: result.expected.f[k] = toSingle(result.expected.f[k])
    if result.tol < 2: result.tol = 2
    if f == "arange": result.signal = 4         # NumPy adds up a step already rounded
  elif not narrowed(result.expected, backend): good = false

proc answer*(c: RefCase; backend: Backend; got: var RefArray; notYet, lacking: var bool;
            failure: var string): bool =
  ## `compute`, with a failure of the library caught: it is an error of the case, with its
  ## message, not the end of the test.
  result = false
  failure = ""
  when failuresCanBeCaught:
    try:
      result = compute(c, backend, got, notYet, lacking)
    except ArrayError as e:
      failure = e.msg
  else:
    result = compute(c, backend, got, notYet, lacking)

const anotherLibrary = defined(macosx)
  ## Whether `exp`, `log1p` and `pow` are not those of the C library that NumPy's answers were made with: Apple's have another last digit.

proc nearWithAnotherLibrary(c: RefCase; got: RefArray): bool =
  ## Whether an answer is NumPy's but for the last digit of a function of the C library, where that digit was made larger afterwards:
  ##
  ## - `logaddexp` adds a logarithm to its largest argument, and the two may nearly cancel: the distance is measured beside the largest argument (decision 0117);
  ## - a number a few units below the largest there is may come out as the one after it, which is infinity.
  result = false
  if not anotherLibrary or c.tol == 0 or got.dtype != c.expected.dtype or got.shape != c.expected.shape or got.f.len != c.expected.f.len: return
  let one = (if isSingle(got.dtype): 1.1920928955078125e-07 else: 2.220446049250313e-16)
  let top = (if isSingle(got.dtype): 3.4028234663852886e38 else: 1.7976931348623157e308)
  result = true
  for k in 0 ..< got.f.len:
    let want = c.expected.f[k]
    if ulpDistance(got.f[k], want, isSingle(got.dtype)) <= float(c.tol): continue
    if abs(want) >= top * (1.0 - float(c.tol) * one) and abs(want) <= top and got.f[k] == want * 2.0: continue
    var largest = 0.0
    if c.function == "logaddexp":
      for x in c.args:
        if x.kind == "array":
          for i in 0 ..< x.arr.f.len:
            if (i == k or x.arr.f.len == 1) and abs(x.arr.f[i]) > largest: largest = abs(x.arr.f[i])
        elif x.kind == "float" and abs(x.floatValue) > largest: largest = abs(x.floatValue)
    if not (abs(got.f[k] - want) <= float(c.tol) * one * largest): result = false

proc isTiny(x: float): bool = x != 0.0 and abs(x) < 1.1754943508222875e-38

proc nearOnGpu(c: RefCase; backend: Backend; got: RefArray): bool =
  ## Whether an answer that is not NumPy's is one that a backend with 32 bits may give.
  ##
  ## - Below 1.2e-38 an argument may be read as 0 and an answer may be 0 (decision 0117): many GPUs have nothing there.
  ## - A sum is added in another order (decision 0121). What an order can change grows with the numbers that are added, and not with their sum: so
  ##   the distance is compared with the same sum of their sizes, one unit in the last place of it.
  ## - The mean that a variance is measured from is a rounding away too, and that counts squared.
  result = false
  if not computesIn32Bits(backend) or got.f.len == 0 or got.f.len != c.expected.f.len or got.shape != c.expected.shape: return
  let one = 1.1920928955078125e-07
  let isSum = c.function == "sum" or c.function == "mean" or c.function == "trace"
  var total = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
  var largest = 0.0
  if isSum or c.function == "var":
    var sizes = c
    for k in 0 ..< sizes.args.len:
      if sizes.args[k].kind == "array":
        for i in 0 ..< sizes.args[k].arr.f.len:
          sizes.args[k].arr.f[i] = abs(sizes.args[k].arr.f[i])
          if sizes.args[k].arr.f[i] > largest: largest = sizes.args[k].arr.f[i]
    if isSum:
      var notYet = false
      var lacking = false
      var failure = ""
      if not answer(sizes, bkCpu, total, notYet, lacking, failure) or total.f.len != got.f.len: return
  result = true
  for k in 0 ..< got.f.len:
    let want = c.expected.f[k]
    let far = abs(got.f[k] - want)
    if got.f[k] == want or (got.f[k] != got.f[k] and want != want): continue
    if ulpDistance(got.f[k], want, true) <= float(c.tol): continue
    if isTiny(want) and abs(got.f[k]) <= 1.1754943508222875e-38: continue
    if isSum and far <= one * total.f[k]: continue
    if c.function == "var" and far <= (one * largest) * (one * largest): continue
    var fromTiny = false
    for x in c.args:
      if x.kind == "array" and x.arr.shape == c.expected.shape and k < x.arr.f.len and isTiny(x.arr.f[k]): fromTiny = true
    if not fromTiny: result = false

proc conformance*(backend: Backend; quiet: bool): Tally =
  ## Runs every case the library can answer on one backend. `quiet` prints only errors.
  result = emptyTally()
  for item in referenceValues():
    if item[0] == "result_type": continue        # not a backend's business: `promotion` below
    let file = parseReference(item[1])
    result.functions = result.functions + 1
    for p in file.problems:
      echo "ERROR reference/values/", item[0], "_values.nim: ", p
      result.errors = result.errors + 1
    var compared = 0
    var notSame = 0
    var maxUlp = 0.0
    var tolerance = 0
    for given in file.cases:
      result.cases = result.cases + 1
      var there = true
      let c = asked(given, backend, there)
      if not there:
        result.lacking = result.lacking + 1
        continue
      var got = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
      var notYet = false
      var lacking = false
      var failure = ""
      if answer(c, backend, got, notYet, lacking, failure):
        compared = compared + 1
        let v = compare(c, got)
        result.values = result.values + v.elements
        notSame = notSame + v.notSameBits
        if v.maxUlp > maxUlp: maxUlp = v.maxUlp
        if c.tol > tolerance: tolerance = c.tol
        if not v.ok and not nearOnGpu(c, backend, got) and not nearWithAnotherLibrary(c, got):
          result.errors = result.errors + 1
          for m in v.messages: echo "ERROR ", name(backend), ": ", m
      elif failure.len > 0:
        result.errors = result.errors + 1
        echo "ERROR ", name(backend), " ", c.function, " ", c.label, ": the library failed: ", failure
      elif notYet: result.notYet = result.notYet + 1
      elif lacking: result.lacking = result.lacking + 1
    result.casesCompared = result.casesCompared + compared
    if compared == 0:
      result.withoutCandidate = result.withoutCandidate + 1
      if not quiet:
        echo "conformance ", name(backend), " ", item[0], ": ", file.cases.len, " cases, nothing to compare yet"
    else:
      result.compared = result.compared + 1
      if notSame > 0 and not quiet:
        echo "conformance ", name(backend), " ", item[0], ": ", notSame, " values are not NumPy's bits, the farthest ",
          (if maxUlp >= farUlp: "far" else: $int64(maxUlp) & " ulp"), " away (", tolerance, " allowed)"
  if not quiet:
    echo "conformance ", name(backend), ": ", result.compared, " of ", result.functions, " functions compared, ",
      result.casesCompared, " of ", result.cases, " cases, ", result.notYet, " not yet, ", result.lacking, " need a capability or a dtype it lacks, ", result.values, " values, ",
      result.errors, " errors"

proc promotion*(quiet: bool): Tally =
  ## The promotion table against NumPy's `result_type`, every pair of dtypes; and the pairs
  ## NumPy answers and narry refuses (decision 0012), which have no case.
  result = emptyTally()
  result.functions = 1
  var ok = false
  for item in referenceValues():
    if item[0] != "result_type": continue
    let file = parseReference(item[1])
    for p in file.problems:
      echo "ERROR reference/values/result_type_values.nim: ", p
      result.errors = result.errors + 1
    for c in file.cases:
      result.cases = result.cases + 1
      let a = dtypeNamed(arrayArg(c, "x1").dtype, ok)
      let b = dtypeNamed(arrayArg(c, "x2").dtype, ok)
      let got = promote(a, b, ok)
      result.casesCompared = result.casesCompared + 1
      if not ok or name(got) != c.expected.dtype:
        result.errors = result.errors + 1
        echo "ERROR result_type ", c.label, ": ", (if ok: name(got) else: "refused"), ", NumPy says ", c.expected.dtype
  result.compared = 1
  # the refusals: exactly uint64 with a signed integer, both ways
  var refused = 0
  for a in DType:
    for b in DType:
      discard promote(a, b, ok)
      if not ok:
        refused = refused + 1
        let wanted = (a == dtUint64 and kind(b) == dkSigned) or (b == dtUint64 and kind(a) == dkSigned)
        if not wanted:
          result.errors = result.errors + 1
          echo "ERROR result_type ", name(a), "+", name(b), " is refused"
  if refused != 8 or result.cases + refused != 169:
    result.errors = result.errors + 1
    echo "ERROR result_type: ", result.cases, " cases and ", refused, " refusals do not make 13 x 13 pairs"
  if not quiet:
    echo "promotion: ", result.casesCompared, " pairs of dtypes as NumPy's result_type, ", refused,
      " refused, ", result.errors, " errors"
