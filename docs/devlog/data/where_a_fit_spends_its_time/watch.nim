## A backend from outside the library (decision 0037) that computes with the library's own and holds a stopwatch: every
## request is timed, and kept under its name and the part of the program that asked (`part`). The program does not change.
## It is tests/outside/tally.nim with a clock where the tally was, and with the two requests that write over an operand
## (`capReused`), so the library asks it for exactly what it asks of the CPU backend. Built with
##
##   -d:nimarrayBackends=watch --path:.
import std/[monotimes, times]
import nimarray/[dtypes, values, scalars, ops, shapes, concepts]
import nimarray/compat/failing
import nimarray/backends/cpu
when defined(lent): import lent
include nimarray/compat/canfail

type
  WatchArray* = object
    ## An array of the CPU backend.
    inner: CpuArray
  Spent* = object
    ## What one kind of request took, in one part of the program.
    part*, what*: string
    calls*: int
    ns*, items*: float             ## `items`: how many numbers the answers held, or a product multiplied, or a sum read

const watchCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied,
                            capMasked, capReused}

var spent*: seq[Spent]
var part* = ""                     ## which part of the program is running: the program says so

proc emptyWatchArray*(): WatchArray = WatchArray(inner: emptyCpuArray())
proc after(inner: CpuArray): WatchArray = WatchArray(inner: inner)

proc book(name: string; ns, items: float) =
  for s in mitems(spent):
    if s.what == name and s.part == part:
      inc s.calls
      s.ns += ns
      s.items += items
      return
  spent.add Spent(part: part, what: name, calls: 1, ns: ns, items: items)

template timed(name: string; count: int; body: untyped) =
  let start = getMonoTime()
  body
  let ns = float((getMonoTime() - start).inNanoseconds)
  book(name, ns, float(count))

proc items(a: WatchArray): int = size(shape(a.inner))

# Stored
proc dtype*(a: WatchArray): DType = dtype(a.inner)
proc shape*(a: WatchArray): seq[int] = shape(a.inner)
proc load*(a: var WatchArray; v: Values) {.canFail.} =
  load(a.inner, v)
proc values*(a: WatchArray): Values {.canFail.} = values(a.inner)
proc copy*(a: WatchArray): WatchArray {.canFail.} =
  timed "copy", items(result): result = after(copy(a.inner))
proc fill*(a: var WatchArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  fill(a.inner, dtype, shape, s)

# Elementwise
proc unary*(op: UnaryOp; a: WatchArray): WatchArray {.canFail.} =
  timed $op, items(result): result = after(when defined(lent): lentUnary(op, a.inner) else: unary(op, a.inner))
proc binary*(op: BinaryOp; a, b: WatchArray): WatchArray {.canFail.} =
  timed $op, items(result): result = after(binary(op, a.inner, b.inner))
proc astype*(a: WatchArray; to: DType; copy: bool): WatchArray {.canFail.} =
  timed "astype", items(result): result = after(astype(a.inner, to, copy))
proc select*(c, a, b: WatchArray): WatchArray {.canFail.} =
  timed "select", items(result): result = after(select(c.inner, a.inner, b.inner))

# Indexed
proc item*(a: WatchArray; index: openArray[int]): Scalar {.canFail.} = item(a.inner, index)
proc setItem*(a: var WatchArray; index: openArray[int]; s: Scalar) {.canFail.} =
  setItem(a.inner, index, s)
proc write*(a: var WatchArray; b: WatchArray) {.canFail.} =
  write(a.inner, b.inner)
proc scatter*(a: var WatchArray; places: WatchArray; axis, axes: int; b: WatchArray) {.canFail.} =
  scatter(a.inner, places.inner, axis, axes, b.inner)
proc writeable*(a: WatchArray): bool = writeable(a.inner)
proc lock*(a: var WatchArray) = lock(a.inner)

# Viewed
proc strides*(a: WatchArray): seq[int] = strides(a.inner)
proc offset*(a: WatchArray): int = offset(a.inner)
proc sharesMemory*(a, b: WatchArray): bool = sharesMemory(a.inner, b.inner)
proc memory*(a: WatchArray): Values {.canFail.} = memory(a.inner)

# Shaped
proc reshape*(a: WatchArray; shape: seq[int]; mode: CopyMode): WatchArray {.canFail.} =
  timed "reshape", items(result): result = after(reshape(a.inner, shape, mode))
proc permute*(a: WatchArray; axes: seq[int]): WatchArray {.canFail.} =
  timed "permute", items(result): result = after(permute(a.inner, axes))
proc slice*(a: WatchArray; axis, start, stop, step: int): WatchArray {.canFail.} =
  timed "slice", items(result): result = after(slice(a.inner, axis, start, stop, step))
proc pick*(a: WatchArray; axis, at: int): WatchArray {.canFail.} =
  timed "pick", items(result): result = after(pick(a.inner, axis, at))
proc broadcastTo*(a: WatchArray; shape: seq[int]): WatchArray {.canFail.} =
  timed "broadcastTo", items(result): result = after(broadcastTo(a.inner, shape))
proc diagonal*(a: WatchArray; offset: int): WatchArray {.canFail.} =
  timed "diagonal", items(result): result = after(diagonal(a.inner, offset))

# Reduced
proc reduce*(op: ReduceOp; a: WatchArray; axes: seq[int]; keepdims: bool): WatchArray {.canFail.} =
  let count = items(a)                       # what it read: the answer is much smaller
  timed $op, count: result = after(reduce(op, a.inner, axes, keepdims))
proc scan*(op: ReduceOp; a: WatchArray; axis: int): WatchArray {.canFail.} =
  timed "running " & $op, items(result): result = after(scan(op, a.inner, axis))

# Arranged
proc join*(parts: seq[WatchArray]; axis: int): WatchArray {.canFail.} =
  var inner: seq[CpuArray] = @[]
  for p in parts:
    inner.add p.inner
  timed "join", items(result): result = after(join(inner, axis))
proc take*(a, indices: WatchArray; axis: int): WatchArray {.canFail.} =
  timed "take", items(result): result = after(take(a.inner, indices.inner, axis))
proc sort*(a: WatchArray; axis: int; descending: bool): WatchArray {.canFail.} =
  timed "sort", items(result): result = after(sort(a.inner, axis, descending))
proc argsort*(a: WatchArray; axis: int; descending: bool): WatchArray {.canFail.} =
  timed "argsort", items(result): result = after(argsort(a.inner, axis, descending))
proc search*(a, probes: WatchArray; right: bool): WatchArray {.canFail.} =
  timed "search", items(result): result = after(search(a.inner, probes.inner, right))

# Multiplied
proc matrixProduct*(a, b: WatchArray): WatchArray {.canFail.} =
  # named by what it is in a fit: two rows of numbers make one, a score for each row, or the errors carried back
  let (x, y) = (shape(a.inner), shape(b.inner))
  let what = if x.len == 1 and y.len == 1: "dot" elif x[0] > x[^1]: "product: scores" else: "product: slopes"
  let count = items(a) * (if y.len == 1: 1 else: y[^1])
  timed what, count: result = after(when defined(lent): lentProduct(a.inner, b.inner) else: matrixProduct(a.inner, b.inner))

# Masked (`lock` is above)
proc writeWhere*(a: var WatchArray; mask, b: WatchArray) {.canFail.} =
  writeWhere(a.inner, mask.inner, b.inner)

# Reused
proc binaryOver*(op: BinaryOp; a, b: WatchArray; first, second: bool; place: var Place): WatchArray {.canFail.} =
  let count = max(items(a), items(b))
  timed $op, count: result = after(binaryOver(op, a.inner, b.inner, first, second, place))
proc update*(op: BinaryOp; a: var WatchArray; b: WatchArray): bool {.canFail.} =
  let count = items(a)
  timed $op, count: result = update(op, a.inner, b.inner)
