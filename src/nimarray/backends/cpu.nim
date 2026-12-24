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
import ../dtypes, ../values, ../scalars, ../ops, ../kernels, ../shapes, ../reshaping
import ../compat/[failing, single]
include ../compat/canfail

type
  Buffer = ref object
    ## The numbers: one seq of the dtype's own type. `frozen` is the read-only mark, on the
    ## numbers and not on an array, so that it holds through every name (decision 0020).
    frozen: bool
    case dtype: DType
    of dtBool: b: seq[bool]
    of dtInt8: i8: seq[int8]
    of dtInt16: i16: seq[int16]
    of dtInt32: i32: seq[int32]
    of dtInt64: i64: seq[int64]
    of dtUint8: u8: seq[uint8]
    of dtUint16: u16: seq[uint16]
    of dtUint32: u32: seq[uint32]
    of dtUint64: u64: seq[uint64]
    of dtFloat32: f32: seq[float32]
    of dtFloat64: f64: seq[float64]
    of dtComplex64, dtComplex128: discard

  CpuArray* = ref object
    ## The CPU backend's array: a buffer and how to read it. It is never changed once made
    ## (a view is a new one), and it is a `ref` so that handing it on copies nothing.
    buf: Buffer
    shape: seq[int]
    strides: seq[int]   # in items, one per axis; negative for an axis read backwards
    offset: int         # the position in the buffer of the first item
    readOnly: bool      # this view only: a broadcast view repeats items, so it is not written

  Walk = object
    ## How to visit every item of one or two arrays in reading order: as few straight runs
    ## as possible. A run starts at `i` (and `j` in the second array), has `n` items, and steps
    ## by `si` (and `sj`). Whole arrays that are one block are one run.
    outer: seq[int]     # the lengths of the axes that could not be merged into the run
    sx, sy: seq[int]    # the strides along those axes
    index: seq[int]     # where we are along them
    i, j: int
    n, si, sj: int
    runs: int           # how many runs are left
    started: bool

proc newBuffer(dtype: DType; n: int): Buffer {.canFail.} =
  if kind(dtype) == dkComplex: fail("complex values are not here yet")
  case dtype
  of dtBool: result = Buffer(frozen: false, dtype: dtBool, b: newSeq[bool](n))
  of dtInt8: result = Buffer(frozen: false, dtype: dtInt8, i8: newSeq[int8](n))
  of dtInt16: result = Buffer(frozen: false, dtype: dtInt16, i16: newSeq[int16](n))
  of dtInt32: result = Buffer(frozen: false, dtype: dtInt32, i32: newSeq[int32](n))
  of dtInt64: result = Buffer(frozen: false, dtype: dtInt64, i64: newSeq[int64](n))
  of dtUint8: result = Buffer(frozen: false, dtype: dtUint8, u8: newSeq[uint8](n))
  of dtUint16: result = Buffer(frozen: false, dtype: dtUint16, u16: newSeq[uint16](n))
  of dtUint32: result = Buffer(frozen: false, dtype: dtUint32, u32: newSeq[uint32](n))
  of dtUint64: result = Buffer(frozen: false, dtype: dtUint64, u64: newSeq[uint64](n))
  of dtFloat32: result = Buffer(frozen: false, dtype: dtFloat32, f32: newSeq[float32](n))
  of dtFloat64: result = Buffer(frozen: false, dtype: dtFloat64, f64: newSeq[float64](n))
  of dtComplex64, dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: @[])

proc fresh(buf: Buffer; shape: seq[int]): CpuArray =
  result = CpuArray(buf: buf, shape: shape, strides: rowStrides(shape), offset: 0, readOnly: false)

# ---- Walking the items

proc walk2(result: var Walk; shape, xs: seq[int]; xo: int; ys: seq[int]; yo: int) =
  ## The walk over two arrays read in the same shape, with strides `xs` and `ys` and offsets
  ## `xo` and `yo`. The last axes are merged into one run for as long as, in both arrays, a step
  ## along an axis is exactly a whole run of the axes after it. (It fills a walk that exists:
  ## Nim's JavaScript backend copies an object that is returned.)
  result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: xo, j: yo, n: 1, si: 0, sj: 0,
                runs: 0, started: false)
  if size(shape) == 0: return
  var k = shape.len - 1
  while k >= 0:
    if shape[k] == 1: discard                      # one item: nothing to step over
    elif result.n == 1:                            # the run starts with this axis
      result.n = shape[k]
      result.si = xs[k]
      result.sj = ys[k]
    elif xs[k] == result.n * result.si and ys[k] == result.n * result.sj:
      result.n = result.n * shape[k]               # this axis only continues the run
    else: break
    k = k - 1
  result.runs = 1
  var a = 0
  while a <= k:
    result.outer.add shape[a]
    result.sx.add xs[a]
    result.sy.add ys[a]
    result.index.add 0
    result.runs = result.runs * shape[a]
    a = a + 1

proc walk1(result: var Walk; a: CpuArray) =
  walk2(result, a.shape, a.strides, a.offset, a.strides, a.offset)

proc emptyWalk(): Walk =
  result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: 0, j: 0, n: 1, si: 0, sj: 0,
                runs: 0, started: false)

proc nextRun(w: var Walk): bool =
  ## Moves to the next run. False when there is none left.
  if w.runs <= 0: return false
  if w.started:
    # the next index along the outer axes: the last one moves fastest, like a counter
    var k = w.outer.len - 1
    while k >= 0:
      w.index[k] = w.index[k] + 1
      w.i = w.i + w.sx[k]
      w.j = w.j + w.sy[k]
      if w.index[k] < w.outer[k]: break
      w.i = w.i - w.sx[k] * w.outer[k]
      w.j = w.j - w.sy[k] * w.outer[k]
      w.index[k] = 0
      k = k - 1
  w.started = true
  w.runs = w.runs - 1
  result = true

template pairs(w: var Walk; body: untyped) =
  ## Runs `body` once per item, in reading order, with `i` the position in the first buffer,
  ## `j` in the second, and `k` the count: the position in a fresh answer. It uses the walk up.
  var k {.inject.} = 0
  while nextRun(w):
    var i {.inject.} = w.i
    var j {.inject.} = w.j
    let si = w.si
    let sj = w.sj
    var left = w.n
    while left > 0:
      body
      i = i + si
      j = j + sj
      k = k + 1
      left = left - 1

# ---- One loop per dtype and per operation
#
# A buffer holds its numbers at their own width, and the kernels compute wide (a float64, an
# int64, a uint64). The templates below choose, once, how the buffers of a call are read and
# written: `xget` and `yget` read an item wide, `oput` and `put` store one. They are written
# out for each dtype of a family, so the loop that follows is compiled once per dtype, with
# nothing to choose inside it.

template floatTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtFloat32:
    template xget(at: int): float {.inject.} = float(x.f32[at])
    template yget(at: int): float {.inject.} = float(y.f32[at])
    template oput(at: int; v: float) {.inject.} = o.f32[at] = single(v)
    body
  of dtFloat64:
    template xget(at: int): float {.inject.} = x.f64[at]
    template yget(at: int): float {.inject.} = y.f64[at]
    template oput(at: int; v: float) {.inject.} = o.f64[at] = v
    body
  else: discard

template signedTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtInt8:
    const nbits {.inject.} = 8
    template xget(at: int): int64 {.inject.} = int64(x.i8[at])
    template yget(at: int): int64 {.inject.} = int64(y.i8[at])
    template oput(at: int; v: int64) {.inject.} = o.i8[at] = int8(v)
    body
  of dtInt16:
    const nbits {.inject.} = 16
    template xget(at: int): int64 {.inject.} = int64(x.i16[at])
    template yget(at: int): int64 {.inject.} = int64(y.i16[at])
    template oput(at: int; v: int64) {.inject.} = o.i16[at] = int16(v)
    body
  of dtInt32:
    const nbits {.inject.} = 32
    template xget(at: int): int64 {.inject.} = int64(x.i32[at])
    template yget(at: int): int64 {.inject.} = int64(y.i32[at])
    template oput(at: int; v: int64) {.inject.} = o.i32[at] = int32(v)
    body
  of dtInt64:
    const nbits {.inject.} = 64
    template xget(at: int): int64 {.inject.} = x.i64[at]
    template yget(at: int): int64 {.inject.} = y.i64[at]
    template oput(at: int; v: int64) {.inject.} = o.i64[at] = v
    body
  else: discard

template unsignedTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtUint8:
    const nbits {.inject.} = 8
    template xget(at: int): uint64 {.inject.} = uint64(x.u8[at])
    template yget(at: int): uint64 {.inject.} = uint64(y.u8[at])
    template oput(at: int; v: uint64) {.inject.} = o.u8[at] = uint8(v)
    body
  of dtUint16:
    const nbits {.inject.} = 16
    template xget(at: int): uint64 {.inject.} = uint64(x.u16[at])
    template yget(at: int): uint64 {.inject.} = uint64(y.u16[at])
    template oput(at: int; v: uint64) {.inject.} = o.u16[at] = uint16(v)
    body
  of dtUint32:
    const nbits {.inject.} = 32
    template xget(at: int): uint64 {.inject.} = uint64(x.u32[at])
    template yget(at: int): uint64 {.inject.} = uint64(y.u32[at])
    template oput(at: int; v: uint64) {.inject.} = o.u32[at] = uint32(v)
    body
  of dtUint64:
    const nbits {.inject.} = 64
    template xget(at: int): uint64 {.inject.} = x.u64[at]
    template yget(at: int): uint64 {.inject.} = y.u64[at]
    template oput(at: int; v: uint64) {.inject.} = o.u64[at] = v
    body
  else: discard

# The same for an answer of another family than what is read (a conversion): `put`, and the
# width of the answer, `obits`.

template floatOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtFloat32:
    template put(at: int; v: float) {.inject.} = o.f32[at] = single(v)
    body
  of dtFloat64:
    template put(at: int; v: float) {.inject.} = o.f64[at] = v
    body
  else: discard

template signedOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtInt8:
    const obits {.inject.} = 8
    template put(at: int; v: int64) {.inject.} = o.i8[at] = int8(v)
    body
  of dtInt16:
    const obits {.inject.} = 16
    template put(at: int; v: int64) {.inject.} = o.i16[at] = int16(v)
    body
  of dtInt32:
    const obits {.inject.} = 32
    template put(at: int; v: int64) {.inject.} = o.i32[at] = int32(v)
    body
  of dtInt64:
    const obits {.inject.} = 64
    template put(at: int; v: int64) {.inject.} = o.i64[at] = v
    body
  else: discard

template unsignedOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtUint8:
    const obits {.inject.} = 8
    template put(at: int; v: uint64) {.inject.} = o.u8[at] = uint8(v)
    body
  of dtUint16:
    const obits {.inject.} = 16
    template put(at: int; v: uint64) {.inject.} = o.u16[at] = uint16(v)
    body
  of dtUint32:
    const obits {.inject.} = 32
    template put(at: int; v: uint64) {.inject.} = o.u32[at] = uint32(v)
    body
  of dtUint64:
    const obits {.inject.} = 64
    template put(at: int; v: uint64) {.inject.} = o.u64[at] = v
    body
  else: discard

# And the operation: `body` is written once and compiled once per operation, with `theOp` a
# constant, so that the kernel it calls (an inline procedure with a `case` on the operation)
# keeps only one branch.

template perFloatArithmetic(op: BinaryOp; body: untyped) =
  case op
  of bAdd:
    const theOp {.inject.} = bAdd
    body
  of bSubtract:
    const theOp {.inject.} = bSubtract
    body
  of bMultiply:
    const theOp {.inject.} = bMultiply
    body
  of bDivide:
    const theOp {.inject.} = bDivide
    body
  else: discard

template perIntegerArithmetic(op: BinaryOp; body: untyped) =
  case op
  of bAdd:
    const theOp {.inject.} = bAdd
    body
  of bSubtract:
    const theOp {.inject.} = bSubtract
    body
  of bMultiply:
    const theOp {.inject.} = bMultiply
    body
  of bFloorDivide:
    const theOp {.inject.} = bFloorDivide
    body
  of bRemainder:
    const theOp {.inject.} = bRemainder
    body
  else: discard

template perFloatFunction(op: UnaryOp; body: untyped) =
  case op
  of uNegative:
    const theOp {.inject.} = uNegative
    body
  of uAbs:
    const theOp {.inject.} = uAbs
    body
  of uSqrt:
    const theOp {.inject.} = uSqrt
    body
  of uFloor:
    const theOp {.inject.} = uFloor
    body
  of uCeil:
    const theOp {.inject.} = uCeil
    body
  of uTrunc:
    const theOp {.inject.} = uTrunc
    body
  of uExp:
    const theOp {.inject.} = uExp
    body
  of uLog:
    const theOp {.inject.} = uLog
    body
  of uSin:
    const theOp {.inject.} = uSin
    body
  of uCos:
    const theOp {.inject.} = uCos
    body
  else: discard

template perIntegerFunction(op: UnaryOp; body: untyped) =
  case op
  of uNegative:
    const theOp {.inject.} = uNegative
    body
  of uAbs:
    const theOp {.inject.} = uAbs
    body
  else: discard

# ---- Stored

proc emptyCpuArray*(): CpuArray =
  ## An array with no item, to `load` values into: there is no array without a buffer.
  ##
  ## ```nim
  ## echo shape(asarray(valuesOf(newSeq[float](0)), bkCpu))
  ## ```
  ## ```text
  ## @[0]
  ## ```
  result = CpuArray(buf: Buffer(frozen: false, dtype: dtFloat64, f64: @[]), shape: @[0],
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
  result = a.buf.dtype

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
  of dkComplex: discard
  a = fresh(o, v.shape)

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
  let x = a.buf
  let n = size(a.shape)
  var w = emptyWalk()
  walk1(w, a)
  case kind(x.dtype)
  of dkFloat:
    result.f = newSeq[float](n)
    floatTrio(x, x, x):
      pairs(w): result.f[k] = xget(i)
  of dkSigned:
    result.i = newSeq[int64](n)
    signedTrio(x, x, x):
      pairs(w): result.i[k] = xget(i)
  of dkUnsigned:
    result.u = newSeq[uint64](n)
    unsignedTrio(x, x, x):
      pairs(w): result.u[k] = xget(i)
  of dkBool:
    result.i = newSeq[int64](n)
    pairs(w): result.i[k] = (if x.b[i]: 1'i64 else: 0'i64)
  of dkComplex: fail("complex values are not here yet")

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
  let x = a.buf
  let o = newBuffer(x.dtype, size(a.shape))
  var w = emptyWalk()
  walk1(w, a)
  case x.dtype
  of dtBool:
    pairs(w): o.b[k] = x.b[i]
  of dtInt8:
    pairs(w): o.i8[k] = x.i8[i]
  of dtInt16:
    pairs(w): o.i16[k] = x.i16[i]
  of dtInt32:
    pairs(w): o.i32[k] = x.i32[i]
  of dtInt64:
    pairs(w): o.i64[k] = x.i64[i]
  of dtUint8:
    pairs(w): o.u8[k] = x.u8[i]
  of dtUint16:
    pairs(w): o.u16[k] = x.u16[i]
  of dtUint32:
    pairs(w): o.u32[k] = x.u32[i]
  of dtUint64:
    pairs(w): o.u64[k] = x.u64[i]
  of dtFloat32:
    pairs(w): o.f32[k] = x.f32[i]
  of dtFloat64:
    pairs(w): o.f64[k] = x.f64[i]
  of dtComplex64, dtComplex128: discard
  result = fresh(o, a.shape)

# ---- Elementwise

proc unary*(op: UnaryOp; a: CpuArray): CpuArray {.canFail.} =
  ## `op` on every element, into a new array. The loop is chosen here, once: by the dtype
  ## (`floatTrio`), then by the operation (`perFloatFunction`).
  ##
  ## ```nim
  ## echo unary(uSqrt, asarray(@[4.0, 9.0], dtFloat64, bkCpu))
  ## ```
  ## ```text
  ## [2.0, 3.0]
  ## ```
  if not supports(op, dtype(a)): fail(name(op) & " is not here for " & name(dtype(a)))
  let x = a.buf
  let o = newBuffer(x.dtype, size(a.shape))
  var w = emptyWalk()
  walk1(w, a)
  case kind(x.dtype)
  of dkFloat:
    floatTrio(x, x, o):
      perFloatFunction(op):
        pairs(w): oput(k, unaryFloat(theOp, xget(i)))
  of dkSigned:
    signedTrio(x, x, o):
      perIntegerFunction(op):
        pairs(w): oput(k, unarySigned(theOp, xget(i), nbits))
  of dkUnsigned:
    unsignedTrio(x, x, o):
      perIntegerFunction(op):
        pairs(w): oput(k, unaryUnsigned(theOp, xget(i), nbits))
  of dkBool:
    pairs(w): o.b[k] = not x.b[i]
  of dkComplex: discard
  result = fresh(o, a.shape)

# One procedure per family, so that each stays small: a JavaScript engine does not optimise a
# function of thousands of lines, and one procedure with every loop of `binary` was ten times
# slower there than these (the post measures it).

proc floatArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, o):
    perFloatArithmetic(op):
      pairs(w): oput(k, binaryFloat(theOp, xget(i), yget(j)))

proc signedArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, o):
    perIntegerArithmetic(op):
      pairs(w): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))

proc unsignedArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  unsignedTrio(x, y, o):
    perIntegerArithmetic(op):
      pairs(w): oput(k, binaryUnsigned(theOp, xget(i), yget(j), nbits))

proc logic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  case op
  of bLogicalAnd:
    pairs(w): o.b[k] = x.b[i] and y.b[j]
  of bLogicalOr:
    pairs(w): o.b[k] = x.b[i] or y.b[j]
  of bLogicalXor:
    pairs(w): o.b[k] = x.b[i] != y.b[j]
  else: discard

proc floatComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    else:
      pairs(w): o.b[k] = xget(i) < yget(j)

proc signedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    else:
      pairs(w): o.b[k] = xget(i) < yget(j)

proc unsignedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  unsignedTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    else:
      pairs(w): o.b[k] = xget(i) < yget(j)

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
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(name(op) & " is not here for " & name(dtype(a)))
  let x = a.buf
  let y = b.buf
  var w = emptyWalk()
  if sameShape(a.shape, b.shape):
    # the usual case: nothing to stretch
    walk2(w, a.shape, a.strides, a.offset, b.strides, b.offset)
    result = fresh(newBuffer(resultDType(op, x.dtype), size(a.shape)), a.shape)
  else:
    let shape = broadcastShapes(a.shape, b.shape)
    var ok = false
    let xs = broadcastStrides(a.shape, a.strides, shape, ok)
    let ys = broadcastStrides(b.shape, b.strides, shape, ok)
    walk2(w, shape, xs, a.offset, ys, b.offset)
    result = fresh(newBuffer(resultDType(op, x.dtype), size(shape)), shape)
  let o = result.buf
  case kind(x.dtype)
  of dkFloat:
    if isComparison(op): floatComparison(op, w, x, y, o)
    else: floatArithmetic(op, w, x, y, o)
  of dkSigned:
    if isComparison(op): signedComparison(op, w, x, y, o)
    else: signedArithmetic(op, w, x, y, o)
  of dkUnsigned:
    if isComparison(op): unsignedComparison(op, w, x, y, o)
    else: unsignedArithmetic(op, w, x, y, o)
  of dkBool: logic(op, w, x, y, o)
  of dkComplex: discard

# The conversions, one small procedure per pair of families: inside each, one loop per pair
# of dtypes.

proc floatToFloat(w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    floatOut(o):
      pairs(w): put(k, xget(i))

proc boolTo(w: var Walk; x, o: Buffer) =
  case kind(o.dtype)
  of dkSigned:
    signedOut(o):
      pairs(w): put(k, (if x.b[i]: 1'i64 else: 0'i64))
  of dkUnsigned:
    unsignedOut(o):
      pairs(w): put(k, (if x.b[i]: 1'u64 else: 0'u64))
  of dkFloat:
    floatOut(o):
      pairs(w): put(k, (if x.b[i]: 1.0 else: 0.0))
  of dkBool, dkComplex: discard

proc signedToBool(w: var Walk; x, o: Buffer) =
  signedTrio(x, x, x):
    pairs(w): o.b[k] = xget(i) != 0'i64

proc signedToSigned(w: var Walk; x, o: Buffer) =
  signedTrio(x, x, x):
    signedOut(o):
      pairs(w): put(k, wrapSigned(xget(i), obits))

proc signedToUnsigned(w: var Walk; x, o: Buffer) =
  signedTrio(x, x, x):
    unsignedOut(o):
      pairs(w): put(k, signedToUnsigned(xget(i), obits))

proc signedToFloat(w: var Walk; x, o: Buffer) =
  signedTrio(x, x, x):
    floatOut(o):
      pairs(w): put(k, float(xget(i)))

proc unsignedToBool(w: var Walk; x, o: Buffer) =
  unsignedTrio(x, x, x):
    pairs(w): o.b[k] = xget(i) != 0'u64

proc unsignedToSigned(w: var Walk; x, o: Buffer) =
  unsignedTrio(x, x, x):
    signedOut(o):
      pairs(w): put(k, unsignedToSigned(xget(i), obits))

proc unsignedToUnsigned(w: var Walk; x, o: Buffer) =
  unsignedTrio(x, x, x):
    unsignedOut(o):
      pairs(w): put(k, wrapUnsigned(xget(i), obits))

proc unsignedToFloat(w: var Walk; x, o: Buffer) =
  unsignedTrio(x, x, x):
    floatOut(o):
      pairs(w): put(k, float(xget(i)))

proc astype*(a: CpuArray; to: DType; copy: bool): CpuArray {.canFail.} =
  ## The array converted to another dtype, into a new array. When it already has the dtype:
  ## a copy, or the array itself when `copy` is false. One loop per pair of dtypes; integers
  ## wrap around. A float to an integer is not here yet.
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
  if from0 == dkComplex or kind(to) == dkComplex: fail("complex values are not here yet")
  if from0 == dkFloat and kind(to) != dkFloat:
    fail("astype from " & name(dtype(a)) & " to " & name(to) & " is not here yet")
  let x = a.buf
  let o = newBuffer(to, size(a.shape))
  var w = emptyWalk()
  walk1(w, a)
  case from0
  of dkFloat: floatToFloat(w, x, o)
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
  of dkComplex: discard
  result = fresh(o, a.shape)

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
  result = Scalar(dtype: x.dtype, f: 0.0, i: 0'i64, u: 0'u64)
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
  let v = fit(s, a.buf.dtype)
  let o = a.buf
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

proc bufferLen(x: Buffer): int =
  case x.dtype
  of dtBool: result = x.b.len
  of dtInt8: result = x.i8.len
  of dtInt16: result = x.i16.len
  of dtInt32: result = x.i32.len
  of dtInt64: result = x.i64.len
  of dtUint8: result = x.u8.len
  of dtUint16: result = x.u16.len
  of dtUint32: result = x.u32.len
  of dtUint64: result = x.u64.len
  of dtFloat32: result = x.f32.len
  of dtFloat64: result = x.f64.len
  of dtComplex64, dtComplex128: result = 0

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
  let n = bufferLen(a.buf)
  result = values(CpuArray(buf: a.buf, shape: @[n], strides: @[1], offset: 0, readOnly: true))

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
    return fresh(copy(a).buf, target)
  var ok = true
  var strides = rowStrides(target)
  if size(target) > 0: strides = reshapedStrides(a.shape, a.strides, target, ok)
  if ok:
    result = CpuArray(buf: a.buf, shape: target, strides: strides, offset: a.offset, readOnly: a.readOnly)
  elif mode == copyNever:
    fail("this reshape to " & shapeText(target) & " needs a copy, and copy = false forbids it")
  else:
    result = fresh(copy(a).buf, target)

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
  result = CpuArray(buf: a.buf, shape: shape, strides: strides, offset: a.offset, readOnly: a.readOnly)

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
  result = CpuArray(buf: a.buf, shape: shape, strides: strides,
                    offset: (if count > 0: a.offset + first * a.strides[ax] else: a.offset),
                    readOnly: a.readOnly)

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
  result = CpuArray(buf: a.buf, shape: shape, strides: strides, offset: a.offset, readOnly: true)
