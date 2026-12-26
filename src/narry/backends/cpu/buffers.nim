## Internal: what every module of the CPU backend stands on: the buffer, the array (a way to read a buffer), the order
## a new answer lies in memory, and the walk over the items. `cpu.nim` says how they fit together.
import ../../dtypes, ../../values, ../../shapes
import ../../compat/[failing, numbers, rows]
include ../../compat/canfail

type
  Buffer* = ref object
    ## The numbers, one after the other, of the dtype's own type. A complex number is two floats that follow
    ## each other, so a buffer is never complex: it is one of floats, twice as long.
    ## `frozen` is the read-only mark, on the
    ## numbers and not on an array, so that it holds through every name (decision 0020).
    frozen*: bool
    case dtype*: DType
    of dtBool: b*: Numbers[bool]
    of dtInt8: i8*: Numbers[int8]
    of dtInt16: i16*: Numbers[int16]
    of dtInt32: i32*: Numbers[int32]
    of dtInt64: i64*: Numbers[int64]
    of dtUint8: u8*: Numbers[uint8]
    of dtUint16: u16*: Numbers[uint16]
    of dtUint32: u32*: Numbers[uint32]
    of dtUint64: u64*: Numbers[uint64]
    of dtFloat32: f32*: Numbers[float32]
    of dtFloat64: f64*: Numbers[float64]
    of dtComplex64, dtComplex128: discard

  CpuArray* = ref object
    ## The CPU backend's array: a buffer and how to read it. It is never changed once made
    ## (a view is a new one), and it is a `ref` so that handing it on copies nothing.
    buf*: Buffer
    dt*: DType           # the buffer's own, or the complex dtype whose parts the buffer holds
    shape*: seq[int]
    strides*: seq[int]   # in items, one per axis; negative for an axis read backwards
    offset*: int         # the position in the buffer of the first item
    readOnly*: bool      # this view only: a broadcast view repeats items, so it is not written

  Walk* = object
    ## How to visit every item of one or two arrays in reading order: as few straight runs
    ## as possible. A run starts at `i` (and `j` in the second array), has `n` items, and steps
    ## by `si` (and `sj`). Whole arrays that are one block are one run.
    outer*: seq[int]     # the lengths of the axes that could not be merged into the run
    sx*, sy*: seq[int]    # the strides along those axes
    index*: seq[int]     # where we are along them
    i*, j*: int
    n*, si*, sj*: int
    runs*: int           # how many runs are left
    started*: bool

proc newBuffer*(dtype: DType; n: int; zeros = false): Buffer {.canFail.} =
  ## A buffer for `n` items of the dtype, which the caller writes, every one; or `n` zeros.
  case dtype
  of dtBool: result = Buffer(frozen: false, dtype: dtBool, b: newNumbers[bool](n, zeros))
  of dtInt8: result = Buffer(frozen: false, dtype: dtInt8, i8: newNumbers[int8](n, zeros))
  of dtInt16: result = Buffer(frozen: false, dtype: dtInt16, i16: newNumbers[int16](n, zeros))
  of dtInt32: result = Buffer(frozen: false, dtype: dtInt32, i32: newNumbers[int32](n, zeros))
  of dtInt64: result = Buffer(frozen: false, dtype: dtInt64, i64: newNumbers[int64](n, zeros))
  of dtUint8: result = Buffer(frozen: false, dtype: dtUint8, u8: newNumbers[uint8](n, zeros))
  of dtUint16: result = Buffer(frozen: false, dtype: dtUint16, u16: newNumbers[uint16](n, zeros))
  of dtUint32: result = Buffer(frozen: false, dtype: dtUint32, u32: newNumbers[uint32](n, zeros))
  of dtUint64: result = Buffer(frozen: false, dtype: dtUint64, u64: newNumbers[uint64](n, zeros))
  of dtFloat32: result = Buffer(frozen: false, dtype: dtFloat32, f32: newNumbers[float32](n, zeros))
  of dtFloat64: result = Buffer(frozen: false, dtype: dtFloat64, f64: newNumbers[float64](n, zeros))
  of dtComplex64: result = Buffer(frozen: false, dtype: dtFloat32, f32: newNumbers[float32](2 * n, zeros))
  of dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: newNumbers[float64](2 * n, zeros))

when not defined(js):
  proc borrowedBuffer*(dtype: DType; first: pointer; n: int; release: Release; owner: pointer): Buffer =
    ## A buffer on `n` numbers that are already there (`numbers.nim`), a complex number being two of them.
    case dtype
    of dtBool: result = Buffer(frozen: false, dtype: dtBool, b: borrowedNumbers[bool](first, n, release, owner))
    of dtInt8: result = Buffer(frozen: false, dtype: dtInt8, i8: borrowedNumbers[int8](first, n, release, owner))
    of dtInt16: result = Buffer(frozen: false, dtype: dtInt16, i16: borrowedNumbers[int16](first, n, release, owner))
    of dtInt32: result = Buffer(frozen: false, dtype: dtInt32, i32: borrowedNumbers[int32](first, n, release, owner))
    of dtInt64: result = Buffer(frozen: false, dtype: dtInt64, i64: borrowedNumbers[int64](first, n, release, owner))
    of dtUint8: result = Buffer(frozen: false, dtype: dtUint8, u8: borrowedNumbers[uint8](first, n, release, owner))
    of dtUint16: result = Buffer(frozen: false, dtype: dtUint16, u16: borrowedNumbers[uint16](first, n, release, owner))
    of dtUint32: result = Buffer(frozen: false, dtype: dtUint32, u32: borrowedNumbers[uint32](first, n, release, owner))
    of dtUint64: result = Buffer(frozen: false, dtype: dtUint64, u64: borrowedNumbers[uint64](first, n, release, owner))
    of dtFloat32: result = Buffer(frozen: false, dtype: dtFloat32, f32: borrowedNumbers[float32](first, n, release, owner))
    of dtFloat64: result = Buffer(frozen: false, dtype: dtFloat64, f64: borrowedNumbers[float64](first, n, release, owner))
    of dtComplex64: result = Buffer(frozen: false, dtype: dtFloat32, f32: borrowedNumbers[float32](first, n, release, owner))
    of dtComplex128: result = Buffer(frozen: false, dtype: dtFloat64, f64: borrowedNumbers[float64](first, n, release, owner))

proc fresh*(buf: Buffer; shape: seq[int]): CpuArray =
  result = CpuArray(buf: buf, dt: buf.dtype, shape: shape, strides: rowStrides(shape), offset: 0, readOnly: false)

proc freshAs*(buf: Buffer; dtype: DType; shape: seq[int]): CpuArray =
  ## The same, when the buffer may hold complex numbers.
  result = fresh(buf, shape)
  result.dt = dtype

# ---- The order a fresh answer lies in memory
#
# An elementwise operation can put its answer in memory in any order of the axes, and NumPy
# keeps the order its arguments have: the sum of two transposed arrays is a transposed array.
# So the loop reads its arguments straight through, and a sum of the answer adds in the order
# NumPy adds in, which is seen in the last bits of a variance.

proc swaps*(outer, inner: int; strides: openArray[seq[int]]): int =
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

proc memoryOrder*(shape: seq[int]; strides: openArray[seq[int]]): seq[int] =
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

proc reordered*(s, order: seq[int]): seq[int] =
  ## A shape or strides with the axes in another order; as they are when the order is empty.
  if order.len == 0: return s
  result = newSeq[int](s.len)
  var k = 0
  while k < order.len:
    result[k] = s[order[k]]
    k = k + 1

proc fresh*(buf: Buffer; shape, order: seq[int]): CpuArray =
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

proc asPairs*(a: CpuArray): CpuArray =
  ## The array of floats a complex array is made of: its shape and an axis of length 2, last.
  result = CpuArray(buf: a.buf, dt: a.buf.dtype, shape: a.shape, strides: a.strides, offset: 2 * a.offset,
                    readOnly: a.readOnly)
  var k = 0
  while k < a.strides.len:
    result.strides[k] = 2 * a.strides[k]
    k = k + 1
  result.shape.add 2
  result.strides.add 1

proc fromPairs*(a: CpuArray): CpuArray =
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

proc withAxis*(a: CpuArray): CpuArray =
  ## The array with an axis of length 1 at the end: a mask, beside an array of pairs.
  result = CpuArray(buf: a.buf, dt: a.dt, shape: a.shape, strides: a.strides, offset: a.offset, readOnly: a.readOnly)
  result.shape.add 1
  result.strides.add 0

proc part*(a: CpuArray; which: int): CpuArray =
  ## The real parts (0) or the imaginary parts (1), where they are: a view that steps over the
  ## others, so writing into it writes into the complex array.
  result = asPairs(a)
  result.shape = a.shape
  result.strides.setLen(a.shape.len)
  result.offset = result.offset + which

# ---- Walking the items

proc walk2*(result: var Walk; shape, xs: seq[int]; xo: int; ys: seq[int]; yo: int) =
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

proc walk1*(result: var Walk; a: CpuArray) =
  walk2(result, a.shape, a.strides, a.offset, a.strides, a.offset)

proc walkInOrder*(result: var Walk; a: CpuArray; order: seq[int]) =
  if order.len == 0:
    walk1(result, a)
    return
  let strides = reordered(a.strides, order)
  walk2(result, reordered(a.shape, order), strides, a.offset, strides, a.offset)

proc emptyWalk*(): Walk =
  when defined(js): result.n = 1               # an object handed to `result` is copied there
  else:
    result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: 0, j: 0, n: 1, si: 0, sj: 0,
                  runs: 0, started: false)

proc nextRun*(w: var Walk): bool =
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

proc takeInnermost*(w: var Walk; rows, stepI, stepJ: var int) =
  ## Takes the innermost of the outer axes out of the walk, for a loop that goes along it by itself.
  let k = w.outer.len - 1
  if k >= 0 and w.runs > 0:
    rows = w.outer[k]
    stepI = w.sx[k]
    stepJ = w.sy[k]
    w.runs = w.runs div rows
    w.outer.setLen k
    w.sx.setLen k
    w.sy.setLen k
    w.index.setLen k

template eachRun*(w: var Walk; body: untyped) =
  ## Runs `body` for every run of a walk that has been checked, with `atI` and `atJ` where it starts. When
  ## runs are short, going to the next one is what costs, and here that is two additions for all but the
  ## first of a table. It uses the walk up.
  block:
    var rows = 1
    var stepI = 0
    var stepJ = 0
    takeInnermost(w, rows, stepI, stepJ)
    while nextRun(w):
      var atI {.inject.} = w.i
      var atJ {.inject.} = w.j
      var row = 0
      while row < rows:
        body
        atI = atI + stepI
        atJ = atJ + stepJ
        row = row + 1

proc checkWalk*(w: Walk; xlen, ylen, zlen: int) {.canFail.} =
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
    fail("a loop would leave the numbers of its array: a mistake of narry's, please report it")

const uncounted* = high(int)
  # the length of the answer, for a loop that does not write one from its start to its end

template runsBy*(w: var Walk; bySi, bySj: int; body: untyped) =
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

template pairs*(w: var Walk; xlen, ylen, zlen: int; body: untyped) =
  ## Runs `body` once per item, in reading order, with `i` the position in the first row,
  ## `j` in the second, and `k` the count: the position in a fresh answer. The rows have
  ## `xlen`, `ylen` and `zlen` numbers, and the whole walk is checked against them before it
  ## starts: inside, nothing is. It uses the walk up.
  checkWalk(w, xlen, ylen, zlen)
  runsBy(w, w.si, w.sj, body)

template quickPairs*(w: var Walk; xlen, ylen, zlen: int; body: untyped) =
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

proc bufferLen*(x: Buffer): int =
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
