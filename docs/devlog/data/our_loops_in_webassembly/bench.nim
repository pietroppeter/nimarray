## Times narry's own loops on JavaScript and in WebAssembly, in Node or in a browser: `CASE SIZE WAY`, where the way is `cpu` (the
## backend a page has today), `wasm` (the arrays live in WebAssembly, and each answer is given back at once), `copies` (they live in
## JavaScript, and go in and out for the call), `carried` (the same, with the tiny file of `heavy.nim`, which is inside this program), or `alone` (numpy-ts called without narry, and each answer given back at once).
## It prints `way | case | size | nanoseconds an item | a number that sums up the answer`. `measure.sh` runs it.
import std/[strutils, math, base64]
import narry, narry/ops, narry/compat/handing
import wasm

const heavyFile {.strdefine.} = ""       # -d:heavyFile=heavy.wasm
const heavyText = encode(staticRead(heavyFile))
let heavyCode {.exportc.}: cstring = heavyText
{.emit: """
let heavy = null, heavyFloats = null, heavyFrom = 0;
function heavyStart() {
  const start = performance.now(), bytes = Uint8Array.from(atob(heavyCode), c => c.charCodeAt(0));
  heavy = new WebAssembly.Instance(new WebAssembly.Module(bytes), {}).exports;
  heavyFrom = heavy.numbersAt();
  globalThis.heavyStarted = performance.now() - start;
}
function heavyRoom(numbers) {              // memory only grows, and is used again by the next call
  if (heavy === null) heavyStart();
  const need = heavyFrom + numbers * 8, have = heavy.memory.buffer.byteLength;
  if (need > have) heavy.memory.grow(Math.ceil((need - have) / 65536));
  if (heavyFloats === null || heavyFloats.buffer !== heavy.memory.buffer) heavyFloats = new Float64Array(heavy.memory.buffer);
}
function heavyIn(s, at) { const to = heavyFloats, n = s.length; for (let k = 0; k < n; k++) to[at + k] = s[k]; }
function heavyOut(at, n) {
  const from = heavyFloats, to = new Array(n);
  if (n > 0) to[0] = 0.5;
  for (let k = 0; k < n; k++) to[k] = from[at + k];
  return to;
}
function heavyProduct(a, b, rows, inner, cols) {
  heavyRoom(a.length + b.length + rows * cols);
  const x = heavyFrom >> 3, y = x + a.length, z = y + b.length;
  heavyIn(a, x); heavyIn(b, y);
  heavy.product(x << 3, y << 3, z << 3, rows, inner, cols);
  return heavyOut(z, rows * cols);
}
function heavySort(a) {
  heavyRoom(2 * a.length);
  const x = heavyFrom >> 3;
  heavyIn(a, x);
  return heavyOut(heavy.sorted(x << 3, (x + a.length) << 3, a.length) >> 3, a.length);
}
""".}
proc carriedProduct(a, b: seq[float]; rows, inner, cols: int): seq[float] {.importjs: "heavyProduct(@)".}
proc carriedSort(a: seq[float]): seq[float] {.importjs: "heavySort(@)".}

proc argument(i: int): cstring {.importjs: "(globalThis.benchArguments || process.argv.slice(2))[#]".}
proc now(): float {.importjs: "performance.now()".}      # milliseconds
{.emit: """
var numpyts = globalThis.numpyts || ((globalThis.benchArguments || process.argv).includes('alone') ? require('numpy-ts') : undefined);
globalThis.alone = {
  add: (np, a, b, c) => np.add(a, b),
  formula: (np, a, b, c) => { const t = np.multiply(a, b), r = np.add(t, c); t.dispose(); return r; },
  exp: (np, a) => np.exp(a), sum: (np, a) => np.sum(a), sort: (np, a) => np.sort(a), matmul: (np, a, b) => np.matmul(a, b),
  step: (np, X, w, y) => {
    const z = np.matmul(X, w), m = np.negative(z), e = np.exp(m), o = np.add(e, 1), p = np.reciprocal(o), r = np.subtract(p, y);
    const T = np.transpose(X), g = np.matmul(T, r);
    for (const t of [z, m, e, o, p, r, T]) t.dispose();
    return g; }
};
globalThis.theirArray = (numbers, shape) => numpyts.array(Float64Array.from(numbers)).reshape(shape);
""".}
type Their {.importc.} = ref object
proc theirs(numbers: seq[float]; shape: seq[int]): Their {.importjs: "theirArray(@)".}
proc run(name: cstring; a, b, c: Their): Their {.importjs: "((name, a, b, c) => alone[name](numpyts, a, b, c))(@)".}
proc dispose(t: Their) {.importjs: "((t) => { if (typeof t === 'object') t.dispose(); })(#)".}
proc total(t: Their): float {.importjs: "((t) => typeof t === 'object' ? Number(numpyts.sum(t)) : t)(#)".}

proc numbers(n, seed: int): seq[float] =
  ## 0.5 to 2, the same everywhere: the fraction of a multiple of the golden ratio.
  result = newSeq[float](n)
  for i in 0 ..< n:
    let x = float(i + 1) * 0.6180339887498949 + float(seed) * 0.31
    result[i] = 0.5 + 1.5 * (x - floor(x))

var kept = 0

template clock(items: int; body: untyped): float =
  ## The fastest of eight rounds, in nanoseconds an item; a round repeats the work for at least 20 ms.
  var fastest = 1e30
  for round in 0 ..< 8:
    var runs = 0
    let start = now()
    var elapsed = 0.0
    while elapsed < 20.0:
      for again in 0 ..< max(1, 10_000 div items): body
      runs += max(1, 10_000 div items)
      elapsed = now() - start
    fastest = min(fastest, elapsed * 1e6 / float(runs))
  fastest / float(items)

proc step(X, w, y: Array): Array {.raises: [ArrayError].} =
  ## The slope of a logistic regression: what an optimiser asks for at each step.
  let p = reciprocal(exp(-(X ∙ w)) + 1.0)
  X.T ∙ (p - y)

proc main() {.raises: [ArrayError, ValueError].} =
  let which = $argument(0)
  let size = parseInt($argument(1))
  let way = $argument(2)
  let columns = 20
  var shapes = @[@[size], @[size], @[size]]
  var items = size
  if which == "matmul":
    shapes = @[@[size, size], @[size, size], @[1]]
    items = size * size * size
  elif which == "step": shapes = @[@[size, columns], @[columns], @[size]]
  if which == "step": items = size * columns
  var data: seq[seq[float]] = @[]
  for k in 0 .. 2: data.add numbers(prod(shapes[k]), k + 1)
  var each, answer = 0.0
  if way == "alone":
    let a = theirs(data[0], shapes[0])
    let b = theirs(data[1], shapes[1])
    let c = theirs(data[2], shapes[2])
    each = clock(items):
      dispose(run(cstring(which), a, b, c))
    answer = total(run(cstring(which), a, b, c))
  elif way == "copies":
    # what narry's backend would do: lend the operands, ask, bring the answer back
    var got: seq[float] = @[]
    template once(answers: untyped) =
      let a {.inject.} = lend(data[0], shapes[0])
      let b {.inject.} = (if which in ["exp", "sum", "sort"]: a else: lend(data[1], shapes[1]))
      hand(got, answers)                 # `got = answers` would copy the numbers once more in JavaScript
      over(a)
      if which notin ["exp", "sum", "sort"]: over(b)
    template time(answers: untyped) =
      each = clock(items):
        once(answers)
        kept += got.len
      once(answers)
      answer = toFloat(sum(asarray(got)))
    case which
    of "add": time(binaryBrought(bAdd, a, b, size))
    of "exp": time(unaryBrought(uExp, a, size))
    of "sum": time(sumBrought(a))
    of "sort": time(sortBrought(a, size))
    of "matmul": time(productBrought(a, b, size * size))
    else: raise newException(ValueError, "not timed: " & which)
  elif way == "carried":
    var got: seq[float] = @[]
    template once() =
      if which == "sort": hand(got, carriedSort(data[0]))
      else: hand(got, carriedProduct(data[0], data[1], size, size, size))
    each = clock(items):
      once()
      kept += got.len
    once()
    answer = toFloat(sum(asarray(got)))
    let ours = (if which == "sort": sort(asarray(data[0])) else: reshape(asarray(data[0]), shapes[0]) ∙ reshape(asarray(data[1]), shapes[1]))
    if not toBool(all(reshape(asarray(got), shapes[0]) == ours)): echo "ERROR other bits than the CPU backend"
  else:
    let backend = (if way == "cpu": bkCpu else: bkWasm)
    let a = reshape(asarray(data[0], backend), shapes[0])
    let b = reshape(asarray(data[1], backend), shapes[1])
    let c = reshape(asarray(data[2], backend), shapes[2])
    template time(body: untyped) =
      each = clock(items):
        let c = body
        kept += ndim(c)
        if way == "wasm": giveBack(own(c, WasmArray))
      answer = toFloat(sum(body))
    case which
    of "add": time(a + b)
    of "formula": time(a * b + c)
    of "exp": time(exp(a))
    of "sum": time(sum(a))
    of "sort": time(sort(a))
    of "matmul": time(a ∙ b)
    of "step": time(step(a, b, c))
    else: raise newException(ValueError, "no such case: " & which)
  echo way, " | ", which, " | ", size, " | ", formatFloat(each, ffDecimal, 3), " | ", answer

try: main()
except CatchableError as e: echo "ERROR ", e.msg
