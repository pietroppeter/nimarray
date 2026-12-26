## Judges the functions of the GPU of this machine, and the careful ones, through wgpu. Prints the lines that ask.nim explains.
import std/[monotimes, times, strformat, os, strutils]
import narry
import ../a_gpu_for_narry/wgpu
import ../../../../tools/judge32
import ask

let g = openGpu()
echo &"machine | {g.name} through {g.backend} | {hostOS}"
let only = (if paramCount() > 0: paramStr(1).split(',') else: @[])

proc go(k: Kernel; arrays: openArray[Numbers]; items: int) =
  let groups = (items + 63) div 64
  if groups <= 65535: g.run(k, arrays, groups)
  else: g.run(k, arrays, 65535, (groups + 65534) div 65535)

proc small(x: seq[float]): seq[float32] = (for v in x: result.add float32(v))

let x = numbers(4099'u32, 2000)
var a, b: seq[float]
couples(1_000_000, a, b)
let (gx, ga, gb) = (g.upload(small(x)), g.upload(small(a)), g.upload(small(b)))
let (cx, cp) = (g.room(x.len), g.room(a.len))
var refused: seq[string]
keepErrors = true
for f in asked:
  if only.len > 0 and f.name notin only: continue
  let want = (if f.two: right(f.binary, a, b) else: right(f.unary, x))
  for (which, formula) in {"its own": f.plain, "ours": f.written}:
    if formula == "": continue
    let k = g.kernel(kernelOf(formula, f.two))
    if f.two: go(k, [ga, gb, cp], a.len) else: go(k, [gx, cx], x.len)
    g.wait()
    if gpuErrors.len > 0:
      echo &"refused | {f.name} | {which} | ", gpuErrors[0].splitLines.join(" ")
      gpuErrors = @[]
      refused.add f.name
      continue
    echo line(f, which, judged(f, g.download(if f.two: cp else: cx), want, (if f.two: a else: x), b))

template best(times: int; body: untyped): float =
  block:
    var b = Inf
    for i in 0 ..< times:
      let t = getMonoTime()
      body
      b = min(b, (getMonoTime() - t).inNanoseconds.float / 1e6)
    b

# ten million items, from 0.001 to 3.3, or up to 1 where a function stops there
const n = 10_000_000
if uint64(n * 4) <= g.largest:
  var p, q = newSeq[float32](n)
  for i in 0 ..< n:
    p[i] = float32((i * 7919) mod 1000) / 300 + 0.001
    q[i] = float32((i * 7919) mod 1000) / 1000 + 0.0005
  let (gp, gq, c) = (g.upload(p), g.upload(q), g.room(n))
  for f in asked:
    if f.written == "" or (only.len > 0 and f.name notin only): continue
    if (f.name) in refused: continue
    let inside = f.name in ["asin", "acos", "atanh"]
    var t: array[2, float]
    for i, formula in [f.plain, f.written]:
      let k = g.kernel(kernelOf(formula, f.two))
      template once = (if f.two: go(k, [gp, gq, c], n) else: go(k, [(if inside: gq else: gp), c], n))
      once(); g.wait()
      t[i] = best(8): (once(); g.wait())
    echo &"time | {f.name} | {t[0]:.2f} | {t[1]:.2f}"

# ---- A sum: ten million numbers between 0 and 1, whose exact sum a float64 holds

proc sumKernel(run: int): string =
  ## Each group of 256 workers adds 256 * run numbers: each worker `run` of them one after the other, then the 256 sums two by two.
  &"const run = {run}u;\n" & """
@group(0) @binding(0) var<storage, read> xs: array<f32>;
@group(0) @binding(1) var<storage, read_write> zs: array<f32>;
var<workgroup> part: array<f32, 256>;
@compute @workgroup_size(256)
fn main(@builtin(local_invocation_index) me: u32, @builtin(workgroup_id) group: vec3u) {
  let first = (group.x * 256u + me) * run;
  var s = 0.0;
  for (var i = first; i < min(first + run, arrayLength(&xs)); i++) { s += xs[i]; }
  part[me] = s;
  workgroupBarrier();
  for (var half = 128u; half > 0u; half = half >> 1u) {
    if (me < half) { part[me] += part[me + half]; }
    workgroupBarrier();
  }
  if (me == 0u) { zs[group.x] = part[0]; }
}
"""

if uint64(n * 4) <= g.largest and (only.len == 0 or "sum" in only):
  var x = newSeq[float32](n)
  var exact = 0.0
  var s = 2463534242'u32
  for i in 0 ..< n:
    s = s xor (s shl 13); s = s xor (s shr 17); s = s xor (s shl 5)
    x[i] = float32((s shr 8).float / 16777216.0)
    exact += x[i].float
  var along = 0'f32
  for v in x: along += v
  echo &"sum | one after the other | {along} | {exact} | {abs(along.float - exact) / unit(exact):.1f} | 0"
  let gx = g.upload(x)
  for run in [1, 16, 64, 256]:
    let k = g.kernel(sumKernel(run))
    let k1 = g.kernel(sumKernel(1))
    let step = 256 * run
    var rooms = @[gx]
    var left = @[n]
    while left[^1] > 1:
      let d = (if left.len == 1: step else: 256)
      left.add (left[^1] + d - 1) div d
      rooms.add g.room(left[^1])
    proc once() =
      for i in 1 ..< rooms.len: g.run((if i == 1: k else: k1), [rooms[i - 1], rooms[i]], left[i])
    if left[1] > 65535: continue
    once(); g.wait()
    let t = best(10): (once(); g.wait())
    let got = g.download(rooms[^1])[0].float
    echo &"sum | {run} in a row, then two by two | {got} | {exact} | {abs(got - exact) / unit(exact):.1f} | {t:.2f}"
