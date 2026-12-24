## The one module that knows the backends (decision 0015). It has the array type, `Array`,
## which is one type whatever backend holds its numbers, and it sends each request to the
## backend of the array it is given, directly: a `case`, not a table of functions. Nothing
## else in the library names a backend. The day the set of backends is opened to other
## packages, this module is what is rewritten.
##
## To add a backend: a module in `backends/` whose array type satisfies the concepts it can
## (`src/nimarray/concepts.nim`), a name in `Backend`, a field in `Array`, a branch in each
## `case` below (the compiler lists the ones that are missing), and the conformance test
## (`tools/conformance.nim`) passing.
import dtypes, values, scalars, ops, shapes, concepts
import compat/failing
import backends/[cpu, tape]
include compat/canfail

type
  Backend* = enum
    ## The backends there are: a closed set. `bkCpu` is the reference implementation, which
    ## computes; `bkTape` records and computes when the numbers are read.
    bkCpu, bkTape

  Capability* = enum
    ## What a backend can do, beyond holding numbers: the concepts it satisfies.
    capElementwise, capIndexed, capViews

  Array* = ref object
    ## An array. What it holds is its `dtype`, a value (decision 0011); where its numbers live
    ## is its `backend`, a value too (decision 0015).
    case bk: Backend
    of bkCpu: cpu: CpuArray
    of bkTape: tape: TapeArray

const defaultBackend* = bkCpu
  ## The backend of an array that does not ask for one.

proc name*(b: Backend): string =
  ## The name of a backend, for messages.
  ##
  ## ```nim
  ## echo name(bkTape)
  ## ```
  ## ```text
  ## tape
  ## ```
  case b
  of bkCpu: result = "cpu"
  of bkTape: result = "tape"

proc has*(b: Backend; c: Capability): bool =
  ## Whether the backend has the capability: ask before a call that would fail.
  ##
  ## ```nim
  ## echo has(bkCpu, capIndexed), " ", has(bkTape, capIndexed)
  ## ```
  ## ```text
  ## true false
  ## ```
  case b
  of bkCpu: result = true
  of bkTape: result = c == capElementwise

# The backends are reached through these, each generic over a concept: a backend that lacks a
# requirement fails to compile here. Nimony also checks each body against the concept alone.

proc dtypeOn[B: Stored](a: B): DType = dtype(a)
proc shapeOn[B: Stored](a: B): seq[int] = shape(a)
proc loadOn[B: Stored](a: var B; v: Values) {.canFail.} = load(a, v)
proc valuesOn[B: Stored](a: B): Values {.canFail.} = values(a)
proc copyOn[B: Stored](a: B): B {.canFail.} = copy(a)
proc unaryOn[B: Elementwise](op: UnaryOp; a: B): B {.canFail.} = unary(op, a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B {.canFail.} = binary(op, a, b)
proc astypeOn[B: Elementwise](a: B; to: DType; copy: bool): B {.canFail.} = astype(a, to, copy)
proc itemOn[B: Indexed](a: B; index: openArray[int]): Scalar {.canFail.} = item(a, index)
proc setItemOn[B: Indexed](a: var B; index: openArray[int]; s: Scalar) {.canFail.} = setItem(a, index, s)
proc writeableOn[B: Indexed](a: B): bool = writeable(a)
proc lockOn[B: Indexed](a: var B) = lock(a)
proc stridesOn[B: Viewed](a: B): seq[int] = strides(a)
proc offsetOn[B: Viewed](a: B): int = offset(a)
proc sharesMemoryOn[B: Viewed](a, b: B): bool = sharesMemory(a, b)
proc memoryOn[B: Viewed](a: B): Values {.canFail.} = memory(a)
proc reshapeOn[B: Viewed](a: B; shape: seq[int]; mode: CopyMode): B {.canFail.} = reshape(a, shape, mode)
proc permuteOn[B: Viewed](a: B; axes: seq[int]): B {.canFail.} = permute(a, axes)
proc sliceOn[B: Viewed](a: B; axis, start, stop, step: int): B {.canFail.} = slice(a, axis, start, stop, step)
proc broadcastToOn[B: Viewed](a: B; shape: seq[int]): B {.canFail.} = broadcastTo(a, shape)

proc lacks(b: Backend; what: string) {.canFail.} =
  fail("the backend " & name(b) & " has no " & what)

# ---- The array

proc backend*(a: Array): Backend =
  ## The backend that holds the array's numbers.
  ##
  ## ```nim
  ## echo backend(asarray(@[1.0, 2.0]))
  ## ```
  ## ```text
  ## bkCpu
  ## ```
  result = a.bk

proc dtype*(a: Array): DType =
  ## What the array holds: the standard's `dtype` attribute.
  ##
  ## ```nim
  ## echo dtype(asarray(@[1.0, 2.0]))
  ## echo dtype(asarray(@[1, 2], dtInt8))
  ## ```
  ## ```text
  ## dtFloat64
  ## dtInt8
  ## ```
  case a.bk
  of bkCpu: result = dtypeOn(a.cpu)
  of bkTape: result = dtypeOn(a.tape)

proc shape*(a: Array): seq[int] =
  ## The length of each axis: the standard's `shape` attribute.
  ##
  ## ```nim
  ## echo shape(asarray(@[1.0, 2.0, 3.0]))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  case a.bk
  of bkCpu: result = shapeOn(a.cpu)
  of bkTape: result = shapeOn(a.tape)

proc asarray*(v: Values; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array that holds the values, on a backend. The backend is what the standard calls the
  ## device.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[1.0, 2.5]))
  ## echo backend(asarray(valuesOf(@[1, 2]), bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.5]
  ## bkTape
  ## ```
  case backend
  of bkCpu:
    result = Array(bk: bkCpu, cpu: emptyCpuArray())
    loadOn(result.cpu, v)
  of bkTape:
    result = Array(bk: bkTape, tape: default(TapeArray))
    loadOn(result.tape, v)

proc values*(a: Array): Values {.canFail.} =
  ## The numbers of the array, out of its backend, in reading order.
  ##
  ## ```nim
  ## let v = values(asarray(@[1.0, 2.5]))
  ## echo v.dtype, " ", v.shape, " ", v.f
  ## ```
  ## ```text
  ## dtFloat64 @[2] @[1.0, 2.5]
  ## ```
  case a.bk
  of bkCpu: result = valuesOn(a.cpu)
  of bkTape: result = valuesOn(a.tape)

proc copy*(a: Array): Array {.canFail.} =
  ## An array with the same numbers that shares nothing with `a`. In the reference
  ## implementation `b = a` and every view share the numbers (decision 0014): `copy` is how
  ## to have them apart.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3])
  ## var shared = a
  ## var apart = copy(a)
  ## setItem(shared, @[0], scalar(7))
  ## setItem(apart, @[1], scalar(8))
  ## echo a, " ", apart
  ## ```
  ## ```text
  ## [7, 2, 3] [1, 8, 3]
  ## ```
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: copyOn(a.cpu))
  of bkTape: result = Array(bk: bkTape, tape: copyOn(a.tape))

proc sameBackend(what: string; a, b: Array) {.canFail.} =
  if a.bk != b.bk:
    fail(what & " of an array on the backend " & name(a.bk) & " and one on " & name(b.bk) &
         ": move one of them first")

# ---- Elementwise

proc unary*(op: UnaryOp; a: Array): Array {.canFail.} =
  ## `op` on every element, on the array's backend.
  ##
  ## ```nim
  ## echo unary(uAbs, asarray(@[-1.5, 2.0]))
  ## ```
  ## ```text
  ## [1.5, 2.0]
  ## ```
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: unaryOn(op, a.cpu))
  of bkTape: result = Array(bk: bkTape, tape: unaryOn(op, a.tape))

proc binary*(op: BinaryOp; a, b: Array): Array {.canFail.} =
  ## `op` on two arrays of one dtype and one backend, whose shapes broadcast. It does not
  ## promote: `apply` does, and the functions of the standard are written with `apply`.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo binary(bLess, a, a + a)
  ## ```
  ## ```text
  ## [true, true]
  ## ```
  sameBackend(name(op), a, b)
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: binaryOn(op, a.cpu, b.cpu))
  of bkTape: result = Array(bk: bkTape, tape: binaryOn(op, a.tape, b.tape))

proc astype*(a: Array; to: DType; copy: bool = true): Array {.canFail.} =
  ## The array with its elements converted to another dtype: the standard's `astype`. When
  ## the array already has the dtype, the answer is a copy, or the array itself with
  ## `copy = false`.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2], dtInt8)
  ## echo astype(a, dtFloat32)
  ## echo sharesMemory(a, astype(a, dtInt8)), " ", sharesMemory(a, astype(a, dtInt8, copy = false))
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## false true
  ## ```
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: astypeOn(a.cpu, to, copy))
  of bkTape: result = Array(bk: bkTape, tape: astypeOn(a.tape, to, copy))

# ---- Indexed

proc item*(a: Array; index: openArray[int]): Scalar {.canFail.} =
  ## One element, as a scalar. A negative index counts from the end. Fails on a backend that
  ## is not indexed.
  ##
  ## ```nim
  ## let a = asarray(@[5, 6, 7])
  ## echo item(a, @[1]), " ", item(a, @[-1]), " ", toFloat(item(a, @[0])) / 2.0
  ## ```
  ## ```text
  ## 6 7 2.5
  ## ```
  result = scalar(false)
  case a.bk
  of bkCpu: result = itemOn(a.cpu, index)
  of bkTape: lacks(a.bk, "indexing: read its values first")

proc setItem*(a: var Array; index: openArray[int]; s: Scalar) {.canFail.} =
  ## Writes one element, in place: every array that shares the numbers sees it. The scalar
  ## takes the array's dtype. Fails on an array that is read-only, and on a backend that is
  ## not indexed.
  ##
  ## ```nim
  ## var a = asarray(@[5, 6, 7])
  ## setItem(a, @[1], item(a, @[0]))
  ## setItem(a, @[2], scalar(0))
  ## echo a
  ## ```
  ## ```text
  ## [5, 5, 0]
  ## ```
  case a.bk
  of bkCpu: setItemOn(a.cpu, index, s)
  of bkTape: lacks(a.bk, "indexing: its arrays are not written to")

proc writeable*(a: Array): bool =
  ## Whether the array can be written to. False once its numbers are marked read-only
  ## (`a.writeable = false`), for a broadcast view, and on a backend that is not indexed.
  ##
  ## ```nim
  ## var a = asarray(@[1, 2, 3])
  ## echo a.writeable
  ## a.writeable = false
  ## echo a.writeable
  ## ```
  ## ```text
  ## true
  ## false
  ## ```
  case a.bk
  of bkCpu: result = writeableOn(a.cpu)
  of bkTape: result = false

proc `writeable=`*(a: var Array; value: bool) {.canFail.} =
  ## `a.writeable = false` marks the array's numbers read-only, for good (decision 0020). The
  ## mark is on the numbers: a write through any name or view of them fails, also one made
  ## before the mark. It cannot be taken back, so `a.writeable = true` on a read-only array
  ## fails: to write, take a `copy`.
  ##
  ## ```nim
  ## var a = asarray(@[1, 2, 3])
  ## var b = a                      # shares the numbers
  ## a.writeable = false
  ## echo refuses(setItem(b, @[0], scalar(9)))
  ## var c = copy(a)
  ## setItem(c, @[0], scalar(9))
  ## echo a, " ", c
  ## ```
  ## ```text
  ## true
  ## [1, 2, 3] [9, 2, 3]
  ## ```
  if value:
    if not writeable(a): fail("a read-only array stays read-only: write to a copy of it")
  else:
    case a.bk
    of bkCpu: lockOn(a.cpu)
    of bkTape: discard

# ---- Views

proc strides*(a: Array): seq[int] {.canFail.} =
  ## How far each axis steps through the array's numbers, counted in items (NumPy counts
  ## bytes). Fails on a backend without views.
  ##
  ## ```nim
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## echo strides(a), " ", strides(permuteDims(a, @[1, 0]))
  ## ```
  ## ```text
  ## @[3, 1] @[1, 3]
  ## ```
  result = @[]
  case a.bk
  of bkCpu: result = stridesOn(a.cpu)
  of bkTape: lacks(a.bk, "strides")

proc offset*(a: Array): int {.canFail.} =
  ## Where the array's first item is among its numbers. Fails on a backend without views.
  ##
  ## ```nim
  ## echo offset(slice(asarray(@[1, 2, 3, 4]), 0, 2))
  ## ```
  ## ```text
  ## 2
  ## ```
  result = 0
  case a.bk
  of bkCpu: result = offsetOn(a.cpu)
  of bkTape: lacks(a.bk, "strides")

proc sharesMemory*(a, b: Array): bool =
  ## Whether two arrays read the same numbers, so that a write through one may be seen through
  ## the other. (NumPy's `shares_memory` also checks that they overlap; this does not.)
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3, 4])
  ## echo sharesMemory(a, reshape(a, @[2, 2])), " ", sharesMemory(a, copy(a))
  ## ```
  ## ```text
  ## true false
  ## ```
  result = false
  if a.bk == b.bk:
    case a.bk
    of bkCpu: result = sharesMemoryOn(a.cpu, b.cpu)
    of bkTape: result = false

proc memory*(a: Array): Values {.canFail.} =
  ## All the numbers the array reads from, as one row in the order they are kept: also the
  ## ones a view steps over. A copy, for looking (`nimarray/draw` draws it). Fails on a backend
  ## without views.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3, 4, 5, 6])
  ## let v = slice(a, 0, step = 2)
  ## echo v, " reads from ", memory(v)
  ## ```
  ## ```text
  ## [1, 3, 5] reads from [1, 2, 3, 4, 5, 6]
  ## ```
  case a.bk
  of bkCpu: result = memoryOn(a.cpu)
  of bkTape:
    result = emptyValues(dtype(a), @[0])
    lacks(a.bk, "strides")

proc reshaped(a: Array; shape: seq[int]; mode: CopyMode): Array {.canFail.} =
  result = a
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: reshapeOn(a.cpu, shape, mode))
  of bkTape: lacks(a.bk, "views: move the array to another backend first")

proc reshape*(a: Array; shape: seq[int]): Array {.canFail.} =
  ## The same items in the same reading order, in another shape: the standard's `reshape`.
  ## One length may be `-1`: it is worked out. The answer is a view when it can be, and a copy
  ## when it cannot (after a transposition, for one). With `copy = true` it is always a copy;
  ## with `copy = false` it fails instead of copying.
  ##
  ## ```nim
  ## let a = asarray(@[1, 2, 3, 4, 5, 6])
  ## let m = reshape(a, @[2, -1])
  ## echo m, " ", sharesMemory(a, m)
  ## echo sharesMemory(a, reshape(a, @[3, 2], copy = true))
  ## ```
  ## ```text
  ## [[1, 2, 3], [4, 5, 6]] true
  ## false
  ## ```
  result = reshaped(a, shape, copyIfNeeded)

proc reshape*(a: Array; shape: seq[int]; copy: bool): Array {.canFail.} =
  result = reshaped(a, shape, (if copy: copyAlways else: copyNever))

proc permuteDims*(a: Array; axes: seq[int]): Array {.canFail.} =
  ## The axes in another order: the standard's `permute_dims`. A view: nothing moves.
  ##
  ## ```nim
  ## let a = reshape(asarray(@[1, 2, 3, 4, 5, 6]), @[2, 3])
  ## echo permuteDims(a, @[1, 0])
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]]
  ## ```
  result = a
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: permuteOn(a.cpu, axes))
  of bkTape: lacks(a.bk, "views: move the array to another backend first")

proc slice*(a: Array; axis: int; start: int = unset; stop: int = unset; step: int = 1): Array {.canFail.} =
  ## Python's `start:stop:step` along one axis: `a[1:5:2]` is `slice(a, 0, 1, 5, 2)`, and
  ## `a[:, ::-1]` is `slice(a, 1, step = -1)`. A part left out takes Python's default, a
  ## negative one counts from the end. A view: a write through it changes `a`.
  ##
  ## ```nim
  ## var a = asarray(@[0, 1, 2, 3, 4, 5, 6])
  ## echo slice(a, 0, 1, 5, 2), " ", slice(a, 0, start = -2), " ", slice(a, 0, step = -3)
  ## var tail = slice(a, 0, 5)
  ## setItem(tail, @[0], scalar(50))
  ## echo a
  ## ```
  ## ```text
  ## [1, 3] [5, 6] [6, 3, 0]
  ## [0, 1, 2, 3, 4, 50, 6]
  ## ```
  result = a
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: sliceOn(a.cpu, axis, start, stop, step))
  of bkTape: lacks(a.bk, "views: move the array to another backend first")

proc broadcastTo*(a: Array; shape: seq[int]): Array {.canFail.} =
  ## The array read as a larger shape: the standard's `broadcast_to`. A view, and a read-only
  ## one, as in NumPy: one item stands for many.
  ##
  ## ```nim
  ## let b = broadcastTo(asarray(@[1, 2, 3]), @[2, 3])
  ## echo b, " ", b.writeable
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] false
  ## ```
  result = a
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: broadcastToOn(a.cpu, shape))
  of bkTape: lacks(a.bk, "views: move the array to another backend first")

# ---- Between backends

proc to*(a: Array; backend: Backend): Array {.canFail.} =
  ## The same numbers on another backend (a copy), or the array itself when it is there.
  ##
  ## ```nim
  ## let a = asarray(@[1.0, 2.0])
  ## echo backend(to(a, bkTape)), " ", to(a, bkTape)
  ## ```
  ## ```text
  ## bkTape [1.0, 2.0]
  ## ```
  if a.bk == backend: result = a
  else: result = asarray(values(a), backend)

proc `$`*(a: Array): string =
  ## The array's numbers as text: nested brackets, one level per axis.
  ##
  ## ```nim
  ## echo reshape(asarray(@[1.0, 2.5, 3.0, 4.0]), @[2, 2])
  ## ```
  ## ```text
  ## [[1.0, 2.5], [3.0, 4.0]]
  ## ```
  when failuresCanBeCaught:
    try:
      result = $values(a)
    except ArrayError as e:
      result = "<" & e.msg & ">"   # so that printing an array never fails
  else:
    result = $values(a)
