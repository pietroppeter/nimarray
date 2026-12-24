## The prototype's backend.nim: the macro writes the enum, Array and every case.
import core, toy, tape, declare
when defined(nimarrayBackends):
  import nimarray_backends   # the user's module: it imports and exports their backends
export core


proc loadOn[B: Elementwise](a: var B; v: Values) = load(a, v)
proc valuesOn[B: Elementwise](a: B): Values = values(a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B = binary(op, a, b)

declareBackends()
