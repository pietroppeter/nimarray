## Nim, a GPU and nimarray: the same numbers computed both ways, and the time of each.
import std/[monotimes, times, strformat, math, os, strutils]
import nimarray
import wgpu

let g = openGpu()
echo &"# {g.name} through {g.backend}, one array up to {g.largest div (1024*1024)} MiB"

template best(times: int, body: untyped): float =
  ## the shortest time of several runs, in milliseconds
  block:
    var b = Inf
    for i in 0 ..< times:
      let t = getMonoTime()
      body
      b = min(b, (getMonoTime() - t).inNanoseconds.float / 1e6)
    b

proc numbers(n: int): seq[float32] =
  result = newSeq[float32](n)
  for i in 0 ..< n: result[i] = float32((i * 7919) mod 1000) / 1000 + 0.001

proc farthest(a, b: seq[float32]): float =
  ## the largest difference of two answers, relative
  for i in 0 ..< a.len: result = max(result, abs(a[i] - b[i]) / max(1e-6, abs(b[i])))

proc each(formula: string): string = &"""
@group(0) @binding(0) var<storage, read> a: array<f32>;
@group(0) @binding(1) var<storage, read> b: array<f32>;
@group(0) @binding(2) var<storage, read_write> c: array<f32>;
@compute @workgroup_size(256)
fn main(@builtin(global_invocation_id) id: vec3u, @builtin(num_workgroups) n: vec3u) {{
  let i = id.x + id.y * n.x * 256u;
  if (i < arrayLength(&c)) {{ c[i] = {formula}; }}
}}"""

const product = """
@group(0) @binding(0) var<storage, read> a: array<f32>;
@group(0) @binding(1) var<storage, read> b: array<f32>;
@group(0) @binding(2) var<storage, read_write> c: array<f32>;
@compute @workgroup_size(8, 8)
fn main(@builtin(global_invocation_id) id: vec3u) {
  let n = u32(sqrt(f32(arrayLength(&c))) + 0.5);
  if (id.x >= n || id.y >= n) { return; }
  var s = 0.0;
  for (var k = 0u; k < n; k++) { s += a[id.y * n + k] * b[k * n + id.x]; }
  c[id.y * n + id.x] = s;
}"""

let quick = "--quick" in commandLineParams()
echo "operation,items,gpu_ms,gpu_with_copies_ms,nimarray_ms,farthest"
proc compare(name, wgsl: string, n, times: int, square: bool, ours: proc (a, b: Array): Array) =
  let items = if square: n * n else: n
  if uint64(items * 4) > g.largest: return
  let k = g.kernel(wgsl)
  let a = numbers(items)
  let b = numbers(items)
  let (x, y) = if square: ((n + 7) div 8, (n + 7) div 8)
               else:
                 let groups = (items + 255) div 256
                 if groups <= 65535: (groups, 1) else: (65535, (groups + 65534) div 65535)
  let ga = g.upload(a)
  let gb = g.upload(b)
  let gc = g.room(items)
  g.run(k, [ga, gb, gc], x, y); g.wait()
  let alone = best(times): (g.run(k, [ga, gb, gc], x, y); g.wait())
  var answer: seq[float32]
  let withCopies = best(times):
    let p = g.upload(a)
    let q = g.upload(b)
    g.run(k, [p, q, gc], x, y)
    answer = g.download(gc)
    p.free(); q.free()
  let shape = if square: @[n, n] else: @[n]
  var wide = newSeq[float](items)
  for i, v in a: wide[i] = float(v)
  let na = reshape(asarray(wide, dtFloat32), shape)
  let nb = astype(na, dtFloat32)
  var nc: Array
  let cpu = best(times): nc = ours(na, nb)
  let flat = reshape(nc, @[items])
  var want = newSeq[float32](items)
  let stepBy = max(1, items div 5000)
  var got, ref2: seq[float32]
  for i in countup(0, items - 1, stepBy):
    got.add answer[i]
    ref2.add float32(toFloat(item(flat, [i])))
  echo &"{name},{n},{alone:.4f},{withCopies:.4f},{cpu:.4f},{farthest(got, ref2):.2e}"
  ga.free(); gb.free(); gc.free()

# What waiting costs: a hundred additions, waiting after each one or only after the last.
block:
  let k = g.kernel(each("a[i] + b[i]"))
  let a = g.upload(numbers(1000))
  let b = g.upload(numbers(1000))
  let c = g.room(1000)
  g.run(k, [a, b, c], 4); g.wait()
  let each100 = best(20):
    for i in 1 .. 100: (g.run(k, [a, b, c], 4); g.wait())
  let last100 = best(20):
    for i in 1 .. 100: g.run(k, [a, b, c], 4)
    g.wait()
  echo &"# a hundred additions of 1000 numbers: {each100:.3f} ms waiting after each, {last100:.3f} ms waiting once"

let sizes = if quick: @[1000, 1_000_000] else: @[10, 1000, 10_000, 100_000, 1_000_000, 10_000_000]
for n in sizes:
  let times = if n >= 1_000_000: 10 else: 100
  compare("a + b", each("a[i] + b[i]"), n, times, false, proc (a, b: Array): Array = a + b)
  compare("exp(a) * sin(b)", each("exp(a[i]) * sin(b[i])"), n, times, false, proc (a, b: Array): Array = exp(a) * sin(b))
for n in (if quick: @[64, 256] else: @[64, 256, 512, 1024, 2048]):
  compare("a . b (square)", product, n, (if n >= 1024: 3 else: 10), true, proc (a, b: Array): Array = matmul(a, b))
