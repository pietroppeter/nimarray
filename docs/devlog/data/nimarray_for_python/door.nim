## One door for the whole library: a function by its name in the standard, some arrays, and the
## other arguments as JSON. It needs only what `import nimarray` gives. A C ABI
## (capi.nim) and a module made with nimpy (nimpy_door.nim) are both a few lines around it.
##
## It can be this short because an array's dtype and backend are values (decisions 0011 and 0015):
## there is one type to hand over, and not one function for each dtype.
import std/[json, tables]
import nimarray
export nimarray

type Answer* = seq[Array]
  ## What a function gives: one array, or several.

proc dtypeOf*(name: string): DType =
  var ok = false
  result = dtypeNamed(name, ok)
  if not ok: fail("no dtype is called " & name)

proc backendNamed*(s: string): Backend =
  for b in Backend:
    if name(b) == s: return b
  fail("no backend is called " & s)

let everyBackend* = block:
  var names = ""
  for b in Backend: names.add (if names.len > 0: "," else: "") & name(b)
  names

proc ints(j: JsonNode): seq[int] =
  if j.kind == JInt: return @[j.getInt]
  for it in j: result.add it.getInt

# elementwise: the name in the standard, and nimarray's function
type
  OneArray = proc (x: Array): Array {.nimcall.}
  TwoArrays = proc (x1, x2: Array): Array {.nimcall.}
template one(f: untyped): OneArray = OneArray(proc (x: Array): Array {.nimcall.} = f(x))
template two(f: untyped): TwoArrays = TwoArrays(proc (x1, x2: Array): Array {.nimcall.} = f(x1, x2))
let oneArray: Table[string, OneArray] = {
  "negative": one(negative), "positive": one(positive), "abs": one(abs), "square": one(square), "reciprocal": one(reciprocal),
  "sign": one(sign), "sqrt": one(sqrt), "exp": one(exp), "log": one(log), "sin": one(sin), "cos": one(cos), "expm1": one(expm1), "log1p": one(log1p),
  "log2": one(log2), "log10": one(log10), "tan": one(tan), "asin": one(asin), "acos": one(acos), "atan": one(atan), "sinh": one(sinh), "cosh": one(cosh),
  "tanh": one(tanh), "asinh": one(asinh), "acosh": one(acosh), "atanh": one(atanh), "floor": one(floor), "ceil": one(ceil), "trunc": one(trunc),
  "round": one(round), "real": one(real), "imag": one(imag), "conj": one(conj), "logical_not": one(logicalNot), "isnan": one(isnan),
  "isfinite": one(isfinite), "isinf": one(isinf), "signbit": one(signbit), "bitwise_invert": one(bitwiseInvert),
  "matrix_transpose": one(matrixTranspose), "unique_values": one(uniqueValues)}.toTable
let twoArrays: Table[string, TwoArrays] = {
  "add": two(add), "subtract": two(subtract), "multiply": two(multiply), "divide": two(divide), "floor_divide": two(floorDivide),
  "remainder": two(remainder), "pow": two(pow), "logaddexp": two(logaddexp), "atan2": two(atan2), "hypot": two(hypot), "copysign": two(copysign),
  "nextafter": two(nextafter), "maximum": two(maximum), "minimum": two(minimum), "equal": two(equal), "not_equal": two(notEqual),
  "less": two(less), "less_equal": two(lessEqual), "greater": two(greater), "greater_equal": two(greaterEqual),
  "logical_and": two(logicalAnd), "logical_or": two(logicalOr), "logical_xor": two(logicalXor), "bitwise_and": two(bitwiseAnd),
  "bitwise_or": two(bitwiseOr), "bitwise_xor": two(bitwiseXor), "bitwise_left_shift": two(bitwiseLeftShift),
  "bitwise_right_shift": two(bitwiseRightShift), "matmul": two(matmul)}.toTable

template folded(f: untyped): untyped =
  ## A function that folds axes away: over all of them, or over the ones named.
  if axes.kind == JNull: f(x, keepdims = keepdims)
  else: f(x, axes.ints, keepdims = keepdims)
template foldedAs(f: untyped): untyped =
  ## The same, with a dtype for the answer.
  if p{"dtype"}.isNil or p["dtype"].kind == JNull: folded(f)
  elif axes.kind == JNull: f(x, dtypeOf(p["dtype"].getStr), keepdims = keepdims)
  else: f(x, axes.ints, dtypeOf(p["dtype"].getStr), keepdims = keepdims)
template spread(f: untyped): untyped =
  if axes.kind == JNull: f(x, correction = p{"correction"}.getFloat, keepdims = keepdims)
  else: f(x, axes.ints, correction = p{"correction"}.getFloat, keepdims = keepdims)
template placed(f: untyped): untyped =
  if axes.kind == JNull: f(x, keepdims = keepdims) else: f(x, axes.getInt, keepdims = keepdims)

proc call*(name: string; xs: seq[Array]; p: JsonNode): Answer =
  ## Calls a function of the standard. Fails with `ArrayError`, as nimarray does.
  if name in oneArray: return @[oneArray[name](xs[0])]
  if name in twoArrays: return @[twoArrays[name](xs[0], xs[1])]
  let none = newJNull()
  let axes = (if p{"axis"}.isNil: none else: p["axis"])
  let keepdims = p{"keepdims"}.getBool
  let on = (if p{"backend"}.isNil: defaultBackend else: backendNamed(p["backend"].getStr))
  template x: Array = xs[0]
  template axis(default: int): int = (if axes.kind == JInt: axes.getInt else: default)
  template dt(default: DType): DType =
    (if p{"dtype"}.isNil or p["dtype"].kind == JNull: default else: dtypeOf(p["dtype"].getStr))
  case name
  # folds
  of "sum": @[foldedAs(sum)]
  of "prod": @[foldedAs(prod)]
  of "max": @[folded(max)]
  of "min": @[folded(min)]
  of "any": @[folded(any)]
  of "all": @[folded(all)]
  of "mean": @[folded(mean)]
  of "count_nonzero": @[folded(countNonzero)]
  of "var": @[spread(variance)]
  of "std": @[spread(std)]
  of "argmax": @[placed(argmax)]
  of "argmin": @[placed(argmin)]
  of "cumulative_sum", "cumulative_prod":
    let y = (if p{"dtype"}.isNil or p["dtype"].kind == JNull: x else: astype(x, dt(dtFloat64)))
    let first = p{"include_initial"}.getBool
    if axes.kind == JNull and ndim(x) != 1: fail(name & " of an array with " & $ndim(x) & " axes needs one named")
    let along = axis(0)
    @[if name == "cumulative_sum": cumulativeSum(y, along, first) else: cumulativeProd(y, along, first)]
  # making arrays
  of "full": @[filled(dt(dtFloat64), p["shape"].ints, scalar(p["value"].getFloat, dt(dtFloat64)), on)]
  of "full_int": @[filled(dt(dtInt64), p["shape"].ints, scalar(p["value"].getInt, dt(dtInt64)), on)]
  of "arange_int": @[arange(p["start"].getInt, p["stop"].getInt, p["step"].getInt, dt(dtInt64), on)]
  of "arange": @[arange(p["start"].getFloat, p["stop"].getFloat, p["step"].getFloat, dt(dtFloat64), on)]
  of "linspace": @[linspace(p["start"].getFloat, p["stop"].getFloat, p["num"].getInt, p["endpoint"].getBool, dt(dtFloat64), on)]
  of "eye": @[eye(p["n_rows"].getInt, p["n_cols"].getInt, p["k"].getInt, dt(dtFloat64), on)]
  of "tril": @[tril(x, p["k"].getInt)]
  of "triu": @[triu(x, p["k"].getInt)]
  of "meshgrid": meshgrid(xs, p["indexing"].getStr)
  of "astype": @[astype(x, dtypeOf(p["dtype"].getStr), p{"copy"}.getBool(true))]
  of "copy": @[copy(x)]
  of "to": @[to(x, on)]
  # shapes
  of "reshape":
    if p{"copy"}.isNil or p["copy"].kind == JNull: @[reshape(x, p["shape"].ints)]
    else: @[reshape(x, p["shape"].ints, p["copy"].getBool)]
  of "permute_dims": @[permuteDims(x, p["axes"].ints)]
  of "expand_dims": @[expandDims(x, axis(0))]
  of "squeeze": @[squeeze(x, axis(0))]
  of "broadcast_to": @[broadcastTo(x, p["shape"].ints)]
  of "broadcast_arrays": broadcastArrays(xs)
  of "concat": @[concat(xs, axis(0))]
  of "stack": @[stack(xs, axis(0))]
  of "unstack": unstack(x, axis(0))
  of "flip": @[if axes.kind == JNull: flip(x) else: flip(x, axes.ints)]
  of "moveaxis": @[moveaxis(x, p["source"].ints, p["destination"].ints)]
  of "roll":
    if axes.kind == JNull: @[roll(x, p["shift"].getInt)]
    else: @[roll(x, p["shift"].ints, axes.ints)]
  of "tile": @[tile(x, p["repetitions"].ints)]
  of "repeat":
    if xs.len == 2: @[if axes.kind == JNull: repeat(x, xs[1]) else: repeat(x, xs[1], axes.getInt)]
    else: @[if axes.kind == JNull: repeat(x, p["repeats"].getInt) else: repeat(x, p["repeats"].getInt, axes.getInt)]
  # choosing and searching
  of "slice": @[slice(x, p["axis"].getInt, p{"start"}.getInt(unset), p{"stop"}.getInt(unset), p["step"].getInt)]
  of "pick": @[pick(x, p["axis"].getInt, p["at"].getInt)]
  of "take": @[take(x, xs[1], axis(0))]
  of "take_where": @[takeWhere(x, xs[1], axis(0))]
  of "take_along_axis": @[takeAlongAxis(x, xs[1], axis(-1))]
  of "write": write(x, xs[1]); @[]
  of "write_where": writeWhere(x, xs[1], xs[2]); @[]
  of "scatter": scatter(x, xs[1], axis(0), p["axes"].getInt, xs[2]); @[]
  of "where": @[where(x, xs[1], xs[2])]
  of "clip": @[clip(x, xs[1], xs[2])]
  of "nonzero": nonzero(x)
  of "searchsorted":
    @[if xs.len == 3: searchsorted(x, xs[1], xs[2], p["side"].getStr) else: searchsorted(x, xs[1], p["side"].getStr)]
  of "sort": @[sort(x, axis(-1), p["descending"].getBool)]
  of "argsort": @[argsort(x, axis(-1), p["descending"].getBool)]
  of "diff": @[diff(x, axis(-1), p["n"].getInt)]
  of "isin": @[isin(x, xs[1], p["invert"].getBool)]
  of "unique_all":
    let u = uniqueAll(x)
    @[u.values, u.indices, u.inverseIndices, u.counts]
  of "unique_counts":
    let u = uniqueCounts(x)
    @[u.values, u.counts]
  of "unique_inverse":
    let u = uniqueInverse(x)
    @[u.values, u.inverseIndices]
  # products
  of "vecdot": @[vecdot(x, xs[1], axis(-1))]
  of "tensordot":
    if p["axes"].kind == JInt: @[tensordot(x, xs[1], p["axes"].getInt)]
    else: @[tensordot(x, xs[1], (p["axes"][0].ints, p["axes"][1].ints))]
  else: fail("nimarray has no " & name); @[]

# ---- Numbers through the door, as bytes. They are copied: nimarray's public interface has no
# address to give. The step The backend behind a C ABI is where that changes.

template each(d: DType; loop: untyped) =
  ## A loop written once for every width a number may have.
  case d
  of dtBool: loop(bool)
  of dtInt8: loop(int8)
  of dtInt16: loop(int16)
  of dtInt32: loop(int32)
  of dtInt64: loop(int64)
  of dtUint8: loop(uint8)
  of dtUint16: loop(uint16)
  of dtUint32: loop(uint32)
  of dtUint64: loop(uint64)
  of dtFloat32, dtComplex64: loop(float32)
  of dtFloat64, dtComplex128: loop(float64)

proc fromBytes*(d: DType; shape: seq[int]; source: pointer; on: Backend): Array =
  ## An array from numbers that lie in reading order at an address.
  var v = emptyValues(d, shape)
  let n = size(shape) * (if isComplex(d): 2 else: 1)
  template loop(N: typedesc) =
    let row = cast[ptr UncheckedArray[N]](source)
    when N is SomeFloat:
      v.f = newSeq[float](n)
      for i in 0 ..< n: v.f[i] = float(row[i])
    elif N is SomeUnsignedInt:
      v.u = newSeq[uint64](n)
      for i in 0 ..< n: v.u[i] = uint64(row[i])
    else:
      v.i = newSeq[int64](n)
      for i in 0 ..< n: v.i[i] = int64(row[i])
  each(d, loop)
  asarray(v, on)

proc toBytes*(a: Array; target: pointer) =
  ## The numbers of an array written in reading order at an address, at their own width.
  let v = values(a)
  template loop(N: typedesc) =
    let row = cast[ptr UncheckedArray[N]](target)
    when N is SomeFloat:
      for i, it in v.f: row[i] = N(it)
    elif N is bool:
      for i, it in v.i: row[i] = it != 0
    elif N is SomeUnsignedInt:
      for i, it in v.u: row[i] = N(it)
    else:
      for i, it in v.i: row[i] = N(it)
  each(dtype(a), loop)

# ---- An array as a handle: a number the other language keeps and gives back

type Box = object
  a: Array

proc handle*(a: Array): int =
  let b = createShared(Box)
  b.a = a
  cast[int](b)
proc held*(h: int): Array = cast[ptr Box](h).a
proc release*(h: int) =
  let b = cast[ptr Box](h)
  `=destroy`(b[])
  deallocShared(b)
