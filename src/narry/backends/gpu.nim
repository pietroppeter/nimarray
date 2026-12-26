## Internal: a backend whose arrays live in the memory of a GPU, and which computes there. It reaches the GPU through WebGPU
## (wgpu-native), so one program works on a Mac, on Linux and on Windows. The library does not import it, as with
## Arraymancer (decision 0084): a program asks for it, `-d:narryBackends=gpu`, and `tools/gpu.sh` gives the flags it needs.
##
## An array is a way to read a buffer, as on the CPU backend, and the buffer is a room in the GPU's memory. So a slice, a transpose
## or a reshape is a view, which copies nothing and asks the GPU for nothing. The way itself (`way`) is an array of the CPU
## backend with no numbers in it: the rules of views are written once.
##
## **Nothing is computed when it is asked for.** An operation that goes item by item is written down as a formula (`Numbers`), and so is a
## sum. When somebody needs the numbers, the whole formula becomes one kernel (`gpu/kernels.nim`), up to a size, and the kernel
## goes on a list, which is handed over when somebody reads a number, or when it is long. Only reading waits. The GPU goes through
## the list in order (decision 0121).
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
  Given = object
    ## An array as an operation reads it: its numbers, and how to walk them along the shape of the answer.
    numbers: Numbers
    strides: seq[int]
    offset: int

  Numbers = ref object
    ## The numbers of a buffer, 4 bytes each: in a room of the GPU's memory, or not there yet, and then this is the
    ## operation that gives them.
    dt: DType
    items: int
    there: bool            # they are in the room
    room: Room
    here: seq[Buffer]      # none, or the same numbers in the processor's memory: kept for a small array that was read
    # the operation, until its numbers are there
    what: int              # its number, `kFill` for one number everywhere
    text: string           # its formula, in WGSL
    bits: int32            # of `kFill`: the number
    source: DType          # the dtype it works on
    given: seq[Given]
    shape: seq[int]        # what it walks: the shape of its answer, or for a fold of what is folded
    strides: seq[int]      # where each item of the answer goes
    stay, go: seq[int]     # of a fold: the axes that stay and the ones that go, each in the order they have in memory
    taken: bool            # a kernel of another array has computed it on the way

  GpuBuffer = ref object
    ## What an array and its views share.
    numbers: Numbers

  GpuArray* = object
    ## The GPU backend's array: its numbers, and how to read them.
    buf: GpuBuffer
    way: CpuArray          # a shape, strides, an offset, on a buffer with no numbers, which every view of `buf` shares

const gpuDTypes* = kernels.gpuDTypes
  ## The dtypes it has: `bool`, `int32`, `uint32` and `float32`.

const gpuCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked, capReused}
  ## What it can do: everything the CPU backend can, some of it by asking the CPU backend.

const keptHere = 65536     # up to how many items the numbers that were read stay in the processor's memory too

const
  mostRooms = 6            # how many arrays a kernel reads: WebGPU promises eight, and the answer and what it is told are two
  mostReads = 8            # how many ways to read them
  mostTold = 12            # how many numbers that are the same for every item
  mostWaiting = 16         # how many formulas wait for somebody to need them

export device.gpuCounts, device.GpuCounts, device.gpuName, device.gpuPatience

# ---- Ways to read numbers that are elsewhere

proc wayOf(dtype: DType; shape, order: seq[int]): CpuArray {.canFail.} =
  ## How an array that is alone in its buffer is read, with its axes in this order (`memoryOrder`).
  result = fresh(newBuffer(dtype, 0), shape, order)

proc numbersOf(dtype: DType; items: int): Numbers =
  ## Numbers that are nowhere yet.
  result = Numbers(dt: dtype, items: items, there: false, room: noRoom(), here: @[], what: 0, text: "", bits: 0'i32, source: dtype,
                   given: @[], shape: @[], strides: @[], stay: @[], go: @[], taken: false)

proc giveRoom(n: Numbers) {.canFail.} =
  ## Memory for the numbers. What is in it is whatever was there.
  n.room = newRoom(4 * max(n.items, 1))
  n.there = true

proc newArray(dtype: DType; shape, order: seq[int]): GpuArray {.canFail.} =
  ## An array whose numbers nobody has written yet, with a room for them.
  let numbers = numbersOf(dtype, size(shape))
  giveRoom(numbers)
  let way = wayOf(dtype, shape, order)     # on a line of its own: Nim 2 loses an object whose making fails halfway
  result = GpuArray(buf: GpuBuffer(numbers: numbers), way: way)

proc withWay(a: GpuArray; way: CpuArray): GpuArray = GpuArray(buf: a.buf, way: way)

proc emptyGpuArray*(): GpuArray =
  ## An array with no item, to `load` values into.
  result = GpuArray(buf: GpuBuffer(numbers: numbersOf(dtFloat32, 0)), way: emptyCpuArray())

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
  let x = straight.buf
  result = newArray(c.dt, c.shape, order)
  let room = result.buf.numbers
  if n > 0:
    case x.dtype
    of dtBool:
      var wide = newSeq[uint32](n)
      let z = rowToWrite(wide)
      let xs = rowOf(x.b)
      for k in 0 ..< n: z[k] = (if xs[k]: 1'u32 else: 0'u32)
      put(room.room, 0, z, 4 * n)
    of dtInt32: put(room.room, 0, rowOf(x.i32), 4 * n)
    of dtUint32: put(room.room, 0, rowOf(x.u32), 4 * n)
    else: put(room.room, 0, rowOf(x.f32), 4 * n)
  if n <= keptHere: room.here = @[x]

proc load*(a: var GpuArray; v: Values) {.canFail.} =
  ## Values, copied into the GPU's memory.
  var c = emptyCpuArray()
  load(c, v)
  a = sent(c)

# ---- Running a kernel

proc number(d: DType): int =
  case d
  of dtBool: result = 0
  of dtInt32: result = 1
  of dtUint32: result = 2
  else: result = 3

const                      # the numbers of the operations
  kUnary = 0
  kBinary = 64
  kCast = 128
  kSelect = 132
  kWriteWhere = 133
  kFill = 134
  kFold = 135

proc start(told: var seq[int32]; long, items: int; groupsWide, groupsHigh: var int) =
  ## The first two numbers a kernel is told, and how many groups of workers there are: at most 65,535 beside each other.
  let groups = (items + workers - 1) div workers
  groupsWide = min(groups, 65535)
  groupsHigh = (groups + groupsWide - 1) div groupsWide
  told = newSeq[int32](long)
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

# ---- From formulas to kernels

type Plan = object
  ## A formula, laid out as one kernel.
  recipe: Recipe
  rooms: seq[Numbers]      # what the kernel reads
  reads: seq[Given]        # and how: two views of one array are one room
  told: seq[Numbers]       # the arrays that are one number everywhere
  bits: seq[int32]
  steps: seq[Numbers]      # the arrays that the steps give; the last is the answer

var mostTogether {.threadvar.}: int     # how many operations one kernel may join; 0 until a program says it
var waiting {.threadvar.}: seq[Numbers]     # the formulas that no other formula has taken: somebody may need them

proc most(): int = (if mostTogether == 0: 16 else: mostTogether)

proc gpuTogether*(operations: int) = mostTogether = max(operations, 1)
  ## How many operations of a formula one kernel may do, 16 unless a program says otherwise. With 1 each has a kernel of its own;
  ## the numbers are the same.

proc sameWay(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    for k in 0 ..< a.len:
      if a[k] != b[k]: result = false

proc argOf(p: var Plan; g: Given): Arg =
  ## Where the kernel finds the number of an argument; what computes it is added to the plan, once.
  let n = g.numbers
  if n.there:
    for k in 0 ..< p.reads.len:
      if p.reads[k].numbers == n and p.reads[k].offset == g.offset and sameWay(p.reads[k].strides, g.strides):
        return Arg(kind: akRead, at: k)
    var room = 0
    while room < p.rooms.len and p.rooms[room] != n: room = room + 1
    if room == p.rooms.len:
      p.rooms.add n
      p.recipe.rooms.add n.dt
    p.reads.add g
    p.recipe.reads.add room
    result = Arg(kind: akRead, at: p.reads.len - 1)
  elif n.what == kFill:
    for k in 0 ..< p.told.len:
      if p.told[k] == n: return Arg(kind: akTold, at: k)
    p.told.add n
    p.bits.add n.bits
    p.recipe.told.add n.dt
    result = Arg(kind: akTold, at: p.told.len - 1)
  else:
    for k in 0 ..< p.steps.len:
      if p.steps[k] == n: return Arg(kind: akStep, at: k)
    var args: seq[Arg] = @[]
    for k in 0 ..< n.given.len: args.add argOf(p, n.given[k])
    p.recipe.steps.add Step(what: n.what, text: n.text, args: args, source: n.source, answer: n.dt)
    p.steps.add n
    result = Arg(kind: akStep, at: p.steps.len - 1)

proc emptyPlan(): Plan =
  result = Plan(recipe: Recipe(rooms: @[], reads: @[], told: @[], steps: @[]), rooms: @[], reads: @[], told: @[], bits: @[], steps: @[])

proc tooLarge(p: Plan): bool =
  result = p.rooms.len > mostRooms or p.reads.len > mostReads or p.bits.len > mostTold or p.steps.len > most()

proc largest(given: seq[Given]): int =
  ## Which argument has the longest formula, or -1 when all of them are there.
  result = -1
  var length = 0
  for k in 0 ..< given.len:
    var p = emptyPlan()
    discard argOf(p, given[k])
    if p.steps.len > length:
      length = p.steps.len
      result = k

proc oneWas(p: Plan; besides: Numbers): int =
  ## A step that a kernel has computed before, on the way to another array, or -1. The last of them: the others may be a part of it.
  result = -1
  if besides.taken: return               # all of this one is computed again, and this time it stays
  for k in 0 ..< p.steps.len:
    if p.steps[k].taken: result = k

proc leaveWaiting(n: Numbers) =
  var kept: seq[Numbers] = @[]
  for w in waiting:
    if w != n: kept.add w
  waiting = kept

proc shapeAlong(s, axes: seq[int]): seq[int] =
  ## The numbers of some axes, in the order they are named.
  result = @[]
  for axis in axes: result.add s[axis]

proc fits(shape: seq[int]; strides: seq[seq[int]]): bool =
  ## Whether a kernel can walk the arrays: at most `maxAxes` axes, after those that continue each other became one.
  var s = shape
  var all = strides
  if shape.len > maxAxes: merged(s, all)
  result = s.len <= maxAxes

proc toldTo(p: Plan; told: var seq[int32]; shape: seq[int]; strides: seq[seq[int]]; offsets, steps: seq[int]) =
  ## The shape, the ways to read and the numbers of the formula, at their places (`kernels.nim`).
  told[3] = int32(shape.len)
  for d in 0 ..< shape.len: told[8 + d] = int32(shape[d])
  for w in 0 ..< strides.len:
    let at = waysAt + wayLen * w
    told[at] = int32(offsets[w])
    told[at + 1] = int32(steps[w])
    for d in 0 ..< shape.len: told[at + 2 + d] = int32(strides[w][d])
  for k in 0 ..< p.bits.len: told[waysAt + wayLen * (p.reads.len + 1) + k] = p.bits[k]

proc longOf(p: Plan): int = waysAt + wayLen * (p.reads.len + 1) + p.bits.len

proc runItems(p: Plan; answer: DType; shape0, strides0: seq[int]; offset: int; into: Room; over: bool) {.canFail.} =
  ## The plan for every item of a shape, into a room.
  if size(shape0) == 0: return
  let order = memoryOrder(shape0, [strides0])
  var shape = reordered(shape0, order)
  var strides: seq[seq[int]] = @[]
  var offsets: seq[int] = @[]
  for r in p.reads:
    strides.add reordered(r.strides, order)
    offsets.add r.offset
  strides.add reordered(strides0, order)
  offsets.add offset
  merged(shape, strides)
  if shape.len > maxAxes: fail("a write into an array of " & $shape.len & " axes: the backend gpu walks " & $maxAxes)
  let flat = shape.len <= 1
  var steps: seq[int] = @[]
  for s in strides: steps.add(if shape.len == 1: s[0] else: 0)
  var told: seq[int32] = @[]
  var x = 1
  var y = 1
  start(told, longOf(p), size(shape), x, y)
  toldTo(p, told, shape, strides, offsets, steps)
  let name = nameOf(p.recipe, (if over: "w" else: "i") & (if flat: "1." else: "n.") & $number(answer))
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, itemKernel(p.recipe, answer, flat, over))
  var rooms: seq[uint64] = @[]
  for r in p.rooms: rooms.add handle(r.room)
  rooms.add handle(into)
  run(kernel, rooms, told, x, y)
  for s in p.steps: s.taken = true

proc done(n: Numbers) =
  ## The numbers are there, or will be when the list is run: the formula is not needed any more, nor the arrays it reads.
  n.given = @[]
  leaveWaiting(n)

proc computeItems(n: Numbers) {.canFail.} =
  ## A formula that goes item by item, in one kernel when it fits in one. When it does not, the longest of its arguments is
  ## computed first, and so is a step that an earlier kernel has computed on the way to something else: what many formulas
  ## need is not computed again for each.
  while true:
    var p = emptyPlan()
    if n.what == kFill:
      let one = argOf(p, Given(numbers: n, strides: @[], offset: 0))
      p.recipe.steps.add Step(what: kFill, text: "a", args: @[one], source: n.dt, answer: n.dt)
    else: discard argOf(p, Given(numbers: n, strides: @[], offset: 0))
    let again = oneWas(p, n)
    if again >= 0: computeItems(p.steps[again])
    elif tooLarge(p) and largest(n.given) >= 0: computeItems(n.given[largest(n.given)].numbers)
    else:
      var room = newRoom(4 * max(n.items, 1))
      runItems(p, n.dt, n.shape, n.strides, 0, room, false)
      n.room = move(room)
      n.there = true
      done(n)
      return

proc keepShort(n: Numbers) {.canFail.} =
  ## Computes arguments of a new formula until the rest of it fits in one kernel.
  while true:
    var p = emptyPlan()
    discard argOf(p, Given(numbers: n, strides: @[], offset: 0))
    if not tooLarge(p) or largest(n.given) < 0: return
    computeItems(n.given[largest(n.given)].numbers)

proc folded(op: ReduceOp; p: Plan; last: Arg; source, answer: DType; shape: seq[int]; strides: seq[seq[int]]; steps: seq[int]; count: int;
            together: bool; into: Room) {.canFail.} =
  ## Folds `count` items for each item of `shape`. The items are folded `foldLen` at a time, and then the answers of that, until
  ## one is left: like the rounds of a tournament. The first round may compute the items by a formula.
  let n = size(shape)
  let runs = (count + foldLen - 1) div foldLen
  var offsets: seq[int] = @[]
  for r in p.reads: offsets.add r.offset
  var told: seq[int32] = @[]
  var x = 1
  var y = 1
  start(told, longOf(p), n * runs, x, y)
  toldTo(p, told, shape, strides, offsets, steps)
  told[2] = int32(count)
  told[4] = int32(runs)
  told[5] = (if together: 1'i32 else: 0'i32)
  let name = nameOf(p.recipe, "f" & $ord(op) & "." & $number(source) & $number(answer) & "." & $ord(last.kind) & "." & $last.at)
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, foldKernel(op, p.recipe, last, source, answer))
  var rooms: seq[uint64] = @[]
  for r in p.rooms: rooms.add handle(r.room)
  if runs == 1:
    rooms.add handle(into)
    run(kernel, rooms, told, x, y)
  else:
    let between = numbersOf(answer, n * runs)
    giveRoom(between)
    rooms.add handle(between.room)
    run(kernel, rooms, told, x, y)
    var next = emptyPlan()
    let one = argOf(next, Given(numbers: between, strides: @[runs], offset: 0))
    folded(op, next, one, answer, answer, @[n], @[@[runs]], @[1], runs, true, into)

proc computeFold(n: Numbers) {.canFail.} =
  ## A fold, with the formula of what it folds in the same kernel when that can be walked along the axes of the fold.
  let op = ReduceOp(n.what - kFold)
  let g = n.given[0]
  let stayShape0 = shapeAlong(n.shape, n.stay)
  let goShape0 = shapeAlong(n.shape, n.go)
  var room = newRoom(4 * max(n.items, 1))
  while not n.there:
    var p = emptyPlan()
    let last = argOf(p, g)
    let again = oneWas(p, n)
    if again >= 0:
      computeItems(p.steps[again])
      continue
    if last.kind == akStep and (tooLarge(p) or p.steps.len >= most()):
      computeItems(g.numbers)
      continue
    var stayShape = stayShape0
    var goShape = goShape0
    var stay: seq[seq[int]] = @[]
    var go: seq[seq[int]] = @[]
    # after the ways to read comes the array as it would lie in memory: it says in which order NumPy adds
    var ways = p.reads
    ways.add g
    for w in ways:
      var steps = w.strides
      for k in 0 ..< steps.len:
        if n.shape[k] == 1: steps[k] = 0
      stay.add shapeAlong(steps, n.stay)
      go.add shapeAlong(steps, n.go)
    merged(stayShape, stay)
    merged(goShape, go)
    if goShape.len > 1 or stayShape.len > maxAxes:
      if last.kind == akStep: computeItems(g.numbers)
      else:
        # what goes is not one row in memory: put it in rows first
        var turned = n.stay
        for k in 0 ..< n.go.len: turned.add n.go[k]
        let rows = numbersOf(n.source, size(n.shape))
        rows.what = kCast + number(n.source)
        rows.text = "a"
        rows.source = n.source
        rows.shape = shapeAlong(n.shape, turned)
        rows.strides = rowStrides(rows.shape)
        rows.given = @[Given(numbers: g.numbers, strides: shapeAlong(g.strides, turned), offset: g.offset)]
        computeItems(rows)
        let count = size(goShape0)
        var q = emptyPlan()
        let one = argOf(q, Given(numbers: rows, strides: @[count], offset: 0))
        folded(op, q, one, n.source, n.dt, @[n.items], @[@[count]], @[1], count, true, room)
        n.there = true
    else:
      let count = (if goShape.len == 0: 1 else: goShape[0])
      var steps: seq[int] = @[]
      for w in go: steps.add(if goShape.len == 0: 0 else: w[0])
      let step = steps[steps.len - 1]
      var together = true
      for s in stay[stay.len - 1]:
        if abs(s) < abs(step) and s != 0: together = false
      var strides: seq[seq[int]] = @[]
      for w in 0 ..< p.reads.len: strides.add stay[w]
      steps.setLen(p.reads.len)
      folded(op, p, last, n.source, n.dt, stayShape, strides, steps, count, together, room)
      for s in p.steps: s.taken = true
      n.there = true
  n.room = move(room)
  done(n)

proc compute(n: Numbers) {.canFail.} =
  ## Puts what gives the numbers on the list, if it is not there yet.
  if n.there: return
  if n.what >= kFold: computeFold(n)
  else: computeItems(n)

proc wait(n: Numbers) {.canFail.} =
  ## A new formula waits, and what it takes does not wait for itself any more. When many wait, the ones that nobody can name are
  ## forgotten, and the oldest of the others is computed.
  for k in 0 ..< n.given.len: leaveWaiting(n.given[k].numbers)
  waiting.add n
  if waiting.len > mostWaiting:
    var kept: seq[Numbers] = @[]
    for k in 0 ..< waiting.len:
      if not alone(waiting[k]) or k == waiting.len - 1: kept.add waiting[k]
    waiting = kept
    if waiting.len > mostWaiting:
      let oldest = waiting[0]
      compute(oldest)

proc gpuWait*() {.canFail.} =
  ## Computes what the program has asked for and still holds, and waits until the GPU has done it: for measuring. A program that
  ## reads its numbers does not need it.
  var k = 0
  var held: seq[Numbers] = @[]
  while k < waiting.len:
    if not alone(waiting[k]): held.add waiting[k]
    k = k + 1
  waiting = @[]
  for n in held: compute(n)
  waitForAll()

proc along(a: GpuArray; shape: seq[int]): seq[int] {.canFail.} =
  ## The strides of the array read as a larger shape.
  var ok = false
  result = broadcastStrides(a.way.shape, a.way.strides, shape, ok)
  if not ok: fail("the shape " & shapeText(a.way.shape) & " does not broadcast to " & shapeText(shape))

proc givenTo(a: GpuArray; whole: seq[int]): Given {.canFail.} =
  ## The array as an operation over a shape reads it. A formula stays one when it is read item for item, as it is; before any other
  ## way to read it (a view, a broadcast) it is computed. So is a fold.
  let n = a.buf.numbers
  let steps = along(a, whole)
  if not n.there and n.what != kFill:
    let asItIs = n.what < kFold and a.way.offset == 0 and sameWay(n.shape, whole) and sameWay(n.strides, a.way.strides)
    if not asItIs: compute(n)
  result = Given(numbers: n, strides: steps, offset: a.way.offset)

proc itemByItem(what: int; text: string; given: seq[GpuArray]; answer: DType; whole: seq[int]; done: var bool): GpuArray {.canFail.} =
  ## An array computed item by item from others, when somebody needs it. `done` says whether there is a kernel for it.
  done = text.len > 0
  result = given[0]
  if done:
    var strides: seq[seq[int]] = @[]
    for g in given: strides.add along(g, whole)
    let order = memoryOrder(whole, strides)
    let n = numbersOf(answer, size(whole))
    refuseSize(4 * n.items)
    let way = wayOf(answer, whole, order)
    if n.items == 0: giveRoom(n)
    else:
      n.what = what
      n.text = text
      n.source = given[given.len - 1].way.dt
      n.shape = whole
      n.strides = way.strides
      if whole.len > maxAxes:
        # so many axes are walked only when some of them continue each other
        strides.add way.strides
        done = fits(whole, strides)
        if not done: return
        for g in given: compute(g.buf.numbers)
      for g in given:
        let t = givenTo(g, whole)
        n.given.add t
      if whole.len > maxAxes: compute(n)
      else:
        keepShort(n)
        wait(n)
    result = GpuArray(buf: GpuBuffer(numbers: n), way: way)

proc everywhere(dtype: DType; shape: seq[int]; bits: int32): GpuArray {.canFail.} =
  ## One number everywhere: a formula that reads it is told the number.
  let n = numbersOf(dtype, size(shape))
  refuseSize(4 * n.items)
  let way = wayOf(dtype, shape, @[])
  n.what = kFill
  n.bits = bits
  n.shape = shape
  n.strides = way.strides
  if n.items == 0: giveRoom(n)
  result = GpuArray(buf: GpuBuffer(numbers: n), way: way)

proc copy*(a: GpuArray): GpuArray {.canFail.} =
  ## The same numbers in a room of their own, in reading order.
  let n = numbersOf(a.way.dt, size(a.way.shape))
  let way = wayOf(a.way.dt, a.way.shape, @[])
  if n.items == 0: giveRoom(n)
  else:
    n.what = kCast + number(a.way.dt)
    n.text = "a"
    n.shape = a.way.shape
    n.strides = way.strides
    let t = givenTo(a, a.way.shape)
    n.given = @[t]
    if n.shape.len > maxAxes: compute(n)
    else:
      keepShort(n)
      wait(n)
  result = GpuArray(buf: GpuBuffer(numbers: n), way: way)

# ---- Writing

proc bitsOf(s: Scalar; d: DType): int32 {.canFail.} =
  ## One number as the 32 bits it has in a room.
  let v = fit(s, d)
  case d
  of dtFloat32: result = cast[int32](float32(v.f))
  of dtUint32: result = cast[int32](uint32(v.u))
  else: result = int32(v.i)

proc ownRoom(a: GpuArray) {.canFail.} =
  ## Before a write: the numbers are there, and no formula that still waits reads them. One that does keeps the old numbers, and
  ## the array gets a copy.
  compute(a.buf.numbers)
  if not alone(a.buf.numbers):
    let n = numbersOf(a.buf.numbers.dt, a.buf.numbers.items)
    n.what = kCast + number(n.dt)
    n.text = "a"
    n.source = n.dt
    n.shape = @[n.items]
    n.strides = @[1]
    n.given = @[Given(numbers: a.buf.numbers, strides: @[1], offset: 0)]
    if n.items == 0: giveRoom(n)
    else: computeItems(n)
    a.buf.numbers = n
  a.buf.numbers.here = @[]

proc writeOver(what: int; text: string; a: GpuArray; given: seq[GpuArray]) {.canFail.} =
  ## Writes into the array, item by item, from what is there (`a` in the text) and from what is given (`b` and `c`).
  let shape = a.way.shape
  if size(shape) == 0: return
  compute(a.buf.numbers)
  # a kernel may not read and write one room under two names: what reads this one is computed before
  var sources: seq[Given] = @[]
  for g in given:
    var from0 = g
    if g.buf == a.buf: from0 = copy(g)
    let t = givenTo(from0, shape)
    if not t.numbers.there:
      var p = emptyPlan()
      discard argOf(p, t)
      for r in p.rooms:
        if r == a.buf.numbers: compute(t.numbers)
    sources.add t
  ownRoom(a)
  while true:
    var p = emptyPlan()
    var args = @[Arg(kind: akNow, at: 0)]
    for t in sources: args.add argOf(p, t)
    p.recipe.steps.add Step(what: what, text: text, args: args, source: a.way.dt, answer: a.way.dt)
    let again = oneWas(p, a.buf.numbers)
    if again >= 0: computeItems(p.steps[again])
    elif (tooLarge(p) or p.steps.len >= most()) and largest(sources) >= 0: computeItems(sources[largest(sources)].numbers)
    else:
      runItems(p, a.way.dt, shape, a.way.strides, a.way.offset, a.buf.numbers.room, true)
      return

# ---- Numbers of the GPU, fetched

proc fetched(n: Numbers): Buffer {.canFail.} =
  ## All the numbers of a buffer, in the processor's memory. This is what waits for the GPU.
  if n.here.len > 0: return n.here[0]
  let count = n.items
  result = newBuffer(n.dt, count)
  let same = not n.there and n.what == kFill       # one number everywhere needs no GPU
  if not same: compute(n)
  if count > 0:
    case n.dt
    of dtBool:
      var wide = newSeq[uint32](count)
      let x = rowToWrite(wide)
      if not same: get(n.room, 0, x, 4 * count)
      let z = rowToWrite(result.b)
      for k in 0 ..< count: z[k] = (if same: n.bits != 0'i32 else: x[k] != 0'u32)
    of dtInt32:
      let z = rowToWrite(result.i32)
      if same: (for k in 0 ..< count: z[k] = n.bits)
      else: get(n.room, 0, z, 4 * count)
    of dtUint32:
      let z = rowToWrite(result.u32)
      if same: (for k in 0 ..< count: z[k] = cast[uint32](n.bits))
      else: get(n.room, 0, z, 4 * count)
    else:
      let z = rowToWrite(result.f32)
      if same: (for k in 0 ..< count: z[k] = cast[float32](n.bits))
      else: get(n.room, 0, z, 4 * count)
  if count <= keptHere: n.here = @[result]

proc onCpu(a: GpuArray): CpuArray {.canFail.} =
  ## The array on the CPU backend, to read. Of a small part of a large array only the part travels.
  if a.buf.numbers.here.len == 0 and 2 * size(a.way.shape) < a.buf.numbers.items: return onCpu(copy(a))
  let w = a.way
  result = CpuArray(buf: fetched(a.buf.numbers), dt: w.dt, shape: w.shape, strides: w.strides, offset: w.offset, readOnly: true)

proc gpuToCpu*(a: GpuArray): CpuArray {.canFail.} =
  ## The numbers on the CPU backend, for whoever asked to write as they like. This waits for the GPU.
  let c = onCpu(a)
  if a.buf.numbers.here.len == 0 and c.offset == 0 and size(c.shape) == bufferLen(c.buf):      # nobody else has these
    result = CpuArray(buf: c.buf, dt: c.dt, shape: c.shape, strides: c.strides, offset: 0, readOnly: false)
  else: result = copy(c)

proc gpuFromCpu*(c: CpuArray): GpuArray {.canFail.} =
  ## An array of the CPU backend, copied into the GPU's memory.
  result = sent(c)
  if result.buf.numbers.here.len > 0: result.buf.numbers.here = @[]      # `sent` may have kept the caller's own buffer, which can be written

proc byProcessor(a: GpuArray): CpuArray {.canFail.} =
  ## The same, for a request that has no kernel.
  countProcessor()
  result = onCpu(a)

proc values*(a: GpuArray): Values {.canFail.} = values(onCpu(a))
  ## The numbers, in reading order: this waits for the GPU.

# ---- Elementwise

proc unary*(op: UnaryOp; a: GpuArray): GpuArray {.canFail.} =
  ## Writes the operation down.
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  var done = false
  result = itemByItem(kUnary + ord(op), formula(op, dtype(a)), @[a], resultDType(op, dtype(a)), a.way.shape, done)
  if not done: result = sent(unary(op, byProcessor(a)))

proc binary*(op: BinaryOp; a, b: GpuArray): GpuArray {.canFail.} =
  ## Writes the operation down. The shapes broadcast.
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  var done = false
  result = itemByItem(kBinary + ord(op), formula(op, dtype(a)), @[a, b], resultDType(op, dtype(a)), broadcastShapes(a.way.shape, b.way.shape), done)
  if not done: result = sent(binary(op, byProcessor(a), onCpu(b)))

proc astype*(a: GpuArray; to: DType; copy: bool): GpuArray {.canFail.} =
  ## The numbers in another dtype.
  if dtype(a) == to: return (if copy: copy(a) else: a)
  let refused = castRefusal(dtype(a), to)
  if refused.len > 0: fail(refused)
  if to notin gpuDTypes: fail("the backend gpu has no " & name(to))
  var done = false
  result = itemByItem(kCast + number(to), castFormula(dtype(a), to), @[a], to, a.way.shape, done)
  if not done: result = sent(astype(byProcessor(a), to, true))

proc select*(c, a, b: GpuArray): GpuArray {.canFail.} =
  ## Of two arrays, item by item, the first where the condition is true.
  if dtype(c) != dtBool: fail("the condition of where holds " & name(dtype(c)) & ", not bools")
  if dtype(a) != dtype(b): fail("where of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  var done = false
  result = itemByItem(kSelect, "select(c, b, a != 0u)", @[c, a, b], dtype(a), broadcastShapes(broadcastShapes(c.way.shape, a.way.shape), b.way.shape), done)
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
  let n = a.buf.numbers
  if n.here.len > 0 or n.items <= keptHere: return item(onCpu(a), index)
  let one = newBuffer(dtInt32, 1)
  compute(n)
  get(n.room, 4 * at, rowToWrite(one.i32), 4)
  let bits = one.i32[0]
  result = Scalar(dtype: dtype(a), f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  case dtype(a)
  of dtFloat32: result.f = float(cast[float32](bits))
  of dtUint32: result.u = uint64(cast[uint32](bits))
  else: result.i = int64(bits)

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
  ownRoom(a)
  put(a.buf.numbers.room, 4 * at, rowOf(bits), 4)

proc refuseWrite(a, b: GpuArray) {.canFail.} =
  refuseWrite(a)
  if dtype(a) != dtype(b): fail("writing " & name(dtype(b)) & " into an array of " & name(dtype(a)) & " without a conversion")

proc write*(a: var GpuArray; b: GpuArray) {.canFail.} =
  ## Writes the numbers of `b` over those of `a`.
  refuseWrite(a, b)
  var ok = false
  discard broadcastStrides(b.way.shape, b.way.strides, a.way.shape, ok)
  if not ok: fail("a shape " & shapeText(b.way.shape) & " cannot be written into a shape " & shapeText(a.way.shape))
  writeOver(kCast + number(dtype(a)), "b", a, @[b])

proc writeWhere*(a: var GpuArray; mask, b: GpuArray) {.canFail.} =
  ## Writes the numbers of `b` where the mask is true.
  refuseWrite(a, b)
  if dtype(mask) != dtBool: fail("a mask holds bools, and this array holds " & name(dtype(mask)))
  var ok = false
  discard broadcastStrides(mask.way.shape, mask.way.strides, a.way.shape, ok)
  if not ok: fail("a mask of shape " & shapeText(mask.way.shape) & " on an array of shape " & shapeText(a.way.shape))
  discard broadcastStrides(b.way.shape, b.way.strides, a.way.shape, ok)
  if not ok: fail("a shape " & shapeText(b.way.shape) & " cannot be written into a shape " & shapeText(a.way.shape))
  writeOver(kWriteWhere, "select(a, c, b != 0u)", a, @[mask, b])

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
  writeOver(kBinary + ord(op), formula(op, dtype(a)), a, @[b])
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
  values(withWay(a, wayOf(dtype(a), @[a.buf.numbers.items], @[])))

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
  a = everywhere(dtype, shape, bitsOf(s, dtype))

# ---- Reduced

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
  var steps = a.way.strides
  for k in 0 ..< whole.len:
    if whole[k] == 1: steps[k] = 0
  let order = memoryOrder(whole, [steps])
  let n = numbersOf(answer, size(shape))
  for k in 0 ..< whole.len:
    let axis = (if order.len == 0: k else: order[k])
    if reduced[axis]: n.go.add axis
    else: n.stay.add axis
  # the answer has the order of the axes that stay
  let into = rowStrides(shapeAlong(whole, n.stay))
  var way = wayOf(answer, shape, @[])
  for k in 0 ..< n.stay.len:
    var place = 0
    for axis in 0 ..< n.stay[k]:
      if keepdims or not reduced[axis]: place = place + 1
    way.strides[place] = into[k]
  n.what = kFold + ord(op)
  n.source = dtype(a)
  n.given = @[givenTo(a, whole)]
  n.shape = whole
  n.strides = into
  if n.stay.len > maxAxes or whole.len > maxAxes: compute(n)
  else: wait(n)
  result = GpuArray(buf: GpuBuffer(numbers: n), way: way)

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

var plainProducts {.threadvar.}: bool

proc gpuPlainProducts*(on: bool) = plainProducts = on
  ## The matrix product the plain way, each item of the answer by a worker of its own and from the first product to the last: slower, and
  ## what the quick one is checked against.

proc plainProduct(a, b: GpuArray; shape: seq[int]): GpuArray {.canFail.} =
  ## Each item of the answer by a worker of its own.
  let na = a.way.shape.len
  let nb = b.way.shape.len
  result = newArray(dtype(a), shape, @[])
  let count = a.way.shape[na - 1]
  let n = size(shape)
  var told: seq[int32] = @[]
  var x = 1
  var y = 1
  start(told, toldLen, n, x, y)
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
  compute(a.buf.numbers)
  compute(b.buf.numbers)
  let name = "product " & $number(dtype(a))
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, productKernel(dtype(a)))
  run(kernel, [handle(a.buf.numbers.room), handle(b.buf.numbers.room), handle(result.buf.numbers.room)], told, x, y)

const pieceLen = 512       # how many products are added in one go, when an answer is small and what goes is long

proc blockProduct(a, b: GpuArray; shape: seq[int]): GpuArray {.canFail.} =
  ## In blocks: both sides have as many axes as the answer, two at least.
  let n = shape.len
  let (high, wide, count) = (shape[n - 2], shape[n - 1], a.way.shape[n - 1])
  let (r, c) = ((if high == 1: 1 else: 4), (if wide == 1: 1 else: 4))
  let down = (high + r - 1) div r
  let across = (wide + c - 1) div c
  var stacks = 1
  for d in 0 ..< n - 2: stacks = stacks * shape[d]
  var w = 1                # a group is 64 blocks: eight by eight, or higher when the answer is narrow
  while w < 8 and w < across: w = w * 2
  let groupsAcross = (across + w - 1) div w
  let groups = groupsAcross * ((stacks * down + 64 div w - 1) div (64 div w))
  let x = min(groups, 65535)
  result = newArray(dtype(a), shape, @[])
  var told: seq[int32] = @[]
  for v in [high, wide, count, n - 2, a.way.offset, b.way.offset, a.way.strides[n - 1], b.way.strides[n - 2], a.way.strides[n - 2],
            b.way.strides[n - 1], down, stacks, x, groupsAcross, w]: told.add int32(v)
  while told.len < blockLen: told.add 0'i32
  for d in 0 ..< n - 2:
    told[16 + d] = int32(shape[d])
    if a.way.shape[d] > 1: told[24 + d] = int32(a.way.strides[d])
    if b.way.shape[d] > 1: told[32 + d] = int32(b.way.strides[d])
  compute(a.buf.numbers)
  compute(b.buf.numbers)
  let name = "block " & $number(dtype(a)) & " " & $r & " " & $c
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, blockKernel(dtype(a), r, c))
  run(kernel, [handle(a.buf.numbers.room), handle(b.buf.numbers.room), handle(result.buf.numbers.room)], told, x, (groups + x - 1) div x)

proc inPieces(a: GpuArray; axis, pieces: int): GpuArray {.canFail.} =
  ## The first items along an axis as a stack of pieces, a view: the new axis is the first.
  var shape: seq[int] = @[]
  var axes = @[axis]
  for d in 0 ..< a.way.shape.len:
    if d == axis: shape.add pieces
    shape.add (if d == axis: pieceLen else: a.way.shape[d])
    axes.add (if d < axis: d else: d + 1)
  permute(reshape(slice(a, axis, 0, pieces * pieceLen, 1), shape, copyIfNeeded), axes)

proc matrixProduct*(a, b: GpuArray): GpuArray {.canFail.} =
  ## The matrix product, by workers that make a block of the answer each. The products of an item are added from the first to the last, except
  ## when the answer is small and they are many: then in pieces of 512, whose sums are added after (decision 0123).
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = matmulShape(a.way.shape, b.way.shape)
  let na = a.way.shape.len
  let nb = b.way.shape.len
  if dtype(a) == dtBool or max(shape.len, 2) >= maxAxes: return sent(matrixProduct(byProcessor(a), onCpu(b)))
  let count = a.way.shape[na - 1]
  if size(shape) == 0: return newArray(dtype(a), shape, @[])
  if count == 0:
    result = newArray(dtype(a), shape, @[])
    fill(result, dtype(a), shape, scalar(0))
    return
  if plainProducts: return plainProduct(a, b, shape)
  # both sides as stacks of tables, with as many axes as the answer has then
  let axes = max(max(na, nb), 2)
  var (left, right, whole) = (a.way.shape, b.way.shape, shape)
  if na == 1:
    left = @[1, count]
    whole = (if nb == 1: whole & @[1] else: whole[0 ..< whole.len - 1] & @[1, whole[whole.len - 1]])
  if nb == 1:
    right = @[count, 1]
    whole.add 1
  while left.len < axes: left = @[1] & left
  while right.len < axes: right = @[1] & right
  let x = reshape(a, left, copyIfNeeded)
  let y = reshape(b, right, copyIfNeeded)
  let pieces = count div pieceLen
  if pieces >= 2 and size(shape) <= 4096:
    result = reduce(rSum, blockProduct(inPieces(x, axes - 1, pieces), inPieces(y, axes - 2, pieces), @[pieces] & whole), @[0], false)
    let there = pieces * pieceLen
    if there < count:
      result = binary(bAdd, result, blockProduct(slice(x, axes - 1, there, count, 1), slice(y, axes - 2, there, count, 1), whole))
  else: result = blockProduct(x, y, whole)
  if shape.len != whole.len: result = reshape(result, shape, copyIfNeeded)
