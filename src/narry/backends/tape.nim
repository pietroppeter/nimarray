## The tape backend: the smallest backend that does not compute when asked. An operation is
## written on a tape, with the dtype and the shape of its answer, and the tape is run only when
## the numbers are read. It is how a backend that compiles or sends work elsewhere looks from
## the library (a tracer, a GPU), and it is here so that the library always has two backends
## that differ: it is not `Viewed` (its arrays are not places in memory, and have no strides), and
## it has every other capability but `Reused`. Internal: a program reaches it through `Array`, with
## `bkTape`, and the examples here do the same.
##
## When the tape runs, each step is run by the CPU backend: the tape hands it the numbers, as
## a backend that records would hand them to whatever computes for it. What the tape adds
## is what it knows before running: the dtype and the shape of every answer, worked out by
## the same rules (`shapes.nim`, `ops.nim`).
##
## A step names the steps it reads, so an array is one step and what leads to it. An array used
## twice is one step read twice, and what nobody holds any more is forgotten. And because the
## whole expression is known when the tape runs, operations item by item are run together,
## 8192 items at a time (`runInBlocks`; decisions 0054 and 0116): what they compute in between is small, and
## never leaves the processor's caches.
##
## **What was computed is remembered** (decision 0116): when the tape runs, the numbers of every array
## that the program still holds are kept, not only of the one that is read. So a loop that carries
## arrays from one round to the next computes each round once.
##
## **A write is recorded too** (decision 0116). A step never changes: a write makes a new one, the whole array
## with the write in it, and the array is that step from then on. A part of an array (a slice, a transpose)
## remembers how it is read from the whole, so a write into a part is a write into the whole, and a part
## taken before a write reads the new numbers: what a view does in memory, with no memory.
## One thing it does not know: in which order the CPU backend lays an answer in memory. It takes every whole to
## be in reading order, so `reshape` of `m.T * 2` is a part of it here, and a copy on the CPU backend. The standard
## leaves that choice to the library, and a program that needs one says `copy = true`.
import ../dtypes, ../values, ../scalars, ../ops, ../shapes, ../concepts, ../reshaping
import ../compat/failing
import ../compat/cpubackend, ../compat/owners, ../compat/handing
include ../compat/canfail

type
  StepKind = enum
    ## `skHeld` is a step whose numbers are there: they were given, or computed before.
    skHeld, skUnary, skBinary, skCast, skCall

  Call = enum
    ## The steps the CPU backend runs: answers of their own, then ways to read another array, then writes.
    cSelect, cReduce, cScan, cJoin, cTake, cSort, cArgsort, cSearch, cMatrixProduct,
    cReshape, cPermute, cSlice, cPick, cDiagonal, cBroadcast, cReal, cImag,
    cWrite, cWriteWhere, cScatter

  Reading = object
    ## One way to read an array: a call from `cReshape` to `cImag`, with its arguments.
    call: Call
    ints: seq[int]

  Step = ref object
    kind: StepKind
    dtype: DType         # of the answer, as its shape
    shape: seq[int]
    held: CpuArray       # skHeld: the numbers
    unaryOp: UnaryOp     # skUnary
    binaryOp: BinaryOp   # skBinary
    call: Call           # skCall: what is asked, with which arguments
    ints: seq[int]
    flag: bool
    fold: ReduceOp
    path: seq[Reading]   # a write: how the part that is written is read from the whole
    inputs: seq[Step]    # the steps this one reads
    depth: int           # how many steps in a row lead here
    at: int              # its place on the tape, while the tape is laid out

  Place = ref object
    ## Where an array is. Two names of an array have one place, and a write changes its step for both.
    step: Step           # what computes it, as it is now
    writes: int          # how many writes there have been
    locked: bool         # whether it is read-only
    # a part of another array: every array that reads the numbers of a whole knows the whole
    whole: seq[Place]    # none, or the one it is a part of, which is no part itself
    path: seq[Reading]   # how it is read from the whole
    strides: seq[int]    # as if the whole lay in reading order: whether a new shape is still a part
    stretched: bool      # broadcast: it is read-only, as on the CPU backend
    seen: int            # the writes into the whole that `step` knows of

  TapeArray* = object
    ## The tape backend's array: its place, which knows the step that computes it, with the dtype and
    ## the shape of the answer.
    place: Place

const
  blockLen = 8192       # how many items at a time
  longest = 1000        # how many steps in a row before the tape is run without being asked

proc newStep(kind: StepKind; inputs: seq[Step]; dtype: DType; shape: seq[int]): Step =
  result = Step(kind: kind, dtype: dtype, shape: shape, held: emptyCpuArray(), unaryOp: uNegative,
                binaryOp: bAdd, call: cSelect, ints: @[], flag: false, fold: rSum, path: @[], inputs: inputs,
                depth: 0, at: -1)
  for s in inputs:
    if s.depth >= result.depth: result.depth = s.depth + 1

proc holding(numbers: CpuArray): Step =
  result = newStep(skHeld, @[], dtype(numbers), shape(numbers))
  result.held = numbers

proc whole(step: Step): Place =
  ## A new array, which is no part of another.
  Place(step: step, writes: 0, locked: false, whole: @[], path: @[], strides: @[], stretched: false, seen: 0)

const tapeCapabilities* = {capElementwise, capIndexed, capShaped, capReduced, capArranged, capMultiplied, capMasked}
  ## What the tape can do: everything but views with strides, since its arrays are not
  ## places in memory, and writing an answer over an operand. `has(bkTape, capability)` reads it.

proc emptyTapeArray*(): TapeArray =
  ## An array with no item, to `load` values into.
  ##
  ## ```nim
  ## echo shape(asarray(valuesOf(newSeq[float](0)), bkTape))
  ## ```
  ## ```text
  ## @[0]
  ## ```
  result = TapeArray(place: whole(holding(emptyCpuArray())))

proc dtype*(a: TapeArray): DType =
  ## The dtype the array will have, known without running the tape.
  ##
  ## ```nim
  ## let a = asarray([1, 2], dtInt8, bkTape)
  ## echo dtype(less(a, a))
  ## ```
  ## ```text
  ## dtBool
  ## ```
  result = a.place.step.dtype

proc shape*(a: TapeArray): seq[int] =
  ## The shape the array will have, known without running the tape.
  ##
  ## ```nim
  ## echo shape(asarray([1.0, 2.0, 3.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  result = a.place.step.shape

proc load*(a: var TapeArray; v: Values) {.canFail.} =
  ## Starts a tape with the values as its first step.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[1.5, 2.5]), bkTape)
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## ```
  var numbers = emptyCpuArray()
  load(numbers, v)
  a.place = whole(holding(numbers))

# ---- Running

type Tape = object
  ## The steps to run, each after the ones it reads, and which those are, by place.
  steps: seq[Step]
  reads: seq[seq[int]]
  readers: seq[int]       # how many times each is read

proc tapeOf(last: Step): Tape =
  ## Everything that leads to a step. The walk keeps a list of its own instead of calling itself,
  ## since a tape can be long.
  result = Tape(steps: @[], reads: @[], readers: @[])
  var path = @[last]
  var next = @[0]
  while path.len > 0:
    let s = path[path.len - 1]
    let k = next[next.len - 1]
    if k < s.inputs.len:
      next[next.len - 1] = k + 1
      if s.inputs[k].at == -1:
        path.add s.inputs[k]
        next.add 0
    else:
      if s.at == -1:
        s.at = result.steps.len
        result.steps.add s
        var places: seq[int] = @[]
        for i in 0 ..< s.inputs.len:
          let q = s.inputs[i].at
          places.add q
          result.readers[q] = result.readers[q] + 1
        result.reads.add places
        result.readers.add 0
      discard path.pop()
      discard next.pop()
  # the places are only for this run
  for s in result.steps: s.at = -1

proc read(a: CpuArray; call: Call; ints: seq[int]): CpuArray {.canFail.} =
  ## The array read in another way: on the CPU backend, a view.
  case call
  of cReshape: result = reshape(a, ints, copyIfNeeded)
  of cPermute: result = permute(a, ints)
  of cSlice: result = slice(a, ints[0], ints[1], ints[2], ints[3])
  of cPick: result = pick(a, ints[0], ints[1])
  of cDiagonal: result = diagonal(a, ints[0])
  of cBroadcast: result = broadcastTo(a, ints)
  of cReal: result = unary(uReal, a)
  of cImag: result = unary(uImag, a)
  else: fail("not a way to read an array")

proc written(s: Step; x: seq[CpuArray]): CpuArray {.canFail.} =
  ## The whole array with a write in it: over the numbers it had when nobody else can see them,
  ## and over a copy otherwise.
  let path = s.path
  result = (if isFree(x[0]): x[0] else: copy(x[0]))
  for way in path:
    # a new shape is a view of an array in reading order, and that is what the part was taken from
    if way.call == cReshape and not isContiguous(shape(result), strides(result)):
      result = reshape(result, shape(result), copyAlways)
  var part = result
  for way in path: part = read(part, way.call, way.ints)
  case s.call
  of cWrite: write(part, x[1])
  of cWriteWhere: writeWhere(part, x[1], x[2])
  else: scatter(part, x[1], s.ints[0], s.ints[1], x[2])

proc compute(s: Step; x: seq[CpuArray]): CpuArray {.canFail.} =
  ## One step, on the numbers it reads. `x` is the last to hold those that nothing after it reads,
  ## and an operation may be written over them.
  case s.kind
  of skHeld: result = s.held
  of skUnary: result = unary(s.unaryOp, x[0])
  of skBinary:
    var place = onNew
    result = binaryOver(s.binaryOp, x[0], x[1], true, true, place)
  of skCast: result = astype(x[0], s.dtype, false)
  of skCall:
    case s.call
    of cSelect: result = select(x[0], x[1], x[2])
    of cReduce: result = reduce(s.fold, x[0], s.ints, s.flag)
    of cScan: result = scan(s.fold, x[0], s.ints[0])
    of cJoin:
      var parts: seq[CpuArray] = @[]
      for p in x: parts.add p
      result = join(parts, s.ints[0])
    of cTake: result = take(x[0], x[1], s.ints[0])
    of cSort: result = sort(x[0], s.ints[0], s.flag)
    of cArgsort: result = argsort(x[0], s.ints[0], s.flag)
    of cSearch: result = search(x[0], x[1], s.flag)
    of cMatrixProduct: result = matrixProduct(x[0], x[1])
    of cReshape, cPermute, cSlice, cPick, cDiagonal, cBroadcast, cReal, cImag: result = read(x[0], s.call, s.ints)
    of cWrite, cWriteWhere, cScatter: result = written(s, x)

proc isItemByItem(s: Step): bool =
  ## Whether each item of the answer comes from one item of each array the step reads.
  s.kind == skUnary or s.kind == skBinary or s.kind == skCast or (s.kind == skCall and s.call == cSelect)

const nobody = -1

proc lastsOf(t: Tape): seq[int] =
  ## For each step, the step it is run together with: itself, or a later one when nothing else
  ## reads it, and everything from one to the other goes item by item in one shape.
  result = @[]
  for s in t.steps: result.add nobody
  var p = t.steps.len - 1
  while p >= 0:
    let together = isItemByItem(t.steps[p])
    if result[p] == nobody or not together: result[p] = p
    let last = result[p]
    for q in t.reads[p]:
      if together and sameShape(t.steps[q].shape, t.steps[last].shape) and
          (result[q] == nobody or result[q] == last): result[q] = last
      else: result[q] = q
    p = p - 1

proc runInBlocks(t: Tape; group: seq[int]; done: seq[CpuArray]; wanted: seq[bool]; answers: var seq[CpuArray]): bool {.canFail.} =
  ## The steps of a group, `blockLen` items at a time: each block goes through all of them
  ## before the next one starts. False, with nothing computed, when it is not worth it or would
  ## not be the same: few items, or an array that is not read straight through (stretched, or
  ## in another order, which a later sum would see). `wanted` says, for each step of the group, whether
  ## somebody will read it: those have an answer of their own, and the last always is.
  let last = t.steps[group[group.len - 1]]
  let n = size(last.shape)
  # where nobody counts who holds an array, every step has to have its numbers: nothing is gained
  if not ownersAreCounted or group.len < 2 or n <= blockLen: return false
  var inGroup: seq[bool] = @[]
  var given: seq[CpuArray] = @[]                   # what the group reads, as one row each
  for x in done:
    inGroup.add false
    given.add x
  for p in group: inGroup[p] = true
  for p in group:
    for q in t.reads[p]:
      if not inGroup[q]:
        let x = done[q]
        if size(shape(x)) == 1: given[q] = reshape(x, @[], copyIfNeeded)
        elif sameShape(shape(x), last.shape) and sameShape(strides(x), rowStrides(last.shape)):
          given[q] = reshape(x, @[n], copyIfNeeded)
        else: return false
  let none = emptyCpuArray()
  var rows: seq[CpuArray] = @[]
  for k in 0 ..< group.len:
    var row = emptyCpuArray()
    let dtype = t.steps[group[k]].dtype
    if wanted[k]: fill(row, dtype, @[n], fit(scalar(0), dtype))
    rows.add row
  var start = 0
  while start < n:
    let stop = min(start + blockLen, n)
    for k in 0 ..< group.len:
      let p = group[k]
      var x: seq[CpuArray] = @[]
      for q in t.reads[p]:
        if not inGroup[q] and shape(given[q]).len > 0: x.add slice(given[q], 0, start, stop, 1)
        else:
          x.add given[q]
          # read once: nobody else holds it now, and the answer may be written over it
          if inGroup[q] and t.readers[q] == 1: given[q] = none
      given[p] = compute(t.steps[p], x)
      if wanted[k]:
        var place = slice(rows[k], 0, start, stop, 1)
        write(place, given[p])
    start = stop
  answers = @[]
  for k in 0 ..< group.len:
    if wanted[k]: answers.add reshape(rows[k], last.shape, copyIfNeeded)
    else: answers.add none
  result = true

proc keep(s: Step; numbers: CpuArray) =
  ## The step has its numbers, and what led to them is forgotten.
  s.held = numbers
  s.kind = skHeld
  s.inputs = @[]
  s.path = @[]
  s.depth = 0

proc runAll(t: Tape) {.canFail.} =
  ## Runs the steps in order. The steps forget what they read as they are run (`run` gives it back
  ## when one fails), so that a step that is still held after it was read for the last time is held
  ## by the program, or by an array the program has not read yet.
  let lasts = lastsOf(t)
  let none = emptyCpuArray()
  let final = t.steps.len - 1
  var groups: seq[seq[int]] = @[]
  var done: seq[CpuArray] = @[]
  var left = t.readers
  for s in t.steps:
    groups.add @[]
    done.add none
  template readOnce(r: int) =
    left[r] = left[r] - 1
    if left[r] == 0:
      if t.steps[r].kind != skHeld and not alone(t.steps[r]): keep(t.steps[r], done[r])
      done[r] = none
  var p = 0
  while p <= final:
    groups[lasts[p]].add p
    if lasts[p] == p:
      # each step of the group forgets what it reads, the last one first: one that is still held then
      # is held by the program, or by an array that the program has not read yet
      var wanted: seq[bool] = @[]
      for q in groups[p]: wanted.add q == p
      var k = groups[p].len - 1
      while k >= 0:
        let q = groups[p][k]
        if q != p: wanted[k] = not alone(t.steps[q])
        t.steps[q].inputs = @[]
        k = k - 1
      var answers: seq[CpuArray] = @[]
      if runInBlocks(t, groups[p], done, wanted, answers):
        for k in 0 ..< groups[p].len:
          let q = groups[p][k]
          if q == p: done[p] = answers[k]
          elif wanted[k]: keep(t.steps[q], answers[k])
        for q in groups[p]:
          for r in t.reads[q]:
            if lasts[r] != p or r == p: readOnce(r)
      else:
        for q in groups[p]:
          var x: seq[CpuArray] = @[]
          for r in t.reads[q]:
            x.add done[r]
            readOnce(r)
          done[q] = compute(t.steps[q], x)
    p = p + 1
  keep(t.steps[final], done[final])

proc giveBack(t: Tape) =
  ## After a failure: every step without numbers reads again what it read.
  var p = 0
  while p < t.steps.len:
    if t.steps[p].kind != skHeld:
      var inputs: seq[Step] = @[]
      for r in t.reads[p]: inputs.add t.steps[r]
      t.steps[p].inputs = inputs
    p = p + 1

proc run(last: Step) {.canFail.} =
  ## Runs what leads to a step, and keeps its numbers there: reading them again computes nothing.
  ## What was computed on the way is kept too, where the program still holds the array it is of.
  if last.kind == skHeld: return
  let t = tapeOf(last)
  when failuresCanBeCaught:
    try: runAll(t)
    except ArrayError as e:
      giveBack(t)
      fail(e.msg)
  else: runAll(t)

# ---- An array, and the step that computes it now

proc newRead(from0: Step; way: Reading; dtype: DType; shape: seq[int]): Step =
  result = newStep(skCall, @[from0], dtype, shape)
  result.call = way.call
  result.ints = way.ints

proc shapeRead(way: Reading; shape: seq[int]): seq[int] {.canFail.} =
  ## The shape of an array read in another way.
  case way.call
  of cReshape, cBroadcast: result = way.ints
  of cPermute:
    result = @[]
    for axis in way.ints: result.add shape[axisIndex(axis, shape.len)]
  of cSlice:
    let ax = axisIndex(way.ints[0], shape.len)
    var first = 0
    var count = 0
    sliceRange(shape[ax], way.ints[1], way.ints[2], way.ints[3], first, count)
    result = shape
    result[ax] = count
  of cPick:
    result = @[]
    var k = 0
    for n in shape:
      if k != way.ints[0]: result.add n
      k = k + 1
  of cDiagonal:
    var row = 0
    var column = 0
    result = diagonalShape(shape, way.ints[0], row, column)
  else: result = shape

proc now(a: TapeArray): Step {.canFail.} =
  ## The step that computes the array as it is now. A part that was taken before a write into its
  ## whole is read from the whole again.
  let p = a.place
  if p.whole.len > 0 and p.seen != p.whole[0].writes:
    let dtype = p.step.dtype
    var s = p.whole[0].step
    let path = p.path
    for way in path:
      let shape = shapeRead(way, s.shape)
      s = newRead(s, way, (if way.call == cReal or way.call == cImag: dtype else: s.dtype), shape)
    p.step = s
    p.seen = p.whole[0].writes
  result = p.step

proc values*(a: TapeArray): Values {.canFail.} =
  ## Runs the tape: only now is anything computed.
  ##
  ## ```nim
  ## let a = asarray([1.0, 2.0], dtFloat64, bkTape)
  ## echo values(a * a + a)
  ## ```
  ## ```text
  ## [2.0, 6.0]
  ## ```
  let s = now(a)
  run(s)
  result = values(s.held)

proc recorded(step: Step): TapeArray {.canFail.} =
  ## The array a new step computes. A tape that grows without being read is run from time to
  ## time, so that it does not grow for ever.
  result = TapeArray(place: whole(step))
  if step.depth >= longest: run(step)

proc stridesOf(a: TapeArray): seq[int] =
  ## The strides of the array in its whole, as if that lay in reading order.
  result = (if a.place.whole.len > 0: a.place.strides else: rowStrides(shape(a)))

proc partOf(a: TapeArray; way: Reading; dtype: DType; shape, strides: seq[int]): TapeArray {.canFail.} =
  ## The array read in another way: a part of it, or of what it is a part of.
  result = recorded(newRead(now(a), way, dtype, shape))
  let whole = (if a.place.whole.len > 0: a.place.whole[0] else: a.place)
  result.place.whole = @[whole]
  result.place.path = a.place.path
  result.place.path.add way
  result.place.strides = strides
  result.place.stretched = a.place.stretched or way.call == cBroadcast
  result.place.seen = whole.writes

proc unary*(op: UnaryOp; a: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on the tape. What the operation would refuse is refused now.
  ##
  ## ```nim
  ## echo unary(uNegative, asarray([1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [-1.0, -2.0]
  ## ```
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  # on the CPU backend the parts of a complex number are read where they are
  if op == uReal or op == uImag:
    let way = Reading(call: (if op == uReal: cReal else: cImag), ints: @[])
    return partOf(a, way, resultDType(op, dtype(a)), shape(a), stridesOf(a))
  let s = newStep(skUnary, @[now(a)], resultDType(op, dtype(a)), shape(a))
  s.unaryOp = op
  result = recorded(s)

proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on two arrays.
  ##
  ## ```nim
  ## let a = asarray([1, 2], dtInt64, bkTape)
  ## echo binary(bSubtract, a, a)
  ## ```
  ## ```text
  ## [0, 0]
  ## ```
  # what the kernels would refuse when the tape runs is refused when it is recorded
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let s = newStep(skBinary, @[now(a), now(b)], resultDType(op, dtype(a)), broadcastShapes(shape(a), shape(b)))
  s.binaryOp = op
  result = recorded(s)

proc copy*(a: TapeArray): TapeArray {.canFail.} =
  ## The same tape, as an array of its own: a write into one is not seen by the other.
  ##
  ## ```nim
  ## echo copy(asarray([1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## ```
  result = TapeArray(place: whole(now(a)))

proc astype*(a: TapeArray; to: DType; copy: bool): TapeArray {.canFail.} =
  ## Records a conversion to another dtype.
  ##
  ## ```nim
  ## echo dtype(astype(asarray([1, 2], dtInt8, bkTape), dtFloat32))
  ## ```
  ## ```text
  ## dtFloat32
  ## ```
  if dtype(a) == to:
    return (if copy: copy(a) else: a)
  let refused = castRefusal(dtype(a), to)
  if refused.len > 0: fail(refused)
  result = recorded(newStep(skCast, @[now(a)], to, shape(a)))

# ---- The steps the CPU backend runs
#
# Each is recorded with the dtype and the shape its answer will have, and what it would
# refuse is refused when it is recorded, where that can be known without the numbers.

proc record(call: Call; inputs: seq[TapeArray]; ints: seq[int]; flag: bool; fold: ReduceOp;
            dtype: DType; shape: seq[int]): TapeArray {.canFail.} =
  var read: seq[Step] = @[]
  for x in inputs: read.add now(x)
  let s = newStep(skCall, read, dtype, shape)
  s.call = call
  s.ints = ints
  s.flag = flag
  s.fold = fold
  result = recorded(s)

proc fill*(a: var TapeArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  ## Starts a tape with an array of one value: the numbers are made now, as a first step.
  ##
  ## ```nim
  ## echo zeros([3], dtInt8, bkTape)
  ## ```
  ## ```text
  ## [0, 0, 0]
  ## ```
  var c = emptyCpuArray()
  fill(c, dtype, shape, s)
  a.place = whole(holding(c))

proc select*(c, a, b: TapeArray): TapeArray {.canFail.} =
  ## Records a choice between two arrays, item by item.
  ##
  ## ```nim
  ## let x = asarray([1, 2, 3], dtInt64, bkTape)
  ## echo where(less(x, x + x - asarray([2], dtInt64, bkTape)), x, -x)
  ## ```
  ## ```text
  ## [-1, -2, 3]
  ## ```
  if dtype(c) != dtBool: fail("the condition of where holds " & name(dtype(c)) & ", not bools")
  if dtype(a) != dtype(b):
    fail("where of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = broadcastShapes(broadcastShapes(shape(c), shape(a)), shape(b))
  result = record(cSelect, @[c, a, b], @[], false, rSum, dtype(a), shape)

proc reduce*(op: ReduceOp; a: TapeArray; axes: seq[int]; keepdims: bool): TapeArray {.canFail.} =
  ## Records a reduction. Its shape is known now: the axes named are gone.
  ##
  ## ```nim
  ## let total = sum(asarray([[1, 2], [3, 4]], dtInt64, bkTape), axis = 0)
  ## echo shape(total), " ", total
  ## ```
  ## ```text
  ## @[2] [4, 6]
  ## ```
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let shape = reducedShape(shape(a), axesOf(axes, shape(a).len), keepdims)
  if (op == rMax or op == rMin) and size(shape(a)) == 0 and size(shape) > 0:
    fail(name(op) & " of no item: an empty array has no largest and no smallest")
  result = record(cReduce, @[a], axes, keepdims, op, resultDType(op, dtype(a)), shape)

proc scan*(op: ReduceOp; a: TapeArray; axis: int): TapeArray {.canFail.} =
  ## Records a running fold along an axis.
  ##
  ## ```nim
  ## echo cumulativeSum(asarray([1, 2, 3], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 3, 6]
  ## ```
  if op != rSum and op != rProd: fail("a running " & name(op) & " is not here")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  if shape(a).len == 0: fail("a running " & name(op) & " of an array with no axis")
  discard axisIndex(axis, shape(a).len)
  result = record(cScan, @[a], @[axis], false, op, resultDType(op, dtype(a)), shape(a))

proc join*(parts: seq[TapeArray]; axis: int): TapeArray {.canFail.} =
  ## Records arrays joined along an axis: they are read by one step.
  ##
  ## ```nim
  ## let a = asarray([1, 2], dtInt64, bkTape)
  ## echo concat([a, a + a])
  ## ```
  ## ```text
  ## [1, 2, 2, 4]
  ## ```
  var shapes: seq[seq[int]] = @[]
  for p in parts:
    if dtype(p) != dtype(parts[0]):
      fail("concat of " & name(dtype(parts[0])) & " and " & name(dtype(p)) & " without promotion")
    shapes.add shape(p)
  result = record(cJoin, parts, @[axis], false, rSum, dtype(parts[0]), concatShape(shapes, axis))

proc take*(a, indices: TapeArray; axis: int): TapeArray {.canFail.} =
  ## Records items taken by their index. An index out of range is found when the tape runs. With
  ## a mask, how many items there are is in its numbers: what leads to it is run now, and its
  ## trues are recorded as positions.
  ##
  ## ```nim
  ## echo take(asarray([10, 20, 30], dtInt64, bkTape), asarray([2, 0], dtInt64, bkTape), axis = 0)
  ## ```
  ## ```text
  ## [30, 10]
  ## ```
  if dtype(indices) == dtBool:
    let step = now(indices)
    run(step)
    let mask = step.held
    let n = size(shape(mask))
    if shape(mask).len != 1 or n != shape(a)[axisIndex(axis, shape(a).len)]:
      fail("a mask of shape " & shapeText(shape(mask)) & " on an axis of length " & $shape(a)[axisIndex(axis, shape(a).len)])
    return take(a, TapeArray(place: whole(holding(trues(mask)))), axis)
  if not isInteger(dtype(indices)):
    fail("an index is a whole number, and this array holds " & name(dtype(indices)))
  result = record(cTake, @[a, indices], @[axis], false, rSum, dtype(a),
                  takeShape(shape(a), shape(indices), axis))

proc sort*(a: TapeArray; axis: int; descending: bool): TapeArray {.canFail.} =
  ## Records a sort along an axis.
  ##
  ## ```nim
  ## echo sort(asarray([3, 1, 2], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## ```
  if shape(a).len == 0: fail("a sort of an array with no axis")
  if isComplex(dtype(a)): fail(refusal("sort", dtype(a)))
  discard axisIndex(axis, shape(a).len)
  result = record(cSort, @[a], @[axis], descending, rSum, dtype(a), shape(a))

proc argsort*(a: TapeArray; axis: int; descending: bool): TapeArray {.canFail.} =
  ## Records the positions a sort would take the items from.
  ##
  ## ```nim
  ## echo argsort(asarray([3, 1, 2], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 2, 0]
  ## ```
  if shape(a).len == 0: fail("a sort of an array with no axis")
  if isComplex(dtype(a)): fail(refusal("argsort", dtype(a)))
  discard axisIndex(axis, shape(a).len)
  result = record(cArgsort, @[a], @[axis], descending, rSum, dtInt64, shape(a))

proc search*(a, probes: TapeArray; right: bool): TapeArray {.canFail.} =
  ## Records a search of probes in a sorted array.
  ##
  ## ```nim
  ## echo searchsorted(asarray([10, 20, 30], dtInt64, bkTape), asarray([25], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [2]
  ## ```
  if shape(a).len != 1: fail("searchsorted in an array with " & $shape(a).len & " axes: it takes one")
  if dtype(a) != dtype(probes):
    fail("searchsorted of " & name(dtype(a)) & " and " & name(dtype(probes)) & " without promotion")
  if isComplex(dtype(a)): fail(refusal("searchsorted", dtype(a)))
  result = record(cSearch, @[a, probes], @[], right, rSum, dtInt64, shape(probes))

proc matrixProduct*(a, b: TapeArray): TapeArray {.canFail.} =
  ## Records a matrix product. Shapes that do not meet are refused now.
  ##
  ## ```nim
  ## let a = asarray([[1, 2], [3, 4]], dtInt64, bkTape)
  ## echo shape(matmul(a, a)), " ", matmul(a, a)
  ## ```
  ## ```text
  ## @[2, 2] [[7, 10], [15, 22]]
  ## ```
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  result = record(cMatrixProduct, @[a, b], @[], false, rSum, dtype(a), matmulShape(shape(a), shape(b)))

proc reshape*(a: TapeArray; shape: seq[int]; mode: CopyMode): TapeArray {.canFail.} =
  ## Records a new shape. The answer is a part of `a` when a view could be, in an array that lies in
  ## reading order, and an array of its own otherwise: the rule of the CPU backend.
  ##
  ## ```nim
  ## echo reshape(asarray([1, 2, 3, 4], dtInt64, bkTape), [2, 2])
  ## ```
  ## ```text
  ## [[1, 2], [3, 4]]
  ## ```
  let target = reshapeTarget(size(shape(a)), shape)
  var ok = true
  var strides = rowStrides(target)
  if size(target) > 0: strides = reshapedStrides(shape(a), stridesOf(a), target, ok)
  let way = Reading(call: cReshape, ints: target)
  if ok and mode != copyAlways: return partOf(a, way, dtype(a), target, strides)
  if mode == copyNever:
    fail("this reshape to " & shapeText(target) & " needs a copy, and copy = false forbids it")
  result = recorded(newRead(now(a), way, dtype(a), target))

proc permute*(a: TapeArray; axes: seq[int]): TapeArray {.canFail.} =
  ## Records the axes in another order.
  ##
  ## ```nim
  ## echo permuteDims(asarray([[1, 2], [3, 4]], dtInt64, bkTape), [1, 0])
  ## ```
  ## ```text
  ## [[1, 3], [2, 4]]
  ## ```
  let n = shape(a).len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  let from0 = stridesOf(a)
  var shape = newSeq[int](n)
  var strides = newSeq[int](n)
  var k = 0
  while k < n:
    let axis = axisIndex(axes[k], n)
    if seen[axis]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[axis] = true
    shape[k] = shape(a)[axis]
    strides[k] = from0[axis]
    k = k + 1
  result = partOf(a, Reading(call: cPermute, ints: axes), dtype(a), shape, strides)

proc slice*(a: TapeArray; axis, start, stop, step: int): TapeArray {.canFail.} =
  ## Records `start:stop:step` along an axis.
  ##
  ## ```nim
  ## echo slice(asarray([0, 1, 2, 3, 4], dtInt64, bkTape), 0, 1, unset, 2)
  ## ```
  ## ```text
  ## [1, 3]
  ## ```
  let ax = axisIndex(axis, shape(a).len)
  var first = 0
  var count = 0
  sliceRange(shape(a)[ax], start, stop, step, first, count)
  var shape = shape(a)
  var strides = stridesOf(a)
  shape[ax] = count
  strides[ax] = strides[ax] * (if step == unset: 1 else: step)
  result = partOf(a, Reading(call: cSlice, ints: @[ax, start, stop, step]), dtype(a), shape, strides)

proc pick*(a: TapeArray; axis, at: int): TapeArray {.canFail.} =
  ## Records one item along an axis, in a shape without the axis.
  ##
  ## ```nim
  ## echo pick(asarray([[1, 2], [3, 4]], dtInt64, bkTape), 0, 1)
  ## ```
  ## ```text
  ## [3, 4]
  ## ```
  let ax = axisIndex(axis, shape(a).len)
  if at < 0 or at >= shape(a)[ax]: fail("index " & $at & " is out of range on an axis of length " & $shape(a)[ax])
  let from0 = stridesOf(a)
  var left: seq[int] = @[]
  var strides: seq[int] = @[]
  var k = 0
  for n in shape(a):
    if k != ax:
      left.add n
      strides.add from0[k]
    k = k + 1
  result = partOf(a, Reading(call: cPick, ints: @[ax, at]), dtype(a), left, strides)

proc diagonal*(a: TapeArray; offset: int): TapeArray {.canFail.} =
  ## Records the diagonals of the last two axes. From one item of a diagonal to the next there is a
  ## step down and a step across.
  ##
  ## ```nim
  ## echo diagonal(asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 4]
  ## ```
  var row = 0
  var column = 0
  let answer = diagonalShape(shape(a), offset, row, column)
  let n = shape(a).len
  let from0 = stridesOf(a)
  var strides: seq[int] = @[]
  var k = 0
  while k < n - 2:
    strides.add from0[k]
    k = k + 1
  strides.add from0[n - 2] + from0[n - 1]
  result = partOf(a, Reading(call: cDiagonal, ints: @[offset]), dtype(a), answer, strides)

proc broadcastTo*(a: TapeArray; shape: seq[int]): TapeArray {.canFail.} =
  ## Records the array read as a larger shape.
  ##
  ## ```nim
  ## echo broadcastTo(asarray([1, 2], dtInt64, bkTape), [2, 2])
  ## ```
  ## ```text
  ## [[1, 2], [1, 2]]
  ## ```
  var ok = false
  let strides = broadcastStrides(shape(a), stridesOf(a), shape, ok)
  if not ok: fail("the shape " & shapeText(shape(a)) & " does not broadcast to " & shapeText(shape))
  result = partOf(a, Reading(call: cBroadcast, ints: shape), dtype(a), shape, strides)

# ---- Written

proc writeable*(a: TapeArray): bool =
  ## Whether the array can be written. Not when it, or what it is a part of, was marked read-only, nor when it was
  ## read as a larger shape.
  ##
  ## ```nim
  ## var a = asarray([1, 2, 3], backend = bkTape)
  ## echo writeable(a), " ", writeable(broadcastTo(a, [2, 3]))
  ## ```
  ## ```text
  ## true false
  ## ```
  result = not a.place.locked and not a.place.stretched
  if a.place.whole.len > 0 and a.place.whole[0].locked: result = false

proc lock*(a: var TapeArray) =
  ## Marks the array read-only, for good, with every part of it: a write then fails.
  ##
  ## ```nim
  ## var a = asarray([1, 2, 3], backend = bkTape)
  ## a.writeable = false
  ## echo refuses((a[a > 1] = 0))
  ## ```
  ## ```text
  ## true
  ## ```
  if a.place.whole.len > 0: a.place.whole[0].locked = true
  else: a.place.locked = true

proc refuseWrite(a, b: TapeArray) {.canFail.} =
  if not writeable(a):
    if a.place.stretched: fail("this array is a broadcast view, which is read-only: write to a copy of it")
    fail("this array is read-only: write to a copy of it")
  if dtype(a) != dtype(b):
    fail("writing " & name(dtype(b)) & " into an array of " & name(dtype(a)) & " without a conversion")

proc becomes(whole: Place; step: Step) {.canFail.} =
  ## The array is another step from now on, for every name and every part of it.
  whole.step = step
  whole.writes = whole.writes + 1
  if step.depth >= longest: run(step)

proc recordWrite(a: TapeArray; call: Call; inputs: seq[TapeArray]; ints: seq[int]) {.canFail.} =
  ## Records a write into `a`, as a step that makes the whole array with the write in it.
  let whole = (if a.place.whole.len > 0: a.place.whole[0] else: a.place)
  var read = @[whole.step]
  for x in inputs: read.add now(x)
  let s = newStep(skCall, read, whole.step.dtype, whole.step.shape)
  s.call = call
  s.ints = ints
  s.path = a.place.path
  becomes(whole, s)

proc write*(a: var TapeArray; b: TapeArray) {.canFail.} =
  ## Records the numbers of `b` written over those of `a`. When they fill an array that is no part of
  ## another, nothing is copied: the array is `b`'s step from then on, which is what `w -= step` becomes.
  ##
  ## ```nim
  ## let w = asarray([[1, 2], [3, 4]], backend = bkTape)
  ## let row = w[0]
  ## w[_, 1] = 0
  ## w -= 1
  ## echo w, " ", row
  ## ```
  ## ```text
  ## [[0, -1], [2, -1]] [0, -1]
  ## ```
  refuseWrite(a, b)
  if a.place.whole.len == 0 and sameShape(shape(a), shape(b)):
    becomes(a.place, now(b))
    return
  var ok = false
  discard broadcastStrides(shape(b), rowStrides(shape(b)), shape(a), ok)
  if not ok:
    fail("a shape " & shapeText(shape(b)) & " cannot be written into a shape " & shapeText(shape(a)))
  recordWrite(a, cWrite, @[b], @[])

proc writeWhere*(a: var TapeArray; mask, b: TapeArray) {.canFail.} =
  ## Records a write through a mask. The array becomes `where(mask, b, a)`, for every name and every
  ## part it has.
  ##
  ## ```nim
  ## let a = asarray([1, -2, 3], backend = bkTape)
  ## let last = a[1 .. 2]
  ## a[a < 0] = 0
  ## last[last > 0] = 7
  ## echo a, " ", last
  ## ```
  ## ```text
  ## [1, 0, 7] [0, 7]
  ## ```
  refuseWrite(a, b)
  if dtype(mask) != dtBool: fail("a mask holds bools, and this array holds " & name(dtype(mask)))
  var fits = false
  discard broadcastStrides(shape(mask), rowStrides(shape(mask)), shape(a), fits)
  if not fits: fail("a mask of shape " & shapeText(shape(mask)) & " on an array of shape " & shapeText(shape(a)))
  discard broadcastStrides(shape(b), rowStrides(shape(b)), shape(a), fits)
  if not fits:
    fail("a shape " & shapeText(shape(b)) & " cannot be written into a shape " & shapeText(shape(a)))
  # a choice for every item can be run together with what is around it
  if a.place.whole.len == 0: becomes(a.place, now(select(mask, b, a)))
  else: recordWrite(a, cWriteWhere, @[mask, b], @[])

proc scatter*(a: var TapeArray; places: TapeArray; axis, axes: int; b: TapeArray) {.canFail.} =
  ## Records a write at positions. A position out of range is found when the tape runs.
  ##
  ## ```nim
  ## let a = zeros([4], dtInt64, bkTape)
  ## scatter(a, asarray([3, 0], backend = bkTape), axis = 0, axes = 1, asarray([7, 8], backend = bkTape))
  ## a[@[1, 2]] += 1
  ## echo a
  ## ```
  ## ```text
  ## [8, 1, 1, 7]
  ## ```
  refuseWrite(a, b)
  if axes < 0 or axis < 0 or axis + axes > shape(a).len:
    fail("scatter along " & $axes & " axes from axis " & $axis & ", in an array with " & $shape(a).len)
  recordWrite(a, cScatter, @[places, b], @[axis, axes])

# ---- One number

proc item*(a: TapeArray; index: openArray[int]): Scalar {.canFail.} =
  ## Runs the tape, and reads one number.
  ##
  ## ```nim
  ## echo item(asarray([1, 2, 3], backend = bkTape) * 2, [1])
  ## ```
  ## ```text
  ## 4
  ## ```
  let s = now(a)
  run(s)
  hand(result, item(s.held, index))

proc setItem*(a: var TapeArray; index: openArray[int]; s: Scalar) {.canFail.} =
  ## Records one number written into the array.
  ##
  ## ```nim
  ## var a = asarray([1, 2, 3], backend = bkTape)
  ## setItem(a, [1], scalar(20))
  ## echo a
  ## ```
  ## ```text
  ## [1, 20, 3]
  ## ```
  if index.len != shape(a).len:
    fail("an index of " & $index.len & " numbers for an array with " & $shape(a).len & " axes")
  var place = a
  for at in index:
    let n = shape(place)[0]
    if at < -n or at >= n: fail("index " & $at & " is out of range on an axis of length " & $n)
    place = pick(place, 0, (if at < 0: at + n else: at))        # from the end, as in Python
  var number = emptyTapeArray()
  fill(number, dtype(a), @[], fit(s, dtype(a)))
  write(place, number)
