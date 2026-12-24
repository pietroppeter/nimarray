## The tape backend: the smallest backend that does not compute when asked. An operation is
## written on a tape, with the dtype and the shape of its answer, and the tape is run only when
## the numbers are read. It is how a backend that compiles or sends work elsewhere looks from
## the library (a tracer, a GPU), and it is here so that the library always has two backends
## that differ: it is `Stored` and `Elementwise`, and neither `Indexed` nor `Viewed`. Internal: a program reaches
## it through `Array`, with `bkTape`, and the examples here do the same.
import ../dtypes, ../values, ../ops, ../kernels, ../shapes
import ../compat/failing
include ../compat/canfail

type
  StepKind = enum skLeaf, skUnary, skBinary, skCast

  Step = object
    kind: StepKind
    leaf: Values        # skLeaf: the numbers
    unaryOp: UnaryOp    # skUnary
    binaryOp: BinaryOp  # skBinary
    to: DType           # skCast
    left, right: int    # the steps this one reads, by position on the tape

  TapeArray* = object
    ## The tape backend's array: the tape that computes it (its last step is the array), and
    ## what is known of the answer without running it.
    steps: seq[Step]
    dtype: DType
    shape: seq[int]

proc leafStep(v: Values): Step =
  result = Step(kind: skLeaf, leaf: v, unaryOp: uNegative, binaryOp: bAdd, to: v.dtype,
                left: -1, right: -1)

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
  var done: seq[Values] = @[]
  for s in a.steps:
    case s.kind
    of skLeaf:
      if s.leaf.dtype == dtFloat32: done.add roundSingles(s.leaf)
      else: done.add s.leaf
    of skUnary: done.add unaryValues(s.unaryOp, done[s.left])
    of skBinary: done.add binaryValues(s.binaryOp, done[s.left], done[s.right])
    of skCast: done.add castValues(done[s.left], s.to)
  if done.len == 0: fail("an empty tape")
  result = done[done.len - 1]

proc unary*(op: UnaryOp; a: TapeArray): TapeArray {.canFail.} =
  ## Records `op` on the tape. What the operation would refuse is refused now.
  ##
  ## ```nim
  ## echo unary(uNegative, asarray(@[1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [-1.0, -2.0]
  ## ```
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skUnary
  s.unaryOp = op
  s.left = a.steps.len - 1
  result.steps.add s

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
  # what the kernels would refuse when the tape runs is refused when it is recorded
  if a.dtype != b.dtype:
    fail(name(op) & " of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
  let shape = broadcastShapes(a.shape, b.shape)
  result = a
  # the second tape is copied after the first, and its positions move by the first's length
  let offset = a.steps.len
  for s0 in b.steps:
    var s = s0
    if s.left >= 0: s.left = s.left + offset
    if s.right >= 0: s.right = s.right + offset
    result.steps.add s
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skBinary
  s.binaryOp = op
  s.left = offset - 1
  s.right = result.steps.len - 1
  result.steps.add s
  result.dtype = resultDType(op, a.dtype)
  result.shape = shape

proc copy*(a: TapeArray): TapeArray =
  ## The array itself: a tape is never written to, so a copy has nothing to protect.
  ##
  ## ```nim
  ## echo copy(asarray(@[1.0, 2.0], dtFloat64, bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## ```
  result = a

proc astype*(a: TapeArray; to: DType; copy: bool): TapeArray {.canFail.} =
  ## Records a conversion to another dtype.
  ##
  ## ```nim
  ## echo dtype(astype(asarray(@[1, 2], dtInt8, bkTape), dtFloat32))
  ## ```
  ## ```text
  ## dtFloat32
  ## ```
  if a.dtype == to: return a
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skCast
  s.to = to
  s.left = a.steps.len - 1
  result.steps.add s
  result.dtype = to
