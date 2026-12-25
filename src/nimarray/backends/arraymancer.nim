## Internal: a backend whose numbers live in Arraymancer's tensors, for a program that has Arraymancer
## (https://github.com/mratsim/Arraymancer) and is built with `-d:nimarrayBackends=arraymancer`
## (decision 0084). The library never imports it: nimarray does not depend on Arraymancer. Nim 2 on C only,
## as Arraymancer is.
##
## An array here is an Arraymancer `Tensor[T]`, one field for each dtype, and a view is a tensor on
## the same storage. Who does what:
##
## - **Arraymancer's loops** (`forEach`) do the elementwise work on floats and `int64`, the casts between them,
##   the choices and the writes. What they compute for one item is nimarray's (`kernels.nim`, `plain.nim`), so
##   that the answers are NumPy's to the bit.
## - **Arraymancer's matrix product** (`gemm_strided`, plain Nim, no BLAS to install) multiplies floats, on Intel and AMD processors.
## - **nimarray's own folds** run on the tensor's memory for the sum of floats, whose last bits depend on
##   the order (`reduce` in `cpu.nim`), and for `max` and `min`.
## - **The CPU backend** answers the rest, on a copy: `onCpu` and `fromCpu` carry the numbers there and back.
import std/complex
import ".."/[dtypes, values, scalars, ops, kernels, plain, shapes, reshaping, concepts]
import ../compat/[failing, single, numbers, rows, owners]
import cpu {.all.}
import cpu/[buffers, loops, folds, product]
import arraymancer/laser/tensor/[datatypes, initialization]
import arraymancer/laser/strided_iteration/foreach
import arraymancer/laser/primitives/matrix_multiplication/gemm
import arraymancer/tensor/[data_structure, init_cpu, accessors]
import arraymancer/tensor/private/p_accessors
include ../compat/canfail

# as in cpu.nim: a C compiler may take several square roots at a time
{.localPassC: "-fno-math-errno -fno-trapping-math".}

type
  Mark = ref object
    ## What the arrays on one storage share beside the numbers: the read-only mark (decision
    ## 0020), and how many items there are, which a tensor does not say. Each array holds it, so its owners
    ## are the arrays that read the storage.
    frozen: bool
    length: int

  ArraymancerArray* = ref object
    ## An array whose numbers are an Arraymancer tensor.
    mark: Mark
    readOnly: bool          # this view only: a broadcast view repeats items
    case dt: DType
    of dtBool: b: Tensor[bool]
    of dtInt8: i8: Tensor[int8]
    of dtInt16: i16: Tensor[int16]
    of dtInt32: i32: Tensor[int32]
    of dtInt64: i64: Tensor[int64]
    of dtUint8: u8: Tensor[uint8]
    of dtUint16: u16: Tensor[uint16]
    of dtUint32: u32: Tensor[uint32]
    of dtUint64: u64: Tensor[uint64]
    of dtFloat32: f32: Tensor[float32]
    of dtFloat64: f64: Tensor[float64]
    of dtComplex64: c64: Tensor[Complex[float32]]
    of dtComplex128: c128: Tensor[Complex[float64]]

const arraymancerCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged,
                                  capMultiplied, capMasked, capReused}
  ## What this backend can do: all that the CPU backend can, up to `LASER_MAXRANK` axes.

# ---- From a dtype to a tensor

template tensorOf(a: ArraymancerArray; T: typedesc): untyped =
  ## The field that holds the numbers of an array of that type.
  when T is bool: a.b
  elif T is int8: a.i8
  elif T is int16: a.i16
  elif T is int32: a.i32
  elif T is int64: a.i64
  elif T is uint8: a.u8
  elif T is uint16: a.u16
  elif T is uint32: a.u32
  elif T is uint64: a.u64
  elif T is float32: a.f32
  elif T is float64: a.f64
  elif T is Complex[float32]: a.c64
  else: a.c128

template perReal(d: DType; body: untyped) =
  ## The body once for each type of integer or float, with `T` the one of the dtype.
  case d
  of dtInt8:
    type T {.inject.} = int8
    body
  of dtInt16:
    type T {.inject.} = int16
    body
  of dtInt32:
    type T {.inject.} = int32
    body
  of dtInt64:
    type T {.inject.} = int64
    body
  of dtUint8:
    type T {.inject.} = uint8
    body
  of dtUint16:
    type T {.inject.} = uint16
    body
  of dtUint32:
    type T {.inject.} = uint32
    body
  of dtUint64:
    type T {.inject.} = uint64
    body
  of dtFloat32:
    type T {.inject.} = float32
    body
  of dtFloat64:
    type T {.inject.} = float64
    body
  else: discard

template perType(d: DType; body: untyped) =
  ## The same, for every dtype.
  case d
  of dtBool:
    type T {.inject.} = bool
    body
  of dtComplex64:
    type T {.inject.} = Complex[float32]
    body
  of dtComplex128:
    type T {.inject.} = Complex[float64]
    body
  else: perReal(d, body)

template perFloat(d: DType; body: untyped) =
  if d == dtFloat32:
    type T {.inject.} = float32
    body
  else:
    type T {.inject.} = float64
    body

proc arrayOf[T](t: Tensor[T]; mark: Mark; readOnly = false): ArraymancerArray =
  when T is bool: result = ArraymancerArray(dt: dtBool, b: t)
  elif T is int8: result = ArraymancerArray(dt: dtInt8, i8: t)
  elif T is int16: result = ArraymancerArray(dt: dtInt16, i16: t)
  elif T is int32: result = ArraymancerArray(dt: dtInt32, i32: t)
  elif T is int64: result = ArraymancerArray(dt: dtInt64, i64: t)
  elif T is uint8: result = ArraymancerArray(dt: dtUint8, u8: t)
  elif T is uint16: result = ArraymancerArray(dt: dtUint16, u16: t)
  elif T is uint32: result = ArraymancerArray(dt: dtUint32, u32: t)
  elif T is uint64: result = ArraymancerArray(dt: dtUint64, u64: t)
  elif T is float32: result = ArraymancerArray(dt: dtFloat32, f32: t)
  elif T is float64: result = ArraymancerArray(dt: dtFloat64, f64: t)
  elif T is Complex[float32]: result = ArraymancerArray(dt: dtComplex64, c64: t)
  elif T is Complex[float64]: result = ArraymancerArray(dt: dtComplex128, c128: t)
  else: {.error: "nimarray has no dtype for this type".}
  result.mark = mark
  result.readOnly = readOnly

proc numbers(m: Metadata): seq[int] =
  result = newSeq[int](m.len)
  for k in 0 ..< m.len: result[k] = m.data[k]

proc checkAxes(n: int) {.canFail.} =
  if n > LASER_MAXRANK:
    fail("an Arraymancer tensor has at most " & $LASER_MAXRANK & " axes, and this array has " & $n &
         " (build with -d:LASER_MAXRANK=" & $n & ", or use bkCpu)")

proc tensorAt[T](storage: CpuStorage[T]; shape, strides: seq[int]; offset: int): Tensor[T] {.canFail.} =
  ## The tensor that reads the storage with this shape, strides and offset.
  checkAxes(shape.len)
  result.shape.copyFrom(shape)
  result.strides.copyFrom(strides)
  result.offset = offset
  result.storage = storage

proc uninit[T](shape: seq[int]): Tensor[T] {.canFail.} =
  checkAxes(shape.len)
  if shape.len > 0: result = newTensorUninit[T](shape)
  else:
    # to Arraymancer a tensor with no axes has no item: it gets the memory for one, then loses its axis
    result = newTensorUninit[T]([1])
    result.shape.len = 0
    result.strides.len = 0

proc fresh[T](t: Tensor[T]): ArraymancerArray =
  ## An array of a tensor that nobody else holds and that fills its storage.
  arrayOf(t, Mark(frozen: false, length: size(numbers(t.shape))))

# ---- In and out

proc dtype*(a: ArraymancerArray): DType = a.dt

proc shape*(a: ArraymancerArray): seq[int] =
  perType(a.dt): result = numbers(tensorOf(a, T).shape)

proc strides*(a: ArraymancerArray): seq[int] =
  perType(a.dt): result = numbers(tensorOf(a, T).strides)

proc offset*(a: ArraymancerArray): int =
  perType(a.dt): result = tensorOf(a, T).offset

proc emptyArraymancerArray*(): ArraymancerArray =
  ## An array with no item, to `load` values into.
  result = fresh(newTensor[float64]([0]))

proc asTensor*[U](a: ArraymancerArray; numbers: typedesc[U]): Tensor[U] {.canFail.} =
  ## The array as an Arraymancer tensor, on the same numbers: nothing is copied, and a write into one
  ## is seen in the other. Fails when the array holds another type.
  var found = false
  perType(a.dt):
    when T is U:
      result = tensorOf(a, U)
      found = true
  if not found: fail("this array holds " & name(a.dt) & ", and the tensor asked for holds " & $U)

proc reach(shape, strides: seq[int]; offset: int; first, last: var int) =
  ## The first and the last place in memory that a view reads.
  first = offset
  last = offset
  for k in 0 ..< shape.len:
    let far = (shape[k] - 1) * strides[k]
    if far < 0: first += far
    else: last += far

proc fromTensor*[T](t: Tensor[T]): ArraymancerArray {.canFail.} =
  ## An Arraymancer tensor as an array of this backend, on the same numbers: nothing is copied.
  ## `asarray(fromTensor(t))` is the nimarray `Array`.
  var first, last = 0
  reach(numbers(t.shape), numbers(t.strides), t.offset, first, last)
  arrayOf(t, Mark(frozen: false, length: (if size(numbers(t.shape)) == 0: 0 else: last + 1)))

# ---- To the CPU backend and back

proc address(b: Buffer): pointer =
  ## Where the numbers of a buffer start.
  template first(s: untyped): pointer = (if s.len == 0: nil else: at(s, 0))
  case b.dtype
  of dtBool: result = first(b.b)
  of dtInt8: result = first(b.i8)
  of dtInt16: result = first(b.i16)
  of dtInt32: result = first(b.i32)
  of dtInt64: result = first(b.i64)
  of dtUint8: result = first(b.u8)
  of dtUint16: result = first(b.u16)
  of dtUint32: result = first(b.u32)
  of dtUint64: result = first(b.u64)
  of dtFloat32: result = first(b.f32)
  of dtFloat64: result = first(b.f64)
  of dtComplex64, dtComplex128: result = nil

proc onCpu(a: ArraymancerArray): CpuArray {.canFail.} =
  ## The array on the CPU backend. What is copied is the stretch of memory between its first item and
  ## its last, so that it keeps its strides: the order a sum adds in depends on them.
  let shape = shape(a)
  let strides = strides(a)
  var first, last = 0
  reach(shape, strides, offset(a), first, last)
  let n = (if size(shape) == 0: 0 else: last - first + 1)
  let buf = newBuffer(a.dt, n)
  if n > 0:
    perType(a.dt): copyMem(address(buf), addr tensorOf(a, T).storage.raw_buffer[first], n * sizeof(T))
  result = CpuArray(buf: buf, dt: a.dt, shape: shape, strides: strides, offset: (if n == 0: 0 else: offset(a) - first),
                    readOnly: a.readOnly)

proc fromCpu(c: CpuArray): ArraymancerArray {.canFail.} =
  ## An answer of the CPU backend, in a tensor, with the strides it has there.
  let n = size(c.shape)
  let width = (if isComplex(c.dt): 2 else: 1)
  if c.offset != 0 or bufferLen(c.buf) != n * width: return fromCpu(copy(c))
  perType(c.dt):
    var t = uninit[T](c.shape)
    t.strides.copyFrom(c.strides)
    if n > 0: copyMem(addr t.storage.raw_buffer[0], address(c.buf), n * sizeof(T))
    result = fresh(t)

proc load*(a: var ArraymancerArray; v: Values) {.canFail.} =
  var c = emptyCpuArray()
  load(c, v)
  a = fromCpu(c)

proc values*(a: ArraymancerArray): Values {.canFail.} = values(onCpu(a))

# ---- Views: a tensor with another shape, strides or offset on the same storage

proc viewed(a: ArraymancerArray; shape, strides: seq[int]; offset: int; readOnly: bool): ArraymancerArray {.canFail.} =
  perType(a.dt):
    result = arrayOf(tensorAt(tensorOf(a, T).storage, shape, strides, offset), a.mark, readOnly)

proc sharesMemory*(a, b: ArraymancerArray): bool = a.mark == b.mark

proc memory*(a: ArraymancerArray): Values {.canFail.} =
  values(viewed(a, @[a.mark.length], @[1], 0, true))

proc loops[T](t: Tensor[T]; order: seq[int]): Tensor[T] =
  ## The tensor as a loop reads it: its axes in the order of the loop, and at least one axis.
  result = t
  for k in 0 ..< order.len:
    result.shape[k] = t.shape[order[k]]
    result.strides[k] = t.strides[order[k]]
  if t.rank == 0:
    result.shape.len = 1
    result.strides.len = 1
    result.shape[0] = 1
    result.strides[0] = 1

proc answered[T](t: Tensor[T]; shape, order: seq[int]): ArraymancerArray =
  ## The answer of a loop, with its axes back in place: it lies in memory in the order of the loop.
  var r = t
  r.shape.copyFrom(shape)
  r.strides.len = shape.len
  if order.len == 0: r.strides.copyFrom(rowStrides(shape))
  else:
    let steps = rowStrides(reordered(shape, order))
    for k in 0 ..< order.len: r.strides[order[k]] = steps[k]
  fresh(r)

proc empty(d: DType; shape: seq[int]): ArraymancerArray {.canFail.} =
  perType(d): result = fresh(uninit[T](shape))

proc copy*(a: ArraymancerArray): ArraymancerArray {.canFail.} =
  let shape = shape(a)
  if size(shape) == 0: return empty(a.dt, shape)
  perType(a.dt):
    var t: Tensor[T]
    deepCopy(t, loops(tensorOf(a, T), @[]))
    result = answered(t, shape, @[])

proc reshape*(a: ArraymancerArray; shape: seq[int]; mode: CopyMode): ArraymancerArray {.canFail.} =
  let old = shape(a)
  let target = reshapeTarget(size(old), shape)
  var ok = true
  var strides = rowStrides(target)
  if size(target) > 0: strides = reshapedStrides(old, strides(a), target, ok)
  if ok and mode != copyAlways: result = viewed(a, target, strides, offset(a), a.readOnly)
  elif mode == copyNever: fail("this reshape to " & shapeText(target) & " needs a copy, and copy = false forbids it")
  else:
    let c = copy(a)
    result = viewed(c, target, rowStrides(target), 0, false)

proc permute*(a: ArraymancerArray; axes: seq[int]): ArraymancerArray {.canFail.} =
  let old = shape(a)
  let steps = strides(a)
  let n = old.len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  var shape = newSeq[int](n)
  var strides = newSeq[int](n)
  for k in 0 ..< n:
    let axis = axisIndex(axes[k], n)
    if seen[axis]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[axis] = true
    shape[k] = old[axis]
    strides[k] = steps[axis]
  result = viewed(a, shape, strides, offset(a), a.readOnly)

proc slice*(a: ArraymancerArray; axis, start, stop, step: int): ArraymancerArray {.canFail.} =
  var shape = shape(a)
  var strides = strides(a)
  let ax = axisIndex(axis, shape.len)
  let by = strides[ax]
  var first, count = 0
  sliceRange(shape[ax], start, stop, step, first, count)
  shape[ax] = count
  strides[ax] = by * (if step == unset: 1 else: step)
  result = viewed(a, shape, strides, (if count > 0: offset(a) + first * by else: offset(a)), a.readOnly)

proc pick*(a: ArraymancerArray; axis, at: int): ArraymancerArray {.canFail.} =
  var shape = shape(a)
  var strides = strides(a)
  let ax = axisIndex(axis, shape.len)
  if at < 0 or at >= shape[ax]: fail("index " & $at & " is out of range on an axis of length " & $shape[ax])
  let start = offset(a) + at * strides[ax]
  shape.delete(ax)
  strides.delete(ax)
  result = viewed(a, shape, strides, start, a.readOnly)

proc broadcastTo*(a: ArraymancerArray; shape: seq[int]): ArraymancerArray {.canFail.} =
  var ok = false
  let strides = broadcastStrides(shape(a), strides(a), shape, ok)
  if not ok: fail("the shape " & shapeText(shape(a)) & " does not broadcast to " & shapeText(shape))
  result = viewed(a, shape, strides, offset(a), true)

proc diagonal*(a: ArraymancerArray; offset: int): ArraymancerArray {.canFail.} =
  var row, column = 0
  let shape = diagonalShape(shape(a), offset, row, column)
  var strides = strides(a)
  let across = strides.pop
  let down = strides[^1]
  strides[^1] = down + across
  result = viewed(a, shape, strides, (if shape[^1] > 0: offset(a) + row * down + column * across else: offset(a)), a.readOnly)

# ---- One item

proc position(a: ArraymancerArray; index: openArray[int]): int {.canFail.} =
  let shape = shape(a)
  if index.len != shape.len:
    fail("an index of " & $index.len & " numbers into a shape of " & $shape.len & " axes")
  let strides = strides(a)
  result = offset(a)
  for k in 0 ..< index.len:
    let at = (if index[k] < 0: index[k] + shape[k] else: index[k])
    if at < 0 or at >= shape[k]:
      fail("index " & $index[k] & " is out of range on an axis of length " & $shape[k])
    result += at * strides[k]

proc item*(a: ArraymancerArray; index: openArray[int]): Scalar {.canFail.} =
  let at = position(a, index)
  result = Scalar(dtype: a.dt, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  perType(a.dt):
    let x = tensorOf(a, T).storage.raw_buffer[at]
    when T is Complex:
      result.f = float(x.re)
      result.im = float(x.im)
    elif T is SomeFloat: result.f = float(x)
    elif T is SomeUnsignedInt: result.u = uint64(x)
    else: result.i = int64(x)

proc number[T](s: Scalar; _: typedesc[T]): T =
  ## A scalar that has the dtype already (`fit`), as the type of its tensor.
  when T is Complex[float32]: complex(single(s.f), single(s.im))
  elif T is Complex[float64]: complex(s.f, s.im)
  elif T is float32: single(s.f)
  elif T is float64: s.f
  elif T is bool: s.i != 0'i64
  elif T is SomeUnsignedInt: T(s.u)
  else: T(s.i)

proc writeable*(a: ArraymancerArray): bool = not a.mark.frozen and not a.readOnly

proc lock*(a: var ArraymancerArray) = a.mark.frozen = true

proc refuseReadOnly(a: ArraymancerArray) {.canFail.} =
  if a.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
  if a.mark.frozen: fail("this array is read-only: write to a copy of it")

proc setItem*(a: var ArraymancerArray; index: openArray[int]; s: Scalar) {.canFail.} =
  refuseReadOnly(a)
  let at = position(a, index)
  let v = fit(s, a.dt)
  perType(a.dt): tensorOf(a, T).storage.raw_buffer[at] = number(v, T)

proc fill*(a: var ArraymancerArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  for n in shape:
    if n < 0: fail("a shape with a negative length: " & shapeText(shape))
  let v = fit(s, dtype)
  perType(dtype):
    var t = uninit[T](shape)
    let x = number(v, T)
    let row = t.storage.raw_buffer
    for k in 0 ..< size(shape): row[k] = x
    a = fresh(t)

# ---- Elementwise: Arraymancer's loops, nimarray's answer for each item

{.push checks: off.}

template perLooped(d: DType; body: untyped) =
  ## The body for each dtype whose arithmetic Arraymancer's loops do. Each `forEach` is two loops for C, for each
  ## operation and each type: with every dtype the C file had 74 MB, so the narrow integers go to the CPU backend.
  case d
  of dtInt64:
    type T {.inject.} = int64
    body
  of dtFloat32:
    type T {.inject.} = float32
    body
  of dtFloat64:
    type T {.inject.} = float64
    body
  else: discard

proc isLooped(d: DType): bool = d == dtInt64 or isRealFloat(d)

proc isOneNumber[T](t: Tensor[T]): bool =
  ## Whether every item is the same place in memory: a number beside an array.
  for k in 0 ..< t.rank:
    if t.shape[k] != 1 and t.strides[k] != 0: return false
  result = true

template mapped(R: typedesc; t: untyped; body: untyped) =
  ## A new tensor from each item `x` of one.
  var r = uninit[R](numbers(t.shape))
  let input = t
  forEach z in r, x in input: z = body
  return r

template mappedPairs(R: typedesc; t, u: untyped; body: untyped) =
  ## A new tensor from each item `x` of one and `y` of the other. A single number on a side is read once.
  var r = uninit[R](numbers(t.shape))
  let left = t
  let right = u
  if isOneNumber(right):
    let y {.inject.} = right.storage.raw_buffer[right.offset]
    forEach z in r, x in left: z = body
  elif isOneNumber(left):
    let x {.inject.} = left.storage.raw_buffer[left.offset]
    forEach z in r, y in right: z = body
  else:
    forEach z in r, x in left, y in right: z = body
  return r

proc floatsMapped[T: SomeFloat](op: UnaryOp; t: Tensor[T]): Tensor[T] {.canFail.} =
  perFloatShort(op): mapped(T, t, T(unaryFloat(theOp, float(x))))
  perFloatFunction(op): mapped(T, t, T(unaryFloat(theOp, float(x))))
  perFloatTrigonometry(op): mapped(T, t, T(unaryFloat(theOp, float(x))))
  perFloatLogarithm(op): mapped(T, t, T(unaryFloat(theOp, float(x))))

proc floatsAsked[T: SomeFloat](op: UnaryOp; t: Tensor[T]): Tensor[bool] {.canFail.} =
  case op
  of uIsnan: mapped(bool, t, x != x)
  of uIsinf: mapped(bool, t, askFloat(uIsinf, float(x)))
  of uSignbit: mapped(bool, t, askFloat(uSignbit, float(x)))
  else: mapped(bool, t, x - x == T(0))

proc combined[T](op: BinaryOp; t, u: Tensor[T]): Tensor[T] {.canFail.} =
  ## The plain operations.
  perPlain(op): mappedPairs(T, t, u, plain(theOp, x, y))

proc floatsCombined[T: SomeFloat](op: BinaryOp; t, u: Tensor[T]): Tensor[T] {.canFail.} =
  perFloatMaths(op): mappedPairs(T, t, u, T(binaryFloat(theOp, float(x), float(y))))
  if op == bFloorDivide: mappedPairs(T, t, u, T(floorDivideFloat(float(x), float(y), T is float32)))
  elif op == bRemainder: mappedPairs(T, t, u, T(remainderFloat(float(x), float(y), T is float32)))
  else: mappedPairs(T, t, u, T(nextAfterFloat(float(x), float(y), T is float32)))

proc compared[T](op: BinaryOp; t, u: Tensor[T]): Tensor[bool] {.canFail.} =
  if op == bEqual: mappedPairs(bool, t, u, x == y)
  elif op == bLess: mappedPairs(bool, t, u, x < y)
  else: mappedPairs(bool, t, u, x <= y)

proc combinedOver[T](op: BinaryOp; t: var Tensor[T]; u: Tensor[T]) =
  ## The plain operations, over the first tensor's numbers.
  let right = u
  if isOneNumber(right):
    let y {.inject.} = right.storage.raw_buffer[right.offset]
    perPlain(op):
      forEach x in t: x = plain(theOp, x, y)
      return
  else:
    perPlain(op):
      forEach x in t, y in right: x = plain(theOp, x, y)
      return

proc chosen[T](c: Tensor[bool]; t, u: Tensor[T]): Tensor[T] {.canFail.} =
  var r = uninit[T](numbers(c.shape))
  forEach z in r, w in c, x in t, y in u: z = (if w: x else: y)
  return r

proc carried[T](t: var Tensor[T]; u: Tensor[T]) =
  forEach x in t, y in u: x = y

proc carriedWhere[T](t: var Tensor[T]; c: Tensor[bool]; u: Tensor[T]) =
  forEach x in t, w in c, y in u:
    if w: x = y

proc converted[T, U](x: T; _: typedesc[U]): U {.inline.} =
  ## One number of another type: integers wrap around, a float loses its fraction (decision 0047).
  when T is bool: U(ord(x))
  elif U is SomeFloat: U(x)
  else: U(floatToSigned(float(x), 64))

proc casted[T, U](t: Tensor[T]; _: typedesc[U]): Tensor[U] {.canFail.} = mapped(U, t, converted(x, U))

{.pop.}

proc unary*(op: UnaryOp; a: ArraymancerArray): ArraymancerArray {.canFail.} =
  if not supports(op, a.dt): fail(refusal(name(op), a.dt))
  let shape = shape(a)
  if isComplex(a.dt) and (op == uReal or op == uImag):
    # the parts where they are: the same memory, read as floats two steps apart
    var strides = strides(a)
    for s in strides.mitems: s *= 2
    let mark = a.mark
    let at = 2 * offset(a) + (if op == uImag: 1 else: 0)
    if a.dt == dtComplex64: result = arrayOf(tensorAt(cast[CpuStorage[float32]](a.c64.storage), shape, strides, at), mark, a.readOnly)
    else: result = arrayOf(tensorAt(cast[CpuStorage[float64]](a.c128.storage), shape, strides, at), mark, a.readOnly)
    return
  if not isRealFloat(a.dt) or op == uPositive or size(shape) == 0: return fromCpu(unary(op, onCpu(a)))
  let order = memoryOrder(shape, [strides(a)])
  perFloat(a.dt):
    let t = loops(tensorOf(a, T), order)
    if isQuestion(op): result = answered(floatsAsked(op, t), shape, order)
    else: result = answered(floatsMapped(op, t), shape, order)

proc isOurs(op: BinaryOp; d: DType): bool =
  ## Whether Arraymancer's loops do the operation here.
  isLooped(d) and (isPlain(op, d) or isComparison(op) or (isRealFloat(d) and op != bComplex))

proc stretched(a: ArraymancerArray; shape: seq[int]): ArraymancerArray {.canFail.} =
  if sameShape(shape(a), shape): a else: broadcastTo(a, shape)

proc binary*(op: BinaryOp; a, b: ArraymancerArray): ArraymancerArray {.canFail.} =
  if a.dt != b.dt: fail(name(op) & " of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  if not supports(op, a.dt): fail(refusal(name(op), a.dt))
  let shape = broadcastShapes(shape(a), shape(b))
  if not isOurs(op, a.dt) or size(shape) == 0: return fromCpu(binary(op, onCpu(a), onCpu(b)))
  let x = stretched(a, shape)
  let y = stretched(b, shape)
  let order = memoryOrder(shape, [strides(x), strides(y)])
  perLooped(a.dt):
    let t = loops(tensorOf(x, T), order)
    let u = loops(tensorOf(y, T), order)
    if isPlain(op, a.dt): result = answered(combined(op, t, u), shape, order)
    elif isComparison(op): result = answered(compared(op, t, u), shape, order)
    else:
      when T is SomeFloat: result = answered(floatsCombined(op, t, u), shape, order)

proc astype*(a: ArraymancerArray; to: DType; copy: bool): ArraymancerArray {.canFail.} =
  if a.dt == to:
    if copy: return copy(a)
    return a
  let shape = shape(a)
  if not (isLooped(a.dt) or a.dt == dtBool) or not isLooped(to) or size(shape) == 0: return fromCpu(astype(onCpu(a), to, copy))
  let order = memoryOrder(shape, [strides(a)])
  template into(S: typedesc) =
    let t = loops(tensorOf(a, S), order)
    perLooped(to): result = answered(casted(t, T), shape, order)
  case a.dt
  of dtBool: into(bool)
  of dtInt64: into(int64)
  of dtFloat32: into(float32)
  else: into(float64)

proc select*(c, a, b: ArraymancerArray): ArraymancerArray {.canFail.} =
  if c.dt != dtBool: fail("the condition of where holds " & name(c.dt) & ", not bools")
  if a.dt != b.dt: fail("where of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  let shape = broadcastShapes(broadcastShapes(shape(c), shape(a)), shape(b))
  if size(shape) == 0: return empty(a.dt, shape)
  let cond = stretched(c, shape)
  let x = stretched(a, shape)
  let y = stretched(b, shape)
  let order = memoryOrder(shape, [strides(cond), strides(x), strides(y)])
  perType(a.dt):
    result = answered(chosen(loops(cond.b, order), loops(tensorOf(x, T), order), loops(tensorOf(y, T), order)), shape, order)

# ---- Written in place

proc write*(a: var ArraymancerArray; b: ArraymancerArray) {.canFail.} =
  refuseReadOnly(a)
  if a.dt != b.dt: fail("writing " & name(b.dt) & " into an array of " & name(a.dt) & " without a conversion")
  let shape = shape(a)
  var ok = false
  let strides = broadcastStrides(shape(b), strides(b), shape, ok)
  if not ok: fail("a shape " & shapeText(shape(b)) & " cannot be written into a shape " & shapeText(shape))
  if size(shape) == 0: return
  let source = stretched((if sharesMemory(a, b): copy(b) else: b), shape)
  let order = memoryOrder(shape, [strides(a), strides])
  perType(a.dt):
    var t = loops(tensorOf(a, T), order)
    carried(t, loops(tensorOf(source, T), order))

proc writeWhere*(a: var ArraymancerArray; mask, b: ArraymancerArray) {.canFail.} =
  refuseReadOnly(a)
  if a.dt != b.dt: fail("writing " & name(b.dt) & " into an array of " & name(a.dt) & " without a conversion")
  if mask.dt != dtBool: fail("a mask holds bools, and this array holds " & name(mask.dt))
  let shape = shape(a)
  var ok = false
  discard broadcastStrides(shape(mask), strides(mask), shape, ok)
  if not ok: fail("a mask of shape " & shapeText(shape(mask)) & " on an array of shape " & shapeText(shape))
  discard broadcastStrides(shape(b), strides(b), shape, ok)
  if not ok: fail("a shape " & shapeText(shape(b)) & " cannot be written into a shape " & shapeText(shape))
  if size(shape) == 0: return
  let cond = stretched((if sharesMemory(a, mask): copy(mask) else: mask), shape)
  let source = stretched((if sharesMemory(a, b): copy(b) else: b), shape)
  perType(a.dt):
    var t = loops(tensorOf(a, T), @[])
    carriedWhere(t, loops(cond.b, @[]), loops(tensorOf(source, T), @[]))

proc scatter*(a: var ArraymancerArray; places: ArraymancerArray; axis, axes: int; b: ArraymancerArray) {.canFail.} =
  refuseReadOnly(a)
  var c = onCpu(a)
  scatter(c, onCpu(places), axis, axes, onCpu(b))
  write(a, fromCpu(c))

proc update*(op: BinaryOp; a: var ArraymancerArray; b: ArraymancerArray): bool {.canFail.} =
  if a.dt != b.dt or not isLooped(a.dt) or not isPlain(op, a.dt) or not writeable(a): return false
  let shape = shape(a)
  var ok = false
  let ys = broadcastStrides(shape(b), strides(b), shape, ok)
  if not ok: return false
  if size(shape) == 0: return true
  let same = offset(a) == offset(b) and sameShape(strides(a), ys)
  let source = stretched((if sharesMemory(a, b) and not same: copy(b) else: b), shape)
  let order = memoryOrder(shape, [strides(a), strides(source)])
  perLooped(a.dt):
    var t = loops(tensorOf(a, T), order)
    combinedOver(op, t, loops(tensorOf(source, T), order))
  result = true

proc isFree(a: ArraymancerArray): bool =
  ## Whether nobody else can see the array's numbers change: no other array on them, and no tensor
  ## that a program took out.
  result = alone(a) and alone(a.mark) and writeable(a)
  if result:
    perType(a.dt): result = alone(tensorOf(a, T).storage)

proc binaryOver*(op: BinaryOp; a, b: ArraymancerArray; first, second: bool; place: var Place): ArraymancerArray {.canFail.} =
  place = onNew
  if first and a.dt == b.dt and isPlain(op, a.dt) and isFree(a) and offset(a) == 0 and size(shape(a)) == a.mark.length:
    # the answer has the shape and the order of `a`, so it can be written there
    let shape = shape(a)
    var ok = false
    let ys = broadcastStrides(shape(b), strides(b), shape, ok)
    if ok and memoryOrder(shape, [strides(a), ys]).len == 0 and isContiguous(shape, strides(a)):
      var over = a
      if update(op, over, b):
        place = onFirst
        return over
  result = binary(op, a, b)

# ---- Folded

proc shell(a: ArraymancerArray): CpuArray =
  ## How the array lies in memory, without its numbers: what the CPU backend plans a fold from.
  CpuArray(buf: Buffer(frozen: false, dtype: dtFloat64, f64: noNumbers[float64]()), dt: a.dt, shape: shape(a), strides: strides(a),
           offset: offset(a), readOnly: true)

proc reduce*(op: ReduceOp; a: ArraymancerArray; axes: seq[int]; keepdims: bool): ArraymancerArray {.canFail.} =
  let whole = shape(a)
  let here = (op == rSum and isRealFloat(a.dt)) or ((op == rMax or op == rMin) and (isRealFloat(a.dt) or isInteger(a.dt)))
  if not here or size(whole) == 0: return fromCpu(reduce(op, onCpu(a), axes, keepdims))
  # nimarray's own folds, on the tensor's memory: Arraymancer's sum adds from left to right, and NumPy's does not
  let reduced = axesOf(axes, whole.len)
  let shape = reducedShape(whole, reduced, keepdims)
  var w = emptyWalk()
  var g = Gather(core: @[], rows: 1, rowStep: 0, chunk: 1)
  var steps: seq[int] = @[]
  foldPlan(w, shell(a), reduced, op == rSum, g, steps)
  fill(result, a.dt, shape, startOf(op, a.dt))
  perReal(a.dt):
    let x = tensorOf(a, T).storage.raw_buffer
    let z = tensorOf(result, T).storage.raw_buffer
    if op == rSum:
      var wide = unwritten[T](g.core.len * min(g.chunk, g.rows))
      rowsSummed(w, g, x, z, wide, T(0))
    else: rowsLargest((if op == rMax: bMaximum else: bMinimum), w, x, z)
    var kept = 0
    for k in 0 ..< steps.len:
      if not reduced[k]: tensorOf(result, T).strides[kept] = steps[k]
      if not reduced[k] or keepdims: inc kept

proc scan*(op: ReduceOp; a: ArraymancerArray; axis: int): ArraymancerArray {.canFail.} = fromCpu(scan(op, onCpu(a), axis))

# ---- Arranged: the CPU backend's

proc join*(parts: seq[ArraymancerArray]; axis: int): ArraymancerArray {.canFail.} =
  var there: seq[CpuArray] = @[]
  for p in parts: there.add onCpu(p)
  result = fromCpu(join(there, axis))
proc take*(a, indices: ArraymancerArray; axis: int): ArraymancerArray {.canFail.} =
  fromCpu(take(onCpu(a), onCpu(indices), axis))
proc sort*(a: ArraymancerArray; axis: int; descending: bool): ArraymancerArray {.canFail.} =
  fromCpu(sort(onCpu(a), axis, descending))
proc argsort*(a: ArraymancerArray; axis: int; descending: bool): ArraymancerArray {.canFail.} =
  fromCpu(argsort(onCpu(a), axis, descending))
proc search*(a, probes: ArraymancerArray; right: bool): ArraymancerArray {.canFail.} =
  fromCpu(search(onCpu(a), onCpu(probes), right))

# ---- Multiplied

const vectorProduct = defined(amd64) or defined(i386)
  ## Arraymancer takes in its product's fast kernels on these processors only. On another, such as Apple's, what is left is
  ## slower than nimarray's own product (2.6 times on an M3 Pro, float64, side 400), which then does the work.
func smallProduct(dt: DType): int = (if dt == dtFloat32: 72 * 72 * 72 else: 20 * 20 * 20)
  ## Fewer multiplications than this, and Arraymancer's product is the slower one (measured on an Intel machine). It is more for a
  ## `float32`, which goes through `float64`.

proc matrixProduct*(a, b: ArraymancerArray): ArraymancerArray {.canFail.} =
  if a.dt != b.dt: fail("matmul of " & name(a.dt) & " and " & name(b.dt) & " without promotion")
  let shape = matmulShape(shape(a), shape(b))
  if not isRealFloat(a.dt) or size(shape(a)) == 0 or size(shape(b)) == 0:
    return fromCpu(matrixProduct(onCpu(a), onCpu(b)))
  # each side as a stack of matrices: one axis is a row on the left, a column on the right
  var xs = shape(a)
  var xt = strides(a)
  if xs.len == 1:
    xs = @[1, xs[0]]
    xt = @[0, xt[0]]
  var ys = shape(b)
  var yt = strides(b)
  if ys.len == 1:
    ys = @[ys[0], 1]
    yt = @[yt[0], 0]
  let na = xs.len
  let nb = ys.len
  let batch = broadcastShapes(xs[0 ..< na - 2], ys[0 ..< nb - 2])
  var ok = false
  var p = MatPlan(xs: offsets(batch, broadcastStrides(xs[0 ..< na - 2], xt[0 ..< na - 2], batch, ok), 0, batch.len),
                  ys: offsets(batch, broadcastStrides(ys[0 ..< nb - 2], yt[0 ..< nb - 2], batch, ok), 0, batch.len),
                  n: xs[na - 2], k: xs[na - 1], m: ys[nb - 1],
                  xr: xt[na - 2], xc: xt[na - 1], yr: yt[nb - 2], yc: yt[nb - 1])
  for t in 0 ..< p.xs.len:
    p.xs[t] += offset(a)
    p.ys[t] += offset(b)
  if (not vectorProduct or p.n == 1 or p.m == 1 or p.n * p.k * p.m < smallProduct(a.dt)) and (p.m == 1 or p.yc == 1):
    # Arraymancer copies both sides into blocks before it multiplies, which a thin or a small product does not repay:
    # nimarray's own loop, on the tensors' memory
    perFloat(a.dt):
      var t = uninit[T](shape)
      rowsMultiplied(p, tensorOf(a, T).storage.raw_buffer, tensorOf(b, T).storage.raw_buffer, t.storage.raw_buffer, T(0))
      return fresh(t)
  if not vectorProduct: return fromCpu(matrixProduct(onCpu(a), onCpu(b)))
  if a.dt == dtFloat32:
    # Arraymancer's product compiles for one type in a program (Nim 2.4: a second `Tiles[T]` has "another
    # =destroy"), so a float32 goes through float64: slower than it could be, and never less right
    return astype(matrixProduct(astype(a, dtFloat64, false), astype(b, dtFloat64, false)), dtFloat32, false)
  var t = uninit[float64](shape)
  let x = a.f64.storage.raw_buffer
  let y = b.f64.storage.raw_buffer
  let z = t.storage.raw_buffer
  for s in 0 ..< p.xs.len:
    gemm_strided(p.n, p.m, p.k, 1.0, addr x[p.xs[s]], p.xr, p.xc, addr y[p.ys[s]], p.yr, p.yc, 0.0,
                 addr z[s * p.n * p.m], p.m, 1)
  result = fresh(t)
