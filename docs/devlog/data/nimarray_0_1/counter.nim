## The counter under the figure: a backend from outside the library (decision 0037) that computes with the library's own
## and counts what it is asked. Nothing else in the program changes: its arrays are made on this backend. app.nim.cfg asks for it.
import nimarray/[dtypes, values, scalars, ops, shapes, concepts]
import nimarray/compat/failing
import nimarray/compat/cpubackend
include nimarray/compat/canfail

type CounterArray* = object
  inner: CpuArray              ## an array of the CPU backend

const counterCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied,
                              capMasked, capReused}

var operations*, calculations*: float      ## floats, because an int has 32 bits in JavaScript

proc emptyCounterArray*(): CounterArray = CounterArray(inner: emptyCpuArray())
proc items(a: CounterArray): int = size(shape(a.inner))

proc after(inner: CpuArray; numbers = 0): CounterArray =
  ## The answer of one array operation, which worked on so many numbers. One that only moves or views them says none.
  operations += 1
  calculations += float(numbers)
  CounterArray(inner: inner)

proc worked(inner: CpuArray): CounterArray =
  ## An operation that works out each number of its answer.
  after(inner, size(shape(inner)))

# Stored
proc dtype*(a: CounterArray): DType = dtype(a.inner)
proc shape*(a: CounterArray): seq[int] = shape(a.inner)
proc load*(a: var CounterArray; v: Values) {.canFail.} =
  load(a.inner, v)
proc values*(a: CounterArray): Values {.canFail.} = values(a.inner)
proc copy*(a: CounterArray): CounterArray {.canFail.} =
  result = after(copy(a.inner))
proc fill*(a: var CounterArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  fill(a.inner, dtype, shape, s)

# Elementwise
proc unary*(op: UnaryOp; a: CounterArray): CounterArray {.canFail.} =
  result = worked(unary(op, a.inner))
proc binary*(op: BinaryOp; a, b: CounterArray): CounterArray {.canFail.} =
  result = worked(binary(op, a.inner, b.inner))
proc astype*(a: CounterArray; to: DType; copy: bool): CounterArray {.canFail.} =
  result = after(astype(a.inner, to, copy))
proc select*(c, a, b: CounterArray): CounterArray {.canFail.} =
  result = worked(select(c.inner, a.inner, b.inner))

# Indexed
proc item*(a: CounterArray; index: openArray[int]): Scalar {.canFail.} = item(a.inner, index)
proc setItem*(a: var CounterArray; index: openArray[int]; s: Scalar) {.canFail.} =
  setItem(a.inner, index, s)
proc write*(a: var CounterArray; b: CounterArray) {.canFail.} =
  write(a.inner, b.inner)
proc scatter*(a: var CounterArray; places: CounterArray; axis, axes: int; b: CounterArray) {.canFail.} =
  scatter(a.inner, places.inner, axis, axes, b.inner)
proc writeable*(a: CounterArray): bool = writeable(a.inner)
proc lock*(a: var CounterArray) = lock(a.inner)

# Viewed
proc strides*(a: CounterArray): seq[int] = strides(a.inner)
proc offset*(a: CounterArray): int = offset(a.inner)
proc sharesMemory*(a, b: CounterArray): bool = sharesMemory(a.inner, b.inner)
proc memory*(a: CounterArray): Values {.canFail.} = memory(a.inner)

# Shaped
proc reshape*(a: CounterArray; shape: seq[int]; mode: CopyMode): CounterArray {.canFail.} =
  result = after(reshape(a.inner, shape, mode))
proc permute*(a: CounterArray; axes: seq[int]): CounterArray {.canFail.} =
  result = after(permute(a.inner, axes))
proc diagonal*(a: CounterArray; offset: int): CounterArray {.canFail.} =
  after(diagonal(a.inner, offset))
proc slice*(a: CounterArray; axis, start, stop, step: int): CounterArray {.canFail.} =
  result = after(slice(a.inner, axis, start, stop, step))
proc pick*(a: CounterArray; axis, at: int): CounterArray {.canFail.} =
  result = after(pick(a.inner, axis, at))
proc broadcastTo*(a: CounterArray; shape: seq[int]): CounterArray {.canFail.} =
  result = after(broadcastTo(a.inner, shape))

# Reduced
proc reduce*(op: ReduceOp; a: CounterArray; axes: seq[int]; keepdims: bool): CounterArray {.canFail.} =
  result = after(reduce(op, a.inner, axes, keepdims), items(a))      # what it read: the answer is much smaller
proc scan*(op: ReduceOp; a: CounterArray; axis: int): CounterArray {.canFail.} =
  result = after(scan(op, a.inner, axis), items(a))

# Arranged
proc join*(parts: seq[CounterArray]; axis: int): CounterArray {.canFail.} =
  var inner: seq[CpuArray] = @[]
  for p in parts:
    inner.add p.inner
  result = after(join(inner, axis))
proc take*(a, indices: CounterArray; axis: int): CounterArray {.canFail.} =
  result = after(take(a.inner, indices.inner, axis))
proc sort*(a: CounterArray; axis: int; descending: bool): CounterArray {.canFail.} =
  result = after(sort(a.inner, axis, descending))
proc argsort*(a: CounterArray; axis: int; descending: bool): CounterArray {.canFail.} =
  result = after(argsort(a.inner, axis, descending))
proc search*(a, probes: CounterArray; right: bool): CounterArray {.canFail.} =
  result = after(search(a.inner, probes.inner, right))

# Multiplied
proc matrixProduct*(a, b: CounterArray): CounterArray {.canFail.} =
  let y = shape(b.inner)                     # a product and a sum for each number it reads
  let count = 2 * items(a) * (if y.len == 1: 1 else: y[^1])
  result = after(matrixProduct(a.inner, b.inner), count)

# Masked (`lock` is above)
proc writeWhere*(a: var CounterArray; mask, b: CounterArray) {.canFail.} =
  writeWhere(a.inner, mask.inner, b.inner)

# Reused
proc binaryOver*(op: BinaryOp; a, b: CounterArray; first, second: bool; place: var Place): CounterArray {.canFail.} =
  result = worked(binaryOver(op, a.inner, b.inner, first, second, place))
proc update*(op: BinaryOp; a: var CounterArray; b: CounterArray): bool {.canFail.} =
  result = update(op, a.inner, b.inner)
  if result:                                 # else the library asks for the same thing another way
    operations += 1
    calculations += float(items(a))
