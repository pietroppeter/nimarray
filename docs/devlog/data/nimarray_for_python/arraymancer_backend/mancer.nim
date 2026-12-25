## A backend outside the library, with Arraymancer behind one of its requests: the matrix product.
## Everything else is the CPU backend's. It is tests/outside/tally.nim with the counting taken out,
## and it is not the bridge the roadmap plans (arraymancer-bridge), where the tensor itself is
## Arraymancer's. Built with
##
##   -d:nimarrayBackends=mancer --path:arraymancer_backend --path:<Arraymancer>/src
import nimarray/[dtypes, values, scalars, ops, shapes, concepts]
import nimarray/compat/failing
import nimarray/backends/cpu
import arraymancer/laser/tensor/datatypes
import arraymancer/laser/primitives/matrix_multiplication/gemm
include nimarray/compat/canfail

type MancerArray* = object
  ## An array of the CPU backend. Only the matrix product is Arraymancer's.
  inner: CpuArray

const mancerCapabilities* = {capElementwise, capIndexed, capViews, capShaped,
                            capReduced, capArranged, capMultiplied, capMasked}
  ## What this backend can do: all that the CPU backend can.

proc emptyMancerArray*(): MancerArray =
  ## An array with no item, to `load` values into.
  result = MancerArray(inner: emptyCpuArray())

proc after(inner: CpuArray): MancerArray = MancerArray(inner: inner)

# Stored
proc dtype*(a: MancerArray): DType = dtype(a.inner)
proc shape*(a: MancerArray): seq[int] = shape(a.inner)
proc load*(a: var MancerArray; v: Values) {.canFail.} =
  load(a.inner, v)
proc values*(a: MancerArray): Values {.canFail.} = values(a.inner)
proc copy*(a: MancerArray): MancerArray {.canFail.} = after(copy(a.inner))
proc fill*(a: var MancerArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  fill(a.inner, dtype, shape, s)

# Elementwise
proc unary*(op: UnaryOp; a: MancerArray): MancerArray {.canFail.} = after(unary(op, a.inner))
proc binary*(op: BinaryOp; a, b: MancerArray): MancerArray {.canFail.} =
  after(binary(op, a.inner, b.inner))
proc astype*(a: MancerArray; to: DType; copy: bool): MancerArray {.canFail.} =
  after(astype(a.inner, to, copy))
proc select*(c, a, b: MancerArray): MancerArray {.canFail.} =
  after(select(c.inner, a.inner, b.inner))

# Indexed: a write changes the numbers in place, and is one more request on the array written
proc item*(a: MancerArray; index: openArray[int]): Scalar {.canFail.} = item(a.inner, index)
proc setItem*(a: var MancerArray; index: openArray[int]; s: Scalar) {.canFail.} =
  setItem(a.inner, index, s)
proc write*(a: var MancerArray; b: MancerArray) {.canFail.} =
  write(a.inner, b.inner)
proc scatter*(a: var MancerArray; places: MancerArray; axis, axes: int; b: MancerArray) {.canFail.} =
  scatter(a.inner, places.inner, axis, axes, b.inner)
proc writeable*(a: MancerArray): bool = writeable(a.inner)
proc lock*(a: var MancerArray) = lock(a.inner)

# Viewed
proc strides*(a: MancerArray): seq[int] = strides(a.inner)
proc offset*(a: MancerArray): int = offset(a.inner)
proc sharesMemory*(a, b: MancerArray): bool = sharesMemory(a.inner, b.inner)
proc memory*(a: MancerArray): Values {.canFail.} = memory(a.inner)

# Shaped
proc reshape*(a: MancerArray; shape: seq[int]; mode: CopyMode): MancerArray {.canFail.} =
  after(reshape(a.inner, shape, mode))
proc permute*(a: MancerArray; axes: seq[int]): MancerArray {.canFail.} = after(permute(a.inner, axes))
proc slice*(a: MancerArray; axis, start, stop, step: int): MancerArray {.canFail.} =
  after(slice(a.inner, axis, start, stop, step))
proc pick*(a: MancerArray; axis, at: int): MancerArray {.canFail.} =
  after(pick(a.inner, axis, at))
proc broadcastTo*(a: MancerArray; shape: seq[int]): MancerArray {.canFail.} =
  after(broadcastTo(a.inner, shape))

# Reduced
proc reduce*(op: ReduceOp; a: MancerArray; axes: seq[int]; keepdims: bool): MancerArray {.canFail.} =
  after(reduce(op, a.inner, axes, keepdims))
proc scan*(op: ReduceOp; a: MancerArray; axis: int): MancerArray {.canFail.} = after(scan(op, a.inner, axis))

# Arranged
proc join*(parts: seq[MancerArray]; axis: int): MancerArray {.canFail.} =
  var inner: seq[CpuArray] = @[]
  for p in parts:
    inner.add p.inner
  result = after(join(inner, axis))
proc take*(a, indices: MancerArray; axis: int): MancerArray {.canFail.} =
  after(take(a.inner, indices.inner, axis))
proc sort*(a: MancerArray; axis: int; descending: bool): MancerArray {.canFail.} =
  after(sort(a.inner, axis, descending))
proc argsort*(a: MancerArray; axis: int; descending: bool): MancerArray {.canFail.} =
  after(argsort(a.inner, axis, descending))
proc search*(a, probes: MancerArray; right: bool): MancerArray {.canFail.} =
  after(search(a.inner, probes.inner, right))

# Multiplied: the one request that is not passed on
proc gemm(a, b: var Values): Values {.canFail.} =
  ## Arraymancer's product, in plain Nim: it cuts the matrices in blocks that fit the caches and
  ## picks the instructions of the processor it runs on. No BLAS is linked.
  let (n, k, m) = (a.shape[0], a.shape[1], b.shape[1])
  result = emptyValues(a.dtype, @[n, m])
  result.f = newSeq[float](n * m)
  gemm_strided(n, m, k, 1.0, addr a.f[0], k, 1, addr b.f[0], m, 1, 0.0, addr result.f[0], m, 1)

proc matrixProduct*(a, b: MancerArray): MancerArray {.canFail.} =
  let two = shape(a).len == 2 and shape(b).len == 2 and shape(a)[1] == shape(b)[0]
  if two and isRealFloat(dtype(a)) and size(shape(a)) > 0 and size(shape(b)) > 0:
    # an array of nimarray's lends no address yet, so the numbers go out and come back, as float64
    var x = values(a.inner)
    var y = values(b.inner)
    result = emptyMancerArray()
    load(result.inner, gemm(x, y))
  else:
    result = after(matrixProduct(a.inner, b.inner))

# Masked (`lock` is above)
proc writeWhere*(a: var MancerArray; mask, b: MancerArray) {.canFail.} =
  writeWhere(a.inner, mask.inner, b.inner)
