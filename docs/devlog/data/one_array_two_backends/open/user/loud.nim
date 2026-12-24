## A backend that lives outside the library: it counts what it was asked.
import core
type LoudArray* = object
  data: Values
  asked*: int
proc load*(a: var LoudArray; v: Values) = a.data = v
proc values*(a: LoudArray): Values = Values(f: a.data.f & @[float(a.asked)])
proc binary*(op: BinaryOp; a, b: LoudArray): LoudArray =
  LoudArray(data: compute(op, a.data, b.data), asked: a.asked + b.asked + 1)
