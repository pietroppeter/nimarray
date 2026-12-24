## The elementwise operations, as values: what a backend is asked to do, one enum for the
## functions of one array and one for the functions of two. A function of the standard is one
## of these with a name (`src/nimarray/functions.nim`); a backend writes one loop per enum
## instead of one per function.
import dtypes

type
  UnaryOp* = enum
    ## The elementwise functions of one array.
    uNegative, uAbs, uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos, uLogicalNot

  BinaryOp* = enum
    ## The elementwise functions of two arrays.
    bAdd, bSubtract, bMultiply, bDivide, bFloorDivide, bRemainder, bEqual, bLess,
    bLogicalAnd, bLogicalOr, bLogicalXor

proc name*(op: UnaryOp): string =
  ## The standard's name of the function an operation is.
  ##
  ## ```nim
  ## echo name(uLogicalNot), " ", name(bFloorDivide)
  ## ```
  ## ```text
  ## logical_not floor_divide
  ## ```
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

proc isComparison*(op: BinaryOp): bool =
  ## Whether the operation compares: its answer is an array of bools.
  ##
  ## ```nim
  ## echo isComparison(bLess), " ", isComparison(bAdd)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = op == bEqual or op == bLess

proc isLogical*(op: BinaryOp): bool =
  ## Whether the operation is one of logic: it takes bools.
  ##
  ## ```nim
  ## echo isLogical(bLogicalXor), " ", isLogical(bEqual)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = op == bLogicalAnd or op == bLogicalOr or op == bLogicalXor

proc supports*(op: UnaryOp; d: DType): bool =
  ## Whether nimarray has `op` for the dtype today. It grows towards the standard's rule; what
  ## is false here and true in the standard is not written yet (complex numbers, the rounding
  ## functions on integers). For two arrays, the dtype is the one after promotion.
  ##
  ## ```nim
  ## echo supports(uSqrt, dtFloat32), " ", supports(uSqrt, dtInt32)
  ## echo supports(bFloorDivide, dtInt8), " ", supports(bLogicalAnd, dtInt8)
  ## ```
  ## ```text
  ## true false
  ## true false
  ## ```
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
  ##
  ## ```nim
  ## echo resultDType(bAdd, dtInt8), " ", resultDType(bLess, dtInt8)
  ## ```
  ## ```text
  ## dtInt8 dtBool
  ## ```
  if isComparison(op): result = dtBool
  else: result = d
