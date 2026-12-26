## The GPU backend (`src/narry/backends/gpu.nim`), beside the suite: when it waits, what it asks the processor for, and what
## becomes of its memory. Run it with `sh tools/gpu.sh r tests/gpu/test_gpu.nim`.
import narry, narry/compat/failing
from narry/backends/gpu import gpuCounts, gpuName
import std/assertions
when defined(nimony): import std/syncio
include narry/compat/canfail

proc onlyReadingWaits() {.canFail.} =
  ## A thousand operations are lists handed over, and the program waits once, at the end.
  var x = ones([100, 100], backend = bkGpu)
  let before = gpuCounts()
  for turn in 1 .. 250:
    x = x * 0.5 + 1.0
    x = maximum(x, x - 1.0)
  let asked = gpuCounts()
  assert asked.waits == before.waits
  assert asked.byProcessor == before.byProcessor
  assert asked.kernels - before.kernels >= 1000
  assert toFloat(item(x, [3, 4])) == 2.0
  assert gpuCounts().waits == before.waits + 1
  # and a small array that was read stays here: no wait for the next number
  assert toFloat(item(x, [5, 6])) == 2.0
  assert gpuCounts().waits == before.waits + 1

proc memoryIsUsedAgain() {.canFail.} =
  ## The room of an array that nobody holds goes to the next one.
  var x = zeros([1000], backend = bkGpu)
  for turn in 1 .. 20: x = x + 1.0
  let before = gpuCounts()
  for turn in 1 .. 1000: x = x + 1.0
  assert gpuCounts().rooms == before.rooms
  assert toFloat(item(x, [999])) == 1020.0

proc viewsAskNothing() {.canFail.} =
  ## A slice or a transpose is another way to read the same room.
  let x = reshape(arange(24.0, bkGpu), [2, 3, 4])
  let before = gpuCounts()
  let part = x[_, 1 .. 2, 0 .. 3 | 2]
  let turned = x.mT
  assert gpuCounts().kernels == before.kernels
  assert $part == "[[[4.0, 6.0], [8.0, 10.0]], [[16.0, 18.0], [20.0, 22.0]]]"
  assert toFloat(item(turned, [1, 3, 2])) == 23.0

proc writesKeepTheirOrder() {.canFail.} =
  ## What was computed from an array has its numbers of before the write.
  let x = arange(6.0, bkGpu)
  let y = x * 10.0
  x[0 .. 2] = -1.0
  let z = x * 10.0
  assert $y == "[0.0, 10.0, 20.0, 30.0, 40.0, 50.0]"
  assert $z == "[-10.0, -10.0, -10.0, 30.0, 40.0, 50.0]"
  # a write from a view of the same room reads all of it before it writes
  x[1 .. 5] = x[0 .. 4]
  assert $x == "[-1.0, -1.0, -1.0, -1.0, 3.0, 4.0]"

proc theProcessorAnswers() {.canFail.} =
  ## What has no kernel is right all the same, and counted.
  let x = asarray([3.0, 1.0, 2.0], bkGpu)
  let before = gpuCounts()
  let s = sort(x)
  assert gpuCounts().byProcessor == before.byProcessor + 1
  assert s.backend == bkGpu and $s == "[1.0, 2.0, 3.0]"

proc longSums() {.canFail.} =
  ## Sums in rounds of 128: at each length around a round, along an axis that lies together and along one that does not.
  for n in [1, 7, 8, 127, 128, 129, 1000, 16384, 16385, 100_000]:
    let x = remainder(arange(float(n), bkGpu), 5.0)
    let right = float((n div 5) * 10 + [0, 0, 1, 3, 6][n mod 5])
    assert toFloat(sum(x)) == right
    let two = stack([x, x], axis = 1)
    assert toFloat(sum(two[_, 1])) == right
    assert toFloat(sum(two)) == 2.0 * right

proc aRoomTooLarge() {.canFail.} =
  ## More than a GPU has for one array is a failure, and the program goes on.
  var failed = false
  try: discard zeros([1 shl 30, 16], backend = bkGpu)
  except ArrayError: failed = true
  assert failed
  assert $ones([2], backend = bkGpu) == "[1.0, 1.0]"

proc all() {.canFail.} =
  onlyReadingWaits()
  memoryIsUsedAgain()
  viewsAskNothing()
  writesKeepTheirOrder()
  theProcessorAnswers()
  longSums()
  when failuresCanBeCaught: aRoomTooLarge()
  let c = gpuCounts()
  echo "GPU: ", gpuName(), ", ", c.kernels, " kernels in ", c.lists, " lists, ", c.waits, " waits, ", c.rooms, " rooms"

when failuresCanBeCaught:
  try: all()
  except ArrayError as e:
    echo "the GPU test failed: ", e.msg
    quit(1)
else: all()
