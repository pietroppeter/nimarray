## What a GPU backend of narry would meet, asked of the GPU of this machine: how far its functions are from the right
## float32, what it does with a NaN and an infinity, and what joining five operations in one kernel saves.
## Prints lines `kind | name | numbers`: linux.txt and mac.txt are what it printed. trial.yml ran it on GitHub's Mac.
## `our_log` has the shape and two constants of FreeBSD's log, with a shorter series.
import std/[monotimes, times, strutils, math, strformat]
import ../a_gpu_for_narry/wgpu

let g = openGpu()
echo &"machine | {g.name} through {g.backend} | {hostOS}"

proc each(formula: string; arrays = 1; helpers = ""): string =
  ## A kernel that computes a formula of a[i], and of b[i], for every item.
  result = "@group(0) @binding(0) var<storage, read> a: array<f32>;\n"
  if arrays == 2: result.add "@group(0) @binding(1) var<storage, read> b: array<f32>;\n"
  result.add &"@group(0) @binding({arrays}) var<storage, read_write> c: array<f32>;\n" & """
@compute @workgroup_size(256)
fn main(@builtin(global_invocation_id) id: vec3u, @builtin(num_workgroups) n: vec3u) {
  let i = id.x + id.y * n.x * 256u;
  if (i < arrayLength(&c)) { c[i] = """ & formula & "; }\n}\n" & helpers

proc go(k: Kernel; arrays: openArray[Numbers]; items: int) =
  let groups = (items + 255) div 256
  if groups <= 65535: g.run(k, arrays, groups)
  else: g.run(k, arrays, 65535, (groups + 65534) div 65535)

proc asked(formula: string; x: seq[float32]; helpers = ""): seq[float32] =
  let a = g.upload(x)
  let c = g.room(x.len)
  go(g.kernel(each(formula, 1, helpers)), [a, c], x.len)
  result = g.download(c)
  a.free(); c.free()

# ---- How far from the right answer, in units in the last place of a float32

proc unit(y: float): float =
  ## The distance between two float32 around y.
  if y == 0: 1.4e-45 else: pow(2.0, max(-149.0, floor(log2(abs(y))) - 23))

proc howFar(name, formula: string; lo, hi: float; right: proc (x: float): float; helpers = "") =
  const n = 200_000
  var x = newSeq[float32](n)
  for i in 0 ..< n: x[i] = float32(lo + (hi - lo) * (i.float + 0.5) / n.float)
  let y = asked(formula, x, helpers)
  var worst, at, all = 0.0
  for i in 0 ..< n:
    let want = right(x[i].float)
    let away = abs(y[i].float - want) / unit(want)
    all += away
    if away > worst: (worst, at) = (away, x[i].float)
  echo &"far | {name} | {lo} | {hi} | {worst:.1f} | {all / n:.2f} | {at:.4f}"

howFar("sqrt", "sqrt(a[i])", 0.001, 100, proc (x: float): float = sqrt(x))
howFar("division", "1.7 / a[i]", 0.01, 100, proc (x: float): float = float32(1.7).float / x)
howFar("exp", "exp(a[i])", -20, 20, proc (x: float): float = exp(x))
howFar("log", "log(a[i])", 0.001, 100, proc (x: float): float = ln(x))
howFar("log near 1", "log(a[i])", 0.9, 1.1, proc (x: float): float = ln(x))
howFar("sin", "sin(a[i])", -3, 3, proc (x: float): float = sin(x))
howFar("sin of a large number", "sin(a[i])", 1000, 1100, proc (x: float): float = sin(x))
howFar("tanh", "tanh(a[i])", -5, 5, proc (x: float): float = tanh(x))
howFar("tanh near 0", "tanh(a[i])", 0.0001, 0.01, proc (x: float): float = tanh(x))
howFar("atan", "atan(a[i])", -10, 10, proc (x: float): float = arctan(x))
howFar("pow", "pow(a[i], 2.5)", 0.01, 10, proc (x: float): float = pow(x, 2.5))

# ---- Numbers that are not numbers

let odd = @[NaN.float32, Inf.float32, NegInf.float32, 0.0'f32, -0.0'f32, -1.0'f32, 100.0'f32, 1e-40'f32]
for (name, formula) in {"a": "a[i]", "a + 1": "a[i] + 1.0", "a == a": "select(0.0, 1.0, a[i] == a[i])", "1 / a": "1.0 / a[i]",
    "max(a, 1)": "max(a[i], 1.0)", "log(a)": "log(a[i])", "exp(a)": "exp(a[i])", "sqrt(a)": "sqrt(a[i])", "a * 0": "a[i] * 0.0", "tanh(a)": "tanh(a[i])",
    "bits say NaN": "select(0.0, 1.0, (bitcast<u32>(a[i]) & 0x7fffffffu) > 0x7f800000u)"}:
  var line: seq[string]
  for y in asked(formula, odd): line.add $y
  echo "odd | ", name, " | ", line.join(" ")

# ---- The same functions, written with care: only + - * /, exp of a small number, and the bits of a number

const careful = """
fn is_nan(x: f32) -> bool { return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u; }
fn our_log(x: f32) -> f32 {
  let bits = bitcast<u32>(x);
  if (is_nan(x) || bits >= 0x7f800000u || bits == 0u) { return log(x); }   // not a number, infinite, negative, zero
  // x is m times a power of two, with m between 0.7 and 1.4: the logarithm of m is a short series
  let k = i32((bits - 0x3f3504f3u) >> 23u) - select(0, 512, bits < 0x3f3504f3u);
  let m = bitcast<f32>(bits - (u32(k) << 23u));
  let f = m - 1.0;
  let s = f / (2.0 + f);
  let z = s * s;
  let r = z * (0.66666667 + z * (0.4 + z * (0.28571429 + z * 0.24)));
  let h = 0.5 * f * f;
  let e = f32(k);
  return e * 0.693145752 - ((h - (s * (h + r) + e * 1.42860677e-6)) - f);
}
fn our_tanh(x: f32) -> f32 {
  if (is_nan(x)) { return x; }
  let a = min(abs(x), 10.0);                       // beyond, the answer is 1
  if (a > 0.55) {
    let y = 1.0 - 2.0 / (exp(2.0 * a) + 1.0);
    return select(y, -y, x < 0.0);
  }
  let z = a * a;
  return x + x * z * (-0.33333333 + z * (0.13333333 + z * (-0.05396825 + z * (0.02186949 + z * (-0.00886324 + z * 0.0034)))));
}
"""

howFar("our log", "our_log(a[i])", 0.001, 100, proc (x: float): float = ln(x), careful)
howFar("our log near 1", "our_log(a[i])", 0.9, 1.1, proc (x: float): float = ln(x), careful)
howFar("our tanh", "our_tanh(a[i])", -5, 5, proc (x: float): float = tanh(x), careful)
howFar("our tanh near 0", "our_tanh(a[i])", 0.0001, 0.01, proc (x: float): float = tanh(x), careful)
for (name, f) in {"our log(a)": "our_log", "our tanh(a)": "our_tanh"}:
  var line: seq[string]
  for y in asked(f & "(a[i])", odd, careful): line.add $y
  echo "odd | ", name, " | ", line.join(" ")

# ---- Five operations: a kernel for each, or one for all

template best(times: int; body: untyped): float =
  block:
    var b = Inf
    for i in 0 ..< times:
      let t = getMonoTime()
      body
      b = min(b, (getMonoTime() - t).inNanoseconds.float / 1e6)
    b

# tanh(a * b) + 0.01 * a, squared
let steps = [each("a[i] * b[i]", 2), each("tanh(a[i])"), each("0.01 * a[i]"), each("a[i] + b[i]", 2), each("a[i] * a[i]")]
var kernels: seq[Kernel]
for s in steps: kernels.add g.kernel(s)
let joined = g.kernel(each("pow2(tanh(a[i] * b[i]) + 0.01 * a[i])", 2) & "\nfn pow2(x: f32) -> f32 { return x * x; }")
for n in [1000, 100_000, 1_000_000, 10_000_000]:
  if uint64(n * 4) > g.largest: continue
  var x = newSeq[float32](n)
  for i in 0 ..< n: x[i] = float32((i * 7919) mod 1000) / 1000 + 0.001
  let (a, b) = (g.upload(x), g.upload(x))
  let (p, q, r, s) = (g.room(n), g.room(n), g.room(n), g.room(n))
  proc five() =
    go(kernels[0], [a, b, p], n); go(kernels[1], [p, q], n); go(kernels[2], [a, r], n)
    go(kernels[3], [q, r, p], n); go(kernels[4], [p, s], n)
  five(); go(joined, [a, b, q], n); g.wait()
  let times = (if n > 1_000_000: 10 else: 40)
  let apart = best(times): (five(); g.wait())
  let together = best(times): (go(joined, [a, b, q], n); g.wait())
  let ours = best(max(3, times div 4)):
    var y = newSeqUninit[float32](n)
    for i in 0 ..< n:
      let z = tanh(x[i] * x[i]) + 0.01'f32 * x[i]
      y[i] = z * z
    if y[0] < 0: echo y[0]
  echo &"five | {n} | {apart:.3f} | {together:.3f} | {ours:.3f}"
  for m in [a, b, p, q, r, s]: m.free()

# ---- What the care costs

block:
  const n = 10_000_000
  if uint64(n * 4) <= g.largest:
    var x = newSeq[float32](n)
    for i in 0 ..< n: x[i] = float32((i * 7919) mod 1000) / 300 + 0.001
    let (a, c) = (g.upload(x), g.room(n))
    for (name, theirs, ours) in [("log", "log", "our_log"), ("tanh", "tanh", "our_tanh")]:
      let k = [g.kernel(each(theirs & "(a[i])")), g.kernel(each(ours & "(a[i])", 1, careful))]
      var t: array[2, float]
      for i in 0 .. 1:
        go(k[i], [a, c], n); g.wait()
        t[i] = best(20): (go(k[i], [a, c], n); g.wait())
      echo &"care | {name} | {t[0]:.2f} | {t[1]:.2f}"

# ---- What the wait costs: asking to be told, or asking again and again

block:
  let k = g.kernel(each("a[i] + 1.0"))
  let (a, c) = (g.upload(newSeq[float32](1000)), g.room(1000))
  go(k, [a, c], 1000); g.wait()
  let told = best(200): (go(k, [a, c], 1000); g.wait())
  let asking = best(200): (go(k, [a, c], 1000); (while not g.over(): discard))
  let handing = best(200): go(k, [a, c], 1000)
  g.wait()
  let reading = best(200): (go(k, [a, c], 1000); discard g.download(c))
  echo &"wait | {told:.3f} | {asking:.3f} | {handing:.3f} | {reading:.3f}"
