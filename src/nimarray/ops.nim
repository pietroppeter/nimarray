## The elementwise operations, as values: what a backend is asked to do, one enum for the
## functions of one array and one for the functions of two. A function of the standard is one
## of these with a name (`src/nimarray/functions.nim`); a backend writes one loop per enum
## instead of one per function.
import dtypes

type
  UnaryOp* = enum
    ## The elementwise functions of one array.
    uNegative, uAbs, uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos, uLogicalNot,
    uRound, uIsnan, uIsfinite, uIsinf, uSignbit, uSign, uTan, uAsin, uAcos, uAtan, uSinh, uCosh,
    uTanh, uAsinh, uAcosh, uAtanh, uExpm1, uLog1p, uLog2, uLog10, uBitwiseInvert,
    uPositive

  BinaryOp* = enum
    ## The elementwise functions of two arrays.
    bAdd, bSubtract, bMultiply, bDivide, bFloorDivide, bRemainder, bEqual, bLess, bLessEqual,
    bLogicalAnd, bLogicalOr, bLogicalXor, bMaximum, bMinimum, bPow, bAtan2, bHypot, bLogaddexp,
    bCopysign, bNextafter, bBitwiseAnd, bBitwiseOr, bBitwiseXor, bBitwiseLeftShift,
    bBitwiseRightShift

  ReduceOp* = enum
    ## The functions that fold an axis into one item: what a backend is asked for a reduction
    ## (`sum`, `prod`, `max`, `min`, `any`, `all`) and for a running total (`cumulative_sum`,
    ## `cumulative_prod`).
    rSum, rProd, rMax, rMin, rAny, rAll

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
  of uRound: result = "round"
  of uIsnan: result = "isnan"
  of uIsfinite: result = "isfinite"
  of uIsinf: result = "isinf"
  of uSignbit: result = "signbit"
  of uSign: result = "sign"
  of uTan: result = "tan"
  of uAsin: result = "asin"
  of uAcos: result = "acos"
  of uAtan: result = "atan"
  of uSinh: result = "sinh"
  of uCosh: result = "cosh"
  of uTanh: result = "tanh"
  of uAsinh: result = "asinh"
  of uAcosh: result = "acosh"
  of uAtanh: result = "atanh"
  of uExpm1: result = "expm1"
  of uLog1p: result = "log1p"
  of uLog2: result = "log2"
  of uLog10: result = "log10"
  of uBitwiseInvert: result = "bitwise_invert"
  of uPositive: result = "positive"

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
  of bLessEqual: result = "less_equal"
  of bLogicalAnd: result = "logical_and"
  of bLogicalOr: result = "logical_or"
  of bLogicalXor: result = "logical_xor"
  of bMaximum: result = "maximum"
  of bMinimum: result = "minimum"
  of bPow: result = "pow"
  of bAtan2: result = "atan2"
  of bHypot: result = "hypot"
  of bLogaddexp: result = "logaddexp"
  of bCopysign: result = "copysign"
  of bNextafter: result = "nextafter"
  of bBitwiseAnd: result = "bitwise_and"
  of bBitwiseOr: result = "bitwise_or"
  of bBitwiseXor: result = "bitwise_xor"
  of bBitwiseLeftShift: result = "bitwise_left_shift"
  of bBitwiseRightShift: result = "bitwise_right_shift"

proc name*(op: ReduceOp): string =
  ## The standard's name of the reduction.
  case op
  of rSum: result = "sum"
  of rProd: result = "prod"
  of rMax: result = "max"
  of rMin: result = "min"
  of rAny: result = "any"
  of rAll: result = "all"

proc isComparison*(op: BinaryOp): bool =
  ## Whether the operation compares: its answer is an array of bools.
  ##
  ## ```nim
  ## echo isComparison(bLess), " ", isComparison(bAdd)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = op == bEqual or op == bLess or op == bLessEqual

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

proc isQuestion*(op: UnaryOp): bool =
  ## Whether the function asks something about each element: its answer is an array of bools.
  ##
  ## ```nim
  ## echo isQuestion(uSignbit), " ", isQuestion(uSign)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = op == uIsnan or op == uIsfinite or op == uIsinf or op == uSignbit

proc isBitwise*(op: BinaryOp): bool =
  ## Whether the operation works on the bits of its numbers: it takes integers, and the three
  ## that are logic (`bitwise_and`, `bitwise_or`, `bitwise_xor`) take bools too.
  ##
  ## ```nim
  ## echo isBitwise(bBitwiseXor), " ", isBitwise(bLogicalXor)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = op == bBitwiseAnd or op == bBitwiseOr or op == bBitwiseXor or
           op == bBitwiseLeftShift or op == bBitwiseRightShift

type Place* = enum
  ## Where the answer of an operation on two arrays goes: into new numbers, over the first
  ## array's, or over the second's (decision 0054).
  onNew, onFirst, onSecond

proc isPlain*(op: BinaryOp; d: DType): bool =
  ## Whether the operation costs less than the memory it reads: a sum, a difference, a product,
  ## a division of floats, the larger or the smaller of two. Those have loops of their own,
  ## which can write over an operand; the others take longer to compute than to store.
  ##
  ## ```nim
  ## echo isPlain(bAdd, dtInt8), " ", isPlain(bDivide, dtFloat64), " ", isPlain(bPow, dtFloat64)
  ## ```
  ## ```text
  ## true true false
  ## ```
  case op
  of bAdd, bSubtract, bMultiply, bMaximum, bMinimum: result = isInteger(d) or isRealFloat(d)
  of bDivide: result = isRealFloat(d)
  else: result = false

proc operandDType*(op: BinaryOp; d: DType): DType =
  ## The dtype two arrays are converted to before `op`, when they promote to `d`: `d` itself,
  ## and `float64` for a division of integers or bools, which NumPy answers with floats.
  ##
  ## ```nim
  ## echo operandDType(bDivide, dtInt8), " ", operandDType(bDivide, dtFloat32), " ", operandDType(bAdd, dtInt8)
  ## ```
  ## ```text
  ## dtFloat64 dtFloat32 dtInt8
  ## ```
  if op == bDivide and (d == dtBool or isInteger(d)): result = dtFloat64
  else: result = d

const negativePower* = "an integer to a negative power is not an integer: write a float, x ^ -1.0"
  ## What a backend says when the power of integers has an exponent below zero (NumPy raises
  ## an error too).

proc supports*(op: UnaryOp; d: DType): bool =
  ## Whether a backend is asked for `op` on the dtype. It is the standard's rule, but for
  ## complex numbers, which are not here yet. For two arrays, the dtype is the one after
  ## promotion (`operandDType`).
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
  of uNegative, uPositive, uAbs: result = isInteger(d) or isRealFloat(d)
  of uSqrt, uExp, uLog, uSin, uCos, uTan, uAsin, uAcos, uAtan, uSinh, uCosh, uTanh, uAsinh,
     uAcosh, uAtanh, uExpm1, uLog1p, uLog2, uLog10, uSignbit: result = isRealFloat(d)
  of uFloor, uCeil, uTrunc, uSign: result = isInteger(d) or isRealFloat(d)
  of uBitwiseInvert: result = d == dtBool or isInteger(d)
  of uLogicalNot: result = d == dtBool
  of uRound: result = isInteger(d) or isRealFloat(d)
  of uIsnan, uIsfinite, uIsinf: result = d == dtBool or isInteger(d) or isRealFloat(d)

proc supports*(op: BinaryOp; d: DType): bool =
  ## Whether a backend is asked for `op` on two arrays of the dtype (after promotion).
  case op
  of bAdd, bSubtract, bMultiply, bFloorDivide, bRemainder, bPow: result = isInteger(d) or isRealFloat(d)
  of bEqual, bLess, bLessEqual: result = d == dtBool or isInteger(d) or isRealFloat(d)
  of bDivide, bAtan2, bHypot, bLogaddexp, bCopysign, bNextafter: result = isRealFloat(d)
  of bBitwiseAnd, bBitwiseOr, bBitwiseXor: result = d == dtBool or isInteger(d)
  of bBitwiseLeftShift, bBitwiseRightShift: result = isInteger(d)
  of bLogicalAnd, bLogicalOr, bLogicalXor: result = d == dtBool
  of bMaximum, bMinimum: result = d == dtBool or isInteger(d) or isRealFloat(d)

proc supports*(op: ReduceOp; d: DType): bool =
  ## Whether nimarray has the reduction for the dtype today: every dtype but the complex ones.
  result = kind(d) != dkComplex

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

proc resultDType*(op: UnaryOp; d: DType): DType =
  ## The dtype of the answer of a function of one array of dtype `d`: a bool for a question
  ## (`isnan`, `signbit`: see `isQuestion`), `d` for the others.
  ##
  ## ```nim
  ## echo resultDType(uIsnan, dtFloat32), " ", resultDType(uSqrt, dtFloat32)
  ## ```
  ## ```text
  ## dtBool dtFloat32
  ## ```
  if isQuestion(op): result = dtBool
  else: result = d

proc resultDType*(op: ReduceOp; d: DType): DType =
  ## The dtype of a reduction of an array of dtype `d`. A sum or a product of small integers
  ## is an `int64` (of unsigned ones a `uint64`), as in NumPy, so that it does not wrap around
  ## at once; `max` and `min` keep the dtype; `any` and `all` answer with bools.
  ##
  ## ```nim
  ## echo resultDType(rSum, dtInt8), " ", resultDType(rSum, dtFloat32), " ", resultDType(rMax, dtInt8)
  ## ```
  ## ```text
  ## dtInt64 dtFloat32 dtInt8
  ## ```
  case op
  of rSum, rProd:
    case kind(d)
    of dkBool, dkSigned: result = dtInt64
    of dkUnsigned: result = dtUint64
    of dkFloat, dkComplex: result = d
  of rMax, rMin: result = d
  of rAny, rAll: result = dtBool
