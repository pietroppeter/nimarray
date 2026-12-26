## Times narry's matrix product on the GPU, the plain way and in blocks, and on the processor, for the shapes of the post. Times in
## milliseconds, the middle one of many; `alike` counts the numbers with the same bits in both ways.
import narry, narry/compat/failing
from narry/backends/gpu import gpuPlainProducts, gpuPatience, gpuWait, gpuName
import std/[monotimes, algorithm, strformat]
gpuPatience(1_000_000_000)
echo "gpu | ", gpuName()
proc middle(a, b: Array; onGpu: bool): float =
  var all: seq[float]
  var spent = 0.0
  while all.len < 41 and (spent < 1500 or all.len < 3):
    let start = getMonoTime()
    let c = matmul(a, b)
    if onGpu: gpuWait()
    let t = float(getMonoTime().ticks - start.ticks) / 1e6
    all.add t; spent += t
    doAssert ndim(c) == 2
  sort all
  all[all.len div 2]
for (m, k, n) in [(64,64,64),(256,256,256),(512,512,512),(1024,1024,1024),(2048,2048,2048),(100_000,32,1),(100_000,32,8),(100_000,32,32),(32,100_000,1),(32,100_000,8),(32,100_000,32),(4096,256,256),(256,100_000,8)]:
  let r = randomState(1)
  let x = astype(r.randomSample([m, k]) * 2.0 - 1.0, dtFloat32)
  let y = astype(r.randomSample([k, n]) * 2.0 - 1.0, dtFloat32)
  let (gx, gy) = (x.to(bkGpu), y.to(bkGpu))
  gpuPlainProducts(true)
  let p = values(matmul(gx, gy)).f
  let plain = middle(gx, gy, true)
  gpuPlainProducts(false)
  let q = values(matmul(gx, gy)).f
  let blocks = middle(gx, gy, true)
  let cpu = (if m * k * n > 2_000_000_000: 0.0 else: middle(x, y, false))
  # and a table that lies the other way in memory: the transpose of a table, as in `x.T ∙ e`
  let other = matrixTranspose(reshape(copy(gx), [k, m]))
  let turned = middle(other, gy, true)
  var alike = 0
  var far = 0.0
  # how far each way is from the same product in float64, whose own roundings are far smaller; not for the largest, which takes minutes
  var (offPlain, offBlocks) = (0.0, 0.0)
  if cpu > 0.0:
    let exact = values(matmul(astype(x, dtFloat64), astype(y, dtFloat64))).f
    for i in 0 ..< p.len:
      offPlain = max(offPlain, abs(p[i] - exact[i])); offBlocks = max(offBlocks, abs(q[i] - exact[i]))
  for i in 0 ..< p.len:
    if cast[uint64](p[i]) == cast[uint64](q[i]): inc alike
    far = max(far, abs(p[i] - q[i]))
  echo &"time | {m} | {k} | {n} | {cpu:.3f} | {plain:.3f} | {blocks:.3f} | {turned:.3f} | {alike} | {p.len} | {far:.1e} | {offPlain:.1e} | {offBlocks:.1e}"
