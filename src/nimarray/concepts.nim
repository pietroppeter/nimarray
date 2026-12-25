## The concepts: what a backend's own array type must have, as capabilities.
##
## A user's program never sees these (decision 0015): it has one type, `Array`, and the backend
## is chosen when the program runs. The concepts are how the library checks a backend when it
## is compiled: the one module that reaches the backends (`src/nimarray/backend.nim`) calls
## each of them through a procedure that is generic over a concept, so a backend that lacks a
## requirement does not compile, on Nim and on Nimony.
##
## Each concept spells out all its requirements (Nim 2 ignores the parent of `concept of`),
## and a backend may satisfy only some: a backend that records instead of computing is
## neither `Indexed` nor `Viewed`, and is all the others.
##
## The requirements are few on purpose: they are everything a backend has to write. The
## functions of the standard are written once on top of them (`functions.nim`): `mean` is a
## `reduce` and a division, `stack` a `reshape` and a `join`, `diff` two `slice`s and a
## subtraction.
import dtypes, values, scalars, ops, shapes

type
  Capability* = enum
    ## What a backend can do, beyond holding numbers: one name per concept below, `Stored`
    ## apart, which every backend is. A backend says which it has in a constant, a set of
    ## these (`cpuCapabilities`), and `has(backend, capability)` reads it.
    capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied,
    capMasked, capReused

  Stored* = concept
    ## Every backend: its array says what it holds, and numbers can enter and leave it.
    proc dtype(a: Self): DType
    proc shape(a: Self): seq[int]
    proc load(a: var Self; v: Values)
    proc values(a: Self): Values
    proc copy(a: Self): Self
    proc fill(a: var Self; dtype: DType; shape: seq[int]; s: Scalar)

  Elementwise* = concept
    ## A backend that can apply an operation to every element, and convert a dtype.
    proc unary(op: UnaryOp; a: Self): Self
    proc binary(op: BinaryOp; a, b: Self): Self
    proc astype(a: Self; to: DType; copy: bool): Self
    proc select(c, a, b: Self): Self

  Indexed* = concept
    ## A backend whose elements can be read and written in place: one at a time, or a whole
    ## array over another (`write`, what `a[1 .. 2] = b` and `a += b` ask for), or the items at
    ## some positions along `axes` axes from `axis` on (`scatter`, what `a[rows] = b` asks for).
    ## It can also be marked read-only.
    proc item(a: Self; index: openArray[int]): Scalar
    proc setItem(a: var Self; index: openArray[int]; s: Scalar)
    proc write(a: var Self; b: Self)
    proc scatter(a: var Self; places: Self; axis, axes: int; b: Self)
    proc writeable(a: Self): bool
    proc lock(a: var Self)

  Viewed* = concept
    ## A backend whose arrays are ways to read a block of numbers: a shape, strides and an
    ## offset, so that what `Shaped` asks for copies nothing.
    proc strides(a: Self): seq[int]
    proc offset(a: Self): int
    proc sharesMemory(a, b: Self): bool
    proc memory(a: Self): Values

  Shaped* = concept
    ## A backend that can read an array in another shape, order of axes, part or size. Whether
    ## the answer shares the numbers is another matter (`Viewed`).
    proc reshape(a: Self; shape: seq[int]; mode: CopyMode): Self
    proc permute(a: Self; axes: seq[int]): Self
    proc slice(a: Self; axis, start, stop, step: int): Self
    proc pick(a: Self; axis, at: int): Self
    proc broadcastTo(a: Self; shape: seq[int]): Self
    proc diagonal(a: Self; offset: int): Self

  Reduced* = concept
    ## A backend that can fold axes away (`sum`, `max`, `any`), and keep a running fold along
    ## one (`cumulative_sum`).
    proc reduce(op: ReduceOp; a: Self; axes: seq[int]; keepdims: bool): Self
    proc scan(op: ReduceOp; a: Self; axis: int): Self

  Arranged* = concept
    ## A backend that can move items around: take items by their index, put them in order,
    ## find where an item belongs. It also joins arrays, `join(parts: seq[Self]; axis: int)`,
    ## which is not written here: Nimony at the pin does not match a requirement that takes a
    ## `seq[Self]` (the page Nim 2 and Nimony), so `backend.nim` calls each backend's `join`
    ## by name, and a backend without one still fails to compile there.
    ##
    ## The indices of `take` are integers of any shape, or a mask: an array of bools with one
    ## axis, as long as the one taken from, for the items where it is true. So are the places of
    ## `scatter`.
    proc take(a, indices: Self; axis: int): Self
    proc sort(a: Self; axis: int; descending: bool): Self
    proc argsort(a: Self; axis: int; descending: bool): Self
    proc search(a, probes: Self; right: bool): Self

  Multiplied* = concept
    ## A backend that has the matrix product.
    proc matrixProduct(a, b: Self): Self

  Masked* = concept
    ## A backend that can put numbers in an array where a mask is true, and keep the rest:
    ## `a[mask] = 0`. No shape depends on the numbers, so a backend that records can do it: it
    ## is `where(mask, b, a)`, and `a` is that from then on. It must refuse to write into a
    ## part of another array that would not see it. `lock` marks the array read-only.
    proc writeWhere(a: var Self; mask, b: Self)
    proc lock(a: var Self)

  Reused* = concept
    ## A backend that can write an answer over numbers it already has, instead of into new ones
    ## (decision 0054). `binaryOver` is `binary`, told which operands the caller is about to
    ## drop: it may write over one that nobody else holds, and `place` says what it did.
    ## `update` writes `op(a, b)` over `a`, whoever holds it, and answers false, with nothing
    ## written, when it cannot. A backend without this capability is asked for `binary`, and for
    ## `binary` and `write`: the numbers are the same.
    proc binaryOver(op: BinaryOp; a, b: Self; first, second: bool; place: var Place): Self
    proc update(op: BinaryOp; a: var Self; b: Self): bool
