## The matrix product of src/narry/backends/gpu.nim as it was when the post was written, 26 December 2026.

var plainProducts {.threadvar.}: bool

proc gpuPlainProducts*(on: bool) = plainProducts = on
  ## The matrix product the plain way, each item of the answer by a worker of its own and from the first product to the last: slower, and
  ## what the quick one is checked against.

proc plainProduct(a, b: GpuArray; shape: seq[int]): GpuArray {.canFail.} =
  ## Each item of the answer by a worker of its own.
  let na = a.way.shape.len
  let nb = b.way.shape.len
  result = newArray(dtype(a), shape, @[])
  let count = a.way.shape[na - 1]
  let n = size(shape)
  var told: seq[int32] = @[]
  var x = 1
  var y = 1
  start(told, toldLen, n, x, y)
  told[2] = int32(count)
  told[3] = int32(shape.len)
  told[4] = int32(a.way.offset)
  told[5] = int32(b.way.offset)
  told[6] = int32(a.way.strides[na - 1])
  told[7] = int32(if nb == 1: b.way.strides[0] else: b.way.strides[nb - 2])
  for d in 0 ..< shape.len: told[8 + d] = int32(shape[d])
  # the answer's last axes are the rows of the left side and the columns of the right, and before them are the stacks
  var last = shape.len
  if nb > 1:
    last = last - 1
    told[24 + last] = int32(b.way.strides[nb - 1])
  if na > 1:
    last = last - 1
    told[16 + last] = int32(a.way.strides[na - 2])
  for d in 0 ..< last:
    let inA = d - last + max(na - 2, 0)
    let inB = d - last + max(nb - 2, 0)
    if inA >= 0 and a.way.shape[inA] > 1: told[16 + d] = int32(a.way.strides[inA])
    if inB >= 0 and b.way.shape[inB] > 1: told[24 + d] = int32(b.way.strides[inB])
  compute(a.buf.numbers)
  compute(b.buf.numbers)
  let name = "product " & $number(dtype(a))
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, productKernel(dtype(a)))
  run(kernel, [handle(a.buf.numbers.room), handle(b.buf.numbers.room), handle(result.buf.numbers.room)], told, x, y)

const pieceLen = 512       # how many products are added in one go, when an answer is small and what goes is long

proc blockProduct(a, b: GpuArray; shape: seq[int]): GpuArray {.canFail.} =
  ## In blocks: both sides have as many axes as the answer, two at least.
  let n = shape.len
  let (high, wide, count) = (shape[n - 2], shape[n - 1], a.way.shape[n - 1])
  let (r, c) = ((if high == 1: 1 else: 4), (if wide == 1: 1 else: 4))
  let down = (high + r - 1) div r
  let across = (wide + c - 1) div c
  var stacks = 1
  for d in 0 ..< n - 2: stacks = stacks * shape[d]
  var w = 1                # a group is 64 blocks: eight by eight, or higher when the answer is narrow
  while w < 8 and w < across: w = w * 2
  let groupsAcross = (across + w - 1) div w
  let groups = groupsAcross * ((stacks * down + 64 div w - 1) div (64 div w))
  let x = min(groups, 65535)
  result = newArray(dtype(a), shape, @[])
  var told: seq[int32] = @[]
  for v in [high, wide, count, n - 2, a.way.offset, b.way.offset, a.way.strides[n - 1], b.way.strides[n - 2], a.way.strides[n - 2],
            b.way.strides[n - 1], down, stacks, x, groupsAcross, w]: told.add int32(v)
  while told.len < blockLen: told.add 0'i32
  for d in 0 ..< n - 2:
    told[16 + d] = int32(shape[d])
    if a.way.shape[d] > 1: told[24 + d] = int32(a.way.strides[d])
    if b.way.shape[d] > 1: told[32 + d] = int32(b.way.strides[d])
  compute(a.buf.numbers)
  compute(b.buf.numbers)
  let name = "block " & $number(dtype(a)) & " " & $r & " " & $c
  var kernel = findKernel(name)
  if kernel == 0'u64: kernel = compile(name, blockKernel(dtype(a), r, c))
  run(kernel, [handle(a.buf.numbers.room), handle(b.buf.numbers.room), handle(result.buf.numbers.room)], told, x, (groups + x - 1) div x)

proc inPieces(a: GpuArray; axis, pieces: int): GpuArray {.canFail.} =
  ## The first items along an axis as a stack of pieces, a view: the new axis is the first.
  var shape: seq[int] = @[]
  var axes = @[axis]
  for d in 0 ..< a.way.shape.len:
    if d == axis: shape.add pieces
    shape.add (if d == axis: pieceLen else: a.way.shape[d])
    axes.add (if d < axis: d else: d + 1)
  permute(reshape(slice(a, axis, 0, pieces * pieceLen, 1), shape, copyIfNeeded), axes)

proc matrixProduct*(a, b: GpuArray): GpuArray {.canFail.} =
  ## The matrix product, by workers that make a block of the answer each. The products of an item are added from the first to the last, except
  ## when the answer is small and they are many: then in pieces of 512, whose sums are added after (decision 0123).
  if dtype(a) != dtype(b):
    fail("matmul of " & name(dtype(a)) & " and " & name(dtype(b)) & " without promotion")
  let shape = matmulShape(a.way.shape, b.way.shape)
  let na = a.way.shape.len
  let nb = b.way.shape.len
  if dtype(a) == dtBool or max(shape.len, 2) >= maxAxes: return sent(matrixProduct(byProcessor(a), onCpu(b)))
  let count = a.way.shape[na - 1]
  if size(shape) == 0: return newArray(dtype(a), shape, @[])
  if count == 0:
    result = newArray(dtype(a), shape, @[])
    fill(result, dtype(a), shape, scalar(0))
    return
  if plainProducts: return plainProduct(a, b, shape)
  # both sides as stacks of tables, with as many axes as the answer has then
  let axes = max(max(na, nb), 2)
  var (left, right, whole) = (a.way.shape, b.way.shape, shape)
  if na == 1:
    left = @[1, count]
    whole = (if nb == 1: whole & @[1] else: whole[0 ..< whole.len - 1] & @[1, whole[whole.len - 1]])
  if nb == 1:
    right = @[count, 1]
    whole.add 1
  while left.len < axes: left = @[1] & left
  while right.len < axes: right = @[1] & right
  let x = reshape(a, left, copyIfNeeded)
  let y = reshape(b, right, copyIfNeeded)
  let pieces = count div pieceLen
  if pieces >= 2 and size(shape) <= 4096:
    result = reduce(rSum, blockProduct(inPieces(x, axes - 1, pieces), inPieces(y, axes - 2, pieces), @[pieces] & whole), @[0], false)
    let there = pieces * pieceLen
    if there < count:
      result = binary(bAdd, result, blockProduct(slice(x, axes - 1, there, count, 1), slice(y, axes - 2, there, count, 1), whole))
  else: result = blockProduct(x, y, whole)
  if shape.len != whole.len: result = reshape(result, shape, copyIfNeeded)
