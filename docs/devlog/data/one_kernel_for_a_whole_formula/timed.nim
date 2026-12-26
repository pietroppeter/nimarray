## Formulas of `formulas/formulas.nim` on a GPU, in float32: one kernel for as much of a formula as fits, and a kernel for each
## operation (`gpuTogether(1)`), beside the CPU backend on one core.
## `sh tools/gpu.sh c -d:danger -r docs/devlog/data/one_kernel_for_a_whole_formula/timed.nim` (some minutes).
##
## A line `time | formula | items | cpu | each | joined | kernels each | kernels joined | same bits` has microseconds for
## the formula, its numbers on the GPU: eight answers are asked for, then there is one wait, and the time is divided by eight. Of
## ten million items it is one answer and one wait, because eight would fill the memory. It is the middle one of many turns. A line
## `first | formula | each | joined` has the milliseconds of the first time, when its kernels are compiled.
## With `-d:bitsOnly` it only compares the bits, on 100,000 items.
import narry
import ../../../../formulas/formulas
from narry/backends/gpu import gpuName, gpuWait, gpuCounts, gpuTogether, gpuPatience
import std/[monotimes, times, strformat, algorithm]

proc us(start: MonoTime): float = float((getMonoTime() - start).inNanoseconds) / 1000.0

type Job = object
  name: string
  run: proc (x, y: Array): Array       # x: from -4 to 4, y: from 0.01 to 0.99
  table: bool                          # as a table with 10 columns

let jobs = @[
  Job(name: "tanh-of-a-product", run: proc (x, y: Array): Array = tanh(x * y) + 0.01 * x),
  Job(name: "central-difference", run: proc (x, y: Array): Array = centralDifference(x, asarray(0.5, like = x))),
  Job(name: "sigmoid", run: proc (x, y: Array): Array = sigmoid(x)),
  Job(name: "two-branches-recorded", run: proc (x, y: Array): Array = twoBranchesRecorded(x)),
  Job(name: "clip-probabilities", run: proc (x, y: Array): Array = clipProbabilities(y, asarray(0.1, like = x))),
  Job(name: "mean-squared-error", run: proc (x, y: Array): Array = meanSquaredError(x, y)),
  Job(name: "log-loss", run: proc (x, y: Array): Array = logLoss(astype(x > 0.0, dtype(x)), y)),
  Job(name: "hinge-loss", run: proc (x, y: Array): Array = hingeLoss(y, x)),
  Job(name: "trapezoid", run: proc (x, y: Array): Array = trapezoid(x, y)),
  Job(name: "mean-of-finite-recorded", run: proc (x, y: Array): Array = meanOfFiniteRecorded(x)),
  Job(name: "logsumexp", run: proc (x, y: Array): Array = logsumexp(x)),
  Job(name: "softmax", table: true, run: proc (x, y: Array): Array = softmax(x)),
  Job(name: "standardize", table: true, run: proc (x, y: Array): Array = standardize(x)),
  Job(name: "normalize-rows", table: true, run: proc (x, y: Array): Array = normalizeRows(x)),
]

echo "gpu | ", gpuName()
gpuPatience(1_000_000)       # asks again and again: to be told takes 5 ms on a Mac

proc middle(turns: int; job: Job; x, y: Array; onGpu: bool): float =
  ## The middle time of some turns, which stop after 0.3 seconds.
  var all: seq[float] = @[]
  var spent = 0.0
  while all.len < turns and (spent < 300_000.0 or all.len < 3):
    let start = getMonoTime()
    var held: seq[Array] = @[]               # what nobody holds is never computed
    for k in 1 .. (if onGpu and size(x) < 10_000_000: 8 else: 1): held.add job.run(x, y)
    if onGpu: gpuWait()
    let t = us(start)
    all.add t / float(held.len)
    spent += t
  sort(all)
  result = all[all.len div 2]

proc kernels(job: Job; x, y: Array): int =
  let before = gpuCounts().kernels
  let z = job.run(x, y)
  gpuWait()
  result = gpuCounts().kernels - before

for job in jobs:
  for n in (when defined(bitsOnly): @[100_000] else: @[1000, 10_000, 100_000, 1_000_000, 10_000_000]):
    let shape = (if job.table: @[n div 10, 10] else: @[n])
    let x = astype(reshape((arange(float(n), bkCpu) * 7.0) % 1013.0 * (8.0 / 1013.0) - 4.0, shape), dtFloat32)
    let y = astype(reshape((arange(float(n), bkCpu) * 11.0) % 997.0 * (0.98 / 997.0) + 0.01, shape), dtFloat32)
    let (gx, gy) = (x.to(bkGpu), y.to(bkGpu))
    var first = [0.0, 0.0]
    var time = [0.0, 0.0]
    var count = [0, 0]
    var answers: seq[seq[float]] = @[]
    for way in 0 .. 1:
      gpuTogether([1, 16][way])
      let start = getMonoTime()
      let z = job.run(gx, gy)
      gpuWait()
      first[way] = us(start) / 1000.0
      answers.add values(z).f
      count[way] = kernels(job, gx, gy)
    when defined(bitsOnly):
      var other = 0
      for i in 0 ..< answers[0].len:
        if cast[uint64](answers[0][i]) != cast[uint64](answers[1][i]): other += 1
      echo &"bits | {job.name} | {other} | {answers[0].len}"
      continue
    # taking turns, so that a slower moment of the machine is in both
    var each: seq[float] = @[]
    var joined: seq[float] = @[]
    for round in 1 .. 3:
      gpuTogether(1)
      each.add middle(200, job, gx, gy, true)
      gpuTogether(16)
      joined.add middle(200, job, gx, gy, true)
    sort(each)
    sort(joined)
    time = [each[1], joined[1]]
    let cpu = middle(100, job, x, y, false)
    var same = true
    for i in 0 ..< answers[0].len:
      if cast[uint64](answers[0][i]) != cast[uint64](answers[1][i]): same = false
    if n == 1000: echo &"first | {job.name} | {first[0]:.2f} | {first[1]:.2f}"
    echo &"time | {job.name} | {n} | {cpu:.1f} | {time[0]:.1f} | {time[1]:.1f} | {count[0]} | {count[1]} | {same}"
echo "counts | ", gpuCounts()
