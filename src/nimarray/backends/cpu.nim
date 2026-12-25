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
import ../dtypes, ../values, ../scalars, ../ops, ../kernels, ../complexkernels, ../shapes, ../reshaping, ../concepts
import ../compat/[failing, single, rows, owners]
include ../compat/canfail

type
  Buffer = ref object
    ## The numbers: one seq of the dtype's own type. A complex number is two floats that follow
    ## each other, so a buffer is never complex: it is one of floats, twice as long.
    ## `frozen` is the read-only mark, on the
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
    dt: DType           # the buffer's own, or the complex dtype whose parts the buffer holds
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
  ## A buffer for `n` items of the dtype.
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
  of dtComplex64: result = Buffer(frozen: false, dtype: dtFloat32, f32: newSeq[float32](2 * n))
  of dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: newSeq[float64](2 * n))

proc fresh(buf: Buffer; shape: seq[int]): CpuArray =
  result = CpuArray(buf: buf, dt: buf.dtype, shape: shape, strides: rowStrides(shape), offset: 0, readOnly: false)

proc freshAs(buf: Buffer; dtype: DType; shape: seq[int]): CpuArray =
  ## The same, when the buffer may hold complex numbers.
  result = fresh(buf, shape)
  result.dt = dtype

# ---- The order a fresh answer lies in memory
#
# An elementwise operation can put its answer in memory in any order of the axes, and NumPy
# keeps the order its arguments have: the sum of two transposed arrays is a transposed array.
# So the loop reads its arguments straight through, and a sum of the answer adds in the order
# NumPy adds in, which is seen in the last bits of a variance.

proc swaps(outer, inner: int; strides: openArray[seq[int]]): int =
  ## NumPy's rule for two axes, one outside the other: 1 when the outer one goes inside, since
  ## it has the smaller stride, -1 when it stays, 0 when no array says (a stride of 0). When
  ## two arrays disagree it stays.
  result = 0
  var a = 0
  while a < strides.len:
    let so = abs(strides[a][outer])
    let si = abs(strides[a][inner])
    if so != 0 and si != 0:
      if si <= so: result = -1
      elif result == 0: result = 1
    a = a + 1

proc memoryOrder(shape: seq[int]; strides: openArray[seq[int]]): seq[int] =
  ## The axes from the largest stride to the smallest, for arrays read in one shape: the order
  ## of the loop, and of the answer. Empty when it is the reading order, the usual case.
  result = @[]
  let n = shape.len
  var moves = false
  var outer = 0
  while outer < n - 1 and not moves:
    if shape[outer] != 1:
      var inner = outer + 1
      while inner < n:
        if shape[inner] != 1 and swaps(outer, inner, strides) == 1: moves = true
        inner = inner + 1
    outer = outer + 1
  if not moves: return
  # innermost first: an axis moves inwards past every axis with a larger stride
  var order = newSeq[int](n)
  var k = 0
  while k < n:
    order[k] = n - 1 - k
    k = k + 1
  k = 1
  while k < n:
    let axis = order[k]
    var place = k
    var at = k - 1
    while at >= 0:
      let other = order[at]
      if shape[axis] != 1 and shape[other] != 1:
        let s = swaps(axis, other, strides)
        if s == -1: break
        if s == 1: place = at
      at = at - 1
    var m = k
    while m > place:
      order[m] = order[m - 1]
      m = m - 1
    order[place] = axis
    k = k + 1
  k = n - 1
  while k >= 0:
    result.add order[k]
    k = k - 1

proc reordered(s, order: seq[int]): seq[int] =
  ## A shape or strides with the axes in another order; as they are when the order is empty.
  if order.len == 0: return s
  result = newSeq[int](s.len)
  var k = 0
  while k < order.len:
    result[k] = s[order[k]]
    k = k + 1

proc fresh(buf: Buffer; shape, order: seq[int]): CpuArray =
  ## A buffer filled in the given order of the axes, as an array of that shape.
  result = fresh(buf, shape)
  if order.len > 0:
    let steps = rowStrides(reordered(shape, order))
    var k = 0
    while k < order.len:
      result.strides[order[k]] = steps[k]
      k = k + 1

# ---- A complex array as one of floats
#
# Strides and offsets count items, so in an array of complex numbers they count pairs of floats:
# the item at `i` is the floats at `2 * i` and `2 * i + 1`. The same buffer is also an array of
# floats, with one axis more, of length 2, for the two parts. An operation that treats the
# parts alike (a copy, a sum of two arrays, a write) is the one on floats, on that array.

proc asPairs(a: CpuArray): CpuArray =
  ## The array of floats a complex array is made of: its shape and an axis of length 2, last.
  result = CpuArray(buf: a.buf, dt: a.buf.dtype, shape: a.shape, strides: a.strides, offset: 2 * a.offset,
                    readOnly: a.readOnly)
  var k = 0
  while k < a.strides.len:
    result.strides[k] = 2 * a.strides[k]
    k = k + 1
  result.shape.add 2
  result.strides.add 1

proc fromPairs(a: CpuArray): CpuArray =
  ## The complex array that `asPairs` was given, from one whose last axis is a pair. An
  ## operation keeps it so: the axis with the smallest stride stays innermost.
  let n = a.shape.len - 1
  result = CpuArray(buf: a.buf, dt: complexDType(a.dt), shape: newSeq[int](n), strides: newSeq[int](n),
                    offset: a.offset div 2, readOnly: a.readOnly)
  var k = 0
  while k < n:
    result.shape[k] = a.shape[k]
    result.strides[k] = a.strides[k] div 2
    k = k + 1

proc withAxis(a: CpuArray): CpuArray =
  ## The array with an axis of length 1 at the end: a mask, beside an array of pairs.
  result = CpuArray(buf: a.buf, dt: a.dt, shape: a.shape, strides: a.strides, offset: a.offset, readOnly: a.readOnly)
  result.shape.add 1
  result.strides.add 0

proc part(a: CpuArray; which: int): CpuArray =
  ## The real parts (0) or the imaginary parts (1), where they are: a view that steps over the
  ## others, so writing into it writes into the complex array.
  result = asPairs(a)
  result.shape = a.shape
  result.strides.setLen(a.shape.len)
  result.offset = result.offset + which

# ---- Walking the items

proc walk2(result: var Walk; shape, xs: seq[int]; xo: int; ys: seq[int]; yo: int) =
  ## The walk over two arrays read in the same shape, with strides `xs` and `ys` and offsets
  ## `xo` and `yo`. The last axes are merged into one run for as long as, in both arrays, a step
  ## along an axis is exactly a whole run of the axes after it. (It fills a walk that exists:
  ## Nim's JavaScript backend copies an object that is returned.)
  if result.outer.len > 0:
    result.outer = @[]
    result.sx = @[]
    result.sy = @[]
    result.index = @[]
  result.i = xo
  result.j = yo
  result.n = 1
  result.si = 0
  result.sj = 0
  result.runs = 0
  result.started = false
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

proc walkInOrder(result: var Walk; a: CpuArray; order: seq[int]) =
  if order.len == 0:
    walk1(result, a)
    return
  let strides = reordered(a.strides, order)
  walk2(result, reordered(a.shape, order), strides, a.offset, strides, a.offset)

proc emptyWalk(): Walk =
  when defined(js): result.n = 1               # an object handed to `result` is copied there
  else:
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

# A complex number is read and written whole, as a `Number`. The buffers are of floats, and `i` counts
# pairs. `narrow` says whether the kernels round to a float32 on the way.

template complexTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtFloat32:
    const narrow {.inject.} = true
    template xnum(at: int): Number {.inject.} = number(float(x.f32[2 * at]), float(x.f32[2 * at + 1]))
    template ynum(at: int): Number {.inject.} = number(float(y.f32[2 * at]), float(y.f32[2 * at + 1]))
    template xre(at: int): float {.inject.} = float(x.f32[2 * at])
    template xim(at: int): float {.inject.} = float(x.f32[2 * at + 1])
    template yre(at: int): float {.inject.} = float(y.f32[2 * at])
    template yim(at: int): float {.inject.} = float(y.f32[2 * at + 1])
    template opair(at: int; re, im: float) {.inject.} =
      o.f32[2 * at] = single(re)
      o.f32[2 * at + 1] = single(im)
    template onum(at: int; v: Number) {.inject.} =
      o.f32[2 * at] = single(v.re)
      o.f32[2 * at + 1] = single(v.im)
    body
  of dtFloat64:
    const narrow {.inject.} = false
    template xnum(at: int): Number {.inject.} = number(x.f64[2 * at], x.f64[2 * at + 1])
    template ynum(at: int): Number {.inject.} = number(y.f64[2 * at], y.f64[2 * at + 1])
    template xre(at: int): float {.inject.} = x.f64[2 * at]
    template xim(at: int): float {.inject.} = x.f64[2 * at + 1]
    template yre(at: int): float {.inject.} = y.f64[2 * at]
    template yim(at: int): float {.inject.} = y.f64[2 * at + 1]
    template opair(at: int; re, im: float) {.inject.} =
      o.f64[2 * at] = re
      o.f64[2 * at + 1] = im
    template onum(at: int; v: Number) {.inject.} =
      o.f64[2 * at] = v.re
      o.f64[2 * at + 1] = v.im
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

template perPlain(op: BinaryOp; body: untyped) =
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
  of bMaximum:
    const theOp {.inject.} = bMaximum
    body
  of bMinimum:
    const theOp {.inject.} = bMinimum
    body
  else: discard

template perFloatMaths(op: BinaryOp; body: untyped) =
  case op
  of bPow:
    const theOp {.inject.} = bPow
    body
  of bAtan2:
    const theOp {.inject.} = bAtan2
    body
  of bHypot:
    const theOp {.inject.} = bHypot
    body
  of bLogaddexp:
    const theOp {.inject.} = bLogaddexp
    body
  of bCopysign:
    const theOp {.inject.} = bCopysign
    body
  else: discard

template perIntegerDivision(op: BinaryOp; body: untyped) =
  case op
  of bFloorDivide:
    const theOp {.inject.} = bFloorDivide
    body
  of bRemainder:
    const theOp {.inject.} = bRemainder
    body
  else: discard

template perIntegerBits(op: BinaryOp; body: untyped) =
  case op
  of bPow:
    const theOp {.inject.} = bPow
    body
  of bBitwiseAnd:
    const theOp {.inject.} = bBitwiseAnd
    body
  of bBitwiseOr:
    const theOp {.inject.} = bBitwiseOr
    body
  of bBitwiseXor:
    const theOp {.inject.} = bBitwiseXor
    body
  of bBitwiseLeftShift:
    const theOp {.inject.} = bBitwiseLeftShift
    body
  of bBitwiseRightShift:
    const theOp {.inject.} = bBitwiseRightShift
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
  of uRound:
    const theOp {.inject.} = uRound
    body
  else: discard

template perFloatTrigonometry(op: UnaryOp; body: untyped) =
  case op
  of uTan:
    const theOp {.inject.} = uTan
    body
  of uAsin:
    const theOp {.inject.} = uAsin
    body
  of uAcos:
    const theOp {.inject.} = uAcos
    body
  of uAtan:
    const theOp {.inject.} = uAtan
    body
  of uSinh:
    const theOp {.inject.} = uSinh
    body
  of uCosh:
    const theOp {.inject.} = uCosh
    body
  of uTanh:
    const theOp {.inject.} = uTanh
    body
  of uAsinh:
    const theOp {.inject.} = uAsinh
    body
  of uAcosh:
    const theOp {.inject.} = uAcosh
    body
  of uAtanh:
    const theOp {.inject.} = uAtanh
    body
  else: discard

template perFloatLogarithm(op: UnaryOp; body: untyped) =
  case op
  of uSign:
    const theOp {.inject.} = uSign
    body
  of uExpm1:
    const theOp {.inject.} = uExpm1
    body
  of uLog1p:
    const theOp {.inject.} = uLog1p
    body
  of uLog2:
    const theOp {.inject.} = uLog2
    body
  of uLog10:
    const theOp {.inject.} = uLog10
    body
  of uReciprocal:
    const theOp {.inject.} = uReciprocal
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
  of uRound:
    const theOp {.inject.} = uRound
    body
  of uSign:
    const theOp {.inject.} = uSign
    body
  of uBitwiseInvert:
    const theOp {.inject.} = uBitwiseInvert
    body
  else: discard

# Moving items without looking at them (a copy, a join, a choice): the same for every dtype,
# so the templates below only choose the seq. `move(dst, src)` copies one item from `x` to
# `o`; `choose(dst, first, i, j)` takes it from `x` at `i` or from `y` at `j`.

template moving(x, o: Buffer; body: untyped) =
  case x.dtype
  of dtBool:
    template move(dst, src: int) {.inject.} = o.b[dst] = x.b[src]
    body
  of dtInt8:
    template move(dst, src: int) {.inject.} = o.i8[dst] = x.i8[src]
    body
  of dtInt16:
    template move(dst, src: int) {.inject.} = o.i16[dst] = x.i16[src]
    body
  of dtInt32:
    template move(dst, src: int) {.inject.} = o.i32[dst] = x.i32[src]
    body
  of dtInt64:
    template move(dst, src: int) {.inject.} = o.i64[dst] = x.i64[src]
    body
  of dtUint8:
    template move(dst, src: int) {.inject.} = o.u8[dst] = x.u8[src]
    body
  of dtUint16:
    template move(dst, src: int) {.inject.} = o.u16[dst] = x.u16[src]
    body
  of dtUint32:
    template move(dst, src: int) {.inject.} = o.u32[dst] = x.u32[src]
    body
  of dtUint64:
    template move(dst, src: int) {.inject.} = o.u64[dst] = x.u64[src]
    body
  of dtFloat32:
    template move(dst, src: int) {.inject.} = o.f32[dst] = x.f32[src]
    body
  of dtFloat64:
    template move(dst, src: int) {.inject.} = o.f64[dst] = x.f64[src]
    body
  of dtComplex64, dtComplex128: discard

template choosing(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtBool:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.b[dst] = (if first: x.b[i] else: y.b[j])
    body
  of dtInt8:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.i8[dst] = (if first: x.i8[i] else: y.i8[j])
    body
  of dtInt16:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.i16[dst] = (if first: x.i16[i] else: y.i16[j])
    body
  of dtInt32:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.i32[dst] = (if first: x.i32[i] else: y.i32[j])
    body
  of dtInt64:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.i64[dst] = (if first: x.i64[i] else: y.i64[j])
    body
  of dtUint8:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.u8[dst] = (if first: x.u8[i] else: y.u8[j])
    body
  of dtUint16:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.u16[dst] = (if first: x.u16[i] else: y.u16[j])
    body
  of dtUint32:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.u32[dst] = (if first: x.u32[i] else: y.u32[j])
    body
  of dtUint64:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.u64[dst] = (if first: x.u64[i] else: y.u64[j])
    body
  of dtFloat32:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.f32[dst] = (if first: x.f32[i] else: y.f32[j])
    body
  of dtFloat64:
    template choose(dst: int; first: bool; i, j: int) {.inject.} =
      o.f64[dst] = (if first: x.f64[i] else: y.f64[j])
    body
  of dtComplex64, dtComplex128: discard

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
  result = CpuArray(buf: Buffer(frozen: false, dtype: dtFloat64, f64: @[]), dt: dtFloat64, shape: @[0],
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
    result.f = values(asPairs(a)).f
    return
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
  of dkComplex: discard

# ---- Numbers carried over as they are

proc checkRun(w: Walk; xlen, ylen: int; zlen: int = 0; k: int = 0) {.canFail.} =
  ## The check that stands in place of one for each item: the two ends of a run, in each row.
  ## It is made in every build. Only a mistake in the strides of a view could make it fail.
  if not staysInside(xlen, w.i, w.n, w.si) or not staysInside(ylen, w.j, w.n, w.sj) or
      (zlen > 0 and not staysInside(zlen, k, w.n, 1)):
    fail("a loop would leave the numbers of its array: a mistake of nimarray's, please report it")

when not defined(nimony):
  {.push checks: off.}

proc rowsCarried[T](w: var Walk; z, x: Row[T]; zlen, xlen: int) {.noinline, canFail.} =
  while nextRun(w):
    checkRun(w, zlen, xlen)
    var i = w.i
    var j = w.j
    let si = w.si
    let sj = w.sj
    var k = 0
    let n = w.n
    while k < n:
      z[i] = x[j]
      i = i + si
      j = j + sj
      k = k + 1

when not defined(nimony):
  {.pop.}

proc carried[T](w: var Walk; z: var seq[T]; x: seq[T]) {.canFail.} =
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

proc floatQuestion(op: UnaryOp; w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    if op == uIsnan:
      pairs(w): o.b[k] = xget(i) != xget(i)
    elif op == uIsinf:
      pairs(w): o.b[k] = askFloat(uIsinf, xget(i))
    elif op == uSignbit:
      pairs(w): o.b[k] = askFloat(uSignbit, xget(i))
    else:
      pairs(w): o.b[k] = xget(i) - xget(i) == 0.0

proc floatFunction(op: UnaryOp; w: var Walk; x, o: Buffer) =
  floatTrio(x, x, o):
    perFloatFunction(op):
      pairs(w): oput(k, unaryFloat(theOp, xget(i)))

proc floatTrigonometry(op: UnaryOp; w: var Walk; x, o: Buffer) =
  floatTrio(x, x, o):
    perFloatTrigonometry(op):
      pairs(w): oput(k, unaryFloat(theOp, xget(i)))

proc floatLogarithm(op: UnaryOp; w: var Walk; x, o: Buffer) =
  floatTrio(x, x, o):
    perFloatLogarithm(op):
      pairs(w): oput(k, unaryFloat(theOp, xget(i)))

proc copyInOrder(a: CpuArray): CpuArray {.canFail.} =
  ## A copy that lies in memory as `a` does, where `copy` puts the items in reading order: the
  ## answer of an operation that changes nothing.
  let order = memoryOrder(a.shape, [a.strides])
  if order.len == 0: return copy(a)
  let straight = CpuArray(buf: a.buf, dt: a.dt, shape: reordered(a.shape, order), strides: reordered(a.strides, order),
                          offset: a.offset, readOnly: a.readOnly)
  result = fresh(copy(straight).buf, a.shape, order)
  result.dt = a.dt

proc complexQuestion(op: UnaryOp; w: var Walk; x, o: Buffer) =
  complexTrio(x, x, x):
    pairs(w): o.b[k] = askComplex(op, xnum(i))

proc complexToBool(w: var Walk; x, o: Buffer) =
  complexTrio(x, x, x):
    pairs(w):
      let z = xnum(i)
      o.b[k] = z.re != 0.0 or z.im != 0.0

proc complexModulus(w: var Walk; x, o: Buffer) =
  complexTrio(x, x, x):
    floatOut(o):
      pairs(w): put(k, modulus(xre(i), xim(i), narrow))

proc complexFunction(op: UnaryOp; w: var Walk; x, o: Buffer) =
  # the operation is chosen again for each item: next to an `exp` it costs nothing
  complexTrio(x, x, o):
    pairs(w):
      let z = unaryComplex(op, xnum(i), narrow)
      onum(k, z)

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
  ## (`floatTrio`), then by the operation (`perFloatFunction`).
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
  let o = newBuffer(resultDType(op, x.dtype), size(a.shape))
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
    else: floatFunction(op, w, x, o)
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
  result = fresh(o, a.shape, order)

# The plain operations (`isPlain`: + - * / and the larger or the smaller of two) have loops over
# plain rows (decision 0054): the rows are taken out of their buffers once, the two ends of each
# run are checked before it starts, and there is no check inside, so that a C compiler can do
# several items at a time. There are three, by where the answer goes. Written over an operand, a
# loop names that row once: with the same row under two names gcc has to suppose that writing an
# item changes the next one read, and does them one by one.

type Plain = concept
  ## A type of numbers that has the plain operations: `kernels.nim` has them for every dtype.
  proc plain(op: BinaryOp; a, b: Self): Self

when not defined(nimony):
  {.push checks: off.}

proc rowsInto[T: Plain](op: BinaryOp; w: var Walk; z, x, y: Row[T]; zlen, xlen, ylen: int) {.noinline, canFail.} =
  ## Into new numbers, `z`, from the first to the last.
  perPlain(op):
    var k = 0
    while nextRun(w):
      checkRun(w, xlen, ylen, zlen, k)
      var i = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = k + w.n
      while k < last:
        z[k] = plain(theOp, x[i], y[j])
        i = i + si
        j = j + sj
        k = k + 1

proc rowsOverFirst[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the first array's numbers.
  perPlain(op):
    var k = 0
    while nextRun(w):
      checkRun(w, xlen, ylen)
      var i = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = k + w.n
      while k < last:
        x[i] = plain(theOp, x[i], y[j])
        i = i + si
        j = j + sj
        k = k + 1

proc rowsOverSecond[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the second array's.
  perPlain(op):
    var k = 0
    while nextRun(w):
      checkRun(w, xlen, ylen)
      var i = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = k + w.n
      while k < last:
        y[j] = plain(theOp, x[i], y[j])
        i = i + si
        j = j + sj
        k = k + 1

when not defined(nimony):
  {.pop.}

proc arithmetic[T: Plain](op: BinaryOp; w: var Walk; place: Place; z: var seq[T]; x, y: seq[T]) {.canFail.} =
  ## `z` is where the answer goes: new numbers, or `x` or `y` again.
  if w.runs <= 0: return
  case place
  of onNew: rowsInto(op, w, rowToWrite(z), rowOf(x), rowOf(y), z.len, x.len, y.len)
  of onFirst: rowsOverFirst(op, w, rowToWrite(z), rowOf(y), z.len, y.len)
  of onSecond: rowsOverSecond(op, w, rowOf(x), rowToWrite(z), x.len, z.len)

proc arithmetic(op: BinaryOp; w: var Walk; place: Place; x, y, o: Buffer) {.canFail.} =
  case x.dtype
  of dtInt8: arithmetic(op, w, place, o.i8, x.i8, y.i8)
  of dtInt16: arithmetic(op, w, place, o.i16, x.i16, y.i16)
  of dtInt32: arithmetic(op, w, place, o.i32, x.i32, y.i32)
  of dtInt64: arithmetic(op, w, place, o.i64, x.i64, y.i64)
  of dtUint8: arithmetic(op, w, place, o.u8, x.u8, y.u8)
  of dtUint16: arithmetic(op, w, place, o.u16, x.u16, y.u16)
  of dtUint32: arithmetic(op, w, place, o.u32, x.u32, y.u32)
  of dtUint64: arithmetic(op, w, place, o.u64, x.u64, y.u64)
  of dtFloat32: arithmetic(op, w, place, o.f32, x.f32, y.f32)
  of dtFloat64: arithmetic(op, w, place, o.f64, x.f64, y.f64)
  of dtBool, dtComplex64, dtComplex128: discard

# The others: one procedure per family, so that each stays small. A JavaScript engine does not
# optimise a function of thousands of lines, and one procedure with every loop of `binary` was ten
# times slower there than these (the post *The reference CPU backend* measures it).

proc floatMaths(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, o):
    perFloatMaths(op):
      pairs(w): oput(k, binaryFloat(theOp, xget(i), yget(j)))

proc floatDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  ## The three whose steps depend on the width of the numbers (`kernels.nim`).
  let narrow = x.dtype == dtFloat32
  floatTrio(x, y, o):
    if op == bFloorDivide:
      pairs(w): oput(k, floorDivideFloat(xget(i), yget(j), narrow))
    elif op == bRemainder:
      pairs(w): oput(k, remainderFloat(xget(i), yget(j), narrow))
    else:
      pairs(w): oput(k, nextAfterFloat(xget(i), yget(j), narrow))

proc signedDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))

proc signedBits(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, o):
    perIntegerBits(op):
      pairs(w): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))

proc anyNegative(w: var Walk; x, y: Buffer): bool =
  ## Whether the second array has a number below zero: an exponent that integers refuse.
  var found = false
  signedTrio(x, y, x):
    pairs(w):
      if yget(j) < 0'i64: found = true
  result = found

proc unsignedDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  unsignedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w): oput(k, binaryUnsigned(theOp, xget(i), yget(j), nbits))

proc unsignedBits(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  unsignedTrio(x, y, o):
    perIntegerBits(op):
      pairs(w): oput(k, binaryUnsigned(theOp, xget(i), yget(j), nbits))

proc logic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  case op
  of bLogicalAnd, bBitwiseAnd, bMinimum:
    pairs(w): o.b[k] = x.b[i] and y.b[j]
  of bLogicalXor, bBitwiseXor:
    pairs(w): o.b[k] = x.b[i] != y.b[j]
  of bLogicalOr, bBitwiseOr, bMaximum:
    pairs(w): o.b[k] = x.b[i] or y.b[j]
  of bEqual:
    pairs(w): o.b[k] = x.b[i] == y.b[j]
  of bLess:
    pairs(w): o.b[k] = not x.b[i] and y.b[j]      # false is less than true
  of bLessEqual:
    pairs(w): o.b[k] = not x.b[i] or y.b[j]
  else: discard

proc floatComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    elif op == bLess:
      pairs(w): o.b[k] = xget(i) < yget(j)
    else:
      pairs(w): o.b[k] = xget(i) <= yget(j)

proc signedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    elif op == bLess:
      pairs(w): o.b[k] = xget(i) < yget(j)
    else:
      pairs(w): o.b[k] = xget(i) <= yget(j)

proc unsignedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  unsignedTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    elif op == bLess:
      pairs(w): o.b[k] = xget(i) < yget(j)
    else:
      pairs(w): o.b[k] = xget(i) <= yget(j)

proc complexArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  complexTrio(x, y, o):
    if op == bMultiply:
      pairs(w):
        let ar = xre(i)
        let ai = xim(i)
        let br = yre(j)
        let bi = yim(j)
        opair(k, productRe(ar, ai, br, bi, narrow), productIm(ar, ai, br, bi, narrow))
    elif op == bDivide:
      pairs(w):
        let z = quotient(xnum(i), ynum(j), narrow)
        onum(k, z)
    else:
      pairs(w):
        let z = power(xnum(i), ynum(j), narrow)
        onum(k, z)

proc complexEqual(w: var Walk; x, y, o: Buffer) =
  complexTrio(x, y, x):
    pairs(w): o.b[k] = xnum(i).re == ynum(j).re and xnum(i).im == ynum(j).im

proc floatsToComplex(w: var Walk; x, y, o: Buffer) =
  ## The real parts from `x`, the imaginary parts from `y`.
  floatTrio(x, y, o):
    pairs(w):
      oput(2 * k, xget(i))
      oput(2 * k + 1, yget(j))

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

proc isFree(a: CpuArray): bool =
  ## Whether nobody else can see the array's numbers change: one owner for the array, one for the
  ## numbers (a view is another), and neither is read-only.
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

proc binaryOver*(op: BinaryOp; a, b: CpuArray; first, second: bool; place: var Place): CpuArray {.canFail.} =
  ## `binary`, whose answer may be written over an operand. `first` and `second` say whether
  ## whoever asks is about to drop `a` or `b`; the backend sees for itself whether anybody else
  ## holds the numbers, and whether they have the dtype, the shape and the order of the answer.
  ## `place` says what it did. Nothing is written before every check has passed.
  ##
  ## ```nim
  ## import nimarray/backends/cpu, nimarray/ops
  ## let a = asarray(@[1.0, 2.0])
  ## var place = onFirst
  ## echo asarray(binaryOver(bAdd, own(a, CpuArray), own(a, CpuArray), false, false, place)), " ", place
  ## ```
  ## ```text
  ## [2.0, 4.0] onNew
  ## ```
  if dtype(a) != dtype(b):
    fail(name(op) & " of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  if not supports(op, dtype(a)): fail(refusal(name(op), dtype(a)))
  if isComplex(a.dt) and (op == bAdd or op == bSubtract):
    discard broadcastShapes(a.shape, b.shape)
    place = onNew
    return fromPairs(binaryOver(op, asPairs(a), asPairs(b), false, false, place))
  # asked before `x` and `y` below hold the numbers too
  let isQuick = isPlain(op, dtype(a))
  let overFirst = isQuick and first and isFree(a)
  let overSecond = isQuick and second and isFree(b)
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
      var ahead = w                          # the same walk, taken once before to look
      if anyNegative(ahead, x, y): fail(negativePower)
      signedBits(op, w, x, y, o)
    else: signedDivision(op, w, x, y, o)
  of dkUnsigned:
    if isComparison(op): unsignedComparison(op, w, x, y, o)
    elif isBitwise(op) or op == bPow: unsignedBits(op, w, x, y, o)
    else: unsignedDivision(op, w, x, y, o)
  of dkBool: logic(op, w, x, y, o)
  of dkComplex:
    if op == bEqual: complexEqual(w, x, y, o)
    else: complexArithmetic(op, w, x, y, o)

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

proc floatToFloat(w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    floatOut(o):
      pairs(w): put(k, xget(i))

proc floatToBool(w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    pairs(w): o.b[k] = xget(i) != 0.0          # a NaN is not zero: true

proc floatToSigned(w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    signedOut(o):
      pairs(w): put(k, floatToSigned(xget(i), obits))

proc floatToUnsigned(w: var Walk; x, o: Buffer) =
  floatTrio(x, x, x):
    unsignedOut(o):
      pairs(w): put(k, floatToUnsigned(xget(i), obits))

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
    let zero = freshAs(newBuffer(parts, 1), parts, @[])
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
  ## import nimarray/backends/cpu, nimarray/ops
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

# ---- Filled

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
  let o = newBuffer(dtype, n)
  let width = (if isComplex(dtype): 2 else: 1)
  if isComplex(dtype) and n > 0: putNumber(o, 0, v)
  elif n > 0:
    case o.dtype
    of dtBool: o.b[0] = v.i != 0'i64
    of dtInt8: o.i8[0] = int8(v.i)
    of dtInt16: o.i16[0] = int16(v.i)
    of dtInt32: o.i32[0] = int32(v.i)
    of dtInt64: o.i64[0] = v.i
    of dtUint8: o.u8[0] = uint8(v.u)
    of dtUint16: o.u16[0] = uint16(v.u)
    of dtUint32: o.u32[0] = uint32(v.u)
    of dtUint64: o.u64[0] = v.u
    of dtFloat32: o.f32[0] = single(v.f)
    of dtFloat64: o.f64[0] = v.f
    of dtComplex64, dtComplex128: discard
  # new numbers are zeros already
  let isZero = v.i == 0'i64 and v.u == 0'u64 and v.f == 0.0 and 1.0 / v.f > 0.0 and v.im == 0.0 and 1.0 / v.im > 0.0
  if n > 0 and not isZero:
    var k = width
    moving(o, o):
      while k < n * width:
        move(k, k - width)
        k = k + 1
  a = freshAs(o, dtype, shape)

# ---- Chosen

proc select*(c, a, b: CpuArray): CpuArray {.canFail.} =
  ## For each item, the one of `a` where `c` is true and the one of `b` where it is false:
  ## what `where` asks for. `c` holds bools, `a` and `b` have one dtype, and the three shapes
  ## broadcast. The condition is first read into one block, in the order of the answer, so that
  ## the loop walks two arrays, as every other loop here.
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
  let cond = copy(CpuArray(buf: c.buf, dt: c.dt, shape: inOrder, strides: reordered(cs, order), offset: c.offset, readOnly: true)).buf
  var w = emptyWalk()
  walk2(w, inOrder, reordered(xs, order), a.offset, reordered(ys, order), b.offset)
  let x = a.buf
  let y = b.buf
  let o = newBuffer(x.dtype, size(shape))
  choosing(x, y, o):
    pairs(w): choose(k, cond.b[k], i, j)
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
  let cond = copy(CpuArray(buf: mask.buf, dt: mask.dt, shape: a.shape, strides: ms, offset: mask.offset, readOnly: true)).buf
  var source = b
  source.shape = a.shape
  source.strides = ys
  if sharesMemory(a, b): source = copy(source)
  let x = source.buf
  let o = a.buf
  var w = emptyWalk()
  walk2(w, a.shape, a.strides, a.offset, source.strides, source.offset)
  moving(x, o):
    pairs(w):
      if cond.b[k]: move(i, j)

# ---- Reduced
#
# A reduction folds some axes away. For most of them the order does not matter. For a sum of
# floats it does, to the last bit, and NumPy's order is not the reading order. It walks the
# array as it lies in memory, the axis with the smallest stride innermost; where the
# innermost run is folded whole it adds the run in pairs (`pairwiseSum`); and where the runs
# that are folded together do not continue each other in memory, it first gathers them in a
# row, up to 8192 items at a time, and adds that row in pairs. `foldPlan` walks the same way, so
# the sums have NumPy's bits, also through a view (the post *The first thirty functions*
# tells how the rule was found, and checks it on thousands of views).

const gatherLimit = 8192
  # how many items NumPy's iterator gathers in a row at most: the size of its buffer

type
  Gather = object
    ## The folded runs gathered in a row: where the items of one block are from where the walk
    ## stops (`core`), and how many blocks follow each other (`rows`, each `rowStep` further),
    ## of which `chunk` at a time make a row. No gathering: `core` is empty.
    core: seq[int]
    rows, rowStep, chunk: int

proc foldPlan(w: var Walk; a: CpuArray; reduced: seq[bool]; gather: bool; g: var Gather; os: var seq[int]) =
  ## The walk of a reduction: `i` is the position in the array's buffer and `j` in the answer,
  ## which is one block with the axes that are kept, in the order they have in the array's
  ## memory: `os` gets the answer's stride along each axis of the array. A run whose step in the
  ## answer (`sj`) is 0 is folded into one item. With `gather`, when folded runs make a row,
  ## the walk stops once per group of rows and `g` says where their items are from there.
  let n = a.shape.len
  g = Gather(core: @[], rows: 1, rowStep: 0, chunk: 1)
  os = newSeq[int](n)
  var strides = a.strides
  var k = 0
  while k < n:
    if a.shape[k] == 1: strides[k] = 0     # an axis of one item steps nowhere
    k = k + 1
  # the order of the axes, innermost first: the reading order, then (NumPy's rule) an axis
  # moves inwards past every axis with a larger stride
  var order = newSeq[int](n)
  k = 0
  while k < n:
    order[k] = n - 1 - k
    k = k + 1
  var outer = 1
  while outer < n:
    let axis = order[outer]
    let mine = abs(strides[axis])
    var place = outer
    var inner = outer - 1
    while inner >= 0:
      let theirs = abs(strides[order[inner]])
      if mine != 0 and theirs != 0:
        if theirs <= mine: break
        place = inner
      inner = inner - 1
    var m = outer
    while m > place:
      order[m] = order[m - 1]
      m = m - 1
    order[place] = axis
    outer = outer + 1
  var step = 1
  k = 0
  while k < n:
    let axis = order[k]
    if not reduced[axis] and a.shape[axis] != 1:
      os[axis] = step
      step = step * a.shape[axis]
    k = k + 1
  # neighbours that continue each other, in the array and in the answer, become one run
  var lens: seq[int] = @[]
  var sis: seq[int] = @[]
  var sos: seq[int] = @[]
  k = 0
  while k < n:
    let axis = order[k]
    let length = a.shape[axis]
    let si = strides[axis]
    let so = os[axis]
    var merged = false
    if lens.len > 0:
      let c = lens.len - 1
      let n0 = lens[c]
      let fitsIn = (n0 == 1 and sis[c] == 0) or (length == 1 and si == 0) or sis[c] * n0 == si
      let fitsOut = (n0 == 1 and sos[c] == 0) or (length == 1 and so == 0) or sos[c] * n0 == so
      if fitsIn and fitsOut:
        lens[c] = n0 * length
        if sis[c] == 0: sis[c] = si
        if sos[c] == 0: sos[c] = so
        merged = true
    if not merged:
      lens.add length
      sis.add si
      sos.add so
    k = k + 1
  if lens.len == 0:
    lens.add 1
    sis.add 0
    sos.add 0
  # the folded runs that are gathered in a row: the innermost ones, while the row is short
  var gathered = 1
  var chunked = 0                          # 1 when the next axis is gathered a part at a time
  if gather and sos[0] == 0:
    var total = lens[0]
    while gathered < lens.len and sos[gathered] == 0 and total * lens[gathered] <= gatherLimit:
      total = total * lens[gathered]
      gathered = gathered + 1
    if gathered < lens.len and sos[gathered] == 0 and gatherLimit div total > 1:
      # the next axis does not fit whole: as many of its blocks as fit make a row
      chunked = 1
      g.rows = lens[gathered]
      g.rowStep = sis[gathered]
      g.chunk = gatherLimit div total
  w = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: a.offset, j: 0, n: lens[0], si: sis[0],
           sj: sos[0], runs: 1, started: false)
  if gathered > 1 or chunked == 1:
    g.core = @[0]
    k = gathered - 1
    while k >= 0:                          # the outermost of them first: reading order
      var next: seq[int] = @[]
      for base in g.core:
        var m = 0
        while m < lens[k]:
          next.add base + m * sis[k]
          m = m + 1
      g.core = next
      k = k - 1
    w.n = 1
    w.si = 0
    w.sj = 0
  k = lens.len - 1
  while k >= gathered + chunked:
    w.outer.add lens[k]
    w.sx.add sis[k]
    w.sy.add sos[k]
    w.index.add 0
    w.runs = w.runs * lens[k]
    k = k - 1

proc floatSum(w: var Walk; g: Gather; x: Buffer; acc: var seq[float]) =
  let single = x.dtype == dtFloat32
  let span = g.core.len
  var wide = newSeq[float](if span > 0: span * min(g.chunk, g.rows) elif single: w.n else: 0)
  while nextRun(w):
    if span > 0:
      # folded runs that do not continue each other: gathered in a row, added in pairs
      var row = 0
      while row < g.rows:
        let rows = min(g.chunk, g.rows - row)
        var at = 0
        var t = 0
        while t < rows:
          let start = w.i + (row + t) * g.rowStep
          var k = 0
          if single:
            while k < span:
              wide[at] = float(x.f32[start + g.core[k]])
              at = at + 1
              k = k + 1
          else:
            while k < span:
              wide[at] = x.f64[start + g.core[k]]
              at = at + 1
              k = k + 1
          t = t + 1
        let s = pairwiseSum(wide, 0, 1, at, single)
        acc[w.j] = (if single: toSingle(acc[w.j] + s) else: acc[w.j] + s)
        row = row + rows
    elif w.sj == 0:
      # a run folded into one item: added in pairs
      if single:
        var k = 0
        while k < w.n:
          wide[k] = float(x.f32[w.i + k * w.si])
          k = k + 1
        acc[w.j] = toSingle(acc[w.j] + pairwiseSum(wide, 0, 1, w.n, true))
      else:
        acc[w.j] = acc[w.j] + pairwiseSum(x.f64, w.i, w.si, w.n, false)
    else:
      # each item of the run goes to its own item of the answer
      var k = 0
      if single:
        while k < w.n:
          acc[w.j + k * w.sj] = toSingle(acc[w.j + k * w.sj] + float(x.f32[w.i + k * w.si]))
          k = k + 1
      else:
        while k < w.n:
          acc[w.j + k * w.sj] = acc[w.j + k * w.sj] + x.f64[w.i + k * w.si]
          k = k + 1

proc floatFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[float]) =
  let single = x.dtype == dtFloat32
  floatTrio(x, x, x):
    case op
    of rProd:
      if single:
        pairs(w): acc[j] = toSingle(acc[j] * xget(i))
      else:
        pairs(w): acc[j] = acc[j] * xget(i)
    of rMax:
      pairs(w): acc[j] = binaryFloat(bMaximum, acc[j], xget(i))
    of rMin:
      pairs(w): acc[j] = binaryFloat(bMinimum, acc[j], xget(i))
    else: discard

proc floatTruth(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) =
  floatTrio(x, x, x):
    if op == rAny:
      pairs(w):
        if xget(i) != 0.0: acc[j] = 1'i64
    else:
      pairs(w):
        if xget(i) == 0.0: acc[j] = 0'i64

proc signedFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) =
  signedTrio(x, x, x):
    case op
    of rSum:
      pairs(w): acc[j] = acc[j] +% xget(i)
    of rProd:
      pairs(w): acc[j] = acc[j] *% xget(i)
    of rMax:
      pairs(w):
        if xget(i) > acc[j]: acc[j] = xget(i)
    of rMin:
      pairs(w):
        if xget(i) < acc[j]: acc[j] = xget(i)
    of rAny:
      pairs(w):
        if xget(i) != 0'i64: acc[j] = 1'i64
    of rAll:
      pairs(w):
        if xget(i) == 0'i64: acc[j] = 0'i64

proc unsignedFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[uint64]) =
  unsignedTrio(x, x, x):
    case op
    of rSum:
      pairs(w): acc[j] = acc[j] + xget(i)
    of rProd:
      pairs(w): acc[j] = acc[j] * xget(i)
    of rMax:
      pairs(w):
        if xget(i) > acc[j]: acc[j] = xget(i)
    of rMin:
      pairs(w):
        if xget(i) < acc[j]: acc[j] = xget(i)
    else: discard

proc unsignedTruth(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) =
  unsignedTrio(x, x, x):
    if op == rAny:
      pairs(w):
        if xget(i) != 0'u64: acc[j] = 1'i64
    else:
      pairs(w):
        if xget(i) == 0'u64: acc[j] = 0'i64

proc boolFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) =
  case op
  of rSum:
    pairs(w):
      if x.b[i]: acc[j] = acc[j] + 1'i64
  of rAny, rMax:
    pairs(w):
      if x.b[i]: acc[j] = 1'i64
  of rProd, rAll, rMin:
    pairs(w):
      if not x.b[i]: acc[j] = 0'i64

proc filledFloats(n: int; v: float): seq[float] =
  result = newSeq[float](n)
  var k = 0
  while k < n:
    result[k] = v
    k = k + 1

proc filledInts(n: int; v: int64): seq[int64] =
  result = newSeq[int64](n)
  var k = 0
  while k < n:
    result[k] = v
    k = k + 1

proc filledUints(n: int; v: uint64): seq[uint64] =
  result = newSeq[uint64](n)
  var k = 0
  while k < n:
    result[k] = v
    k = k + 1

proc complexSum(w: var Walk; g: Gather; x: Buffer; acc: var seq[float]) =
  ## `floatSum`, for numbers of two parts: the same runs in the same order, each added by
  ## `pairwiseComplexSum`. The runs are first gathered in a row, whatever they are.
  let span = g.core.len
  let longest = (if span > 0: span * min(g.chunk, g.rows) else: w.n)
  var row = newSeq[float](2 * longest)
  complexTrio(x, x, x):
    template into(at: int; re, im: float) =
      acc[2 * at] = plus(acc[2 * at], re, narrow)
      acc[2 * at + 1] = plus(acc[2 * at + 1], im, narrow)
    while nextRun(w):
      if w.sj == 0:
        var done = 0
        while done < g.rows:
          let rows = min(g.chunk, g.rows - done)
          var n = 0
          var t = 0
          while t < rows:
            let start = w.i + (done + t) * g.rowStep
            var k = 0
            while k < (if span > 0: span else: w.n):
              let p = start + (if span > 0: g.core[k] else: k * w.si)
              row[2 * n] = xre(p)
              row[2 * n + 1] = xim(p)
              n = n + 1
              k = k + 1
            t = t + 1
          let total = pairwiseComplexSum(row, 0, 2, n, narrow)
          into(w.j, total.re, total.im)
          done = done + rows
      else:
        var k = 0
        while k < w.n:
          let p = w.i + k * w.si
          into(w.j + k * w.sj, xre(p), xim(p))
          k = k + 1

proc complexProduct(w: var Walk; x: Buffer; acc: var seq[float]) =
  complexTrio(x, x, x):
    pairs(w):
      let z = product(number(acc[2 * j], acc[2 * j + 1]), xnum(i), narrow)
      acc[2 * j] = z.re
      acc[2 * j + 1] = z.im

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
  var v = emptyValues(resultDType(op, a.dt), shape)
  var w = emptyWalk()
  var g = Gather(core: @[], rows: 1, rowStep: 0, chunk: 1)
  var steps: seq[int] = @[]                # the answer's strides, along the axes of `a`
  if size(a.shape) > 0: foldPlan(w, a, reduced, op == rSum and (isRealFloat(a.dt) or isComplex(a.dt)), g, steps)
  let truth = op == rAny or op == rAll
  let start = (if op == rProd or op == rAll: 1 else: 0)
  if truth: v.i = filledInts(n, int64(start))
  case kind(a.dt)
  of dkFloat:
    if truth: floatTruth(op, w, x, v.i)
    else:
      let infinity = 1.0 / 0.0
      v.f = filledFloats(n, (if op == rMax: -infinity elif op == rMin: infinity else: float(start)))
      if op == rSum: floatSum(w, g, x, v.f)
      else: floatFold(op, w, x, v.f)
  of dkSigned:
    if not truth:
      v.i = filledInts(n, (if op == rMax: low(int64) elif op == rMin: high(int64) else: int64(start)))
    signedFold(op, w, x, v.i)
  of dkUnsigned:
    if truth: unsignedTruth(op, w, x, v.i)
    else:
      v.u = filledUints(n, (if op == rMin: high(uint64) else: uint64(start)))
      unsignedFold(op, w, x, v.u)
  of dkBool:
    if not truth: v.i = filledInts(n, (if op == rProd or op == rMin: 1'i64 else: 0'i64))
    boolFold(op, w, x, v.i)
  of dkComplex:
    v.f = newSeq[float](2 * n)
    if op == rSum: complexSum(w, g, x, v.f)
    else:
      var k = 0
      while k < n:
        v.f[2 * k] = 1.0
        k = k + 1
      complexProduct(w, x, v.f)
  result = emptyCpuArray()
  load(result, v)
  var kept = 0
  var k = 0
  while k < steps.len:
    if not reduced[k]: result.strides[kept] = steps[k]
    if keepdims or not reduced[k]: kept = kept + 1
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
  let x = a.buf
  var v = emptyValues(resultDType(op, a.dt), moved.shape)
  var w = emptyWalk()
  walk1(w, moved)
  let sums = op == rSum
  case kind(a.dt)
  of dkFloat:
    let single = x.dtype == dtFloat32
    v.f = newSeq[float](n)
    var run = 0.0
    floatTrio(x, x, x):
      pairs(w):
        if k mod lane == 0: run = (if sums: 0.0 else: 1.0)
        if sums: run = run + xget(i)
        else: run = run * xget(i)
        if single: run = toSingle(run)
        v.f[k] = run
  of dkSigned:
    v.i = newSeq[int64](n)
    var run = 0'i64
    signedTrio(x, x, x):
      pairs(w):
        if k mod lane == 0: run = (if sums: 0'i64 else: 1'i64)
        if sums: run = run +% xget(i)
        else: run = run *% xget(i)
        v.i[k] = run
  of dkUnsigned:
    v.u = newSeq[uint64](n)
    var run = 0'u64
    unsignedTrio(x, x, x):
      pairs(w):
        if k mod lane == 0: run = (if sums: 0'u64 else: 1'u64)
        if sums: run = run + xget(i)
        else: run = run * xget(i)
        v.u[k] = run
  of dkBool:
    v.i = newSeq[int64](n)
    var run = 0'i64
    pairs(w):
      if k mod lane == 0: run = (if sums: 0'i64 else: 1'i64)
      if sums:
        if x.b[i]: run = run + 1'i64
      elif not x.b[i]: run = 0'i64
      v.i[k] = run
  of dkComplex:
    v.f = newSeq[float](2 * n)
    var run = number(0.0, 0.0)
    complexTrio(x, x, x):
      pairs(w):
        if k mod lane == 0: run = number((if sums: 0.0 else: 1.0), 0.0)
        run = binaryComplex((if sums: bAdd else: bMultiply), run, xnum(i), narrow)
        v.f[2 * k] = run.re
        v.f[2 * k + 1] = run.im
  result = emptyCpuArray()
  load(result, v)
  result = permute(result, axisBack(nd, ax))

# ---- Joined and taken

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

proc joinedOrder(parts: seq[CpuArray]): seq[int] =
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
    walk2(w, p.shape, p.strides, p.offset, result.strides, start * result.strides[ax])
    let x = p.buf
    moving(x, o):
      pairs(w): move(j, i)
    start = start + p.shape[ax]

proc wholeNumbers(a: CpuArray; what: string): seq[int] {.canFail.} =
  ## The items of an array of integers as Nim ints, in reading order.
  let v = values(a)
  result = @[]
  case kind(v.dtype)
  of dkSigned:
    for e in v.i: result.add int(e)
  of dkUnsigned:
    for e in v.u:
      if e > uint64(high(int)): fail(what & " of " & $e & " is too large")
      result.add int(e)
  of dkBool, dkFloat, dkComplex:
    fail(what & " is a whole number, and this array holds " & name(v.dtype))

proc take*(a, indices: CpuArray; axis: int): CpuArray {.canFail.} =
  ## The items at the indices along an axis, in a new array: the standard's `take`. The
  ## indices are an array of integers of any shape (the standard asks for one axis; NumPy
  ## takes any), and a negative one counts from the end.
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
  var at = wholeNumbers(indices, "an index")
  let length = a.shape[ax]
  var k = 0
  while k < at.len:
    let asked = at[k]
    if at[k] < 0: at[k] = at[k] + length
    if at[k] < 0 or at[k] >= length:
      fail("index " & $asked & " is out of range on an axis of length " & $length)
    at[k] = at[k] * a.strides[ax]
    k = k + 1
  let shape = takeShape(a.shape, indices.shape, ax)
  let before = offsets(a.shape, a.strides, 0, ax)
  let after = offsets(a.shape, a.strides, ax + 1, a.shape.len)
  let x = a.buf
  let o = newBuffer(x.dtype, size(shape))
  k = 0
  moving(x, o):
    for p in before:
      for q in at:
        for r in after:
          move(k, a.offset + p + q + r)
          k = k + 1
  result = fresh(o, shape)

# ---- Ordered

proc comesFirst(v: Values; p, q: int; descending: bool): bool =
  ## Whether the item at `p` must come before the one at `q`. A NaN comes last, whether the
  ## smallest or the largest come first, as in NumPy.
  case kind(v.dtype)
  of dkFloat:
    let x = v.f[p]
    let y = v.f[q]
    if descending: result = y < x or (y != y and x == x)
    else: result = x < y or (y != y and x == x)
  of dkBool, dkSigned:
    if descending: result = v.i[q] < v.i[p]
    else: result = v.i[p] < v.i[q]
  of dkUnsigned:
    if descending: result = v.u[q] < v.u[p]
    else: result = v.u[p] < v.u[q]
  of dkComplex: result = false

proc sortLane(v: Values; base, n: int; descending: bool; order, spare: var seq[int]) =
  ## A merge sort of the positions `0 ..< n` of one lane, which starts at `base`: runs of 1,
  ## then of 2, then of 4 are merged, and of two equal items the one that came first stays
  ## first (a stable sort, which is what makes the answer one answer).
  var k = 0
  while k < n:
    order[k] = k
    k = k + 1
  var width = 1
  while width < n:
    var lo = 0
    while lo < n:
      let mid = min(lo + width, n)
      let hi = min(lo + 2 * width, n)
      var a = lo
      var b = mid
      var o = lo
      while a < mid and b < hi:
        if comesFirst(v, base + order[b], base + order[a], descending):
          spare[o] = order[b]
          b = b + 1
        else:
          spare[o] = order[a]
          a = a + 1
        o = o + 1
      while a < mid:
        spare[o] = order[a]
        a = a + 1
        o = o + 1
      while b < hi:
        spare[o] = order[b]
        b = b + 1
        o = o + 1
      lo = hi
    k = 0
    while k < n:
      order[k] = spare[k]
      k = k + 1
    width = width * 2

proc sorted(a: CpuArray; axis: int; descending, positions: bool): CpuArray {.canFail.} =
  let nd = a.shape.len
  if nd == 0: fail("a sort of an array with no axis")
  if isComplex(dtype(a)): fail(refusal((if positions: "argsort" else: "sort"), dtype(a)))
  let ax = axisIndex(axis, nd)
  let moved = permute(a, axisLast(nd, ax))
  let v = values(moved)                           # the lanes, one after the other
  let lane = a.shape[ax]
  let n = size(a.shape)
  var o = emptyValues((if positions: dtInt64 else: v.dtype), moved.shape)
  let fam = kind(v.dtype)
  if positions or fam == dkSigned or fam == dkBool: o.i = newSeq[int64](n)
  elif fam == dkFloat: o.f = newSeq[float](n)
  else: o.u = newSeq[uint64](n)
  var order = newSeq[int](lane)
  var spare = newSeq[int](lane)
  var base = 0
  while base < n:
    sortLane(v, base, lane, descending, order, spare)
    var k = 0
    while k < lane:
      if positions: o.i[base + k] = int64(order[k])
      elif fam == dkFloat: o.f[base + k] = v.f[base + order[k]]
      elif fam == dkUnsigned: o.u[base + k] = v.u[base + order[k]]
      else: o.i[base + k] = v.i[base + order[k]]
      k = k + 1
    base = base + lane
  result = emptyCpuArray()
  load(result, o)
  result = permute(result, axisBack(nd, ax))

proc positionsAlong(a: CpuArray; places: CpuArray; first, axes: int): seq[int] {.canFail.} =
  ## How far from the array's first item each position is, counted along `axes` axes from
  ## `first` on as if they were one (along no axis at all there is one place). Fails on a
  ## position out of them.
  result = wholeNumbers(places, "an index")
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
  var k = source.offset
  moving(x, o):
    for p in before:
      for q in at:
        for r in after:
          move(a.offset + p + q + r, k)
          k = k + 1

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
  # the sorted items and the probes in one row, so that two positions compare
  let v = values(a)
  let p = values(probes)
  let n = a.shape[0]
  var both = v
  for e in p.f: both.f.add e
  for e in p.i: both.i.add e
  for e in p.u: both.u.add e
  var o = emptyValues(dtInt64, probes.shape)
  var k = 0
  let count = size(probes.shape)
  while k < count:
    var lo = 0
    var hi = n
    while lo < hi:
      let mid = (lo + hi) div 2
      # left: the first item that is not before the probe; right: the first one after it
      let goRight = (if right: not comesFirst(both, n + k, mid, false)
                     else: comesFirst(both, mid, n + k, false))
      if goRight: lo = mid + 1
      else: hi = mid
    o.i.add int64(lo)
    k = k + 1
  result = emptyCpuArray()
  load(result, o)

# ---- Multiplied

type
  MatPlan = object
    ## A matrix product, laid out: where each matrix of the two stacks starts, the three
    ## lengths, and the step along the rows and the columns of each.
    xs, ys: seq[int]
    n, k, m: int
    xr, xc, yr, yc: int

proc floatMatmul(p: MatPlan; x, y, o: Buffer) =
  let single = x.dtype == dtFloat32
  var at = 0
  floatTrio(x, y, o):
    var t = 0
    while t < p.xs.len:
      var r = 0
      while r < p.n:
        var c = 0
        while c < p.m:
          var acc = 0.0
          var i = p.xs[t] + r * p.xr
          var j = p.ys[t] + c * p.yc
          var z = 0
          while z < p.k:
            if single: acc = toSingle(acc + toSingle(xget(i) * yget(j)))
            else: acc = acc + xget(i) * yget(j)
            i = i + p.xc
            j = j + p.yr
            z = z + 1
          oput(at, acc)
          at = at + 1
          c = c + 1
        r = r + 1
      t = t + 1

proc complexMatmul(p: MatPlan; x, y, o: Buffer) =
  var at = 0
  complexTrio(x, y, o):
    var t = 0
    while t < p.xs.len:
      var r = 0
      while r < p.n:
        var c = 0
        while c < p.m:
          var re = 0.0
          var im = 0.0
          var i = p.xs[t] + r * p.xr
          var j = p.ys[t] + c * p.yc
          var z = 0
          while z < p.k:
            let ar = xre(i)
            let ai = xim(i)
            let br = yre(j)
            let bi = yim(j)
            re = plus(re, productRe(ar, ai, br, bi, narrow), narrow)
            im = plus(im, productIm(ar, ai, br, bi, narrow), narrow)
            i = i + p.xc
            j = j + p.yr
            z = z + 1
          opair(at, re, im)
          at = at + 1
          c = c + 1
        r = r + 1
      t = t + 1

proc signedMatmul(p: MatPlan; x, y, o: Buffer) =
  var at = 0
  signedTrio(x, y, o):
    var t = 0
    while t < p.xs.len:
      var r = 0
      while r < p.n:
        var c = 0
        while c < p.m:
          var acc = 0'i64
          var i = p.xs[t] + r * p.xr
          var j = p.ys[t] + c * p.yc
          var z = 0
          while z < p.k:
            acc = acc +% (xget(i) *% yget(j))
            i = i + p.xc
            j = j + p.yr
            z = z + 1
          oput(at, wrapSigned(acc, nbits))
          at = at + 1
          c = c + 1
        r = r + 1
      t = t + 1

proc unsignedMatmul(p: MatPlan; x, y, o: Buffer) =
  var at = 0
  unsignedTrio(x, y, o):
    var t = 0
    while t < p.xs.len:
      var r = 0
      while r < p.n:
        var c = 0
        while c < p.m:
          var acc = 0'u64
          var i = p.xs[t] + r * p.xr
          var j = p.ys[t] + c * p.yc
          var z = 0
          while z < p.k:
            acc = acc + xget(i) * yget(j)
            i = i + p.xc
            j = j + p.yr
            z = z + 1
          oput(at, wrapUnsigned(acc, nbits))
          at = at + 1
          c = c + 1
        r = r + 1
      t = t + 1

proc boolMatmul(p: MatPlan; x, y, o: Buffer) =
  var at = 0
  var t = 0
  while t < p.xs.len:
    var r = 0
    while r < p.n:
      var c = 0
      while c < p.m:
        var acc = false
        var i = p.xs[t] + r * p.xr
        var j = p.ys[t] + c * p.yc
        var z = 0
        while z < p.k:
          if x.b[i] and y.b[j]: acc = true
          i = i + p.xc
          j = j + p.yr
          z = z + 1
        o.b[at] = acc
        at = at + 1
        c = c + 1
      r = r + 1
    t = t + 1

proc matrixProduct*(a, b: CpuArray): CpuArray {.canFail.} =
  ## The matrix product: the standard's `matmul`. Each item of the answer is a row of `a`
  ## times a column of `b`, their products added in order. The last two axes are the
  ## matrices and the ones before them broadcast; an array with one axis is a row on the
  ## left, a column on the right. Three plain loops: nothing is borrowed (no BLAS), so a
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
  case kind(a.dt)
  of dkFloat: floatMatmul(p, x, y, o)
  of dkSigned: signedMatmul(p, x, y, o)
  of dkUnsigned: unsignedMatmul(p, x, y, o)
  of dkBool: boolMatmul(p, x, y, o)
  of dkComplex: complexMatmul(p, x, y, o)
  result = freshAs(o, a.dt, shape)
