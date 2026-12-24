## The elementwise operations, as values: what a backend is asked to do, one enum for the
## functions of one array and one for the functions of two. A function of the standard is one
## of these with a name (`src/nimarray/functions.nim`); a backend writes one loop per enum
## instead of one per function.
import dtypes

type
  UnaryOp* = enum
    uNegative, uAbs, uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos, uLogicalNot

  BinaryOp* = enum
    bAdd, bSubtract, bMultiply, bDivide, bFloorDivide, bRemainder, bEqual, bLess,
    bLogicalAnd, bLogicalOr, bLogicalXor

proc name*(op: UnaryOp): string =
  ## The standard's name of the function.
  case op
  of uNegative: result = "negative"
  of uAbs: result = "abs"
  of uSqrt: result = "sqrt"
  of uFloor: result = "floor"
  of uCeil: result = "ceil"
  of uTrunc: result = "trunc"
  of uExp: result = "exp"
  of uLog: result = "log"
  of uSin: result = "sin"
  of uCos: result = "cos"
  of uLogicalNot: result = "logical_not"

proc name*(op: BinaryOp): string =
  ## The standard's name of the function.
  case op
  of bAdd: result = "add"
  of bSubtract: result = "subtract"
  of bMultiply: result = "multiply"
  of bDivide: result = "divide"
  of bFloorDivide: result = "floor_divide"
  of bRemainder: result = "remainder"
  of bEqual: result = "equal"
  of bLess: result = "less"
  of bLogicalAnd: result = "logical_and"
  of bLogicalOr: result = "logical_or"
  of bLogicalXor: result = "logical_xor"

proc isComparison*(op: BinaryOp): bool = op == bEqual or op == bLess
proc isLogical*(op: BinaryOp): bool = op == bLogicalAnd or op == bLogicalOr or op == bLogicalXor

proc supports*(op: UnaryOp; d: DType): bool =
  ## Whether nimarray has `op` for the dtype today. It grows towards the standard's rule; what
  ## is false here and true in the standard is not written yet (complex numbers, the rounding
  ## functions on integers).
  case op
  of uNegative, uAbs: result = isInteger(d) or isRealFloat(d)
  of uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos: result = isRealFloat(d)
  of uLogicalNot: result = d == dtBool

proc supports*(op: BinaryOp; d: DType): bool =
  ## Whether nimarray has `op` for two arrays of the dtype today (after promotion).
  case op
  of bAdd, bSubtract, bMultiply, bEqual, bLess: result = isInteger(d) or isRealFloat(d)
  of bDivide: result = isRealFloat(d)
  of bFloorDivide, bRemainder: result = isInteger(d)
  of bLogicalAnd, bLogicalOr, bLogicalXor: result = d == dtBool

proc resultDType*(op: BinaryOp; d: DType): DType =
  ## The dtype of the answer for two arrays of dtype `d`: a bool for a comparison.
  if isComparison(op): result = dtBool
  else: result = d
