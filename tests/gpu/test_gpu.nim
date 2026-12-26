## The GPU backend (`src/narry/backends/gpu.nim`), beside the suite: when it waits, what it asks the processor for, and what
## becomes of its memory. Run it with `sh tools/gpu.sh r tests/gpu/test_gpu.nim`.
import narry, narry/compat/failing
from narry/backends/gpu import gpuCounts, gpuName, gpuTogether, gpuWait, gpuPatience, gpuPlainProducts
import std/[assertions, monotimes]
import narry/defaults
import ../../tools/referee
import ../../reference/formulas as values
import ../../examples/scikit_learn/logistic_regression
import ../../formulas/formulas
when defined(nimony): import std/syncio
include narry/compat/canfail

proc onlyReadingWaits() {.canFail.} =
  ## A thousand operations are some kernels, and the program waits once, at the end.
  var x = ones([100, 100], backend = bkGpu)
  let before = gpuCounts()
  for turn in 1 .. 250:
    x = x * 0.5 + 1.0
    x = maximum(x, x - 1.0)
  let asked = gpuCounts()
  assert asked.waits == before.waits
  assert asked.byProcessor == before.byProcessor
  assert asked.kernels - before.kernels in 60 .. 80         # sixteen operations in each
  assert toFloat(item(x, [3, 4])) == 2.0
  assert gpuCounts().waits == before.waits + 1
  # and a small array that was read stays here: no wait for the next number
  assert toFloat(item(x, [5, 6])) == 2.0
  assert gpuCounts().waits == before.waits + 1

proc memoryIsUsedAgain() {.canFail.} =
  ## The room of an array that nobody holds goes to the next one.
  var x = zeros([1000], backend = bkGpu)
  for turn in 1 .. 100: x = x + 1.0
  let before = gpuCounts()
  for turn in 1 .. 1000: x = x + 1.0
  assert gpuCounts().rooms == before.rooms
  assert toFloat(item(x, [999])) == 1100.0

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

proc oneKernel() {.canFail.} =
  ## A formula is one kernel, compiled once whatever its numbers and its shape are.
  let a = arange(1000.0, bkGpu) * 0.001
  discard item(a, [0])                                    # they are there
  let b = 1.0 - a
  gpuWait()
  let before = gpuCounts()
  let x = tanh(a * b) + 0.01 * a
  assert gpuCounts().kernels == before.kernels            # nobody has asked for a number
  let read = toFloat(item(x, [500]))
  assert abs(read - 0.2499187) < 1.0e-6
  let after = gpuCounts()
  assert after.kernels == before.kernels + 1
  assert after.compiled == before.compiled + 1
  let y = tanh(a[0 .. 9] * b[0 .. 9]) + 5.0 * a[0 .. 9]
  assert abs(toFloat(item(y, [0]))) < 1.0e-6
  assert gpuCounts().compiled == after.compiled
  # and with the sum at its end
  let now = gpuCounts()
  let s = sum((a - b) ^ 2)
  assert abs(toFloat(s) - 333.334) < 0.001
  assert gpuCounts().kernels == now.kernels + 2           # 1,000 numbers take two rounds of 128

proc nothingAgainAndAgain() {.canFail.} =
  ## What many formulas need is computed by the first on the way, then once for all the others.
  let a = arange(10.0, bkGpu)
  let shared = exp(a * -1.0)
  let before = gpuCounts()
  for k in 1 .. 5: assert toFloat(item(shared + float(k), [0])) == 1.0 + float(k)
  assert gpuCounts().kernels == before.kernels + 6        # five answers, and `shared` in the second round

proc oldNumbersStay() {.canFail.} =
  ## A formula that waits has the numbers of before a write, whichever array is written, and through a view too.
  let a = ones([4, 4], backend = bkGpu)
  let b = a * 2.0
  let doubled = b + a
  let total = sum(b * a)
  a[1] = 7.0
  b[_, 2] = 0.0
  assert toFloat(total) == 32.0
  assert toFloat(sum(doubled)) == 48.0
  assert toFloat(sum(a)) == 40.0 and toFloat(sum(b)) == 24.0
  # and what is written may be a formula of the array itself
  a[1] = a[1] * 2.0 - a[0]
  assert $a[1] == "[13.0, 13.0, 13.0, 13.0]"
  let c = zeros([3], backend = bkGpu)
  let kept = c + 1.0
  c[0] = 5.0
  assert $c == "[5.0, 0.0, 0.0]" and $kept == "[1.0, 1.0, 1.0]"

proc manyArrays() {.canFail.} =
  ## A formula of more arrays than a kernel may read, and one longer than a kernel may be.
  var parts: seq[Array] = @[]
  for k in 1 .. 20: parts.add full([5], float(k), backend = bkGpu) * asarray([1.0, 2.0, 3.0, 4.0, 5.0], bkGpu)
  var total = parts[0]
  for k in 1 ..< 20: total = total + parts[k] * parts[k - 1]
  assert $total == "[2661.0, 10642.0, 23943.0, 42564.0, 66505.0]"

proc sameBits(a, b: Values): bool =
  ## The same numbers to the last bit; one NaN is as good as another.
  result = a.f.len == b.f.len and a.i.len == b.i.len and a.u.len == b.u.len
  if result:
    for k in 0 ..< a.f.len:
      if cast[uint64](a.f[k]) != cast[uint64](b.f[k]) and (a.f[k] == a.f[k] or b.f[k] == b.f[k]): result = false
    for k in 0 ..< a.i.len:
      if a.i[k] != b.i[k]: result = false
    for k in 0 ..< a.u.len:
      if a.u[k] != b.u[k]: result = false

proc everyFormula() {.canFail.} =
  ## The formulas of `formulas/`, joined and with a kernel for each operation: the same bits.
  let file = parseReference(formulaCases)
  var compared = 0
  for c in file.cases:
    var ok = true
    var there = c.label != "one-hot"                      # it names float64
    for a in c.args: there = there and held(fitted(dtypeNamed(a.arr.dtype, ok), bkGpu), bkGpu)
    if c.label == "low-pass" or c.label == "roots-of-unity" or c.label == "fourier-by-definition": there = false
    if not there: continue
    var answers: seq[Values] = @[]
    for most in [1, 16]:
      gpuTogether(most)
      var arguments: seq[Array] = @[]
      for a in c.args:
        var v = emptyValues(dtypeNamed(a.arr.dtype, ok), a.arr.shape)
        v.f = a.arr.f
        v.i = a.arr.i
        v.u = a.arr.u
        settled(v, bkGpu)
        arguments.add asarray(v, bkGpu)
      var known = false
      answers.add values(compute(c.label, arguments, known))
    if not sameBits(answers[0], answers[1]): echo "ERROR other bits when joined: ", c.label
    assert sameBits(answers[0], answers[1])
    compared = compared + 1
  gpuTogether(16)
  assert compared >= 50

proc randomPrograms() {.canFail.} =
  ## Programs that nobody would write: thirty steps each, picked by a small generator of numbers, over arrays that are read whole, in part,
  ## turned and written over. The same bits, joined and not.
  for program in 1 .. 40:
    var answers: seq[seq[Values]] = @[]
    for most in [1, 2, 7, 16]:
      gpuTogether(most)
      var state = uint32(program * 7919)
      var pool: seq[Array] = @[]
      for k in 0 .. 3: pool.add reshape(remainder(arange(36.0, bkGpu) * (1.7 + float(k)), 5.0) - 2.0, [6, 6])
      for step in 1 .. 30:
        var picked: seq[int] = @[]
        for k in 0 .. 3:
          state = state * 1664525'u32 + 1013904223'u32
          picked.add int((state shr 8) mod 1000'u32)
        let a = pool[picked[0] mod pool.len]
        let b = pool[picked[1] mod pool.len]
        case picked[2] mod 14
        of 0: pool.add a + b
        of 1: pool.add a * b - 0.3
        of 2: pool.add tanh(a) * b
        of 3: pool.add where(a < b, a, 0.5 * b)
        of 4: pool.add a.T - b
        of 5: pool.add a - mean(b, axis = 0)
        of 6: pool.add a * sum(b, axis = 1, keepdims = true) / 40.0
        of 7: pool.add maximum(a[_ | -1], b)
        of 8: a[picked[3] mod 6] = b[1] * 0.5
        of 9: a[_, 1 .. 4] = b[_, 0 .. 3] + a[_, 2 .. 5]
        of 10: pool.add sqrt(abs(a * b) + 0.1) + max(b) * 0.01
        of 11: pool.add a * 0.5 + sum(sin(b) * a) * 0.001
        of 12: pool.add astype(a > b, dtFloat32) - b
        else: pool.add clip(a * b, -3.0, 3.0)
      var read: seq[Values] = @[]
      for k in 0 ..< pool.len: read.add values(pool[(k * 5 + program) mod pool.len])
      answers.add read
    for way in 1 .. 3:
      for k in 0 ..< answers[0].len:
        if not sameBits(answers[0][k], answers[way][k]): echo "ERROR other bits in program ", program, " way ", way, " array ", k
        assert sameBits(answers[0][k], answers[way][k])
  gpuTogether(16)

proc products() {.canFail.} =
  ## A product in blocks gives what the plain one gives, for sizes around a block and around a piece, for vectors and stacks, and for
  ## tables that lie in memory in other ways. The numbers are whole and small, so that no order of the additions can show.
  let sizes = [1, 1, 2, 3, 4, 5, 8, 9, 33]
  let longs = [1, 3, 4, 5, 7, 31, 1023, 1024, 1537]
  let r = randomState(5)
  let before = gpuCounts().compiled
  let pick = r.randint(0, 9, [120, 8])
  for turn in 0 ..< 120:
    template at(k: int): int = int(toFloat(item(pick, [turn, k])))
    let along = longs[at(0)]
    let dtype = [dtFloat32, dtInt32, dtUint32][at(1) mod 3]
    var a = @[sizes[at(2)], along]
    var b = @[along, sizes[at(3)]]
    case at(4)
    of 0: a = @[along]
    of 1: b = @[along]
    of 2: a = @[3] & a
    of 3: b = @[2, 1] & b
    of 4:
      a = @[2, 3] & a
      b = @[3] & b
    else: discard
    var sides: seq[Array] = @[]
    for side in 0 .. 1:
      let shape = (if side == 0: a else: b)
      var items = 1
      for n in shape: items = items * n
      let row = astype(arange(float(items * 2), bkCpu) * float(at(5 + side) + 1) % 13.0, dtype).to(bkGpu)
      case at(6 + side)
      of 0, 1, 2: sides.add reshape(row[0 ..< items], shape)
      of 3, 4: sides.add reshape(row[_|2], shape)
      of 5, 6: sides.add flip(reshape(row[0 ..< items], shape))
      else:
        if shape.len == 1: sides.add row[0 ..< items]
        else:
          var other = shape
          other[shape.len - 1] = shape[shape.len - 2]
          other[shape.len - 2] = shape[shape.len - 1]
          sides.add matrixTranspose(reshape(row[0 ..< items], other))
    gpuPlainProducts(true)
    let plain = values(matmul(sides[0], sides[1]))
    gpuPlainProducts(false)
    let blocks = values(matmul(sides[0], sides[1]))
    if not sameBits(plain, blocks): echo "ERROR another product in turn ", turn
    assert sameBits(plain, blocks)
  assert gpuCounts().compiled - before in 3 .. 30             # each kernel once: found again by its name
  # and a long one with fractions, beside the same in 64 bits: in pieces it is nearer than from the first to the last
  let x = r.randomSample([3, 100_000])
  let exact = matmul(x, matrixTranspose(x))
  let gx = astype(x, dtFloat32).to(bkGpu)
  assert toFloat(max(abs(matmul(gx, matrixTranspose(gx)).to(bkCpu) / exact - 1.0))) < 2e-6

proc aWaitWaits() {.canFail.} =
  ## After a wait the GPU has nothing left to do: a second one, which goes to sleep until it is told, is over at once.
  let x = ones([700, 700], backend = bkGpu)
  let y = matmul(x, x)
  gpuPatience(1_000_000_000)
  let start = getMonoTime()
  gpuWait()
  let first = getMonoTime()
  gpuPatience(0)
  gpuWait()
  let second = getMonoTime()
  gpuPatience(2_000_000)
  assert second.ticks - first.ticks < first.ticks - start.ticks
  assert toFloat(y[3, 4]) == 700.0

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

proc thereAndBack() {.canFail.} =
  ## Between the two memories nothing is shared, and an array keeps its axes however it lies in memory.
  for rows in [3, 30000]:                                   # the numbers of a small array are kept by the processor too
    let a = reshape(astype(arange(rows * 4), dtFloat32), [rows, 4])
    let there = to(a, bkGpu)
    a[1, 1] = 100.0
    assert toFloat(there[1, 1]) == 5.0
    let back = to(there, bkCpu)
    back[1, 1] = 200.0
    assert toFloat(there[1, 1]) == 5.0 and toFloat(to(there, bkCpu)[1, 1]) == 5.0
    let part = to(there.T[2, 1 .. 2], bkCpu)
    assert $part == "[6.0, 10.0]"
    part[0] = 0.0
    assert toFloat(there[1, 2]) == 6.0
    assert toBool(all(to(to(back.T, bkGpu), bkCpu) == back.T)) and toBool(all(to(there.T, bkCpu) == to(there, bkCpu).T))
  assert $to(to(asarray([true, false]), bkGpu), bkCpu) == "[true, false]" and size(to(zeros([0, 3], dtFloat32), bkGpu)) == 0
  assert fails(to(asarray([1.0]), bkGpu)) and fails(to(asarray([1]), bkGpu))

proc aFitWaitsOnceALook() {.canFail.} =
  ## The optimiser stays with the processor, so a look at the loss and its slopes is one wait, however many steps it remembers.
  let r = randomState(1)
  let X = astype(reshape(r.standardNormal(1200), [300, 4]), dtFloat32)
  let y = astype(sum(X, axis = 1) + astype(r.standardNormal(300), dtFloat32) > 0.0, dtInt32)
  let before = gpuCounts().waits
  let m = logisticRegression().fit(to(X, bkGpu), to(y, bkGpu))
  let waits = gpuCounts().waits - before
  assert m.converged and backend(m.coef) == bkGpu
  assert waits <= m.nIter + 12, $waits & " waits for " & $m.nIter & " steps"
  assert toFloat(max(abs(to(m.coef, bkCpu) - logisticRegression().fit(X, y).coef))) < 1.0e-4

proc all() {.canFail.} =
  onlyReadingWaits()
  memoryIsUsedAgain()
  viewsAskNothing()
  writesKeepTheirOrder()
  oneKernel()
  nothingAgainAndAgain()
  oldNumbersStay()
  manyArrays()
  everyFormula()
  randomPrograms()
  products()
  thereAndBack()
  aFitWaitsOnceALook()
  aWaitWaits()
  theProcessorAnswers()
  longSums()
  when failuresCanBeCaught: aRoomTooLarge()
  let c = gpuCounts()
  echo "GPU: ", gpuName(), ", ", c.kernels, " kernels (", c.compiled, " compiled) in ", c.lists, " lists, ", c.waits, " waits, ", c.rooms, " rooms"

when failuresCanBeCaught:
  try: all()
  except ArrayError as e:
    echo "the GPU test failed: ", e.msg
    quit(1)
else: all()
