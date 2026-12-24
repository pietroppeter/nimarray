## Would a typed array be a better buffer in the browser? Adds two rows of float64 held in a
## `seq[float]` (an ordinary JavaScript array) and in a `Float64Array`, into a row that exists
## and into a fresh one, as the backend does. JavaScript only: run by measure.sh on Node.
## Prints one line of JSON, nanoseconds per element.
import std/[monotimes, times]

type F64 {.importjs: "Float64Array".} = ref object
proc newF64(n: int): F64 {.importjs: "new Float64Array(#)".}
proc `[]`(a: F64; i: int): float {.importjs: "#[#]".}
proc `[]=`(a: F64; i: int; v: float) {.importjs: "#[#] = #".}

var sink = 0.0

proc addSeq(x, y: seq[float]; o: var seq[float]) =
  for k in 0 ..< o.len: o[k] = x[k] + y[k]

proc addTyped(x, y, o: F64; n: int) =
  for k in 0 ..< n: o[k] = x[k] + y[k]

template timeIt(elements: int; body: untyped): float =
  var best = 1.0e30
  let reps = max(1, 4_000_000 div elements)
  for round in 0 ..< 5:
    let start = getMonoTime()
    for r in 0 ..< reps:
      body
    let ns = float(inNanoseconds(getMonoTime() - start)) / float(reps * elements)
    if ns < best: best = ns
  best

proc r2(x: float): string =
  let cents = int(x * 100.0 + 0.5)
  result = $(cents div 100) & "." & (if cents mod 100 < 10: "0" else: "") & $(cents mod 100)

var parts: seq[string] = @[]
for n in [4, 100, 10_000, 1_000_000]:
  var x = newSeq[float](n)
  var y = newSeq[float](n)
  var o = newSeq[float](n)
  let tx = newF64(n)
  let ty = newF64(n)
  let to = newF64(n)
  for k in 0 ..< n:
    x[k] = float(k) * 0.5
    y[k] = 1.0
    tx[k] = float(k) * 0.5
    ty[k] = 1.0
  let seqInto = timeIt(n):
    addSeq(x, y, o)
  let typedInto = timeIt(n):
    addTyped(tx, ty, to, n)
  let seqFresh = timeIt(n):
    var o2 = newSeq[float](n)
    addSeq(x, y, o2)
    sink += o2[n - 1]
  let typedFresh = timeIt(n):
    let o3 = newF64(n)
    addTyped(tx, ty, o3, n)
    sink += o3[n - 1]
  parts.add "\"n" & $n & "\": {\"seq_into\": " & r2(seqInto) & ", \"typed_into\": " & r2(typedInto) &
    ", \"seq_fresh\": " & r2(seqFresh) & ", \"typed_fresh\": " & r2(typedFresh) & "}"
var line = "{"
for k in 0 ..< parts.len: line.add (if k > 0: ", " else: "") & parts[k]
echo line & "}"
if sink == 0.0: echo "nothing was computed"
