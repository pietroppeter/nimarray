## Internal: the CPU backend when it is a library the program links (decision 0003). It has the names of
## `cpu.nim`, and each request is a call of the C interface (`capi.nim`, `nimarray.h`): the loops
## were compiled once, when the library was built, and not with every program.
##
## It is chosen with `-d:nimarrayLibrary=<path of libnimarray.a>` (`compat/cpubackend.nim`), and nothing else in a
## program changes. Compiled by Nim 2 and by Nimony, for C only.
import ../dtypes, ../values, ../scalars, ../ops, ../shapes, ../concepts, ../version
import ../compat/[failing, rows, owners]
include ../compat/canfail

when defined(nimony):
  import std/syncio          # `quit` lives there

const nimarrayLibrary {.strdefine.} = ""
{.passL: nimarrayLibrary.}
{.passL: "-lm".}
{.passL: "-pthread".}

type
  Handle = uint            # the address of the library's own array; 0 is a failure
  Ints = ptr UncheckedArray[int64]

  Owned = object
    ## The one owner of a handle: when it goes, the array is given back.
    h: Handle

  CpuArray* = ref object
    ## The CPU backend's array: a handle on one that the library keeps.
    own: Owned

proc nimarray_start(): cint {.importc, cdecl.}
proc nimarray_error(): cstring {.importc, cdecl.}
proc nimarray_free(a: Handle) {.importc, cdecl.}
proc nimarray_dtype(a: Handle): cint {.importc, cdecl.}
proc nimarray_ndim(a: Handle): cint {.importc, cdecl.}
proc nimarray_shape(a: Handle; answer: Ints) {.importc, cdecl.}
proc nimarray_strides(a: Handle; answer: Ints) {.importc, cdecl.}
proc nimarray_offset(a: Handle): int64 {.importc, cdecl.}
proc nimarray_load(dtype, ndim: cint; shape: Ints; numbers: pointer): Handle {.importc, cdecl.}
proc nimarray_values(a: Handle; numbers: pointer): cint {.importc, cdecl.}
proc nimarray_copy(a: Handle): Handle {.importc, cdecl.}
proc nimarray_fill(dtype, ndim: cint; shape: Ints; s: ptr Scalar): Handle {.importc, cdecl.}
proc nimarray_unary(op: cint; a: Handle): Handle {.importc, cdecl.}
proc nimarray_binary(op: cint; a, b: Handle): Handle {.importc, cdecl.}
proc nimarray_binary_over(op: cint; a, b: Handle; first, second: cint; place: ptr cint): Handle {.importc, cdecl.}
proc nimarray_update(op: cint; a, b: Handle): cint {.importc, cdecl.}
proc nimarray_astype(a: Handle; dtype, copy: cint): Handle {.importc, cdecl.}
proc nimarray_select(c, a, b: Handle): Handle {.importc, cdecl.}
proc nimarray_item(a: Handle; count: cint; index: Ints; answer: ptr Scalar): cint {.importc, cdecl.}
proc nimarray_set_item(a: Handle; count: cint; index: Ints; s: ptr Scalar): cint {.importc, cdecl.}
proc nimarray_write(a, b: Handle): cint {.importc, cdecl.}
proc nimarray_write_where(a, mask, b: Handle): cint {.importc, cdecl.}
proc nimarray_scatter(a, places: Handle; axis, axes: cint; b: Handle): cint {.importc, cdecl.}
proc nimarray_writeable(a: Handle): cint {.importc, cdecl.}
proc nimarray_lock(a: Handle) {.importc, cdecl.}
proc nimarray_shares_memory(a, b: Handle): cint {.importc, cdecl.}
proc nimarray_memory(a: Handle): Handle {.importc, cdecl.}
proc nimarray_reshape(a: Handle; ndim: cint; shape: Ints; mode: cint): Handle {.importc, cdecl.}
proc nimarray_permute(a: Handle; count: cint; axes: Ints): Handle {.importc, cdecl.}
proc nimarray_slice(a: Handle; axis: cint; start, stop, step: int64): Handle {.importc, cdecl.}
proc nimarray_pick(a: Handle; axis: cint; index: int64): Handle {.importc, cdecl.}
proc nimarray_broadcast_to(a: Handle; ndim: cint; shape: Ints): Handle {.importc, cdecl.}
proc nimarray_diagonal(a: Handle; offset: int64): Handle {.importc, cdecl.}
proc nimarray_reduce(op: cint; a: Handle; count: cint; axes: Ints; keepdims: cint): Handle {.importc, cdecl.}
proc nimarray_scan(op: cint; a: Handle; axis: cint): Handle {.importc, cdecl.}
proc nimarray_join(count: cint; parts: ptr UncheckedArray[Handle]; axis: cint): Handle {.importc, cdecl.}
proc nimarray_take(a, indices: Handle; axis: cint): Handle {.importc, cdecl.}
proc nimarray_trues(mask: Handle): Handle {.importc, cdecl.}
proc nimarray_sort(a: Handle; axis, descending: cint): Handle {.importc, cdecl.}
proc nimarray_argsort(a: Handle; axis, descending: cint): Handle {.importc, cdecl.}
proc nimarray_search(a, probes: Handle; right: cint): Handle {.importc, cdecl.}
proc nimarray_matrix_product(a, b: Handle): Handle {.importc, cdecl.}

proc `=wasMoved`(x: var Owned) = x.h = 0'u
proc `=destroy`(x: Owned) =
  if x.h != 0'u: nimarray_free(x.h)
proc `=copy`(dest: var Owned; source: Owned) {.error.}
proc `=dup`(x: Owned): Owned {.error.}

# ---- To and from the C interface

if nimarray_start() != cint(nimarrayAbi):
  quit("nimarray: the library that was linked has another C interface than this version of nimarray: build it again")

proc failed() {.noreturn, canFail.} =
  ## The library's message, as an error of this program.
  fail($nimarray_error())

proc taken(h: Handle): CpuArray {.canFail.} =
  ## The array of a handle the library has just given.
  if h == 0'u: failed()
  result = CpuArray(own: Owned(h: h))

proc done(answer: cint) {.canFail.} =
  if answer < 0'i32: failed()

template h(a: CpuArray): Handle = a.own.h

proc ints(s: seq[int]): Ints {.inline.} = cast[Ints](rowOf(s))      # an int has 64 bits wherever there is a library

proc code(b: bool): cint {.inline.} = (if b: 1'i32 else: 0'i32)

# ---- Stored

const cpuCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked, capReused}
  ## What the CPU backend can do: everything.

proc emptyCpuArray*(): CpuArray = CpuArray(own: Owned(h: 0'u))
  ## An array with no item yet, to `load` values into.

proc dtype*(a: CpuArray): DType =
  if h(a) == 0'u: result = dtFloat64
  else: result = DType(nimarray_dtype(h(a)))

proc shape*(a: CpuArray): seq[int] =
  if h(a) == 0'u: return @[0]
  result = newSeq[int](int(nimarray_ndim(h(a))))
  if result.len > 0: nimarray_shape(h(a), ints(result))

proc load*(a: var CpuArray; v: Values) {.canFail.} =
  let n = len(v)
  let there = (case kind(v.dtype)
    of dkFloat: v.f.len
    of dkComplex: v.f.len div 2
    of dkBool, dkSigned: v.i.len
    of dkUnsigned: v.u.len)
  if there != n: fail("values of " & $there & " numbers for the shape " & shapeText(v.shape))
  var first = cast[pointer](rowOf(v.f))
  case kind(v.dtype)
  of dkFloat, dkComplex: discard
  of dkBool, dkSigned: first = cast[pointer](rowOf(v.i))
  of dkUnsigned: first = cast[pointer](rowOf(v.u))
  a = taken(nimarray_load(cint(ord(v.dtype)), cint(v.shape.len), ints(v.shape), first))

proc values*(a: CpuArray): Values {.canFail.} =
  result = emptyValues(dtype(a), shape(a))
  let n = len(result)
  if n == 0: return
  case kind(result.dtype)
  of dkFloat:
    result.f = unwritten[float](n)
    done(nimarray_values(h(a), cast[pointer](rowOf(result.f))))
  of dkComplex:
    result.f = unwritten[float](2 * n)
    done(nimarray_values(h(a), cast[pointer](rowOf(result.f))))
  of dkBool, dkSigned:
    result.i = unwritten[int64](n)
    done(nimarray_values(h(a), cast[pointer](rowOf(result.i))))
  of dkUnsigned:
    result.u = unwritten[uint64](n)
    done(nimarray_values(h(a), cast[pointer](rowOf(result.u))))

proc copy*(a: CpuArray): CpuArray {.canFail.} = taken(nimarray_copy(h(a)))

proc fill*(a: var CpuArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  var number = s
  a = taken(nimarray_fill(cint(ord(dtype)), cint(shape.len), ints(shape), addr number))

# ---- Elementwise

proc unary*(op: UnaryOp; a: CpuArray): CpuArray {.canFail.} = taken(nimarray_unary(cint(ord(op)), h(a)))
proc binary*(op: BinaryOp; a, b: CpuArray): CpuArray {.canFail.} = taken(nimarray_binary(cint(ord(op)), h(a), h(b)))
proc astype*(a: CpuArray; to: DType; copy: bool): CpuArray {.canFail.} =
  taken(nimarray_astype(h(a), cint(ord(to)), code(copy)))
proc select*(c, a, b: CpuArray): CpuArray {.canFail.} = taken(nimarray_select(h(c), h(a), h(b)))

proc binaryOver*(op: BinaryOp; a, b: CpuArray; first, second: bool; place: var Place): CpuArray {.canFail.} =
  # this program answers for the owners of its own references, the library for those of the numbers
  var where = 0'i32
  result = taken(nimarray_binary_over(cint(ord(op)), h(a), h(b), code(first and alone(a)), code(second and alone(b)),
                                      cast[ptr cint](addr where)))
  place = Place(where)

proc update*(op: BinaryOp; a: var CpuArray; b: CpuArray): bool {.canFail.} =
  let answer = nimarray_update(cint(ord(op)), h(a), h(b))
  done(answer)
  result = answer == 1'i32

# ---- Indexed

proc item*(a: CpuArray; index: openArray[int]): Scalar {.canFail.} =
  var place: seq[int] = @[]
  for i in index: place.add i
  result = scalar(false)
  done(nimarray_item(h(a), cint(place.len), ints(place), addr result))

proc setItem*(a: var CpuArray; index: openArray[int]; s: Scalar) {.canFail.} =
  var place: seq[int] = @[]
  for i in index: place.add i
  var number = s
  done(nimarray_set_item(h(a), cint(place.len), ints(place), addr number))

proc write*(a: var CpuArray; b: CpuArray) {.canFail.} = done(nimarray_write(h(a), h(b)))
proc writeWhere*(a: var CpuArray; mask, b: CpuArray) {.canFail.} = done(nimarray_write_where(h(a), h(mask), h(b)))
proc scatter*(a: var CpuArray; places: CpuArray; axis, axes: int; b: CpuArray) {.canFail.} =
  done(nimarray_scatter(h(a), h(places), cint(axis), cint(axes), h(b)))
proc writeable*(a: CpuArray): bool = nimarray_writeable(h(a)) == 1'i32
proc lock*(a: var CpuArray) = nimarray_lock(h(a))

# ---- Viewed

proc strides*(a: CpuArray): seq[int] =
  result = newSeq[int](int(nimarray_ndim(h(a))))
  if result.len > 0: nimarray_strides(h(a), ints(result))
proc offset*(a: CpuArray): int = int(nimarray_offset(h(a)))
proc sharesMemory*(a, b: CpuArray): bool = nimarray_shares_memory(h(a), h(b)) == 1'i32
proc memory*(a: CpuArray): Values {.canFail.} = values(taken(nimarray_memory(h(a))))

# ---- Shaped

proc reshape*(a: CpuArray; shape: seq[int]; mode: CopyMode): CpuArray {.canFail.} =
  taken(nimarray_reshape(h(a), cint(shape.len), ints(shape), cint(ord(mode))))
proc permute*(a: CpuArray; axes: seq[int]): CpuArray {.canFail.} =
  taken(nimarray_permute(h(a), cint(axes.len), ints(axes)))
proc slice*(a: CpuArray; axis, start, stop, step: int): CpuArray {.canFail.} =
  taken(nimarray_slice(h(a), cint(axis), int64(start), int64(stop), int64(step)))
proc pick*(a: CpuArray; axis, at: int): CpuArray {.canFail.} = taken(nimarray_pick(h(a), cint(axis), int64(at)))
proc broadcastTo*(a: CpuArray; shape: seq[int]): CpuArray {.canFail.} =
  taken(nimarray_broadcast_to(h(a), cint(shape.len), ints(shape)))
proc diagonal*(a: CpuArray; offset: int): CpuArray {.canFail.} = taken(nimarray_diagonal(h(a), int64(offset)))

# ---- Reduced, arranged, multiplied

proc reduce*(op: ReduceOp; a: CpuArray; axes: seq[int]; keepdims: bool): CpuArray {.canFail.} =
  taken(nimarray_reduce(cint(ord(op)), h(a), cint(axes.len), ints(axes), code(keepdims)))
proc scan*(op: ReduceOp; a: CpuArray; axis: int): CpuArray {.canFail.} =
  taken(nimarray_scan(cint(ord(op)), h(a), cint(axis)))
proc join*(parts: seq[CpuArray]; axis: int): CpuArray {.canFail.} =
  var handles: seq[Handle] = @[]
  for p in parts: handles.add h(p)
  result = taken(nimarray_join(cint(parts.len), rowOf(handles), cint(axis)))
proc take*(a, indices: CpuArray; axis: int): CpuArray {.canFail.} = taken(nimarray_take(h(a), h(indices), cint(axis)))
proc trues*(mask: CpuArray): CpuArray {.canFail.} = taken(nimarray_trues(h(mask)))
proc sort*(a: CpuArray; axis: int; descending: bool): CpuArray {.canFail.} =
  taken(nimarray_sort(h(a), cint(axis), code(descending)))
proc argsort*(a: CpuArray; axis: int; descending: bool): CpuArray {.canFail.} =
  taken(nimarray_argsort(h(a), cint(axis), code(descending)))
proc search*(a, probes: CpuArray; right: bool): CpuArray {.canFail.} =
  taken(nimarray_search(h(a), h(probes), code(right)))
proc matrixProduct*(a, b: CpuArray): CpuArray {.canFail.} = taken(nimarray_matrix_product(h(a), h(b)))
