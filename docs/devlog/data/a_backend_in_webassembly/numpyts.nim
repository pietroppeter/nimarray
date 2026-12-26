## A backend from outside whose arrays are those of numpy-ts (https://github.com/dupontcyborg/numpy-ts), NumPy's
## functions for JavaScript with their loops in WebAssembly. JavaScript only:
##
##   nim js -d:nodejs --path:<this folder> -d:nimarrayBackends=numpyts program.nim
##
## The numbers live in WebAssembly's memory. nimarray keeps how to read them (shape, strides, offset), so a view asks
## numpy-ts nothing. What numpy-ts does not answer with NumPy's numbers goes to the CPU backend and back (`theirs`).
when not defined(js): {.error: "numpy-ts is a JavaScript library: build with nim js".}
import std/jsffi
import nimarray/[dtypes, values, scalars, ops, shapes, reshaping, concepts]
import nimarray/compat/[failing, numbers]
import nimarray/backends/cpu
import nimarray/backends/cpu/buffers
include nimarray/compat/canfail

# ---- numpy-ts, as Nim sees it

# in a page, a script of type module puts the library in `globalThis.numpyts` before the program starts
{.emit: "var numpyts = globalThis.numpyts || require('numpy-ts');\nvar numpytsStorage = numpyts.zeros([1]).storage.constructor;\n".}
{.emit: """var numpytsTyped = {bool: Uint8Array, int8: Int8Array, int16: Int16Array, int32: Int32Array, int64: BigInt64Array,
  uint8: Uint8Array, uint16: Uint16Array, uint32: Uint32Array, uint64: BigUint64Array, float32: Float32Array,
  float64: Float64Array, complex64: Float32Array, complex128: Float64Array};
""".}

type
  Storage {.importc.} = ref object   ## numpy-ts's `ArrayStorage`: a typed array and how to read it
  Data {.importc.} = ref object      ## a typed array, most often a window on WebAssembly's memory

proc inWasm(shape: seq[int]; dtype: cstring): Storage {.importjs: "numpytsStorage.empty(#.slice(), #)".}
proc inJs(length: int; shape, strides: seq[int]; dtype: cstring): Storage {.
  importjs: "((n, shape, strides, dtype) => new numpytsStorage(new numpytsTyped[dtype](n), shape.slice(), strides.slice(), 0, dtype))(@)".}
proc onTheSame(s: Storage; shape, strides: seq[int]; offset: int; dtype: cstring): Storage {.
  importjs: "((s, shape, strides, offset, dtype) => numpytsStorage.fromDataShared(s.data, shape.slice(), dtype, strides.slice(), offset, s.wasmRegion))(@)".}
proc data(s: Storage): Data {.importjs: "#.data".}
proc isFilled(s: Storage): bool {.importjs: "((s) => s.offset === 0 && s.isCContiguous)(#)".}
proc dtypeOf(s: Storage): cstring {.importjs: "#.dtype".}
proc len(d: Data): int {.importjs: "#.length".}
proc same(a, b: Data): bool {.importjs: "((a, b) => a.buffer === b.buffer && a.byteOffset === b.byteOffset && a.length === b.length)(@)".}
proc set[T](d: Data; numbers: seq[T]) {.importjs: "#.set(#)".}
proc fillWith[T](d: Data; x: T) {.importjs: "#.fill(#)".}
proc at(d: Data; i: int): float {.importjs: "Number(#[#])".}
proc atInt(d: Data; i: int): int64 {.importjs: "BigInt.asIntN(64, BigInt(#[#]))".}
proc atUint(d: Data; i: int): uint64 {.importjs: "BigInt.asUintN(64, BigInt(#[#]))".}
proc put[T](d: Data; i: int; x: T) {.importjs: "#[#] = #".}
proc lent[T](d: Data): seq[T] {.importjs: "#".}
  ## The typed array itself, called a seq: a loop only asks a seq for its length and for the number at a place, and both
  ## are written the same way in JavaScript. Nothing is copied.
proc asBools(d: Data): seq[bool] {.importjs: "Array.from(#, (x) => x !== 0)".}

# A function of numpy-ts by its name. It takes arrays (`NDArray`), which are a wrapper of a storage; what it throws
# becomes nimarray's failure.
{.emit: """
var numpytsArray = numpyts.zeros([1]).constructor;
var numpytsError = '';
function numpytsAsk(name, storages, rest) {
  try {
    const arrays = storages.map((s) => numpytsArray.fromStorage(s));
    const r = numpyts[name] ? numpyts[name](...arrays, ...rest) : arrays[0][name](...rest);   // astype is a method only
    if (r === undefined) return storages[0];
    return (r !== null && typeof r === 'object' && r.storage) ? r.storage : numpyts.array(r).storage;
  } catch (e) { numpytsError = name + ': ' + e.message; return null; }
}
""".}
proc asked(name: cstring; storages: seq[Storage]; rest: varargs[JsObject, toJs]): Storage {.importjs: "numpytsAsk(@)".}
proc isMissing(s: Storage): bool {.importjs: "(# === null)".}
var numpytsError {.importc, nodecl.}: cstring

template ask(name: cstring; storages: seq[Storage]; rest: varargs[untyped]): Storage =
  let s = asked(name, storages, rest)
  if isMissing(s): fail("numpy-ts refused, " & $numpytsError)
  s

# ---- Who answers

const
  everything* {.booldefine: "numpytsEverything".} = false
    ## Every request goes to numpy-ts that has a function for it: to see how close to NumPy it is.
  counting {.booldefine: "numpytsCount".} = false
  fewest {.intdefine: "numpytsFrom".} = 1000
    ## An array of fewer items stays out of WebAssembly: it is a typed array of JavaScript, for nimarray's own loops. A call of
    ## numpy-ts costs more than those take there, and its memory comes back only when the program lets the browser breathe.

when counting:
  {.emit: "globalThis.numpytsAsked = {theirs: {}, ours: {}};".}
  proc note(side, name: cstring) {.importjs: "((side, name) => { const t = globalThis.numpytsAsked[side]; t[name] = (t[name] || 0) + 1; })(@)".}

# ---- The array

type Memory = ref object
  ## The numbers, which several arrays may read, and the read-only mark they share (decision 0020). numpy-ts gives
  ## the memory back when nobody reaches the storage any more: no destructor is needed, and `nim js` would run none.
  storage: Storage
  frozen: bool

type NumpytsArray* = ref object
  ## An array of numpy-ts and how nimarray reads it.
  memory: Memory
  dt: DType
  shape, strides: seq[int]     # counted in items, as numpy-ts counts them
  offset: int
  readOnly: bool               # this view only: a broadcast view repeats items

const numpytsCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked}
  ## All that the CPU backend can but one: numpy-ts always gives a new array, so nothing is written over (`capReused`).

proc jsName(d: DType): cstring = cstring(name(d))
proc width(d: DType): int = (if isComplex(d): 2 else: 1)

proc newStorage(shape: seq[int]; d: DType): Storage =
  ## Memory for an array: WebAssembly's, or a typed array of JavaScript for a small one.
  if size(shape) < fewest: inJs(size(shape) * width(d), shape, rowStrides(shape), jsName(d))
  else: inWasm(shape, jsName(d))

proc filled(s: Storage; d: DType; shape, strides: seq[int]): NumpytsArray =
  ## An array on a storage that nobody else holds.
  NumpytsArray(memory: Memory(storage: s, frozen: false), dt: d, shape: shape, strides: strides, offset: 0, readOnly: false)

proc viewed(a: NumpytsArray; shape, strides: seq[int]; offset: int; readOnly: bool): NumpytsArray =
  NumpytsArray(memory: a.memory, dt: a.dt, shape: shape, strides: strides, offset: offset, readOnly: readOnly)

proc emptyNumpytsArray*(): NumpytsArray =
  ## An array with no item, to `load` values into.
  filled(newStorage(@[0], dtFloat64), dtFloat64, @[0], @[1])

proc dtype*(a: NumpytsArray): DType = a.dt
proc shape*(a: NumpytsArray): seq[int] = a.shape
proc strides*(a: NumpytsArray): seq[int] = a.strides
proc offset*(a: NumpytsArray): int = a.offset

# ---- To the CPU backend and back

proc bufferOf(d: Data; dt: DType): Buffer {.canFail.} =
  ## nimarray's buffer on numpy-ts's memory. Bools are copied: a byte is 0 or 1 there, `false` or `true` in Nim.
  case dt
  of dtBool: result = Buffer(frozen: false, dtype: dtBool, b: asBools(d))
  of dtInt8: result = Buffer(frozen: false, dtype: dtInt8, i8: lent[int8](d))
  of dtInt16: result = Buffer(frozen: false, dtype: dtInt16, i16: lent[int16](d))
  of dtInt32: result = Buffer(frozen: false, dtype: dtInt32, i32: lent[int32](d))
  of dtInt64: result = Buffer(frozen: false, dtype: dtInt64, i64: lent[int64](d))
  of dtUint8: result = Buffer(frozen: false, dtype: dtUint8, u8: lent[uint8](d))
  of dtUint16: result = Buffer(frozen: false, dtype: dtUint16, u16: lent[uint16](d))
  of dtUint32: result = Buffer(frozen: false, dtype: dtUint32, u32: lent[uint32](d))
  of dtUint64: result = Buffer(frozen: false, dtype: dtUint64, u64: lent[uint64](d))
  of dtFloat32, dtComplex64: result = Buffer(frozen: false, dtype: dtFloat32, f32: lent[float32](d))
  of dtFloat64, dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: lent[float64](d))

proc onCpu(a: NumpytsArray): CpuArray {.canFail.} =
  ## The array for the CPU backend's loops, which read WebAssembly's memory where it is.
  CpuArray(buf: bufferOf(a.memory.storage.data, a.dt), dt: a.dt, shape: a.shape, strides: a.strides, offset: a.offset,
           readOnly: a.readOnly)

proc fromCpu(c: CpuArray): NumpytsArray {.canFail.} =
  ## An answer of the CPU backend, copied into WebAssembly's memory with the strides it has there.
  let n = size(c.shape)
  if c.offset != 0 or bufferLen(c.buf) != n * width(c.dt): return fromCpu(copy(c))
  let s = newStorage(c.shape, c.dt)
  let d = s.data
  case c.buf.dtype
  of dtBool: d.set(c.buf.b)
  of dtInt8: d.set(c.buf.i8)
  of dtInt16: d.set(c.buf.i16)
  of dtInt32: d.set(c.buf.i32)
  of dtInt64: d.set(c.buf.i64)
  of dtUint8: d.set(c.buf.u8)
  of dtUint16: d.set(c.buf.u16)
  of dtUint32: d.set(c.buf.u32)
  of dtUint64: d.set(c.buf.u64)
  of dtFloat32: d.set(c.buf.f32)
  of dtFloat64: d.set(c.buf.f64)
  of dtComplex64, dtComplex128: discard      # a buffer is never complex
  result = filled(s, c.dt, c.shape, c.strides)

proc load*(a: var NumpytsArray; v: Values) {.canFail.} =
  var c = emptyCpuArray()
  load(c, v)
  a = fromCpu(c)

proc values*(a: NumpytsArray): Values {.canFail.} = values(onCpu(a))

# ---- To numpy-ts and back

proc given(a: NumpytsArray; order: seq[int]): Storage =
  ## The array as numpy-ts reads it, with its axes in the order they lie in memory: then a transposed array is a
  ## plain block for its loops too.
  if order.len == 0: onTheSame(a.memory.storage, a.shape, a.strides, a.offset, jsName(a.dt))
  else: onTheSame(a.memory.storage, reordered(a.shape, order), reordered(a.strides, order), a.offset, jsName(a.dt))

proc answered(s: Storage; d: DType; shape, order: seq[int]; inputs: varargs[NumpytsArray]): NumpytsArray {.canFail.} =
  ## The answer of numpy-ts as an array of ours: of the dtype the standard asks for, one block, and nobody else's.
  var s = s
  if s.dtypeOf != jsName(d): s = ask("astype", @[s], jsName(d))
  var isShared = not s.isFilled
  for a in inputs:
    if same(s.data, a.memory.storage.data): isShared = true
  if isShared: s = ask("copy", @[s])
  if s.data.len != size(shape) * width(d): fail("numpy-ts gave " & $s.data.len & " numbers for the shape " & shapeText(shape))
  var strides = rowStrides(shape)
  if order.len > 0:
    let steps = rowStrides(reordered(shape, order))
    for k in 0 ..< order.len: strides[order[k]] = steps[k]
  result = filled(s, d, shape, strides)

proc isTheirs(name: cstring; d: DType): bool =
  ## What numpy-ts 1.8.0 answers as NumPy does, on every case of the referee, in JavaScript and in WebAssembly
  ## (`closeness.nim`). The rest is the CPU backend's.
  case $name
  of "copy", "where", "take": true
  of "any", "all": not isComplex(d)
  of "add", "subtract": d != dtBool
  of "multiply": isRealFloat(d) or (isInteger(d) and d != dtInt32 and d != dtUint32)
  of "equal", "less", "less_equal", "absolute": isRealFloat(d) or isInteger(d)
  of "divide", "sqrt", "floor", "ceil", "trunc", "rint", "isnan", "isfinite", "isinf", "arccos", "arcsin", "arctan",
     "expm1", "exp", "tanh", "matmul", "maximum", "minimum": isRealFloat(d)
  of "log": d == dtFloat64
  of "max", "min": isInteger(d) and d != dtUint32
  of "bitwise_and", "bitwise_or", "bitwise_xor", "bitwise_not", "argsort": not isComplex(d)
  of "sort": isInteger(d)
  of "sum": d == dtInt64 or d == dtUint64
  of "logical_and", "logical_or", "logical_xor", "logical_not": d == dtBool
  else: false

proc stumblesOnNan(name: cstring): bool =
  ## Right on every number but a NaN: the WebAssembly loops compare, and a NaN is neither smaller nor larger.
  $name in ["exp", "tanh", "maximum", "minimum"]

proc isFinite(a: NumpytsArray): bool =
  ## Whether no item is a NaN or an infinity: then the sum is not one either. (A sum that overflows says no as well,
  ## which costs a detour and is never wrong.)
  let s = asked("sum", @[given(a, @[])]).data.at(0)
  s - s == 0.0

proc theirs(name: cstring; d: DType; inputs: varargs[NumpytsArray]): bool =
  ## Whether numpy-ts answers this request, or the CPU backend does.
  result = everything or isTheirs(name, d)
  if fewest > 0 and result:
    var items = 0
    for a in inputs: items = max(items, size(a.shape))
    if items < fewest: result = false
  if result and not everything and stumblesOnNan(name) and isRealFloat(d):
    for a in inputs:
      if not isFinite(a): result = false
  when counting: note((if result: cstring"theirs" else: cstring"ours"), name)

proc copy*(a: NumpytsArray): NumpytsArray {.canFail.} =
  if size(a.shape) == 0: return filled(newStorage(a.shape, a.dt), a.dt, a.shape, rowStrides(a.shape))
  if not theirs("copy", a.dt, a): return fromCpu(copy(onCpu(a)))
  result = answered(ask("copy", @[given(a, @[])]), a.dt, a.shape, @[], a)

proc fill*(a: var NumpytsArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  for n in shape:
    if n < 0: fail("a shape with a negative length: " & shapeText(shape))
  let v = fit(s, dtype)
  if isComplex(dtype):
    var c = emptyCpuArray()
    fill(c, dtype, shape, s)
    a = fromCpu(c)
    return
  let storage = newStorage(shape, dtype)
  if isRealFloat(dtype): storage.data.fillWith(v.f)
  elif dtype == dtInt64: storage.data.fillWith(v.i)
  elif dtype == dtUint64: storage.data.fillWith(v.u)
  elif (kind(dtype) == dkUnsigned): storage.data.fillWith(float(v.u))
  else: storage.data.fillWith(float(v.i))
  a = filled(storage, dtype, shape, rowStrides(shape))

# ---- Views: nimarray's arithmetic, and no call of numpy-ts

proc sharesMemory*(a, b: NumpytsArray): bool = a.memory == b.memory

proc memory*(a: NumpytsArray): Values {.canFail.} =
  values(viewed(a, @[a.memory.storage.data.len div width(a.dt)], @[1], 0, true))

proc reshape*(a: NumpytsArray; shape: seq[int]; mode: CopyMode): NumpytsArray {.canFail.} =
  let target = reshapeTarget(size(a.shape), shape)
  var ok = true
  var strides = rowStrides(target)
  if size(target) > 0: strides = reshapedStrides(a.shape, a.strides, target, ok)
  if ok and mode != copyAlways: result = viewed(a, target, strides, a.offset, a.readOnly)
  elif mode == copyNever: fail("this reshape to " & shapeText(target) & " needs a copy, and copy = false forbids it")
  else: result = viewed(copy(a), target, rowStrides(target), 0, false)

proc permute*(a: NumpytsArray; axes: seq[int]): NumpytsArray {.canFail.} =
  let n = a.shape.len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  var order = newSeq[int](n)
  for k in 0 ..< n:
    order[k] = axisIndex(axes[k], n)
    if seen[order[k]]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[order[k]] = true
  result = viewed(a, reordered(a.shape, order), reordered(a.strides, order), a.offset, a.readOnly)

proc slice*(a: NumpytsArray; axis, start, stop, step: int): NumpytsArray {.canFail.} =
  var shape = a.shape
  var strides = a.strides
  let ax = axisIndex(axis, shape.len)
  let by = strides[ax]
  var first, count = 0
  sliceRange(shape[ax], start, stop, step, first, count)
  shape[ax] = count
  strides[ax] = by * (if step == unset: 1 else: step)
  result = viewed(a, shape, strides, (if count > 0: a.offset + first * by else: a.offset), a.readOnly)

proc pick*(a: NumpytsArray; axis, at: int): NumpytsArray {.canFail.} =
  var shape = a.shape
  var strides = a.strides
  let ax = axisIndex(axis, shape.len)
  if at < 0 or at >= shape[ax]: fail("index " & $at & " is out of range on an axis of length " & $shape[ax])
  let start = a.offset + at * strides[ax]
  shape.delete(ax)
  strides.delete(ax)
  result = viewed(a, shape, strides, start, a.readOnly)

proc broadcastTo*(a: NumpytsArray; shape: seq[int]): NumpytsArray {.canFail.} =
  var ok = false
  let strides = broadcastStrides(a.shape, a.strides, shape, ok)
  if not ok: fail("the shape " & shapeText(a.shape) & " does not broadcast to " & shapeText(shape))
  result = viewed(a, shape, strides, a.offset, true)

proc diagonal*(a: NumpytsArray; offset: int): NumpytsArray {.canFail.} =
  var row, column = 0
  let shape = diagonalShape(a.shape, offset, row, column)
  var strides = a.strides
  let across = strides.pop
  let down = strides[^1]
  strides[^1] = down + across
  result = viewed(a, shape, strides, (if shape[^1] > 0: a.offset + row * down + column * across else: a.offset), a.readOnly)

# ---- One item: a read of the typed array

proc position(a: NumpytsArray; index: openArray[int]): int {.canFail.} =
  if index.len != a.shape.len:
    fail("an index of " & $index.len & " numbers into a shape of " & $a.shape.len & " axes")
  result = a.offset
  for k in 0 ..< index.len:
    let at = (if index[k] < 0: index[k] + a.shape[k] else: index[k])
    if at < 0 or at >= a.shape[k]:
      fail("index " & $index[k] & " is out of range on an axis of length " & $a.shape[k])
    result += at * a.strides[k]

proc item*(a: NumpytsArray; index: openArray[int]): Scalar {.canFail.} =
  let at = position(a, index)
  let d = a.memory.storage.data
  result = Scalar(dtype: a.dt, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  if isComplex(a.dt):
    result.f = d.at(2 * at)
    result.im = d.at(2 * at + 1)
  elif isRealFloat(a.dt): result.f = d.at(at)
  elif (kind(a.dt) == dkUnsigned): result.u = d.atUint(at)
  else: result.i = d.atInt(at)

proc writeable*(a: NumpytsArray): bool = not a.memory.frozen and not a.readOnly
proc lock*(a: var NumpytsArray) = a.memory.frozen = true

proc refuseReadOnly(a: NumpytsArray) {.canFail.} =
  if a.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
  if a.memory.frozen: fail("this array is read-only: write to a copy of it")

proc setItem*(a: var NumpytsArray; index: openArray[int]; s: Scalar) {.canFail.} =
  refuseReadOnly(a)
  let at = position(a, index)
  let v = fit(s, a.dt)
  let d = a.memory.storage.data
  if isComplex(a.dt):
    d.put(2 * at, v.f)
    d.put(2 * at + 1, v.im)
  elif isRealFloat(a.dt): d.put(at, v.f)
  elif a.dt == dtInt64: d.put(at, v.i)
  elif a.dt == dtUint64: d.put(at, v.u)
  elif (kind(a.dt) == dkUnsigned): d.put(at, float(v.u))
  else: d.put(at, float(v.i))

# ---- Elementwise

proc theirName(op: UnaryOp): cstring =
  case op
  of uAbs: "absolute"
  of uRound: "rint"
  of uAsin: "arcsin"
  of uAcos: "arccos"
  of uAtan: "arctan"
  of uAsinh: "arcsinh"
  of uAcosh: "arccosh"
  of uAtanh: "arctanh"
  of uBitwiseInvert: "bitwise_not"
  else: cstring(name(op))

proc theirName(op: BinaryOp): cstring =
  case op
  of bPow: "power"
  of bAtan2: "arctan2"
  of bBitwiseLeftShift: "left_shift"
  of bBitwiseRightShift: "right_shift"
  else: cstring(name(op))

proc stretched(a: NumpytsArray; shape: seq[int]): NumpytsArray {.canFail.} =
  if sameShape(a.shape, shape): a else: broadcastTo(a, shape)

proc binary*(op: BinaryOp; a, b: NumpytsArray): NumpytsArray {.canFail.} =
  if a.dt != b.dt: fail(name(op) & " of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  if not supports(op, a.dt): fail(refusal(name(op), a.dt))
  let shape = broadcastShapes(a.shape, b.shape)
  if size(shape) == 0 or op == bComplex or not theirs(theirName(op), a.dt, a, b):
    return fromCpu(binary(op, onCpu(a), onCpu(b)))
  let answer = resultDType(op, a.dt)
  let x = stretched(a, shape)
  let y = stretched(b, shape)
  let order = memoryOrder(shape, [x.strides, y.strides])
  # one number beside an array goes as it is: numpy-ts has loops for that, and slow ones for a stretched array
  let left = (if a.shape.len == 0 and b.shape.len > 0: given(a, @[]) else: given(x, order))
  let right = (if b.shape.len == 0 and a.shape.len > 0: given(b, @[]) else: given(y, order))
  result = answered(ask(theirName(op), @[left, right]), answer, shape, order, a, b)

proc unary*(op: UnaryOp; a: NumpytsArray): NumpytsArray {.canFail.} =
  if not supports(op, a.dt): fail(refusal(name(op), a.dt))
  if isComplex(a.dt) and (op == uReal or op == uImag):
    # the parts where they are: the same memory, read as floats two steps apart
    var strides = a.strides
    for s in strides.mitems: s *= 2
    return NumpytsArray(memory: a.memory, dt: (if a.dt == dtComplex64: dtFloat32 else: dtFloat64), shape: a.shape,
                        strides: strides, offset: 2 * a.offset + (if op == uImag: 1 else: 0), readOnly: a.readOnly)
  if op == uNegative and isRealFloat(a.dt) and size(a.shape) > 0 and not everything:
    # its `negative` gives 0 for a 0, and NumPy -0: the product with -1 has the sign
    var minusOne = emptyNumpytsArray()
    fill(minusOne, a.dt, @[], Scalar(dtype: a.dt, f: -1.0, im: 0.0, i: 0'i64, u: 0'u64))
    return binary(bMultiply, a, minusOne)
  if size(a.shape) == 0 or not theirs(theirName(op), a.dt, a): return fromCpu(unary(op, onCpu(a)))
  let answer = resultDType(op, a.dt)
  let order = memoryOrder(a.shape, [a.strides])
  result = answered(ask(theirName(op), @[given(a, order)]), answer, a.shape, order, a)

proc astype*(a: NumpytsArray; to: DType; copy: bool): NumpytsArray {.canFail.} =
  if a.dt == to: return (if copy: copy(a) else: a)
  if isComplex(a.dt) and not isComplex(to): return fromCpu(astype(onCpu(a), to, copy))
  if size(a.shape) == 0 or not theirs("astype", a.dt, a):
    return fromCpu(astype(onCpu(a), to, copy))
  let order = memoryOrder(a.shape, [a.strides])
  result = answered(ask("astype", @[given(a, order)], jsName(to)), to, a.shape, order, a)

proc select*(c, a, b: NumpytsArray): NumpytsArray {.canFail.} =
  if c.dt != dtBool: fail("the condition of where holds " & name(c.dt) & ", not bools")
  if a.dt != b.dt: fail("where of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  let shape = broadcastShapes(broadcastShapes(c.shape, a.shape), b.shape)
  if size(shape) == 0 or not theirs("where", a.dt, c, a, b): return fromCpu(select(onCpu(c), onCpu(a), onCpu(b)))
  let cond = stretched(c, shape)
  let x = stretched(a, shape)
  let y = stretched(b, shape)
  let order = memoryOrder(shape, [cond.strides, x.strides, y.strides])
  result = answered(ask("where", @[given(cond, order), given(x, order), given(y, order)]), a.dt, shape, order, a, b, c)

# ---- Written in place

proc write*(a: var NumpytsArray; b: NumpytsArray) {.canFail.} =
  refuseReadOnly(a)
  if a.dt != b.dt: fail("writing " & name(b.dt) & " into an array of " & name(a.dt) & " without a conversion")
  var ok = false
  let strides = broadcastStrides(b.shape, b.strides, a.shape, ok)
  if not ok: fail("a shape " & shapeText(b.shape) & " cannot be written into a shape " & shapeText(a.shape))
  if size(a.shape) == 0: return
  if size(a.shape) < fewest and a.dt != dtBool:
    var c = onCpu(a)             # a short row goes through nimarray's loop, into the same memory
    write(c, onCpu(if sharesMemory(a, b): copy(b) else: b))
    return
  let source = stretched((if sharesMemory(a, b): copy(b) else: b), a.shape)
  let order = memoryOrder(a.shape, [a.strides, strides])
  when counting: note("theirs", "copyto")
  discard ask("copyto", @[given(a, order), given(source, order)])

proc writeWhere*(a: var NumpytsArray; mask, b: NumpytsArray) {.canFail.} =
  refuseReadOnly(a)
  if a.dt != b.dt: fail("writing " & name(b.dt) & " into an array of " & name(a.dt) & " without a conversion")
  if mask.dt != dtBool: fail("a mask holds bools, and this array holds " & name(mask.dt))
  var ok = false
  discard broadcastStrides(mask.shape, mask.strides, a.shape, ok)
  if not ok: fail("a mask of shape " & shapeText(mask.shape) & " on an array of shape " & shapeText(a.shape))
  discard broadcastStrides(b.shape, b.strides, a.shape, ok)
  if not ok: fail("a shape " & shapeText(b.shape) & " cannot be written into a shape " & shapeText(a.shape))
  if size(a.shape) > 0: write(a, select(mask, b, a))

proc scatter*(a: var NumpytsArray; places: NumpytsArray; axis, axes: int; b: NumpytsArray) {.canFail.} =
  refuseReadOnly(a)
  when counting: note("ours", "scatter")
  var c = onCpu(a)
  scatter(c, onCpu(places), axis, axes, onCpu(if sharesMemory(a, b): copy(b) else: b))     # into numpy-ts's memory
  if a.dt == dtBool: write(a, fromCpu(c))              # but for the bools, which were a copy

# ---- Folded

proc theirName(op: ReduceOp): cstring =
  case op
  of rArgmax: "argmax"
  of rArgmin: "argmin"
  else: cstring(name(op))

proc reduce*(op: ReduceOp; a: NumpytsArray; axes: seq[int]; keepdims: bool): NumpytsArray {.canFail.} =
  if size(a.shape) == 0 or a.shape.len == 0 or not theirs(theirName(op), a.dt, a):
    return fromCpu(reduce(op, onCpu(a), axes, keepdims))
  let reduced = axesOf(axes, a.shape.len)
  let shape = reducedShape(a.shape, reduced, keepdims)
  let isPlace = op == rArgmax or op == rArgmin
  let answer = resultDType(op, a.dt)
  var folded: seq[int] = @[]
  for k in 0 ..< reduced.len:
    if reduced[k]: folded.add k
  let s = given(a, @[])
  let r = (if folded.len == reduced.len: ask(theirName(op), @[s])
           elif isPlace: ask(theirName(op), @[s], folded[0], keepdims)
           else: ask(theirName(op), @[s], folded, keepdims))
  result = answered(r, answer, shape, @[], a)

proc scan*(op: ReduceOp; a: NumpytsArray; axis: int): NumpytsArray {.canFail.} =
  let name = (if op == rSum: cstring"cumsum" else: cstring"cumprod")
  if size(a.shape) == 0 or a.shape.len == 0 or not theirs(name, a.dt, a): return fromCpu(scan(op, onCpu(a), axis))
  result = answered(ask(name, @[given(a, @[])], axisIndex(axis, a.shape.len)), resultDType(op, a.dt), a.shape, @[], a)

# ---- Arranged

proc join*(parts: seq[NumpytsArray]; axis: int): NumpytsArray {.canFail.} =
  var there: seq[CpuArray] = @[]
  when counting: note("ours", "concatenate")
  for p in parts: there.add onCpu(p)
  result = fromCpu(join(there, axis))

proc take*(a, indices: NumpytsArray; axis: int): NumpytsArray {.canFail.} =
  if indices.dt == dtBool or indices.shape.len != 1 or size(a.shape) == 0 or size(indices.shape) == 0 or not theirs("take", a.dt, a):
    return fromCpu(take(onCpu(a), onCpu(indices), axis))
  let ax = axisIndex(axis, a.shape.len)
  let places = values(indices)
  var at = newSeq[int](indices.shape[0])
  var shape = a.shape
  shape[ax] = at.len
  for k in 0 ..< at.len:
    at[k] = (if (kind(indices.dt) == dkUnsigned): int(places.u[k]) else: int(places.i[k]))
    if at[k] < 0: at[k] += a.shape[ax]
    if at[k] < 0 or at[k] >= a.shape[ax]: return fromCpu(take(onCpu(a), onCpu(indices), axis))     # which fails, with its message
  result = answered(ask("take", @[given(a, @[])], at, ax), a.dt, shape, @[], a)

proc sort*(a: NumpytsArray; axis: int; descending: bool): NumpytsArray {.canFail.} =
  if descending or size(a.shape) == 0 or a.shape.len == 0 or not theirs("sort", a.dt, a): return fromCpu(sort(onCpu(a), axis, descending))
  result = answered(ask("sort", @[given(a, @[])], axisIndex(axis, a.shape.len)), a.dt, a.shape, @[], a)

proc argsort*(a: NumpytsArray; axis: int; descending: bool): NumpytsArray {.canFail.} =
  if descending or size(a.shape) == 0 or a.shape.len == 0 or not theirs("argsort", a.dt, a): return fromCpu(argsort(onCpu(a), axis, descending))
  result = answered(ask("argsort", @[given(a, @[])], axisIndex(axis, a.shape.len)), dtInt64, a.shape, @[], a)

proc search*(a, probes: NumpytsArray; right: bool): NumpytsArray {.canFail.} =
  if size(a.shape) == 0 or size(probes.shape) == 0 or a.shape.len != 1 or not theirs("searchsorted", a.dt, a, probes):
    return fromCpu(search(onCpu(a), onCpu(probes), right))
  let side = (if right: cstring"right" else: cstring"left")
  let flat = reshape(probes, @[-1], copyIfNeeded)
  result = answered(ask("searchsorted", @[given(a, @[]), given(flat, @[])], side), dtInt64, probes.shape, @[], a, probes)

# ---- Multiplied

proc rowByRow(a: NumpytsArray): NumpytsArray {.canFail.} =
  ## The array, or a copy of it when its rows (or its columns) are not whole pieces of memory, in order: numpy-ts's
  ## product of floats reads every second column, or an axis backwards, as if they were.
  let n = a.shape.len
  let whole = (if n == 1: a.strides[0] == 1
               else: (a.strides[n - 1] == 1 and a.strides[n - 2] >= a.shape[n - 1]) or
                     (a.strides[n - 2] == 1 and a.strides[n - 1] >= a.shape[n - 2]))
  result = (if whole: a else: copy(a))

proc matrixProduct*(a, b: NumpytsArray): NumpytsArray {.canFail.} =
  if a.dt != b.dt: fail("matmul of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  let shape = matmulShape(a.shape, b.shape)
  # a table on its side times a vector is quicker in nimarray's own loop (2.5 times, on 20 by 10,000)
  let onItsSide = (b.shape.len == 1 and a.strides[^1] != 1) or (a.shape.len == 1 and b.shape.len == 2 and b.strides[0] != 1)
  if size(a.shape) == 0 or size(b.shape) == 0 or (onItsSide and not everything) or not theirs("matmul", a.dt, a, b): return fromCpu(matrixProduct(onCpu(a), onCpu(b)))
  result = answered(ask("matmul", @[given(rowByRow(a), @[]), given(rowByRow(b), @[])]), a.dt, shape, @[], a, b)
