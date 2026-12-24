## The tape backend: the smallest backend that does not compute when asked. An operation is
## written on a tape, with the dtype and the shape of its answer, and the tape is run only when
## the numbers are read. It is how a backend that compiles or sends work elsewhere looks from
## the library (a tracer, a GPU), and it is here so that the library always has two backends
## that differ: it is `Stored` and `Elementwise`, and not `Indexed`.
import ../dtypes, ../values, ../ops, ../kernels
import ../compat/failing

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
    ## The tape that computes the array (its last step is the array), and what is known of
    ## the answer without running it.
    steps: seq[Step]
    dtype: DType
    shape: seq[int]

proc leafStep(v: Values): Step =
  result = Step(kind: skLeaf, leaf: v, unaryOp: uNegative, binaryOp: bAdd, to: v.dtype,
                left: -1, right: -1)

proc dtype*(a: TapeArray): DType = a.dtype
proc shape*(a: TapeArray): seq[int] = a.shape

proc load*(a: var TapeArray; v: Values) =
  a.steps = @[leafStep(v)]
  a.dtype = v.dtype
  a.shape = v.shape

proc steps*(a: TapeArray): int = a.steps.len
  ## How many steps the tape has: what was recorded, not what was computed.

proc values*(a: TapeArray): Values =
  ## Runs the tape.
  var done: seq[Values] = @[]
  for s in a.steps:
    case s.kind
    of skLeaf:
      if s.leaf.dtype == dtFloat32: done.add castValues(castValues(s.leaf, dtFloat64), dtFloat32)
      else: done.add s.leaf
    of skUnary: done.add unaryValues(s.unaryOp, done[s.left])
    of skBinary: done.add binaryValues(s.binaryOp, done[s.left], done[s.right])
    of skCast: done.add castValues(done[s.left], s.to)
  if done.len == 0: fail("an empty tape")
  result = done[done.len - 1]

proc unary*(op: UnaryOp; a: TapeArray): TapeArray =
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skUnary
  s.unaryOp = op
  s.left = a.steps.len - 1
  result.steps.add s

proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray =
  # what the kernels would refuse when the tape runs is refused when it is recorded
  if a.dtype != b.dtype:
    fail(name(op) & " of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  if not sameShape(a.shape, b.shape):
    fail(name(op) & " of shapes " & shapeText(a.shape) & " and " & shapeText(b.shape) &
         ": broadcasting is not here yet")
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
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

proc astype*(a: TapeArray; to: DType): TapeArray =
  if a.dtype == to: return a
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skCast
  s.to = to
  s.left = a.steps.len - 1
  result.steps.add s
  result.dtype = to
