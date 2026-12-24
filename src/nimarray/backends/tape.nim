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
import ../dtypes, ../values, ../scalars, ../ops, ../shapes, ../concepts
import ../compat/failing
import cpu
include ../compat/canfail

type
  StepKind = enum skLeaf, skUnary, skBinary, skCast, skCall

  Call = enum
    ## The steps the CPU backend runs.
    cSelect, cReduce, cScan, cJoin, cTake, cSort, cArgsort, cSearch, cMatrixProduct,
    cReshape, cPermute, cSlice, cBroadcast

  Step = object
    kind: StepKind
    leaf: Values        # skLeaf: the numbers
    unaryOp: UnaryOp    # skUnary
    binaryOp: BinaryOp  # skBinary
    to: DType           # skCast
    left, right: int    # the steps this one reads, by position on the tape
    call: Call          # skCall: what is asked, of which steps, with which arguments
    inputs: seq[int]
    ints: seq[int]
    flag: bool
    fold: ReduceOp

  Marks = ref object
    ## What an array and its parts know together: how many times the array was written to
    ## (`writeWhere`), and whether it is read-only. A part (a slice, another shape) is on the
    ## CPU backend a view, which sees a write into the array; on a tape it was recorded
    ## before the write, and would show the old numbers. So a part that is older than the
    ## last write fails when it is used, rather than answer what no other backend answers.
    writes: int
    locked: bool

  TapeArray* = object
    ## The tape backend's array: the tape that computes it (its last step is the array), and
    ## what is known of the answer without running it.
    steps: seq[Step]
    dtype: DType
    shape: seq[int]
    marks: Marks
    seen: int           # how many writes there had been when it was recorded
    part: bool          # whether it is a part of another array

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

proc leafStep(v: Values): Step =
  result = Step(kind: skLeaf, leaf: v, unaryOp: uNegative, binaryOp: bAdd, to: v.dtype,
                left: -1, right: -1, call: cSelect, inputs: @[], ints: @[], flag: false, fold: rSum)

proc append(steps: var seq[Step]; other: seq[Step]): int =
  ## Copies another tape after this one, its positions moved by this one's length. Answers
  ## with the position of its last step: the array it computes.
  let offset = steps.len
  for s0 in other:
    var s = s0
    if s.left >= 0: s.left = s.left + offset
    if s.right >= 0: s.right = s.right + offset
    var k = 0
    while k < s.inputs.len:
      s.inputs[k] = s.inputs[k] + offset
      k = k + 1
    steps.add s
  result = steps.len - 1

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
  result = TapeArray(steps: @[], dtype: dtFloat64, shape: @[0], marks: noMarks(), seen: 0, part: false)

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
  result = a.dtype

proc shape*(a: TapeArray): seq[int] =
  ## The shape the array will have, known without running the tape.
  ##
  ## ```nim
  ## echo shape(asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  result = a.shape

proc load*(a: var TapeArray; v: Values) =
  ## Starts a tape with the values as its first step.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[1.5, 2.5]), bkTape)
  ## ```
  ## ```text
  ## [1.5, 2.5]
  ## ```
  a.steps = @[leafStep(v)]
  a.dtype = v.dtype
  a.shape = v.shape
  ownNumbers(a)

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
  var done: seq[CpuArray] = @[]
  for s in a.steps:
    case s.kind
    of skLeaf:
      var c = emptyCpuArray()
      load(c, s.leaf)
      done.add c
    of skUnary: done.add unary(s.unaryOp, done[s.left])
    of skBinary: done.add binary(s.binaryOp, done[s.left], done[s.right])
    of skCast: done.add astype(done[s.left], s.to, false)
    of skCall:
      var ins: seq[CpuArray] = @[]
      for p in s.inputs: ins.add done[p]
      var r = ins[0]
      case s.call
      of cSelect: r = select(ins[0], ins[1], ins[2])
      of cReduce: r = reduce(s.fold, ins[0], s.ints, s.flag)
      of cScan: r = scan(s.fold, ins[0], s.ints[0])
      of cJoin: r = join(ins, s.ints[0])
      of cTake: r = take(ins[0], ins[1], s.ints[0])
      of cSort: r = sort(ins[0], s.ints[0], s.flag)
      of cArgsort: r = argsort(ins[0], s.ints[0], s.flag)
      of cSearch: r = search(ins[0], ins[1], s.flag)
      of cMatrixProduct: r = matrixProduct(ins[0], ins[1])
      of cReshape: r = reshape(ins[0], s.ints, copyIfNeeded)
      of cPermute: r = permute(ins[0], s.ints)
      of cSlice: r = slice(ins[0], s.ints[0], s.ints[1], s.ints[2], s.ints[3])
      of cBroadcast: r = broadcastTo(ins[0], s.ints)
      done.add r
  if done.len == 0: fail("an empty tape")
  result = values(done[done.len - 1])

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
  if not supports(op, a.dtype): fail(refusal(name(op), a.dtype))
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skUnary
  s.unaryOp = op
  s.left = a.steps.len - 1
  result.steps.add s
  ownNumbers(result)
  result.dtype = resultDType(op, a.dtype)
  # on the CPU backend the parts of a complex number are read where they are
  if op == uReal or op == uImag: partOf(result, a)

proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on two arrays: the second tape is copied after the first.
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
  if a.dtype != b.dtype:
    fail(name(op) & " of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  if not supports(op, a.dtype): fail(refusal(name(op), a.dtype))
  let shape = broadcastShapes(a.shape, b.shape)
  result = a
  # the second tape is copied after the first, and its positions move by the first's length
  let first = a.steps.len - 1
  let second = append(result.steps, b.steps)
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skBinary
  s.binaryOp = op
  s.left = first
  s.right = second
  result.steps.add s
  ownNumbers(result)
  result.dtype = resultDType(op, a.dtype)
  result.shape = shape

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
  if a.dtype == to:
    return (if copy: copy(a) else: a)
  let refused = castRefusal(a.dtype, to)
  if refused.len > 0: fail(refused)
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skCast
  s.to = to
  s.left = a.steps.len - 1
  result.steps.add s
  ownNumbers(result)
  result.dtype = to

# ---- The steps the CPU backend runs
#
# Each is recorded with the dtype and the shape its answer will have, and what it would
# refuse is refused when it is recorded, where that can be known without the numbers.

proc record(call: Call; inputs: seq[TapeArray]; ints: seq[int]; flag: bool; fold: ReduceOp;
            dtype: DType; shape: seq[int]): TapeArray {.canFail.} =
  for x in inputs: refuseStale(x)
  result = inputs[0]
  var at: seq[int] = @[result.steps.len - 1]
  var k = 1
  while k < inputs.len:
    at.add append(result.steps, inputs[k].steps)
    k = k + 1
  var s = leafStep(emptyValues(dtype, @[0]))
  s.kind = skCall
  s.call = call
  s.inputs = at
  s.ints = ints
  s.flag = flag
  s.fold = fold
  result.steps.add s
  ownNumbers(result)
  result.dtype = dtype
  result.shape = shape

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
  let v = values(c)
  a.steps = @[leafStep(v)]
  a.dtype = v.dtype
  a.shape = v.shape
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
  if c.dtype != dtBool: fail("the condition of where holds " & name(c.dtype) & ", not bools")
  if a.dtype != b.dtype:
    fail("where of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  let shape = broadcastShapes(broadcastShapes(c.shape, a.shape), b.shape)
  result = record(cSelect, @[c, a, b], @[], false, rSum, a.dtype, shape)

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
  if not supports(op, a.dtype): fail(refusal(name(op), a.dtype))
  let shape = reducedShape(a.shape, axesOf(axes, a.shape.len), keepdims)
  if (op == rMax or op == rMin) and size(a.shape) == 0 and size(shape) > 0:
    fail(name(op) & " of no item: an empty array has no largest and no smallest")
  result = record(cReduce, @[a], axes, keepdims, op, resultDType(op, a.dtype), shape)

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
  if not supports(op, a.dtype): fail(refusal(name(op), a.dtype))
  if a.shape.len == 0: fail("a running " & name(op) & " of an array with no axis")
  discard axisIndex(axis, a.shape.len)
  result = record(cScan, @[a], @[axis], false, op, resultDType(op, a.dtype), a.shape)

proc join*(parts: seq[TapeArray]; axis: int): TapeArray {.canFail.} =
  ## Records arrays joined along an axis: every tape is copied onto one.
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
    if p.dtype != parts[0].dtype:
      fail("concat of " & name(parts[0].dtype) & " and " & name(p.dtype) & " without promotion")
    shapes.add p.shape
  result = record(cJoin, parts, @[axis], false, rSum, parts[0].dtype, concatShape(shapes, axis))

proc take*(a, indices: TapeArray; axis: int): TapeArray {.canFail.} =
  ## Records items taken by their index. An index out of range is found when the tape runs.
  ##
  ## ```nim
  ## echo take(asarray(@[10, 20, 30], dtInt64, bkTape), asarray(@[2, 0], dtInt64, bkTape), axis = 0)
  ## ```
  ## ```text
  ## [30, 10]
  ## ```
  if not isInteger(indices.dtype):
    fail("an index is a whole number, and this array holds " & name(indices.dtype))
  result = record(cTake, @[a, indices], @[axis], false, rSum, a.dtype,
                  takeShape(a.shape, indices.shape, axis))

proc sort*(a: TapeArray; axis: int; descending: bool): TapeArray {.canFail.} =
  ## Records a sort along an axis.
  ##
  ## ```nim
  ## echo sort(asarray(@[3, 1, 2], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## ```
  if a.shape.len == 0: fail("a sort of an array with no axis")
  if isComplex(a.dtype): fail(refusal("sort", a.dtype))
  discard axisIndex(axis, a.shape.len)
  result = record(cSort, @[a], @[axis], descending, rSum, a.dtype, a.shape)

proc argsort*(a: TapeArray; axis: int; descending: bool): TapeArray {.canFail.} =
  ## Records the positions a sort would take the items from.
  ##
  ## ```nim
  ## echo argsort(asarray(@[3, 1, 2], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [1, 2, 0]
  ## ```
  if a.shape.len == 0: fail("a sort of an array with no axis")
  if isComplex(a.dtype): fail(refusal("argsort", a.dtype))
  discard axisIndex(axis, a.shape.len)
  result = record(cArgsort, @[a], @[axis], descending, rSum, dtInt64, a.shape)

proc search*(a, probes: TapeArray; right: bool): TapeArray {.canFail.} =
  ## Records a search of probes in a sorted array.
  ##
  ## ```nim
  ## echo searchsorted(asarray(@[10, 20, 30], dtInt64, bkTape), asarray(@[25], dtInt64, bkTape))
  ## ```
  ## ```text
  ## [2]
  ## ```
  if a.shape.len != 1: fail("searchsorted in an array with " & $a.shape.len & " axes: it takes one")
  if a.dtype != probes.dtype:
    fail("searchsorted of " & name(a.dtype) & " and " & name(probes.dtype) & " without promotion")
  if isComplex(a.dtype): fail(refusal("searchsorted", a.dtype))
  result = record(cSearch, @[a, probes], @[], right, rSum, dtInt64, probes.shape)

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
  if a.dtype != b.dtype:
    fail("matmul of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  result = record(cMatrixProduct, @[a, b], @[], false, rSum, a.dtype, matmulShape(a.shape, b.shape))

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
  let target = reshapeTarget(size(a.shape), shape)
  result = record(cReshape, @[a], target, mode == copyAlways, rSum, a.dtype, target)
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
  let n = a.shape.len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  var shape = newSeq[int](n)
  var k = 0
  while k < n:
    let axis = axisIndex(axes[k], n)
    if seen[axis]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[axis] = true
    shape[k] = a.shape[axis]
    k = k + 1
  result = record(cPermute, @[a], axes, false, rSum, a.dtype, shape)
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
  let ax = axisIndex(axis, a.shape.len)
  var first = 0
  var count = 0
  sliceRange(a.shape[ax], start, stop, step, first, count)
  var shape = a.shape
  shape[ax] = count
  result = record(cSlice, @[a], @[axis, start, stop, step], false, rSum, a.dtype, shape)
  partOf(result, a)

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
  discard broadcastStrides(a.shape, rowStrides(a.shape), shape, ok)
  if not ok: fail("the shape " & shapeText(a.shape) & " does not broadcast to " & shapeText(shape))
  result = record(cBroadcast, @[a], shape, false, rSum, a.dtype, shape)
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
  if not sameShape(answer.shape, a.shape):
    fail("a mask of shape " & shapeText(mask.shape) & " and values of shape " & shapeText(b.shape) &
         " on an array of shape " & shapeText(a.shape))
  a.steps = answer.steps
  a.marks.writes = a.marks.writes + 1
  a.seen = a.marks.writes
