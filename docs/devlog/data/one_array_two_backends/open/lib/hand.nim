## What the macro writes, written by hand: the baseline of the timing.
import core, toy, tape
export core
proc loadOn[B: Elementwise](a: var B; v: Values) = load(a, v)
proc valuesOn[B: Elementwise](a: B): Values = values(a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B = binary(op, a, b)
type
  Backend* = enum bkToy, bkTape
  Array* = object
    case bk*: Backend
    of bkToy: toy: ToyArray
    of bkTape: tape: TapeArray
proc asarray*(v: Values; b: Backend): Array =
  case b
  of bkToy:
    result = Array(bk: bkToy, toy: default(ToyArray))
    loadOn(result.toy, v)
  of bkTape:
    result = Array(bk: bkTape, tape: default(TapeArray))
    loadOn(result.tape, v)
proc values*(a: Array): Values =
  case a.bk
  of bkToy: result = valuesOn(a.toy)
  of bkTape: result = valuesOn(a.tape)
proc binary*(op: BinaryOp; a, b: Array): Array =
  case a.bk
  of bkToy: result = Array(bk: bkToy, toy: binaryOn(op, a.toy, b.toy))
  of bkTape: result = Array(bk: bkTape, tape: binaryOn(op, a.tape, b.tape))
