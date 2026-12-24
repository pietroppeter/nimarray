## Times the same sums on a sequence of sequences and on one block, for the post *Why arrays?*.
## Prints one line of JSON. Run by measure.sh on C and on JavaScript (Node); the numbers are
## kept in measured.json, so that the page does not time anything when it is built.
import std/[monotimes, times]

const
  n = 2000          ## rows, and columns: four million numbers
  rounds = 7

type
  Nested = seq[seq[float]]
  Flat = object
    rows, cols: int
    items: seq[float]

proc makeNested(): Nested =
  result = newSeq[seq[float]](n)
  for r in 0 ..< n:
    result[r] = newSeq[float](n)
    for c in 0 ..< n: result[r][c] = float((r * 31 + c * 17) mod 10)

proc makeFlat(): Flat =
  result = Flat(rows: n, cols: n, items: newSeq[float](n * n))
  for r in 0 ..< n:
    for c in 0 ..< n: result.items[r * n + c] = float((r * 31 + c * 17) mod 10)

proc byRows(t: Nested): float =
  for r in 0 ..< n:
    for c in 0 ..< n: result += t[r][c]

proc byColumns(t: Nested): float =
  for c in 0 ..< n:
    for r in 0 ..< n: result += t[r][c]

proc byRows(t: Flat): float =
  for r in 0 ..< t.rows:
    for c in 0 ..< t.cols: result += t.items[r * t.cols + c]

proc byColumns(t: Flat): float =
  for c in 0 ..< t.cols:
    for r in 0 ..< t.rows: result += t.items[r * t.cols + c]

proc oneLoop(t: Flat): float =
  for x in t.items: result += x

proc add(a, b: Nested): Nested =
  result = newSeq[seq[float]](n)
  for r in 0 ..< n:
    result[r] = newSeq[float](n)
    for c in 0 ..< n: result[r][c] = a[r][c] + b[r][c]

proc add(a, b: Flat): Flat =
  result = Flat(rows: a.rows, cols: a.cols, items: newSeq[float](a.items.len))
  for i in 0 ..< a.items.len: result.items[i] = a.items[i] + b.items[i]

var sink = 0.0

template best(body: untyped): float =
  ## The fastest of `rounds` runs, in milliseconds.
  var fastest = 1e18
  for round in 0 ..< rounds:
    let start = getMonoTime()
    body
    let ms = float((getMonoTime() - start).inNanoseconds) / 1e6
    if ms < fastest: fastest = ms
  fastest

let nested = makeNested()
let flat = makeFlat()
doAssert byRows(nested) == byRows(flat) and byColumns(nested) == byColumns(flat)

let target = when defined(js): "JavaScript on Node" else: "C"
var line = "{\"target\": \"" & target & "\", \"n\": " & $n
template put(name: string; ms: float) = line.add ", \"" & name & "\": " & $(float(int(ms * 100 + 0.5)) / 100)
put "nested_rows", best(sink += byRows(nested))
put "nested_columns", best(sink += byColumns(nested))
put "flat_rows", best(sink += byRows(flat))
put "flat_columns", best(sink += byColumns(flat))
put "flat_one_loop", best(sink += oneLoop(flat))
put "nested_add", best(sink += add(nested, nested)[n - 1][n - 1])
put "flat_add", best(sink += add(flat, flat).items[n * n - 1])
echo line & "}"
