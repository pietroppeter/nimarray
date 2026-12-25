## A backend that lives outside the library: `tally`. It computes with the library's CPU
## backend and keeps, with each array, the tally of the requests that made it. It is here to
## prove that a program can add a backend when it is built (decision 0037):
##
##   nim r --path:tests/outside -d:nimarrayBackends=tally tests/all.nim
##
## Everything nimarray needs follows from the name: the type `TallyArray`, `emptyTallyArray`,
## `tallyCapabilities`, and the requests of the concepts it says it satisfies
## (`src/nimarray/concepts.nim`). It imports the library's modules, never `nimarray` itself,
## which is compiled after it.
import nimarray/[dtypes, values, scalars, ops, shapes, concepts]
import nimarray/compat/failing
import nimarray/compat/cpubackend
include nimarray/compat/canfail

type TallyArray* = object
  ## An array of the CPU backend, and how many requests it took to make it. A request that
  ## reads two arrays adds their tallies: an array used twice is counted twice. So a program that
  ## goes round and round doubles the tally at every turn: it stops at a million (`most`).
  inner: CpuArray
  asked*: int

const tallyCapabilities* = {capElementwise, capIndexed, capViews, capShaped,
                            capReduced, capArranged, capMultiplied, capMasked}
  ## What this backend can do: all that the CPU backend can.

proc emptyTallyArray*(): TallyArray =
  ## An array with no item, to `load` values into.
  result = TallyArray(inner: emptyCpuArray(), asked: 0)

const most = 1_000_000
proc upTo(asked: int): int = (if asked > most: most else: asked)

proc after(inner: CpuArray; asked: int): TallyArray =
  ## The answer of a request: what the CPU backend computed, and one more on the tally.
  result = TallyArray(inner: inner, asked: upTo(asked + 1))

# Stored
proc dtype*(a: TallyArray): DType = dtype(a.inner)
proc shape*(a: TallyArray): seq[int] = shape(a.inner)
proc load*(a: var TallyArray; v: Values) {.canFail.} =
  load(a.inner, v)
  a.asked = 0
proc values*(a: TallyArray): Values {.canFail.} = values(a.inner)
proc copy*(a: TallyArray): TallyArray {.canFail.} = after(copy(a.inner), a.asked)
proc fill*(a: var TallyArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  fill(a.inner, dtype, shape, s)
  a.asked = 0

# Elementwise
proc unary*(op: UnaryOp; a: TallyArray): TallyArray {.canFail.} = after(unary(op, a.inner), a.asked)
proc binary*(op: BinaryOp; a, b: TallyArray): TallyArray {.canFail.} =
  after(binary(op, a.inner, b.inner), a.asked + b.asked)
proc astype*(a: TallyArray; to: DType; copy: bool): TallyArray {.canFail.} =
  after(astype(a.inner, to, copy), a.asked)
proc select*(c, a, b: TallyArray): TallyArray {.canFail.} =
  after(select(c.inner, a.inner, b.inner), c.asked + a.asked + b.asked)

# Indexed: a write changes the numbers in place, and is one more request on the array written
proc item*(a: TallyArray; index: openArray[int]): Scalar {.canFail.} = item(a.inner, index)
proc setItem*(a: var TallyArray; index: openArray[int]; s: Scalar) {.canFail.} =
  setItem(a.inner, index, s)
  a.asked = upTo(a.asked + 1)
proc write*(a: var TallyArray; b: TallyArray) {.canFail.} =
  write(a.inner, b.inner)
  a.asked = upTo(a.asked + b.asked + 1)
proc scatter*(a: var TallyArray; places: TallyArray; axis, axes: int; b: TallyArray) {.canFail.} =
  scatter(a.inner, places.inner, axis, axes, b.inner)
  a.asked = upTo(a.asked + places.asked + b.asked + 1)
proc writeable*(a: TallyArray): bool = writeable(a.inner)
proc lock*(a: var TallyArray) = lock(a.inner)

# Viewed
proc strides*(a: TallyArray): seq[int] = strides(a.inner)
proc offset*(a: TallyArray): int = offset(a.inner)
proc sharesMemory*(a, b: TallyArray): bool = sharesMemory(a.inner, b.inner)
proc memory*(a: TallyArray): Values {.canFail.} = memory(a.inner)

# Shaped
proc reshape*(a: TallyArray; shape: seq[int]; mode: CopyMode): TallyArray {.canFail.} =
  after(reshape(a.inner, shape, mode), a.asked)
proc permute*(a: TallyArray; axes: seq[int]): TallyArray {.canFail.} = after(permute(a.inner, axes), a.asked)
proc slice*(a: TallyArray; axis, start, stop, step: int): TallyArray {.canFail.} =
  after(slice(a.inner, axis, start, stop, step), a.asked)
proc pick*(a: TallyArray; axis, at: int): TallyArray {.canFail.} =
  after(pick(a.inner, axis, at), a.asked)
proc broadcastTo*(a: TallyArray; shape: seq[int]): TallyArray {.canFail.} =
  after(broadcastTo(a.inner, shape), a.asked)
proc diagonal*(a: TallyArray; offset: int): TallyArray {.canFail.} = after(diagonal(a.inner, offset), a.asked)

# Reduced
proc reduce*(op: ReduceOp; a: TallyArray; axes: seq[int]; keepdims: bool): TallyArray {.canFail.} =
  after(reduce(op, a.inner, axes, keepdims), a.asked)
proc scan*(op: ReduceOp; a: TallyArray; axis: int): TallyArray {.canFail.} = after(scan(op, a.inner, axis), a.asked)

# Arranged
proc join*(parts: seq[TallyArray]; axis: int): TallyArray {.canFail.} =
  var inner: seq[CpuArray] = @[]
  var asked = 0
  for p in parts:
    inner.add p.inner
    asked = asked + p.asked
  result = after(join(inner, axis), asked)
proc take*(a, indices: TallyArray; axis: int): TallyArray {.canFail.} =
  after(take(a.inner, indices.inner, axis), a.asked + indices.asked)
proc sort*(a: TallyArray; axis: int; descending: bool): TallyArray {.canFail.} =
  after(sort(a.inner, axis, descending), a.asked)
proc argsort*(a: TallyArray; axis: int; descending: bool): TallyArray {.canFail.} =
  after(argsort(a.inner, axis, descending), a.asked)
proc search*(a, probes: TallyArray; right: bool): TallyArray {.canFail.} =
  after(search(a.inner, probes.inner, right), a.asked + probes.asked)

# Multiplied
proc matrixProduct*(a, b: TallyArray): TallyArray {.canFail.} =
  after(matrixProduct(a.inner, b.inner), a.asked + b.asked)

# Masked (`lock` is above)
proc writeWhere*(a: var TallyArray; mask, b: TallyArray) {.canFail.} =
  writeWhere(a.inner, mask.inner, b.inner)
  a.asked = upTo(a.asked + mask.asked + b.asked + 1)
