## The one module that knows the backends (decisions 0015 and 0037). It has the array type,
## `Array`, which is one type whatever backend holds its numbers, and it sends each request to
## the backend of the array it is given, directly: a `case` with a branch per backend, not a
## table of functions. Nothing else in the library names a backend.
##
## The branches are not written here by hand: `declareBackends` (`compat/backends.nim`)
## writes them when the library is compiled, from a list, the library's own backends and
## then the ones the program was built with (`-d:narryBackends=tally`). What it writes
## is `Backend`, `Array` and, for each request, a procedure named after it (`unaryAt`,
## `reduceAt`): the procedures below call those, and carry the documentation.
##
## A backend is a module whose array type satisfies the concepts it can
## (`src/narry/concepts.nim`). Everything follows from its name. For `tally`: the type
## `TallyArray`, a procedure `emptyTallyArray()` that gives an array to load values into, and
## a constant `tallyCapabilities` that says which concepts it satisfies. It becomes
## `bkTally`, and `tallyArray(a)` and `asarray(own)` take its own array out of an `Array`
## and put one in. To add one to the library: its module in `backends/`, its name in the
## list of `compat/backendsbody.nim`, and the conformance test (`tools/conformance.nim`)
## passing. To add one from another package: the page *Backends*.
import dtypes, values, scalars, ops, shapes, concepts
import compat/[failing, handing]
import dispatch, defaults
include compat/canfail
export concepts.Capability

export dispatch.Backend
## The backends there are: `bkCpu`, the reference implementation, which computes; `bkTape`,
## which records and computes when the numbers are read; then one name for each backend the
## program was built with. `-d:narryBackends=tally` adds `bkTally` (decision 0037). The
## set is closed once the program is compiled.

export dispatch.Array
## An array. What it holds is its `dtype`, a value (decision 0011); where its numbers live
## is its `backend`, a value too (decision 0015). It is a reference to one backend's own
## array: `b = a` gives the same array another name (decision 0023).

export dispatch.own
## The array as its backend keeps it: `own(a, CpuArray)` is the CPU backend's own array.
## There is one for each backend, named by its type, and it fails on an array of another
## backend. It is for who writes a backend, to reach what only that backend has;
## `asarray(own)` is the way back.
##
## ```nim
## import narry/backends/cpu
## let a = asarray([1, 2, 3])
## let inside = own(a, CpuArray)
## echo shape(inside), " ", asarray(inside) + 1, " ", fails(own(to(a, bkTape), CpuArray))
## ```
## ```text
## @[3] [2, 3, 4] true
## ```

export dispatch.asarray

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
  result = nameAt(b)

proc has*(b: Backend; c: Capability): bool =
  ## Whether the backend has the capability: ask before a call that would fail.
  ##
  ## ```nim
  ## echo has(bkCpu, capViews), " ", has(bkTape, capViews)
  ## ```
  ## ```text
  ## true false
  ## ```
  result = hasAt(b, c)

# ---- The array

proc backend*(a: Array): Backend =
  ## The backend that holds the array's numbers.
  ##
  ## ```nim
  ## echo backend(asarray([1.0, 2.0]))
  ## ```
  ## ```text
  ## bkCpu
  ## ```
  result = backendAt(a)

proc dtype*(a: Array): DType =
  ## What the array holds: the standard's `dtype` attribute.
  ##
  ## ```nim
  ## echo dtype(asarray([1.0, 2.0]))
  ## echo dtype(asarray([1, 2], dtInt8))
  ## ```
  ## ```text
  ## dtFloat64
  ## dtInt8
  ## ```
  result = dtypeAt(a)

proc shape*(a: Array): seq[int] =
  ## The length of each axis: the standard's `shape` attribute.
  ##
  ## ```nim
  ## echo shape(asarray([1.0, 2.0, 3.0]))
  ## ```
  ## ```text
  ## @[3]
  ## ```
  hand(result, shapeAt(a))

proc asarray*(v: Values; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array that holds the values, on a backend. The backend is what the standard calls the
  ## device. Given a backend's own array (`asarray(own)`, the other way of `own`), it is that
  ## array as an `Array`, and nothing is copied.
  ##
  ## ```nim
  ## echo asarray(valuesOf(@[1.0, 2.5]))
  ## echo backend(asarray(valuesOf(@[1, 2]), bkTape))
  ## ```
  ## ```text
  ## [1.0, 2.5]
  ## bkTape
  ## ```
  checkHeld(v.dtype, backend)
  result = loadAt(v, backend)

proc values*(a: Array): Values {.canFail.} =
  ## The numbers of the array, out of its backend, in reading order.
  ##
  ## ```nim
  ## let v = values(asarray([1.0, 2.5]))
  ## echo v.dtype, " ", v.shape, " ", v.f
  ## ```
  ## ```text
  ## dtFloat64 @[2] @[1.0, 2.5]
  ## ```
  hand(result, valuesAt(a))

proc copy*(a: Array): Array {.canFail.} =
  ## An array with the same numbers that shares nothing with `a`. In the reference
  ## implementation `b = a` and every view share the numbers (decision 0014): `copy` is how
  ## to have them apart.
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3])
  ## var shared = a
  ## var apart = copy(a)
  ## setItem(shared, [0], scalar(7))
  ## setItem(apart, [1], scalar(8))
  ## echo a, " ", apart
  ## ```
  ## ```text
  ## [7, 2, 3] [1, 8, 3]
  ## ```
  result = copyAt(a)

proc sameBackend(what: string; a, b: Array) {.canFail.} =
  if backendAt(a) != backendAt(b):
    fail(what & " of an array on the backend " & name(backendAt(a)) & " and one on " & name(backendAt(b)) &
         ": move one of them first")

# ---- Elementwise

proc unary*(op: UnaryOp; a: Array): Array {.canFail.} =
  ## `op` on every element, on the array's backend.
  ##
  ## ```nim
  ## echo unary(uAbs, asarray([-1.5, 2.0]))
  ## ```
  ## ```text
  ## [1.5, 2.0]
  ## ```
  result = unaryAt(op, a)

proc binary*(op: BinaryOp; a, b: Array): Array {.canFail.} =
  ## `op` on two arrays of one dtype and one backend, whose shapes broadcast. It does not
  ## promote: `apply` does, and the functions of the standard are written with `apply`.
  ##
  ## ```nim
  ## let a = asarray([1.0, 2.0])
  ## echo binary(bLess, a, a + a)
  ## ```
  ## ```text
  ## [true, true]
  ## ```
  sameBackend(name(op), a, b)
  result = binaryAt(op, a, b)

proc binaryOver*(op: BinaryOp; a, b: Array; first, second: bool): Array {.canFail.} =
  ## `binary`, whose answer may be written over an operand. `first` and `second` say that the
  ## caller will not look at `a`, or at `b`, again. It is written over only if nobody else holds
  ## it, and it has the answer's dtype and shape, and the backend can (decision 0054). It
  ## is what the operators call, so that `a + b * c` makes one array and not two. A program
  ## sees the same numbers either way: an array with another name, a view or a second owner is
  ## never written to, and in a browser, where nobody counts owners, none is.
  ##
  ## ```nim
  ## let a = asarray([1.0, 2.0])
  ## let b = binaryOver(bAdd, a, asarray([10.0, 20.0]), false, true)
  ## echo a, " ", b
  ## ```
  ## ```text
  ## [1.0, 2.0] [11.0, 22.0]
  ## ```
  sameBackend(name(op), a, b)
  result = binaryOverAt(op, a, b, first, second)

proc update*(op: BinaryOp; a, b: Array): bool {.canFail.} =
  ## `op` on two arrays of one dtype and one backend, computed straight over the first: what
  ## `a += b` asks for. Every array that shares `a`'s numbers sees it. False, with nothing
  ## written, when the backend does not do it in place; `inPlace` then computes the answer first
  ## and writes it after.
  ##
  ## ```nim
  ## let a = asarray([1.0, 2.0])
  ## echo update(bAdd, a, a), " ", a, " ", update(bPow, a, a)
  ## ```
  ## ```text
  ## true [2.0, 4.0] false
  ## ```
  sameBackend(name(op), a, b)
  result = updateAt(op, a, b)

proc astype*(a: Array; to: DType; copy: bool = true): Array {.canFail.} =
  ## The array with its elements converted to another dtype: the standard's `astype`. When
  ## the array already has the dtype, the answer is a copy, or the array itself with
  ## `copy = false`.
  ##
  ## A float loses its fraction when it becomes an integer (`round` it first for the nearest
  ## one). An integer that is too large for a smaller one wraps around, as in NumPy. A float that
  ## is out of the integer's range becomes the nearest end of that range, and a NaN becomes 0
  ## (decision 0047): NumPy warns, and its answer depends on the machine. Anything that is not
  ## zero becomes true as a bool. `canCast` says whether a conversion can lose something.
  ##
  ## ```nim
  ## let a = asarray([1, 2], dtInt8)
  ## echo astype(a, dtFloat32)
  ## echo astype(asarray([1.9, -1.9, 300.0, nan]), dtUint8)
  ## echo sharesMemory(a, astype(a, dtInt8)), " ", sharesMemory(a, astype(a, dtInt8, copy = false))
  ## ```
  ## ```text
  ## [1.0, 2.0]
  ## [1, 0, 255, 0]
  ## false true
  ## ```
  checkHeld(to, backend(a))
  result = astypeAt(a, to, copy)

# ---- Indexed

proc item*(a: Array; index: openArray[int]): Scalar {.canFail.} =
  ## One element, as a scalar. A negative index counts from the end. Fails on a backend that
  ## is not indexed.
  ##
  ## ```nim
  ## let a = asarray([5, 6, 7])
  ## echo item(a, [1]), " ", item(a, [-1]), " ", toFloat(item(a, [0])) / 2.0
  ## ```
  ## ```text
  ## 6 7 2.5
  ## ```
  hand(result, itemAt(a, index))

proc setItem*(a: var Array; index: openArray[int]; s: Scalar) {.canFail.} =
  ## Writes one element, in place: every array that shares the numbers sees it. The scalar
  ## takes the array's dtype. Fails on an array that is read-only, and on a backend that is
  ## not indexed.
  ##
  ## ```nim
  ## var a = asarray([5, 6, 7])
  ## setItem(a, [1], item(a, [0]))
  ## setItem(a, [2], scalar(0))
  ## echo a
  ## ```
  ## ```text
  ## [5, 5, 0]
  ## ```
  setItemAt(a, index, s)

proc write*(a, b: Array) {.canFail.} =
  ## Writes the numbers of `b` over those of `a`, in place: every array that shares `a`'s
  ## numbers sees them (NumPy's `a[...] = b`, or `np.copyto(a, b)`). `b` has `a`'s dtype, and
  ## a shape that broadcasts to `a`'s. It is the one request behind `a[1 .. 2] = b` and
  ## `a += b`. Fails on an array that is read-only, and on a backend that is not indexed.
  ##
  ## ```nim
  ## let a = zeros([2, 3], dtInt64)
  ## write(slice(a, 0, 1, 2), asarray([7, 8, 9]))
  ## echo a
  ## ```
  ## ```text
  ## [[0, 0, 0], [7, 8, 9]]
  ## ```
  sameBackend("write", a, b)
  writeAt(a, b)

proc writeWhere*(a, mask, b: Array) {.canFail.} =
  ## Writes the numbers of `b` over those of `a` where the mask is true, in place: what
  ## `a[mask] = 0` asks for. `b` has `a`'s dtype, and it and the mask have shapes that broadcast
  ## to `a`'s. No shape depends on the numbers, so a backend that records can take it: `a` is
  ## from then on `where(mask, b, a)`. A backend that cannot make a write into a part of an array seen by
  ## that array refuses it.
  ##
  ## ```nim
  ## for backend in [bkCpu, bkTape]:
  ##   let a = asarray([1, -2, 3], backend = backend)
  ##   writeWhere(a, a < 0, asarray(0, backend = backend))
  ##   echo a
  ## ```
  ## ```text
  ## [1, 0, 3]
  ## [1, 0, 3]
  ## ```
  sameBackend("a write through a mask", a, mask)
  sameBackend("a write through a mask", a, b)
  writeWhereAt(a, mask, b)

proc scatter*(a, places: Array; axis, axes: int; b: Array) {.canFail.} =
  ## Writes the numbers of `b` at some positions of `a`, in place: what `a[rows] = b` asks for,
  ## and the other way of `take`. The positions are counted along `axes` axes, from `axis` on, as
  ## if they were one; a negative one counts from the end, and one that comes twice keeps the
  ## last number. `b` has `a`'s dtype and the shape `take` would answer with. The positions may
  ## also be a mask with one axis, for the places where it is true, in order.
  ##
  ## ```nim
  ## let a = zeros([2, 3], dtInt64)
  ## scatter(a, asarray([5, 0]), axis = 0, axes = 2, asarray([7, 8]))
  ## echo a
  ## scatter(a, asarray([1]), axis = 1, axes = 1, asarray([[1], [2]]))
  ## echo a
  ## ```
  ## ```text
  ## [[8, 0, 0], [0, 0, 7]]
  ## [[8, 1, 0], [0, 2, 7]]
  ## ```
  sameBackend("scatter", a, places)
  sameBackend("scatter", a, b)
  scatterAt(a, places, axis, axes, b)

proc writeable*(a: Array): bool =
  ## Whether the array can be written to. False once its numbers are marked read-only
  ## (`a.writeable = false`), for a broadcast view, and on a backend that is not indexed, which
  ## may still take one value through a mask (`has(backend, capMasked)`).
  ##
  ## ```nim
  ## var a = asarray([1, 2, 3])
  ## echo a.writeable
  ## a.writeable = false
  ## echo a.writeable
  ## ```
  ## ```text
  ## true
  ## false
  ## ```
  result = writeableAt(a)

proc `writeable=`*(a: var Array; value: bool) {.canFail.} =
  ## `a.writeable = false` marks the array's numbers read-only, for good (decision 0020). The
  ## mark is on the numbers: a write through any name or view of them fails, also one made
  ## before the mark. It cannot be taken back, so `a.writeable = true` on a read-only array
  ## fails: to write, take a `copy`.
  ##
  ## ```nim
  ## var a = asarray([1, 2, 3])
  ## var b = a                      # shares the numbers
  ## a.writeable = false
  ## echo refuses(setItem(b, [0], scalar(9)))
  ## var c = copy(a)
  ## setItem(c, [0], scalar(9))
  ## echo a, " ", c
  ## ```
  ## ```text
  ## true
  ## [1, 2, 3] [9, 2, 3]
  ## ```
  if value:
    if not writeable(a): fail("a read-only array stays read-only: write to a copy of it")
  else:
    lockAt(a)

# ---- Views

proc strides*(a: Array): seq[int] {.canFail.} =
  ## How far each axis steps through the array's numbers, counted in items (NumPy counts
  ## bytes). Fails on a backend without views.
  ##
  ## ```nim
  ## let a = reshape(asarray([1, 2, 3, 4, 5, 6]), [2, 3])
  ## echo strides(a), " ", strides(permuteDims(a, [1, 0]))
  ## ```
  ## ```text
  ## @[3, 1] @[1, 3]
  ## ```
  result = @[]
  result = stridesAt(a)

proc offset*(a: Array): int {.canFail.} =
  ## Where the array's first item is among its numbers. Fails on a backend without views.
  ##
  ## ```nim
  ## echo offset(slice(asarray([1, 2, 3, 4]), 0, 2))
  ## ```
  ## ```text
  ## 2
  ## ```
  result = 0
  result = offsetAt(a)

proc sharesMemory*(a, b: Array): bool =
  ## Whether two arrays read the same numbers, so that a write through one may be seen through
  ## the other. (NumPy's `shares_memory` also checks that they overlap; this does not.)
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3, 4])
  ## echo sharesMemory(a, reshape(a, [2, 2])), " ", sharesMemory(a, copy(a))
  ## ```
  ## ```text
  ## true false
  ## ```
  result = false
  if backendAt(a) == backendAt(b):
    result = sharesMemoryAt(a, b)

proc memory*(a: Array): Values {.canFail.} =
  ## All the numbers the array reads from, as one row in the order they are kept: also the
  ## ones a view steps over. A copy, for looking (`narry/draw` draws it). Fails on a backend
  ## without views.
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3, 4, 5, 6])
  ## let v = slice(a, 0, step = 2)
  ## echo v, " reads from ", memory(v)
  ## ```
  ## ```text
  ## [1, 3, 5] reads from [1, 2, 3, 4, 5, 6]
  ## ```
  result = memoryAt(a)

proc reshaped(a: Array; shape: seq[int]; mode: CopyMode): Array {.canFail.} =
  result = reshapeAt(a, shape, mode)

proc reshape*(a: Array; shape: openArray[int]): Array {.canFail.} =
  ## The same items in the same reading order, in another shape: the standard's `reshape`.
  ## One length may be `-1`: it is worked out. The answer is a view when it can be, and a copy
  ## when it cannot (after a transposition, for one). With `copy = true` it is always a copy;
  ## with `copy = false` it fails instead of copying.
  ##
  ## ```nim
  ## let a = asarray([1, 2, 3, 4, 5, 6])
  ## let m = reshape(a, [2, -1])
  ## echo m, " ", sharesMemory(a, m)
  ## echo sharesMemory(a, reshape(a, [3, 2], copy = true))
  ## ```
  ## ```text
  ## [[1, 2, 3], [4, 5, 6]] true
  ## false
  ## ```
  result = reshaped(a, @shape, copyIfNeeded)

# A list in brackets, or a seq. A seq has an overload of its own, here and below, because it goes to the
# backend as it is: an `openArray` would be copied into a new one, for every view the library makes.
proc reshape*(a: Array; shape: seq[int]): Array {.canFail.} =
  result = reshaped(a, shape, copyIfNeeded)

proc reshape*(a: Array; shape: seq[int]; copy: bool): Array {.canFail.} =
  result = reshaped(a, shape, (if copy: copyAlways else: copyNever))

proc reshape*(a: Array; shape: openArray[int]; copy: bool): Array {.canFail.} =
  result = reshaped(a, @shape, (if copy: copyAlways else: copyNever))

proc permuteDims*(a: Array; axes: openArray[int]): Array {.canFail.} =
  ## The axes in another order: the standard's `permute_dims`. A view: nothing moves.
  ##
  ## ```nim
  ## let a = reshape(asarray([1, 2, 3, 4, 5, 6]), [2, 3])
  ## echo permuteDims(a, [1, 0])
  ## ```
  ## ```text
  ## [[1, 4], [2, 5], [3, 6]]
  ## ```
  result = permuteAt(a, @axes)

proc permuteDims*(a: Array; axes: seq[int]): Array {.canFail.} =
  result = permuteAt(a, axes)

proc slice*(a: Array; axis: int; start: int = unset; stop: int = unset; step: int = 1): Array {.canFail.} =
  ## Python's `start:stop:step` along one axis: `a[1:5:2]` is `slice(a, 0, 1, 5, 2)`, and
  ## `a[:, ::-1]` is `slice(a, 1, step = -1)`. A part left out takes Python's default, a
  ## negative one counts from the end. A view: a write through it changes `a`.
  ##
  ## ```nim
  ## var a = asarray([0, 1, 2, 3, 4, 5, 6])
  ## echo slice(a, 0, 1, 5, 2), " ", slice(a, 0, start = -2), " ", slice(a, 0, step = -3)
  ## var tail = slice(a, 0, 5)
  ## setItem(tail, [0], scalar(50))
  ## echo a
  ## ```
  ## ```text
  ## [1, 3] [5, 6] [6, 3, 0]
  ## [0, 1, 2, 3, 4, 50, 6]
  ## ```
  result = sliceAt(a, axis, start, stop, step)

proc pick*(a: Array; axis, at: int): Array {.canFail.} =
  ## One item along an axis, which goes: `a[1]` is `pick(a, 0, 1)`. A view, as `slice` gives.
  ##
  ## ```nim
  ## let a = asarray([[1, 2, 3], [4, 5, 6]])
  ## echo pick(a, 0, 1), " ", pick(a, 1, 0)
  ## ```
  ## ```text
  ## [4, 5, 6] [1, 4]
  ## ```
  result = pickAt(a, axis, at)

proc broadcastTo*(a: Array; shape: openArray[int]): Array {.canFail.} =
  ## The array read as a larger shape: the standard's `broadcast_to`. A view, and a read-only
  ## one, as in NumPy: one item stands for many.
  ##
  ## ```nim
  ## let b = broadcastTo(asarray([1, 2, 3]), [2, 3])
  ## echo b, " ", b.writeable
  ## ```
  ## ```text
  ## [[1, 2, 3], [1, 2, 3]] false
  ## ```
  result = broadcastToAt(a, @shape)

proc broadcastTo*(a: Array; shape: seq[int]): Array {.canFail.} =
  result = broadcastToAt(a, shape)

proc diagonal*(x: Array; offset: int = 0): Array {.canFail.} =
  ## The items where the row and the column are the same: the standard's `linalg.diagonal`. With
  ## more than two axes, of each table of the last two, and the diagonals are the last axis of the
  ## answer. `offset` is how far above the main diagonal to read, or below it when negative.
  ##
  ## A view, whatever the array is itself a view of: writing into it writes into `x`, where
  ## NumPy's is read-only.
  ##
  ## ```nim
  ## let a = asarray(@[@[1, 2, 3], @[4, 5, 6], @[7, 8, 9]])
  ## echo diagonal(a), " ", diagonal(a, offset = 1), " ", diagonal(a, offset = -2)
  ## diagonal(a) += 10
  ## echo a
  ## ```
  ## ```text
  ## [1, 5, 9] [2, 6] [7]
  ## [[11, 2, 3], [4, 15, 6], [7, 8, 19]]
  ## ```
  result = diagonalAt(x, offset)

# ---- The other requests
#
# What the functions of the standard are written with (`functions.nim`), beyond the
# elementwise operations: each is one request to the array's backend. They do not promote.

proc filled*(dtype: DType; shape: seq[int]; s: Scalar; backend: Backend = defaultBackend): Array {.canFail.} =
  ## An array of the dtype and the shape with every item the scalar, on a backend: what
  ## `zeros`, `ones` and `full` are written with.
  ##
  ## ```nim
  ## echo filled(dtFloat32, @[2, 2], scalar(1.5))
  ## ```
  ## ```text
  ## [[1.5, 1.5], [1.5, 1.5]]
  ## ```
  checkHeld(dtype, backend)
  result = filledAt(dtype, shape, s, backend)

proc select*(c, a, b: Array): Array {.canFail.} =
  ## The items of `a` where `c` is true and of `b` where it is false, for arrays of one dtype:
  ## what `where` is written with.
  ##
  ## ```nim
  ## echo select(asarray([true, false]), asarray([1, 2]), asarray([10, 20]))
  ## ```
  ## ```text
  ## [1, 20]
  ## ```
  sameBackend("where", c, a)
  sameBackend("where", a, b)
  result = selectAt(c, a, b)

proc reduce*(op: ReduceOp; a: Array; axes: seq[int]; keepdims: bool = false): Array {.canFail.} =
  ## The axes named folded away by `op`: what `sum`, `prod`, `max`, `min`, `any` and `all`
  ## are written with.
  ##
  ## ```nim
  ## echo reduce(rMax, asarray([[1, 5], [7, 2]]), @[1])
  ## ```
  ## ```text
  ## [5, 7]
  ## ```
  result = reduceAt(op, a, axes, keepdims)

proc scan*(op: ReduceOp; a: Array; axis: int): Array {.canFail.} =
  ## The running fold of `op` along an axis: what `cumulativeSum` and `cumulativeProd` are
  ## written with.
  ##
  ## ```nim
  ## echo scan(rProd, asarray([1, 2, 3, 4]), 0)
  ## ```
  ## ```text
  ## [1, 2, 6, 24]
  ## ```
  result = scanAt(op, a, axis)

proc join*(parts: openArray[Array]; axis: int): Array {.canFail.} =
  ## Arrays of one dtype and one backend, one after the other along an axis: what `concat`
  ## and `stack` are written with.
  ##
  ## ```nim
  ## echo join([asarray([1, 2]), asarray([3])], 0)
  ## ```
  ## ```text
  ## [1, 2, 3]
  ## ```
  if parts.len == 0: fail("concat of no array")
  for p in parts: sameBackend("concat", parts[0], p)
  result = joinAt(parts, axis)

proc take*(x, indices: Array; axis: int): Array {.canFail.} =
  ## The items at the indices along an axis, in a new array: the standard's `take`. The
  ## indices are an array of integers, and a negative one counts from the end (NumPy does
  ## so; the standard leaves it open). It is how rows are picked from a table.
  ##
  ## ```nim
  ## let a = asarray([[10, 11, 12], [20, 21, 22]])
  ## echo take(a, asarray([1, 1, 0]), axis = 0)
  ## ```
  ## ```text
  ## [[20, 21, 22], [20, 21, 22], [10, 11, 12]]
  ## ```
  sameBackend("take", x, indices)
  if dtype(indices) == dtBool:
    fail("an index is a whole number, and this array holds bool: a[mask], or takeWhere, picks with a mask")
  result = takeAt(x, indices, axis)

proc takeWhere*(x, mask: Array; axis: int): Array {.canFail.} =
  ## The items along an axis where a mask is true, in a new array: `take` with bools, what
  ## `a[mask]` asks for (NumPy's `compress`). The mask has one axis, with one bool for each
  ## item. How many there are depends on the numbers, so a backend that records runs the mask here.
  ##
  ## ```nim
  ## let a = asarray([[10, 11, 12], [20, 21, 22]])
  ## echo takeWhere(a, asarray([true, false, true]), axis = 1)
  ## ```
  ## ```text
  ## [[10, 12], [20, 22]]
  ## ```
  sameBackend("a mask", x, mask)
  if dtype(mask) != dtBool: fail("a mask is an array of bools, and this one holds " & name(dtype(mask)))
  result = takeAt(x, mask, axis)

proc sort*(x: Array; axis: int = -1; descending: bool = false; stable: bool = true): Array {.canFail.} =
  ## The items in order along an axis (the last one, unless another is given), in a new
  ## array: the standard's `sort`. The smallest first, or the largest with `descending`. A
  ## NaN counts as larger than every number, as in NumPy. The sort is always stable (equal
  ## items keep their order), which `stable = false` allows too.
  ##
  ## ```nim
  ## echo sort(asarray([3.0, 1.0, 2.0]))
  ## echo sort(asarray([[3, 1], [0, 2]]), axis = 0, descending = true)
  ## ```
  ## ```text
  ## [1.0, 2.0, 3.0]
  ## [[3, 2], [0, 1]]
  ## ```
  result = sortAt(x, axis, descending)

proc argsort*(x: Array; axis: int = -1; descending: bool = false; stable: bool = true): Array {.canFail.} =
  ## The indices that sort the array along an axis, as `int64`: `take` with them gives
  ## `sort`. The standard's `argsort`. Equal items keep their order.
  ##
  ## ```nim
  ## let a = asarray([30, 10, 20, 10])
  ## let order = argsort(a)
  ## echo order, " ", take(a, order, axis = 0)
  ## ```
  ## ```text
  ## [1, 3, 2, 0] [10, 10, 20, 30]
  ## ```
  result = argsortAt(x, axis, descending)

proc search*(a, probes: Array; right: bool): Array {.canFail.} =
  ## Where each probe belongs in a sorted array of the same dtype: what `searchsorted` is
  ## written with.
  ##
  ## ```nim
  ## echo search(asarray([10, 20, 30]), asarray([20]), false), " ", search(asarray([10, 20, 30]), asarray([20]), true)
  ## ```
  ## ```text
  ## [1] [2]
  ## ```
  sameBackend("searchsorted", a, probes)
  result = searchAt(a, probes, right)

proc matrixProduct*(a, b: Array): Array {.canFail.} =
  ## The matrix product of two arrays of one dtype: what `matmul` is written with.
  ##
  ## ```nim
  ## echo matrixProduct(asarray([[1, 2], [3, 4]]), asarray([[0, 1], [1, 0]]))
  ## ```
  ## ```text
  ## [[2, 1], [4, 3]]
  ## ```
  sameBackend("matmul", a, b)
  result = matrixProductAt(a, b)

# ---- Between backends

proc to*(a: Array; backend: Backend): Array {.canFail.} =
  ## The same numbers on another backend (a copy), or the array itself when it is there.
  ##
  ## ```nim
  ## let a = asarray([1.0, 2.0])
  ## echo backend(to(a, bkTape)), " ", to(a, bkTape)
  ## ```
  ## ```text
  ## bkTape [1.0, 2.0]
  ## ```
  if backendAt(a) == backend: return a
  checkHeld(dtype(a), backend)
  if backend == bkCpu: result = toCpuAt(a)
  elif backendAt(a) == bkCpu: result = fromCpuAt(a, backend)
  else: result = asarray(values(a), backend)

proc `$`*(a: Array): string =
  ## The array's numbers as text: nested brackets, one level per axis.
  ##
  ## ```nim
  ## echo reshape(asarray([1.0, 2.5, 3.0, 4.0]), [2, 2])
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
