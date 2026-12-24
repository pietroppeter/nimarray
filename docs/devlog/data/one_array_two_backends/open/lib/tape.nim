## The prototype's second backend (a copy of its toy: only its name differs).
import core
type TapeArray* = object
  data: Values
proc load*(a: var TapeArray; v: Values) = a.data = v
proc values*(a: TapeArray): Values = a.data
proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray = TapeArray(data: compute(op, a.data, b.data))
