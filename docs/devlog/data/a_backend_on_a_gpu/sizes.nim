## From which size an operation is faster on a GPU: the same narry code on the CPU backend, which uses one core, and on the GPU
## backend, in float32. `sh tools/gpu.sh c -d:danger -r docs/devlog/data/a_backend_on_a_gpu/sizes.nim` (a minute or two).
##
## A line `size | operation | items | cpu | there | copied | many` has microseconds for one operation:
## `there`: its numbers are on the GPU, and the program waits for the answer to be made; `copied`: the numbers come from the processor
## and the answer goes back; `many`: 64 of them in a row, and one wait. Each is the best of several rounds.
import narry
from narry/backends/gpu import gpuName, gpuWait, gpuCounts, gpuPatience
import std/[monotimes, times, strformat]

proc us(start: MonoTime): float = float((getMonoTime() - start).inNanoseconds) / 1000.0

template best(rounds: int; per: float; code: untyped): float =
  ## The best time of some rounds, in microseconds, and a round before them that does not count. It stops after 0.4 seconds.
  var least = 1.0e300
  var spent = 0.0
  for r in 0 .. rounds:
    let start = getMonoTime()
    code
    let t = us(start)
    if r > 0:
      least = min(least, t / per)
      spent += t
    if spent > 400_000.0 or (r > 0 and t > 1.0e6): break
  least

type Job = object
  name: string
  sizes: seq[int]
  run: proc (x, y: Array): Array

proc square(n: int): seq[int] = @[n, n]

let lengths = @[100, 1000, 10_000, 100_000, 1_000_000, 10_000_000]
let jobs = @[
  Job(name: "x + y", sizes: lengths, run: proc (x, y: Array): Array = x + y),
  Job(name: "exp(x)", sizes: lengths, run: proc (x, y: Array): Array = exp(x)),
  Job(name: "sin(x)", sizes: lengths, run: proc (x, y: Array): Array = sin(x)),
  Job(name: "sum(x)", sizes: lengths, run: proc (x, y: Array): Array = sum(x)),
  Job(name: "sqrt(mean((x - y) ^ 2))", sizes: lengths, run: proc (x, y: Array): Array = sqrt(mean((x - y) ^ 2))),
  Job(name: "x ∙ y", sizes: @[10, 32, 100, 320, 1000], run: proc (x, y: Array): Array = x ∙ y),
]

echo "gpu | ", gpuName()

# What a wait costs, when there is one number to compute: asked again and again, and told
let one = ones([1], backend = bkGpu)
discard toFloat(one[0])
for (name, patience) in {"asks again and again": 1_000_000, "is told": 0}:
  gpuPatience(patience)
  var all: seq[float] = @[]
  for turn in 1 .. 200:
    let start = getMonoTime()
    discard toFloat((one * 2.0)[0])
    all.add us(start)
  let sorted = values(sort(asarray(all))).f
  echo &"wait | {name} | {sorted[0]:.1f} | {sorted[100]:.1f} | {sorted[189]:.1f}"
gpuPatience(2000)

for job in jobs:
  for n in job.sizes:
    let shape = (if job.name == "x ∙ y": square(n) else: @[n])
    let items = size(zeros(shape, backend = bkCpu))
    let x = astype(reshape(arange(float(items), bkCpu) % 97.0, shape), dtFloat32) * 0.03125
    let y = astype(reshape(arange(float(items), bkCpu) % 89.0, shape), dtFloat32) * 0.0625
    let (gx, gy) = (x.to(bkGpu), y.to(bkGpu))
    let cpu = best(200, 1.0): discard job.run(x, y)
    let there = best(200, 1.0):
      let z = job.run(gx, gy)
      gpuWait()
    let copied = best(100, 1.0):
      let z = job.run(x.to(bkGpu), y.to(bkGpu)).to(bkCpu)
    let turns = (if items >= 1_000_000: 16 else: 64)
    let many = best(20, float(turns)):
      for turn in 1 .. turns:
        let z = job.run(gx, gy)
      gpuWait()
    echo &"size | {job.name} | {n} | {cpu:.2f} | {there:.2f} | {copied:.2f} | {many:.2f}"
echo "counts | ", gpuCounts()
