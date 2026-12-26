## The CPU backend: the reference implementation. It computes when asked, in plain Nim, on
## Nim 2 (C and JavaScript) and on Nimony. Internal: a program reaches it through `Array`,
## with `bkCpu`, and the examples here do the same.
##
## An array is a way to read a buffer. The buffer is one row of numbers of one dtype, at
## their real width (an `int8` takes one byte), behind a `ref`, so that two arrays can read the
## same one: `b = a` shares, and so does a view (decision 0014). The array itself is small: the
## buffer, a shape, the strides (how far each axis steps in the buffer, in items: decision
## 0021) and an offset (where the first item is). A reshape, a slice, a transposition and a
## broadcast change those four and leave the buffer alone.
##
## A loop is chosen once per call, from the dtype and from the operation, and then runs with
## nothing left to decide for each element (the post *The reference CPU backend* shows how the
## templates below write those loops, and measures them).
##
## The loops are in modules of their own (`cpu/`), one for each kind of work, and each becomes a C file of its own:
## in one file they took a C compiler forty seconds, one after the other.
import ../dtypes, ../values, ../scalars, ../ops, ../kernels, ../complexkernels, ../shapes, ../reshaping, ../concepts
import ../compat/[failing, single, numbers, rows, owners, wrapping, handing]
import cpu/[buffers, loops, functions, arithmetic, comparisons, casts, folds, sorting, product]
include ../compat/canfail

when defined(narryLibrary):
  {.error: "with -d:narryLibrary the CPU backend is in the library: import narry/compat/cpubackend, which is right with and without it".}

export buffers.CpuArray
## The CPU backend's array: a buffer and how to read it. It is never changed once made (a view is a new one), and it is a
## `ref` so that handing it on copies nothing.

# ---- Stored

const cpuCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked, capReused}
  ## What the CPU backend can do: everything. `has(bkCpu, capability)` reads it.

proc emptyCpuArray*(): CpuArray =
  ## An array with no item, to `load` values into: there is no array without a buffer.
  ##
  ## ```nim
  ## echo shape(asarray(valuesOf(newSeq[float](0)), bkCpu))
  ## ```
  ## ```text
  ## @[0]
  ## ```
  result = CpuArray(buf: Buffer(frozen: false, dtype: dtFloat64, f64: noNumbers[float64]()), dt: dtFloat64, shape: @[0],
                    strides: @[1], offset: 0, readOnly: false)

proc dtype*(a: CpuArray): DType =
  ## The dtype of the array.
  ##
  ## ```nim
  ## echo dtype(asarray(@[1, 2], dtInt16, bkCpu))
  ## ```
  ## ```text
  ## dtInt16
  ## ```
  result = a.dt

proc shape*(a: CpuArray): seq[int] =
  ## The shape of the array.
  ##
  ## ```nim
  ## echo shape(asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]]))
  ## ```
  ## ```text
  ## @[2, 3]
  ## ```
  result = a.shape

proc load*(a: var CpuArray; v: Values) {.canFail.} =
  ## Fills the array with values, each stored at the width of its dtype. A float32 is rounded
  ## on the way in.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[0.1], dtFloat32), bkCpu)
  ## ```
  ## ```text
  ## [0.10000000149011612]
  ## ```
  let n = len(v)
  let o = newBuffer(v.dtype, n)
  var k = 0
  case kind(v.dtype)
  of dkFloat:
    if v.f.len != n: fail("values of " & $v.f.len & " floats for the shape " & shapeText(v.shape))
    floatOut(o):
      while k < n:
        put(k, v.f[k])
        k = k + 1
  of dkSigned:
    if v.i.len != n: fail("values of " & $v.i.len & " integers for the shape " & shapeText(v.shape))
    signedOut(o):
      while k < n:
        put(k, wrapSigned(v.i[k], obits))
        k = k + 1
  of dkUnsigned:
    if v.u.len != n: fail("values of " & $v.u.len & " integers for the shape " & shapeText(v.shape))
    unsignedOut(o):
      while k < n:
        put(k, wrapUnsigned(v.u[k], obits))
        k = k + 1
  of dkBool:
    if v.i.len != n: fail("values of " & $v.i.len & " bools for the shape " & shapeText(v.shape))
    while k < n:
      o.b[k] = v.i[k] != 0'i64
      k = k + 1
  of dkComplex:
    if v.f.len != 2 * n:
      fail("values of " & $v.f.len & " floats for " & $n & " complex numbers: each is two floats")
    floatOut(o):
      while k < 2 * n:
        put(k, v.f[k])
        k = k + 1
  a = freshAs(o, v.dtype, v.shape)

proc values*(a: CpuArray): Values {.canFail.} =
  ## The numbers of the array, in reading order, whatever its strides.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2], @[3, 4]])
  ## echo values(permuteDims(a, @[1, 0])).i
  ## ```
  ## ```text
  ## @[1, 3, 2, 4]
  ## ```
  result = emptyValues(dtype(a), a.shape)
  if isComplex(a.dt):
    let parts = values(asPairs(a))
    hand(result.f, parts.f)
    return
  let x = a.buf
  let n = size(a.shape)
  var w = emptyWalk()
  walk1(w, a)
  case kind(x.dtype)
  of dkFloat:
    hand(result.f, unwritten[float](n))
    let os = rowToWrite(result.f)
    floatTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkSigned:
    hand(result.i, unwritten[int64](n))
    let os = rowToWrite(result.i)
    signedTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkUnsigned:
    hand(result.u, unwritten[uint64](n))
    let os = rowToWrite(result.u)
    unsignedTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkBool:
    hand(result.i, unwritten[int64](n))
    let os = rowToWrite(result.i)
    let xs = rowOf(x.b)
    pairs(w, x.b.len, x.b.len, n): os[k] = (if xs[i]: 1'i64 else: 0'i64)
  of dkComplex: discard

# ---- Numbers carried over as they are

when not defined(nimony):
  {.push checks: off.}          # from here on, `checkWalk` is the check of every loop

proc rowsCarried[T](w: var Walk; z, x: Row[T]; zlen, xlen: int) {.noinline, canFail.} =
  quickPairs(w, zlen, xlen, uncounted): z[i] = x[j]

when not defined(nimony):
  {.pop.}

proc carried[T](w: var Walk; z: var Numbers[T]; x: Numbers[T]) {.canFail.} =
  if w.runs > 0: rowsCarried(w, rowToWrite(z), rowOf(x), z.len, x.len)

proc carry(w: var Walk; z, x: Buffer) {.canFail.} =
  ## Writes the numbers `w` finds second, in `x`, where it finds the first, in `z`: two buffers
  ## of one dtype, and not the same one.
  case z.dtype
  of dtBool: carried(w, z.b, x.b)
  of dtInt8: carried(w, z.i8, x.i8)
  of dtInt16: carried(w, z.i16, x.i16)
  of dtInt32: carried(w, z.i32, x.i32)
  of dtInt64: carried(w, z.i64, x.i64)
  of dtUint8: carried(w, z.u8, x.u8)
  of dtUint16: carried(w, z.u16, x.u16)
  of dtUint32: carried(w, z.u32, x.u32)
  of dtUint64: carried(w, z.u64, x.u64)
  of dtFloat32: carried(w, z.f32, x.f32)
  of dtFloat64: carried(w, z.f64, x.f64)
  of dtComplex64, dtComplex128: discard

proc copy*(a: CpuArray): CpuArray {.canFail.} =
  ## A new buffer with the items in reading order: an array that shares nothing with `a`, is
  ## one block, and can be written to even when `a` is read-only.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## var b = copy(a)
  ## setItem(b, @[0], scalar(9))
  ## echo a, " ", b, " ", sharesMemory(a, b)
  ## ```
  ## ```text
  ## [1, 2, 3] [9, 2, 3] false
  ## ```
  if isComplex(a.dt): return fromPairs(copy(asPairs(a)))
  let x = a.buf
  let o = newBuffer(x.dtype, size(a.shape))
  var w = emptyWalk()
  walk2(w, a.shape, rowStrides(a.shape), 0, a.strides, a.offset)
  carry(w, o, x)
  result = fresh(o, a.shape)

# ---- Elementwise

proc copyInOrder(a: CpuArray): CpuArray {.canFail.} =
  ## A copy that lies in memory as `a` does, where `copy` puts the items in reading order: the
  ## answer of an operation that changes nothing.
  let order = memoryOrder(a.shape, [a.strides])
  if order.len == 0: return copy(a)
  let straight = CpuArray(buf: a.buf, dt: a.dt, shape: reordered(a.shape, order), strides: reordered(a.strides, order),
                          offset: a.offset, readOnly: a.readOnly)
  result = fresh(copy(straight).buf, a.shape, order)
  result.dt = a.dt

proc unaryOfComplex(op: UnaryOp; a: CpuArray): CpuArray {.canFail.} =
  ## `unary` on complex numbers, but for what treats the two parts alike.
  if op == uReal: return part(a, 0)
  if op == uImag: return part(a, 1)
  let o = newBuffer(resultDType(op, a.dt), size(a.shape))
  var w = emptyWalk()
  let order = memoryOrder(a.shape, [a.strides])
  walkInOrder(w, a, order)
  if isQuestion(op): complexQuestion(op, w, a.buf, o)
  elif op == uAbs: complexModulus(w, a.buf, o)
  else: complexFunction(op, w, a.buf, o)
  result = fresh(o, a.shape, order)
  result.dt = resultDType(op, a.dt)

proc unary*(op: UnaryOp; a: CpuArray): CpuArray {.canFail.} =
  ## `op` on every element, into a new array. The loop is chosen here, once: by the dtype
  ## (`floatTrio`), then by the operation (`perFloatShort`).
  ##
  ## ```nim
  ## echo unary(uSqrt, asarray(@[4.0, 9.0], dtFloat64, bkCpu))
  ## ```
  ## ```text
  ## [2.0, 3.0]
  ## ```
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let x = a.buf
  # a plus in front changes nothing, and neither does rounding a whole number: a copy
  if op == uPositive or (isInteger(x.dtype) and (op == uFloor or op == uCeil or op == uTrunc or op == uRound)):
    return copyInOrder(a)
  if isComplex(a.dt):
    if op == uNegative or op == uRound: return fromPairs(unary(op, asPairs(a)))
    return unaryOfComplex(op, a)
  # the questions about whole numbers have one answer, false, and write nothing
  let o = newBuffer(resultDType(op, x.dtype), size(a.shape), zeros = isQuestion(op))
  var w = emptyWalk()
  let order = memoryOrder(a.shape, [a.strides])
  walkInOrder(w, a, order)
  if isQuestion(op):
    if kind(x.dtype) == dkFloat: floatQuestion(op, w, x, o)
    elif op == uIsfinite:                      # a whole number is finite, and never a NaN
      var k = 0
      while k < o.b.len:
        o.b[k] = true
        k = k + 1
    return fresh(o, a.shape, order)
  case kind(x.dtype)
  of dkFloat:
    case op
    of uTan, uAsin, uAcos, uAtan, uSinh, uCosh, uTanh, uAsinh, uAcosh, uAtanh: floatTrigonometry(op, w, x, o)
    of uSign, uExpm1, uLog1p, uLog2, uLog10, uReciprocal: floatLogarithm(op, w, x, o)
    of uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos: floatFunction(op, w, x, o)
    else: floatShort(op, w, x, o)
  of dkSigned:
    signedFunction(op, w, x, o)
  of dkUnsigned:
    unsignedFunction(op, w, x, o)
  of dkBool:
    notOfBools(w, x, o)
  of dkComplex: discard
  result = fresh(o, a.shape, order)

# The plain operations (`isPlain`: + - * / and the larger or the smaller of two) have loops over
# plain rows (decision 0054): the rows are taken out of their buffers once, the two ends of each
# run are checked before it starts, and there is no check inside, so that a C compiler can do
# several items at a time. There are three, by where the answer goes. Written over an operand, a
# loop names that row once: with the same row under two names gcc has to suppose that writing an
# item changes the next one read, and does them one by one.

proc isFree*(a: CpuArray): bool =
  ## Whether nobody else can see the array's numbers change: one owner for the array, one for the
  ## numbers (a view is another), and neither is read-only. False where owners are not counted. The tape asks it before
  ## it writes over what it has computed.
  ##
  ## ```nim
  ## let a = own(asarray([1, 2, 3]), CpuArray)
  ## let view = slice(a, 0, 0, 2, 1)
  ## echo isFree(a)
  ## ```
  ## ```text
  ## false
  ## ```
  result = alone(a) and alone(a.buf) and not a.buf.frozen and not a.readOnly

proc liesAs(a: CpuArray; shape, order: seq[int]): bool =
  ## Whether the array lies in memory as a new answer of that shape and order would: the same
  ## strides, from the first number to the last. So an answer written over it cannot be told
  ## from a new one, not by its strides either, nor by the order a later sum adds in.
  if a.offset != 0 or not sameShape(a.shape, shape): return false
  var step = 1
  var k = shape.len - 1
  while k >= 0:
    let axis = (if order.len == 0: k else: order[k])
    if a.strides[axis] != step: return false
    step = step * shape[axis]
    k = k - 1
  result = step == bufferLen(a.buf)

proc computed(op: BinaryOp; a, b: CpuArray; overFirst, overSecond: bool; place: var Place): CpuArray {.canFail.} =
  ## An operation on two arrays. `overFirst` and `overSecond` say whose numbers nobody will miss.
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  if isComplex(a.dt) and (op == bAdd or op == bSubtract):
    discard broadcastShapes(a.shape, b.shape)
    return fromPairs(computed(op, asPairs(a), asPairs(b), overFirst, overSecond, place))
  let isQuick = isPlain(op, dtype(a))
  let x = a.buf
  let y = b.buf
  place = onNew
  var w = emptyWalk()
  var shape = a.shape
  var order: seq[int] = @[]
  if sameShape(a.shape, b.shape):
    # the usual case: nothing to stretch, and one axis has one order
    if shape.len > 1: order = memoryOrder(shape, [a.strides, b.strides])
    if order.len == 0: walk2(w, shape, a.strides, a.offset, b.strides, b.offset)
    else: walk2(w, reordered(shape, order), reordered(a.strides, order), a.offset, reordered(b.strides, order), b.offset)
  elif b.shape.len == 0:
    # one number on the right: nothing to stretch but it
    if shape.len > 1: order = memoryOrder(shape, [a.strides])
    let still = newSeq[int](shape.len)
    if order.len == 0: walk2(w, shape, a.strides, a.offset, still, b.offset)
    else: walk2(w, reordered(shape, order), reordered(a.strides, order), a.offset, still, b.offset)
  elif a.shape.len == 0:
    shape = b.shape
    if shape.len > 1: order = memoryOrder(shape, [b.strides])
    let still = newSeq[int](shape.len)
    if order.len == 0: walk2(w, shape, still, a.offset, b.strides, b.offset)
    else: walk2(w, reordered(shape, order), still, a.offset, reordered(b.strides, order), b.offset)
  else:
    shape = broadcastShapes(a.shape, b.shape)
    var ok = false
    let xs = broadcastStrides(a.shape, a.strides, shape, ok)
    let ys = broadcastStrides(b.shape, b.strides, shape, ok)
    order = memoryOrder(shape, [xs, ys])
    walk2(w, reordered(shape, order), reordered(xs, order), a.offset, reordered(ys, order), b.offset)
  if isQuick:
    if overFirst and liesAs(a, shape, order):
      place = onFirst
      result = a
    elif overSecond and liesAs(b, shape, order):
      place = onSecond
      result = b
    else: result = fresh(newBuffer(x.dtype, size(shape)), shape, order)
    arithmetic(op, w, place, x, y, result.buf)
    return
  let answer = resultDType(op, a.dt)
  result = fresh(newBuffer(answer, size(shape)), shape, order)
  result.dt = answer
  let o = result.buf
  case kind(a.dt)
  of dkFloat:
    if isComparison(op): floatComparison(op, w, x, y, o)
    elif op == bFloorDivide or op == bRemainder or op == bNextafter: floatDivision(op, w, x, y, o)
    elif op == bComplex: floatsToComplex(w, x, y, o)
    else: floatMaths(op, w, x, y, o)
  of dkSigned:
    if isComparison(op): signedComparison(op, w, x, y, o)
    elif isBitwise(op): signedBits(op, w, x, y, o)
    elif op == bPow:
      var negative = false
      signedPower(w, x, y, o, negative)
      if negative: fail(negativePower)
    else: signedDivision(op, w, x, y, o)
  of dkUnsigned:
    if isComparison(op): unsignedComparison(op, w, x, y, o)
    elif isBitwise(op) or op == bPow: unsignedBits(op, w, x, y, o)
    else: unsignedDivision(op, w, x, y, o)
  of dkBool: logic(op, w, x, y, o)
  of dkComplex:
    if op == bEqual: complexEqual(w, x, y, o)
    else: complexArithmetic(op, w, x, y, o)

proc binaryOver*(op: BinaryOp; a, b: CpuArray; first, second: bool; place: var Place): CpuArray {.canFail.} =
  ## `binary`, whose answer may be written over an operand. `first` and `second` say whether
  ## whoever asks is about to drop `a` or `b`; the backend sees for itself whether anybody else
  ## holds the numbers, and whether they have the dtype, the shape and the order of the answer.
  ## `place` says what it did. Nothing is written before every check has passed.
  ##
  ## ```nim
  ## import narry/backends/cpu, narry/ops
  ## let a = asarray(@[1.0, 2.0])
  ## var place = onFirst
  ## echo asarray(binaryOver(bAdd, own(a, CpuArray), own(a, CpuArray), false, false, place)), " ", place
  ## ```
  ## ```text
  ## [2.0, 4.0] onNew
  ## ```
  # asked here, before anything below holds the numbers too
  result = computed(op, a, b, first and isFree(a), second and isFree(b), place)

proc binary*(op: BinaryOp; a, b: CpuArray): CpuArray {.canFail.} =
  ## `op` on every pair of elements of two arrays of one dtype, into a new array. The shapes
  ## broadcast, and nothing is copied for it: the smaller array is read with a stride of 0
  ## along the axes where it is stretched.
  ##
  ## ```nim
  ## let column = reshape(asarray(@[10, 20], dtInt64, bkCpu), @[2, 1])
  ## echo binary(bAdd, column, asarray(@[1, 2, 3], dtInt64, bkCpu))
  ## ```
  ## ```text
  ## [[11, 12, 13], [21, 22, 23]]
  ## ```
  var place = onNew
  result = binaryOver(op, a, b, false, false, place)

# The conversions, one small procedure per pair of families: inside each, one loop per pair
# of dtypes.

proc astype*(a: CpuArray; to: DType; copy: bool): CpuArray {.canFail.} =
  ## The array converted to another dtype, into a new array. When it already has the dtype:
  ## a copy, or the array itself when `copy` is false. One loop per pair of dtypes; integers
  ## wrap around, and a float loses its fraction (`backend.nim` says the rest).
  ##
  ## ```nim
  ## echo astype(asarray(@[1, -2], dtInt8, bkCpu), dtUint8)
  ## ```
  ## ```text
  ## [1, 254]
  ## ```
  if dtype(a) == to:
    if copy: return copy(a)
    else: return a
  let from0 = kind(dtype(a))
  let refused = castRefusal(dtype(a), to)
  if refused.len > 0: fail(refused)
  if isComplex(to):
    let parts = realDType(to)
    if from0 == dkComplex: return fromPairs(astype(asPairs(a), parts, copy = true))
    # a real number is the complex one with nothing in the imaginary part
    let zero = freshAs(newBuffer(parts, 1, zeros = true), parts, @[])
    return binary(bComplex, astype(a, parts, copy = false), zero)
  let x = a.buf
  let o = newBuffer(to, size(a.shape))
  var w = emptyWalk()
  let order = memoryOrder(a.shape, [a.strides])
  walkInOrder(w, a, order)
  case from0
  of dkFloat:
    case kind(to)
    of dkBool: floatToBool(w, x, o)
    of dkSigned: floatToSigned(w, x, o)
    of dkUnsigned: floatToUnsigned(w, x, o)
    of dkFloat: floatToFloat(w, x, o)
    of dkComplex: discard
  of dkBool: boolTo(w, x, o)
  of dkSigned:
    case kind(to)
    of dkBool: signedToBool(w, x, o)
    of dkSigned: signedToSigned(w, x, o)
    of dkUnsigned: signedToUnsigned(w, x, o)
    of dkFloat: signedToFloat(w, x, o)
    of dkComplex: discard
  of dkUnsigned:
    case kind(to)
    of dkBool: unsignedToBool(w, x, o)
    of dkSigned: unsignedToSigned(w, x, o)
    of dkUnsigned: unsignedToUnsigned(w, x, o)
    of dkFloat: unsignedToFloat(w, x, o)
    of dkComplex: discard
  of dkComplex: complexToBool(w, x, o)
  result = fresh(o, a.shape, order)

# ---- Indexed

proc position(a: CpuArray; index: openArray[int]): int {.canFail.} =
  ## Where in the buffer the item at `index` is: the offset, plus each index times the stride
  ## of its axis. The whole of strided indexing is this sum.
  if index.len != a.shape.len:
    fail("an index of " & $index.len & " numbers into a shape of " & $a.shape.len & " axes")
  result = a.offset
  var k = 0
  while k < index.len:
    var at = index[k]
    if at < 0: at = at + a.shape[k]              # from the end, as in Python
    if at < 0 or at >= a.shape[k]:
      fail("index " & $index[k] & " is out of range on an axis of length " & $a.shape[k])
    result = result + at * a.strides[k]
    k = k + 1

proc item*(a: CpuArray; index: openArray[int]): Scalar {.canFail.} =
  ## One element, read where it is: no seq is made. A negative index counts from the end.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
  ## echo item(a, @[1, 0]), " ", item(a, @[-1, -1])
  ## ```
  ## ```text
  ## 4 6
  ## ```
  let at = position(a, index)
  let x = a.buf
  if isComplex(a.dt):
    result = Scalar(dtype: a.dt, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
    if x.dtype == dtFloat32:
      result.f = float(x.f32[2 * at])
      result.im = float(x.f32[2 * at + 1])
    else:
      result.f = x.f64[2 * at]
      result.im = x.f64[2 * at + 1]
    return
  result = Scalar(dtype: x.dtype, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64)
  case x.dtype
  of dtBool: result.i = (if x.b[at]: 1'i64 else: 0'i64)
  of dtInt8: result.i = int64(x.i8[at])
  of dtInt16: result.i = int64(x.i16[at])
  of dtInt32: result.i = int64(x.i32[at])
  of dtInt64: result.i = x.i64[at]
  of dtUint8: result.u = uint64(x.u8[at])
  of dtUint16: result.u = uint64(x.u16[at])
  of dtUint32: result.u = uint64(x.u32[at])
  of dtUint64: result.u = x.u64[at]
  of dtFloat32: result.f = float(x.f32[at])
  of dtFloat64: result.f = x.f64[at]
  of dtComplex64, dtComplex128: discard

proc writeable*(a: CpuArray): bool =
  ## Whether the array can be written to: false once its numbers are locked, and for a
  ## broadcast view.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## echo writeable(a), " ", writeable(broadcastTo(a, @[2, 3]))
  ## ```
  ## ```text
  ## true false
  ## ```
  result = not a.buf.frozen and not a.readOnly

proc lock*(a: var CpuArray) =
  ## Marks the numbers read-only, for good: the mark is on the buffer, so it holds through
  ## every array that reads it, made before or after (decision 0020).
  ##
  ## ```nim
  ## var a = asarray(@[1, 2, 3])
  ## let view = slice(a, 0, 1)
  ## a.writeable = false
  ## echo writeable(view)
  ## ```
  ## ```text
  ## false
  ## ```
  a.buf.frozen = true

proc putNumber(o: Buffer; at: int; s: Scalar) =
  ## The two floats of a complex number, into a buffer of floats.
  if o.dtype == dtFloat32:
    o.f32[at] = single(s.f)
    o.f32[at + 1] = single(s.im)
  else:
    o.f64[at] = s.f
    o.f64[at + 1] = s.im

proc setItem*(a: var CpuArray; index: openArray[int]; s: Scalar) {.canFail.} =
  ## Writes one element into the buffer, so every array that reads it sees it. The scalar
  ## takes the array's dtype (`fit`). Fails on an array that is read-only.
  ##
  ## ```nim
  ## var a = asarray(@[1.0, 2.0, 3.0])
  ## var b = a                       # shares
  ## setItem(b, @[0], scalar(9))
  ## echo a
  ## ```
  ## ```text
  ## [9.0, 2.0, 3.0]
  ## ```
  if not writeable(a):
    if a.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
    else: fail("this array is read-only: write to a copy of it")
  let at = position(a, index)
  let v = fit(s, a.dt)
  let o = a.buf
  if isComplex(a.dt):
    putNumber(o, 2 * at, v)
    return
  case o.dtype
  of dtBool: o.b[at] = v.i != 0'i64
  of dtInt8: o.i8[at] = int8(v.i)
  of dtInt16: o.i16[at] = int16(v.i)
  of dtInt32: o.i32[at] = int32(v.i)
  of dtInt64: o.i64[at] = v.i
  of dtUint8: o.u8[at] = uint8(v.u)
  of dtUint16: o.u16[at] = uint16(v.u)
  of dtUint32: o.u32[at] = uint32(v.u)
  of dtUint64: o.u64[at] = v.u
  of dtFloat32: o.f32[at] = single(v.f)
  of dtFloat64: o.f64[at] = v.f
  of dtComplex64, dtComplex128: discard

# ---- Viewed

proc strides*(a: CpuArray): seq[int] =
  ## How far each axis steps in the buffer, in items (NumPy counts bytes: divide its strides
  ## by the size of an item).
  ##
  ## ```nim
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## echo strides(a), " ", strides(permuteDims(a, @[1, 0]))
  ## ```
  ## ```text
  ## @[3, 1] @[1, 3]
  ## ```
  result = a.strides

proc offset*(a: CpuArray): int =
  ## The position in the buffer of the array's first item.
  ##
  ## ```nim
  ## echo offset(slice(asarray(@[1, 2, 3, 4]), 0, 2))
  ## ```
  ## ```text
  ## 2
  ## ```
  result = a.offset

proc memory*(a: CpuArray): Values {.canFail.} =
  ## The whole buffer the array reads, as one row: also the items this array steps over.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3, 4, 5, 6])
  ## echo memory(slice(a, 0, step = 2)).i
  ## ```
  ## ```text
  ## @[1, 2, 3, 4, 5, 6]
  ## ```
  let n = bufferLen(a.buf) div (if isComplex(a.dt): 2 else: 1)
  result = values(CpuArray(buf: a.buf, dt: a.dt, shape: @[n], strides: @[1], offset: 0, readOnly: true))

proc sharesMemory*(a, b: CpuArray): bool =
  ## Whether the two arrays read the same buffer.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3, 4])
  ## echo sharesMemory(a, reshape(a, @[2, 2])), " ", sharesMemory(a, copy(a))
  ## ```
  ## ```text
  ## true false
  ## ```
  result = a.buf == b.buf

proc refuseWrite(a, b: CpuArray) {.canFail.} =
  ## Fails when `a` is read-only, or `b` holds another dtype.
  if not writeable(a):
    if a.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
    else: fail("this array is read-only: write to a copy of it")
  if dtype(a) != dtype(b):
    fail("writing " & name(dtype(b)) & " into an array of " & name(dtype(a)) & " without a conversion")

proc write*(a: var CpuArray; b: CpuArray) {.canFail.} =
  ## Writes the items of `b` over those of `a`, in place: every array that shares `a`'s numbers
  ## sees them. `b` has `a`'s dtype and a shape that broadcasts to `a`'s; when the two share
  ## numbers, `b` is read whole first. It is what `a[1 .. 2] = b` and `a += b` ask for. Fails
  ## on an array that is read-only.
  ##
  ## ```nim
  ## var a = zeros(@[2, 3], dtInt64, bkCpu)
  ## var row = slice(a, 0, 1, 2)
  ## write(row, asarray(@[7, 8, 9]))
  ## echo a
  ## ```
  ## ```text
  ## [[0, 0, 0], [7, 8, 9]]
  ## ```
  refuseWrite(a, b)
  var source = b
  if sharesMemory(a, b): source = copy(b)
  var ok = false
  let strides = broadcastStrides(source.shape, source.strides, a.shape, ok)
  if not ok:
    fail("a shape " & shapeText(source.shape) & " cannot be written into a shape " & shapeText(a.shape))
  if isComplex(a.dt):
    var pairs = asPairs(a)
    write(pairs, asPairs(source))
    return
  let o = a.buf
  let x = source.buf
  var w = emptyWalk()
  walk2(w, a.shape, a.strides, a.offset, strides, source.offset)
  carry(w, o, x)

proc update*(op: BinaryOp; a: var CpuArray; b: CpuArray): bool {.canFail.} =
  ## `op` on two arrays, written over the first as it is computed: what `a += b` asks for. No
  ## array is made for the answer. When `b` reads some of the numbers `a` writes, at other
  ## places, it is copied first. False, with nothing written, when it is not something this
  ## backend does in place: another dtype, a shape that would grow, an operation that is not
  ## plain, or an array that is read-only (`write` then says why).
  ##
  ## ```nim
  ## import narry/backends/cpu, narry/ops
  ## let a = asarray(@[1.0, 2.0])
  ## var numbers = own(a, CpuArray)
  ## echo update(bMultiply, numbers, own(a, CpuArray)), " ", a
  ## ```
  ## ```text
  ## true [1.0, 4.0]
  ## ```
  if dtype(a) == dtype(b) and isComplex(a.dt) and (op == bAdd or op == bSubtract):
    var parts = asPairs(a)                         # each part on its own, in the same buffer
    return update(op, parts, asPairs(b))
  if dtype(a) != dtype(b) or not isPlain(op, dtype(a)) or not writeable(a): return false
  var ok = false
  var ys = broadcastStrides(b.shape, b.strides, a.shape, ok)
  if not ok: return false
  var source = b
  if a.buf == b.buf and not (a.offset == b.offset and sameShape(a.strides, ys)):
    source = copy(b)
    ys = broadcastStrides(source.shape, source.strides, a.shape, ok)
  var w = emptyWalk()
  let order = memoryOrder(a.shape, [a.strides, ys])
  walk2(w, reordered(a.shape, order), reordered(a.strides, order), a.offset, reordered(ys, order), source.offset)
  arithmetic(op, w, onFirst, a.buf, source.buf, a.buf)
  result = true

proc reshape*(a: CpuArray; shape: seq[int]; mode: CopyMode): CpuArray {.canFail.} =
  ## The same items in the same reading order, in another shape. A view when some strides can
  ## read the buffer that way (NumPy's rule, `reshaping.nim`), a copy when none can.
  ##
  ## ```nim
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## let t = permuteDims(a, @[1, 0])
  ## echo sharesMemory(a, reshape(a, @[3, 2])), " ", sharesMemory(t, reshape(t, @[6]))
  ## ```
  ## ```text
  ## true false
  ## ```
  let target = reshapeTarget(size(a.shape), shape)
  if mode == copyAlways:
    return freshAs(copy(a).buf, a.dt, target)
  var ok = true
  var strides = rowStrides(target)
  if size(target) > 0: strides = reshapedStrides(a.shape, a.strides, target, ok)
  if ok:
    result = CpuArray(buf: a.buf, dt: a.dt, shape: target, strides: strides, offset: a.offset, readOnly: a.readOnly)
  elif mode == copyNever:
    fail("this reshape to " & shapeText(target) & " needs a copy, and copy = false forbids it")
  else:
    result = freshAs(copy(a).buf, a.dt, target)

proc permute*(a: CpuArray; axes: seq[int]): CpuArray {.canFail.} =
  ## The axes in another order. Nothing moves: the shape and the strides are reordered.
  ##
  ## ```nim
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## echo permuteDims(a, @[1, 0])
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]]
  ## ```
  let n = a.shape.len
  if axes.len != n: fail("a permutation of " & $axes.len & " axes for an array with " & $n)
  var seen = newSeq[bool](n)
  var shape = newSeq[int](n)
  var strides = newSeq[int](n)
  var k = 0
  while k < n:
    let axis = axisIndex(axes[k], n)
    if seen[axis]: fail("axis " & $axes[k] & " is named twice in a permutation")
    seen[axis] = true
    shape[k] = a.shape[axis]
    strides[k] = a.strides[axis]
    k = k + 1
  result = CpuArray(buf: a.buf, dt: a.dt, shape: shape, strides: strides, offset: a.offset, readOnly: a.readOnly)

proc slice*(a: CpuArray; axis, start, stop, step: int): CpuArray {.canFail.} =
  ## `start:stop:step` along one axis, with Python's rules. Nothing moves: the offset goes to
  ## the first item kept, the stride is multiplied by the step, the shape shrinks.
  ##
  ## ```nim
  ## let a = asarray(@[0, 1, 2, 3, 4, 5, 6])
  ## let odd = slice(a, 0, 1, unset, 2)
  ## echo odd, " ", offset(odd), " ", strides(odd)
  ## ```
  ## ```text
  ## [1, 3, 5] 1 @[2]
  ## ```
  let ax = axisIndex(axis, a.shape.len)
  var first = 0
  var count = 0
  sliceRange(a.shape[ax], start, stop, step, first, count)
  var shape = a.shape
  var strides = a.strides
  shape[ax] = count
  strides[ax] = a.strides[ax] * (if step == unset: 1 else: step)
  result = CpuArray(buf: a.buf, dt: a.dt, shape: shape, strides: strides,
                    offset: (if count > 0: a.offset + first * a.strides[ax] else: a.offset),
                    readOnly: a.readOnly)

proc pick*(a: CpuArray; axis, at: int): CpuArray {.canFail.} =
  ## One item along an axis, which goes. Nothing moves: the offset goes to the item, and the axis
  ## leaves the shape and the strides.
  ##
  ## ```nim
  ## let column = pick(asarray(@[@[1, 2, 3], @[4, 5, 6]]), 1, 2)
  ## echo column, " ", offset(column), " ", strides(column)
  ## ```
  ## ```text
  ## [3, 6] 2 @[3]
  ## ```
  let ax = axisIndex(axis, a.shape.len)
  if at < 0 or at >= a.shape[ax]: fail("index " & $at & " is out of range on an axis of length " & $a.shape[ax])
  let left = a.shape.len - 1
  result = CpuArray(buf: a.buf, dt: a.dt, shape: newSeq[int](left), strides: newSeq[int](left),
                    offset: a.offset + at * a.strides[ax], readOnly: a.readOnly)
  var k = 0
  while k < left:
    let from0 = (if k < ax: k else: k + 1)
    result.shape[k] = a.shape[from0]
    result.strides[k] = a.strides[from0]
    k = k + 1

proc broadcastTo*(a: CpuArray; shape: seq[int]): CpuArray {.canFail.} =
  ## The array read as a larger shape, by the standard's broadcasting. Nothing moves: an axis
  ## that is stretched has a stride of 0. The view is read-only, as NumPy's is, because one
  ## item stands for many.
  ##
  ## ```nim
  ## let row = broadcastTo(asarray(@[1, 2, 3]), @[2, 3])
  ## echo row, " ", strides(row)
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] @[0, 1]
  ## ```
  var ok = false
  let strides = broadcastStrides(a.shape, a.strides, shape, ok)
  if not ok: fail("the shape " & shapeText(a.shape) & " does not broadcast to " & shapeText(shape))
  result = CpuArray(buf: a.buf, dt: a.dt, shape: shape, strides: strides, offset: a.offset, readOnly: true)

proc diagonal*(a: CpuArray; offset: int): CpuArray {.canFail.} =
  ## The diagonal of each table of the last two axes. Nothing moves: one step along a diagonal is
  ## one row down and one column to the right, so its stride is the sum of the two strides.
  ##
  ## ```nim
  ## let d = diagonal(reshape(asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), @[3, 4]), 1)
  ## echo d, " ", offset(d), " ", strides(d)
  ## ```
  ## ```text
  ## [1, 6, 11] 1 @[5]
  ## ```
  var row = 0
  var column = 0
  let shape = diagonalShape(a.shape, offset, row, column)
  let n = a.shape.len
  let down = a.strides[n - 2]
  let across = a.strides[n - 1]
  var strides = newSeq[int](n - 1)
  var k = 0
  while k < n - 2:
    strides[k] = a.strides[k]
    k = k + 1
  strides[n - 2] = down + across
  result = CpuArray(buf: a.buf, dt: a.dt, shape: shape, strides: strides,
                    offset: (if shape[n - 2] > 0: a.offset + row * down + column * across else: a.offset),
                    readOnly: a.readOnly)

# ---- Filled

when not defined(nimony):
  {.push checks: off.}

proc spread[T](z: var Numbers[T]; v: T) =
  ## The same number in every place.
  let row = rowToWrite(z)
  let n = z.len
  var k = 0
  while k < n:
    row[k] = v
    k = k + 1

proc spreadPair[T](z: var Numbers[T]) =
  ## The first two numbers, over all the others.
  let row = rowToWrite(z)
  let n = z.len
  let re = row[0]
  let im = row[1]
  var k = 2
  while k < n:
    row[k] = re
    row[k + 1] = im
    k = k + 2

when not defined(nimony):
  {.pop.}

proc fill*(a: var CpuArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  ## Makes the array one of the dtype and the shape, with every item the scalar: what `zeros`,
  ## `ones` and `full` ask for. The scalar must fit the dtype (`fit`).
  ##
  ## ```nim
  ## echo full(@[2, 3], 7, dtInt8)
  ## ```
  ## ```text
  ## [[7, 7, 7], [7, 7, 7]]
  ## ```
  for n in shape:
    if n < 0: fail("a shape with a negative length: " & shapeText(shape))
  let v = fit(s, dtype)
  let n = size(shape)
  let isZero = v.i == 0'i64 and v.u == 0'u64 and v.f == 0.0 and 1.0 / v.f > 0.0 and v.im == 0.0 and 1.0 / v.im > 0.0
  let o = newBuffer(dtype, n, zeros = isZero)
  if n > 0 and not isZero:
    case dtype
    of dtBool: spread(o.b, v.i != 0'i64)
    of dtInt8: spread(o.i8, int8(v.i))
    of dtInt16: spread(o.i16, int16(v.i))
    of dtInt32: spread(o.i32, int32(v.i))
    of dtInt64: spread(o.i64, v.i)
    of dtUint8: spread(o.u8, uint8(v.u))
    of dtUint16: spread(o.u16, uint16(v.u))
    of dtUint32: spread(o.u32, uint32(v.u))
    of dtUint64: spread(o.u64, v.u)
    of dtFloat32: spread(o.f32, single(v.f))
    of dtFloat64: spread(o.f64, v.f)
    of dtComplex64:
      putNumber(o, 0, v)
      spreadPair(o.f32)
    of dtComplex128:
      putNumber(o, 0, v)
      spreadPair(o.f64)
  a = freshAs(o, dtype, shape)

# ---- Chosen

when not defined(nimony):
  {.push checks: off.}

proc rowsChosen[T](w: var Walk; c: Row[bool]; at: int; z, x, y: Row[T]; zlen, xlen, ylen: int) {.noinline, canFail.} =
  # both are read whatever the choice is: then there is nothing to jump over
  quickPairs(w, xlen, ylen, zlen):
    let first = x[i]
    let second = y[j]
    z[k] = (if c[at + k]: first else: second)

proc rowsWrittenWhere[T](w: var Walk; c: Row[bool]; at: int; z, x: Row[T]; zlen, xlen, clen: int) {.noinline, canFail.} =
  quickPairs(w, zlen, xlen, clen - at):
    let old = z[i]
    let new = x[j]
    z[i] = (if c[at + k]: new else: old)

when not defined(nimony):
  {.pop.}

proc chosen[T](w: var Walk; c: Row[bool]; at: int; z: var Numbers[T]; x, y: Numbers[T]) {.canFail.} =
  rowsChosen(w, c, at, rowToWrite(z), rowOf(x), rowOf(y), z.len, x.len, y.len)

proc writtenWhere[T](w: var Walk; c: Row[bool]; at: int; z: var Numbers[T]; x: Numbers[T]; clen: int) {.canFail.} =
  rowsWrittenWhere(w, c, at, rowToWrite(z), rowOf(x), z.len, x.len, clen)

proc inOneBlock(c: CpuArray; shape, strides: seq[int]): CpuArray {.canFail.} =
  ## The array read with that shape and strides, its items one after the other: as it is when they
  ## already are, a copy when not. The offset says where they start.
  result = CpuArray(buf: c.buf, dt: c.dt, shape: shape, strides: strides, offset: c.offset, readOnly: true)
  if size(shape) > 0 and not isContiguous(shape, strides): result = copy(result)

proc select*(c, a, b: CpuArray): CpuArray {.canFail.} =
  ## For each item, the one of `a` where `c` is true and the one of `b` where it is false:
  ## what `where` asks for. `c` holds bools, `a` and `b` have one dtype, and the three shapes
  ## broadcast. The condition is read into one block first, when it is not one in the
  ## order of the answer, so that the loop walks two arrays, as every other loop here.
  ##
  ## ```nim
  ## let x = asarray(@[1, 2, 3, 4])
  ## echo where(less(x, asarray(@[3])), x, asarray(@[0]))
  ## ```
  ## ```text
  ## [1, 2, 0, 0]
  ## ```
  if dtype(c) != dtBool: fail("the condition of where holds " & name(dtype(c)) & ", not bools")
  if dtype(a) != dtype(b):
    fail("where of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = broadcastShapes(broadcastShapes(c.shape, a.shape), b.shape)
  if isComplex(a.dt): return fromPairs(select(withAxis(c), asPairs(a), asPairs(b)))
  var ok = false
  let cs = broadcastStrides(c.shape, c.strides, shape, ok)
  let xs = broadcastStrides(a.shape, a.strides, shape, ok)
  let ys = broadcastStrides(b.shape, b.strides, shape, ok)
  let order = memoryOrder(shape, [cs, xs, ys])
  let inOrder = reordered(shape, order)
  let cond = inOneBlock(c, inOrder, reordered(cs, order))
  let conds = rowOf(cond.buf.b)
  if cond.offset + size(shape) > cond.buf.b.len: fail("a condition shorter than its answer")
  var w = emptyWalk()
  walk2(w, inOrder, reordered(xs, order), a.offset, reordered(ys, order), b.offset)
  let x = a.buf
  let y = b.buf
  let o = newBuffer(x.dtype, size(shape))
  case x.dtype
  of dtBool: chosen(w, conds, cond.offset, o.b, x.b, y.b)
  of dtInt8: chosen(w, conds, cond.offset, o.i8, x.i8, y.i8)
  of dtInt16: chosen(w, conds, cond.offset, o.i16, x.i16, y.i16)
  of dtInt32: chosen(w, conds, cond.offset, o.i32, x.i32, y.i32)
  of dtInt64: chosen(w, conds, cond.offset, o.i64, x.i64, y.i64)
  of dtUint8: chosen(w, conds, cond.offset, o.u8, x.u8, y.u8)
  of dtUint16: chosen(w, conds, cond.offset, o.u16, x.u16, y.u16)
  of dtUint32: chosen(w, conds, cond.offset, o.u32, x.u32, y.u32)
  of dtUint64: chosen(w, conds, cond.offset, o.u64, x.u64, y.u64)
  of dtFloat32: chosen(w, conds, cond.offset, o.f32, x.f32, y.f32)
  of dtFloat64: chosen(w, conds, cond.offset, o.f64, x.f64, y.f64)
  of dtComplex64, dtComplex128: discard
  result = fresh(o, shape, order)

proc writeWhere*(a: var CpuArray; mask, b: CpuArray) {.canFail.} =
  ## Writes the items of `b` over those of `a` where the mask is true, in place. The mask and
  ## `b` have shapes that broadcast to `a`'s, and are read whole first when they share its
  ## numbers.
  ##
  ## ```nim
  ## var a = asarray(@[1, -2, 3])
  ## writeWhere(a, a < 0, asarray(0))
  ## echo a
  ## ```
  ## ```text
  ## [1, 0, 3]
  ## ```
  refuseWrite(a, b)
  if dtype(mask) != dtBool: fail("a mask holds bools, and this array holds " & name(dtype(mask)))
  var ok = false
  let ms = broadcastStrides(mask.shape, mask.strides, a.shape, ok)
  if not ok:
    fail("a mask of shape " & shapeText(mask.shape) & " on an array of shape " & shapeText(a.shape))
  let ys = broadcastStrides(b.shape, b.strides, a.shape, ok)
  if not ok:
    fail("a shape " & shapeText(b.shape) & " cannot be written into a shape " & shapeText(a.shape))
  if isComplex(a.dt):
    var pairs = asPairs(a)
    writeWhere(pairs, withAxis(mask), asPairs(b))
    return
  # the mask in one block, in reading order, as in `select`
  var cond = inOneBlock(mask, a.shape, ms)
  if sharesMemory(a, cond): cond = copy(cond)
  var source = b
  source.shape = a.shape
  source.strides = ys
  if sharesMemory(a, b): source = copy(source)
  let x = source.buf
  let o = a.buf
  var w = emptyWalk()
  walk2(w, a.shape, a.strides, a.offset, source.strides, source.offset)
  let conds = rowOf(cond.buf.b)
  case x.dtype
  of dtBool: writtenWhere(w, conds, cond.offset, o.b, x.b, cond.buf.b.len)
  of dtInt8: writtenWhere(w, conds, cond.offset, o.i8, x.i8, cond.buf.b.len)
  of dtInt16: writtenWhere(w, conds, cond.offset, o.i16, x.i16, cond.buf.b.len)
  of dtInt32: writtenWhere(w, conds, cond.offset, o.i32, x.i32, cond.buf.b.len)
  of dtInt64: writtenWhere(w, conds, cond.offset, o.i64, x.i64, cond.buf.b.len)
  of dtUint8: writtenWhere(w, conds, cond.offset, o.u8, x.u8, cond.buf.b.len)
  of dtUint16: writtenWhere(w, conds, cond.offset, o.u16, x.u16, cond.buf.b.len)
  of dtUint32: writtenWhere(w, conds, cond.offset, o.u32, x.u32, cond.buf.b.len)
  of dtUint64: writtenWhere(w, conds, cond.offset, o.u64, x.u64, cond.buf.b.len)
  of dtFloat32: writtenWhere(w, conds, cond.offset, o.f32, x.f32, cond.buf.b.len)
  of dtFloat64: writtenWhere(w, conds, cond.offset, o.f64, x.f64, cond.buf.b.len)
  of dtComplex64, dtComplex128: discard

proc filledInts(n: int; v: int64): seq[int64] =
  result = newSeq[int64](n)
  var k = 0
  while k < n:
    result[k] = v
    k = k + 1

proc axisLast(n, axis: int): seq[int] =
  ## The permutation that moves an axis to the end, the others keeping their order.
  result = @[]
  var k = 0
  while k < n:
    if k != axis: result.add k
    k = k + 1
  result.add axis

proc axisBack(n, axis: int): seq[int] =
  ## The permutation that undoes `axisLast`.
  result = @[]
  var k = 0
  while k < n:
    if k < axis: result.add k
    elif k == axis: result.add n - 1
    else: result.add k - 1
    k = k + 1

proc offsets(shape, strides: seq[int]; first, last: int): seq[int] =
  ## How far from the array's first item each combination of indices along the axes
  ## `first ..< last` is, in reading order.
  result = @[0]
  var k = first
  while k < last:
    var next: seq[int] = @[]
    for base in result:
      var m = 0
      while m < shape[k]:
        next.add base + m * strides[k]
        m = m + 1
    result = next
    k = k + 1

proc startOf(op: ReduceOp; d: DType): Scalar =
  ## What a fold starts from, of the answer's dtype: 0 for a sum, 1 for a product, and below
  ## every number for `max`, above for `min`.
  hand(result, Scalar(dtype: d, f: 0.0, im: 0.0, i: 0'i64, u: 0'u64))
  if op == rProd:
    result.f = 1.0
    result.i = 1'i64
    result.u = 1'u64
  elif op == rMax or op == rMin:
    result.f = (if op == rMax: -1.0 / 0.0 else: 1.0 / 0.0)
    if kind(d) == dkSigned:
      let half = 1'i64 shl (bits(d) - 1)     # for 64 bits it is the smallest number itself
      result.i = (if op == rMax: (if bits(d) == 64: half else: -half) else: half -% 1'i64)
    elif op == rMin and kind(d) == dkUnsigned: result.u = high(uint64) shr (64 - bits(d))
  # a sum or a product of narrow numbers is folded in 64 bits, and so is where it starts

proc firstOf(op: ReduceOp; a: CpuArray; reduced: seq[bool]; shape: seq[int]): CpuArray {.canFail.} =
  ## The first place of the largest or the smallest item along one axis.
  var axis = -1
  var k = 0
  while k < reduced.len:
    if reduced[k]:
      if axis >= 0: fail(name(op) & " along more than one axis")
      axis = k
    k = k + 1
  if axis < 0: fail(name(op) & " along no axis")
  if a.dt == dtBool: return firstOf(op, astype(a, dtUint8, copy = false), reduced, shape)
  let n = a.shape[axis]
  let o = newBuffer(dtInt64, size(shape))
  if o.i64.len > 0:
    if n == 0: fail(name(op) & " along an axis of length 0: there is no element")
    let order = axisLast(a.shape.len, axis)
    var outer = reordered(a.shape, order)
    let strides = reordered(a.strides, order)
    let step = strides[strides.len - 1]
    outer[outer.len - 1] = 1                      # one place for each lane: where it starts
    var lanes = offsets(outer, strides, 0, outer.len)
    let length = bufferLen(a.buf)
    k = 0
    while k < lanes.len:
      lanes[k] = lanes[k] + a.offset
      if not staysInside(length, lanes[k], n, step): fail("a lane would leave the numbers of its array")
      k = k + 1
    let which = (if op == rArgmax: bMaximum else: bMinimum)
    let z = rowToWrite(o.i64)
    let x = a.buf
    firstPlacesIn(which, x, lanes, n, step, z)
  result = fresh(o, shape)

proc reduce*(op: ReduceOp; a: CpuArray; axes: seq[int]; keepdims: bool): CpuArray {.canFail.} =
  ## The axes named folded into one item each, by `op`: what `sum`, `prod`, `max`, `min`,
  ## `any` and `all` ask for. The answer is a new array, of the dtype `resultDType` says. An
  ## empty array folds to where the fold starts (0 for a sum, 1 for a product, false for
  ## `any`, true for `all`), and `max` and `min`, which start nowhere, fail.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
  ## echo sum(a), " ", sum(a, axis = 0), " ", max(a, axis = 1, keepdims = true)
  ## ```
  ## ```text
  ## 21 [5, 7, 9] [[3], [6]]
  ## ```
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  # of each number `any` and `all` ask only whether it is zero
  if isComplex(a.dt) and (op == rAny or op == rAll): return reduce(op, astype(a, dtBool, false), axes, keepdims)
  let reduced = axesOf(axes, a.shape.len)
  let shape = reducedShape(a.shape, reduced, keepdims)
  let n = size(shape)
  let x = a.buf
  if (op == rMax or op == rMin) and size(a.shape) == 0 and n > 0:
    fail(name(op) & " of no item: an empty array has no largest and no smallest")
  if op == rArgmax or op == rArgmin: return firstOf(op, a, reduced, shape)
  let answer = resultDType(op, a.dt)
  var w = emptyWalk()
  var g = Gather(core: @[], rows: 1, rowStep: 0, chunk: 1)
  var steps: seq[int] = @[]                # the answer's strides, along the axes of `a`
  if size(a.shape) > 0: foldPlan(w, a, reduced, op == rSum and (isRealFloat(a.dt) or isComplex(a.dt)), g, steps)
  if kind(a.dt) == dkBool or op == rAny or op == rAll:
    # a truth is folded as a 1 or a 0
    var v = emptyValues(answer, shape)
    v.i = filledInts(n, (if op == rProd or op == rAll or op == rMin: 1'i64 else: 0'i64))
    case kind(a.dt)
    of dkFloat: floatTruth(op, w, x, v.i)
    of dkSigned: signedFold(op, w, x, rowToWrite(v.i), v.i.len)
    of dkUnsigned: unsignedTruth(op, w, x, v.i)
    of dkBool: boolFold(op, w, x, v.i)
    of dkComplex: discard
    result = emptyCpuArray()
    load(result, v)
  else:
    # what the fold starts from: the answer of an empty array, or a number every other replaces
    result = emptyCpuArray()
    fill(result, answer, shape, startOf(op, answer))
    let o = result.buf
    foldNumbers(op, w, g, isComplex(a.dt), x, o)
  var kept = 0
  var k = 0
  while k < steps.len:
    if not reduced[k]: result.strides[kept] = steps[k]
    if keepdims or not reduced[k]: kept = kept + 1
    k = k + 1

proc scan*(op: ReduceOp; a: CpuArray; axis: int): CpuArray {.canFail.} =
  ## The running fold along one axis: each item is the sum (or the product) of the items up to
  ## it. What `cumulativeSum` and `cumulativeProd` ask for. Added in order, as NumPy does
  ## here, with the dtype of the sum.
  ##
  ## ```nim
  ## echo cumulativeSum(asarray(@[1, 2, 3, 4]))
  ## echo cumulativeSum(asarray(@[@[1, 2], @[3, 4]]), axis = 0)
  ## ```
  ## ```text
  ## [1, 3, 6, 10]
  ## [[1, 2], [4, 6]]
  ## ```
  if op != rSum and op != rProd: fail("a running " & name(op) & " is not here")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  let nd = a.shape.len
  if nd == 0: fail("a running " & name(op) & " of an array with no axis")
  let ax = axisIndex(axis, nd)
  let moved = permute(a, axisLast(nd, ax))        # the axis last: its lanes are read one by one
  let lane = a.shape[ax]
  let n = size(a.shape)
  let o = newBuffer(resultDType(op, a.dt), n)
  var w = emptyWalk()
  walk1(w, moved)
  if n > 0:
    case kind(a.dt)
    of dkFloat: floatScan(op == rSum, w, a.buf, o, lane)
    of dkSigned: signedScan(op == rSum, w, a.buf, o, lane)
    of dkUnsigned: unsignedScan(op == rSum, w, a.buf, o, lane)
    of dkBool: boolScan(op == rSum, w, a.buf, o, lane)
    of dkComplex: complexScan(op == rSum, w, a.buf, o, lane)
  result = freshAs(o, resultDType(op, a.dt), moved.shape)
  result = permute(result, axisBack(nd, ax))

# ---- Joined and taken

proc joinedOrder*(parts: seq[CpuArray]): seq[int] =
  ## The order of the axes for arrays joined into one: `memoryOrder`'s rule, but NumPy walks
  ## the axes from the outermost here, which is another answer when the parts disagree, and an
  ## axis on which a part has one item is one that part says nothing about.
  let n = parts[0].shape.len
  result = newSeq[int](n)
  var moves = false
  var k = 0
  while k < n:
    result[k] = k
    var place = k
    var at = k - 1
    while at >= 0:
      let other = result[at]
      var says = 0                          # 1: axis k goes outside the other, -1: it stays
      for p in parts:
        if p.shape[k] != 1 and p.shape[other] != 1:
          if abs(p.strides[k]) <= abs(p.strides[other]): says = -1
          elif says == 0: says = 1
      if says == -1: break
      if says == 1: place = at
      at = at - 1
    var m = k
    while m > place:
      result[m] = result[m - 1]
      m = m - 1
      moves = true
    result[place] = k
    k = k + 1
  if not moves: result = @[]

proc join*(parts: seq[CpuArray]; axis: int): CpuArray {.canFail.} =
  ## The arrays one after the other along an axis, in a new array: the standard's `concat`.
  ## They have one dtype, and the same lengths along the other axes. Each is copied into its
  ## part of the answer, which is read as a view for that.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2], @[3, 4]])
  ## echo concat([a, a], axis = 1)
  ## ```
  ## ```text
  ## [[1, 2, 1, 2], [3, 4, 3, 4]]
  ## ```
  var shapes: seq[seq[int]] = @[]
  for p in parts:
    if dtype(p) != dtype(parts[0]):
      fail("concat of " & name(dtype(parts[0])) & " and " & name(dtype(p)) & " without promotion")
    shapes.add p.shape
  let shape = concatShape(shapes, axis)
  let ax = axisIndex(axis, shape.len)
  result = fresh(newBuffer(dtype(parts[0]), size(shape)), shape, joinedOrder(parts))
  result.dt = dtype(parts[0])
  if isComplex(result.dt):
    let whole = asPairs(result)
    var at = 0
    for p in parts:
      var place = slice(whole, ax, at, at + p.shape[ax], unset)
      write(place, asPairs(p))
      at = at + p.shape[ax]
    return
  let o = result.buf
  var start = 0
  for p in parts:
    var w = emptyWalk()
    walk2(w, p.shape, result.strides, start * result.strides[ax], p.strides, p.offset)
    carry(w, o, p.buf)
    start = start + p.shape[ax]

when not defined(nimony):
  {.push checks: off.}

proc truesOf(w: var Walk; x: Buffer): seq[int] {.canFail.} =
  ## The places of the trues, counted in reading order. They are counted first, so that the
  ## answer is made once; then every place is written, and the next one goes over it when it was a
  ## false: with nothing to jump over, a mask without a pattern costs what any other does.
  let xs = rowOf(x.b)
  var again = w
  var n = 0
  quickPairs(w, x.b.len, x.b.len, uncounted): n = n + (if xs[i]: 1 else: 0)
  hand(result, unwritten[int](n + 1))
  let z = rowToWrite(result)
  var at = 0
  quickPairs(again, x.b.len, x.b.len, uncounted):
    z[at] = k
    at = at + (if xs[i]: 1 else: 0)
  result.setLen(n)

proc numbersOf(w: var Walk; x: Buffer; z: Row[int]; n: int) {.canFail.} =
  ## Integers as Nim's own.
  if kind(x.dtype) == dkSigned:
    signedTrio(x, x, x):
      quickPairs(w, xlen, ylen, n): z[k] = int(xown(i))
  else:
    unsignedTrio(x, x, x):
      quickPairs(w, xlen, ylen, n): z[k] = int(xown(i))

proc placed(at: var seq[int]; length, stride: int): int =
  ## Turns positions along an axis into how far in the buffer they are; a negative one counts from
  ## the end. Answers which one is out of the axis, or -1.
  let row = rowToWrite(at)
  let n = at.len
  var wrong = 0
  var k = 0
  while k < n:
    let p = row[k]
    let q = p + (if p < 0: length else: 0)
    wrong = wrong + (if q < 0 or q >= length: 1 else: 0)
    row[k] = q * stride
    k = k + 1
  result = -1
  if wrong > 0:
    k = 0
    while result < 0:
      let q = row[k] div stride
      if q < 0 or q >= length: result = k
      k = k + 1

template places(before, at, after: Row[int]; b, n, c, start: int; body: untyped) =
  ## `place`, for every item that `take` reads or `scatter` writes, in reading order; `k` counts.
  var k {.inject.} = 0
  var p = 0
  while p < b:
    let first = start + before[p]
    var q = 0
    if c == 1:
      let from0 = first + after[0]
      while q < n:
        let place {.inject.} = from0 + at[q]
        body
        k = k + 1
        q = q + 1
    else:
      while q < n:
        let from0 = first + at[q]
        var r = 0
        while r < c:
          let place {.inject.} = from0 + after[r]
          body
          k = k + 1
          r = r + 1
        q = q + 1
    p = p + 1

proc rowsTaken[T](z, x: Row[T]; before, at, after: Row[int]; b, n, c, start: int) {.noinline.} =
  places(before, at, after, b, n, c, start): z[k] = x[place]

proc rowsScattered[T](z, x: Row[T]; before, at, after: Row[int]; b, n, c, start, first: int) {.noinline.} =
  places(before, at, after, b, n, c, start): z[place] = x[first + k]

when not defined(nimony):
  {.pop.}

proc wholeNumbers(a: CpuArray; what: string): seq[int] {.canFail.} =
  ## The items of an array of integers as Nim ints, in reading order; of a mask, the places
  ## where it is true.
  var w = emptyWalk()
  walk1(w, a)
  if a.dt == dtBool:
    hand(result, truesOf(w, a.buf))
    return
  if not isInteger(a.dt): fail(what & " is a whole number, and this array holds " & name(a.dt))
  if a.dt == dtUint64:
    let v = values(a)
    for e in v.u:
      if e > uint64(high(int)): fail(what & " of " & $e & " is too large")
  let n = size(a.shape)
  hand(result, unwritten[int](n))
  numbersOf(w, a.buf, rowToWrite(result), n)

proc trues*(mask: CpuArray): CpuArray {.canFail.} =
  ## Where a mask is true: the positions in reading order, as `int64`.
  ##
  ## ```nim
  ## import narry/backends/cpu
  ## echo asarray(trues(own(asarray(@[false, true, true]), CpuArray)))
  ## ```
  ## ```text
  ## [1, 2]
  ## ```
  if mask.dt != dtBool: fail("a mask is an array of bools, and this one holds " & name(mask.dt))
  let at = wholeNumbers(mask, "a mask")
  let o = newBuffer(dtInt64, at.len)
  let from0 = rowOf(at)
  let z = rowToWrite(o.i64)
  var k = 0
  while k < at.len:
    z[k] = int64(from0[k])
    k = k + 1
  result = fresh(o, @[at.len])

proc reach(at: seq[int]; low, high: var int) =
  ## Adds the smallest and the largest of the steps to `low` and `high`.
  var least = 0
  var most = 0
  var k = 0
  while k < at.len:
    if k == 0 or at[k] < least: least = at[k]
    if k == 0 or at[k] > most: most = at[k]
    k = k + 1
  low = low + least
  high = high + most

proc checkPlaces(length, start: int; before, at, after: seq[int]) {.canFail.} =
  ## `checkWalk`, for places given one by one.
  if before.len == 0 or at.len == 0 or after.len == 0: return
  var low = start
  var high = start
  reach(before, low, high)
  reach(at, low, high)
  reach(after, low, high)
  if low < 0 or high >= length:
    fail("a loop would leave the numbers of its array: a mistake of narry's, please report it")

proc taken[T](z: var Numbers[T]; x: Numbers[T]; before, at, after: seq[int]; start: int) {.canFail.} =
  checkPlaces(x.len, start, before, at, after)
  rowsTaken(rowToWrite(z), rowOf(x), rowOf(before), rowOf(at), rowOf(after), before.len, at.len, after.len, start)

proc scattered[T](z: var Numbers[T]; x: Numbers[T]; before, at, after: seq[int]; start, first: int) {.canFail.} =
  checkPlaces(z.len, start, before, at, after)
  if first < 0 or first + before.len * at.len * after.len > x.len: fail("fewer items than places to write them")
  rowsScattered(rowToWrite(z), rowOf(x), rowOf(before), rowOf(at), rowOf(after), before.len, at.len, after.len, start, first)

proc take*(a, indices: CpuArray; axis: int): CpuArray {.canFail.} =
  ## The items at the indices along an axis, in a new array: the standard's `take`. The
  ## indices are an array of integers of any shape (the standard asks for one axis; NumPy
  ## takes any), and a negative one counts from the end. They may also be a mask, one bool for
  ## each item of the axis, for the items where it is true: what the brackets ask for.
  ##
  ## ```nim
  ## let a = asarray(@[@[10, 11, 12], @[20, 21, 22]])
  ## echo take(a, asarray(@[2, 0, -1]), axis = 1)
  ## ```
  ## ```text
  ## [[12, 10, 12], [22, 20, 22]]
  ## ```
  let ax = axisIndex(axis, a.shape.len)
  if isComplex(a.dt): return fromPairs(take(asPairs(a), indices, ax))
  let length = a.shape[ax]
  if dtype(indices) == dtBool and (indices.shape.len != 1 or indices.shape[0] != length):
    fail("a mask of shape " & shapeText(indices.shape) & " on an axis of length " & $length)
  var at = wholeNumbers(indices, "an index")
  let wrong = placed(at, length, a.strides[ax])
  if wrong >= 0:
    fail("index " & $wholeNumbers(indices, "an index")[wrong] & " is out of range on an axis of length " & $length)
  let shape = takeShape(a.shape, (if dtype(indices) == dtBool: @[at.len] else: indices.shape), ax)
  let before = offsets(a.shape, a.strides, 0, ax)
  let after = offsets(a.shape, a.strides, ax + 1, a.shape.len)
  let x = a.buf
  let o = newBuffer(x.dtype, size(shape))
  case x.dtype
  of dtBool: taken(o.b, x.b, before, at, after, a.offset)
  of dtInt8: taken(o.i8, x.i8, before, at, after, a.offset)
  of dtInt16: taken(o.i16, x.i16, before, at, after, a.offset)
  of dtInt32: taken(o.i32, x.i32, before, at, after, a.offset)
  of dtInt64: taken(o.i64, x.i64, before, at, after, a.offset)
  of dtUint8: taken(o.u8, x.u8, before, at, after, a.offset)
  of dtUint16: taken(o.u16, x.u16, before, at, after, a.offset)
  of dtUint32: taken(o.u32, x.u32, before, at, after, a.offset)
  of dtUint64: taken(o.u64, x.u64, before, at, after, a.offset)
  of dtFloat32: taken(o.f32, x.f32, before, at, after, a.offset)
  of dtFloat64: taken(o.f64, x.f64, before, at, after, a.offset)
  of dtComplex64, dtComplex128: discard
  result = fresh(o, shape)

# ---- Ordered

proc sorted(a: CpuArray; axis: int; descending, positions: bool): CpuArray {.canFail.} =
  let nd = a.shape.len
  if nd == 0: fail("a sort of an array with no axis")
  if isComplex(dtype(a)): fail(refusal((if positions: "argsort" else: "sort"), dtype(a)))
  let ax = axisIndex(axis, nd)
  if a.dt == dtBool:                                  # false comes before true, as 0 before 1
    let whole = sorted(astype(a, dtUint8, copy = true), axis, descending, positions)
    if positions: return whole
    else: return astype(whole, dtBool, copy = false)
  let moved = copy(permute(a, axisLast(nd, ax)))      # the lanes, one after the other
  let lane = a.shape[ax]
  let n = size(a.shape)
  let x = moved.buf
  result = moved
  if positions: result = fresh(newBuffer(dtInt64, n), moved.shape)
  if n > 0:
    let o = result.buf
    if positions: orderLanes(x, o, n, lane, descending)
    else: sortLanes(x, n, lane, descending)
  result = permute(result, axisBack(nd, ax))

proc positionsAlong(a: CpuArray; places: CpuArray; first, axes: int): seq[int] {.canFail.} =
  ## How far from the array's first item each position is, counted along `axes` axes from
  ## `first` on as if they were one (along no axis at all there is one place). Fails on a
  ## position out of them.
  result = wholeNumbers(places, "an index")
  if axes == 1:
    let wrong = placed(result, a.shape[first], a.strides[first])
    if wrong >= 0:
      fail("index " & $wholeNumbers(places, "an index")[wrong] & " is out of range on an axis of length " & $a.shape[first])
    return
  var length = 1
  var k = first
  while k < first + axes:
    length = length * a.shape[k]
    k = k + 1
  k = 0
  while k < result.len:
    var left = result[k]
    if left < 0: left = left + length
    if left < 0 or left >= length:
      fail("index " & $result[k] & " is out of range on an axis of length " & $length)
    var at = 0
    var axis = first + axes - 1
    while axis >= first:                     # the last axis moves fastest
      at = at + (left mod a.shape[axis]) * a.strides[axis]
      left = left div a.shape[axis]
      axis = axis - 1
    result[k] = at
    k = k + 1

proc scatter*(a: var CpuArray; places: CpuArray; axis, axes: int; b: CpuArray) {.canFail.} =
  ## Writes the items of `b` at the positions, in place: the other way of `take`. A position
  ## that comes twice keeps the last item. What is read is read before anything is written.
  ##
  ## ```nim
  ## var a = asarray(@[10, 20, 30])
  ## scatter(a, asarray(@[2, 0]), 0, 1, asarray(@[1, 2]))
  ## echo a
  ## ```
  ## ```text
  ## [2, 20, 1]
  ## ```
  refuseWrite(a, b)
  if axes < 0 or axis < 0 or axis + axes > a.shape.len:
    fail("scatter along " & $axes & " axes from axis " & $axis & ", in an array with " & $a.shape.len)
  let at = positionsAlong(a, places, axis, axes)
  let before = offsets(a.shape, a.strides, 0, axis)
  let after = offsets(a.shape, a.strides, axis + axes, a.shape.len)
  if size(b.shape) != before.len * at.len * after.len:
    fail("scatter of " & $size(b.shape) & " items at " & $(before.len * at.len * after.len) & " places")
  if isComplex(a.dt):
    var pairs = asPairs(a)
    scatter(pairs, places, axis, axes, asPairs(b))
    return
  # in one block, so that the items follow each other; apart, when it shares `a`'s numbers
  var source = b
  if sharesMemory(a, b) or not isContiguous(b.shape, b.strides): source = copy(b)
  let x = source.buf
  let o = a.buf
  case x.dtype
  of dtBool: scattered(o.b, x.b, before, at, after, a.offset, source.offset)
  of dtInt8: scattered(o.i8, x.i8, before, at, after, a.offset, source.offset)
  of dtInt16: scattered(o.i16, x.i16, before, at, after, a.offset, source.offset)
  of dtInt32: scattered(o.i32, x.i32, before, at, after, a.offset, source.offset)
  of dtInt64: scattered(o.i64, x.i64, before, at, after, a.offset, source.offset)
  of dtUint8: scattered(o.u8, x.u8, before, at, after, a.offset, source.offset)
  of dtUint16: scattered(o.u16, x.u16, before, at, after, a.offset, source.offset)
  of dtUint32: scattered(o.u32, x.u32, before, at, after, a.offset, source.offset)
  of dtUint64: scattered(o.u64, x.u64, before, at, after, a.offset, source.offset)
  of dtFloat32: scattered(o.f32, x.f32, before, at, after, a.offset, source.offset)
  of dtFloat64: scattered(o.f64, x.f64, before, at, after, a.offset, source.offset)
  of dtComplex64, dtComplex128: discard

proc sort*(a: CpuArray; axis: int; descending: bool): CpuArray {.canFail.} =
  ## The items in order along an axis, in a new array: the standard's `sort`. The smallest
  ## first, or the largest with `descending`. A NaN counts as the largest. The sort is stable.
  ##
  ## ```nim
  ## echo sort(asarray(@[3, 1, 2]))
  ## echo sort(asarray(@[@[3, 1], @[0, 2]]), axis = 0)
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## [[0, 1], [3, 2]]
  ## ```
  result = sorted(a, axis, descending, false)

proc argsort*(a: CpuArray; axis: int; descending: bool): CpuArray {.canFail.} =
  ## Where each item of the sorted array was, as `int64`: the standard's `argsort`. Equal
  ## items keep their order (a stable sort).
  ##
  ## ```nim
  ## echo argsort(asarray(@[30, 10, 20, 10]))
  ## ```
  ## ```text
  ## [1, 3, 2, 0]
  ## ```
  result = sorted(a, axis, descending, true)

proc search*(a, probes: CpuArray; right: bool): CpuArray {.canFail.} =
  ## For each probe, where it would go into the sorted array `a` (one axis) to keep it
  ## sorted, as `int64`: the standard's `searchsorted`. Among equal items it goes before
  ## them, or after them with `right`. Found by halving, so a million items take twenty looks.
  ##
  ## ```nim
  ## echo searchsorted(asarray(@[10, 20, 20, 30]), asarray(@[20, 25, 5]))
  ## echo searchsorted(asarray(@[10, 20, 20, 30]), asarray(@[20]), side = "right")
  ## ```
  ## ```text
  ## [1, 3, 0]
  ## [3]
  ## ```
  if a.shape.len != 1: fail("searchsorted in an array with " & $a.shape.len & " axes: it takes one")
  if dtype(a) != dtype(probes):
    fail("searchsorted of " & name(dtype(a)) & " and " & name(dtype(probes)) & " without promotion")
  if isComplex(dtype(a)): fail(refusal("searchsorted", dtype(a)))
  if dtype(a) == dtBool: return search(astype(a, dtUint8, false), astype(probes, dtUint8, false), right)
  let x = copy(a).buf
  let y = copy(probes).buf
  let o = newBuffer(dtInt64, size(probes.shape))
  if o.i64.len > 0:
    searchIn(x, y, right, o)
  result = fresh(o, probes.shape)

# ---- Multiplied

proc checkMatrices(starts: seq[int]; n, m, byRow, byColumn, length: int) {.canFail.} =
  ## `checkWalk`, for a stack of matrices of `n` rows and `m` columns.
  if n == 0 or m == 0: return
  let down = (n - 1) * byRow
  let across = (m - 1) * byColumn
  for start in starts:
    if start + min(0, down) + min(0, across) < 0 or start + max(0, down) + max(0, across) >= length:
      fail("a loop would leave the numbers of its array: a mistake of narry's, please report it")

proc matrixProduct*(a, b: CpuArray): CpuArray {.canFail.} =
  ## The matrix product: the standard's `matmul`. Each item of the answer is a row of `a`
  ## times a column of `b`, their products added in order. The last two axes are the
  ## matrices and the ones before them broadcast; an array with one axis is a row on the
  ## left, a column on the right. Plain loops: nothing is borrowed (no BLAS), so a
  ## product of floats that are not whole numbers may differ from NumPy's in the last bits.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2], @[3, 4]])
  ## echo matmul(a, a)
  ## echo matmul(a, asarray(@[1, 1]))
  ## ```
  ## ```text
  ## [[7, 10], [15, 22]]
  ## [3, 7]
  ## ```
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = matmulShape(a.shape, b.shape)
  # the loops want each row of the right side in one piece, unless it is one column
  if b.shape.len > 1 and b.shape[b.shape.len - 1] > 1 and b.strides[b.shape.len - 1] != 1 and not isComplex(b.dt) and
      b.dt != dtBool:
    return matrixProduct(a, copy(b))
  # each side as a stack of matrices: one axis becomes a row (left) or a column (right)
  var ashape = a.shape
  var astrides = a.strides
  if a.shape.len == 1:
    ashape = @[1, a.shape[0]]
    astrides = @[0, a.strides[0]]
  var bshape = b.shape
  var bstrides = b.strides
  if b.shape.len == 1:
    bshape = @[b.shape[0], 1]
    bstrides = @[b.strides[0], 0]
  let na = ashape.len
  let nb = bshape.len
  var batchA: seq[int] = @[]
  var stridesA: seq[int] = @[]
  var batchB: seq[int] = @[]
  var stridesB: seq[int] = @[]
  var k = 0
  while k < na - 2:
    batchA.add ashape[k]
    stridesA.add astrides[k]
    k = k + 1
  k = 0
  while k < nb - 2:
    batchB.add bshape[k]
    stridesB.add bstrides[k]
    k = k + 1
  let batch = broadcastShapes(batchA, batchB)
  var ok = false
  var p = MatPlan(xs: offsets(batch, broadcastStrides(batchA, stridesA, batch, ok), 0, batch.len),
                  ys: offsets(batch, broadcastStrides(batchB, stridesB, batch, ok), 0, batch.len),
                  n: ashape[na - 2], k: ashape[na - 1], m: bshape[nb - 1],
                  xr: astrides[na - 2], xc: astrides[na - 1], yr: bstrides[nb - 2], yc: bstrides[nb - 1])
  k = 0
  while k < p.xs.len:
    p.xs[k] = p.xs[k] + a.offset
    p.ys[k] = p.ys[k] + b.offset
    k = k + 1
  let x = a.buf
  let y = b.buf
  let o = newBuffer(a.dt, size(shape))
  let width = (if isComplex(a.dt): 2 else: 1)
  checkMatrices(p.xs, p.n, p.k, p.xr, p.xc, bufferLen(x) div width)
  checkMatrices(p.ys, p.k, p.m, p.yr, p.yc, bufferLen(y) div width)
  multiply(p, isComplex(a.dt), x, y, o)
  result = freshAs(o, a.dt, shape)

# ---- One loop for a whole expression
#
# What the loops of `oneLoop()` ask of an array (`compat/onepass.nim`, decision 0062). On Nimony only, and
# not for a program: they give away the address of the numbers.

when defined(nimony):
  proc holdsFloat64*(a: CpuArray): bool {.inline.} = a.dt == dtFloat64
    ## Whether the items are `float64`.
  proc isOneNumber*(a: CpuArray): bool {.inline.} = a.shape.len == 0
    ## Whether the array has no axes.
  proc haveOneShape*(a, b: CpuArray): bool = a == b or sameShape(a.shape, b.shape)
    ## Whether the two arrays have the same shape.
  proc itemsOf*(a: CpuArray): int = size(a.shape)
    ## How many items the array has.

  proc liesInOneBlock*(a: CpuArray): bool =
    ## Whether the numbers are one after the other in reading order, inside their buffer.
    var step = 1
    var k = a.shape.len - 1
    while k >= 0:
      if a.strides[k] != step: return false
      step = step * a.shape[k]
      k = k - 1
    result = step > 0 and a.offset + step <= a.buf.f64.len

  proc numbersOf*(a: CpuArray): Row[float64] =
    ## The address of the first number.
    result = cast[Row[float64]](at(a.buf.f64, a.offset))

  proc newLike*(a: CpuArray): CpuArray {.canFail.} =
    ## A new array of the shape of `a`, for the loop to fill, every item.
    result = fresh(newBuffer(dtFloat64, size(a.shape)), a.shape)
