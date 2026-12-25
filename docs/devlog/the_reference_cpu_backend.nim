## devlog: 24 Dec 2026 E build.2 | The reference CPU backend | The step that replaces the toy: an array is a small way to read a buffer of numbers held at their real width, a loop is chosen once per call, and views, broadcasting and promotion agree with NumPy on three targets.
## kind: build
import std/[strutils, strformat, json, os]
import nimib
import ../blocks
import nimarray
import ../../tools/difftest
import ../../reference/chains
import nimarray/draw

nbInit
nb.usePost()
nb.builtWith("src/nimarray/backends/cpu.nim", "The backend itself, whole, as it is today (the post quotes it as it was on 24 December 2026).")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: this step added the cases of broadcasting and of the views.")
nb.builtWith("tools/chains.py", "Asks NumPy for the shape, strides, offset and sharing of 1096 chains of views.")
nb.builtWith("tools/conformance.nim")
nb.builtWith("src/nimarray/draw.nim", "The drawing module of the library, which draws the arrays of this post since the step *A standard way to draw an array*.")

let here = docsDir / "devlog" / "data" / "the_reference_cpu_backend"
let measured = parseFile(here / "measured.json")
let once = parseFile(here / "once.json")
proc c(key, field: string): float = measured["backend"][0][key][field].getFloat
proc js(key, field: string): float = measured["backend"][1][key][field].getFloat
proc ty(key, field: string): float = measured["typed_array"][key][field].getFloat
proc d1(x: float): string = formatFloat(x, ffDecimal, 1)
proc d0(x: float): string = $int(x + 0.5)
proc times(a, b: float): string = formatFloat(a / b, ffDecimal, 1)

# the conformance test, run when the page is built
let promotionTally = promotion(true)
let cpuTally = conformance(bkCpu, true)
let tapeTally = conformance(bkTape, true)
doAssert promotionTally.errors == 0 and cpuTally.errors == 0 and tapeTally.errors == 0
let nChains = viewChains.strip.splitLines.len - 1
doAssert nChains > 1000

proc picture(view: Array; memory: seq[int]): string =
  ## A drawing of a real array. When this post was written the drawing code was the toy's, of
  ## *Pictures of an array*, handed the real shape, strides and offset; since the step *A
  ## standard way to draw an array* it is the library's own `draw`, which reads the memory
  ## from the array itself.
  doAssert toInts(asarray(memory(view))) == memory
  draw(view, memory = true, notes = true, style = false)

nbText: &"""
The step [One array, two backends](../one-array-two-backends/) left nimarray with one array
type and two toy backends. The one that computed held its numbers in the library's exchange
format, could not share them, and knew nothing of views. This step replaces it with the
**reference CPU backend**: the implementation every other backend will be measured against.
The tape, the toy that records, stays, so there are still two backends and one conformance
test for both.

## The findings, first

- **An array is a small way to read a buffer.** The buffer is one row of numbers at their
  real width (an `int8` takes one byte), behind a reference. The array is a shape, strides
  and an offset. A reshape, a slice, a transposition, a flip and a broadcast make a new small
  array on the same buffer and move no number.
- **It agrees with NumPy** on {cpuTally.casesCompared} cases of the referee
  ({cpuTally.values} values) and on the shape, strides, offset and sharing of {nChains}
  chains of views, on Nim 2, on Nimony and on JavaScript. The tape passes
  {tapeTally.casesCompared} of the same cases and says plainly that it has no views
  ({tapeTally.lacking} cases).
- **A loop is chosen once per call**, from the dtype and the operation, by templates that
  write one loop per dtype. On large arrays this is {times(c("add_1000000", "toy"), c("add_1000000", "cpu"))}
  times faster than the toy on C and {times(js("add_1000000", "toy"), js("add_1000000", "cpu"))}
  times on JavaScript, where it now runs at the speed of a loop written by hand.
- **A view costs nothing to read.** Adding transposed, reversed or broadcast arrays takes
  about the same time per element as adding two plain blocks.
- **One element is a `Scalar`**, a number and its dtype, not a whole array of one: reading
  elements one by one is {times(c("read", "toy"), c("read", "scalar"))} times cheaper on C.
- **Two things got worse or stayed bad, and are written down**: a tiny array is dear (four
  small objects per array), and integers narrower than 64 bits are slow on JavaScript.
- **The backend chosen at run time does not block joining two loops into one.** What blocks
  it is computing at every operator. Measured below, with what Nimony's `avoidtemps` could
  and could not do here.
- **Four decisions**: read-only is on the numbers (0020, Pietro's), strides count items
  (0021), one element is a `Scalar` (0022), `Array` is a reference (0023). The last three
  are proposed and wait for Pietro, at the end.

## What an array is now

Twelve numbers in a row, read as three rows of four:
"""

nbCode:
  let numbers = @[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
  let a = reshape(asarray(numbers), @[3, 4])
  echo a
  echo "shape ", shape(a), "  strides ", strides(a), "  offset ", offset(a)

nbText: """
The **shape** says how many steps there are along each axis. The **strides** say how far one
step goes in the buffer: one step down a column jumps 4 numbers, one step along a row jumps 1.
The **offset** is where the first item is. That is all an array is, beside its buffer. Here it
is drawn: the buffer on top with the jumps, the array under it.
"""

nbSvg picture(a, numbers), "The array `a`. Top: the buffer, twelve numbers in a row, with one arrow per stride. Bottom: the same numbers read as 3 rows of 4."

nbText: """
Now three other arrays made from `a`. None of them copies a number: each is a new shape,
new strides and a new offset on the same buffer.
"""

nbCode:
  let t = matrixTranspose(a)              # a.T in NumPy
  let odd = slice(a, 1, 1, unset, 2)      # a[:, 1::2]: every second column, from column 1
  let back = flip(a, 0)                   # a[::-1]: the rows from the last to the first
  for (name, v) in [("t", t), ("odd", odd), ("back", back)]:
    echo name, ": shape ", shape(v), "  strides ", strides(v), "  offset ", offset(v),
         "  shares with a: ", sharesMemory(a, v)

nbSvg picture(t, numbers), "`t`, the transposition: the two strides swap places. A step down now jumps 1, a step right jumps 4. The buffer is the one above."
nbSvg picture(odd, numbers), "`odd`, every second column from column 1: the offset moves to 1 and the stride along a row doubles. Numbers the array does not read stay in the buffer, greyed."
nbSvg picture(back, numbers), "`back`, the rows in reverse: the offset moves to the start of the last row and the stride down is negative."

nbHowMade """
Nothing in these pictures is typed: the library's `draw` reads the shape, the strides, the offset and the memory from the array itself. An arrow is as long as the stride, and a tile the array does not read is greyed.
""" & codeOf("", "picture") & """

**References**

- How `draw` works: [A standard way to draw an array](../a-standard-way-to-draw-an-array/).
- Where the picture comes from: [Pictures of an array](../pictures-of-an-array/).
"""

nbText: """
The whole backend is in one file, `src/nimarray/backends/cpu.nim` (it is folded at the end of
this page). These are its two types:

```nim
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
```

And this is `Array`, the one type a program sees, in `backend.nim`. It has one branch per
backend, as decision 0018 said, and is now a reference:

```nim
  Array* = ref object
    ## An array. What it holds is its `dtype`, a value (decision 0011); where its numbers live
    ## is its `backend`, a value too (decision 0015).
    case bk: Backend
    of bkCpu: cpu: CpuArray
    of bkTape: tape: TapeArray
```

**Why a buffer is a variant with one seq per dtype.** The reference implementation uses no
pointer and no `cast`, because it must also run in a browser (decision 0008), where a number
has no address. So "a block of bytes that a dtype gives meaning to", which is NumPy's buffer,
is not available. A seq of the dtype's own type is, on all three targets, and it holds an
`int8` in one byte on C. A variant object with one typed seq per branch is plain Nim that Nim
2, Nimony and `nim js` all compile.

**Why two references.** `Buffer` is a `ref` so that two arrays can read the same numbers:
that is what `b = a` and every view need (decision 0014). `CpuArray` is a `ref` too, for
another reason, measured below: Nim's JavaScript backend copies an object each time it is
returned, with its shape and strides.

**Why an array is never changed once made.** A view is a *new* `CpuArray`. Nothing ever
edits the shape or the strides of an existing one, so an array handed to someone else cannot
change under them. Only the numbers can change, through `setItem`.
"""

nbCode:
  var first = asarray(@[1.0, 2.0, 3.0])
  var second = first                  # shares: the same numbers under two names
  setItem(second, [0], scalar(99.0))
  echo first
  var apart = copy(first)             # a copy is asked for
  setItem(apart, [0], scalar(0.0))
  echo first, " ", apart

nbText: """
## Strides count items

NumPy counts strides in bytes: its `a` above has strides `(32, 8)`. nimarray counts them in
**items**: `(4, 1)`, whatever the dtype. The reason is the buffer: a seq is indexed by item,
and there are no bytes to count. The side quest
[Pictures of an array](../pictures-of-an-array/) left this choice to this step, and it is
[decision 0021](../../decisions/), proposed.

With strides in items, finding an element is one sum, the same for every dtype:

```nim
proc position(a: CpuArray; index: openArray[int]): int {.canFail.} =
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
```

What byte strides can do and these cannot: read one half of a complex number, or one field of
a record, as a view. Complex numbers are not built yet; when they are, that needs its own
answer. And the step that hands a buffer to C multiplies by the item size, in one place.

## The views

Each view is a few lines, because each only computes a shape, strides and an offset. A slice
along one axis, with Python's rules for `start:stop:step`:

```nim
proc slice*(a: CpuArray; axis, start, stop, step: int): CpuArray {.canFail.} =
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
```

A permutation of the axes (a transposition is the permutation that swaps the last two):

```nim
proc permute*(a: CpuArray; axes: seq[int]): CpuArray {.canFail.} =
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
```

A broadcast, the standard's rule for reading an array as a larger shape. An axis that is
stretched gets a stride of **0**: every step along it lands on the same item.

```nim
proc broadcastStrides*(shape, strides, to: seq[int]; ok: var bool): seq[int] =
  ok = shape.len <= to.len
  result = newSeq[int](to.len)
  if not ok: return
  let extra = to.len - shape.len
  var k = 0
  while k < shape.len:
    if shape[k] == to[k + extra]: result[k + extra] = strides[k]
    elif shape[k] == 1: result[k + extra] = 0
    else: ok = false
    k = k + 1
```

```nim
proc broadcastTo*(a: CpuArray; shape: seq[int]): CpuArray {.canFail.} =
  var ok = false
  let strides = broadcastStrides(a.shape, a.strides, shape, ok)
  if not ok: fail("the shape " & shapeText(a.shape) & " does not broadcast to " & shapeText(shape))
  result = CpuArray(buf: a.buf, shape: shape, strides: strides, offset: a.offset, readOnly: true)
```
"""

nbCode:
  let row = asarray(@[1, 2, 3])
  let wide = broadcastTo(row, @[2, 3])
  echo wide
  echo "strides ", strides(wide), "  shares with row: ", sharesMemory(row, wide),
       "  writeable: ", writeable(wide)

nbSvg picture(wide, @[1, 2, 3]), "`wide`: three numbers in the buffer, read as two rows. The stride down is 0, so the second row is the first one again (drawn lighter)."

nbText: """
A broadcast view is read-only, as NumPy's is: one item stands for many, so writing "one
element" would change a whole column.

### Reshape: a view when it can be

A reshape keeps the items in reading order and changes the shape. Often new strides can read
the same buffer that way; sometimes none can (after a transposition, the reading order is no
longer the buffer's order), and then the numbers must be copied. NumPy has an exact rule for
which, and the side quest *Pictures of an array* had already ported it and checked it. This
step moved it into the library (`src/nimarray/reshaping.nim`, a port of a part of NumPy's
`shape.c`, with its header and its line in `NOTICE`) and uses it:

```nim
proc reshape*(a: CpuArray; shape: seq[int]; mode: CopyMode): CpuArray {.canFail.} =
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
```
"""

nbCode:
  let m = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  let mt = matrixTranspose(m)
  echo "reshape of a block shares: ", sharesMemory(m, reshape(m, @[3, 2]))
  echo "reshape of a transposition shares: ", sharesMemory(mt, reshape(mt, @[6]))
  echo "with copy = false it fails instead: ", fails(reshape(mt, @[6], copy = false))
  echo reshape(mt, @[-1])               # one length may be -1: it is worked out

nbText: &"""
### How the views are checked

Two ways, because a view can be wrong in two ways. Its **values** are checked by the referee:
this step added cases for `reshape`, `permute_dims`, `matrix_transpose`, `flip`,
`broadcast_to` and slices to `tools/reference.py`, before any code, as the rule says. Its
**layout** is checked against NumPy's own: `tools/chains.py` asks NumPy for the shape, the
strides, the offset and whether the buffer is shared, after each of {nChains} chains of up to
three views in a row (a slice of a transposition of a reshape, and so on), and
`tests/test_views.nim` compares every one. A backend that copied where NumPy shares would
give the right values and fail here.

### A backend may have no views

The tape records operations and has no buffer to look at until it runs. So views are a
capability, like indexing was: a fourth concept, `Viewed`, which the CPU backend satisfies
and the tape does not.
"""

nbText: """
```nim
  Viewed* = concept
    ## A backend whose arrays are ways to read a block of numbers: a shape, strides and an
    ## offset, so that a reshape, a slice, a transposition and a broadcast copy nothing.
    proc strides(a: Self): seq[int]
    proc offset(a: Self): int
    proc sharesMemory(a, b: Self): bool
    proc reshape(a: Self; shape: seq[int]; mode: CopyMode): Self
    proc permute(a: Self; axes: seq[int]): Self
    proc slice(a: Self; axis, start, stop, step: int): Self
    proc broadcastTo(a: Self; shape: seq[int]): Self
```

In `backend.nim`, the one module that names the backends, every view goes through a `case`
like this one, and the tape's branch answers with a message:

```nim
proc lacks(b: Backend; what: string) {.canFail.} =
  fail("the backend " & name(b) & " has no " & what)
```

```nim
proc reshaped(a: Array; shape: seq[int]; mode: CopyMode): Array {.canFail.} =
  result = a
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: reshapeOn(a.cpu, shape, mode))
  of bkTape: lacks(a.bk, "views: move the array to another backend first")
```
"""

nbCode:
  let onTape = asarray(@[1.0, 2.0, 3.0, 4.0], dtFloat64, bkTape)
  echo "the tape has views: ", has(bkTape, capViews)
  try:
    discard reshape(onTape, @[2, 2])
  except ArrayError as e:
    echo e.msg
  echo reshape(to(onTape, bkCpu), @[2, 2])

nbText: """
## A loop chosen once per call

This is the part of the backend that took the most care. The toy computed like this: for
each element, look at the dtype, look at the operation, compute, store wide. The two looks
cost little on a float, but they are in the way of everything a compiler can do with a loop,
and every number was held in 8 bytes.

Here the looks happen **once per call**, and the loop that follows has nothing left to
choose. The path of `a + b`, from your program to the loop:
"""

nbMermaid """flowchart TD
  U["your program: a + b"] --> F["functions.nim: add calls apply. Same dtype? If not, promote both"]
  F --> K["backend.nim: binary. Which backend? One case"]
  K --> C["cpu.nim: binary. Same shape? If not, broadcast the strides. Plan the walk, make the answer's buffer"]
  C --> P["Which family of dtype? float, signed, unsigned or bool. One case"]
  P --> T["floatArithmetic: which dtype? One case. Which operation? One case"]
  T --> L["the loop: answer k = x at i + y at j, once per element, nothing left to choose"]
""", "Six boxes. The first five each choose something once per call. Only the last one runs once per element."

nbText: """
### The walk: every item, in as few straight runs as possible

Two arrays of the same shape may be laid out differently in their buffers (one a block, one a
transposition). The loop needs, for each element, a position `i` in the first buffer and `j`
in the second. A `Walk` gives them as **runs**: stretches where both positions advance by a
fixed step.

```nim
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
```

```nim
proc walk2(result: var Walk; shape, xs: seq[int]; xo: int; ys: seq[int]; yo: int) =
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
```

The trick is in the middle `elif`: going from the last axis backwards, an axis is merged
into the run when one step along it is exactly a whole run of the axes after it. For two
plain blocks every axis merges, and the whole array is **one run**: a single loop from 0 to
n. For a transposition, the last axis is a run and the others are counted like an odometer:

```nim
proc nextRun(w: var Walk): bool =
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
```

`pairs` is a template: its body is pasted inside the inner `while`, so the loop is written
out wherever it is used, with `i`, `j` and `k` (the position in the fresh answer) in hand.

### One loop per dtype, written by templates

A buffer holds numbers at their own width; the arithmetic is written once, wide (on a
`float64`, an `int64`, a `uint64`), in `kernels.nim`. So a loop must read narrow, compute
wide, store narrow. *How* to read and store depends on the dtype, and must not be asked for
every element. A template per family asks once:

```nim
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
```

`body` is the loop. It appears twice, once per branch, so it is compiled twice: once reading
`f32` seqs and rounding to single precision, once reading `f64` seqs. Inside each copy,
`xget`, `yget` and `oput` are fixed. `signedTrio` and `unsignedTrio` do the same for the four
signed and four unsigned integers, and also give `nbits`, the width to wrap to.

The operation is fixed the same way. The kernel is a `case` over the operation:

```nim
proc binaryFloat*(op: BinaryOp; a, b: float): float {.inline.} =
  case op
  of bAdd: result = a + b
  of bSubtract: result = a - b
  of bMultiply: result = a * b
  of bDivide: result = a / b
  else: result = 0.0
```

and this template turns the operation into a **constant** inside each branch:

```nim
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
```

A kernel called with a constant operation, and marked `inline`, is left with one branch by
the compiler. Put together, the arithmetic of a whole family is three lines:

```nim
proc floatArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, o):
    perFloatArithmetic(op):
      pairs(w): oput(k, binaryFloat(theOp, xget(i), yget(j)))

proc signedArithmetic(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  signedTrio(x, y, o):
    perIntegerArithmetic(op):
      pairs(w): oput(k, binarySigned(theOp, xget(i), yget(j), nbits))
```

Read `floatArithmetic` from the outside in: for each of 2 dtypes, for each of 4 operations,
one loop over the walk that reads, adds (or subtracts, multiplies, divides) and stores. Eight
loops in the program, written once. The integers get 4 dtypes by 5 operations, twice.

**Why templates and not generics.** A generic procedure over the element type is the obvious
way to say "the same loop for every dtype". It was tried and dropped: on Nimony a generic
that makes a seq of `T` must constrain `T` with a concept that Nim 2 does not have, and the
buffer is a variant, so something must still turn a run-time dtype into a type. The templates
do both jobs in plain code both compilers accept. There was one trap, now on the page
[Nim 2 and Nimony](../../two-compilers/): Nimony checks a template when it is declared, so a
template may not use a name that another template injects. That is why the loops are
written in *procedures* (`floatArithmetic`), which pass the loop as a body.

**Why many small procedures.** The first version had every loop of `binary` in one
procedure. On C that is fine. On JavaScript it was ten times slower: V8 did not optimise a
function of thousands of lines. One small procedure per family fixed it (numbers below).

And `binary` itself, which chooses the family and plans the walk:

```nim
proc binary*(op: BinaryOp; a, b: CpuArray): CpuArray {.canFail.} =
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
```

A known weak spot from the last step is closed here only in part. The toy's kernels ended in
`else`, so a forgotten operation was caught by the conformance test and not by the compiler.
The kernels still end in `else` (a float kernel has no answer for `logical_and`); the
templates `per...` name each operation, but an operation left out of one still compiles. The
net is still the conformance test, which runs every operation on every dtype against NumPy.

### Broadcasting costs nothing extra

Nothing in the loop knows about broadcasting. `binary` asks `broadcastStrides` for the
strides that read each array in the common shape, and the walk does the rest: a stretched
axis has a stride of 0, so `i` simply does not move along it.
"""

nbCode:
  let column = reshape(asarray(@[10.0, 20.0]), @[2, 1])
  let across = asarray(@[1, 2, 3], dtInt8)
  echo column + across                # shapes (2, 1) and (3,) broadcast to (2, 3)
  echo name(dtype(column + across))   # int8 with float64 promotes to float64
  echo "shapes that do not fit fail: ", fails(asarray(@[1, 2]) + asarray(@[1, 2, 3]))

nbText: """
Promotion is the function's job, not the backend's, as before. One thing changed in `apply`:
it no longer converts an array that already has the right dtype.

```nim
proc apply*(op: BinaryOp; x1, x2: Array): Array {.canFail.} =
  let d1 = dtype(x1)
  let d2 = dtype(x2)
  if d1 == d2: result = binary(op, x1, x2)
  else:
    let t = resultType(d1, d2)
    result = binary(op, astype(x1, t, copy = false), astype(x2, t, copy = false))
```

## One element is a Scalar

The last step answered one element as a whole `Values`: a dtype, a shape, and three seqs.
That is too heavy for a loop over elements. Now one element is a `Scalar`:

```nim
type
  Scalar* = object
    ## One number and its dtype.
    dtype*: DType
    f*: float
    i*: int64
    u*: uint64
```

It is the wide form of one number: `f` for a float, `i` for a signed integer or a bool, `u`
for an unsigned integer. Reading one makes no seq:

```nim
proc item*(a: CpuArray; index: openArray[int]): Scalar {.canFail.} =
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
```

An index is any list of integers. In brackets it is a Nim array, which makes no seq either.
"""

nbCode:
  var x = asarray(@[1, 2, 3], dtInt8)
  let s = item(x, [1])
  echo s, " is ", name(s.dtype), "; as a Nim int plus one: ", toInt(s) + 1
  echo "the last one: ", item(x, [-1])
  setItem(x, [0], scalar(100))
  echo x
  echo "300 into an int8 array fails: ", refuses(setItem(x, [0], scalar(300)))
  echo "1.5 into an int8 array fails: ", refuses(setItem(x, [0], scalar(1.5)))

nbText: """
A scalar written into an array takes the array's dtype, which is the standard's rule for a
Python number beside an array. Nothing is lost silently: what does not fit fails, as in
NumPy 2. This is [decision 0022](../../decisions/), proposed. It also keeps `Values` as it
was, wide: it is the format tests, the referee and pages read and write by hand, and it is
now crossed only when a whole array enters or leaves a backend. Packing it at real width, as
Burn does, would matter for loading a large file, and is left to the step that reads files.
"""

nbNote("""
Slices are functions for now: `slice(a, 1, 1, unset, 2)` for NumPy's `a[:, 1::2]`. Writing
them with brackets, so that `a[_, 1..^1]` or something like it works, is a choice about the
public face of the library and deserves its own small step with options to look at. One
element is missing too: an index that is a whole number and *drops* the axis (`a[0]` is a
row), which the side quest *Why so many dimensions?* found is the first thing a user with
three axes asks for. Both are on the roadmap, in the step *The functions*.
""", nkQuestion, "Open, for a later step: indexing with brackets")

nbText: """
## Read-only is on the numbers

Decision 0014 said an array can be marked read-only. The question was where the mark lives.
Pietro chose, on a card this morning: **on the numbers, for good**
([decision 0020](../../decisions/)). So the mark is a field of the buffer, not of an array:

```nim
proc writeable*(a: CpuArray): bool =
  result = not a.buf.frozen and not a.readOnly

proc lock*(a: var CpuArray) =
  a.buf.frozen = true

proc setItem*(a: var CpuArray; index: openArray[int]; s: Scalar) {.canFail.} =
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
```
"""

nbCode:
  var locked = asarray(@[1.0, 2.0, 3.0])
  var part = slice(locked, 0, 1)        # a view made before
  locked.writeable = false
  echo "the view is writeable: ", writeable(part)
  echo "writing through the view fails: ", refuses(setItem(part, [0], scalar(0.0)))
  echo "unlocking fails: ", refuses((locked.writeable = true))
  var mine = copy(locked)               # a copy has its own numbers
  setItem(mine, [0], scalar(0.0))
  echo mine

nbText: """
Because every name and every view reads the same buffer, the lock holds through all of them,
made before or after. A function that is handed a locked array cannot write to it by any
route, which is what makes sharing safe to hand out.

## From Nim and back, in one call

The side quest *Why arrays?* asked for two things: an array from a seq of seqs in one call,
with a row of another length an error, and the way back in one call.

```nim
proc rowsLength(count, first, this: int) {.canFail.} =
  if this != first:
    fail("row " & $count & " has " & $this & " items and the first row has " & $first &
         ": an array is a rectangle")

proc asarray*(x: seq[seq[float]]; dtype: DType = dtFloat64; backend: Backend = defaultBackend): Array {.canFail.} =
  var flat: seq[float] = @[]
  let width = (if x.len > 0: x[0].len else: 0)
  var r = 0
  while r < x.len:
    rowsLength(r, width, x[r].len)
    for v in x[r]: flat.add v
    r = r + 1
  var v = valuesOf(flat, dtype)
  v.shape = @[x.len, width]
  result = asarray(v, backend)
```
"""

nbCode:
  let grid = asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]])
  echo grid, "  shape ", shape(grid), "  ndim ", ndim(grid), "  size ", size(grid)
  echo toRows(grid)
  echo toFloats(grid)
  try:
    discard asarray(@[@[1.0, 2.0], @[3.0]])
  except ArrayError as e:
    echo e.msg

nbText: &"""
## The measurements

All of these are in `measured.json`, made by `measure.sh` and `measure.nim` (folded at the
end), on one machine: {measured["machine"].getStr}. Times are **nanoseconds per element**,
the fastest of five rounds. They move from machine to machine: read the ratios. "By hand" is
the loop one would write over two `seq[float]`. "The toy's way" is how the removed backend
computed: wide numbers, the dtype and the operation looked at for every element. JavaScript
is measured on Node, which only runs the tests: the browser is the target (decision 0008).

### Adding two float64 arrays
"""

block:
  var onC = "On C:\n\n| elements | by hand | CPU backend | the toy's way |\n|---:|---:|---:|---:|\n"
  var onJs = "On JavaScript:\n\n| elements | by hand | CPU backend | the toy's way |\n|---:|---:|---:|---:|\n"
  for n in ["4", "100", "10000", "1000000"]:
    let k = "add_" & n
    onC.add &"| {n} | {d1(c(k, \"hand\"))} | {d1(c(k, \"cpu\"))} | {d1(c(k, \"toy\"))} |\n"
    onJs.add &"| {n} | {d1(js(k, \"hand\"))} | {d1(js(k, \"cpu\"))} | {d1(js(k, \"toy\"))} |\n"
  nbText onC
  nbText onJs

nbText: &"""
Four things to read in it.

1. **On large arrays the real width wins.** At a million elements the CPU backend is
   {times(c("add_1000000", "toy"), c("add_1000000", "cpu"))} times faster than the toy's way on C
   and {times(js("add_1000000", "toy"), js("add_1000000", "cpu"))} times on JavaScript. A million
   wide numbers do not fit the processor's cache; the toy also carried three seqs per array.
2. **On JavaScript the backend runs at the speed of the loop written by hand** from ten
   thousand elements up ({d1(js("add_10000", "cpu"))} against {d1(js("add_10000", "hand"))}). The
   first version, with every loop of an operation in one procedure, took
   {once["first_version_on_node"]["add_10000_ns_per_element"].getInt} there: V8 did not
   optimise a function that large.
3. **On C it does not, yet**: {d1(c("add_10000", "cpu"))} against {d1(c("add_10000", "hand"))} at ten
   thousand, {times(c("add_10000", "cpu"), c("add_10000", "hand"))} times. Most of that is Nim's own
   run-time checks, which the loop by hand needs fewer of: each read of a variant's field
   checks the variant, each index checks its bounds. Turning them off one by one, the ratio
   went from {once["checks_on_c"]["release"].getFloat} to
   {once["checks_on_c"]["without_field_checks"].getFloat} (no field checks),
   {once["checks_on_c"]["without_field_and_bound_checks"].getFloat} (no bound checks either) and
   {once["checks_on_c"]["danger"].getFloat} with every check off. The library does not turn
   checks off for its users. A later step can take the seq out of the variant once, before
   the loop, which removes the field checks without a switch.
4. **A tiny array is dear.** Adding two arrays of four numbers costs
   {d0(c("add_4", "cpu") * 4)} ns on C, against {d0(c("add_4", "hand") * 4)} by hand: an array is
   four small objects to allocate (the `Array`, the `CpuArray`, the buffer, and the seqs of
   the shape and the strides). On JavaScript it is {d1(js("add_4", "cpu") * 4 / 1000)} microseconds,
   more than the toy's way. The first version, with `Array` and `CpuArray` plain objects,
   took {once["first_version_on_node"]["add_4_microseconds_per_call"].getFloat} microseconds there:
   that is why both are references now ([decision 0023](../../decisions/), proposed). Small
   arrays matter for some uses (a 3 by 3 rotation); making them cheap is on the roadmap.

### Other dtypes, at ten thousand elements
"""

block:
  var t = "| add of | C | C, toy's way | JS | JS, toy's way |\n|:---|---:|---:|---:|---:|\n"
  for d in ["float32", "int8", "uint8", "int64"]:
    let k = "add_" & d
    t.add &"| {d} | {d1(c(k, \"cpu\"))} | {d1(c(k, \"toy\"))} | {d1(js(k, \"cpu\"))} | {d1(js(k, \"toy\"))} |\n"
  t.add &"| sqrt of float64 | {d1(c(\"sqrt_float64\", \"cpu\"))} | {d1(c(\"sqrt_float64\", \"toy\"))} | {d1(js(\"sqrt_float64\", \"cpu\"))} | {d1(js(\"sqrt_float64\", \"toy\"))} |\n"
  nbText t

nbText: &"""
On C the narrow integers gain most, {times(c("add_int8", "toy"), c("add_int8", "cpu"))} times for
`int8`: one byte per number instead of eight. **On JavaScript the narrow integers are slow,
and slower than the toy's way**: {d1(js("add_int8", "cpu"))} ns for `int8`. The likely cause,
not profiled: the integer kernels compute in 64 bits and wrap to the width, a 64-bit integer
on JavaScript is a `BigInt`, which is slow, and here each element goes into one and comes
back to a narrow number, where the toy stayed wide. The cure would be a kernel that computes
narrow integers in the 32-bit arithmetic JavaScript is good at. It is not done here and is on
the roadmap.

### Views, at ten thousand elements
"""

block:
  var t = "| what is added | C | JS |\n|:---|---:|---:|\n"
  for (k, label) in [("one_block", "two plain blocks"), ("transposed", "two transpositions"),
                     ("block_and_transposed", "a block and a transposition"),
                     ("backwards", "two arrays read backwards"),
                     ("row_and_column", "a row and a column, broadcast"),
                     ("int8_and_float64", "an int8 array and a float64 array (promotion)")]:
    t.add &"| {label} | {d1(c(\"views\", k))} | {d1(js(\"views\", k))} |\n"
  nbText t

nbText: &"""
A view costs about what a block costs. Promotion costs a conversion of one array first, a
second pass: joining it into the loop is possible later.

### Reading elements one by one
"""

block:
  var t = "| how | C | JS |\n|:---|---:|---:|\n"
  t.add &"| `item(a, [i])`, a `Scalar`, index in brackets | {d1(c(\"read\", \"scalar\"))} | {d1(js(\"read\", \"scalar\"))} |\n"
  t.add &"| the same with the index in a seq | {d1(c(\"read\", \"scalar_seq_index\"))} | {d1(js(\"read\", \"scalar_seq_index\"))} |\n"
  t.add &"| the toy's way: a `Values` per element | {d1(c(\"read\", \"toy\"))} | {d1(js(\"read\", \"toy\"))} |\n"
  nbText t

nbText: &"""
On C a `Scalar` is {times(c("read", "toy"), c("read", "scalar"))} times cheaper than a `Values`,
and the brackets halve it again. **On JavaScript it is not cheaper**: every object returned is
copied there, and a `Scalar` is returned through three procedures on its way out. Reading elements one by one in a
browser is slow either way (hundreds of nanoseconds), and the answer for a browser is to not
do it: take the whole array out once with `toFloats`.

### Would a typed array be a better buffer in the browser?

On JavaScript a `seq[float]` is an ordinary array, not a `Float64Array`. The side quest *Why
arrays?* asked this step to measure before choosing. `typed.nim` adds two rows both ways,
into a row that exists and into a fresh one, as the backend does:
"""

block:
  var t = "| elements | seq, existing row | typed, existing row | seq, fresh row | typed, fresh row |\n|---:|---:|---:|---:|---:|\n"
  for n in ["4", "100", "10000", "1000000"]:
    let k = "n" & n
    t.add &"| {n} | {d1(ty(k, \"seq_into\"))} | {d1(ty(k, \"typed_into\"))} | {d1(ty(k, \"seq_fresh\"))} | {d1(ty(k, \"typed_fresh\"))} |\n"
  nbText t

nbText: &"""
A typed array is up to {times(ty("n10000", "seq_into"), ty("n10000", "typed_into"))} times faster
when the answer's row already exists, and slower when a small fresh one is made
({d1(ty("n100", "typed_fresh"))} against {d1(ty("n100", "seq_fresh"))} at a hundred elements),
which is what an operation does every time. So **the buffer stays a seq for now**. A typed
array buys more than speed in a browser (it can be handed to WebGL or to a worker without a
copy), so the question comes back with the first page that needs that, behind a switch in
this module, where switches are allowed.

## Does choosing the backend at run time block joining loops?

Pietro's worry, from decision 0015. `x * y + z` is two operations. Computed one after the
other, that is two loops and a whole array in between that is thrown away. Written by hand
it is one loop. "Two loops" is nimarray today; "one loop" is written by hand.
"""

block:
  var t = "| elements | C, two loops | C, one loop | JS, two loops | JS, one loop |\n|---:|---:|---:|---:|---:|\n"
  for n in ["100", "10000", "1000000"]:
    let k = "fuse_" & n
    t.add &"| {n} | {d1(c(k, \"two_loops\"))} | {d1(c(k, \"one_loop\"))} | {d1(js(k, \"two_loops\"))} | {d1(js(k, \"one_loop\"))} |\n"
  nbText t

nbText: &"""
So joining is worth {times(c("fuse_1000000", "two_loops"), c("fuse_1000000", "one_loop"))} times on
C at a million elements (part of it is the checks above), and it is the next large gain after
this step. **What blocks it is not the backend chosen at run time.** It is that `*` computes
at once: by the time `+` is called, `x * y` is already an array. That would be just as true
with the backend as a type parameter. To join the loops, something must see the whole
expression before computing, and there are two places for that, both open with one `Array`
type:

- **when the program runs**: the tape already holds the whole expression as a list of
  steps. A backend that records and then writes one loop for the list is the tape grown up;
- **when the program is compiled**: a macro or a rewrite rule that sees `x * y + z` in the
  source and calls one joined function. The joined function still chooses its loop from the
  dtype once per call, exactly as `binary` does.

The side quest *What does `a + b * c` cost?* is the place to try them.
"""

nbNote("""
Pietro remembered a Nimony feature for this, and it is in the Nimony of the pin:
[`std/deps/avoidtemps`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/deps/avoidtemps.nim),
a plugin attached to a type. It rewrites `let e = a * b + c` into `var e = a` followed by
`e *= b` and `e += c`: no array in between. It removes the temporaries; it does not join the
loops (there are still two passes).

**Could `Array` use it? Not as it is.** The rewrite starts with `var e = a` and then changes
`e` in place. That is right for a type where assignment copies. In nimarray `e = a` *shares*
(decision 0014), so `e *= b` would change `a` too. Using it would need two things: in-place
operators (`*=`, `+=`), which the standard has and nimarray has not built, and a first step
that copies. And it is Nimony only, so it would be a compatibility piece, with the plain way
as the default. Measuring what it saves belongs to the side quest above, not to this step.
""", nkNim, "Nimony's avoidtemps")

nbText: &"""
## What was not done

The roadmap listed a few things for this step that are not in it, each for a reason.

- **Aligned buffers on native builds.** Alignment matters for SIMD, which this backend does
  not use, and a seq cannot be asked for an alignment without allocating by hand with
  pointers, which the plain version must not do. It goes with the first fast kernel, behind a
  switch.
- **Packing `Values` at real width.** Kept wide on purpose (decision 0022).
- **Typed arrays in the browser.** Measured, not adopted yet (above).
- **Complex numbers, and a float converted to an integer.** Still refused with a message.
- **An index that drops an axis, moving an axis, `sum` and `mean` along an axis**, the first
  wishes of the side quest *Why so many dimensions?*: they are functions, for the next step.

## For Pietro: three records wait

Three of this step's four decisions change the public face of the library, so they are
proposed and this pull request is not merged before you answer. Each in one line, with what
saying no would mean:
"""

nbNote(&"""
- **0021, strides count items, not bytes.** `strides(a)` of a fresh `(3, 4)` array is
  `(4, 1)` for every dtype; NumPy says `(32, 8)` for `float64`. Saying no means a buffer of
  bytes, which needs pointers and so a second implementation for the browser.
- **0022, one element is a `Scalar`; `Values` stays wide; an index goes in brackets.**
  `item(a, [1, 2])` answers a number with its dtype. Saying no means going back to an array
  of one element, {times(c("read", "toy"), c("read", "scalar"))} times slower to read on C.
- **0023, `Array` is a reference.** Nothing changes in what `b = a` means (it shares, your
  decision 0014). What is new: an array that was never assigned is `nil`, and `a == b` asks
  "the same object?", not "equal numbers?" (that is `equal`). Saying no means the copies at
  every return come back, which on JavaScript made a small addition
  {times(once["first_version_on_node"]["add_4_microseconds_per_call"].getFloat, js("add_4", "cpu") * 4 / 1000)} times slower.

**Pietro's answer** (24 December 2026): "Accept all three". The three records are accepted
on the page [Decisions](../../decisions/), and the pull request of this step carries them.
""", nkQuestion, "For Pietro: decisions 0021, 0022 and 0023")

nbText: &"""
## What this changes for nimarray

- The toy backend is gone. `bkCpu` is the default backend and the reference; `bkTape` stays
  as the second backend, and both pass one conformance test: {cpuTally.casesCompared} and
  {tapeTally.casesCompared} cases.
- The concepts are four: `Stored` (which gained `copy`), `Elementwise`, `Indexed` (which now
  speaks of `Scalar` and of read-only), and the new `Viewed`.
- New in the library: broadcasting in every function of two arrays, `reshape`,
  `permuteDims`, `matrixTranspose`, `flip`, `broadcastTo`, `slice`, `copy`, `strides`,
  `offset`, `sharesMemory`, `writeable`, `item` and `setItem` with scalars, `asarray` from a
  seq of seqs, `toFloats`, `toInts`, `toBools`, `toRows`, `ndim`, `size`. Each has an example
  on the page [Reference](../../api/), and the [Coverage map](../../coverage/) has their rows.
- The referee has {cpuTally.cases} cases for the functions built so far, and a second file of NumPy's answers, for the layout of {nChains} chains of views.
- Four rows more on [Nim 2 and Nimony](../../two-compilers/): a `ref` is not nil on Nimony; a
  template may not use a name another template injects; `newSeq[T]` in a generic; and a large
  procedure is slow on JavaScript.
- For later steps, on the [Roadmap](../../roadmap/): indexing with brackets and an index
  that drops an axis; joining loops; narrow integers on JavaScript; cheap small arrays;
  taking the seq out of the variant before a loop; typed arrays when a page needs them.
- The earlier post *One array, two backends* named the toy backend in two examples that run
  when the page is built. They now name the default backend, and the post says so.

## Sources

- NumPy 2.5.5, the referee of every value and every layout here: `tools/reference.py` and
  `tools/chains.py` ask it, and their answers are in `reference/`.
- NumPy's rule for a reshape without a copy:
  [`numpy/_core/src/multiarray/shape.c`](https://github.com/numpy/numpy/blob/main/numpy/_core/src/multiarray/shape.c)
  (`_attempt_nocopy_reshape`), BSD-3-Clause, ported in `src/nimarray/reshaping.nim`.
- The [Array API standard, 2025.12](https://data-apis.org/array-api/2025.12/): broadcasting,
  `reshape` and its `copy`, `permute_dims`, `flip`, `broadcast_to`, `matrix_transpose`, and
  the rule for a Python scalar beside an array.
- Nimony's
  [`avoidtemps`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/deps/avoidtemps.nim),
  read in the Nimony of the pin.
- The posts this step answers: [One array, two backends](../one-array-two-backends/),
  [Pictures of an array](../pictures-of-an-array/), [Why arrays?](../why-arrays/) and
  [Why so many dimensions?](../why-many-dimensions/).
- Not checked: a real browser (Node ran the JavaScript), and any machine but one.
"""

nbSave
