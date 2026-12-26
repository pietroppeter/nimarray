## A backend from outside: narry's own CPU backend, the library with a C interface (`src/narry/capi.nim`), compiled to
## WebAssembly (`build.sh`) and called from a program made with `nim js`. Its arrays live in WebAssembly's memory, and the
## program holds their handles:
##
##   nim js -d:nodejs --path:<this folder> -d:narryBackends=wasm program.nim
##   NARRY_WASM=narry.wasm node program.js
##
## In a page, a script that runs before the program puts the compiled module in `globalThis.narryModule`.
when not defined(js): {.error: "a program on C links the library as it is: -d:narryLibrary".}
import narry/[dtypes, values, scalars, ops, shapes, concepts, version]
import narry/compat/[failing, handing]
include narry/compat/canfail

# ---- WebAssembly, as Nim sees it

{.emit: """
var narryModule = globalThis.narryModule || new WebAssembly.Module(require('fs').readFileSync(process.env.NARRY_WASM));
// the C library asks the system for four things: to write an error, and to stop
var narrySystem = { fd_close: () => 8, fd_seek: () => 8, fd_write: () => 8, proc_exit: (n) => { throw new Error('narry stopped with ' + n); } };
var nw = new WebAssembly.Instance(narryModule, { wasi_snapshot_preview1: narrySystem }).exports;
if (nw._initialize) nw._initialize();
var narryAbiThere = nw.narry_start();
var nwDesk = nw.malloc(4096);                 // where lists and single numbers are handed over
var nwBytes, nwInts, nwFloats, nwBigs;
// WebAssembly's memory is one block. When it grows, the windows on the old one are worth nothing
function nwLook() {
  if (nwInts === undefined || nwInts.buffer !== nw.memory.buffer) {
    const m = nw.memory.buffer;
    nwBytes = new Uint8Array(m); nwInts = new Int32Array(m); nwFloats = new Float64Array(m); nwBigs = new BigInt64Array(m);
  }
}
// a list of whole numbers of 64 bits, each written as two of 32: a BigInt for each would cost more than the call
function nwList(list, at) {
  nwLook();
  const p = nwDesk + at;
  for (let k = 0, i = p >> 2; k < list.length; k++, i += 2) { nwInts[i] = list[k]; nwInts[i + 1] = list[k] >> 31; }
  return p;
}
function nwReadList(n) {
  nwLook();
  const list = new Array(n);
  for (let k = 0; k < n; k++) list[k] = nwInts[(nwDesk >> 2) + 2 * k];
  return list;
}
function nwError() {
  nwLook();
  const p = nw.narry_error();
  return new TextDecoder().decode(nwBytes.subarray(p, nwBytes.indexOf(0, p)));
}
// JavaScript's collector says when an array of the program is gone, some time after, and only between two turns of the event loop
globalThis.narryGone = 0;
var nwOwners = new FinalizationRegistry((h) => { globalThis.narryGone++; nw.narry_free(h); });
globalThis.narryMemory = () => nw.memory.buffer.byteLength;
""".}

type Handle = int           # the address of the library's own array; 0 is a failure

proc abiThere(): int {.importjs: "narryAbiThere@".}
proc owned(a: RootRef; h: Handle) {.importjs: "((a, h) => nwOwners.register(a, h, a))(@)".}
proc lastError(): cstring {.importjs: "nwError(@)".}
proc list(s: seq[int]; at = 0): int {.importjs: "nwList(@)".}
proc readList(n: int): seq[int] {.importjs: "nwReadList(@)".}
proc big(x: int): int64 {.importjs: "BigInt(#)".}

proc narry_free(a: Handle) {.importjs: "nw.narry_free(@)".}
proc narry_dtype(a: Handle): int {.importjs: "nw.narry_dtype(@)".}
proc narry_ndim(a: Handle): int {.importjs: "nw.narry_ndim(@)".}
proc narry_shape(a: Handle; answer: int) {.importjs: "nw.narry_shape(@)".}
proc narry_strides(a: Handle; answer: int) {.importjs: "nw.narry_strides(@)".}
proc narry_offset(a: Handle): int {.importjs: "Number(nw.narry_offset(@))".}
proc narry_load(dtype, ndim, shape, numbers: int): Handle {.importjs: "nw.narry_load(@)".}
proc narry_values(a: Handle; numbers: int): int {.importjs: "nw.narry_values(@)".}
proc narry_copy(a: Handle): Handle {.importjs: "nw.narry_copy(@)".}
proc narry_fill(dtype, ndim, shape, s: int): Handle {.importjs: "nw.narry_fill(@)".}
proc narry_unary(op: int; a: Handle): Handle {.importjs: "nw.narry_unary(@)".}
proc narry_binary(op: int; a, b: Handle): Handle {.importjs: "nw.narry_binary(@)".}
proc narry_astype(a: Handle; dtype, copy: int): Handle {.importjs: "nw.narry_astype(@)".}
proc narry_select(c, a, b: Handle): Handle {.importjs: "nw.narry_select(@)".}
proc narry_item(a: Handle; count, index, answer: int): int {.importjs: "nw.narry_item(@)".}
proc narry_set_item(a: Handle; count, index, s: int): int {.importjs: "nw.narry_set_item(@)".}
proc narry_write(a, b: Handle): int {.importjs: "nw.narry_write(@)".}
proc narry_write_where(a, mask, b: Handle): int {.importjs: "nw.narry_write_where(@)".}
proc narry_scatter(a, places: Handle; axis, axes: int; b: Handle): int {.importjs: "nw.narry_scatter(@)".}
proc narry_writeable(a: Handle): int {.importjs: "nw.narry_writeable(@)".}
proc narry_lock(a: Handle) {.importjs: "nw.narry_lock(@)".}
proc narry_shares_memory(a, b: Handle): int {.importjs: "nw.narry_shares_memory(@)".}
proc narry_memory(a: Handle): Handle {.importjs: "nw.narry_memory(@)".}
proc narry_reshape(a: Handle; ndim, shape, mode: int): Handle {.importjs: "nw.narry_reshape(@)".}
proc narry_permute(a: Handle; count, axes: int): Handle {.importjs: "nw.narry_permute(@)".}
proc narry_slice(a: Handle; axis: int; start, stop, step: int64): Handle {.importjs: "nw.narry_slice(@)".}
proc narry_pick(a: Handle; axis: int; index: int64): Handle {.importjs: "nw.narry_pick(@)".}
proc narry_broadcast_to(a: Handle; ndim, shape: int): Handle {.importjs: "nw.narry_broadcast_to(@)".}
proc narry_diagonal(a: Handle; offset: int64): Handle {.importjs: "nw.narry_diagonal(@)".}
proc narry_reduce(op: int; a: Handle; count, axes, keepdims: int): Handle {.importjs: "nw.narry_reduce(@)".}
proc narry_scan(op: int; a: Handle; axis: int): Handle {.importjs: "nw.narry_scan(@)".}
proc narry_join(count, parts, axis: int): Handle {.importjs: "nw.narry_join(@)".}
proc narry_take(a, indices: Handle; axis: int): Handle {.importjs: "nw.narry_take(@)".}
proc narry_trues(mask: Handle): Handle {.importjs: "nw.narry_trues(@)".}
proc narry_sort(a: Handle; axis, descending: int): Handle {.importjs: "nw.narry_sort(@)".}
proc narry_argsort(a: Handle; axis, descending: int): Handle {.importjs: "nw.narry_argsort(@)".}
proc narry_search(a, probes: Handle; right: int): Handle {.importjs: "nw.narry_search(@)".}
proc narry_matrix_product(a, b: Handle): Handle {.importjs: "nw.narry_matrix_product(@)".}

proc malloc(bytes: int): int {.importjs: "nw.malloc(@)".}
proc free(p: int) {.importjs: "nw.free(@)".}
proc putFloats(s: seq[float]; p: int) {.importjs: "((s, p) => { nwLook(); nwFloats.set(s, p >> 3); })(@)".}
proc putBigs[T](s: seq[T]; p: int) {.importjs: "((s, p) => { nwLook(); nwBigs.set(s, p >> 3); })(@)".}
proc getFloats(p, n: int): seq[float] {.importjs: "((p, n) => { nwLook(); return Array.from(nwFloats.subarray(p >> 3, (p >> 3) + n)); })(@)".}
proc getInts(p, n: int): seq[int64] {.importjs: "((p, n) => { nwLook(); return Array.from(nwBigs.subarray(p >> 3, (p >> 3) + n)); })(@)".}
proc getUints(p, n: int): seq[uint64] {.importjs: "((p, n) => { nwLook(); return Array.from(new BigUint64Array(nw.memory.buffer, p, n)); })(@)".}
proc putHandles(s: seq[int]; p: int) {.importjs: "((s, p) => { nwLook(); nwInts.set(s, p >> 2); })(@)".}

# a `Scalar` as C lays it out: the dtype, then three numbers of 64 bits and one more, each at its place
proc putScalar(p, dtype: int; f, im: float; i: int64; u: uint64) {.importjs: """((p, d, f, im, i, u) => { nwLook(); nwBytes[p] = d;
  const q = p >> 3; nwFloats[q + 1] = f; nwFloats[q + 2] = im; nwBigs[q + 3] = i; nwBigs[q + 4] = u; })(@)""".}
proc scalarDtype(p: int): int {.importjs: "(nwLook(), nwBytes[#])".}
proc scalarFloat(p, k: int): float {.importjs: "nwFloats[(# >> 3) + #]".}
proc scalarInt(p, k: int): int64 {.importjs: "nwBigs[(# >> 3) + #]".}
proc scalarUint(p, k: int): uint64 {.importjs: "BigInt.asUintN(64, nwBigs[(# >> 3) + #])".}
proc desk(at: int): int {.importjs: "(nwDesk + #)".}

if abiThere() != narryAbi: quit("narry: this WebAssembly file is of another version of narry: build it again")

# ---- The array

type WasmArray* = ref object of RootObj
  ## A handle on an array in WebAssembly, with the dtype and the shape beside it once somebody has asked.
  h: Handle
  known: bool
  dt: DType
  shape: seq[int]

const wasmCapabilities* = {capElementwise, capIndexed, capViews, capShaped, capReduced, capArranged, capMultiplied, capMasked}
  ## All that the CPU backend can but one. An operand is written over only when nobody else holds it (`capReused`), and
  ## JavaScript never says how many hold an object.

proc failed() {.canFail.} = fail($lastError())

proc taken(h: Handle): WasmArray {.canFail.} =
  if h == 0: failed()
  result = WasmArray(h: h, known: false, dt: dtFloat64, shape: @[])
  owned(result, h)

proc done(answer: int) {.canFail.} =
  if answer < 0: failed()

proc know(a: WasmArray) =
  a.known = true
  a.dt = DType(narry_dtype(a.h))
  let n = narry_ndim(a.h)
  narry_shape(a.h, desk(0))
  a.shape = readList(n)

proc emptyWasmArray*(): WasmArray = WasmArray(h: 0, known: true, dt: dtFloat64, shape: @[0])
  ## An array with no item, to `load` values into.

proc giveBack*(a: WasmArray) =
  ## Gives the memory back now, for a program that knows it is done with an array.
  proc unregister(a: RootRef) {.importjs: "nwOwners.unregister(#)".}
  if a.h != 0:
    unregister(a)
    narry_free(a.h)
    a.h = 0

proc dtype*(a: WasmArray): DType =
  if not a.known: know(a)
  a.dt
proc shape*(a: WasmArray): seq[int] =
  if not a.known: know(a)
  a.shape

proc load*(a: var WasmArray; v: Values) {.canFail.} =
  let n = len(v)
  let there = (case kind(v.dtype)
    of dkFloat: v.f.len
    of dkComplex: v.f.len div 2
    of dkBool, dkSigned: v.i.len
    of dkUnsigned: v.u.len)
  if there != n: fail("values of " & $there & " numbers for the shape " & shapeText(v.shape))
  let p = malloc(max(1, n) * 16)
  case kind(v.dtype)
  of dkFloat, dkComplex: putFloats(v.f, p)
  of dkBool, dkSigned: putBigs(v.i, p)
  of dkUnsigned: putBigs(v.u, p)
  let h = narry_load(ord(v.dtype), v.shape.len, list(v.shape), p)
  free(p)
  a = taken(h)

proc values*(a: WasmArray): Values {.canFail.} =
  result = emptyValues(dtype(a), shape(a))
  let n = len(result)
  if n == 0: return
  let p = malloc(n * 16)
  let answer = narry_values(a.h, p)
  case kind(result.dtype)
  of dkFloat: result.f = getFloats(p, n)
  of dkComplex: result.f = getFloats(p, 2 * n)
  of dkBool, dkSigned: result.i = getInts(p, n)
  of dkUnsigned: result.u = getUints(p, n)
  free(p)
  done(answer)

proc copy*(a: WasmArray): WasmArray {.canFail.} = taken(narry_copy(a.h))

proc number(s: Scalar): int =
  result = desk(1024)
  putScalar(result, ord(s.dtype), s.f, s.im, s.i, s.u)

proc fill*(a: var WasmArray; dtype: DType; shape: seq[int]; s: Scalar) {.canFail.} =
  a = taken(narry_fill(ord(dtype), shape.len, list(shape), number(s)))

# ---- Elementwise

proc unary*(op: UnaryOp; a: WasmArray): WasmArray {.canFail.} = taken(narry_unary(ord(op), a.h))
proc binary*(op: BinaryOp; a, b: WasmArray): WasmArray {.canFail.} = taken(narry_binary(ord(op), a.h, b.h))
proc astype*(a: WasmArray; to: DType; copy: bool): WasmArray {.canFail.} = taken(narry_astype(a.h, ord(to), ord(copy)))
proc select*(c, a, b: WasmArray): WasmArray {.canFail.} = taken(narry_select(c.h, a.h, b.h))

# ---- Indexed

proc item*(a: WasmArray; index: openArray[int]): Scalar {.canFail.} =
  let p = desk(1024)
  done(narry_item(a.h, index.len, list(@index), p))
  result = Scalar(dtype: DType(scalarDtype(p)), f: scalarFloat(p, 1), im: scalarFloat(p, 2), i: scalarInt(p, 3), u: scalarUint(p, 4))
proc setItem*(a: var WasmArray; index: openArray[int]; s: Scalar) {.canFail.} =
  done(narry_set_item(a.h, index.len, list(@index), number(s)))
proc write*(a: var WasmArray; b: WasmArray) {.canFail.} = done(narry_write(a.h, b.h))
proc writeWhere*(a: var WasmArray; mask, b: WasmArray) {.canFail.} = done(narry_write_where(a.h, mask.h, b.h))
proc scatter*(a: var WasmArray; places: WasmArray; axis, axes: int; b: WasmArray) {.canFail.} =
  done(narry_scatter(a.h, places.h, axis, axes, b.h))
proc writeable*(a: WasmArray): bool = narry_writeable(a.h) == 1
proc lock*(a: var WasmArray) = narry_lock(a.h)

# ---- Viewed

proc strides*(a: WasmArray): seq[int] =
  narry_strides(a.h, desk(0))
  readList(narry_ndim(a.h))
proc offset*(a: WasmArray): int = narry_offset(a.h)
proc sharesMemory*(a, b: WasmArray): bool = narry_shares_memory(a.h, b.h) == 1
proc memory*(a: WasmArray): Values {.canFail.} = values(taken(narry_memory(a.h)))

# ---- Shaped

proc reshape*(a: WasmArray; shape: seq[int]; mode: CopyMode): WasmArray {.canFail.} =
  taken(narry_reshape(a.h, shape.len, list(shape), ord(mode)))
proc permute*(a: WasmArray; axes: seq[int]): WasmArray {.canFail.} = taken(narry_permute(a.h, axes.len, list(axes)))
proc slice*(a: WasmArray; axis, start, stop, step: int): WasmArray {.canFail.} =
  taken(narry_slice(a.h, axis, big(start), big(stop), big(step)))
proc pick*(a: WasmArray; axis, at: int): WasmArray {.canFail.} = taken(narry_pick(a.h, axis, big(at)))
proc broadcastTo*(a: WasmArray; shape: seq[int]): WasmArray {.canFail.} =
  taken(narry_broadcast_to(a.h, shape.len, list(shape)))
proc diagonal*(a: WasmArray; offset: int): WasmArray {.canFail.} = taken(narry_diagonal(a.h, big(offset)))

# ---- Reduced, arranged, multiplied

proc reduce*(op: ReduceOp; a: WasmArray; axes: seq[int]; keepdims: bool): WasmArray {.canFail.} =
  taken(narry_reduce(ord(op), a.h, axes.len, list(axes), ord(keepdims)))
proc scan*(op: ReduceOp; a: WasmArray; axis: int): WasmArray {.canFail.} = taken(narry_scan(ord(op), a.h, axis))
proc join*(parts: seq[WasmArray]; axis: int): WasmArray {.canFail.} =
  var handles: seq[int] = @[]
  for p in parts: handles.add p.h
  let p = malloc(max(1, handles.len) * 4)
  putHandles(handles, p)
  let h = narry_join(parts.len, p, axis)
  free(p)
  result = taken(h)
proc take*(a, indices: WasmArray; axis: int): WasmArray {.canFail.} = taken(narry_take(a.h, indices.h, axis))
proc trues*(mask: WasmArray): WasmArray {.canFail.} = taken(narry_trues(mask.h))
proc sort*(a: WasmArray; axis: int; descending: bool): WasmArray {.canFail.} = taken(narry_sort(a.h, axis, ord(descending)))
proc argsort*(a: WasmArray; axis: int; descending: bool): WasmArray {.canFail.} = taken(narry_argsort(a.h, axis, ord(descending)))
proc search*(a, probes: WasmArray; right: bool): WasmArray {.canFail.} = taken(narry_search(a.h, probes.h, ord(right)))
proc matrixProduct*(a, b: WasmArray): WasmArray {.canFail.} = taken(narry_matrix_product(a.h, b.h))

# ---- The other way: the numbers stay in JavaScript, and are copied in and out for one call
#
# Nothing stays in WebAssembly after the call, so there is nothing to give back later.

proc narry_borrow(dtype, ndim, shape, strides, numbers, writeable, release, owner: int): Handle {.importjs: "nw.narry_borrow(@)".}
proc narry_data(a: Handle): int {.importjs: "nw.narry_data(@)".}
{.emit: """
function nwOut(p, n) {
  nwLook();
  const from = nwFloats, at = p >> 3, to = new Array(n);
  if (n > 0) to[0] = 0.5;                     // these will be numbers with a fraction
  for (let k = 0; k < n; k++) to[k] = from[at + k];
  return to;
}
""".}
proc copiedOut(p, n: int): seq[float] {.importjs: "nwOut(@)".}

type Lent* = object
  ## A `float64` array of JavaScript, for the time of a call.
  h: Handle
  p: int

proc lend*(numbers: seq[float]; shape: seq[int]): Lent {.canFail.} =
  let p = malloc(max(1, numbers.len) * 8)
  putFloats(numbers, p)
  let h = narry_borrow(ord(dtFloat64), shape.len, list(shape), 0, p, 0, 0, 0)
  if h == 0: failed()
  result = Lent(h: h, p: p)

proc over*(x: Lent) =
  narry_free(x.h)
  free(x.p)

proc brought(h: Handle; n: int): seq[float] {.canFail.} =
  ## The numbers of an answer that is one row in memory, and the answer is given back.
  if h == 0: failed()
  hand(result, copiedOut(narry_data(h), n))
  narry_free(h)

proc productBrought*(a, b: Lent; n: int): seq[float] {.canFail.} = hand(result, brought(narry_matrix_product(a.h, b.h), n))
proc unaryBrought*(op: UnaryOp; a: Lent; n: int): seq[float] {.canFail.} = hand(result, brought(narry_unary(ord(op), a.h), n))
proc binaryBrought*(op: BinaryOp; a, b: Lent; n: int): seq[float] {.canFail.} = hand(result, brought(narry_binary(ord(op), a.h, b.h), n))
proc sortBrought*(a: Lent; n: int): seq[float] {.canFail.} = hand(result, brought(narry_sort(a.h, 0, 0), n))
proc sumBrought*(a: Lent): seq[float] {.canFail.} = hand(result, brought(narry_reduce(ord(rSum), a.h, 1, list(@[0]), 0), 1))
