## A copy of tests/outside/half.nim as it was that day.
## A backend that lives outside the library: `half`. It computes with the library's CPU backend, and has only the dtypes that a GPU
## has through WebGPU: `bool`, `int32`, `uint32` and `float32`. It is here to prove that nothing in narry takes a number of 64 bits
## for granted (decision 0115):
##
##   nim r --path:tests/outside -d:narryBackends=half tests/all.nim
##
## `halfDTypes` is all it says about them. narry gives an array with no dtype named one of these, and refuses a dtype
## that is named and is not here.
import narry/[dtypes, values, scalars, ops, shapes, concepts]
import narry/compat/failing
import narry/compat/cpubackend
include narry/compat/canfail

type HalfArray* = object
  ## An array of the CPU backend that never holds a number of 64 bits.
  inner: CpuArray

const halfDTypes* = {dtBool, dtInt32, dtUint32, dtFloat32}
  ## The dtypes it has: what a GPU has through WebGPU.

const halfCapabilities* = {capElementwise, capIndexed, capViews, capShaped,
                            capReduced, capArranged, capMultiplied, capMasked}
  ## What this backend can do: all that the CPU backend can.

proc emptyHalfArray*(): HalfArray =
  ## An array with no item, to `load` values into.
  result = HalfArray(inner: emptyCpuArray())

proc kept(inner: CpuArray): HalfArray {.canFail.} =
  ## The answer of a request. The CPU backend counts and gives positions with 64 bits: here they have 32.
  case dtype(inner)
  of dtInt64: result = HalfArray(inner: astype(inner, dtInt32, copy = false))
  of dtUint64: result = HalfArray(inner: astype(inner, dtUint32, copy = false))
  else: result = HalfArray(inner: inner)
  if dtype(result.inner) notin halfDTypes: fail("the backend half was handed " & name(dtype(result.inner)))

# Stored
proc dtype*(a: HalfArray): DType = dtype(a.inner)
proc shape*(a: HalfArray): seq[int] = shape(a.inner)
proc load*(a: var HalfArray; v: Values) {.canFail.} =
  load(a.inner, v)
proc values*(a: HalfArray): Values {.canFail.} = values(a.inner)
proc copy*(a: HalfArray): HalfArray {.canFail.} = kept(copy(a.inner))
proc fill*(a: var HalfArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  fill(a.inner, dtype, shape, s)

# Elementwise
proc unary*(op: UnaryOp; a: HalfArray): HalfArray {.canFail.} = kept(unary(op, a.inner))
proc binary*(op: BinaryOp; a, b: HalfArray): HalfArray {.canFail.} =
  kept(binary(op, a.inner, b.inner))
proc astype*(a: HalfArray; to: DType; copy: bool): HalfArray {.canFail.} =
  kept(astype(a.inner, to, copy))
proc select*(c, a, b: HalfArray): HalfArray {.canFail.} =
  kept(select(c.inner, a.inner, b.inner))

# Indexed
proc item*(a: HalfArray; index: openArray[int]): Scalar {.canFail.} = item(a.inner, index)
proc setItem*(a: var HalfArray; index: openArray[int]; s: Scalar) {.canFail.} =
  setItem(a.inner, index, s)
proc write*(a: var HalfArray; b: HalfArray) {.canFail.} =
  write(a.inner, b.inner)
proc scatter*(a: var HalfArray; places: HalfArray; axis, axes: int; b: HalfArray) {.canFail.} =
  scatter(a.inner, places.inner, axis, axes, b.inner)
proc writeable*(a: HalfArray): bool = writeable(a.inner)
proc lock*(a: var HalfArray) = lock(a.inner)

# Viewed
proc strides*(a: HalfArray): seq[int] = strides(a.inner)
proc offset*(a: HalfArray): int = offset(a.inner)
proc sharesMemory*(a, b: HalfArray): bool = sharesMemory(a.inner, b.inner)
proc memory*(a: HalfArray): Values {.canFail.} = memory(a.inner)

# Shaped
proc reshape*(a: HalfArray; shape: seq[int]; mode: CopyMode): HalfArray {.canFail.} =
  kept(reshape(a.inner, shape, mode))
proc permute*(a: HalfArray; axes: seq[int]): HalfArray {.canFail.} = kept(permute(a.inner, axes))
proc slice*(a: HalfArray; axis, start, stop, step: int): HalfArray {.canFail.} =
  kept(slice(a.inner, axis, start, stop, step))
proc pick*(a: HalfArray; axis, at: int): HalfArray {.canFail.} =
  kept(pick(a.inner, axis, at))
proc broadcastTo*(a: HalfArray; shape: seq[int]): HalfArray {.canFail.} =
  kept(broadcastTo(a.inner, shape))
proc diagonal*(a: HalfArray; offset: int): HalfArray {.canFail.} = kept(diagonal(a.inner, offset))

# Reduced
proc reduce*(op: ReduceOp; a: HalfArray; axes: seq[int]; keepdims: bool): HalfArray {.canFail.} =
  kept(reduce(op, a.inner, axes, keepdims))
proc scan*(op: ReduceOp; a: HalfArray; axis: int): HalfArray {.canFail.} = kept(scan(op, a.inner, axis))

# Arranged
proc join*(parts: seq[HalfArray]; axis: int): HalfArray {.canFail.} =
  var inner: seq[CpuArray] = @[]
  for p in parts:
    inner.add p.inner
  result = kept(join(inner, axis))
proc take*(a, indices: HalfArray; axis: int): HalfArray {.canFail.} =
  kept(take(a.inner, indices.inner, axis))
proc sort*(a: HalfArray; axis: int; descending: bool): HalfArray {.canFail.} =
  kept(sort(a.inner, axis, descending))
proc argsort*(a: HalfArray; axis: int; descending: bool): HalfArray {.canFail.} =
  kept(argsort(a.inner, axis, descending))
proc search*(a, probes: HalfArray; right: bool): HalfArray {.canFail.} =
  kept(search(a.inner, probes.inner, right))

# Multiplied
proc matrixProduct*(a, b: HalfArray): HalfArray {.canFail.} =
  kept(matrixProduct(a.inner, b.inner))

# Masked (`lock` is above)
proc writeWhere*(a: var HalfArray; mask, b: HalfArray) {.canFail.} =
  writeWhere(a.inner, mask.inner, b.inner)
