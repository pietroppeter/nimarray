## Internal: the part of `backend.nim` that is written by a macro. It has the enum `Backend`,
## the type `Array`, and for each request a procedure with a branch per backend (`unaryAt`,
## `reduceAt`): `declareBackends` (`compat/backends.nim`) writes them from the list of the
## backends, the library's own and the ones the program was built with
## (`-d:nimarrayBackends=tally`; decision 0037). A program does not import this module:
## `backend.nim` has the same requests under their own names, with their documentation.
##
## It is a module of its own because of Nimony: at the pin, a type that a macro declares is
## seen by the modules that import its module, and not by the lines that follow the macro in
## the same module (the page Nim 2 and Nimony).
import dtypes, values, scalars, ops, shapes, concepts
import compat/[failing, backends, owners, handing, cpubackend]
import backends/tape
when defined(nimarrayBackends):
  # the program's own module, on its path: it imports and exports the modules of the
  # backends named by -d:nimarrayBackends (Nimony does not find an import a macro writes)
  import nimarray_backends
include compat/canfail

# The backends are reached through these, each generic over a concept: a backend that says
# it has a capability and lacks one of its requirements fails to compile here. Nimony also
# checks each body against the concept alone.

proc dtypeOn[B: Stored](a: B): DType = dtype(a)
proc shapeOn[B: Stored](a: B): seq[int] = hand(result, shape(a))
proc loadOn[B: Stored](a: var B; v: Values) {.canFail.} = load(a, v)
proc valuesOn[B: Stored](a: B): Values {.canFail.} = hand(result, values(a))
proc copyOn[B: Stored](a: B): B {.canFail.} = copy(a)
proc unaryOn[B: Elementwise](op: UnaryOp; a: B): B {.canFail.} = unary(op, a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B {.canFail.} = binary(op, a, b)
proc astypeOn[B: Elementwise](a: B; to: DType; copy: bool): B {.canFail.} = astype(a, to, copy)
proc itemOn[B: Indexed](a: B; index: openArray[int]): Scalar {.canFail.} = hand(result, item(a, index))
proc setItemOn[B: Indexed](a: var B; index: openArray[int]; s: Scalar) {.canFail.} = setItem(a, index, s)
proc writeOn[B: Indexed](a: var B; b: B) {.canFail.} = write(a, b)
proc scatterOn[B: Indexed](a: var B; places: B; axis, axes: int; b: B) {.canFail.} = scatter(a, places, axis, axes, b)
proc writeableOn[B: Indexed](a: B): bool = writeable(a)
proc lockOn[B: Indexed](a: var B) = lock(a)
proc stridesOn[B: Viewed](a: B): seq[int] = strides(a)
proc offsetOn[B: Viewed](a: B): int = offset(a)
proc sharesMemoryOn[B: Viewed](a, b: B): bool = sharesMemory(a, b)
proc memoryOn[B: Viewed](a: B): Values {.canFail.} = memory(a)
proc reshapeOn[B: Shaped](a: B; shape: seq[int]; mode: CopyMode): B {.canFail.} = reshape(a, shape, mode)
proc permuteOn[B: Shaped](a: B; axes: seq[int]): B {.canFail.} = permute(a, axes)
proc sliceOn[B: Shaped](a: B; axis, start, stop, step: int): B {.canFail.} = slice(a, axis, start, stop, step)
proc pickOn[B: Shaped](a: B; axis, at: int): B {.canFail.} = pick(a, axis, at)
proc broadcastToOn[B: Shaped](a: B; shape: seq[int]): B {.canFail.} = broadcastTo(a, shape)
proc diagonalOn[B: Shaped](a: B; offset: int): B {.canFail.} = diagonal(a, offset)
proc fillOn[B: Stored](a: var B; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} = fill(a, dtype, shape, s)
proc selectOn[B: Elementwise](c, a, b: B): B {.canFail.} = select(c, a, b)
proc reduceOn[B: Reduced](op: ReduceOp; a: B; axes: seq[int]; keepdims: bool): B {.canFail.} = reduce(op, a, axes, keepdims)
proc scanOn[B: Reduced](op: ReduceOp; a: B; axis: int): B {.canFail.} = scan(op, a, axis)
proc takeOn[B: Arranged](a, indices: B; axis: int): B {.canFail.} = take(a, indices, axis)
proc sortOn[B: Arranged](a: B; axis: int; descending: bool): B {.canFail.} = sort(a, axis, descending)
proc argsortOn[B: Arranged](a: B; axis: int; descending: bool): B {.canFail.} = argsort(a, axis, descending)
proc searchOn[B: Arranged](a, probes: B; right: bool): B {.canFail.} = search(a, probes, right)
proc matrixProductOn[B: Multiplied](a, b: B): B {.canFail.} = matrixProduct(a, b)
proc writeWhereOn[B: Masked](a: var B; mask, b: B) {.canFail.} = writeWhere(a, mask, b)
proc lockMaskedOn[B: Masked](a: var B) = lock(a)
proc binaryOverOn[B: Reused](op: BinaryOp; a, b: B; first, second: bool; place: var Place): B {.canFail.} = binaryOver(op, a, b, first, second, place)
proc updateOn[B: Reused](op: BinaryOp; a: var B; b: B): bool {.canFail.} = update(op, a, b)

declareBackends()

when defined(nimony):
  # the last overload of `asarray` that Nimony tries is one of this module: `compat/lastnames.nim` says why
  # it has every name an argument can have
  type Nothing = object
  proc asarray*(x, dtype, backend, copy, like: Nothing) = discard
