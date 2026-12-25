## The operators: what makes a formula read as it does on paper. Each is a function of the
## standard under another name (`a + b` is `add(a, b)`), so everything said there holds here:
## the dtypes promote, the shapes broadcast, nothing changes its arguments. Three things are
## the operators' own.
##
## - **A number on either side.** `a + 1`, `2.0 * a`, `a < 0.5`. The number takes the array's
##   dtype, as a Python number does in NumPy: an `int8` array plus 1 is an `int8` array, and
##   plus 300 fails, because 300 is not an `int8`. A float beside an array of integers or
##   bools makes `float64`; an integer beside bools makes `int64`.
## - **The in-place ones change their left side**, and their name says so (decision 0014):
##   `a += b` writes into `a`'s numbers, so every array that shares them sees it. They are in
##   `compat/inplace.nim`, since they look at how their left side is written; what they do is
##   `inPlace` and `updatePart`, here.
## - **`==` answers with an array of bools**, one per pair, as in NumPy. An `if` needs one
##   answer: `toBool(all(a == b))`.
##
## The spellings: `//` and `%` are Python's floor division and remainder; `!=`, `>` and `>=`
## come with `==`, `<` and `<=`, as for every type in Nim; `not`, `and`, `or`, `xor`, `shl` and
## `shr` are Nim's words, for the logic of bools and for the bits of integers; a power is `^`
## (decision 0046). `∙` is the matrix product (decision 0029), as strong as `*`; `matmul` is
## its ASCII spelling.
import dtypes, values, scalars, complexnumbers, ops, shapes, concepts, backend, functions, brackets
import compat/[failing, owners]
include compat/canfail

# ---- A number beside an array

proc holds(d: DType; v: int): bool =
  ## Whether the dtype can hold the whole number.
  let wide = int64(v)
  case kind(d)
  of dkSigned:
    if bits(d) == 64: result = true
    else:
      let half = 1'i64 shl (bits(d) - 1)
      result = wide >= -half and wide < half
  of dkUnsigned:
    if wide < 0'i64: result = false
    elif bits(d) >= 63: result = true
    else: result = wide < (1'i64 shl bits(d))
  of dkBool, dkFloat, dkComplex: result = true

proc holdsFloats(x: Array): bool = isRealFloat(dtype(x)) or isComplex(dtype(x))
  ## Whether a float beside the array takes the array's dtype.

proc beside(x: Array; v: float): Array {.canFail.} =
  ## The number as an array with no axes, of the dtype it takes beside `x`: `x`'s own when
  ## `x` holds floats, `float64` otherwise.
  if holdsFloats(x): result = filled(dtype(x), @[], scalar(v), backend(x))
  else: result = filled(dtFloat64, @[], scalar(v), backend(x))

proc beside(x: Array; v: int; comparing: bool = false): Array {.canFail.} =
  ## The whole number as an array with no axes: of `x`'s dtype, or `int64` beside bools. It
  ## fails when the dtype cannot hold it; a comparison then compares as `int64` instead, as
  ## NumPy does (`a < 300` is true for every `uint8`).
  let d = dtype(x)
  if d == dtBool or (comparing and not holds(d, v)): result = filled(dtInt64, @[], scalar(v), backend(x))
  else: result = filled(d, @[], fit(scalar(v), d), backend(x))

proc beside(x: Array; v: Complex[float]): Array {.canFail.} =
  ## A complex number, as an array with no axes that goes beside `x`: of `x`'s dtype when `x` is
  ## complex; `complex64` beside `float32`, `complex128` beside every other dtype.
  let d = (if isComplex(dtype(x)): dtype(x) else: complexDType(dtype(x)))
  result = filled(d, @[], scalar(v), backend(x))

# ---- Arithmetic
#
# `b * c` in `a + b * c` is an array nobody will look at again, so the sum is written over it
# (decisions 0054 and 0058). Two questions are asked. Can the program still name the operand?
# That is seen in how it is written, and the two compilers are asked in two ways
# (`compat/owners.nim`). Does anybody else hold it, or its numbers? That is counted, when the
# program runs.

when handedOver:
  type Operand* = sink Array
    ## An operand of `+ - * /`.
else:
  type Operand* = Array
    ## An operand of `+ - * /`: an array. (On Nimony, one that is not used again is handed over.)

proc beside(op: BinaryOp; x: Array; v: float): Array {.canFail.} = beside(x, v)
proc beside(op: BinaryOp; x: Array; v: int): Array {.canFail.} =
  ## The number that goes beside `x` in `op`. An array of integers is divided as floats, so
  ## there the number need not fit its dtype.
  if op == bDivide and not holdsFloats(x): result = beside(x, float(v))
  else: result = beside(x, v)

proc reusing(op: BinaryOp; x1, x2: Array; first, second: bool): Array {.canFail.} =
  ## `apply(op, x1, x2)`, over an operand when that cannot be seen. `first` and `second` say
  ## which of the two the program can no longer name.
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2 and operandDType(op, d1) == d1: result = binaryOver(op, x1, x2, first, second)
  else:
    # what a conversion makes has no name either
    let t = operandDType(op, resultType(d1, d2))
    result = binaryOver(op, astype(x1, t, copy = false), astype(x2, t, copy = false),
                        first or d1 != t, second or d2 != t)

proc `+`*(x1, x2: Operand): Array {.canFail.} =
  ## `add`, as an operator: `a + b`, `a + 1`, `0.5 + a`. A number takes the array's dtype.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3], dtInt8)
  ## echo a + a, " ", a + 1, " ", dtype(a + 1)
  ## echo 0.5 + a, " ", dtype(0.5 + a)
  ## echo fails(a + 300)
  ## ```
  ## ```text
  ## [2, 4, 6] [2, 3, 4] dtInt8
  ## [1.5, 2.5, 3.5] dtFloat64
  ## true
  ## ```
  result = reusing(bAdd, x1, x2, handedOver, handedOver)

proc `+`*(x1: Operand; x2: float): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bAdd, x1, n, handedOver, true)

proc `+`*(x1: Operand; x2: int): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bAdd, x1, n, handedOver, true)

proc `+`*(x1: float; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bAdd, n, x2, true, handedOver)

proc `+`*(x1: int; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bAdd, n, x2, true, handedOver)

proc `+`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = add(x1, beside(x1, x2))

proc `+`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)

proc `-`*(x1, x2: Operand): Array {.canFail.} =
  ## `subtract`, as an operator; with one array, `negative`.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a - a, " ", 1 - a, " ", -a
  ## ```
  ## ```text
  ## [0.0, 0.0] [0.0, -1.0] [-1.0, -2.0]
  ## ```
  result = reusing(bSubtract, x1, x2, handedOver, handedOver)

proc `-`*(x1: Operand; x2: float): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bSubtract, x1, n, handedOver, true)

proc `-`*(x1: Operand; x2: int): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bSubtract, x1, n, handedOver, true)

proc `-`*(x1: float; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bSubtract, n, x2, true, handedOver)

proc `-`*(x1: int; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bSubtract, n, x2, true, handedOver)

proc `-`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = subtract(x1, beside(x1, x2))

proc `-`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)

proc `-`*(x: Array): Array {.canFail.} =
  result = negative(x)

proc `*`*(x1, x2: Operand): Array {.canFail.} =
  ## `multiply`, as an operator: element by element. The matrix product is `∙`.
  ##
  ## ```nim
  ## let a = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
  ## echo a * a, " ", 2 * a
  ## ```
  ## ```text
  ## [[1.0, 4.0], [9.0, 16.0]] [[2.0, 4.0], [6.0, 8.0]]
  ## ```
  result = reusing(bMultiply, x1, x2, handedOver, handedOver)

proc `*`*(x1: Operand; x2: float): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bMultiply, x1, n, handedOver, true)

proc `*`*(x1: Operand; x2: int): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bMultiply, x1, n, handedOver, true)

proc `*`*(x1: float; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bMultiply, n, x2, true, handedOver)

proc `*`*(x1: int; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bMultiply, n, x2, true, handedOver)

proc `*`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = multiply(x1, beside(x1, x2))

proc `*`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)

proc `/`*(x1, x2: Operand): Array {.canFail.} =
  ## `divide`, as an operator. Integers divided by integers give floats (`float64`).
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a / (a + a), " ", a / 4, " ", 1 / a
  ## echo asarray(@[1, 2]) / 2
  ## ```
  ## ```text
  ## [0.5, 0.5] [0.25, 0.5] [1.0, 0.5]
  ## [0.5, 1.0]
  ## ```
  result = reusing(bDivide, x1, x2, handedOver, handedOver)

proc `/`*(x1: Operand; x2: float): Array {.canFail.} =
  let n = beside(x1, x2)
  result = reusing(bDivide, x1, n, handedOver, true)

proc `/`*(x1: Operand; x2: int): Array {.canFail.} =
  let n = beside(bDivide, x1, x2)
  result = reusing(bDivide, x1, n, handedOver, true)

proc `/`*(x1: float; x2: Operand): Array {.canFail.} =
  let n = beside(x2, x1)
  result = reusing(bDivide, n, x2, true, handedOver)

proc `/`*(x1: int; x2: Operand): Array {.canFail.} =
  let n = beside(bDivide, x2, x1)
  result = reusing(bDivide, n, x2, true, handedOver)

when ownersAreCounted and not handedOver:
  # Nim 2 on C. The same four operators once more, for an operand that is written as a call:
  # `Given{call}` matches `b * c` and `sqrt(b)`, and not `b`, `box.b`, `bs[0]`, or a procedure
  # that answers `lent Array`. So the operand has no name, and only then may it be written over.
  # The last parameter is never given: it makes these procedures of another type, so that `+` as
  # a value (`let plus: proc (x, y: Array): Array = `+``) is still the one above.
  # The operand is given (`sink`), so that in a chain only its answer holds the numbers when the next
  # operator asks. `sink` is safe on an operand that has no name.
  type Given = sink Array
  template overACall(symbol, op: untyped) =
    proc symbol*(x1: Given{call}; x2: Given{call}; unnamed: bool = true): Array = reusing(op, x1, x2, true, true)
    proc symbol*(x1: Given{call}; x2: Array; unnamed: bool = true): Array = reusing(op, x1, x2, true, false)
    proc symbol*(x1: Array; x2: Given{call}; unnamed: bool = true): Array = reusing(op, x1, x2, false, true)
    proc symbol*(x1: Given{call}; x2: float; unnamed: bool = true): Array = reusing(op, x1, beside(op, x1, x2), true, true)
    proc symbol*(x1: Given{call}; x2: int; unnamed: bool = true): Array = reusing(op, x1, beside(op, x1, x2), true, true)
    proc symbol*(x1: float; x2: Given{call}; unnamed: bool = true): Array = reusing(op, beside(op, x2, x1), x2, true, true)
    proc symbol*(x1: int; x2: Given{call}; unnamed: bool = true): Array = reusing(op, beside(op, x2, x1), x2, true, true)

  overACall(`+`, bAdd)
  overACall(`-`, bSubtract)
  overACall(`*`, bMultiply)
  overACall(`/`, bDivide)

proc `/`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = divide(x1, beside(x1, x2))

proc `/`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = divide(beside(x2, x1), x2)

proc `//`*(x1, x2: Array): Array {.canFail.} =
  ## `floorDivide`, as an operator, spelled as in Python: the quotient rounded down. It is not
  ## Nim's `div`, which rounds towards zero: `-7 div 2` is -3, and `-7 // 2` here is -4.
  ##
  ## ```nim
  ## echo asarray(@[7, -7]) // 2, " ", 7 // asarray(@[2, -2])
  ## ```
  ## ```text
  ## [3, -4] [3, -4]
  ## ```
  result = floorDivide(x1, x2)

proc `//`*(x1: Array; x2: float): Array {.canFail.} =
  result = floorDivide(x1, beside(x1, x2))

proc `//`*(x1: Array; x2: int): Array {.canFail.} =
  result = floorDivide(x1, beside(x1, x2))

proc `//`*(x1: float; x2: Array): Array {.canFail.} =
  result = floorDivide(beside(x2, x1), x2)

proc `//`*(x1: int; x2: Array): Array {.canFail.} =
  result = floorDivide(beside(x2, x1), x2)

proc `%`*(x1, x2: Array): Array {.canFail.} =
  ## `remainder`, as an operator, spelled as in Python: it has the sign of the divisor. It is
  ## not Nim's `mod`, which has the sign of the dividend: `-7 mod 3` is -1, and `-7 % 3` here is 2.
  ##
  ## ```nim
  ## echo asarray(@[7, -7]) % 3, " ", 7 % asarray(@[3, -3])
  ## ```
  ## ```text
  ## [1, 2] [1, -2]
  ## ```
  result = remainder(x1, x2)

proc `%`*(x1: Array; x2: float): Array {.canFail.} =
  result = remainder(x1, beside(x1, x2))

proc `%`*(x1: Array; x2: int): Array {.canFail.} =
  result = remainder(x1, beside(x1, x2))

proc `%`*(x1: float; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)

proc `%`*(x1: int; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)

proc `+`*(x: Array): Array {.canFail.} =
  result = positive(x)

proc powerOf(x: Array; n: float): Array {.canFail.} =
  ## An array of floats to the power of one number. Three exponents are not computed as powers,
  ## as in NumPy: 2 is a product, 0.5 a square root, -1 a division. They are exact and faster.
  if n == 2.0: result = square(x)
  elif n == 0.5: result = sqrt(x)
  elif n == -1.0: result = reciprocal(x)
  else: result = pow(x, beside(x, n))

proc `^`*(x1, x2: Array): Array {.canFail.} =
  ## `pow`, as an operator: `x ^ 2`, where Python writes `x ** 2`. It is the strongest of the
  ## operators between two values, and a chain is read from the right, both as in Python:
  ## `2 * x ^ 2` squares first. **A minus in front is not as in Python**: Nim gives `-x ^ 2` to
  ## the minus first, so it is `(-x) ^ 2`, as for Nim's own numbers. Write `-(x ^ 2)`, or
  ## `0.5 * -(x ^ 2)`. (Python's `**` would be a weaker operator in Nim, as strong as `*`: it
  ## is not defined.)
  ##
  ## With a number, 2 is computed as a product, 0.5 as a square root and -1 as a division, as
  ## in NumPy. An integer to a negative power fails: write `x ^ -1.0`.
  ##
  ## ```nim
  ## let x = asarray(@[1.0, 2.0, 3.0])
  ## echo x ^ 2, " ", 2 * x ^ 2, " ", 2 ^ x
  ## echo -x ^ 2, " ", -(x ^ 2)
  ## echo asarray(@[1, 2, 3]) ^ 2, " ", asarray(@[1, 2, 4]) ^ -1.0
  ## ```
  ## ```text
  ## [1.0, 4.0, 9.0] [2.0, 8.0, 18.0] [2.0, 4.0, 8.0]
  ## [1.0, 4.0, 9.0] [-1.0, -4.0, -9.0]
  ## [1, 4, 9] [1.0, 0.5, 0.25]
  ## ```
  result = pow(x1, x2)

proc `^`*(x1: Array; x2: float): Array {.canFail.} =
  if holdsFloats(x1): result = powerOf(x1, x2)
  else: result = powerOf(astype(x1, dtFloat64), x2)

proc `^`*(x1: Array; x2: int): Array {.canFail.} =
  if holdsFloats(x1): result = powerOf(x1, float(x2))
  elif x2 < 0: fail(negativePower)
  else: result = pow(x1, beside(x1, x2))

proc `^`*(x1: float; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)

proc `^`*(x1: int; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)

proc `^`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = pow(x1, beside(x1, x2))

proc `^`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = pow(beside(x2, x1), x2)

# ---- Comparisons, logic and bits

proc `==`*(x1, x2: Array): Array {.canFail.} =
  ## `equal`, as an operator: an array of bools, one per pair, and not one bool. `a != b` comes
  ## with it (Nim reads it as `not (a == b)`). To ask whether two arrays are the same array, use
  ## `sharesMemory`; whether every pair is equal, `toBool(all(a == b))`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a == asarray(@[1, 0, 3]), " ", a == 2, " ", a != 2
  ## echo toBool(all(a == a))
  ## ```
  ## ```text
  ## [true, false, true] [false, true, false] [true, false, true]
  ## true
  ## ```
  result = equal(x1, x2)

proc `==`*(x1: Array; x2: float): Array {.canFail.} =
  result = equal(x1, beside(x1, x2))

proc `==`*(x1: Array; x2: int): Array {.canFail.} =
  result = equal(x1, beside(x1, x2, comparing = true))

proc `==`*(x1: float; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1), x2)

proc `==`*(x1: int; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1, comparing = true), x2)

proc `==`*(x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = equal(x1, beside(x1, x2))

proc `==`*(x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = equal(beside(x2, x1), x2)

proc `<`*(x1, x2: Array): Array {.canFail.} =
  ## `less`, as an operator. `a > b` comes with it: Nim reads it as `b < a`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a < 2, " ", a > 2, " ", 2.5 < a, " ", a < asarray(@[3, 2, 1])
  ## ```
  ## ```text
  ## [true, false, false] [false, false, true] [false, false, true] [true, false, false]
  ## ```
  result = less(x1, x2)

proc `<`*(x1: Array; x2: float): Array {.canFail.} =
  result = less(x1, beside(x1, x2))

proc `<`*(x1: Array; x2: int): Array {.canFail.} =
  result = less(x1, beside(x1, x2, comparing = true))

proc `<`*(x1: float; x2: Array): Array {.canFail.} =
  result = less(beside(x2, x1), x2)

proc `<`*(x1: int; x2: Array): Array {.canFail.} =
  result = less(beside(x2, x1, comparing = true), x2)

proc `<=`*(x1, x2: Array): Array {.canFail.} =
  ## `lessEqual`, as an operator. `a >= b` comes with it: Nim reads it as `b <= a`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a <= 2, " ", a >= 2
  ## ```
  ## ```text
  ## [true, true, false] [false, true, true]
  ## ```
  result = lessEqual(x1, x2)

proc `<=`*(x1: Array; x2: float): Array {.canFail.} =
  result = lessEqual(x1, beside(x1, x2))

proc `<=`*(x1: Array; x2: int): Array {.canFail.} =
  result = lessEqual(x1, beside(x1, x2, comparing = true))

proc `<=`*(x1: float; x2: Array): Array {.canFail.} =
  result = lessEqual(beside(x2, x1), x2)

proc `<=`*(x1: int; x2: Array): Array {.canFail.} =
  result = lessEqual(beside(x2, x1, comparing = true), x2)

proc sameLogic(op: string; d1, d2: DType) {.canFail.} =
  ## Refuses a bool beside an integer. NumPy counts true as 1; in Nim that is almost always
  ## `flags and mask == mask`, which Nim reads as `flags and (mask == mask)`.
  if (d1 == dtBool) != (d2 == dtBool):
    fail("`" & op & "` between " & name(d1) & " and " & name(d2) & ": it takes two arrays of bools or two " &
         "of integers. In Nim it is weaker than a comparison: write (a " & op & " b) == c")

proc `not`*(x: Array): Array {.canFail.} =
  ## `bitwiseInvert`, as an operator: each bool turned around, or every bit of each integer.
  ## Python writes `~mask`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo not (a < 2), " ", not a
  ## ```
  ## ```text
  ## [false, true, true] [-2, -3, -4]
  ## ```
  result = bitwiseInvert(x)

proc `and`*(x1, x2: Array): Array {.canFail.} =
  ## `bitwiseAnd`, as an operator, for two arrays of bools (whether both are true) or two of
  ## integers (the bits both have): Python writes `&`. Nim's `and` binds more loosely than a
  ## comparison, so `a > 1 and a < 3` needs no parentheses (Python's `&` needs them), and
  ## `(a and 1) == 0` does. Forgetting those does not pass in silence: a bool beside an integer
  ## fails.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a > 1 and a < 3
  ## echo a and 1, " ", (a and 1) == 0, " ", fails(a and a == 0)
  ## ```
  ## ```text
  ## [false, true, false]
  ## [1, 0, 1] [false, true, false] true
  ## ```
  sameLogic("and", dtype(x1), dtype(x2))
  result = bitwiseAnd(x1, x2)

proc `and`*(x1: Array; x2: int): Array {.canFail.} =
  sameLogic("and", dtype(x1), dtInt64)
  result = bitwiseAnd(x1, beside(x1, x2))

proc `and`*(x1: int; x2: Array): Array {.canFail.} =
  sameLogic("and", dtInt64, dtype(x2))
  result = bitwiseAnd(beside(x2, x1), x2)

proc `or`*(x1, x2: Array): Array {.canFail.} =
  ## `bitwiseOr`, as an operator, for two arrays of bools (whether one is true) or two of
  ## integers (the bits either has): Python writes `|`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a < 2 or a > 2, " ", a or 4
  ## ```
  ## ```text
  ## [true, false, true] [5, 6, 7]
  ## ```
  sameLogic("or", dtype(x1), dtype(x2))
  result = bitwiseOr(x1, x2)

proc `or`*(x1: Array; x2: int): Array {.canFail.} =
  sameLogic("or", dtype(x1), dtInt64)
  result = bitwiseOr(x1, beside(x1, x2))

proc `or`*(x1: int; x2: Array): Array {.canFail.} =
  sameLogic("or", dtInt64, dtype(x2))
  result = bitwiseOr(beside(x2, x1), x2)

proc `xor`*(x1, x2: Array): Array {.canFail.} =
  ## `bitwiseXor`, as an operator, for two arrays of bools (whether exactly one is true) or two
  ## of integers (the bits exactly one has): Python writes `^`, which here is a power.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a < 3 xor a > 1, " ", a xor 1
  ## ```
  ## ```text
  ## [true, false, true] [0, 3, 2]
  ## ```
  sameLogic("xor", dtype(x1), dtype(x2))
  result = bitwiseXor(x1, x2)

proc `xor`*(x1: Array; x2: int): Array {.canFail.} =
  sameLogic("xor", dtype(x1), dtInt64)
  result = bitwiseXor(x1, beside(x1, x2))

proc `xor`*(x1: int; x2: Array): Array {.canFail.} =
  sameLogic("xor", dtInt64, dtype(x2))
  result = bitwiseXor(beside(x2, x1), x2)

proc `shl`*(x1, x2: Array): Array {.canFail.} =
  ## `bitwiseLeftShift`, as an operator, for integers: Python writes `<<`. In Nim it is as
  ## strong as `*`, so `1 + a shl 2` shifts first; Python's `<<` is weaker than `+`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a shl 2, " ", 1 shl a, " ", 1 + a shl 2
  ## ```
  ## ```text
  ## [4, 8, 12] [2, 4, 8] [5, 9, 13]
  ## ```
  result = bitwiseLeftShift(x1, x2)

proc `shl`*(x1: Array; x2: int): Array {.canFail.} =
  result = bitwiseLeftShift(x1, beside(x1, x2))

proc `shl`*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseLeftShift(beside(x2, x1), x2)

proc `shr`*(x1, x2: Array): Array {.canFail.} =
  ## `bitwiseRightShift`, as an operator, for integers: Python writes `>>`. A negative number
  ## stays negative.
  ##
  ## ```nim
  ## echo asarray(@[12, 7, -7]) shr 1
  ## ```
  ## ```text
  ## [6, 3, -4]
  ## ```
  result = bitwiseRightShift(x1, x2)

proc `shr`*(x1: Array; x2: int): Array {.canFail.} =
  result = bitwiseRightShift(x1, beside(x1, x2))

proc `shr`*(x1: int; x2: Array): Array {.canFail.} =
  result = bitwiseRightShift(beside(x2, x1), x2)

# ---- The matrix product

proc `∙`*(x1, x2: Array): Array {.canFail.} =
  ## `matmul`, as an operator: `x ∙ w`, the dot of a formula on paper. The character is the
  ## bullet operator, U+2219, one of the Unicode operators Nim has, and it is as strong as
  ## `*`: `x ∙ w + b` multiplies first, as Python's `x @ w + b` does, and `a ∙ b ∙ c` is read
  ## from the left. In ASCII the same product is `matmul(x, w)`, or `x.matmul(w)`. Python's
  ## `@` is not used: in Nim it is the weakest operator there is, so `x @ w + b` would mean
  ## `x @ (w + b)`, and it already means "make a seq" (`@[1, 2]`). The characters that look
  ## like `∙` (the middle dot `·`, the dot operator `⋅`, the bullet `•`) are not operators in
  ## Nim: `x · w` does not compile (the compiler says it cannot call `x`).
  ##
  ## ```nim
  ## let x = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
  ## let w = asarray(@[1.0, 1.0])
  ## echo x ∙ w
  ## echo x ∙ w + 0.5
  ## echo x.T ∙ x ∙ w, " ", x.matmul(w)
  ## ```
  ## ```text
  ## [3.0, 7.0]
  ## [3.5, 7.5]
  ## [24.0, 34.0] [3.0, 7.0]
  ## ```
  result = matmul(x1, x2)

# ---- A number in a function of two arrays

proc maximum*(x1: Array; x2: float): Array {.canFail.} =
  ## The larger of each element and a number, which takes the dtype it would take beside an
  ## operator: `maximum(z, 0)` is what a neural network calls ReLU. The number may come first.
  ##
  ## ```nim
  ## echo maximum(asarray(@[-1.5, 0.5]), 0), " ", maximum(0.5, asarray(@[0, 1])), " ", minimum(asarray(@[1, 5]), 3)
  ## ```
  ## ```text
  ## [0.0, 0.5] [0.5, 1.0] [1, 3]
  ## ```
  result = maximum(x1, beside(x1, x2))

proc maximum*(x1: Array; x2: int): Array {.canFail.} =
  result = maximum(x1, beside(x1, x2))

proc maximum*(x1: float; x2: Array): Array {.canFail.} =
  result = maximum(beside(x2, x1), x2)

proc maximum*(x1: int; x2: Array): Array {.canFail.} =
  result = maximum(beside(x2, x1), x2)

proc minimum*(x1: Array; x2: float): Array {.canFail.} =
  ## The smaller of each element and a number, as `maximum` does the larger.
  ##
  ## ```nim
  ## echo minimum(asarray(@[1.5, 0.5]), 1), " ", minimum(2, asarray(@[1, 5]))
  ## ```
  ## ```text
  ## [1.0, 0.5] [1, 2]
  ## ```
  result = minimum(x1, beside(x1, x2))

proc minimum*(x1: Array; x2: int): Array {.canFail.} =
  result = minimum(x1, beside(x1, x2))

proc minimum*(x1: float; x2: Array): Array {.canFail.} =
  result = minimum(beside(x2, x1), x2)

proc minimum*(x1: int; x2: Array): Array {.canFail.} =
  result = minimum(beside(x2, x1), x2)

proc atan2*(x1: Array; x2: float): Array {.canFail.} =
  ## The angle of each point where the height or the distance to the right is one number.
  ##
  ## ```nim
  ## echo atan2(asarray(@[0.0, 2.0]), 0) / pi
  ## ```
  ## ```text
  ## [0.0, 0.5]
  ## ```
  result = atan2(x1, beside(x1, x2))

proc atan2*(x1: Array; x2: int): Array {.canFail.} =
  result = atan2(x1, beside(x1, x2))

proc atan2*(x1: float; x2: Array): Array {.canFail.} =
  result = atan2(beside(x2, x1), x2)

proc atan2*(x1: int; x2: Array): Array {.canFail.} =
  result = atan2(beside(x2, x1), x2)

proc hypot*(x1: Array; x2: float): Array {.canFail.} =
  ## The long side of each right triangle where one of the others is one number.
  ##
  ## ```nim
  ## echo hypot(asarray(@[3.0, 0.0]), 4)
  ## ```
  ## ```text
  ## [5.0, 4.0]
  ## ```
  result = hypot(x1, beside(x1, x2))

proc hypot*(x1: Array; x2: int): Array {.canFail.} =
  result = hypot(x1, beside(x1, x2))

proc hypot*(x1: float; x2: Array): Array {.canFail.} =
  result = hypot(beside(x2, x1), x2)

proc hypot*(x1: int; x2: Array): Array {.canFail.} =
  result = hypot(beside(x2, x1), x2)

proc logaddexp*(x1: Array; x2: float): Array {.canFail.} =
  ## `logaddexp` where one of the two is one number.
  ##
  ## ```nim
  ## echo logaddexp(asarray(@[0.0]), -inf)
  ## ```
  ## ```text
  ## [0.0]
  ## ```
  result = logaddexp(x1, beside(x1, x2))

proc logaddexp*(x1: Array; x2: int): Array {.canFail.} =
  result = logaddexp(x1, beside(x1, x2))

proc logaddexp*(x1: float; x2: Array): Array {.canFail.} =
  result = logaddexp(beside(x2, x1), x2)

proc logaddexp*(x1: int; x2: Array): Array {.canFail.} =
  result = logaddexp(beside(x2, x1), x2)

proc copysign*(x1: Array; x2: float): Array {.canFail.} =
  ## `copysign` where one of the two is one number: `copysign(x, -1)` makes every element negative.
  ##
  ## ```nim
  ## echo copysign(asarray(@[1.5, -2.0]), -1)
  ## ```
  ## ```text
  ## [-1.5, -2.0]
  ## ```
  result = copysign(x1, beside(x1, x2))

proc copysign*(x1: Array; x2: int): Array {.canFail.} =
  result = copysign(x1, beside(x1, x2))

proc copysign*(x1: float; x2: Array): Array {.canFail.} =
  result = copysign(beside(x2, x1), x2)

proc copysign*(x1: int; x2: Array): Array {.canFail.} =
  result = copysign(beside(x2, x1), x2)

proc nextafter*(x1: Array; x2: float): Array {.canFail.} =
  ## `nextafter` where one of the two is one number: `nextafter(x, inf)` is the next float up.
  ##
  ## ```nim
  ## echo nextafter(asarray(@[1.0]), inf)
  ## ```
  ## ```text
  ## [1.0000000000000002]
  ## ```
  result = nextafter(x1, beside(x1, x2))

proc nextafter*(x1: Array; x2: int): Array {.canFail.} =
  result = nextafter(x1, beside(x1, x2))

proc nextafter*(x1: float; x2: Array): Array {.canFail.} =
  result = nextafter(beside(x2, x1), x2)

proc nextafter*(x1: int; x2: Array): Array {.canFail.} =
  result = nextafter(beside(x2, x1), x2)

proc isin*(x1: Array; x2: int; invert: bool = false): Array {.canFail.} =
  ## `isin` with a whole number on either side, as the standard allows: `isin(x, 3)` is
  ## `x == 3`, and `isin(3, x)` is whether 3 is one of the elements, as an array with no axis.
  ##
  ## ```nim
  ## let x = asarray(@[1, 3, 5])
  ## echo isin(x, 3), " ", toBool(isin(3, x)), " ", toBool(isin(4, x))
  ## ```
  ## ```text
  ## [false, true, false] true false
  ## ```
  result = isin(x1, beside(x1, x2, comparing = true), invert)

proc isin*(x1: int; x2: Array; invert: bool = false): Array {.canFail.} =
  result = isin(beside(x2, x1, comparing = true), x2, invert)

proc where*(condition, x1: Array; x2: float): Array {.canFail.} =
  ## `where` with a number on either side, or on both. Beside an array the number takes the
  ## dtype it would take beside an operator; two numbers give what `full` would: floats
  ## `float64`, whole numbers `int64`.
  ##
  ## ```nim
  ## let x = asarray(@[-2.0, 3.0, -1.0])
  ## echo where(x < 0, 0, x), " ", where(x < 0, -1, 1)
  ## ```
  ## ```text
  ## [0.0, 3.0, 0.0] [-1, 1, -1]
  ## ```
  result = where(condition, x1, beside(x1, x2))

proc where*(condition, x1: Array; x2: int): Array {.canFail.} =
  result = where(condition, x1, beside(x1, x2))

proc where*(condition, x1: Array; x2: Complex[float]): Array {.canFail.} =
  result = where(condition, x1, beside(x1, x2))

proc where*(condition: Array; x1: Complex[float]; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition, x1: Array; x2: bool): Array {.canFail.} =
  result = where(condition, x1, asarray(x2, backend(x1)))

proc where*(condition: Array; x1: float; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition: Array; x1: int; x2: Array): Array {.canFail.} =
  result = where(condition, beside(x2, x1), x2)

proc where*(condition: Array; x1: bool; x2: Array): Array {.canFail.} =
  result = where(condition, asarray(x1, backend(x2)), x2)

proc where*(condition: Array; x1, x2: float): Array {.canFail.} =
  result = where(condition, asarray(x1, backend = backend(condition)), asarray(x2, backend = backend(condition)))

proc where*(condition: Array; x1, x2: int): Array {.canFail.} =
  result = where(condition, asarray(x1, backend = backend(condition)), asarray(x2, backend = backend(condition)))

proc where*(condition: Array; x1, x2: bool): Array {.canFail.} =
  result = where(condition, asarray(x1, backend(condition)), asarray(x2, backend(condition)))

# ---- In place

proc sameKind(got, wanted: DType): bool =
  ## NumPy's rule for what an in-place operation may write back (`same_kind`): bools into
  ## anything, signed integers into signed integers and floats, unsigned integers into any
  ## integer and floats, floats into floats.
  case kind(got)
  of dkBool: result = true
  of dkSigned: result = kind(wanted) == dkSigned or kind(wanted) == dkFloat
  of dkUnsigned: result = kind(wanted) == dkSigned or kind(wanted) == dkUnsigned or kind(wanted) == dkFloat
  of dkFloat: result = kind(wanted) == dkFloat
  of dkComplex: result = false
  if kind(wanted) == dkComplex: result = true

proc checked(what: string; x1, answer: Array): Array {.canFail.} =
  ## The answer of an operation in `x1`'s dtype, when NumPy's rule allows writing it over `x1`.
  if not sameShape(shape(answer), shape(x1)):
    fail(what & " in place: the answer has the shape " & shapeText(shape(answer)) &
         ", which is not the shape " & shapeText(shape(x1)) & " of the array it is written into")
  if not sameKind(dtype(answer), dtype(x1)):
    fail(what & " in place would write " & name(dtype(answer)) & " into an array of " &
         name(dtype(x1)) & ": convert the array first, with astype")
  result = astype(answer, dtype(x1), copy = false)

proc writeBack(what: string; x1, answer: Array) {.canFail.} =
  write(x1, checked(what, x1, answer))

proc updated(op: BinaryOp; x1, x2: Array): bool {.canFail.} =
  ## Whether `op(x1, x2)` was computed straight over `x1`: when the answer has its dtype, and the
  ## backend can (`update`). Otherwise nothing was written.
  let d = dtype(x1)
  result = false
  if not isPlain(op, d): return
  let t = resultType(d, dtype(x2))
  if t == d and operandDType(op, d) == d: result = update(op, x1, astype(x2, d, copy = false))

proc applied(op: BinaryOp; x1: Array; x2: float): Array {.canFail.} =
  ## `op` of an array and a number, for the operators in place.
  if op == bPow: result = x1 ^ x2
  else: result = apply(op, x1, beside(x1, x2))

proc applied(op: BinaryOp; x1: Array; x2: int): Array {.canFail.} =
  if op == bPow: result = x1 ^ x2
  else: result = apply(op, x1, beside(x1, x2))

proc inPlace*(op: BinaryOp; x1, x2: Array) {.canFail.} =
  ## `x1 = op(x1, x2)`, written into `x1`'s own numbers: what `+=` and the others are. Every
  ## array that shares the numbers sees the change, and `x1` keeps its dtype and its shape.
  ## It fails, as in NumPy, when the answer would not fit them: a float into integers, an
  ## answer larger than `x1`. It fails on an array that is read-only, and on a backend whose
  ## arrays are not written to.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## let view = slice(a, 0, 1)
  ## inPlace(bMultiply, view, asarray(@[10]))
  ## echo a
  ## echo refuses(inPlace(bAdd, a, asarray(@[0.5])))
  ## ```
  ## ```text
  ## [1, 20, 30]
  ## true
  ## ```
  if not updated(op, x1, x2): writeBack(name(op), x1, apply(op, x1, x2))

proc inPlace*(op: BinaryOp; x1: Array; x2: float) {.canFail.} =
  if op == bPow or not updated(op, x1, beside(x1, x2)): writeBack(name(op), x1, applied(op, x1, x2))

proc inPlace*(op: BinaryOp; x1: Array; x2: int) {.canFail.} =
  if op == bPow or not updated(op, x1, beside(x1, x2)): writeBack(name(op), x1, applied(op, x1, x2))

proc inPlace*(op: BinaryOp; x1: Array; x2: Complex[float]) {.canFail.} =
  inPlace(op, x1, beside(x1, x2))

proc isRecorded(a: Array; indices: openArray[Index]; x2: Array): bool =
  ## Whether `a[mask] op= x2` can be a choice for every item, on a backend that is not written
  ## to: one value, through a mask.
  result = false
  if not has(backend(a), capIndexed) and ndim(x2) == 0:
    for i in indices:
      if i.kind == ikArray and dtype(i.by[0]) == dtBool: result = true

proc updatePart*(op: BinaryOp; a: Array; indices: openArray[Index]; x2: Array) {.canFail.} =
  ## `a[indices] = op(a[indices], x2)`: what `a[mask] += x2` is. The in-place operators call it
  ## when their left side is written with brackets, because what a mask or an array of positions
  ## reads is a copy, and a change to the copy would be lost. The part is read once, and
  ## written once: a position named twice is changed once, as in NumPy. The rules are
  ## `inPlace`'s: the dtype and the shape of the part stay.
  ##
  ## ```nim
  ## let a = arange(6)
  ## updatePart(bAdd, a, [toIndex(a > 3)], asarray(10))
  ## echo a
  ## a[a > 3] -= 10                    # the same, as an operator
  ## a[@[0, 0, 0]] += 1
  ## echo a
  ## ```
  ## ```text
  ## [0, 1, 2, 3, 14, 15]
  ## [1, 1, 2, 3, 4, 5]
  ## ```
  if not picksItems(indices): inPlace(op, index(a, indices), x2)
  elif isRecorded(a, indices, x2): assignWhere(a, indices, checked(name(op), a, apply(op, a, x2)))
  else:
    let part = index(a, indices)
    assign(a, indices, checked(name(op), part, apply(op, part, x2)))

proc updatePart*(op: BinaryOp; a: Array; indices: openArray[Index]; x2: float) {.canFail.} =
  if not picksItems(indices): inPlace(op, index(a, indices), x2)
  elif isRecorded(a, indices, asarray(x2)): assignWhere(a, indices, checked(name(op), a, applied(op, a, x2)))
  else:
    let part = index(a, indices)
    assign(a, indices, checked(name(op), part, applied(op, part, x2)))

proc updatePart*(op: BinaryOp; a: Array; indices: openArray[Index]; x2: int) {.canFail.} =
  if not picksItems(indices): inPlace(op, index(a, indices), x2)
  elif isRecorded(a, indices, asarray(x2)): assignWhere(a, indices, checked(name(op), a, applied(op, a, x2)))
  else:
    let part = index(a, indices)
    assign(a, indices, checked(name(op), part, applied(op, part, x2)))

proc updatePart*(op: BinaryOp; a: Array; indices: openArray[Index]; x2: Complex[float]) {.canFail.} =
  updatePart(op, a, indices, beside(a, x2))

# ---- Parts of complex numbers

proc complex*(re: Array; im: float): Array {.canFail.} =
  ## The complex numbers with these parts, one of them the same number for all.
  ##
  ## ```nim
  ## echo complex(asarray(@[1.0, 2.0]), 1)
  ## ```
  ## ```text
  ## [1.0+1.0j, 2.0+1.0j]
  ## ```
  result = complex(re, beside(re, im))

proc complex*(re: Array; im: int): Array {.canFail.} =
  result = complex(re, beside(re, im))

proc complex*(re: float; im: Array): Array {.canFail.} =
  result = complex(beside(im, re), im)

proc complex*(re: int; im: Array): Array {.canFail.} =
  result = complex(beside(im, re), im)
