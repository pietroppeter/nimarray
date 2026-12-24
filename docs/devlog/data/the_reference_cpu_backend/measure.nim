## Times the CPU backend for the post *The reference CPU backend*. Prints one line of JSON.
## Run by measure.sh on C and on JavaScript (Node); the numbers are kept in measured.json, so
## that the page does not time anything when it is built. Every time is nanoseconds per
## element, the fastest of several rounds.
import std/[monotimes, times]
import nimarray
import nimarray/kernels

const rounds = 5
when defined(js):
  const budget = 4_000_000      # elements per round
else:
  const budget = 20_000_000

var sink = 0.0   # every loop adds to it, so that no compiler drops the work

template timeIt(elements: int; body: untyped): float =
  ## nanoseconds per element of `body`, which handles `elements` elements each time it runs
  var best = 1.0e30
  let reps = max(1, budget div max(elements, 1))
  for round in 0 ..< rounds:
    let start = getMonoTime()
    for r in 0 ..< reps:
      body
    let ns = float(inNanoseconds(getMonoTime() - start)) / float(reps * elements)
    if ns < best: best = ns
  best

proc ramp(n: int): seq[float] =
  result = newSeq[float](n)
  for k in 0 ..< n: result[k] = float(k mod 97) * 0.5 + 1.0

proc intRamp(n: int): seq[int] =
  result = newSeq[int](n)
  for k in 0 ..< n: result[k] = k mod 97

proc handAdd(x, y: seq[float]): seq[float] =
  ## The loop one would write by hand: nothing is chosen when it runs.
  result = newSeq[float](x.len)
  for k in 0 ..< x.len: result[k] = x[k] + y[k]

proc handFused(x, y, z: seq[float]): seq[float] =
  ## x * y + z in one loop, with no array in between.
  result = newSeq[float](x.len)
  for k in 0 ..< x.len: result[k] = x[k] * y[k] + z[k]

proc r2(x: float): string =
  ## two decimals, without std/strformat
  let cents = int(x * 100.0 + 0.5)
  result = $(cents div 100) & "." & (if cents mod 100 < 10: "0" else: "") & $(cents mod 100)

proc main() =
  var parts: seq[string] = @[]
  # 1. one addition of two float64 arrays, three ways, at four sizes
  for n in [4, 100, 10_000, 1_000_000]:
    let xs = ramp(n)
    let ys = ramp(n)
    let a = asarray(xs)
    let b = asarray(ys)
    let va = values(a)
    let vb = values(b)
    let hand = timeIt(n):
      sink += handAdd(xs, ys)[n - 1]
    let cpu = timeIt(n):
      sink += toFloat(item(a + b, [n - 1]))
    let wide = timeIt(n):
      sink += binaryValues(bAdd, va, vb).f[n - 1]
    parts.add "\"add_" & $n & "\": {\"hand\": " & r2(hand) & ", \"cpu\": " & r2(cpu) & ", \"toy\": " & r2(wide) & "}"

  # 2. other dtypes and functions, at 10000 elements: the CPU backend and the toy's way
  let n = 10_000
  let base = asarray(ramp(n))
  for d in [dtFloat32, dtInt8, dtInt64, dtUint8]:
    let a = (if d == dtFloat32: astype(base, d) else: asarray(intRamp(n), d))
    let va = values(a)
    let cpu = timeIt(n):
      sink += toFloat(item(a + a, [n - 1]))
    let wide = timeIt(n):
      discard binaryValues(bAdd, va, va)
    parts.add "\"add_" & name(d) & "\": {\"cpu\": " & r2(cpu) & ", \"toy\": " & r2(wide) & "}"
  block:
    let va = values(base)
    let cpu = timeIt(n):
      sink += toFloat(item(sqrt(base), [n - 1]))
    let wide = timeIt(n):
      discard unaryValues(uSqrt, va)
    parts.add "\"sqrt_float64\": {\"cpu\": " & r2(cpu) & ", \"toy\": " & r2(wide) & "}"

  # 3. views: the same 10000 numbers read in other ways
  block:
    let m = reshape(base, @[100, 100])
    let t = matrixTranspose(m)
    let whole = timeIt(n):
      sink += toFloat(item(m + m, [99, 99]))
    let transposed = timeIt(n):
      sink += toFloat(item(t + t, [99, 99]))
    let mixed = timeIt(n):
      sink += toFloat(item(m + t, [99, 99]))
    let backwards = timeIt(n):
      sink += toFloat(item(flip(m) + m, [99, 99]))
    let small = reshape(asarray(intRamp(n), dtInt8), @[100, 100])
    let row = slice(m, 0, 0, 1)
    let column = slice(m, 1, 0, 1)
    let broadcasting = timeIt(n):
      sink += toFloat(item(row + column, [99, 99]))
    let promoted = timeIt(n):
      sink += toFloat(item(small + m, [99, 99]))
    parts.add "\"views\": {\"one_block\": " & r2(whole) & ", \"transposed\": " & r2(transposed) &
      ", \"block_and_transposed\": " & r2(mixed) & ", \"backwards\": " & r2(backwards) &
      ", \"row_and_column\": " & r2(broadcasting) & ", \"int8_and_float64\": " & r2(promoted) & "}"

  # 4. reading the elements one by one: a scalar, and the toy's way (a Values per element)
  block:
    let v = values(base)
    let scalars = timeIt(n):
      for k in 0 ..< n: sink += toFloat(item(base, [k]))
    let withSeq = timeIt(n):
      for k in 0 ..< n: sink += toFloat(item(base, @[k]))
    let wide = timeIt(n):
      for k in 0 ..< n: sink += elementAt(v, flatIndex(v.shape, @[k])).f[0]
    parts.add "\"read\": {\"scalar\": " & r2(scalars) & ", \"scalar_seq_index\": " & r2(withSeq) &
      ", \"toy\": " & r2(wide) & "}"

  # 5. x * y + z: two loops and an array in between, or one loop written by hand
  for n in [100, 10_000, 1_000_000]:
    let xs = ramp(n)
    let a = asarray(xs)
    let two = timeIt(n):
      sink += toFloat(item(a * a + a, [n - 1]))
    let fused = timeIt(n):
      sink += handFused(xs, xs, xs)[n - 1]
    parts.add "\"fuse_" & $n & "\": {\"two_loops\": " & r2(two) & ", \"one_loop\": " & r2(fused) & "}"

  var line = "{\"target\": \"" & (when defined(js): "JavaScript on Node" else: "C") & "\""
  for p in parts: line.add ", " & p
  echo line & "}"
  if sink == 0.0: echo "nothing was computed"

main()
