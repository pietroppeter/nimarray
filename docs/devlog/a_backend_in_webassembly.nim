## devlog: 26 Dec 2026 05:19 side.19 | A backend in WebAssembly | numpy-ts, NumPy's functions for JavaScript, wrapped as a nimarray backend: it passes every test nimarray has, makes a matrix product more than nine times faster in a browser, and showed us where a library that computes well still needs a referee.
## kind: side
import std/[os, strformat, strutils, tables, sequtils, sets, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_backend_in_webassembly"

# ---- the times
var
  times: Table[string, float]
  answers: Table[string, string]
  machine: Table[string, string]
for line in readFile(here / "measured.txt").splitLines:
  let parts = line.split(" | ")
  if line.startsWith("# "): machine[parts[0][2 .. ^1]] = parts[1 .. ^1].join(", ")
  elif parts.len == 6:
    let key = parts[0 .. 3].join("|")
    times[key] = parseFloat(parts[4])
    answers[key] = parts[5]

proc time(place, way, which: string; size: int): float = times[[place, way, which, $size].join("|")]
proc ns(place, way, which: string; size: int): string =
  let x = time(place, way, which, size)
  if x >= 10: $int(round(x)) elif x >= 1: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)
proc faster(place, which: string; size: int): string =
  ## How many times faster numpy-ts makes it than the backend of nimarray.
  let x = time(place, "cpu", which, size) / time(place, "numpyts", which, size)
  if x >= 9.5: $int(round(x)) else: formatFloat(x, ffDecimal, 1)

const cases = [("add", 10, "a + b"), ("add", 1000, "a + b"), ("add", 10000, "a + b"), ("add", 1000000, "a + b"),
               ("formula", 1000, "a * b + c"), ("formula", 1000000, "a * b + c"), ("exp", 1000, "exp(a)"),
               ("exp", 1000000, "exp(a)"), ("sum", 1000, "sum(a)"), ("sum", 1000000, "sum(a)"),
               ("sort", 100000, "sort(a)"), ("matmul", 10, "a ∙ b"), ("matmul", 100, "a ∙ b"), ("matmul", 300, "a ∙ b"),
               ("step", 100, "slope of a fit"), ("step", 10000, "slope of a fit")]
for (which, size, _) in cases:
  for place in ["node", "browser"]:
    doAssert answers[[place, "cpu", which, $size].join("|")] == answers[[place, "numpyts", which, $size].join("|")] or which == "matmul"

type TimeRow = object
  what: string
  size: string
  cpu, numpyts, alone: float

proc timings(place, title, subtitle: string) =
  var rows: seq[TimeRow]
  for (which, size, text) in cases:
    let label = (if which == "matmul": &"{size}×{size}" elif which == "step": insertSep($size, ',') & "×20"
                 elif size == 1000000: "1 million" else: insertSep($size, ','))
    rows.add TimeRow(what: text, size: label, cpu: time(place, "cpu", which, size),
                     numpyts: time(place, "numpyts", which, size), alone: time(place, "alone", which, size))
  let t = tabella(rows):
    tabHeader title, subtitle
    colsLabel:
      what: ""
      size: "Size"
      cpu: "nimarray"
      numpyts: "wrapped"
      alone: "alone"
    fmtNumber(["cpu", "numpyts", "alone"], decimals = 2)
    colsWidth {"what": "24%", "size": "22%", "cpu": "18%", "numpyts": "18%", "alone": "18%"}
    optCssTheme()
  nbTable t

# ---- how close numpy-ts is to NumPy: closeness.txt has a line for each mode, function and dtype
type
  Mark = enum mkNone, mkSame, mkNear, mkOther
  Cell = object
    cases, wrong: int
    farthest: string
const
  asItIs = "as it is"
  wasm = "WebAssembly at every size"
  dtypeNames = ["bool", "int8", "int16", "int32", "int64", "uint8", "uint16", "uint32", "uint64", "float32", "float64",
                "complex64", "complex128"]
var
  totals: Table[string, tuple[cases, wrong: int]]
  single: OrderedTable[string, Table[string, Cell]]      # a function of numpy-ts, a dtype: the cases that asked only it
for line in readFile(here / "closeness.txt").splitLines:
  let p = line.split('\t')
  if p.len < 7: continue
  let mode = p[0]
  if mode notin totals: totals[mode] = (0, 0)
  totals[mode].cases += parseInt(p[4])
  totals[mode].wrong += parseInt(p[5])
  if mode == wasm and ' ' notin p[3] and p[3] notin ["astype", "copy"]:
    var cell = single.mgetOrPut(p[3], initTable[string, Cell]()).getOrDefault(p[2])
    cell.cases += parseInt(p[4])
    cell.wrong += parseInt(p[5])
    if parseInt(p[5]) > 0 and cell.farthest != "far": cell.farthest = p[6]
    single[p[3]][p[2]] = cell

proc mark(c: Cell): Mark =
  if c.cases == 0: mkNone
  elif c.wrong == 0: mkSame
  elif c.farthest != "far" and c.farthest != "0" and parseInt(c.farthest) <= 100: mkNear
  else: mkOther

var counted: array[Mark, int]
for name, cells in single:
  for d in dtypeNames: inc counted[mark(cells.getOrDefault(d))]
let
  answeredCells = counted[mkSame] + counted[mkNear] + counted[mkOther]
  wholly = toSeq(single.values).countIt(toSeq(it.values).allIt(mark(it) == mkSame))

proc mosaic(): string =
  ## A tile for each function of numpy-ts and each dtype.
  const (tile, left, top) = (19, 96, 74)
  let height = top + single.len * tile + 8
  result = &"""<svg viewBox="0 0 {left + 13 * tile + 40} {height}" role="img" aria-label="Which functions of numpy-ts answer as NumPy, by dtype" font-size="11" fill="currentColor">"""
  for k, d in dtypeNames:
    let x = left + k * tile + 13
    result.add &"""<text transform="translate({x},{top - 6}) rotate(-60)">{d}</text>"""
  var row = 0
  for name, cells in single:
    let y = top + row * tile
    result.add &"""<text x="{left - 6}" y="{y + 13}" text-anchor="end">{name}</text>"""
    for k, d in dtypeNames:
      let paint = case mark(cells.getOrDefault(d))
        of mkNone: "fill=\"none\" stroke=\"var(--line)\""
        of mkSame: "fill=\"var(--success)\""
        of mkNear: "fill=\"var(--secondary)\""
        of mkOther: "fill=\"var(--warning)\""
      result.add &"""<rect x="{left + k * tile + 1}" y="{y + 1}" width="{tile - 3}" height="{tile - 3}" {paint}/>"""
    inc row
  result.add "</svg>"

# ---- the memory
var memory: Table[string, seq[string]]
for line in readFile(here / "memory.txt").splitLines:
  let p = line.split(" | ")
  if p.len == 6 and not line.startsWith("#"): memory[p[0] & " " & p[1]] = p

let
  backendLines = readFile(here / "numpyts.nim").countLines
  checked = readFile(here / "checked.txt")
  refereeLine = checked.splitLines[1]                       # conformance numpyts: 168 of 168 functions compared, ... of ... cases
  casesCompared = insertSep(refereeLine.split(", ")[1].split(" of ")[0], ',')
  testFiles = checked.splitLines[^2].splitWhitespace[1]
doAssert checked.count(", 0 errors") == 3 and checked.count("ok: ") == 2, checked
let nodeVersion = machine["node"]
let browserVersion = machine["browser"]

nbText: &"""
Pietro asked for this one: *as a side quest we could also try to wrap one as an alternative backend for JS*. The
research before it, [Array libraries in JavaScript](../array-libraries-in-javascript/), proposed
[numpy-ts](https://github.com/dupontcyborg/numpy-ts), by Nicolas Dupont: 476 of NumPy's functions for JavaScript, with the loops
written in Zig, compiled to WebAssembly, on numbers that live in WebAssembly's memory. Now a nimarray program built with
`nim js` can compute on it, and not a word of the program changes.

What came out:

- **It works, and it is exact.** The backend is one file of {backendLines} lines, outside the library. It gives NumPy's answer on
  all {casesCompared} cases of nimarray's referee, and all {testFiles} files of nimarray's tests pass on it.
- **A matrix product is {faster("browser", "matmul", 100)} times faster** in a browser than on nimarray's own backend. `exp` on a million numbers is
  {faster("browser", "exp", 1000000)} times faster, a sum of two such arrays {faster("browser", "add", 1000000)} times.
- **On small arrays it is slower**, up to {int(round(time("browser", "numpyts", "add", 10) / time("browser", "cpu", "add", 10)))} times on ten numbers. So arrays of fewer than 1,000 items never reach numpy-ts.
- **It is not exact by itself.** Sent everything, numpy-ts misses NumPy's answer in {totals[asItIs].wrong} of {insertSep($totals[asItIs].cases, ',')}
  cases. Most are corners (a NaN, a huge angle, the last digit of a sum), and two are plain wrong numbers on views.
- **Its memory comes back late**, and on large arrays it does not come back in time.
"""

nbText: """
## A program that does not know

This is what a user writes. The backend is chosen when the array is made, and everything after follows the array:

```nim
import nimarray

let X = asarray(rows, bkNumpyts)        # the only word that changes
let y = asarray(labels, bkNumpyts)
let p = reciprocal(exp(-(X ∙ w)) + 1.0)
echo X.T ∙ (p - y)
```

It is built with two flags, which say where the backend is and what it is called:

```sh
nim js --path:<the folder> -d:nimarrayBackends=numpyts program.nim
```

In Node the program finds the library with `require`. In a page, a small script loads it first and leaves it in
`globalThis.numpyts`. The library is one file of 2.9 MB.

## How it is made

A nimarray backend answers a few requests: make an array, combine two, fold an axis, read it in another shape (the page
[Backends](../../backends/) lists them). This one gives each to whoever answers it right.
"""

nbMermaid("""flowchart TD
  P[A program calls a function] --> N[nimarray asks the backend]
  N --> V{What is it?}
  V -->|a view| S[New shape and strides, no loop]
  V -->|fewer than 1,000 items| C[nimarray's own loops]
  V -->|numpy-ts is right here| W[numpy-ts, in WebAssembly]
  V -->|numpy-ts differs from NumPy| C
  C --> M[(The same memory)]
  W --> M
  S --> M""", "Who answers a request. Both kinds of loops read the same numbers, where they are.")

nbText: """
**The array.** numpy-ts keeps the numbers in a *typed array*: a window on a block of memory, here WebAssembly's.
(An array of fewer than 1,000 items stays in a typed array of JavaScript.) nimarray keeps beside it how to read them. Both libraries count strides in items, so nothing is translated:
"""
nbText: codeOf("numpyts.nim", "NumpytsArray")

nbText: """
**A view asks numpy-ts nothing.** A slice, a transpose, a column are new shapes and strides on the same memory. This is
nimarray's own arithmetic, and it is why views cost the same here as on any backend:
"""
nbText: codeOf("numpyts.nim", "slice")

nbText: """
**A call goes by name.** numpy-ts gets each array as a view of its own kind, with the axes in the order they lie in
memory, so a transposed array is a plain block for its loops too. The answer is checked before it is ours: it must have
the dtype the standard asks for, lie in one block, and share memory with nobody.
"""
nbText: codeOf("numpyts.nim", "binary")

nbText: """
**The surprise is how the rest goes to nimarray's loops.** The plan was to copy the numbers out of WebAssembly, compute, and copy
them back. But a `seq` of Nim is a plain `Array` in JavaScript, and a loop asks it for only two things: `x.length`
and `x[i]`. A typed array answers both the same way. So the backend hands nimarray's loops the typed array itself and calls it a
`seq`. That is one line, and the numbers stay where they are:
"""
nbText: codeOf("numpyts.nim", "lent", "bufferOf")
nbText: &"""
Bools are the exception: a byte there is 0 or 1, and in Nim it is `false` or `true`. The loops are as fast on borrowed memory: a sum of a
million numbers takes {ns("node", "cpu", "sum", 1000000)} ns an item on an `Array` and {ns("node", "numpyts", "sum", 1000000)} on
WebAssembly's memory, in Node. An answer that is an array is still copied in, once.
"""

nbText: """
## How close is numpy-ts to NumPy?

nimarray has a referee: thousands of calls with what NumPy answered, down to the last bit. It was written to check nimarray. It can
check any library that can stand behind an `Array`. So before choosing who answers what, every case was sent to numpy-ts.

There are two answers to measure, because numpy-ts has two sets of loops: arrays of fewer than about 32 items are computed in JavaScript, and larger ones in
WebAssembly. A setting of the library sends every size to WebAssembly.
"""
nbText: &"""
| | Cases | As NumPy | Not |
|---|---|---|---|
| numpy-ts as it is (small arrays in JavaScript) | {insertSep($totals[asItIs].cases, ',')} | {insertSep($(totals[asItIs].cases - totals[asItIs].wrong), ',')} | {totals[asItIs].wrong} |
| its WebAssembly loops at every size | {insertSep($totals[wasm].cases, ',')} | {insertSep($(totals[wasm].cases - totals[wasm].wrong), ',')} | {totals[wasm].wrong} |
"""
nbSvg(mosaic(), "A row for each function of numpy-ts, a column for each dtype, with its WebAssembly loops. **Green**: NumPy's answer on every case. " &
  "**Blue**: the last digits differ, by at most 100 units. **Gold**: at least one other answer, often on one corner only. " &
  &"Empty: never asked alone. {counted[mkSame]} of {answeredCells} tiles are green, and {wholly} of {single.len} rows are green all along.")
nbHowMade: """
Each case of the referee is a call and NumPy's answer. The program below makes the call through nimarray, with every request sent to
numpy-ts, notes which functions of numpy-ts were asked, and compares. A case that asked for one function alone is a vote on the
tile of that function and dtype. The cases are written by NumPy itself (`tools/reference.py`).

""" & codeOf("closeness.nim") & "\n\n" & codeOf("", "mark", "mosaic")

nbText: """
The gold tiles have few causes:

| What differs | Where | Example |
|---|---|---|
| **A NaN is lost** in a WebAssembly loop, which only compares numbers | `exp`, `tanh`, `cosh`, `sign`, `max`, `min`, `maximum`, `minimum` | `exp(nan)` gives infinity |
| **An angle too large** for the first step of the loop | `sin`, `cos`, `tan` | `sin(1e22)` gives 5e74 |
| **The sign of zero** | `negative`, `max`, `min`, `sort` | `-(0.0)` gives `0.0`, NumPy says `-0.0` |
| **A shift as wide as the number** | `left_shift`, `right_shift` | `1 << 32` on `int32` gives 1, NumPy says 0 |
| **Hard complex numbers** | most functions of them | the side of a cut, an overflow on the way |
| **The order of a sum** | `sum` of floats | the last digit |

Most programs never meet these. The point of a referee is to say which ones they are, so that nobody has to wonder.

One more hides in the *other* loops. On fewer than 32 items, `int32` numbers are multiplied as floats, and a product that needs more than 53
bits loses its last ones. The same call on a longer array is exact.

### Two wrong answers on views

These two are not corners. This is numpy-ts alone, with no nimarray near it:
"""
nbShown(readFile(here / "views.mjs").split("\n").filterIt(not it.startsWith("//")).join("\n").strip, readFile(here / "views.txt"))
nbText: """
`astype` reads the memory from its start, whatever the view says. The product of floats reads a table with gaps or an axis
backwards as if it were whole. On a copy both are right, so the backend copies first.

The referee caught the first. It missed the second, because none of its cases multiplies such a view. What caught it was
a test that knows no right answer at all: [an identity](../proofs-that-run/) which says that `m ∙ q` must not change when the columns
of `m` and the rows of `q` are both turned around.

### Who answers, then

numpy-ts answers where every case is green, and that covers what matters for speed. This is the whole choice:
"""
nbText: codeOf("numpyts.nim", "isTheirs", "stumblesOnNan", "isFinite")
nbText: """
The last two are a small trick. `exp` is right on everything but a NaN, so the backend asks for the sum of the array first: if the sum is a finite
number, there was no NaN in it. That costs a small part of the `exp`, and buys the fast loop.
"""

nbText: &"""
## What it costs and what it saves

Nanoseconds for each item, the fastest of eight rounds, in {browserVersion}. *nimarray* is the backend a program has by
default, *wrapped* the one of this post. *Alone* is numpy-ts called from JavaScript with no nimarray, giving back the memory of each answer at once.
"""
timings("browser", "In a browser", "Nanoseconds an item (an item of a product is one multiplication), less is better")
nbFold "The same in Node":
  timings("node", "In Node " & nodeVersion, "Nanoseconds an item, less is better")
nbText: &"""
Measured on {machine["machine"]}, one process or one page for each number.

- **The product is where WebAssembly pays**: {ns("browser", "cpu", "matmul", 100)} ns become {ns("browser", "numpyts", "matmul", 100)}. It has vector
  instructions, which JavaScript has not, and it does much work on each number it reads.
- **On an addition most of the gain is lost on the way.** Alone, numpy-ts takes {ns("browser", "alone", "add", 1000000)} ns. Wrapped, it takes
  {ns("browser", "numpyts", "add", 1000000)}. The loop is the same, and the difference is memory: alone, each answer is given back and the next one is written in
  its place. The section below measures that by itself.
- **`sum` is not faster at all**, by choice: numpy-ts adds in another order, and its last digit is not NumPy's. Being exact costs
  {ns("browser", "numpyts", "sum", 1000000)} ns instead of {ns("browser", "alone", "sum", 1000000)}.
- **The slope of a logistic regression**, a step of a real fit, gains little: {faster("browser", "step", 10000)} times on ten thousand rows. It is two products of a table and a
  vector with six short steps between them. nimarray's own loops for that product, made faster in
  [A table times a vector](../a-table-times-a-vector/), beat numpy-ts when the table lies on its side, so the backend uses them there.
- **A small call costs {formatFloat(time("browser", "numpyts", "add", 10) * 10 / 1000, ffDecimal, 1)} microseconds** instead of
  {formatFloat(time("browser", "cpu", "add", 10) * 10 / 1000, ffDecimal, 1)}, even though nimarray's loops do the work: the answer needs a typed array, numpy-ts's object around it, and a copy.

## Memory that comes back late

In the research I wrote that a library which frees by itself can be wrapped, because `nim js` tells nobody when an array is not
used any more. numpy-ts does free by itself: the browser tells it when one of its arrays has been collected. That is true,
and it is not enough.

WebAssembly's memory here is one block of 256 MB. The browser's collector sees only the small JavaScript object in front of each array,
never the 8 MB behind it. So it is in no hurry. Adding two arrays again and again, and dropping each answer:

| | 1,000 items | 1,000,000 items |
|---|---|---|
| in one long loop | full after {insertSep($(parseInt(memory["sync 1000"][3]) - 1), ',')} answers | full after {parseInt(memory["sync 1000000"][3]) - 1} |
| letting the browser breathe after each | never full | full after {parseInt(memory["breathe 1000000"][3]) - 1} |
| calling `dispose` on each answer | never full | never full |

When it is full, nothing breaks. numpy-ts says so once, and from then on puts its answers in ordinary JavaScript memory. The numbers are the same, and the additions
take {memory["sync 1000000"][5]} ns instead of {memory["dispose 1000000"][5]}. The times of the table above are what a program sees, so on the largest arrays they are times after that point.

Nobody can call `dispose` for a nimarray program, because nobody knows when it is done with an array. On C, Nim knows, and nimarray uses it to
[write an answer over an operand nobody needs](../an-array-nobody-can-name/). In a browser there is no such count.
"""

nbNote(checked.strip.splitLines.mapIt(if it.endsWith(":"): "- " & it else: "  `" & it & "`").join("\n"), nkDone, "What was checked")
nbText: """
Not checked: Firefox and Safari. The tests ran in Node, the times in Node and in Chromium. CI does not run this backend, because it would need a package from npm.
"""

nbText: """
## What this taught nimarray

- **The door for backends holds.** A library nobody wrote with nimarray in mind went behind it without a change in `src/`, views and writes through views
  included. This is the second real one after Arraymancer, and the first outside C.
- **The referee is worth something beyond nimarray.** It said in seconds where another library is NumPy and where it is not.
- **Identities find what cases miss.** The wrong product on views passed the whole referee, and
  an identity on random tables stopped it at once. A new backend runs the whole test suite, not the referee alone.
- **nimarray's loops run on any typed array as they are.** This is the most useful find for what comes next, the research on
  [our own CPU backend in WebAssembly](../../roadmap/): the numbers could live in WebAssembly's memory from the start, with today's loops for
  what is not compiled yet, and no copy between the two.
- **Whoever does that must solve memory first.** Speed was the easy part here. A backend in WebAssembly needs to know when an array is dropped, or it
  gets 27 arrays of a million numbers and then loses part of its advantage.
- **The product is the piece to want.** Of everything here it is the one gain a user would feel, and it is one function.
- One small thing was mended in `tools/referee.nim`: on JavaScript it stopped when two numbers were very far apart, which no backend had been until now.

numpy-ts deserves its good word too. It is one of the most complete arrays in JavaScript, it is young, and most of what is said here about its corners took a referee of
seventeen thousand cases to see. The version is 1.8.0; a later one may well answer differently, and the scripts below say so in five minutes.

## Sources

- [numpy-ts](https://github.com/dupontcyborg/numpy-ts) by Nicolas Dupont, MIT, version 1.8.0 from npm: `src/common/storage.ts` (the memory and its strides),
  `src/common/ndarray-core.ts` (`astype`), `src/common/ops/linalg.ts` (the product), `src/common/wasm/` (when a loop goes to WebAssembly).
- [`FinalizationRegistry`](https://github.com/mdn/content/blob/main/files/en-us/web/javascript/reference/global_objects/finalizationregistry/index.md) on MDN: how a program is told that an object was collected, and MDN's advice to avoid it where possible.
- NumPy's values: nimarray's referee, `reference/values/`, written by NumPy at the pin.
- In this devlog: [Array libraries in JavaScript](../array-libraries-in-javascript/), [Proofs that run](../proofs-that-run/), and the page [Backends](../../backends/).
"""

nbSave
