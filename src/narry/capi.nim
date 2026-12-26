## Internal: narry's CPU backend as a library with a C interface (decision 0003): what
## `tools/library.nim` builds into `libnarry.a`. A program does not import this module. A C program includes
## `narry.h`, beside this file, which says what each function does; a Nim or a Nimony program is built with
## `-d:narryLibrary=<the file>` and changes nothing else (`backends/linked.nim` is the other side).
##
## The functions are the requests a backend answers (`concepts.nim`), one for one, and what a C program needs besides:
## to start, to read an error, to give an array back, and to reach its numbers.
##
## - **An array is a handle**: the address of a `CpuArray`, with one owner more, which `narry_free` takes away.
## - **No failure leaves the library as an exception.** A function that gives an array gives 0, one that gives a
##   yes or no gives -1, and `narry_error` has the message.
## - **One call at a time** (as in nimaki, its decision 0026): a view and its array share a count of owners, which two
##   threads must not change at once. What only reads an array's shape takes no turn: an array never changes it.
import dtypes, values, scalars, ops, shapes, version
import backends/cpu, backends/cpu/buffers
import compat/numbers

type
  Handle = pointer
  Ints = ptr UncheckedArray[int64]
  Handles = ptr UncheckedArray[Handle]

{.pragma: api, exportc, dynlib, cdecl.}

when compileOption("threads"):
  import std/locks
  var turnLock: Lock
  initLock turnLock
else:                      # WebAssembly in a page: one thread, and no lock to take
  var turnLock: bool
  template acquire(lock: bool) = discard
  template release(lock: bool) = discard

var lastError {.threadvar.}: array[512, char]   # no string: a thread that Nim did not start would never free it

proc remember(msg: string) =
  let n = min(msg.len, lastError.len - 1)
  for k in 0 ..< n: lastError[k] = msg[k]
  lastError[n] = '\0'

type
  Loan = object
    ## Memory that a program lent, and what to call when nobody reads it any more.
    release: Release
    owner: pointer
    next: ptr Loan

var ended: ptr Loan        # the loans that are over, to be told when the turn is

proc loanEnds(loan: pointer) {.cdecl, raises: [].} =
  let loan = cast[ptr Loan](loan)
  loan.next = ended
  ended = loan

proc endTurn() =
  ## Lets the next thread in, and only then tells the lenders: what they do then may take a lock of their own, as
  ## Python's, which the next thread may be holding.
  var loan = ended
  ended = nil
  release turnLock
  while loan != nil:
    let next = loan.next
    if loan.release != nil: loan.release(loan.owner)
    deallocShared(loan)
    loan = next

template turn(failure, body: untyped) =
  ## `body`, when no other thread is in the library. Whatever goes wrong gives `failure`.
  acquire turnLock
  try: body
  except Exception as e:
    remember(e.msg)
    result = failure
  # An error is the one object here that could be part of a cycle: the thread's list of those is emptied, since
  # another thread may come next.
  if result == failure: GC_fullCollect()
  endTurn()

template at(h: Handle): CpuArray = cast[CpuArray](h)

proc give(a: CpuArray): Handle =
  GC_ref(a)
  result = cast[Handle](a)

proc list(n: cint; p: Ints): seq[int] =
  result = newSeq[int](n)
  for k in 0 ..< int(n): result[k] = int(p[k])

when sizeof(int) == 8:
  template places(n: cint; p: Ints): untyped = toOpenArray(cast[ptr UncheckedArray[int]](p), 0, int(n) - 1)
else:
  template places(n: cint; p: Ints): untyped = list(n, p)

proc put(s: seq[int]; p: Ints) =
  for k in 0 ..< s.len: p[k] = int64(s[k])

proc oneOf[T: enum](code: cint; what: string): T =
  if code < 0 or code > cint(ord(high(T))): raise newException(ValueError, "there is no " & what & " " & $code)
  result = T(code)

# ---- What a handle's own fields say

proc firstNumber(a: CpuArray): pointer =
  ## The address of the array's first item; nil when it has none.
  if size(a.shape) == 0: return nil
  let first = (if isComplex(a.dt): 2 * a.offset else: a.offset)
  let b = a.buf
  case b.dtype
  of dtBool: result = at(b.b, first)
  of dtInt8: result = at(b.i8, first)
  of dtInt16: result = at(b.i16, first)
  of dtInt32: result = at(b.i32, first)
  of dtInt64: result = at(b.i64, first)
  of dtUint8: result = at(b.u8, first)
  of dtUint16: result = at(b.u16, first)
  of dtUint32: result = at(b.u32, first)
  of dtUint64: result = at(b.u64, first)
  of dtFloat32: result = at(b.f32, first)
  of dtFloat64: result = at(b.f64, first)
  of dtComplex64, dtComplex128: result = nil          # a buffer is never complex

proc itemSize(d: DType): int =
  case d
  of dtBool, dtInt8, dtUint8: 1
  of dtInt16, dtUint16: 2
  of dtInt32, dtUint32, dtFloat32: 4
  of dtInt64, dtUint64, dtFloat64, dtComplex64: 8
  of dtComplex128: 16

proc wholeBuffer(a: CpuArray): CpuArray =
  ## The whole buffer the array reads, as one row that is not written to.
  let n = bufferLen(a.buf) div (if isComplex(a.dt): 2 else: 1)
  result = CpuArray(buf: a.buf, dt: a.dt, shape: @[n], strides: @[1], offset: 0, readOnly: true)

# ---- The library

proc startNim() {.importc: "inside_narry_NimMain", cdecl.}
var started: cint

proc narry_start(): cint {.api.} =
  if started == 0:
    started = 1
    startNim()
  result = narryAbi

proc narry_abi(): cint {.api.} = narryAbi
proc narry_version(): cstring {.api.} = cstring(narryVersion)
proc narry_error(): cstring {.api.} = cast[cstring](addr lastError[0])
proc narry_free(a: Handle) {.api.} =
  if a != nil:
    acquire turnLock
    GC_unref(at a)
    endTurn()

# ---- Stored

proc narry_dtype(a: Handle): cint {.api.} = cint(ord(dtype(at a)))
proc narry_ndim(a: Handle): cint {.api.} = cint((at a).shape.len)
proc narry_shape(a: Handle; answer: Ints) {.api.} =
  put((at a).shape, answer)
proc narry_strides(a: Handle; answer: Ints) {.api.} =
  put((at a).strides, answer)
proc narry_offset(a: Handle): int64 {.api.} = int64(offset(at a))

proc narry_load(dtype, ndim: cint; shape: Ints; numbers: pointer): Handle {.api.} =
  turn nil:
    var v = emptyValues(oneOf[DType](dtype, "dtype"), list(ndim, shape))
    let n = len(v)
    template taken(field: untyped; T: typedesc; count: int) =
      field = newSeqUninit[T](count)
      if count > 0: copyMem(addr field[0], numbers, count * sizeof(T))
    case kind(v.dtype)
    of dkFloat: taken(v.f, float, n)
    of dkComplex: taken(v.f, float, 2 * n)
    of dkBool, dkSigned: taken(v.i, int64, n)
    of dkUnsigned: taken(v.u, uint64, n)
    var a = emptyCpuArray()
    load(a, v)
    result = give(a)

proc narry_new(dtype, ndim: cint; shape: Ints): Handle {.api.} =
  turn nil:
    let d = oneOf[DType](dtype, "dtype")
    let shape = list(ndim, shape)
    result = give(freshAs(newBuffer(d, size(shape)), d, shape))

proc narry_borrow(dtype, ndim: cint; shape, strides: Ints; numbers: pointer; writeable: cint;
                     release: Release; owner: pointer): Handle {.api.} =
  turn nil:
    let d = oneOf[DType](dtype, "dtype")
    let shape = list(ndim, shape)
    let steps = (if strides == nil: rowStrides(shape) else: list(ndim, strides))
    # the numbers from the lowest place that is read to the highest, which strides below zero put before the first
    var low, high = 0
    if size(shape) == 0: high = -1
    else:
      for k in 0 ..< shape.len:
        let far = (shape[k] - 1) * steps[k]
        if far < 0: low += far
        else: high += far
    let parts = (if isComplex(d): 2 else: 1)
    let n = (high - low + 1) * parts
    if n > 0 and numbers == nil: raise newException(ValueError, "no memory to borrow: the address of the numbers is 0")
    let start = cast[pointer](cast[int](numbers) + low * itemSize(d))
    let loan = cast[ptr Loan](allocShared0(sizeof(Loan)))
    loan.release = release
    loan.owner = owner
    let buf = borrowedBuffer(d, start, n, loanEnds, loan)
    buf.frozen = writeable == 0
    result = give(CpuArray(buf: buf, dt: d, shape: shape, strides: steps, offset: -low, readOnly: false))

proc narry_values(a: Handle; numbers: pointer): cint {.api.} =
  turn -1:
    let v = values(at a)
    if v.f.len > 0: copyMem(numbers, addr v.f[0], v.f.len * 8)
    elif v.i.len > 0: copyMem(numbers, addr v.i[0], v.i.len * 8)
    elif v.u.len > 0: copyMem(numbers, addr v.u[0], v.u.len * 8)

proc narry_copy(a: Handle): Handle {.api.} =
  turn nil: result = give(copy(at a))

proc narry_fill(dtype, ndim: cint; shape: Ints; s: ptr Scalar): Handle {.api.} =
  turn nil:
    var a = emptyCpuArray()
    fill(a, oneOf[DType](dtype, "dtype"), list(ndim, shape), s[])
    result = give(a)

proc narry_data(a: Handle): pointer {.api.} = firstNumber(at a)
proc narry_item_size(dtype: cint): cint {.api.} =
  if dtype >= 0 and dtype <= cint(ord(high(DType))): cint(itemSize(DType(dtype))) else: 0

# ---- Elementwise

proc narry_unary(op: cint; a: Handle): Handle {.api.} =
  turn nil: result = give(unary(oneOf[UnaryOp](op, "operation on one array"), at a))

proc narry_binary(op: cint; a, b: Handle): Handle {.api.} =
  turn nil: result = give(binary(oneOf[BinaryOp](op, "operation on two arrays"), at a, at b))

proc narry_binary_over(op: cint; a, b: Handle; first, second: cint; place: ptr cint): Handle {.api.} =
  turn nil:
    var where = onNew
    result = give(binaryOver(oneOf[BinaryOp](op, "operation on two arrays"), at a, at b, first != 0, second != 0, where))
    place[] = cint(ord(where))

proc narry_update(op: cint; a, b: Handle): cint {.api.} =
  turn -1:
    var x = at a
    result = cint(ord(update(oneOf[BinaryOp](op, "operation on two arrays"), x, at b)))

proc narry_astype(a: Handle; dtype, copy: cint): Handle {.api.} =
  turn nil: result = give(astype(at a, oneOf[DType](dtype, "dtype"), copy != 0))

proc narry_select(c, a, b: Handle): Handle {.api.} =
  turn nil: result = give(select(at c, at a, at b))

# ---- Indexed

proc narry_item(a: Handle; count: cint; index: Ints; answer: ptr Scalar): cint {.api.} =
  turn -1: answer[] = item(at a, places(count, index))

proc narry_set_item(a: Handle; count: cint; index: Ints; s: ptr Scalar): cint {.api.} =
  turn -1:
    var x = at a
    setItem(x, places(count, index), s[])

proc narry_write(a, b: Handle): cint {.api.} =
  turn -1:
    var x = at a
    write(x, at b)

proc narry_write_where(a, mask, b: Handle): cint {.api.} =
  turn -1:
    var x = at a
    writeWhere(x, at mask, at b)

proc narry_scatter(a, places: Handle; axis, axes: cint; b: Handle): cint {.api.} =
  turn -1:
    var x = at a
    scatter(x, at places, int(axis), int(axes), at b)

proc narry_writeable(a: Handle): cint {.api.} = cint(ord(writeable(at a)))
proc narry_lock(a: Handle) {.api.} =
  var x = at a
  lock(x)
proc narry_shares_memory(a, b: Handle): cint {.api.} =
  turn -1: result = cint(ord(sharesMemory(at a, at b)))
proc narry_memory(a: Handle): Handle {.api.} =
  turn nil: result = give(wholeBuffer(at a))

# ---- Shaped

proc narry_reshape(a: Handle; ndim: cint; shape: Ints; mode: cint): Handle {.api.} =
  turn nil: result = give(reshape(at a, list(ndim, shape), oneOf[CopyMode](mode, "way to copy")))
proc narry_permute(a: Handle; count: cint; axes: Ints): Handle {.api.} =
  turn nil: result = give(permute(at a, list(count, axes)))
proc narry_slice(a: Handle; axis: cint; start, stop, step: int64): Handle {.api.} =
  turn nil: result = give(slice(at a, int(axis), int(start), int(stop), int(step)))
proc narry_pick(a: Handle; axis: cint; index: int64): Handle {.api.} =
  turn nil: result = give(pick(at a, int(axis), int(index)))
proc narry_broadcast_to(a: Handle; ndim: cint; shape: Ints): Handle {.api.} =
  turn nil: result = give(broadcastTo(at a, list(ndim, shape)))
proc narry_diagonal(a: Handle; offset: int64): Handle {.api.} =
  turn nil: result = give(diagonal(at a, int(offset)))

# ---- Reduced, arranged, multiplied

proc narry_reduce(op: cint; a: Handle; count: cint; axes: Ints; keepdims: cint): Handle {.api.} =
  turn nil: result = give(reduce(oneOf[ReduceOp](op, "reduction"), at a, list(count, axes), keepdims != 0))
proc narry_scan(op: cint; a: Handle; axis: cint): Handle {.api.} =
  turn nil: result = give(scan(oneOf[ReduceOp](op, "reduction"), at a, int(axis)))
proc narry_join(count: cint; parts: Handles; axis: cint): Handle {.api.} =
  turn nil:
    var own = newSeq[CpuArray](count)
    for k in 0 ..< int(count): own[k] = at parts[k]
    result = give(join(own, int(axis)))
proc narry_take(a, indices: Handle; axis: cint): Handle {.api.} =
  turn nil: result = give(take(at a, at indices, int(axis)))
proc narry_trues(mask: Handle): Handle {.api.} =
  turn nil: result = give(trues(at mask))
proc narry_sort(a: Handle; axis, descending: cint): Handle {.api.} =
  turn nil: result = give(sort(at a, int(axis), descending != 0))
proc narry_argsort(a: Handle; axis, descending: cint): Handle {.api.} =
  turn nil: result = give(argsort(at a, int(axis), descending != 0))
proc narry_search(a, probes: Handle; right: cint): Handle {.api.} =
  turn nil: result = give(search(at a, at probes, right != 0))
proc narry_matrix_product(a, b: Handle): Handle {.api.} =
  turn nil: result = give(matrixProduct(at a, at b))
