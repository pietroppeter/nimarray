## The tape backend: the smallest backend that does not compute when asked. An operation is
## written on a tape, with the dtype and the shape of its answer, and the tape is run only when
## the numbers are read. It is how a backend that compiles or sends work elsewhere looks from
## the library (a tracer, a GPU), and it is here so that the library always has two backends
## that differ: it is neither `Indexed` nor `Viewed` (its arrays are not places in memory; a write through a
## mask is the one it can record), and
## it has every other capability. Internal: a program reaches it through `Array`, with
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
## 1024 items at a time (`runInBlocks`; decision 0054): what they compute in between is small, and
## never leaves the processor's nearest cache.
import ../dtypes, ../values, ../scalars, ../ops, ../shapes, ../concepts
import ../compat/failing
import ../compat/cpubackend
include ../compat/canfail

type
  StepKind = enum
    ## `skHeld` is a step whose numbers are there: they were given, or computed before.
    skHeld, skUnary, skBinary, skCast, skCall

  Call = enum
    ## The steps the CPU backend runs.
    cSelect, cReduce, cScan, cJoin, cTake, cSort, cArgsort, cSearch, cMatrixProduct,
    cReshape, cPermute, cSlice, cBroadcast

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
    inputs: seq[Step]    # the steps this one reads
    depth: int           # how many steps in a row lead here
    at: int              # its place on the tape, while the tape is laid out

  Marks = ref object
    ## What an array and its parts know together: how many times the array was written to
    ## (`writeWhere`), and whether it is read-only. A part (a slice, another shape) is on the
    ## CPU backend a view, which sees a write into the array; on a tape it was recorded
    ## before the write, and would show the old numbers. So a part that is older than the
    ## last write fails when it is used, rather than answer what no other backend answers.
    writes: int
    locked: bool

  TapeArray* = object
    ## The tape backend's array: the step that computes it, with the dtype and the shape of the
    ## answer.
    step: Step
    marks: Marks
    seen: int           # how many writes there had been when it was recorded
    part: bool          # whether it is a part of another array

const
  blockLen = 1024       # how many items at a time
  longest = 1000        # how many steps in a row before the tape is run without being asked

proc noMarks(): Marks = Marks(writes: 0, locked: false)

proc ownNumbers(a: var TapeArray) =
  ## The array is an answer with numbers of its own: no other array is a part of it yet.
  a.marks = noMarks()
  a.seen = 0
  a.part = false

proc partOf(result: var TapeArray; a: TapeArray) =
  ## The array reads the numbers of `a`, as a view does.
  result.marks = a.marks
  result.seen = a.seen
  result.part = true

proc refuseStale(a: TapeArray) {.canFail.} =
  ## Fails on a part that a write into its array has left behind.
  if a.seen != a.marks.writes:
    fail("this array was read from another one, which was then written through a mask: on the " &
         "backend tape it does not see the write. Read it again")

proc newStep(kind: StepKind; inputs: seq[Step]; dtype: DType; shape: seq[int]): Step =
  result = Step(kind: kind, dtype: dtype, shape: shape, held: emptyCpuArray(), unaryOp: uNegative,
                binaryOp: bAdd, call: cSelect, ints: @[], flag: false, fold: rSum, inputs: inputs,
                depth: 0, at: -1)
  for s in inputs:
    if s.depth >= result.depth: result.depth = s.depth + 1

proc holding(numbers: CpuArray): Step =
  result = newStep(skHeld, @[], dtype(numbers), shape(numbers))
  result.held = numbers

const tapeCapabilities* = {capElementwise, capShaped, capReduced, capArranged, capMultiplied, capMasked}
  ## What the tape can do: everything but indexing and views, since its arrays are not
  ## places in memory. `has(bkTape, capability)` reads it.

proc emptyTapeArray*(): TapeArray =
  ## An array with no item, to `load` values into.
  ##
  ## ```nim
  ## echo shape(asarray(valuesOf(newSeq[float](0)), bkTape))
  ## ```
  ## ```text
  ## @[0]
  ## ```
  result = TapeArray(step: holding(emptyCpuArray()), marks: noMarks(), seen: 0, part: false)

proc dtype*(a: TapeArray): DType =
  ## The dtype the array will have, known without running the tape.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2], dtInt8, bkTape)
  ## echo dtype(less(a, a))
  ## ```
  ## ```text
  ## dtBool
  ## ```
  result = a.step.dtype

proc shape*(a: TapeArray): seq[int] =
  ## The shape the array will have, known without running the tape.
  ##
  ## ```nim
  ## echo shape(asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  result = a.step.shape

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
  a.step = holding(numbers)
  ownNumbers(a)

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
    of cReshape: result = reshape(x[0], s.ints, copyIfNeeded)
    of cPermute: result = permute(x[0], s.ints)
    of cSlice: result = slice(x[0], s.ints[0], s.ints[1], s.ints[2], s.ints[3])
    of cBroadcast: result = broadcastTo(x[0], s.ints)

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

proc runInBlocks(t: Tape; group: seq[int]; done: seq[CpuArray]; answer: var CpuArray): bool {.canFail.} =
  ## The steps of a group, `blockLen` items at a time: each block goes through all of them
  ## before the next one starts. False, with nothing computed, when it is not worth it or would
  ## not be the same: few items, or an array that is not read straight through (stretched, or
  ## in another order, which a later sum would see).
  let last = t.steps[group[group.len - 1]]
  let n = size(last.shape)
  if group.len < 2 or n <= blockLen: return false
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
  var row = emptyCpuArray()
  fill(row, last.dtype, @[n], fit(scalar(0), last.dtype))
  var start = 0
  while start < n:
    let stop = min(start + blockLen, n)
    for p in group:
      var x: seq[CpuArray] = @[]
      for q in t.reads[p]:
        if not inGroup[q] and shape(given[q]).len > 0: x.add slice(given[q], 0, start, stop, 1)
        else:
          x.add given[q]
          # read once: nobody else holds it now, and the answer may be written over it
          if inGroup[q] and t.readers[q] == 1: given[q] = none
      given[p] = compute(t.steps[p], x)
    var place = slice(row, 0, start, stop, 1)
    write(place, given[group[group.len - 1]])
    start = stop
  answer = reshape(row, last.shape, copyIfNeeded)
  result = true

proc run(last: Step) {.canFail.} =
  ## Runs what leads to a step, and keeps its numbers there: reading them again computes nothing,
  ## and what led to them is forgotten.
  if last.kind == skHeld: return
  let t = tapeOf(last)
  let lasts = lastsOf(t)
  let none = emptyCpuArray()
  var groups: seq[seq[int]] = @[]
  var done: seq[CpuArray] = @[]
  var left = t.readers
  for s in t.steps:
    groups.add @[]
    done.add none
  var p = 0
  while p < t.steps.len:
    groups[lasts[p]].add p
    if lasts[p] == p:
      var answer = none
      if runInBlocks(t, groups[p], done, answer):
        for q in groups[p]:
          for r in t.reads[q]:
            left[r] = left[r] - 1
            if left[r] == 0: done[r] = none
        done[p] = answer
      else:
        for q in groups[p]:
          var x: seq[CpuArray] = @[]
          for r in t.reads[q]:
            x.add done[r]
            left[r] = left[r] - 1
            if left[r] == 0: done[r] = none        # read for the last time
          done[q] = compute(t.steps[q], x)
    p = p + 1
  last.held = done[t.steps.len - 1]
  last.kind = skHeld
  last.inputs = @[]
  last.depth = 0

proc values*(a: TapeArray): Values {.canFail.} =
  ## Runs the tape: only now is anything computed.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0], dtFloat64, bkTape)
  ## echo values(a * a + a)
  ## ```
  ## ```text
  ## [2.0, 6.0]
  ## ```
  refuseStale(a)
  run(a.step)
  result = values(a.step.held)

proc recorded(a: TapeArray; step: Step): TapeArray {.canFail.} =
  ## The array a new step computes. A tape that grows without being read is run from time to
  ## time, so that it does not grow for ever.
  result = a
  result.step = step
  ownNumbers(result)
  if step.depth >= longest: run(step)

proc unary*(op: UnaryOp; a: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on the tape. What the operation would refuse is refused now.
  ##
  ## ```nim
  ## echo unary(uNegative, asarray(@[1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [-1.0, -2.0]
  ## ```
  refuseStale(a)
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let s = newStep(skUnary, @[a.step], resultDType(op, dtype(a)), shape(a))
  s.unaryOp = op
  result = recorded(a, s)
  # on the CPU backend the parts of a complex number are read where they are
  if op == uReal or op == uImag: partOf(result, a)

proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on two arrays.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2], dtInt64, bkTape)
  ## echo binary(bSubtract, a, a)
  ## ```
  ## ```text
  ## [0, 0]
  ## ```
  refuseStale(a)
  refuseStale(b)
  # what the kernels would refuse when the tape runs is refused when it is recorded
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let s = newStep(skBinary, @[a.step, b.step], resultDType(op, dtype(a)), broadcastShapes(shape(a), shape(b)))
  s.binaryOp = op
  result = recorded(a, s)

proc copy*(a: TapeArray): TapeArray {.canFail.} =
  ## The same tape, as an array of its own: a write into one is not seen by the other.
  ##
  ## ```nim
  ## echo copy(asarray(@[1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## ```
  refuseStale(a)
  result = a
  ownNumbers(result)

proc astype*(a: TapeArray; to: DType; copy: bool): TapeArray {.canFail.} =
  ## Records a conversion to another dtype.
  ##
  ## ```nim
  ## echo dtype(astype(asarray(@[1, 2], dtInt8, bkTape), dtFloat32))
  ## ```
  ## ```text
  ## dtFloat32
  ## ```
  refuseStale(a)
  if dtype(a) == to:
    return (if copy: copy(a) else: a)
  let refused = castRefusal(dtype(a), to)
  if refused.len > 0: fail(refused)
  result = recorded(a, newStep(skCast, @[a.step], to, shape(a)))

# ---- The steps the CPU backend runs
#
# Each is recorded with the dtype and the shape its answer will have, and what it would
# refuse is refused when it is recorded, where that can be known without the numbers.

proc record(call: Call; inputs: seq[TapeArray]; ints: seq[int]; flag: bool; fold: ReduceOp;
            dtype: DType; shape: seq[int]): TapeArray {.canFail.} =
  for x in inputs: refuseStale(x)
  var read: seq[Step] = @[]
  for x in inputs: read.add x.step
  let s = newStep(skCall, read, dtype, shape)
  s.call = call
  s.ints = ints
  s.flag = flag
  s.fold = fold
  result = recorded(inputs[0], s)

proc fill*(a: var TapeArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  ## Starts a tape with an array of one value: the numbers are made now, as a first step.
  ##
  ## ```nim
  ## echo zeros(@[3], dtInt8, bkTape)
  ## ```
  ## ```text
  ## [0, 0, 0]
  ## ```
  var c = emptyCpuArray()
  fill(c, dtype, shape, s)
  a.step = holding(c)
  ownNumbers(a)

proc select*(c, a, b: TapeArray): TapeArray {.canFail.} =
  ## Records a choice between two arrays, item by item.
  ##
  ## ```nim
  ## let x = asarray(@[1, 2, 3], dtInt64, bkTape)
  ## echo where(less(x, x + x - asarray(@[2], dtInt64, bkTape)), x, -x)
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
  ## let total = sum(asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape), axis = 0)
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
  ## echo cumulativeSum(asarray(@[1, 2, 3], dtInt64, bkTape))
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
  ## let a = asarray(@[1, 2], dtInt64, bkTape)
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
  ## echo take(asarray(@[10, 20, 30], dtInt64, bkTape), asarray(@[2, 0], dtInt64, bkTape), axis = 0)
  ## ```
  ## ```text
  ## [30, 10]
  ## ```
  if dtype(indices) == dtBool:
    refuseStale(indices)
    run(indices.step)
    let mask = indices.step.held
    let n = size(shape(mask))
    if shape(mask).len != 1 or n != shape(a)[axisIndex(axis, shape(a).len)]:
      fail("a mask of shape " & shapeText(shape(mask)) & " on an axis of length " & $shape(a)[axisIndex(axis, shape(a).len)])
    var at = emptyTapeArray()
    at.step = holding(trues(mask))
    return take(a, at, axis)
  if not isInteger(dtype(indices)):
    fail("an index is a whole number, and this array holds " & name(dtype(indices)))
  result = record(cTake, @[a, indices], @[axis], false, rSum, dtype(a),
                  takeShape(shape(a), shape(indices), axis))

proc sort*(a: TapeArray; axis: int; descending: bool): TapeArray {.canFail.} =
  ## Records a sort along an axis.
  ##
  ## ```nim
  ## echo sort(asarray(@[3, 1, 2], dtInt64, bkTape))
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
  ## echo argsort(asarray(@[3, 1, 2], dtInt64, bkTape))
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
  ## echo searchsorted(asarray(@[10, 20, 30], dtInt64, bkTape), asarray(@[25], dtInt64, bkTape))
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
  ## let a = asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape)
  ## echo shape(matmul(a, a)), " ", matmul(a, a)
  ## ```
  ## ```text
  ## @[2, 2] [[7, 10], [15, 22]]
  ## ```
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  result = record(cMatrixProduct, @[a, b], @[], false, rSum, dtype(a), matmulShape(shape(a), shape(b)))

proc reshape*(a: TapeArray; shape: seq[int]; mode: CopyMode): TapeArray {.canFail.} =
  ## Records a new shape. On a tape nothing is a view, so every `mode` is accepted: with
  ## `copyAlways` the answer is an array of its own, otherwise a part of `a` (see `writeWhere`).
  ##
  ## ```nim
  ## echo reshape(asarray(@[1, 2, 3, 4], dtInt64, bkTape), @[2, 2])
  ## ```
  ## ```text
  ## [[1, 2], [3, 4]]
  ## ```
  let target = reshapeTarget(size(shape(a)), shape)
  result = record(cReshape, @[a], target, mode == copyAlways, rSum, dtype(a), target)
  if mode != copyAlways: partOf(result, a)

proc permute*(a: TapeArray; axes: seq[int]): TapeArray {.canFail.} =
  ## Records the axes in another order.
  ##
  ## ```nim
  ## echo permuteDims(asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape), @[1, 0])
  ## ```
  ## ```text
  ## [[1, 3], [2, 4]]
  ## ```
  let n = shape(a).len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  var shape = newSeq[int](n)
  var k = 0
  while k < n:
    let axis = axisIndex(axes[k], n)
    if seen[axis]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[axis] = true
    shape[k] = shape(a)[axis]
    k = k + 1
  result = record(cPermute, @[a], axes, false, rSum, dtype(a), shape)
  partOf(result, a)

proc slice*(a: TapeArray; axis, start, stop, step: int): TapeArray {.canFail.} =
  ## Records `start:stop:step` along an axis.
  ##
  ## ```nim
  ## echo slice(asarray(@[0, 1, 2, 3, 4], dtInt64, bkTape), 0, 1, unset, 2)
  ## ```
  ## ```text
  ## [1, 3]
  ## ```
  let ax = axisIndex(axis, shape(a).len)
  var first = 0
  var count = 0
  sliceRange(shape(a)[ax], start, stop, step, first, count)
  var shape = shape(a)
  shape[ax] = count
  result = record(cSlice, @[a], @[axis, start, stop, step], false, rSum, dtype(a), shape)
  partOf(result, a)

proc pick*(a: TapeArray; axis, at: int): TapeArray {.canFail.} =
  ## Records one item along an axis, as a slice of one item and a shape without the axis.
  ##
  ## ```nim
  ## echo pick(asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape), 0, 1)
  ## ```
  ## ```text
  ## [3, 4]
  ## ```
  let ax = axisIndex(axis, shape(a).len)
  if at < 0 or at >= shape(a)[ax]: fail("index " & $at & " is out of range on an axis of length " & $shape(a)[ax])
  var left: seq[int] = @[]
  var k = 0
  for n in shape(a):
    if k != ax: left.add n
    k = k + 1
  result = reshape(slice(a, ax, at, at + 1, 1), left, copyIfNeeded)

proc diagonal*(a: TapeArray; offset: int): TapeArray {.canFail.} =
  ## Records the diagonals, as a slice of each table read as one row: from one item of a diagonal
  ## to the next there is a whole row and one item more.
  ##
  ## ```nim
  ## echo diagonal(asarray(@[@[1, 2], @[3, 4]], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 4]
  ## ```
  var row = 0
  var column = 0
  let shape = shape(a)
  let answer = diagonalShape(shape, offset, row, column)
  let n = shape.len
  let count = answer[n - 2]
  let width = shape[n - 1]
  var rows = answer
  rows[n - 2] = shape[n - 2] * width
  let start = (if count > 0: row * width + column else: 0)
  result = slice(reshape(a, rows, copyIfNeeded), n - 2, start, (if count > 0: start + (count - 1) * (width + 1) + 1 else: 0), width + 1)

proc broadcastTo*(a: TapeArray; shape: seq[int]): TapeArray {.canFail.} =
  ## Records the array read as a larger shape.
  ##
  ## ```nim
  ## echo broadcastTo(asarray(@[1, 2], dtInt64, bkTape), @[2, 2])
  ## ```
  ## ```text
  ## [[1, 2], [1, 2]]
  ## ```
  var ok = false
  discard broadcastStrides(shape(a), rowStrides(shape(a)), shape, ok)
  if not ok: fail("the shape " & shapeText(shape(a)) & " does not broadcast to " & shapeText(shape))
  result = record(cBroadcast, @[a], shape, false, rSum, dtype(a), shape)
  partOf(result, a)

# ---- Masked

proc lock*(a: var TapeArray) =
  ## Marks the array read-only, for good: a write through a mask then fails.
  ##
  ## ```nim
  ## var a = asarray(@[1, 2, 3], backend = bkTape)
  ## a.writeable = false
  ## echo refuses((a[a > 1] = 0))
  ## ```
  ## ```text
  ## true
  ## ```
  a.marks.locked = true

proc writeWhere*(a: var TapeArray; mask, b: TapeArray) {.canFail.} =
  ## Records a write through a mask: the array becomes `where(mask, b, a)`, for every name it
  ## has. A part of another array cannot be written, since that array would not see it, and a
  ## part taken before the write fails from now on.
  ##
  ## ```nim
  ## let a = asarray(@[1, -2, 3], backend = bkTape)
  ## let first = a[0]
  ## a[a < 0] = 0
  ## echo a, " ", refuses((a[_ .. 1][asarray(@[true, false], backend = bkTape)] = 5)), " ", fails(first + 1)
  ## ```
  ## ```text
  ## [1, 0, 3] true true
  ## ```
  if a.marks.locked: fail("this array is read-only: write to a copy of it")
  if a.part:
    fail("a write through a mask into a part of an array: on the backend tape the array would " &
         "not see it. Write the mask of the whole array, or use `where`")
  let answer = select(mask, b, a)
  if not sameShape(shape(answer), shape(a)):
    fail("a mask of shape " & shapeText(shape(mask)) & " and values of shape " & shapeText(shape(b)) &
         " on an array of shape " & shapeText(shape(a)))
  a.step = answer.step
  a.marks.writes = a.marks.writes + 1
  a.seen = a.marks.writes
