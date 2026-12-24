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
##   `a += b` writes into `a`'s numbers, so every array that shares them sees it.
## - **`==` answers with an array of bools**, one per pair, as in NumPy. An `if` needs one
##   answer: `toBool(all(a == b))`.
##
## The spellings: `//` and `%` are Python's floor division and remainder; `!=`, `>` and `>=`
## come with `==`, `<` and `<=`, as for every type in Nim; the logic of bools is Nim's `not`,
## `and`, `or`, `xor`; a power is not here yet. `∙` is the matrix product (decision 0029), as
## strong as `*`; `matmul` is its ASCII spelling.
import dtypes, values, scalars, ops, backend, functions
import compat/failing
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

proc beside(x: Array; v: float): Array {.canFail.} =
  ## The number as an array with no axes, of the dtype it takes beside `x`: `x`'s own when
  ## `x` holds floats, `float64` otherwise.
  if kind(dtype(x)) == dkFloat: result = filled(dtype(x), @[], scalar(v, dtype(x)), backend(x))
  else: result = filled(dtFloat64, @[], scalar(v), backend(x))

proc beside(x: Array; v: int; comparing: bool = false): Array {.canFail.} =
  ## The whole number as an array with no axes: of `x`'s dtype, or `int64` beside bools. It
  ## fails when the dtype cannot hold it; a comparison then compares as `int64` instead, as
  ## NumPy does (`a < 300` is true for every `uint8`).
  let d = dtype(x)
  if d == dtBool or (comparing and not holds(d, v)): result = filled(dtInt64, @[], scalar(v), backend(x))
  else: result = filled(d, @[], fit(scalar(v), d), backend(x))

# ---- Arithmetic

proc `+`*(x1, x2: Array): Array {.canFail.} =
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
  result = add(x1, x2)

proc `+`*(x1: Array; x2: float): Array {.canFail.} =
  result = add(x1, beside(x1, x2))

proc `+`*(x1: Array; x2: int): Array {.canFail.} =
  result = add(x1, beside(x1, x2))

proc `+`*(x1: float; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)

proc `+`*(x1: int; x2: Array): Array {.canFail.} =
  result = add(beside(x2, x1), x2)

proc `-`*(x1, x2: Array): Array {.canFail.} =
  ## `subtract`, as an operator; with one array, `negative`.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a - a, " ", 1 - a, " ", -a
  ## ```
  ## ```text
  ## [0.0, 0.0] [0.0, -1.0] [-1.0, -2.0]
  ## ```
  result = subtract(x1, x2)

proc `-`*(x1: Array; x2: float): Array {.canFail.} =
  result = subtract(x1, beside(x1, x2))

proc `-`*(x1: Array; x2: int): Array {.canFail.} =
  result = subtract(x1, beside(x1, x2))

proc `-`*(x1: float; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)

proc `-`*(x1: int; x2: Array): Array {.canFail.} =
  result = subtract(beside(x2, x1), x2)

proc `-`*(x: Array): Array {.canFail.} =
  result = negative(x)

proc `*`*(x1, x2: Array): Array {.canFail.} =
  ## `multiply`, as an operator: element by element. The matrix product is `@`.
  ##
  ## ```nim
  ## let a = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
  ## echo a * a, " ", 2 * a
  ## ```
  ## ```text
  ## [[1.0, 4.0], [9.0, 16.0]] [[2.0, 4.0], [6.0, 8.0]]
  ## ```
  result = multiply(x1, x2)

proc `*`*(x1: Array; x2: float): Array {.canFail.} =
  result = multiply(x1, beside(x1, x2))

proc `*`*(x1: Array; x2: int): Array {.canFail.} =
  result = multiply(x1, beside(x1, x2))

proc `*`*(x1: float; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)

proc `*`*(x1: int; x2: Array): Array {.canFail.} =
  result = multiply(beside(x2, x1), x2)

proc `/`*(x1, x2: Array): Array {.canFail.} =
  ## `divide`, as an operator. For floats, as `divide` is: an array of integers divided by a
  ## whole number is not here yet (NumPy answers with `float64`); divide it by `2.0`.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo a / (a + a), " ", a / 4, " ", 1 / a
  ## echo asarray(@[1, 2]) / 2.0
  ## ```
  ## ```text
  ## [0.5, 0.5] [0.25, 0.5] [1.0, 0.5]
  ## [0.5, 1.0]
  ## ```
  result = divide(x1, x2)

proc `/`*(x1: Array; x2: float): Array {.canFail.} =
  result = divide(x1, beside(x1, x2))

proc `/`*(x1: Array; x2: int): Array {.canFail.} =
  result = divide(x1, beside(x1, x2))

proc `/`*(x1: float; x2: Array): Array {.canFail.} =
  result = divide(beside(x2, x1), x2)

proc `/`*(x1: int; x2: Array): Array {.canFail.} =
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

# ---- Comparisons and logic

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

proc `not`*(x: Array): Array {.canFail.} =
  ## `logicalNot`, as an operator, for an array of bools: Python writes `~mask`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo not (a < 2)
  ## ```
  ## ```text
  ## [false, true, true]
  ## ```
  result = logicalNot(x)

proc `and`*(x1, x2: Array): Array {.canFail.} =
  ## `logicalAnd`, as an operator, for two arrays of bools: Python writes `&`. Nim's `and`
  ## binds more loosely than a comparison, so `a > 1 and a < 3` needs no parentheses (Python's
  ## `&` needs them).
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a > 1 and a < 3
  ## ```
  ## ```text
  ## [false, true, false]
  ## ```
  result = logicalAnd(x1, x2)

proc `or`*(x1, x2: Array): Array {.canFail.} =
  ## `logicalOr`, as an operator, for two arrays of bools: Python writes `|`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a < 2 or a > 2
  ## ```
  ## ```text
  ## [true, false, true]
  ## ```
  result = logicalOr(x1, x2)

proc `xor`*(x1, x2: Array): Array {.canFail.} =
  ## `logicalXor`, as an operator, for two arrays of bools: Python writes `^`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo a < 3 xor a > 1
  ## ```
  ## ```text
  ## [true, false, true]
  ## ```
  result = logicalXor(x1, x2)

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
  let answer = apply(op, x1, x2)
  if not sameShape(shape(answer), shape(x1)):
    fail(name(op) & " in place: the answer has the shape " & shapeText(shape(answer)) &
         ", which is not the shape " & shapeText(shape(x1)) & " of the array it is written into")
  if not sameKind(dtype(answer), dtype(x1)):
    fail(name(op) & " in place would write " & name(dtype(answer)) & " into an array of " &
         name(dtype(x1)) & ": convert the array first, with astype")
  write(x1, astype(answer, dtype(x1), copy = false))

proc `+=`*(x1, x2: Array) {.canFail.} =
  ## Adds in place: `a += b` changes `a`'s numbers, so every array that shares them sees it
  ## (decision 0014: the name says it changes its argument). `a = a + b` makes a new array and
  ## leaves the old numbers alone.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## let b = a                # shares
  ## a += 10
  ## echo b
  ## a[0 .. 1] += asarray(@[5, 5])
  ## echo b
  ## ```
  ## ```text
  ## [11, 12, 13]
  ## [16, 17, 13]
  ## ```
  inPlace(bAdd, x1, x2)

proc `+=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bAdd, x1, beside(x1, x2))

proc `+=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bAdd, x1, beside(x1, x2))

proc `-=`*(x1, x2: Array) {.canFail.} =
  ## Subtracts in place.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## a -= 0.5
  ## echo a
  ## ```
  ## ```text
  ## [0.5, 1.5]
  ## ```
  inPlace(bSubtract, x1, x2)

proc `-=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bSubtract, x1, beside(x1, x2))

proc `-=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bSubtract, x1, beside(x1, x2))

proc `*=`*(x1, x2: Array) {.canFail.} =
  ## Multiplies in place, element by element.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## a *= a
  ## echo a
  ## ```
  ## ```text
  ## [1.0, 4.0]
  ## ```
  inPlace(bMultiply, x1, x2)

proc `*=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bMultiply, x1, beside(x1, x2))

proc `*=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bMultiply, x1, beside(x1, x2))

proc `/=`*(x1, x2: Array) {.canFail.} =
  ## Divides in place, for an array of floats.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## a /= 4
  ## echo a
  ## ```
  ## ```text
  ## [0.25, 0.5]
  ## ```
  inPlace(bDivide, x1, x2)

proc `/=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bDivide, x1, beside(x1, x2))

proc `/=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bDivide, x1, beside(x1, x2))

proc `//=`*(x1, x2: Array) {.canFail.} =
  ## Floor division in place, for an array of integers.
  ##
  ## ```nim
  ## let a = asarray(@[7, -7])
  ## a //= 2
  ## echo a
  ## ```
  ## ```text
  ## [3, -4]
  ## ```
  inPlace(bFloorDivide, x1, x2)

proc `//=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bFloorDivide, x1, beside(x1, x2))

proc `//=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bFloorDivide, x1, beside(x1, x2))

proc `%=`*(x1, x2: Array) {.canFail.} =
  ## The remainder in place, for an array of integers.
  ##
  ## ```nim
  ## let a = asarray(@[7, -7])
  ## a %= 3
  ## echo a
  ## ```
  ## ```text
  ## [1, 2]
  ## ```
  inPlace(bRemainder, x1, x2)

proc `%=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bRemainder, x1, beside(x1, x2))

proc `%=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bRemainder, x1, beside(x1, x2))
