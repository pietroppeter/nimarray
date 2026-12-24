## The prototype's first backend.
import core
type ToyArray* = object
  data: Values
proc load*(a: var ToyArray; v: Values) = a.data = v
proc values*(a: ToyArray): Values = a.data
proc binary*(op: BinaryOp; a, b: ToyArray): ToyArray = ToyArray(data: compute(op, a.data, b.data))
