## The operations of the explorer: each is a button on the page, written as its NumPy text.
## `numpy_cases.py` knows the same list and asks NumPy what every chain of them gives.
import toy

type
  OpKind* = enum
    opReshape, opTranspose, opStep, opReverse, opTail, opCopy
  Op* = object
    kind*: OpKind
    shape*: seq[int]   ## for a reshape
    axis*: int         ## for a slice

proc join(s: seq[int]; sep: string): string =
  for i, d in s:
    if i > 0: result.add sep
    result.add $d

proc label*(op: Op): string =
  ## The operation as a Python programmer writes it after the name of an array.
  let before = if op.axis == 1: ":, " else: ""
  case op.kind
  of opReshape: ".reshape(" & join(op.shape, ", ") & ")"
  of opTranspose: ".T"
  of opStep: "[" & before & "::2]"
  of opReverse: "[" & before & "::-1]"
  of opTail: "[" & before & "1:]"
  of opCopy: ".copy()"

proc code*(op: Op): string =
  ## The operation as numpy_cases.py names it.
  case op.kind
  of opReshape: "reshape " & join(op.shape, " ")
  of opTranspose: "T"
  of opStep: "step" & $op.axis
  of opReverse: "rev" & $op.axis
  of opTail: "tail" & $op.axis
  of opCopy: "copy"

proc shapesOf*(size: int): seq[seq[int]] =
  ## The shapes a reshape is offered: a row, every table without an axis of length 1, and one
  ## block of three axes when there are twelve items.
  result.add @[size]
  for rows in 2 ..< size:
    if size mod rows == 0: result.add @[rows, size div rows]
  if size == 12: result.add @[2, 2, 3]

proc available*(a: Toy): seq[Op] =
  ## What can be done to `a` and leaves at least one item.
  for shape in shapesOf(a.size):
    if shape != a.shape: result.add Op(kind: opReshape, shape: shape)
  if a.shape.len > 1: result.add Op(kind: opTranspose)
  for axis in 0 ..< min(a.shape.len, 2):
    if a.shape[axis] > 1:
      result.add Op(kind: opStep, axis: axis)
      result.add Op(kind: opReverse, axis: axis)
      result.add Op(kind: opTail, axis: axis)
  result.add Op(kind: opCopy)

proc apply*(a: Toy; op: Op): Toy =
  case op.kind
  of opReshape: a.reshape(op.shape)
  of opTranspose: a.transpose
  of opStep: a.slice(op.axis, none, none, 2)
  of opReverse: a.slice(op.axis, none, none, -1)
  of opTail: a.slice(op.axis, 1)
  of opCopy: a.copy
