## src/narry/backends/gpu.nim on the day of the post, 26 December 2026.
##
## Internal: a backend whose arrays live in the memory of a GPU, and which computes there. It reaches the GPU through WebGPU
## (wgpu-native), so one program works on a Mac, on Linux and on Windows. The library does not import it, as with
## Arraymancer (decision 0084): a program asks for it, `-d:narryBackends=gpu`, and `tools/gpu.sh` gives the flags it needs.
##
## An array is a way to read a buffer, as on the CPU backend, and the buffer is a room in the GPU's memory. So a slice, a transpose
## or a reshape is a view, which copies nothing and asks the GPU for nothing. The way itself (`way`) is an array of the CPU
## backend with no numbers in it: the rules of views are written once.
##
## **Nothing is computed when it is asked for.** Each operation is a kernel (`gpu/kernels.nim`) written on a list, and the list is
## handed over when somebody reads a number, or when it is long. Only reading waits. The GPU goes through the list in order, so a write into
## an array is one more kernel, and what was read before it had the old numbers (decision 0120).
##
## **What has no kernel is answered by the processor**: the numbers come back, the CPU backend answers, and the answer goes to the
## GPU. It is always right and never fast, and `gpuCounts()` says how often.
##
## The GPU has numbers of 32 bits only: `bool`, `int32`, `uint32` and `float32` (decision 0115).
import ../dtypes, ../values, ../scalars, ../ops, ../shapes, ../reshaping, ../concepts
import ../compat/[failing, rows, numbers, owners]
import cpu, cpu/buffers
import gpu/[device, kernels]
include ../compat/canfail

type
  GpuBuffer = ref object
    ## The numbers, one after the other, 4 bytes each.
    room: Room
    items: int
    here: seq[Buffer]      # none, or the same numbers in the processor's memory: kept for a small array that was read

  GpuArray* = object
    ## The GPU backend's array: its numbers, and how to read them.
    buf: GpuBuffer
    way: CpuArray          # a shape, strides, an offset, on a buffer with no numbers, which every view of `buf` shares

const gpuDTypes* = kernels.gpuDTypes
  ## The dtypes it has: `bool`, `int32`, `uint32` and `float32`.

const gpuCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked, capReused}
  ## What it can do: everything the CPU backend can, some of it by asking the CPU backend.

const keptHere = 65536     # up to how many items the numbers that were read stay in the processor's memory too

export device.gpuCounts, device.GpuCounts, device.gpuName, device.gpuWait, device.gpuPatience

# ---- Ways to read numbers that are elsewhere

proc wayOf(dtype: DType; shape, order: seq[int]): CpuArray {.canFail.} =
  ## How an array that is alone in its buffer is read, with its axes in this order (`memoryOrder`).
  result = fresh(newBuffer(dtype, 0), shape, order)

proc newArray(dtype: DType; shape, order: seq[int]): GpuArray {.canFail.} =
  ## An array whose numbers nobody has written yet.
  let n = size(shape)
  result = GpuArray(buf: GpuBuffer(room: newRoom(4 * max(n, 1)), items: n, here: @[]), way: wayOf(dtype, shape, order))

proc withWay(a: GpuArray; way: CpuArray): GpuArray = GpuArray(buf: a.buf, way: way)

proc emptyGpuArray*(): GpuArray =
  ## An array with no item, to `load` values into.
  result = GpuArray(buf: GpuBuffer(room: noRoom(), items: 0, here: @[]), way: emptyCpuArray())

proc dtype*(a: GpuArray): DType = a.way.dt
  ## The dtype of the array.

proc shape*(a: GpuArray): seq[int] = a.way.shape
  ## The shape of the array.

# ---- Numbers of the processor, sent

proc sent(c0: CpuArray): GpuArray {.canFail.} =
  ## An array of the CPU backend, in the GPU's memory, its axes in the order they had. The CPU backend counts, and gives
  ## positions, with 64 bits: here they have 32.
  var c = c0
  if c.dt == dtInt64: c = astype(c, dtInt32, copy = false)
  elif c.dt == dtUint64: c = astype(c, dtUint32, copy = false)
  if c.dt notin gpuDTypes: fail("the backend gpu was handed " & name(c.dt))
  let order = memoryOrder(c.shape, [c.strides])
  let shape = reordered(c.shape, order)
  let n = size(shape)
  var straight = CpuArray(buf: c.buf, dt: c.dt, shape: shape, strides: reordered(c.strides, order), offset: c.offset, readOnly: false)
  if c.offset != 0 or bufferLen(c.buf) != n or not isContiguous(shape, straight.strides): straight = copy(straight)
  result = newArray(c.dt, c.shape, order)
  let x = straight.buf
  if n > 0:
    case x.dtype
    of dtBool:
      var wide = newSeq[uint32](n)
      let z = rowToWrite(wide)
      let xs = rowOf(x.b)
      for k in 0 ..< n: z[k] = (if xs[k]: 1'u32 else: 0'u32)
      put(result.buf.room, 0, z, 4 * n)
    of dtInt32: put(result.buf.room, 0, rowOf(x.i32), 4 * n)
    of dtUint32: put(result.buf.room, 0, rowOf(x.u32), 4 * n)
    else: put(result.buf.room, 0, rowOf(x.f32), 4 * n)
  if n <= keptHere: result.buf.here = @[x]

proc changed(a: GpuArray) =
  ## The GPU has written, or will, into the numbers: what is in the processor's memory is old.
  if a.buf.here.len > 0: a.buf.here = @[]

proc load*(a: var GpuArray; v: Values) {.canFail.} =
  ## Values, copied into the GPU's memory.
  var c = emptyCpuArray()
  load(c, v)
  a = sent(c)

# ---- Running a kernel

const
  kUnary = 0
  kBinary = 64
  kCast = 128
  kSelect = 132
  kWriteWhere = 133
  kFill = 134
  kFold = 135
  kProduct = 151

proc number(d: DType): int =
  case d
  of dtBool: result = 0
  of dtInt32: result = 1
  of dtUint32: result = 2
  else: result = 3

template theKernel(what: int; d: DType; form: int; text: untyped): int =
  ## The number of the kernel for what is asked on a dtype. It is compiled the first time: that costs more than running it.
  let place = (what * 4 + number(d)) * 4 + form
  if not hasKernel(place): compile(place, text)
  place

proc start(told: var seq[int32]; items: int; groupsWide, groupsHigh: var int) =
  ## The first two numbers a kernel is told, and how many groups of workers there are: at most 65,535 beside each other.
  let groups = (items + workers - 1) div workers
  groupsWide = min(groups, 65535)
  groupsHigh = (groups + groupsWide - 1) div groupsWide
  told = newSeq[int32](toldLen)
  told[0] = int32(items)
  told[1] = int32(groupsWide * workers)

proc merged(shape: var seq[int]; strides: var seq[seq[int]]) =
  ## The axes that only continue each other, in every array, become one, and those of one item go.
  var kept: seq[int] = @[]
  var steps: seq[seq[int]] = @[]
  for s in strides: steps.add @[]
  for k in 0 ..< shape.len:
    if shape[k] == 1: continue
    var continues = kept.len > 0
    if continues:
      for j in 0 ..< strides.len:
        if steps[j][kept.len - 1] != strides[j][k] * shape[k]: continues = false
    if continues:
      kept[kept.len - 1] = kept[kept.len - 1] * shape[k]
      for j in 0 ..< strides.len: steps[j][kept.len - 1] = strides[j][k]
    else:
      kept.add shape[k]
      for j in 0 ..< strides.len: steps[j].add strides[j][k]
  shape = kept
  strides = steps

type ItemJob = object
  ## An item by item kernel, laid out: what it is told, and which form of it.
  told: seq[int32]
  flat: bool
  x, y: int
  fits: bool       # false: more axes than a kernel walks

proc jobOf(shape0: seq[int]; strides0: seq[seq[int]]; offsets, slots: seq[int]): ItemJob =
  ## `strides0`, `offsets`: of each array along `shape0`; `slots`: the place of each in what the kernel is told.
  var shape = shape0
  var strides = strides0
  merged(shape, strides)
  result = ItemJob(told: @[], flat: shape.len <= 1, x: 1, y: 1, fits: shape.len <= maxAxes)
  if not result.fits: return
  start(result.told, size(shape), result.x, result.y)
  result.told[3] = int32(shape.len)
  for j in 0 ..< slots.len:
    result.told[4 + slots[j]] = int32(offsets[j])
    if result.flat: result.told[8 + slots[j]] = (if shape.len == 0: 0'i32 else: int32(strides[j][0]))
    else:
      for d in 0 ..< shape.len: result.told[16 + 8 * slots[j] + d] = int32(strides[j][d])
  if not result.flat:
    for d in 0 ..< shape.len: result.told[8 + d] = int32(shape[d])

proc along(a: GpuArray; shape: seq[int]): seq[int] {.canFail.} =
  ## The strides of the array read as a larger shape.
  var ok = false
  result = broadcastStrides(a.way.shape, a.way.strides, shape, ok)
  if not ok: fail("the shape " & shapeText(a.way.shape) & " does not broadcast to " & shapeText(shape))

template itemByItem(what: int; text: string; given: openArray[GpuArray]; answer: DType; whole: seq[int];
                    made: var GpuArray; done: var bool) =
  ## An array computed item by item from others. `done` says whether there was a kernel for it.
  block:
    let formulaText = text
    if formulaText.len > 0:
      var strides: seq[seq[int]] = @[]
      for g in given: strides.add along(g, whole)
      let order = memoryOrder(whole, strides)
      made = newArray(answer, whole, order)
      if size(whole) == 0: done = true
      else:
        var laid: seq[seq[int]] = @[]
        var offsets: seq[int] = @[]
        var slots: seq[int] = @[]
        var dtypes: seq[DType] = @[]
        var rooms: seq[uint64] = @[]
        for j in 0 ..< given.len:
          laid.add reordered(strides[j], order)
          offsets.add given[j].way.offset
          slots.add j
          dtypes.add given[j].way.dt
          rooms.add handle(given[j].buf.room)
        laid.add reordered(made.way.strides, order)
        offsets.add 0
        slots.add 3
        rooms.add handle(made.buf.room)
        let job = jobOf(reordered(whole, order), laid, offsets, slots)
        if job.fits:
          run(theKernel(what, given[given.len - 1].way.dt, ord(job.flat), itemKernel(formulaText, dtypes, answer, job.flat, false)),
              rooms, job.told, job.x, job.y)
          done = true

proc writeOver(what: int; text: string; a: GpuArray; given: seq[GpuArray]) {.canFail.} =
  ## Writes into the array, item by item, from what is there (`a` in the formula) and from what is given (`b` and `c`).
  let shape = a.way.shape
  if size(shape) == 0: return
  var strides: seq[seq[int]] = @[]
  for g in given: strides.add along(g, shape)
  strides.add a.way.strides
  let order = memoryOrder(shape, strides)
  var laid: seq[seq[int]] = @[]
  for s in strides: laid.add reordered(s, order)
  var offsets: seq[int] = @[]
  var slots: seq[int] = @[]
  var dtypes: seq[DType] = @[]
  var rooms: seq[uint64] = @[]
  for j in 0 ..< given.len:
    offsets.add given[j].way.offset
    slots.add j + 1
    dtypes.add given[j].way.dt
    rooms.add handle(given[j].buf.room)
  offsets.add a.way.offset
  slots.add 3
  rooms.add handle(a.buf.room)
  let job = jobOf(reordered(shape, order), laid, offsets, slots)
  if not job.fits: fail("a write into an array of " & $shape.len & " axes: the backend gpu walks " & $maxAxes)
  changed(a)
  run(theKernel(what, a.way.dt, 2 + ord(job.flat), itemKernel(text, dtypes, a.way.dt, job.flat, true)), rooms, job.told, job.x, job.y)

proc copy*(a: GpuArray): GpuArray {.canFail.} =
  ## The same numbers in a room of their own, in reading order.
  result = newArray(a.way.dt, a.way.shape, @[])
  let place = result
  writeOver(kCast + number(a.way.dt), "b", place, @[a])

proc apart(b, a: GpuArray): GpuArray {.canFail.} =
  ## `b`, in a room of its own if it shares `a`'s: a kernel may not read and write one room under two names.
  if b.buf == a.buf: result = copy(b)
  else: result = b

# ---- Numbers of the GPU, fetched

proc fetched(b: GpuBuffer; dtype: DType): Buffer {.canFail.} =
  ## All the numbers of a buffer, in the processor's memory. This is what waits for the GPU.
  if b.here.len > 0: return b.here[0]
  let n = b.items
  result = newBuffer(dtype, n)
  if n > 0:
    case dtype
    of dtBool:
      var wide = newSeq[uint32](n)
      let x = rowToWrite(wide)
      get(b.room, 0, x, 4 * n)
      let z = rowToWrite(result.b)
      for k in 0 ..< n: z[k] = x[k] != 0'u32
    of dtInt32: get(b.room, 0, rowToWrite(result.i32), 4 * n)
    of dtUint32: get(b.room, 0, rowToWrite(result.u32), 4 * n)
    else: get(b.room, 0, rowToWrite(result.f32), 4 * n)
  if n <= keptHere: b.here = @[result]

proc onCpu(a: GpuArray): CpuArray {.canFail.} =
  ## The array on the CPU backend, to read. Of a small part of a large array only the part travels.
  if a.buf.here.len == 0 and 2 * size(a.way.shape) < a.buf.items: return onCpu(copy(a))
  let w = a.way
  result = CpuArray(buf: fetched(a.buf, w.dt), dt: w.dt, shape: w.shape, strides: w.strides, offset: w.offset, readOnly: true)

proc byProcessor(a: GpuArray): CpuArray {.canFail.} =
  ## The same, for a request that has no kernel.
  countProcessor()
  result = onCpu(a)

proc values*(a: GpuArray): Values {.canFail.} = values(onCpu(a))
  ## The numbers, in reading order: this waits for the GPU.

# ---- Elementwise

proc unary*(op: UnaryOp; a: GpuArray): GpuArray {.canFail.} =
  ## Writes the operation on the list.
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  result = a
  var done = false
  itemByItem(kUnary + ord(op), formula(op, dtype(a)), [a], resultDType(op, dtype(a)), a.way.shape, result, done)
  if not done: result = sent(unary(op, byProcessor(a)))

proc binary*(op: BinaryOp; a, b: GpuArray): GpuArray {.canFail.} =
  ## Writes the operation on the list. The shapes broadcast.
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  result = a
  var done = false
  itemByItem(kBinary + ord(op), formula(op, dtype(a)), [a, b], resultDType(op, dtype(a)), broadcastShapes(a.way.shape, b.way.shape), result, done)
  if not done: result = sent(binary(op, byProcessor(a), onCpu(b)))

proc astype*(a: GpuArray; to: DType; copy: bool): GpuArray {.canFail.} =
  ## The numbers in another dtype.
  if dtype(a) == to: return (if copy: copy(a) else: a)
  let refused = castRefusal(dtype(a), to)
  if refused.len > 0: fail(refused)
  if to notin gpuDTypes: fail("the backend gpu has no " & name(to))
  result = a
  var done = false
  itemByItem(kCast + number(to), castFormula(dtype(a), to), [a], to, a.way.shape, result, done)
  if not done: result = sent(astype(byProcessor(a), to, true))

proc select*(c, a, b: GpuArray): GpuArray {.canFail.} =
  ## Of two arrays, item by item, the first where the condition is true.
  if dtype(c) != dtBool: fail("the condition of where holds " & name(dtype(c)) & ", not bools")
  if dtype(a) != dtype(b): fail("where of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  result = a
  var done = false
  itemByItem(kSelect, "select(c, b, a != 0u)", [c, a, b], dtype(a), broadcastShapes(broadcastShapes(c.way.shape, a.way.shape), b.way.shape),
             result, done)
  if not done: result = sent(select(byProcessor(c), onCpu(a), onCpu(b)))

# ---- Indexed

proc placeOf(a: GpuArray; index: openArray[int]): int {.canFail.} =
  ## The place in the buffer of the item at an index.
  let w = a.way
  if index.len != w.shape.len: fail("an index of " & $index.len & " numbers into a shape of " & $w.shape.len & " axes")
  result = w.offset
  for k in 0 ..< index.len:
    let n = w.shape[k]
    if index[k] < -n or index[k] >= n: fail("index " & $index[k] & " is out of range on an axis of length " & $n)
    result = result + (if index[k] < 0: index[k] + n else: index[k]) * w.strides[k]

proc item*(a: GpuArray; index: openArray[int]): Scalar {.canFail.} =
  ## One number: this waits for the GPU.
  let at = placeOf(a, index)
  if a.buf.here.len > 0 or a.buf.items <= keptHere: return item(onCpu(a), index)
  let one = newBuffer(dtInt32, 1)
  get(a.buf.room, 4 * at, rowToWrite(one.i32), 4)
  let bits = one.i32[0]
  result = Scalar(dtype: dtype(a), f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  case dtype(a)
  of dtFloat32: result.f = float(cast[float32](bits))
  of dtUint32: result.u = uint64(cast[uint32](bits))
  else: result.i = int64(bits)

proc bitsOf(s: Scalar; d: DType): int32 {.canFail.} =
  ## One number as the 32 bits it has in a room.
  let v = fit(s, d)
  case d
  of dtFloat32: result = cast[int32](float32(v.f))
  of dtUint32: result = cast[int32](uint32(v.u))
  else: result = int32(v.i)

proc writeable*(a: GpuArray): bool = writeable(a.way)
  ## Whether the array can be written.

proc lock*(a: var GpuArray) = lock(a.way)
  ## Marks the numbers read-only, for good, for every array that reads them.

proc refuseWrite(a: GpuArray) {.canFail.} =
  if not writeable(a):
    if a.way.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
    fail("this array is read-only: write to a copy of it")

proc setItem*(a: var GpuArray; index: openArray[int]; s: Scalar) {.canFail.} =
  ## Writes one number.
  refuseWrite(a)
  let at = placeOf(a, index)
  let bits = @[bitsOf(s, dtype(a))]
  changed(a)
  put(a.buf.room, 4 * at, rowOf(bits), 4)

proc refuseWrite(a, b: GpuArray) {.canFail.} =
  refuseWrite(a)
  if dtype(a) != dtype(b): fail("writing " & name(dtype(b)) & " into an array of " & name(dtype(a)) & " without a conversion")

proc write*(a: var GpuArray; b: GpuArray) {.canFail.} =
  ## Writes the numbers of `b` over those of `a`.
  refuseWrite(a, b)
  var ok = false
  discard broadcastStrides(b.way.shape, b.way.strides, a.way.shape, ok)
  if not ok: fail("a shape " & shapeText(b.way.shape) & " cannot be written into a shape " & shapeText(a.way.shape))
  writeOver(kCast + number(dtype(a)), "b", a, @[apart(b, a)])

proc writeWhere*(a: var GpuArray; mask, b: GpuArray) {.canFail.} =
  ## Writes the numbers of `b` where the mask is true.
  refuseWrite(a, b)
  if dtype(mask) != dtBool: fail("a mask holds bools, and this array holds " & name(dtype(mask)))
  var ok = false
  discard broadcastStrides(mask.way.shape, mask.way.strides, a.way.shape, ok)
  if not ok: fail("a mask of shape " & shapeText(mask.way.shape) & " on an array of shape " & shapeText(a.way.shape))
  discard broadcastStrides(b.way.shape, b.way.strides, a.way.shape, ok)
  if not ok: fail("a shape " & shapeText(b.way.shape) & " cannot be written into a shape " & shapeText(a.way.shape))
  writeOver(kWriteWhere, "select(a, c, b != 0u)", a, @[apart(mask, a), apart(b, a)])

proc scatter*(a: var GpuArray; places: GpuArray; axis, axes: int; b: GpuArray) {.canFail.} =
  ## Writes the items of `b` at positions: on the processor, and the whole array goes back.
  refuseWrite(a, b)
  var c = copy(byProcessor(withWay(a, a.way)))
  scatter(c, onCpu(places), axis, axes, onCpu(b))
  write(a, sent(c))

proc update*(op: BinaryOp; a: var GpuArray; b: GpuArray): bool {.canFail.} =
  ## Writes `op(a, b)` over `a`. False, with nothing written, when it has to be done another way.
  if dtype(a) != dtype(b) or not isPlain(op, dtype(a)) or not writeable(a): return false
  var ok = false
  discard broadcastStrides(b.way.shape, b.way.strides, a.way.shape, ok)
  if not ok or a.way.shape.len > maxAxes: return false
  writeOver(kBinary + ord(op), formula(op, dtype(a)), a, @[apart(b, a)])
  result = true

proc binaryOver*(op: BinaryOp; a, b: GpuArray; first, second: bool; place: var Place): GpuArray {.canFail.} =
  ## `binary`: a room that nobody needs is used again anyway, so writing over an operand gains nothing here.
  place = onNew
  result = binary(op, a, b)

# ---- Viewed

proc strides*(a: GpuArray): seq[int] = a.way.strides
  ## How far each axis steps, in items.

proc offset*(a: GpuArray): int = a.way.offset
  ## Where the first item is.

proc sharesMemory*(a, b: GpuArray): bool = a.buf == b.buf
  ## Whether the two arrays read the same numbers.

proc memory*(a: GpuArray): Values {.canFail.} =
  ## The whole buffer as one row.
  values(withWay(a, wayOf(dtype(a), @[a.buf.items], @[])))

# ---- Shaped

proc reshape*(a: GpuArray; shape: seq[int]; mode: CopyMode): GpuArray {.canFail.} =
  ## The array in another shape: a view when it can be.
  let target = reshapeTarget(size(a.way.shape), shape)
  var ok = true
  if size(target) > 0: discard reshapedStrides(a.way.shape, a.way.strides, target, ok)
  if mode == copyAlways or (not ok and mode != copyNever):
    let whole = copy(a)
    result = withWay(whole, reshape(whole.way, target, copyNever))
  else: result = withWay(a, reshape(a.way, target, copyNever))

proc permute*(a: GpuArray; axes: seq[int]): GpuArray {.canFail.} = withWay(a, permute(a.way, axes))
  ## The axes in another order.
proc slice*(a: GpuArray; axis, start, stop, step: int): GpuArray {.canFail.} = withWay(a, slice(a.way, axis, start, stop, step))
  ## A part of an axis.
proc pick*(a: GpuArray; axis, at: int): GpuArray {.canFail.} = withWay(a, pick(a.way, axis, at))
  ## One item along an axis.
proc broadcastTo*(a: GpuArray; shape: seq[int]): GpuArray {.canFail.} = withWay(a, broadcastTo(a.way, shape))
  ## The array read as a larger shape.
proc diagonal*(a: GpuArray; offset: int): GpuArray {.canFail.} = withWay(a, diagonal(a.way, offset))
  ## The diagonals of the last two axes.

# ---- Filled

proc fill*(a: var GpuArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  ## One number everywhere.
  for n in shape:
    if n < 0: fail("a shape with a negative length: " & shapeText(shape))
  if dtype notin gpuDTypes: fail("the backend gpu has no " & name(dtype))
  a = newArray(dtype, shape, @[])
  let n = size(shape)
  if n > 0:
    var told: seq[int32] = @[]
    var x = 1
    var y = 1
    start(told, n, x, y)
    told[2] = bitsOf(s, dtype)
    run(theKernel(kFill, dtInt32, 0, fillKernel()), [handle(a.buf.room)], told, x, y)

# ---- Reduced

proc shapeAlong(s, axes: seq[int]): seq[int] =
  ## The numbers of some axes, in the order they are named.
  result = @[]
  for axis in axes: result.add s[axis]

proc folded(op: ReduceOp; from0: DType; answer: DType; x: Room; shape, strides: seq[int]; offset, count, step: int; together: bool;
            z: GpuArray) {.canFail.} =
  ## Folds `count` items, `step` apart, for each item of `shape`. The items are folded `foldLen` at a time, and then the answers of
  ## that, until one is left: like the rounds of a tournament.
  let n = size(shape)
  let runs = (count + foldLen - 1) div foldLen
  var told: seq[int32] = @[]
  var wide = 1
  var high = 1
  start(told, n * runs, wide, high)
  told[2] = int32(count)
  told[3] = int32(shape.len)
  told[4] = int32(offset)
  told[5] = int32(step)
  told[6] = int32(runs)
  told[7] = (if together: 1'i32 else: 0'i32)
  for d in 0 ..< shape.len:
    told[8 + d] = int32(shape[d])
    told[16 + d] = int32(strides[d])
  let k = theKernel(kFold + ord(op), from0, 0, foldKernel(op, from0, answer))
  if runs == 1:
    run(k, [handle(x), handle(z.buf.room)], told, wide, high)
  else:
    let between = newRoom(4 * n * runs)
    run(k, [handle(x), handle(between)], told, wide, high)
    folded(op, answer, answer, between, @[n], @[runs], 0, runs, 1, true, z)

proc startOf(op: ReduceOp): Scalar =
  ## The answer when there is nothing to fold.
  result = scalar(if op == rProd or op == rAll: 1 else: 0)

proc reduce*(op: ReduceOp; a: GpuArray; axes: seq[int]; keepdims: bool): GpuArray {.canFail.} =
  ## Folds some axes away.
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  if op == rArgmax or op == rArgmin: return sent(reduce(op, byProcessor(a), axes, keepdims))
  let whole = a.way.shape
  let reduced = axesOf(axes, whole.len)
  let shape = reducedShape(whole, reduced, keepdims)
  var answer = resultDType(op, dtype(a))
  if answer == dtInt64: answer = dtInt32
  elif answer == dtUint64: answer = dtUint32
  if size(whole) == 0:
    if (op == rMax or op == rMin) and size(shape) > 0:
      fail(name(op) & " of no item: an empty array has no largest and no smallest")
    result = a
    fill(result, answer, shape, startOf(op))
    return
  # the axes that stay and the ones that go, each in the order they have in memory
  var stay: seq[int] = @[]
  var go: seq[int] = @[]
  var steps = a.way.strides
  for k in 0 ..< whole.len:
    if whole[k] == 1: steps[k] = 0
  let order = memoryOrder(whole, [steps])
  for k in 0 ..< whole.len:
    let axis = (if order.len == 0: k else: order[k])
    if reduced[axis]: go.add axis
    else: stay.add axis
  var stayShape: seq[int] = @[]
  var from0: seq[int] = @[]
  var to: seq[int] = @[]
  # the answer has the order of the axes that stay
  result = newArray(answer, shape, @[])
  let into = rowStrides(shapeAlong(whole, stay))
  for k in 0 ..< stay.len:
    var place = 0
    for axis in 0 ..< stay[k]:
      if keepdims or not reduced[axis]: place = place + 1
    result.way.strides[place] = into[k]
    stayShape.add whole[stay[k]]
    from0.add steps[stay[k]]
    to.add into[k]
  var stayStrides = @[from0, to]
  merged(stayShape, stayStrides)
  var goShape = shapeAlong(whole, go)
  var goStrides = @[shapeAlong(steps, go)]
  merged(goShape, goStrides)
  if goShape.len > 1 or stayShape.len > maxAxes:
    # what goes is not one row in memory: put it in rows first
    var turned: seq[int] = @[]
    for axis in stay: turned.add axis
    for axis in go: turned.add axis
    let rows = copy(permute(a, turned))
    folded(op, dtype(a), answer, rows.buf.room, @[size(shape)], @[size(goShape)], 0, size(goShape), 1, true, result)
  else:
    let count = (if goShape.len == 0: 1 else: goShape[0])
    let step = (if goShape.len == 0: 0 else: goStrides[0][0])
    var together = true
    for s in stayStrides[0]:
      if abs(s) < abs(step) and s != 0: together = false
    folded(op, dtype(a), answer, a.buf.room, stayShape, stayStrides[0], a.way.offset, count, step, together, result)

proc scan*(op: ReduceOp; a: GpuArray; axis: int): GpuArray {.canFail.} = sent(scan(op, byProcessor(a), axis))
  ## A running fold along an axis, on the processor.

# ---- Arranged

proc join*(parts: seq[GpuArray]; axis: int): GpuArray {.canFail.} =
  ## The arrays after each other along an axis: each is written into its part of the answer.
  var shapes: seq[seq[int]] = @[]
  var ways: seq[CpuArray] = @[]
  for p in parts:
    if dtype(p) != dtype(parts[0]):
      fail("concat of " & name(dtype(parts[0])) & " and " & name(dtype(p)) & " without promotion")
    shapes.add p.way.shape
    ways.add p.way
  let shape = concatShape(shapes, axis)
  let ax = axisIndex(axis, shape.len)
  result = newArray(dtype(parts[0]), shape, joinedOrder(ways))
  var at = 0
  for p in parts:
    let n = p.way.shape[ax]
    var place = slice(result, ax, at, at + n, unset)
    write(place, p)
    at = at + n

proc take*(a, indices: GpuArray; axis: int): GpuArray {.canFail.} = sent(take(byProcessor(a), onCpu(indices), axis))
  ## The items at some positions, on the processor: a position out of range fails, and a kernel cannot.
proc sort*(a: GpuArray; axis: int; descending: bool): GpuArray {.canFail.} = sent(sort(byProcessor(a), axis, descending))
  ## The items in order, on the processor.
proc argsort*(a: GpuArray; axis: int; descending: bool): GpuArray {.canFail.} = sent(argsort(byProcessor(a), axis, descending))
  ## Where each item of the sorted array was, on the processor.
proc search*(a, probes: GpuArray; right: bool): GpuArray {.canFail.} = sent(search(byProcessor(a), onCpu(probes), right))
  ## Where each probe belongs, on the processor.

# ---- Multiplied

proc matrixProduct*(a, b: GpuArray): GpuArray {.canFail.} =
  ## The matrix product, the plain way: each item of the answer by a worker of its own.
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = matmulShape(a.way.shape, b.way.shape)
  let na = a.way.shape.len
  let nb = b.way.shape.len
  if dtype(a) == dtBool or shape.len > maxAxes: return sent(matrixProduct(byProcessor(a), onCpu(b)))
  result = newArray(dtype(a), shape, @[])
  let count = a.way.shape[na - 1]
  let n = size(shape)
  if n == 0: return
  if count == 0:
    fill(result, dtype(a), shape, scalar(0))
    return
  var told: seq[int32] = @[]
  var x = 1
  var y = 1
  start(told, n, x, y)
  told[2] = int32(count)
  told[3] = int32(shape.len)
  told[4] = int32(a.way.offset)
  told[5] = int32(b.way.offset)
  told[6] = int32(a.way.strides[na - 1])
  told[7] = int32(if nb == 1: b.way.strides[0] else: b.way.strides[nb - 2])
  for d in 0 ..< shape.len: told[8 + d] = int32(shape[d])
  # the answer's last axes are the rows of the left side and the columns of the right, and before them are the stacks
  var last = shape.len
  if nb > 1:
    last = last - 1
    told[24 + last] = int32(b.way.strides[nb - 1])
  if na > 1:
    last = last - 1
    told[16 + last] = int32(a.way.strides[na - 2])
  for d in 0 ..< last:
    let inA = d - last + max(na - 2, 0)
    let inB = d - last + max(nb - 2, 0)
    if inA >= 0 and a.way.shape[inA] > 1: told[16 + d] = int32(a.way.strides[inA])
    if inB >= 0 and b.way.shape[inB] > 1: told[24 + d] = int32(b.way.strides[inB])
  run(theKernel(kProduct, dtype(a), 0, productKernel(dtype(a))), [handle(a.buf.room), handle(b.buf.room), handle(result.buf.room)], told, x, y)
