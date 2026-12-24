## `a + b` on two small rows of floats, ten ways, for the post *The price of a small array*:
## a ladder from the loop by hand up to what nimarray does. Each rung is the one before with one
## thing more, written as `src/nimarray/backends/cpu.nim` writes it. Then the way down: three
## other ways to keep an array, each with fewer pieces of memory. Toys: one axis, float64 and
## float32, one operation. Nim 2 (C and JavaScript); `bench.nim` times them.

type
  Kind* = enum f32, f64
  Buffer* = ref object
    ## The numbers with their dtype, as in cpu.nim.
    frozen: bool
    case kind: Kind
    of f32: a: seq[float32]
    of f64: b*: seq[float64]
  Inner* = ref object
    ## The CPU backend's array: a buffer and how to read it, as in cpu.nim.
    buf*: Buffer
    shape*, strides*: seq[int]
    offset: int
    readOnly: bool
  Place = enum onCpu, onTape
  Outer* = ref object
    ## The array a program holds, as in dispatch.nim: which backend, and that backend's array.
    case place: Place
    of onCpu: cpu*: Inner
    of onTape: tape: ref int

# ---- Up: from the loop to the library

proc loopInto*(c: var openArray[float]; a, b: openArray[float]) =
  ## Rung 1, the loop: the answer goes into numbers that are already there.
  for i in 0 ..< a.len: c[i] = a[i] + b[i]

proc newNumbers*(a, b: seq[float]): seq[float] =
  ## Rung 2, and a new row of numbers for the answer.
  newSeq(result, a.len)
  loopInto(result, a, b)

proc newBuffer(kind: Kind; n: int): Buffer =
  case kind
  of f32: Buffer(kind: f32, a: newSeq[float32](n))
  of f64: Buffer(kind: f64, b: newSeq[float64](n))

proc fill(c, a, b: Buffer; si, sj, i0, j0, n: int) =
  ## The loop chosen by the dtype, with steps that are only known when the program runs.
  var i = i0
  var j = j0
  case a.kind
  of f32:
    for k in 0 ..< n:
      c.a[k] = a.a[i] + b.a[j]
      i += si
      j += sj
  of f64:
    for k in 0 ..< n:
      c.b[k] = a.b[i] + b.b[j]
      i += si
      j += sj

proc withDtype*(a, b: Buffer): Buffer =
  ## Rung 3, and the numbers know their dtype: they live in a `Buffer`.
  if a.kind != b.kind: raise newException(ValueError, "two dtypes")
  let n = (if a.kind == f64: a.b.len else: a.a.len)
  result = newBuffer(a.kind, n)
  fill(result, a, b, 1, 1, 0, 0, n)

proc sameShape(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    for k in 0 ..< a.len:
      if a[k] != b[k]: result = false

proc size(shape: seq[int]): int =
  result = 1
  for n in shape: result = result * n

proc rowStrides(shape: seq[int]): seq[int] =
  newSeq(result, shape.len)
  var step = 1
  for k in countdown(shape.len - 1, 0):
    result[k] = step
    if shape[k] > 0: step = step * shape[k]

proc withShape*(a, b: Inner): Inner =
  ## Rung 4, and the array has a shape and strides.
  if not sameShape(a.shape, b.shape): raise newException(ValueError, "two shapes")
  if a.buf.kind != b.buf.kind: raise newException(ValueError, "two dtypes")
  let n = size(a.shape)
  result = Inner(buf: newBuffer(a.buf.kind, n), shape: a.shape, strides: rowStrides(a.shape))
  fill(result.buf, a.buf, b.buf, a.strides[0], b.strides[0], a.offset, b.offset, n)

proc withBackend*(a, b: Outer): Outer =
  ## Rung 5, and a program holds an array of any backend.
  if a.place != b.place: raise newException(ValueError, "two backends")
  case a.place
  of onCpu: Outer(place: onCpu, cpu: withShape(a.cpu, b.cpu))
  of onTape: a

proc copied(s: seq[int]; order: seq[int]): seq[int] =
  ## What `reordered` of cpu.nim does when there is nothing to reorder: it hands back a copy.
  if order.len == 0: return s
  newSeq(result, s.len)
  for k in 0 ..< order.len: result[k] = s[order[k]]

proc withCopies*(a, b: Outer): Outer =
  ## Rung 6, and the shape and the two strides are copied before the walk, as `binary` of
  ## cpu.nim does to be able to walk in another order.
  if a.place != b.place: raise newException(ValueError, "two backends")
  let x = a.cpu
  let y = b.cpu
  if not sameShape(x.shape, y.shape): raise newException(ValueError, "two shapes")
  let order: seq[int] = @[]
  let shape = copied(x.shape, order)
  let xs = copied(x.strides, order)
  let ys = copied(y.strides, order)
  let n = size(shape)
  let c = Inner(buf: newBuffer(x.buf.kind, n), shape: x.shape, strides: rowStrides(x.shape))
  fill(c.buf, x.buf, y.buf, xs[0], ys[0], x.offset, y.offset, n)
  Outer(place: onCpu, cpu: c)

type Walk = object
  ## How to visit the items in as few straight runs as possible, as in cpu.nim: with one axis,
  ## one run and four empty seqs.
  outer, sx, sy, index: seq[int]
  i, j, n, si, sj, runs: int
  started: bool

proc emptyWalk(): Walk =
  result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: 0, j: 0, n: 1, si: 0, sj: 0,
                runs: 0, started: false)

proc walk2(result: var Walk; shape, xs: seq[int]; xo: int; ys: seq[int]; yo: int) =
  result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: xo, j: yo, n: 1, si: 0, sj: 0,
                runs: 0, started: false)
  for k in countdown(shape.len - 1, 0):
    if result.n == 1:
      result.n = shape[k]
      result.si = xs[k]
      result.sj = ys[k]
  result.runs = 1

proc withWalk*(a, b: Outer): Outer =
  ## Rung 7, and what is left to walk is written down in an object, made empty and then again.
  if a.place != b.place: raise newException(ValueError, "two backends")
  let x = a.cpu
  let y = b.cpu
  if not sameShape(x.shape, y.shape): raise newException(ValueError, "two shapes")
  let order: seq[int] = @[]
  var w = emptyWalk()
  walk2(w, copied(x.shape, order), copied(x.strides, order), x.offset, copied(y.strides, order), y.offset)
  let c = Inner(buf: newBuffer(x.buf.kind, size(x.shape)), shape: x.shape, strides: rowStrides(x.shape))
  fill(c.buf, x.buf, y.buf, w.si, w.sj, w.i, w.j, w.n)
  Outer(place: onCpu, cpu: c)

# ---- Down: other ways to keep the same array

const maxAxes = 4
type
  Axes = array[maxAxes, int]
  Inline* = ref object
    ## The shape and the strides inside the array itself: room for four axes.
    buf*: Buffer
    axes: int
    shape, strides: Axes
    offset: int
  InlineOuter* = ref object
    case place: Place
    of onCpu: cpu*: Inline
    of onTape: tape: ref int
  Flat* = ref object
    ## One object for the array, its backend and how to read it. Only the numbers are apart,
    ## with their dtype, since views share them.
    place: Place
    buf*: Buffer
    axes: int
    shape, strides: Axes
    offset: int

template inlineSame(a, b: untyped): bool =
  var same = a.axes == b.axes
  for k in 0 ..< a.axes:
    if a.shape[k] != b.shape[k]: same = false
  same

template inlineAnswer(T: typedesc; a, b: untyped): untyped =
  if not inlineSame(a, b): raise newException(ValueError, "two shapes")
  if a.buf.kind != b.buf.kind: raise newException(ValueError, "two dtypes")
  var n = 1
  for k in 0 ..< a.axes: n = n * a.shape[k]
  let c = T(buf: newBuffer(a.buf.kind, n), axes: a.axes, shape: a.shape)
  var step = 1
  for k in countdown(a.axes - 1, 0):
    c.strides[k] = step
    step = step * a.shape[k]
  fill(c.buf, a.buf, b.buf, a.strides[0], b.strides[0], a.offset, b.offset, n)
  c

proc shapeInside*(a, b: InlineOuter): InlineOuter =
  ## Four pieces of memory: the array, the backend's array, the buffer, the numbers.
  if a.place != b.place: raise newException(ValueError, "two backends")
  InlineOuter(place: onCpu, cpu: inlineAnswer(Inline, a.cpu, b.cpu))

proc oneObject*(a, b: Flat): Flat =
  ## Three pieces: the array, the buffer, the numbers.
  if a.place != b.place: raise newException(ValueError, "two backends")
  inlineAnswer(Flat, a, b)

# ---- Making one of each, from numbers

proc toBuffer*(x: seq[float]): Buffer = Buffer(kind: f64, b: x)
proc toInner*(x: seq[float]): Inner = Inner(buf: toBuffer(x), shape: @[x.len], strides: @[1])
proc toOuter*(x: seq[float]): Outer = Outer(place: onCpu, cpu: toInner(x))
proc toInline*(x: seq[float]): InlineOuter =
  InlineOuter(place: onCpu, cpu: Inline(buf: toBuffer(x), axes: 1, shape: [x.len, 0, 0, 0], strides: [1, 0, 0, 0]))
proc toFlat*(x: seq[float]): Flat =
  Flat(place: onCpu, buf: toBuffer(x), axes: 1, shape: [x.len, 0, 0, 0], strides: [1, 0, 0, 0])
