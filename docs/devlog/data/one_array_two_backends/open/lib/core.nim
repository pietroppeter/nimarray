## The prototype's core: values, two operations, one concept.
type
  BinaryOp* = enum bAdd, bMultiply
  Values* = object
    f*: seq[float]
  Elementwise* = concept
    proc load(a: var Self; v: Values)
    proc values(a: Self): Values
    proc binary(op: BinaryOp; a, b: Self): Self

proc compute*(op: BinaryOp; a, b: Values): Values =
  result = Values(f: newSeqOfCap[float](a.f.len))
  var k = 0
  case op
  of bAdd:
    while k < a.f.len:
      result.f.add a.f[k] + b.f[k]
      k = k + 1
  of bMultiply:
    while k < a.f.len:
      result.f.add a.f[k] * b.f[k]
      k = k + 1
