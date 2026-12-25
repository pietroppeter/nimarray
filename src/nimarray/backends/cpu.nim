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
import ../dtypes, ../values, ../scalars, ../ops, ../kernels, ../plain, ../complexkernels, ../shapes, ../reshaping, ../concepts
import ../compat/[failing, single, rows, owners, wrapping, handing]
include ../compat/canfail

when not defined(js) and not defined(nimony):
  # C's `sqrt` must tell a global variable about a negative number, and an operation may stop the
  # program at a NaN: nobody asks for either here, and without them a C compiler takes several
  # square roots at a time. No value changes.
  {.localPassC: "-fno-math-errno -fno-trapping-math".}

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

proc newBuffer(dtype: DType; n: int; zeros = false): Buffer {.canFail.} =
  ## A buffer for `n` items of the dtype, which the caller writes, every one; or `n` zeros.
  case dtype
  of dtBool: result = Buffer(frozen: false, dtype: dtBool, b: unwritten[bool](n, zeros))
  of dtInt8: result = Buffer(frozen: false, dtype: dtInt8, i8: unwritten[int8](n, zeros))
  of dtInt16: result = Buffer(frozen: false, dtype: dtInt16, i16: unwritten[int16](n, zeros))
  of dtInt32: result = Buffer(frozen: false, dtype: dtInt32, i32: unwritten[int32](n, zeros))
  of dtInt64: result = Buffer(frozen: false, dtype: dtInt64, i64: unwritten[int64](n, zeros))
  of dtUint8: result = Buffer(frozen: false, dtype: dtUint8, u8: unwritten[uint8](n, zeros))
  of dtUint16: result = Buffer(frozen: false, dtype: dtUint16, u16: unwritten[uint16](n, zeros))
  of dtUint32: result = Buffer(frozen: false, dtype: dtUint32, u32: unwritten[uint32](n, zeros))
  of dtUint64: result = Buffer(frozen: false, dtype: dtUint64, u64: unwritten[uint64](n, zeros))
  of dtFloat32: result = Buffer(frozen: false, dtype: dtFloat32, f32: unwritten[float32](n, zeros))
  of dtFloat64: result = Buffer(frozen: false, dtype: dtFloat64, f64: unwritten[float64](n, zeros))
  of dtComplex64: result = Buffer(frozen: false, dtype: dtFloat32, f32: unwritten[float32](2 * n, zeros))
  of dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: unwritten[float64](2 * n, zeros))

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

proc checkWalk(w: Walk; xlen, ylen, zlen: int) {.canFail.} =
  ## The check that stands in place of one for each item: the first and the last position a
  ## walk reaches in each of its two rows, and how many items it has. It is made once, before
  ## the walk starts, in every build. Only a mistake in the strides of a view could make it fail.
  if w.runs <= 0 or w.n <= 0: return
  var xlow = w.i + min(0, (w.n - 1) * w.si)
  var xhigh = w.i + max(0, (w.n - 1) * w.si)
  var ylow = w.j + min(0, (w.n - 1) * w.sj)
  var yhigh = w.j + max(0, (w.n - 1) * w.sj)
  var k = 0
  while k < w.outer.len:
    let x = (w.outer[k] - 1) * w.sx[k]
    let y = (w.outer[k] - 1) * w.sy[k]
    if x < 0: xlow = xlow + x
    else: xhigh = xhigh + x
    if y < 0: ylow = ylow + y
    else: yhigh = yhigh + y
    k = k + 1
  if xlow < 0 or xhigh >= xlen or ylow < 0 or yhigh >= ylen or w.runs * w.n > zlen:
    fail("a loop would leave the numbers of its array: a mistake of nimarray's, please report it")

const uncounted = high(int)
  # the length of the answer, for a loop that does not write one from its start to its end

template runsBy(w: var Walk; bySi, bySj: int; body: untyped) =
  ## The loop itself, for a walk that has been checked.
  block:
    var k {.inject.} = 0
    while nextRun(w):
      var i {.inject.} = w.i
      var j {.inject.} = w.j
      let si = bySi
      let sj = bySj
      let last = k + w.n
      while k < last:
        body
        i = i + si
        j = j + sj
        k = k + 1

template pairs(w: var Walk; xlen, ylen, zlen: int; body: untyped) =
  ## Runs `body` once per item, in reading order, with `i` the position in the first row,
  ## `j` in the second, and `k` the count: the position in a fresh answer. The rows have
  ## `xlen`, `ylen` and `zlen` numbers, and the whole walk is checked against them before it
  ## starts: inside, nothing is. It uses the walk up.
  checkWalk(w, xlen, ylen, zlen)
  runsBy(w, w.si, w.sj, body)

template quickPairs(w: var Walk; xlen, ylen, zlen: int; body: untyped) =
  ## `pairs`, for a body so short that the steps matter: a C compiler does several items at a
  ## time when it can see that they follow each other, or that one side is a single number. So the
  ## loop is written for these three cases, and for any other. JavaScript gains nothing from it,
  ## and gets one loop.
  checkWalk(w, xlen, ylen, zlen)
  when defined(js): runsBy(w, w.si, w.sj, body)
  else:
    if w.si == 1 and w.sj == 1: runsBy(w, 1, 1, body)
    elif w.si == 1 and w.sj == 0: runsBy(w, 1, 0, body)
    elif w.si == 0 and w.sj == 1: runsBy(w, 0, 1, body)
    else: runsBy(w, w.si, w.sj, body)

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
    let xs = rowOf(x.f32)
    let ys = rowOf(y.f32)
    let orow {.inject.} = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len
    let ylen {.inject.} = y.f32.len
    let olen {.inject.} = o.f32.len
    template xget(at: int): float {.inject.} = float(xs[at])
    template yget(at: int): float {.inject.} = float(ys[at])
    template oput(at: int; v: float) {.inject.} = orow[at] = single(v)
    template xown(at: int): float32 {.inject.} = xs[at]
    template yown(at: int): float32 {.inject.} = ys[at]
    template oown(at: int; v: float32) {.inject.} = orow[at] = v
    body
  of dtFloat64:
    let xs = rowOf(x.f64)
    let ys = rowOf(y.f64)
    let orow {.inject.} = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len
    let ylen {.inject.} = y.f64.len
    let olen {.inject.} = o.f64.len
    template xget(at: int): float {.inject.} = xs[at]
    template yget(at: int): float {.inject.} = ys[at]
    template oput(at: int; v: float) {.inject.} = orow[at] = v
    template xown(at: int): float64 {.inject.} = xs[at]
    template yown(at: int): float64 {.inject.} = ys[at]
    template oown(at: int; v: float64) {.inject.} = orow[at] = v
    body
  else: discard

template signedTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtInt8:
    const nbits {.inject.} = 8
    let xs = rowOf(x.i8)
    let ys = rowOf(y.i8)
    let os = rowToWrite(o.i8)
    let xlen {.inject.} = x.i8.len
    let ylen {.inject.} = y.i8.len
    let olen {.inject.} = o.i8.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int8(v)
    template xown(at: int): int8 {.inject.} = xs[at]
    template yown(at: int): int8 {.inject.} = ys[at]
    const none {.inject.} = 0'i8
    template oown(at: int; v: int8) {.inject.} = os[at] = v
    body
  of dtInt16:
    const nbits {.inject.} = 16
    let xs = rowOf(x.i16)
    let ys = rowOf(y.i16)
    let os = rowToWrite(o.i16)
    let xlen {.inject.} = x.i16.len
    let ylen {.inject.} = y.i16.len
    let olen {.inject.} = o.i16.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int16(v)
    template xown(at: int): int16 {.inject.} = xs[at]
    template yown(at: int): int16 {.inject.} = ys[at]
    const none {.inject.} = 0'i16
    template oown(at: int; v: int16) {.inject.} = os[at] = v
    body
  of dtInt32:
    const nbits {.inject.} = 32
    let xs = rowOf(x.i32)
    let ys = rowOf(y.i32)
    let os = rowToWrite(o.i32)
    let xlen {.inject.} = x.i32.len
    let ylen {.inject.} = y.i32.len
    let olen {.inject.} = o.i32.len
    template xget(at: int): int64 {.inject.} = int64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: int64(xs[at]))
    template yget(at: int): int64 {.inject.} = int64(ys[at])
    template oput(at: int; v: int64) {.inject.} = os[at] = int32(v)
    template xown(at: int): int32 {.inject.} = xs[at]
    template yown(at: int): int32 {.inject.} = ys[at]
    const none {.inject.} = 0'i32
    template oown(at: int; v: int32) {.inject.} = os[at] = v
    body
  of dtInt64:
    const nbits {.inject.} = 64
    let xs = rowOf(x.i64)
    let ys = rowOf(y.i64)
    let os = rowToWrite(o.i64)
    let xlen {.inject.} = x.i64.len
    let ylen {.inject.} = y.i64.len
    let olen {.inject.} = o.i64.len
    template xget(at: int): int64 {.inject.} = xs[at]
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: xs[at])
    template yget(at: int): int64 {.inject.} = ys[at]
    template oput(at: int; v: int64) {.inject.} = os[at] = v
    template xown(at: int): int64 {.inject.} = xs[at]
    template yown(at: int): int64 {.inject.} = ys[at]
    const none {.inject.} = 0'i64
    template oown(at: int; v: int64) {.inject.} = os[at] = v
    body
  else: discard

template unsignedTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtUint8:
    const nbits {.inject.} = 8
    let xs = rowOf(x.u8)
    let ys = rowOf(y.u8)
    let os = rowToWrite(o.u8)
    let xlen {.inject.} = x.u8.len
    let ylen {.inject.} = y.u8.len
    let olen {.inject.} = o.u8.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint8(v)
    template xown(at: int): uint8 {.inject.} = xs[at]
    template yown(at: int): uint8 {.inject.} = ys[at]
    const none {.inject.} = 0'u8
    template oown(at: int; v: uint8) {.inject.} = os[at] = v
    body
  of dtUint16:
    const nbits {.inject.} = 16
    let xs = rowOf(x.u16)
    let ys = rowOf(y.u16)
    let os = rowToWrite(o.u16)
    let xlen {.inject.} = x.u16.len
    let ylen {.inject.} = y.u16.len
    let olen {.inject.} = o.u16.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint16(v)
    template xown(at: int): uint16 {.inject.} = xs[at]
    template yown(at: int): uint16 {.inject.} = ys[at]
    const none {.inject.} = 0'u16
    template oown(at: int; v: uint16) {.inject.} = os[at] = v
    body
  of dtUint32:
    const nbits {.inject.} = 32
    let xs = rowOf(x.u32)
    let ys = rowOf(y.u32)
    let os = rowToWrite(o.u32)
    let xlen {.inject.} = x.u32.len
    let ylen {.inject.} = y.u32.len
    let olen {.inject.} = o.u32.len
    template xget(at: int): uint64 {.inject.} = uint64(xs[at])
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: uint64(xs[at]))
    template yget(at: int): uint64 {.inject.} = uint64(ys[at])
    template oput(at: int; v: uint64) {.inject.} = os[at] = uint32(v)
    template xown(at: int): uint32 {.inject.} = xs[at]
    template yown(at: int): uint32 {.inject.} = ys[at]
    const none {.inject.} = 0'u32
    template oown(at: int; v: uint32) {.inject.} = os[at] = v
    body
  of dtUint64:
    const nbits {.inject.} = 64
    let xs = rowOf(x.u64)
    let ys = rowOf(y.u64)
    let os = rowToWrite(o.u64)
    let xlen {.inject.} = x.u64.len
    let ylen {.inject.} = y.u64.len
    let olen {.inject.} = o.u64.len
    template xget(at: int): uint64 {.inject.} = xs[at]
    template xinteger(at: int): untyped {.inject.} = (when defined(js): xs[at] else: xs[at])
    template yget(at: int): uint64 {.inject.} = ys[at]
    template oput(at: int; v: uint64) {.inject.} = os[at] = v
    template xown(at: int): uint64 {.inject.} = xs[at]
    template yown(at: int): uint64 {.inject.} = ys[at]
    const none {.inject.} = 0'u64
    template oown(at: int; v: uint64) {.inject.} = os[at] = v
    body
  else: discard

# A complex number is read and written whole, as a `Number`. The buffers are of floats, and `i` counts
# pairs. `narrow` says whether the kernels round to a float32 on the way.

template complexTrio(x, y, o: Buffer; body: untyped) =
  case x.dtype
  of dtFloat32:
    const narrow {.inject.} = true
    let xs = rowOf(x.f32)
    let ys = rowOf(y.f32)
    let os = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len div 2
    let ylen {.inject.} = y.f32.len div 2
    let olen {.inject.} = o.f32.len div 2
    template xnum(at: int): Number {.inject.} = number(float(xs[2 * at]), float(xs[2 * at + 1]))
    template ynum(at: int): Number {.inject.} = number(float(ys[2 * at]), float(ys[2 * at + 1]))
    template xre(at: int): float {.inject.} = float(xs[2 * at])
    template xim(at: int): float {.inject.} = float(xs[2 * at + 1])
    template yre(at: int): float {.inject.} = float(ys[2 * at])
    template yim(at: int): float {.inject.} = float(ys[2 * at + 1])
    template ore(at: int): float {.inject.} = float(os[2 * at])
    template oim(at: int): float {.inject.} = float(os[2 * at + 1])
    template opair(at: int; re, im: float) {.inject.} =
      os[2 * at] = single(re)
      os[2 * at + 1] = single(im)
    template onum(at: int; v: Number) {.inject.} =
      os[2 * at] = single(v.re)
      os[2 * at + 1] = single(v.im)
    body
  of dtFloat64:
    const narrow {.inject.} = false
    let xs = rowOf(x.f64)
    let ys = rowOf(y.f64)
    let os = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len div 2
    let ylen {.inject.} = y.f64.len div 2
    let olen {.inject.} = o.f64.len div 2
    template xnum(at: int): Number {.inject.} = number(xs[2 * at], xs[2 * at + 1])
    template ynum(at: int): Number {.inject.} = number(ys[2 * at], ys[2 * at + 1])
    template xre(at: int): float {.inject.} = xs[2 * at]
    template xim(at: int): float {.inject.} = xs[2 * at + 1]
    template yre(at: int): float {.inject.} = ys[2 * at]
    template yim(at: int): float {.inject.} = ys[2 * at + 1]
    template ore(at: int): float {.inject.} = os[2 * at]
    template oim(at: int): float {.inject.} = os[2 * at + 1]
    template opair(at: int; re, im: float) {.inject.} =
      os[2 * at] = re
      os[2 * at + 1] = im
    template onum(at: int; v: Number) {.inject.} =
      os[2 * at] = v.re
      os[2 * at + 1] = v.im
    body
  else: discard

# The same for an answer of another family than what is read (a conversion): `put`, and the
# width of the answer, `obits`.

template floatOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtFloat32:
    let outs = rowToWrite(o.f32)
    let outlen {.inject.} = o.f32.len
    template put(at: int; v: float) {.inject.} = outs[at] = single(v)
    body
  of dtFloat64:
    let outs = rowToWrite(o.f64)
    let outlen {.inject.} = o.f64.len
    template put(at: int; v: float) {.inject.} = outs[at] = v
    body
  else: discard

template signedOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtInt8:
    const obits {.inject.} = 8
    let outs = rowToWrite(o.i8)
    let outlen {.inject.} = o.i8.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int8(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt8(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt8(clamped(v, -128.0, 127.0))
    body
  of dtInt16:
    const obits {.inject.} = 16
    let outs = rowToWrite(o.i16)
    let outlen {.inject.} = o.i16.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int16(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt16(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt16(clamped(v, -32768.0, 32767.0))
    body
  of dtInt32:
    const obits {.inject.} = 32
    let outs = rowToWrite(o.i32)
    let outlen {.inject.} = o.i32.len
    template put(at: int; v: int64) {.inject.} = outs[at] = int32(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt32(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeInt32(clamped(v, -2147483648.0, 2147483647.0))
    body
  of dtInt64:
    const obits {.inject.} = 64
    let outs = rowToWrite(o.i64)
    let outlen {.inject.} = o.i64.len
    template put(at: int; v: int64) {.inject.} = outs[at] = v
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedInt64(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = floatToSigned(v, 64)
    body
  else: discard

template unsignedOut(o: Buffer; body: untyped) =
  case o.dtype
  of dtUint8:
    const obits {.inject.} = 8
    let outs = rowToWrite(o.u8)
    let outlen {.inject.} = o.u8.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint8(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint8(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint8(clamped(v, 0.0, 255.0))
    body
  of dtUint16:
    const obits {.inject.} = 16
    let outs = rowToWrite(o.u16)
    let outlen {.inject.} = o.u16.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint16(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint16(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint16(clamped(v, 0.0, 65535.0))
    body
  of dtUint32:
    const obits {.inject.} = 32
    let outs = rowToWrite(o.u32)
    let outlen {.inject.} = o.u32.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = uint32(v)
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint32(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = wholeUint32(clamped(v, 0.0, 4294967295.0))
    body
  of dtUint64:
    const obits {.inject.} = 64
    let outs = rowToWrite(o.u64)
    let outlen {.inject.} = o.u64.len
    template put(at: int; v: uint64) {.inject.} = outs[at] = v
    template putInteger(at: int; v: untyped) {.inject.} = outs[at] = wrappedUint64(v)
    template putFloat(at: int; v: float) {.inject.} = outs[at] = floatToUnsigned(v, 64)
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

template perFloatShort(op: UnaryOp; body: untyped) =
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
  of uRound:
    const theOp {.inject.} = uRound
    body
  else: discard

template perFloatFunction(op: UnaryOp; body: untyped) =
  case op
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

# Moving items without looking at them (a copy, a join, a choice): the same for every dtype,
# so the templates below only choose the seq. `move(dst, src)` copies one item from `x` to
# `o`; `choose(dst, first, i, j)` takes it from `x` at `i` or from `y` at `j`.

template moving(x, o: Buffer; body: untyped) =
  case x.dtype
  of dtBool:
    let xs = rowOf(x.b)
    let os = rowToWrite(o.b)
    let xlen {.inject.} = x.b.len
    let olen {.inject.} = o.b.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt8:
    let xs = rowOf(x.i8)
    let os = rowToWrite(o.i8)
    let xlen {.inject.} = x.i8.len
    let olen {.inject.} = o.i8.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt16:
    let xs = rowOf(x.i16)
    let os = rowToWrite(o.i16)
    let xlen {.inject.} = x.i16.len
    let olen {.inject.} = o.i16.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt32:
    let xs = rowOf(x.i32)
    let os = rowToWrite(o.i32)
    let xlen {.inject.} = x.i32.len
    let olen {.inject.} = o.i32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtInt64:
    let xs = rowOf(x.i64)
    let os = rowToWrite(o.i64)
    let xlen {.inject.} = x.i64.len
    let olen {.inject.} = o.i64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint8:
    let xs = rowOf(x.u8)
    let os = rowToWrite(o.u8)
    let xlen {.inject.} = x.u8.len
    let olen {.inject.} = o.u8.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint16:
    let xs = rowOf(x.u16)
    let os = rowToWrite(o.u16)
    let xlen {.inject.} = x.u16.len
    let olen {.inject.} = o.u16.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint32:
    let xs = rowOf(x.u32)
    let os = rowToWrite(o.u32)
    let xlen {.inject.} = x.u32.len
    let olen {.inject.} = o.u32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtUint64:
    let xs = rowOf(x.u64)
    let os = rowToWrite(o.u64)
    let xlen {.inject.} = x.u64.len
    let olen {.inject.} = o.u64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtFloat32:
    let xs = rowOf(x.f32)
    let os = rowToWrite(o.f32)
    let xlen {.inject.} = x.f32.len
    let olen {.inject.} = o.f32.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
    body
  of dtFloat64:
    let xs = rowOf(x.f64)
    let os = rowToWrite(o.f64)
    let xlen {.inject.} = x.f64.len
    let olen {.inject.} = o.f64.len
    template move(dst, src: int) {.inject.} = os[dst] = xs[src]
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
    result.f = unwritten[float](n)
    let os = rowToWrite(result.f)
    floatTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkSigned:
    result.i = unwritten[int64](n)
    let os = rowToWrite(result.i)
    signedTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkUnsigned:
    result.u = unwritten[uint64](n)
    let os = rowToWrite(result.u)
    unsignedTrio(x, x, x):
      pairs(w, xlen, ylen, n): os[k] = xget(i)
  of dkBool:
    result.i = unwritten[int64](n)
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

# The loops of this part have no check inside: `pairs` makes one for the whole walk (decision 0054).
when not defined(nimony):
  {.push checks: off.}

proc floatQuestion(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  floatTrio(x, x, x):
    if op == uIsnan:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) != xown(i)
    elif op == uIsinf:
      quickPairs(w, xlen, ylen, n): answers[k] = askFloat(uIsinf, xget(i))
    elif op == uSignbit:
      quickPairs(w, xlen, ylen, n): answers[k] = askFloat(uSignbit, xget(i))
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) - xown(i) == 0.0

proc floatShort(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  ## The functions every processor has a few instructions for, that do several items at a time. (Not
  ## `floor`, `ceil` and `trunc`: an Intel processor older than 2008 has none, and gcc writes for it.)
  floatTrio(x, x, o):
    perFloatShort(op):
      quickPairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatFunction(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatFunction(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatTrigonometry(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatTrigonometry(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc floatLogarithm(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    perFloatLogarithm(op):
      pairs(w, xlen, ylen, olen): oput(k, unaryFloat(theOp, xget(i)))

proc signedFunction(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, o):
    case op
    of uNegative:
      pairs(w, xlen, ylen, olen): oown(k, minus(none, xown(i)))
    of uAbs:
      pairs(w, xlen, ylen, olen): oown(k, (if xown(i) < none: minus(none, xown(i)) else: xown(i)))
    of uBitwiseInvert:
      pairs(w, xlen, ylen, olen): oown(k, not xown(i))
    else:
      pairs(w, xlen, ylen, olen): oput(k, unarySigned(uSign, xget(i), nbits))

proc unsignedFunction(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, o):
    case op
    of uNegative:
      pairs(w, xlen, ylen, olen): oown(k, minus(none, xown(i)))
    of uAbs:
      pairs(w, xlen, ylen, olen): oown(k, xown(i))
    of uBitwiseInvert:
      pairs(w, xlen, ylen, olen): oown(k, not xown(i))
    else:
      pairs(w, xlen, ylen, olen): oput(k, unaryUnsigned(uSign, xget(i), nbits))

proc notOfBools(w: var Walk; x, o: Buffer) {.canFail.} =
  when defined(js):
    let xs = rowOf(x.b)
    let answers = rowToWrite(o.b)
    pairs(w, x.b.len, x.b.len, o.b.len): answers[k] = not xs[i]
  else:
    # as bytes: gcc turns bools around one at a time
    let xs = asBytes(rowOf(x.b))
    let answers = asBytes(rowToWrite(o.b))
    quickPairs(w, x.b.len, x.b.len, o.b.len): answers[k] = 1'u8 - xs[i]

when not defined(nimony):
  {.pop.}

proc copyInOrder(a: CpuArray): CpuArray {.canFail.} =
  ## A copy that lies in memory as `a` does, where `copy` puts the items in reading order: the
  ## answer of an operation that changes nothing.
  let order = memoryOrder(a.shape, [a.strides])
  if order.len == 0: return copy(a)
  let straight = CpuArray(buf: a.buf, dt: a.dt, shape: reordered(a.shape, order), strides: reordered(a.strides, order),
                          offset: a.offset, readOnly: a.readOnly)
  result = fresh(copy(straight).buf, a.shape, order)
  result.dt = a.dt

when not defined(nimony):
  {.push checks: off.}

proc complexQuestion(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, x, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = askComplex(op, xnum(i))

proc complexToBool(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, x, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = xre(i) != 0.0 or xim(i) != 0.0

proc complexModulus(w: var Walk; x, o: Buffer) {.canFail.} =
  complexTrio(x, x, x):
    floatOut(o):
      pairs(w, xlen, ylen, outlen): put(k, modulus(xre(i), xim(i), narrow))

proc complexFunction(op: UnaryOp; w: var Walk; x, o: Buffer) {.canFail.} =
  # the operation is chosen again for each item: next to an `exp` it costs nothing
  complexTrio(x, x, o):
    if op == uConj:
      quickPairs(w, xlen, ylen, olen): opair(k, xre(i), -xim(i))
    else:
      pairs(w, xlen, ylen, olen):
        let z = unaryComplex(op, xnum(i), narrow)
        onum(k, z)

when not defined(nimony):
  {.pop.}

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

when not defined(nimony):
  {.push checks: off.}

proc rowsInto[T: Plain](op: BinaryOp; w: var Walk; z, x, y: Row[T]; zlen, xlen, ylen: int) {.noinline, canFail.} =
  ## Into new numbers, `z`, from the first to the last.
  perPlain(op):
    quickPairs(w, xlen, ylen, zlen): z[k] = plain(theOp, x[i], y[j])

proc rowsOverFirst[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the first array's numbers.
  perPlain(op):
    quickPairs(w, xlen, ylen, uncounted): x[i] = plain(theOp, x[i], y[j])

proc rowsOverSecond[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the second array's.
  perPlain(op):
    quickPairs(w, xlen, ylen, uncounted): y[j] = plain(theOp, x[i], y[j])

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

when not defined(nimony):
  {.push checks: off.}

proc floatMaths(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  floatTrio(x, y, o):
    perFloatMaths(op):
      pairs(w, xlen, ylen, olen): oput(k, binaryFloat(theOp, xget(i), yget(j)))

proc floatDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  ## The three whose steps depend on the width of the numbers (`kernels.nim`).
  let narrow = x.dtype == dtFloat32
  floatTrio(x, y, o):
    if op == bFloorDivide:
      pairs(w, xlen, ylen, olen): oput(k, floorDivideFloat(xget(i), yget(j), narrow))
    elif op == bRemainder:
      pairs(w, xlen, ylen, olen): oput(k, remainderFloat(xget(i), yget(j), narrow))
    else:
      pairs(w, xlen, ylen, olen): oput(k, nextAfterFloat(xget(i), yget(j), narrow))

proc signedDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  signedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))

proc signedPower(w: var Walk; x, y, o: Buffer; negative: var bool) {.canFail.} =
  ## An exponent below zero is one that integers refuse: `negative` says there was one.
  signedTrio(x, y, o):
    pairs(w, xlen, ylen, olen):
      if yget(j) < 0'i64: negative = true
      else: oput(k, binarySigned(bPow, xget(i), yget(j), nbits))

proc unsignedDivision(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  unsignedTrio(x, y, o):
    perIntegerDivision(op):
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(theOp, xget(i), yget(j), nbits))

proc signedBits(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  signedTrio(x, y, o):
    case op
    of bBitwiseAnd:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) and yown(j))
    of bBitwiseOr:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) or yown(j))
    of bBitwiseXor:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) xor yown(j))
    of bBitwiseLeftShift:
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(bBitwiseLeftShift, xget(i), yget(j), nbits))
    else:
      pairs(w, xlen, ylen, olen): oput(k, binarySigned(bBitwiseRightShift, xget(i), yget(j), nbits))

proc unsignedBits(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  unsignedTrio(x, y, o):
    case op
    of bBitwiseAnd:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) and yown(j))
    of bBitwiseOr:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) or yown(j))
    of bBitwiseXor:
      quickPairs(w, xlen, ylen, olen): oown(k, xown(i) xor yown(j))
    of bBitwiseLeftShift:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bBitwiseLeftShift, xget(i), yget(j), nbits))
    of bBitwiseRightShift:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bBitwiseRightShift, xget(i), yget(j), nbits))
    else:
      pairs(w, xlen, ylen, olen): oput(k, binaryUnsigned(bPow, xget(i), yget(j), nbits))

proc logic(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let xs = rowOf(x.b)
  let ys = rowOf(y.b)
  let answers = rowToWrite(o.b)
  let xlen = x.b.len
  let ylen = y.b.len
  let n = o.b.len
  # both sides are always looked at: `and` alone would skip the second, a choice at every item
  case op
  of bLogicalAnd, bBitwiseAnd, bMinimum:
    quickPairs(w, xlen, ylen, n): answers[k] = both(xs[i], ys[j])
  of bLogicalXor, bBitwiseXor:
    quickPairs(w, xlen, ylen, n): answers[k] = xs[i] != ys[j]
  of bLogicalOr, bBitwiseOr, bMaximum:
    quickPairs(w, xlen, ylen, n): answers[k] = either(xs[i], ys[j])
  of bEqual:
    quickPairs(w, xlen, ylen, n): answers[k] = xs[i] == ys[j]
  of bLess:
    quickPairs(w, xlen, ylen, n): answers[k] = both(not xs[i], ys[j])      # false is less than true
  of bLessEqual:
    quickPairs(w, xlen, ylen, n): answers[k] = either(not xs[i], ys[j])
  else: discard

proc floatComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  floatTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

proc signedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  signedTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

proc unsignedComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  let n = o.b.len
  unsignedTrio(x, y, x):
    if op == bEqual:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) == yown(j)
    elif op == bLess:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) < yown(j)
    else:
      quickPairs(w, xlen, ylen, n): answers[k] = xown(i) <= yown(j)

proc complexArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) {.canFail.} =
  complexTrio(x, y, o):
    if op == bMultiply:
      pairs(w, xlen, ylen, olen):
        let ar = xre(i)
        let ai = xim(i)
        let br = yre(j)
        let bi = yim(j)
        opair(k, productRe(ar, ai, br, bi, narrow), productIm(ar, ai, br, bi, narrow))
    elif op == bDivide:
      pairs(w, xlen, ylen, olen):
        let z = quotient(xnum(i), ynum(j), narrow)
        onum(k, z)
    else:
      pairs(w, xlen, ylen, olen):
        let z = power(xnum(i), ynum(j), narrow)
        onum(k, z)

proc complexEqual(w: var Walk; x, y, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  complexTrio(x, y, x):
    pairs(w, xlen, ylen, o.b.len): answers[k] = xre(i) == yre(j) and xim(i) == yim(j)

proc floatsToComplex(w: var Walk; x, y, o: Buffer) {.canFail.} =
  ## The real parts from `x`, the imaginary parts from `y`.
  floatTrio(x, y, o):
    pairs(w, xlen, ylen, olen div 2):
      oput(2 * k, xget(i))
      oput(2 * k + 1, yget(j))

when not defined(nimony):
  {.pop.}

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
  ## import nimarray/backends/cpu, nimarray/ops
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

when not defined(nimony):
  {.push checks: off.}

proc floatToFloat(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, xget(i))

proc floatToBool(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  floatTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != 0.0          # a NaN is not zero: true

proc floatToSigned(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putFloat(k, xget(i))

proc floatToUnsigned(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putFloat(k, xget(i))

# for a conversion an integer is read as wide as that costs nothing: on JavaScript a narrow one stays narrow
const
  one = (when defined(js): 1'i8 else: 1'i64)
  zero = (when defined(js): 0'i8 else: 0'i64)

proc boolTo(w: var Walk; x, o: Buffer) {.canFail.} =
  let xs = rowOf(x.b)
  let n = x.b.len
  case kind(o.dtype)
  of dkSigned:
    signedOut(o):
      quickPairs(w, n, n, outlen): putInteger(k, (if xs[i]: one else: zero))
  of dkUnsigned:
    unsignedOut(o):
      quickPairs(w, n, n, outlen): putInteger(k, (if xs[i]: one else: zero))
  of dkFloat:
    floatOut(o):
      quickPairs(w, n, n, outlen): put(k, (if xs[i]: 1.0 else: 0.0))
  of dkBool, dkComplex: discard

proc signedToBool(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  signedTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != none

proc signedToSigned(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc signedToUnsigned(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc signedToFloat(w: var Walk; x, o: Buffer) {.canFail.} =
  signedTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, float(xown(i)))

proc unsignedToBool(w: var Walk; x, o: Buffer) {.canFail.} =
  let answers = rowToWrite(o.b)
  unsignedTrio(x, x, x):
    quickPairs(w, xlen, ylen, o.b.len): answers[k] = xown(i) != none

proc unsignedToSigned(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    signedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc unsignedToUnsigned(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    unsignedOut(o):
      quickPairs(w, xlen, ylen, outlen): putInteger(k, xinteger(i))

proc unsignedToFloat(w: var Walk; x, o: Buffer) {.canFail.} =
  unsignedTrio(x, x, x):
    floatOut(o):
      quickPairs(w, xlen, ylen, outlen): put(k, float(xown(i)))

when not defined(nimony):
  {.pop.}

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

# ---- Filled

when not defined(nimony):
  {.push checks: off.}

proc spread[T](z: var seq[T]; v: T) =
  ## The same number in every place.
  let row = rowToWrite(z)
  let n = z.len
  var k = 0
  while k < n:
    row[k] = v
    k = k + 1

proc spreadPair[T](z: var seq[T]) =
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

proc chosen[T](w: var Walk; c: Row[bool]; at: int; z: var seq[T]; x, y: seq[T]) {.canFail.} =
  rowsChosen(w, c, at, rowToWrite(z), rowOf(x), rowOf(y), z.len, x.len, y.len)

proc writtenWhere[T](w: var Walk; c: Row[bool]; at: int; z: var seq[T]; x: seq[T]; clen: int) {.canFail.} =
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
  ## the walk stops once per group of rows and `g` says where their items are from there. `w` and
  ## `g` come as they are made, and are filled field by field: JavaScript copies a whole object.
  let n = a.shape.len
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
  w.i = a.offset
  w.n = lens[0]
  w.si = sis[0]
  w.sj = sos[0]
  w.runs = 1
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

when not defined(nimony):
  {.push checks: off.}

proc rowAdded[T: Plain](z: Row[T]; j, sj: int; x: Row[T]; i, si, n: int) =
  ## Adds a run of `x` to a run of `z`, item by item.
  var k = 0
  if si == 1 and sj == 1:
    while k < n:
      z[j + k] = plain(bAdd, z[j + k], x[i + k])
      k = k + 1
  else:
    while k < n:
      z[j + k * sj] = plain(bAdd, z[j + k * sj], x[i + k * si])
      k = k + 1

proc rowsSummed[T: Plain](w: var Walk; g: Gather; x, z: Row[T]; wide: var seq[T]; none: T) {.noinline.} =
  let span = g.core.len
  while nextRun(w):
    if span > 0:
      # folded runs that do not continue each other: gathered in a row, added in pairs
      let row = rowToWrite(wide)
      var done = 0
      while done < g.rows:
        let rows = min(g.chunk, g.rows - done)
        var at = 0
        var t = 0
        while t < rows:
          let start = w.i + (done + t) * g.rowStep
          var k = 0
          while k < span:
            row[at] = x[start + g.core[k]]
            at = at + 1
            k = k + 1
          t = t + 1
        z[w.j] = plain(bAdd, z[w.j], pairwiseSum(row, 0, 1, at, none))
        done = done + rows
    elif w.sj == 0:
      # a run folded into one item: added in pairs
      z[w.j] = plain(bAdd, z[w.j], pairwiseSum(x, w.i, w.si, w.n, none))
    else:
      # each item of the run goes to its own item of the answer
      rowAdded(z, w.j, w.sj, x, w.i, w.si, w.n)

proc laneLargest[T: Plain](op: BinaryOp; first: T; x: Row[T]; i, n: int): T =
  ## The larger or the smaller of `first` and the `n` items from `i`. They are folded eight at a
  ## time into eight numbers, so that no item waits for the one before, and those at the end.
  result = first
  var k = 0
  template folding(theOp: BinaryOp) =
    if n >= 16:
      var lanes = [x[i], x[i + 1], x[i + 2], x[i + 3], x[i + 4], x[i + 5], x[i + 6], x[i + 7]]
      k = 8
      while k + 8 <= n:
        var t = 0
        while t < 8:
          lanes[t] = plain(theOp, lanes[t], x[i + k + t])
          t = t + 1
        k = k + 8
      var t = 0
      while t < 8:
        result = plain(theOp, result, lanes[t])
        t = t + 1
    while k < n:
      result = plain(theOp, result, x[i + k])
      k = k + 1
  if op == bMaximum: folding(bMaximum)
  else: folding(bMinimum)

proc rowsLargest[T: Plain](op: BinaryOp; w: var Walk; x, z: Row[T]) {.noinline.} =
  ## The larger or the smaller of what is there and of each item.
  template folding(theOp: BinaryOp) =
    while nextRun(w):
      if w.sj == 0 and w.si == 1: z[w.j] = laneLargest(theOp, z[w.j], x, w.i, w.n)
      else:
        let i = w.i
        let j = w.j
        let n = w.n
        let si = w.si
        let sj = w.sj
        var k = 0
        if si == 1 and sj == 1:
          while k < n:
            z[j + k] = plain(theOp, z[j + k], x[i + k])
            k = k + 1
        else:
          while k < n:
            z[j + k * sj] = plain(theOp, z[j + k * sj], x[i + k * si])
            k = k + 1
  if op == bMaximum: folding(bMaximum)
  else: folding(bMinimum)

template folding(w: var Walk; xlen, zlen: int; z, body: untyped) =
  ## A fold with `total`, what is folded so far, kept beside the loop when a run goes into one item:
  ## written to memory each time, every item would wait for the one before to be read back.
  checkWalk(w, xlen, zlen, uncounted)
  while nextRun(w):
    var i {.inject.} = w.i
    let si = w.si
    let last = w.n
    var k = 0
    if w.sj == 0:
      var total {.inject.} = z[w.j]
      while k < last:
        body
        i = i + si
        k = k + 1
      z[w.j] = total
    else:
      var j = w.j
      let sj = w.sj
      while k < last:
        var total {.inject.} = z[j]
        body
        z[j] = total
        i = i + si
        j = j + sj
        k = k + 1

template asking(op: ReduceOp; w: var Walk; xlen, zlen: int; z, holds: untyped) =
  ## A question to every item, `holds`, of the item at `i`. With `rSum` the answer is how many say yes,
  ## with `rAny` a 1 when one of them does, and with `rAll` a 0 when one does not: these two stop
  ## reading a run there. The items of a run in a row that goes into one are taken 128 at a time, and
  ## those that say yes are counted in a byte, so that a processor asks sixteen at a time.
  checkWalk(w, xlen, zlen, uncounted)
  while nextRun(w):
    if w.sj == 0 and w.si == 1:
      var total = z[w.j]
      let last = w.i + w.n
      var at = w.i
      while at < last:
        let start = at
        let stop = min(start + 128, last)
        var yes = 0'u8
        var i {.inject.} = start
        while i < stop:
          yes = yes + (if holds: 1'u8 else: 0'u8)
          i = i + 1
        at = stop
        if op == rSum: total = total + int64(yes)
        elif op == rAny:
          if yes > 0'u8:
            total = 1'i64
            at = last
        elif int(yes) < stop - start:
          total = 0'i64
          at = last
      z[w.j] = total
    else:
      var i {.inject.} = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = w.n
      var k = 0
      while k < last:
        let yes = holds
        if op == rSum: z[j] = z[j] + (if yes: 1'i64 else: 0'i64)
        elif op == rAny: z[j] = (if yes: 1'i64 else: z[j])
        else: z[j] = (if yes: z[j] else: 0'i64)
        i = i + si
        j = j + sj
        k = k + 1

proc floatProduct(w: var Walk; x, o: Buffer) {.canFail.} =
  floatTrio(x, x, o):
    folding(w, xlen, olen, orow): total = plain(bMultiply, total, xown(i))

proc floatTruth(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  floatTrio(x, x, x):
    if op == rAny: asking(rAny, w, xlen, acc.len, z, xown(i) != 0.0)
    else: asking(rAll, w, xlen, acc.len, z, xown(i) != 0.0)

proc signedFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  signedTrio(x, x, x):
    case op
    of rSum:
      folding(w, xlen, acc.len, z): total = total +% xget(i)
    of rProd:
      folding(w, xlen, acc.len, z): total = total *% xget(i)
    of rAny: asking(rAny, w, xlen, acc.len, z, xown(i) != none)
    of rAll: asking(rAll, w, xlen, acc.len, z, xown(i) != none)
    else: discard

proc unsignedFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[uint64]) {.canFail.} =
  let z = rowToWrite(acc)
  unsignedTrio(x, x, x):
    if op == rSum:
      folding(w, xlen, acc.len, z): total = total + xget(i)
    else:
      folding(w, xlen, acc.len, z): total = total * xget(i)

proc unsignedTruth(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  unsignedTrio(x, x, x):
    if op == rAny: asking(rAny, w, xlen, acc.len, z, xown(i) != none)
    else: asking(rAll, w, xlen, acc.len, z, xown(i) != none)

proc boolFold(op: ReduceOp; w: var Walk; x: Buffer; acc: var seq[int64]) {.canFail.} =
  let z = rowToWrite(acc)
  let xs = rowOf(x.b)
  case op
  of rSum: asking(rSum, w, x.b.len, acc.len, z, xs[i])
  of rAny, rMax: asking(rAny, w, x.b.len, acc.len, z, xs[i])
  of rProd, rAll, rMin: asking(rAll, w, x.b.len, acc.len, z, xs[i])
  of rArgmax, rArgmin: discard

proc pairsSummed[T: Plain](w: var Walk; g: Gather; x, z: Row[T]; wide: var seq[T]; none: T) {.noinline.} =
  ## `rowsSummed`, for complex numbers: the same runs in the same order, each added by
  ## `pairwiseComplexSum`. The walk counts numbers, each of them two floats.
  let span = g.core.len
  while nextRun(w):
    var re = none
    var im = none
    if span > 0:
      let row = rowToWrite(wide)
      var done = 0
      while done < g.rows:
        let rows = min(g.chunk, g.rows - done)
        var at = 0
        var t = 0
        while t < rows:
          let start = w.i + (done + t) * g.rowStep
          var k = 0
          while k < span:
            let p = start + g.core[k]
            row[at] = x[2 * p]
            row[at + 1] = x[2 * p + 1]
            at = at + 2
            k = k + 1
          t = t + 1
        pairwiseComplexSum(row, 0, 2, at div 2, none, re, im)
        z[2 * w.j] = plain(bAdd, z[2 * w.j], re)
        z[2 * w.j + 1] = plain(bAdd, z[2 * w.j + 1], im)
        done = done + rows
    elif w.sj == 0:
      pairwiseComplexSum(x, 2 * w.i, 2 * w.si, w.n, none, re, im)
      z[2 * w.j] = plain(bAdd, z[2 * w.j], re)
      z[2 * w.j + 1] = plain(bAdd, z[2 * w.j + 1], im)
    else:
      rowAdded(z, 2 * w.j, 2 * w.sj, x, 2 * w.i, 2 * w.si, w.n)
      rowAdded(z, 2 * w.j + 1, 2 * w.sj, x, 2 * w.i + 1, 2 * w.si, w.n)

proc complexProduct(w: var Walk; x, o: Buffer) {.canFail.} =
  complexTrio(x, x, o):
    pairs(w, xlen, olen, uncounted):
      let re = productRe(ore(j), oim(j), xre(i), xim(i), narrow)
      let im = productIm(ore(j), oim(j), xre(i), xim(i), narrow)
      opair(j, re, im)

when not defined(nimony):
  {.pop.}

proc summed[T: Plain](w: var Walk; g: Gather; x: seq[T]; z: var seq[T]; none: T) {.canFail.} =
  var wide = unwritten[T](g.core.len * min(g.chunk, g.rows))
  if g.core.len == 0: checkWalk(w, x.len, z.len, uncounted)
  rowsSummed(w, g, rowOf(x), rowToWrite(z), wide, none)

proc pairSummed[T: Plain](w: var Walk; g: Gather; x: seq[T]; z: var seq[T]; none: T) {.canFail.} =
  var wide = unwritten[T](2 * g.core.len * min(g.chunk, g.rows))
  if g.core.len == 0: checkWalk(w, x.len div 2, z.len div 2, uncounted)
  pairsSummed(w, g, rowOf(x), rowToWrite(z), wide, none)

when not defined(nimony):
  {.push checks: off.}

proc firstPlaces[T: Plain](op: BinaryOp; x: Row[T]; lanes: seq[int]; n, step: int; z: Row[int64]) {.noinline.} =
  ## For each lane of `n` items, the first place of its largest or smallest one. A NaN counts as
  ## both. Of a long lane the item is found first, many at a time, and then its place.
  var at = 0
  while at < lanes.len:
    let i = lanes[at]
    var k = 1
    var place = 0
    var best = x[i]
    if n >= 16 and step == 1:
      best = laneLargest(op, best, x, i, n)
      k = 0
      if best != best:
        while x[i + k] == x[i + k]: k = k + 1
      else:
        while x[i + k] != best: k = k + 1
      place = k
    elif op == bMaximum:
      while k < n and best == best:
        let v = x[i + k * step]
        if v > best or v != v:
          best = v
          place = k
        k = k + 1
    else:
      while k < n and best == best:
        let v = x[i + k * step]
        if v < best or v != v:
          best = v
          place = k
        k = k + 1
    z[at] = int64(place)
    at = at + 1

when not defined(nimony):
  {.pop.}

proc largest[T: Plain](op: ReduceOp; w: var Walk; x: seq[T]; z: var seq[T]) {.canFail.} =
  checkWalk(w, x.len, z.len, uncounted)
  rowsLargest((if op == rMax: bMaximum else: bMinimum), w, rowOf(x), rowToWrite(z))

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
    case x.dtype
    of dtInt8: firstPlaces(which, rowOf(x.i8), lanes, n, step, z)
    of dtInt16: firstPlaces(which, rowOf(x.i16), lanes, n, step, z)
    of dtInt32: firstPlaces(which, rowOf(x.i32), lanes, n, step, z)
    of dtInt64: firstPlaces(which, rowOf(x.i64), lanes, n, step, z)
    of dtUint8: firstPlaces(which, rowOf(x.u8), lanes, n, step, z)
    of dtUint16: firstPlaces(which, rowOf(x.u16), lanes, n, step, z)
    of dtUint32: firstPlaces(which, rowOf(x.u32), lanes, n, step, z)
    of dtUint64: firstPlaces(which, rowOf(x.u64), lanes, n, step, z)
    of dtFloat32: firstPlaces(which, rowOf(x.f32), lanes, n, step, z)
    of dtFloat64: firstPlaces(which, rowOf(x.f64), lanes, n, step, z)
    of dtBool, dtComplex64, dtComplex128: discard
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
    of dkSigned: signedFold(op, w, x, v.i)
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
    case x.dtype
    of dtFloat32:
      if isComplex(a.dt) and op == rSum: pairSummed(w, g, x.f32, o.f32, 0'f32)
      elif isComplex(a.dt): complexProduct(w, x, o)
      elif op == rSum: summed(w, g, x.f32, o.f32, 0'f32)
      elif op == rProd: floatProduct(w, x, o)
      else: largest(op, w, x.f32, o.f32)
    of dtFloat64:
      if isComplex(a.dt) and op == rSum: pairSummed(w, g, x.f64, o.f64, 0.0)
      elif isComplex(a.dt): complexProduct(w, x, o)
      elif op == rSum: summed(w, g, x.f64, o.f64, 0.0)
      elif op == rProd: floatProduct(w, x, o)
      else: largest(op, w, x.f64, o.f64)
    else:
      if op == rMax or op == rMin:
        case x.dtype
        of dtInt8: largest(op, w, x.i8, o.i8)
        of dtInt16: largest(op, w, x.i16, o.i16)
        of dtInt32: largest(op, w, x.i32, o.i32)
        of dtInt64: largest(op, w, x.i64, o.i64)
        of dtUint8: largest(op, w, x.u8, o.u8)
        of dtUint16: largest(op, w, x.u16, o.u16)
        of dtUint32: largest(op, w, x.u32, o.u32)
        of dtUint64: largest(op, w, x.u64, o.u64)
        else: discard
      elif kind(x.dtype) == dkSigned: signedFold(op, w, x, o.i64)
      else: unsignedFold(op, w, x, o.u64)
  var kept = 0
  var k = 0
  while k < steps.len:
    if not reduced[k]: result.strides[kept] = steps[k]
    if keepdims or not reduced[k]: kept = kept + 1
    k = k + 1

when not defined(nimony):
  {.push checks: off.}

# A running fold goes item by item, whatever the machine. `left` counts what is left of a lane:
# at its end the fold starts again.

template running(w: var Walk; xlen, zlen, lane: int; again, body: untyped) =
  var left = 0
  pairs(w, xlen, xlen, zlen):
    if left == 0:
      again
      left = lane
    left = left - 1
    body

proc floatScan(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  floatTrio(x, x, o):
    var run = xown(w.i)
    if sums:
      running(w, xlen, olen, lane, (run = single(0.0))):
        run = plain(bAdd, run, xown(i))
        oown(k, run)
    else:
      running(w, xlen, olen, lane, (run = single(1.0))):
        run = plain(bMultiply, run, xown(i))
        oown(k, run)

proc signedScan(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.i64)
  var run = 0'i64
  signedTrio(x, x, x):
    if sums:
      running(w, xlen, o.i64.len, lane, (run = 0'i64)):
        run = run +% xget(i)
        z[k] = run
    else:
      running(w, xlen, o.i64.len, lane, (run = 1'i64)):
        run = run *% xget(i)
        z[k] = run

proc unsignedScan(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.u64)
  var run = 0'u64
  unsignedTrio(x, x, x):
    if sums:
      running(w, xlen, o.u64.len, lane, (run = 0'u64)):
        run = run + xget(i)
        z[k] = run
    else:
      running(w, xlen, o.u64.len, lane, (run = 1'u64)):
        run = run * xget(i)
        z[k] = run

proc boolScan(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  let z = rowToWrite(o.i64)
  let xs = rowOf(x.b)
  var run = 0'i64
  if sums:
    running(w, x.b.len, o.i64.len, lane, (run = 0'i64)):
      if xs[i]: run = run + 1'i64
      z[k] = run
  else:
    running(w, x.b.len, o.i64.len, lane, (run = 1'i64)):
      if not xs[i]: run = 0'i64
      z[k] = run

proc complexScan(sums: bool; w: var Walk; x, o: Buffer; lane: int) {.canFail.} =
  complexTrio(x, x, o):
    var re = 0.0
    var im = 0.0
    running(w, xlen, olen, lane, (re = (if sums: 0.0 else: 1.0); im = 0.0)):
      let br = xre(i)
      let bi = xim(i)
      if sums:
        re = plus(re, br, narrow)
        im = plus(im, bi, narrow)
      else:
        let next = productRe(re, im, br, bi, narrow)
        im = productIm(re, im, br, bi, narrow)
        re = next
      opair(k, re, im)

when not defined(nimony):
  {.pop.}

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
  result = unwritten[int](n + 1)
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
  if a.dt == dtBool: return truesOf(w, a.buf)
  if not isInteger(a.dt): fail(what & " is a whole number, and this array holds " & name(a.dt))
  if a.dt == dtUint64:
    let v = values(a)
    for e in v.u:
      if e > uint64(high(int)): fail(what & " of " & $e & " is too large")
  let n = size(a.shape)
  result = unwritten[int](n)
  numbersOf(w, a.buf, rowToWrite(result), n)

proc trues*(mask: CpuArray): CpuArray {.canFail.} =
  ## Where a mask is true: the positions in reading order, as `int64`.
  ##
  ## ```nim
  ## import nimarray/backends/cpu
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
    fail("a loop would leave the numbers of its array: a mistake of nimarray's, please report it")

proc taken[T](z: var seq[T]; x: seq[T]; before, at, after: seq[int]; start: int) {.canFail.} =
  checkPlaces(x.len, start, before, at, after)
  rowsTaken(rowToWrite(z), rowOf(x), rowOf(before), rowOf(at), rowOf(after), before.len, at.len, after.len, start)

proc scattered[T](z: var seq[T]; x: seq[T]; before, at, after: seq[int]; start, first: int) {.canFail.} =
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

when not defined(nimony):
  {.push checks: off.}

proc comesFirst[T: Plain](a, b: T; descending: bool): bool {.inline.} =
  ## Whether `a` must come before `b`. A NaN comes last, whether the smallest or the largest
  ## come first, as in NumPy.
  if descending: result = b < a or (b != b and a == a)
  else: result = a < b or (b != b and a == a)

proc laneSorted[T: Plain](first, second: Row[T]; n: int; descending: bool): bool {.noinline.} =
  ## A merge sort of the `n` numbers of `first`, with `second` to work in: runs of 1, then of 2,
  ## then of 4 are merged, from one row to the other and back. Of two equal items the one that
  ## came first stays first (a stable sort, which is what makes the answer one answer). Which of
  ## two items is taken is added to a count and not jumped on: in numbers without an order a
  ## processor guesses such a jump wrong half of the times. Answers whether the numbers are in
  ## `second` at the end.
  var x = first
  var z = second
  result = false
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
        let u = x[a]
        let v = x[b]
        let later = comesFirst(v, u, descending)
        z[o] = (if later: v else: u)
        b = b + (if later: 1 else: 0)
        a = a + (if later: 0 else: 1)
        o = o + 1
      while a < mid:
        z[o] = x[a]
        a = a + 1
        o = o + 1
      while b < hi:
        z[o] = x[b]
        b = b + 1
        o = o + 1
      lo = hi
    let t = x
    x = z
    z = t
    result = not result
    width = width * 2

proc laneOrdered[T: Plain](first, second: Row[T]; places, others: Row[int]; n: int; descending: bool): bool {.noinline.} =
  ## The same, and `places` goes where the numbers go: with the number beside its place, nothing
  ## is looked up far away.
  var x = first
  var z = second
  var px = places
  var pz = others
  result = false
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
        let u = x[a]
        let v = x[b]
        let later = comesFirst(v, u, descending)
        z[o] = (if later: v else: u)
        pz[o] = px[(if later: b else: a)]
        b = b + (if later: 1 else: 0)
        a = a + (if later: 0 else: 1)
        o = o + 1
      while a < mid:
        z[o] = x[a]
        pz[o] = px[a]
        a = a + 1
        o = o + 1
      while b < hi:
        z[o] = x[b]
        pz[o] = px[b]
        b = b + 1
        o = o + 1
      lo = hi
    let t = x
    x = z
    z = t
    let u = px
    px = pz
    pz = u
    result = not result
    width = width * 2

proc lanesSorted[T: Plain](x, first, second: Row[T]; n, lane: int; descending: bool) {.noinline.} =
  ## Sorts each lane of `x`, one after the other in the row, in place.
  var base = 0
  while base < n:
    var k = 0
    while k < lane:
      first[k] = x[base + k]
      k = k + 1
    let sorted = (if laneSorted(first, second, lane, descending): second else: first)
    k = 0
    while k < lane:
      x[base + k] = sorted[k]
      k = k + 1
    base = base + lane

proc lanesOrdered[T: Plain](x, first, second: Row[T]; order, others: Row[int]; z: Row[int64]; n, lane: int;
                            descending: bool) {.noinline.} =
  var base = 0
  while base < n:
    var k = 0
    while k < lane:
      first[k] = x[base + k]
      order[k] = k
      k = k + 1
    let sorted = (if laneOrdered(first, second, order, others, lane, descending): others else: order)
    k = 0
    while k < lane:
      z[base + k] = int64(sorted[k])
      k = k + 1
    base = base + lane

proc rowsSearched[T: Plain](x, probes: Row[T]; n, count: int; right: bool; z: Row[int64]) {.noinline.} =
  var k = 0
  while k < count:
    let probe = probes[k]
    # left: the first item that is not before the probe; right: the first one after it
    template goesOn(at: int): bool =
      (if right: not comesFirst(probe, x[at], false) else: comesFirst(x[at], probe, false))
    # Halved without a jump: `lo` moves by half of what is left, or stays, and what is left does not
    # depend on the numbers. A processor guesses the way of a jump, and here half its guesses are wrong.
    var lo = 0
    var left = n
    while left > 1:
      let half = left div 2
      lo = lo + (if goesOn(lo + half - 1): half else: 0)
      left = left - half
    if left == 1: lo = lo + (if goesOn(lo): 1 else: 0)
    z[k] = int64(lo)
    k = k + 1

when not defined(nimony):
  {.pop.}

proc sortedLanes[T: Plain](x: var seq[T]; n, lane: int; descending: bool) =
  var first = unwritten[T](lane)
  var second = unwritten[T](lane)
  lanesSorted(rowToWrite(x), rowToWrite(first), rowToWrite(second), n, lane, descending)

proc orderedLanes[T: Plain](x: seq[T]; z: var seq[int64]; n, lane: int; descending: bool) =
  var first = unwritten[T](lane)
  var second = unwritten[T](lane)
  var order = unwritten[int](lane)
  var others = unwritten[int](lane)
  lanesOrdered(rowOf(x), rowToWrite(first), rowToWrite(second), rowToWrite(order), rowToWrite(others), rowToWrite(z), n, lane,
               descending)

proc searched[T: Plain](x, probes: seq[T]; right: bool; z: var seq[int64]) =
  rowsSearched(rowOf(x), rowOf(probes), x.len, probes.len, right, rowToWrite(z))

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
    case x.dtype
    of dtInt8:
      if positions: orderedLanes(x.i8, o.i64, n, lane, descending)
      else: sortedLanes(x.i8, n, lane, descending)
    of dtInt16:
      if positions: orderedLanes(x.i16, o.i64, n, lane, descending)
      else: sortedLanes(x.i16, n, lane, descending)
    of dtInt32:
      if positions: orderedLanes(x.i32, o.i64, n, lane, descending)
      else: sortedLanes(x.i32, n, lane, descending)
    of dtInt64:
      if positions: orderedLanes(x.i64, o.i64, n, lane, descending)
      else: sortedLanes(x.i64, n, lane, descending)
    of dtUint8:
      if positions: orderedLanes(x.u8, o.i64, n, lane, descending)
      else: sortedLanes(x.u8, n, lane, descending)
    of dtUint16:
      if positions: orderedLanes(x.u16, o.i64, n, lane, descending)
      else: sortedLanes(x.u16, n, lane, descending)
    of dtUint32:
      if positions: orderedLanes(x.u32, o.i64, n, lane, descending)
      else: sortedLanes(x.u32, n, lane, descending)
    of dtUint64:
      if positions: orderedLanes(x.u64, o.i64, n, lane, descending)
      else: sortedLanes(x.u64, n, lane, descending)
    of dtFloat32:
      if positions: orderedLanes(x.f32, o.i64, n, lane, descending)
      else: sortedLanes(x.f32, n, lane, descending)
    of dtFloat64:
      if positions: orderedLanes(x.f64, o.i64, n, lane, descending)
      else: sortedLanes(x.f64, n, lane, descending)
    of dtBool, dtComplex64, dtComplex128: discard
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
    case x.dtype
    of dtInt8: searched(x.i8, y.i8, right, o.i64)
    of dtInt16: searched(x.i16, y.i16, right, o.i64)
    of dtInt32: searched(x.i32, y.i32, right, o.i64)
    of dtInt64: searched(x.i64, y.i64, right, o.i64)
    of dtUint8: searched(x.u8, y.u8, right, o.i64)
    of dtUint16: searched(x.u16, y.u16, right, o.i64)
    of dtUint32: searched(x.u32, y.u32, right, o.i64)
    of dtUint64: searched(x.u64, y.u64, right, o.i64)
    of dtFloat32: searched(x.f32, y.f32, right, o.i64)
    of dtFloat64: searched(x.f64, y.f64, right, o.i64)
    of dtBool, dtComplex64, dtComplex128: discard
  result = fresh(o, probes.shape)

# ---- Multiplied

type
  MatPlan = object
    ## A matrix product, laid out: where each matrix of the two stacks starts, the three
    ## lengths, and the step along the rows and the columns of each.
    xs, ys: seq[int]
    n, k, m: int
    xr, xc, yr, yc: int

when not defined(nimony):
  {.push checks: off.}

proc rowsMultiplied[T: Plain](p: MatPlan; x, y, z: Row[T]; none: T) {.noinline.} =
  ## Each item of the answer is a row of the left matrix times a column of the right one, its
  ## products added from the first to the last. The loops keep that order for each item, and so
  ## its bits, but take the items of a row of the answer together: the products of `x[r, k]` with
  ## the whole row `k` of `y` are added to the whole row `r`, four values of `k` in one walk. The
  ## numbers are then read one after the other. `k` goes a block at a time, so that the rows of
  ## `y` it needs stay near.
  const block0 = 64
  let m = p.m
  var t = 0
  while t < p.xs.len:
    let base = t * p.n * m
    var c = 0
    while c < p.n * m:
      z[base + c] = none
      c = c + 1
    if m == 1:
      # one column: a sum for each row
      var r = 0
      while r < p.n:
        var i = p.xs[t] + r * p.xr
        var j = p.ys[t]
        var total = none
        var k = 0
        while k < p.k:
          total = plain(bAdd, total, plain(bMultiply, x[i], y[j]))
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[base + r] = total
        r = r + 1
    else:
      var start = 0
      while start < p.k:
        let stop = min(start + block0, p.k)
        var r = 0
        while r < p.n:
          let row = base + r * m
          var i = p.xs[t] + r * p.xr + start * p.xc
          var j = p.ys[t] + start * p.yr
          var k = start
          while k + 4 <= stop:
            let x0 = x[i]
            let x1 = x[i + p.xc]
            let x2 = x[i + 2 * p.xc]
            let x3 = x[i + 3 * p.xc]
            let j1 = j + p.yr
            let j2 = j1 + p.yr
            let j3 = j2 + p.yr
            c = 0
            while c < m:
              var v = plain(bAdd, z[row + c], plain(bMultiply, x0, y[j + c]))
              v = plain(bAdd, v, plain(bMultiply, x1, y[j1 + c]))
              v = plain(bAdd, v, plain(bMultiply, x2, y[j2 + c]))
              z[row + c] = plain(bAdd, v, plain(bMultiply, x3, y[j3 + c]))
              c = c + 1
            i = i + 4 * p.xc
            j = j3 + p.yr
            k = k + 4
          while k < stop:
            let x0 = x[i]
            c = 0
            while c < m:
              z[row + c] = plain(bAdd, z[row + c], plain(bMultiply, x0, y[j + c]))
              c = c + 1
            i = i + p.xc
            j = j + p.yr
            k = k + 1
          r = r + 1
        start = stop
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

proc boolMatmul(p: MatPlan; x, y, o: Buffer) =
  let xs = rowOf(x.b)
  let ys = rowOf(y.b)
  let z = rowToWrite(o.b)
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
        var k = 0
        while k < p.k and not acc:
          acc = both(xs[i], ys[j])
          i = i + p.xc
          j = j + p.yr
          k = k + 1
        z[at] = acc
        at = at + 1
        c = c + 1
      r = r + 1
    t = t + 1

when not defined(nimony):
  {.pop.}

proc multiplied[T: Plain](p: MatPlan; x, y: seq[T]; z: var seq[T]; none: T) {.canFail.} =
  rowsMultiplied(p, rowOf(x), rowOf(y), rowToWrite(z), none)

proc checkMatrices(starts: seq[int]; n, m, byRow, byColumn, length: int) {.canFail.} =
  ## `checkWalk`, for a stack of matrices of `n` rows and `m` columns.
  if n == 0 or m == 0: return
  let down = (n - 1) * byRow
  let across = (m - 1) * byColumn
  for start in starts:
    if start + min(0, down) + min(0, across) < 0 or start + max(0, down) + max(0, across) >= length:
      fail("a loop would leave the numbers of its array: a mistake of nimarray's, please report it")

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
  if isComplex(a.dt): complexMatmul(p, x, y, o)
  else:
    case x.dtype
    of dtBool: boolMatmul(p, x, y, o)
    of dtInt8: multiplied(p, x.i8, y.i8, o.i8, 0'i8)
    of dtInt16: multiplied(p, x.i16, y.i16, o.i16, 0'i16)
    of dtInt32: multiplied(p, x.i32, y.i32, o.i32, 0'i32)
    of dtInt64: multiplied(p, x.i64, y.i64, o.i64, 0'i64)
    of dtUint8: multiplied(p, x.u8, y.u8, o.u8, 0'u8)
    of dtUint16: multiplied(p, x.u16, y.u16, o.u16, 0'u16)
    of dtUint32: multiplied(p, x.u32, y.u32, o.u32, 0'u32)
    of dtUint64: multiplied(p, x.u64, y.u64, o.u64, 0'u64)
    of dtFloat32: multiplied(p, x.f32, y.f32, o.f32, 0'f32)
    of dtFloat64: multiplied(p, x.f64, y.f64, o.f64, 0'f64)
    of dtComplex64, dtComplex128: discard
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
    result = cast[Row[float64]](addr a.buf.f64[a.offset])

  proc newLike*(a: CpuArray): CpuArray {.canFail.} =
    ## A new array of the shape of `a`, for the loop to fill, every item.
    result = fresh(newBuffer(dtFloat64, size(a.shape)), a.shape)
