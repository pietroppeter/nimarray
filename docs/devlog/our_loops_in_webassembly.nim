## devlog: 26 Dec 2026 14:20 research.24 | Our loops in WebAssembly | narry's own CPU backend, compiled to WebAssembly for a page: it gives NumPy's answers, up to ten times faster, and then runs out of memory. The part worth keeping is 1.5 KB.
## kind: research
import std/[os, strformat, strutils, tables, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "our_loops_in_webassembly"

# ---- the times
var
  times: Table[string, float]
  machine: Table[string, string]
  bytes: Table[string, (int, int)]
for line in readFile(here / "measured.txt").splitLines:
  let parts = line.split(" | ")
  if line.startsWith("# bytes"): bytes[parts[1]] = (parseInt(parts[2]), parseInt(parts[3].strip))
  elif line.startsWith("# "): machine[parts[0][2 .. ^1]] = parts[1 .. ^1].join(", ")
  elif parts.len == 6: times[parts[0 .. 3].join("|")] = parseFloat(parts[4])

proc time(place, way, which: string; size: int): float = times[[place, way, which, $size].join("|")]
proc short(x: float): string =
  if x >= 9.5: $int(round(x)) elif x >= 1: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)
proc ns(place, way, which: string; size: int): string = short(time(place, way, which, size))
proc faster(way, which: string; size: int): string = short(time("browser", "cpu", which, size) / time("browser", way, which, size))
proc download(name: string): string = short(bytes[name][1].float / 1000)

const cases = [("add", 10, "a + b"), ("add", 1000, "a + b"), ("add", 1000000, "a + b"), ("formula", 1000000, "a * b + c"),
               ("exp", 1000, "exp(a)"), ("exp", 1000000, "exp(a)"), ("sum", 1000000, "sum(a)"), ("sort", 1000, "sort(a)"),
               ("sort", 100000, "sort(a)"), ("matmul", 10, "a ∙ b"), ("matmul", 100, "a ∙ b"), ("matmul", 300, "a ∙ b"),
               ("step", 100, "slope of a fit"), ("step", 10000, "slope of a fit")]

type TimeRow = object
  what, cpu, plain, wasm, copies, alone: string

proc timings(place, title, subtitle: string) =
  var rows: seq[TimeRow]
  for (which, size, text) in cases:
    let label = (if which == "matmul": &"{text}, {size} × {size}" elif which == "step": &"slope of a fit, {insertSep($size, ',')} rows"
                 elif size == 1000000: text & ", a million" elif size == 100000: text & ", 0.1 million" else: text & ", " & insertSep($size, ','))
    rows.add TimeRow(what: label, cpu: ns(place, "cpu", which, size), plain: ns(place, "plain", which, size),
                     wasm: ns(place, "wasm", which, size), alone: ns(place, "alone", which, size),
                     copies: (if which in ["formula", "step"]: "" else: ns(place, "copies", which, size)))
  let t = tabella(rows):
    tabHeader title, subtitle
    colsLabel:
      what: ""
      cpu: "today"
      plain: "no vectors"
      wasm: "there"
      copies: "copied"
      alone: "numpy-ts"
    colsAlign(alRight, ["cpu", "plain", "wasm", "copies", "alone"])
    colsWidth {"what": "30%", "cpu": "13%", "plain": "15%", "wasm": "13%", "copies": "14%", "alone": "15%"}
    optCssTheme()
  nbTable t

proc bars(): string =
  ## For six calls, the time of each way as a part of today's.
  const shown = [("add", 1000000, "a + b, a million"), ("exp", 1000000, "exp(a), a million"), ("sort", 100000, "sort(a), 100,000"),
                 ("matmul", 100, "a ∙ b, 100 by 100"), ("matmul", 300, "a ∙ b, 300 by 300")]
  const (left, wide, tall) = (4, 250, 13)
  var y = 26
  var body = ""
  for (which, size, text) in shown:
    body.add &"""<text x="{left}" y="{y}" font-weight="600">{text}</text>"""
    y += 7
    let today = time("browser", "cpu", which, size)
    for (way, name, colour) in [("wasm", "lives there", "var(--secondary)"), ("copies", "copied", "var(--warning)"), ("carried", "copied, tiny file", "var(--success)")]:
      if way == "carried" and which notin ["sort", "matmul"]: continue
      let part = time("browser", way, which, size) / today
      let length = min(int(round(part * 125)), wide)
      let words = (if part <= 1: short(1 / part) & " times faster" else: short(part) & " times slower")
      body.add &"""<rect x="{left}" y="{y}" width="{length}" height="{tall}" fill="{colour}"/>"""
      body.add &"""<text x="{left + max(length, 125) + 6}" y="{y + 11}" font-size="11">{name}: {words}</text>"""
      y += tall + 3
    y += 21
  let bottom = y - 26
  &"""<svg viewBox="0 0 400 {bottom + 6}" role="img" aria-label="Time in WebAssembly as a part of today's time" font-size="12.5" fill="currentColor">
<line x1="{left + 125}" y1="22" x2="{left + 125}" y2="{bottom}" stroke="currentColor" stroke-dasharray="3 3"/><text x="{left + 125}" y="12" text-anchor="middle" font-size="11">today</text>{body}</svg>"""

# ---- the memory and the checks
var memory: Table[string, seq[string]]
for line in readFile(here / "memory.txt").splitLines:
  let p = line.split(" | ")
  if p.len == 6 and not line.startsWith("#"): memory[p[0 .. 2].join(" ")] = p
proc megabytes(key: string): string = insertSep(memory[key][4], ',') & " MB"
let
  checkedLines = readFile(here / "checked.txt").strip.splitLines
  lastTurn = memory["sync 1000000 1000"][5].split("turn ")[^1].strip(chars = {')', ' '})

nbText: &"""
A page runs narry as JavaScript, and JavaScript has no vector instructions: a processor's way of computing two or four numbers at once. **WebAssembly** has them. It is a second language of every browser, a
compact one that C and Nim can be compiled to. Pietro proposed to ask what it would give us, starting from the most obvious candidate: our own CPU backend, which already is a
[library with a C interface](../what-a-first-build-costs/).

What came out:

- **It compiles, and it is right.** The whole backend becomes a file of {short(bytes["vectors"][0].float / 1e6)} MB ({download("vectors")} KB to download). On NumPy's {insertSep("19311", ',')} cases it is right on all but one.
- **It is fast.** A matrix product of 300 by 300 is {faster("wasm", "matmul", 300)} times faster in a browser than what a page has today, a sort {faster("wasm", "sort", 100000)} times, `exp` {faster("wasm", "exp", 1000000)} times.
- **It runs out of memory.** When arrays live in WebAssembly, somebody has to give their memory back, and in a page nobody knows when. A loop that adds arrays of a million numbers stopped at turn {lastTurn}.
- **The part to keep is tiny.** Two loops alone, the product and the sort, are {insertSep($bytes["heavy"][0], ',')} *bytes*. The numbers are copied in and out for each call, so nothing is left to give back, and it is
  still {faster("carried", "matmul", 300)} and {faster("carried", "sort", 100000)} times faster.

So the proposal is **no new backend**. The CPU backend of a page would carry those two loops inside, and a program changes nothing.
"""

nbText: """
## Three places for the numbers

WebAssembly computes on a memory of its own: one long block of bytes. JavaScript can read and write that block, but WebAssembly cannot see JavaScript's arrays. So a number has to be *there* to be
computed on, and there are two ways to arrange that, plus today's:
"""
nbMermaid("""flowchart TD
  subgraph today [Today]
    A[numbers in JavaScript] --> B[loops in JavaScript]
  end
  subgraph there [The numbers live there]
    C[a handle in JavaScript] --> D[numbers and loops in WebAssembly]
  end
  subgraph copied [The numbers are copied]
    E[numbers in JavaScript] -->|in| F[loops in WebAssembly]
    F -->|out| E
  end""", "Where the numbers are, and where the loops are. A handle is one whole number that says which array of WebAssembly's is meant.")

nbText: """
The backend is written as [any program could write one](../../backends/), outside the library. For the second way its array is little more than a handle:
"""
nbText: codeOf("wasm.nim", "WasmArray", "matrixProduct")
nbText: """
## Does it give the right answers?

The backend passed through what every backend of narry passes: the *referee*, which has thousands of calls with NumPy's answer to the last bit, and narry's own tests.
"""
var told: seq[string]
for line in checkedLines:             # not the lines that count last digits within what is allowed
  if not line.startsWith("conformance wasm ") or "errors" in line: told.add line.replace("Error: Error: unhandled exception: ").replace(getCurrentDir() & "/")
nbShown("sh check.sh", told.join("\n"))
nbText: """
What differed is in the C library, not in narry. A program in WebAssembly brings its own `exp`, `pow` and the rest, here from a library called musl:

- **`acosh` of a number below -1** has no answer, and NumPy says so with a NaN. musl gives a number. That is a wrong answer that a program on Alpine Linux, which uses musl too, would have
  had from narry. It is mended in this step, for everybody.
- **A norm of huge numbers** comes out infinite where NumPy finds a number just below the largest there is. musl's `pow` is off by one in the last digit, and there the last digit is the difference.
- **The size of a complex number** has another last digit when it is computed for one number, by JavaScript, than for an array, by musl. A test asks for the same digits, and stops there.

The last two would stay if the backend did. They are small, and they say something useful: **a function from a C library changes with the place, and a product or a sort does not**.

## How fast is it?
"""
nbSvg(bars(), "The time of each call as a part of today's, in a browser. Shorter is better, and the dashed line is today. *Lives there*: the numbers are in WebAssembly from the start. " &
  "*Copied*: in and out for the call. *Tiny file*: the same, with only the two loops.")
timings("browser", "In a browser", "Nanoseconds an item (an item of a product is one multiplication), less is better")
nbFold "The same in Node":
  timings("node", "In Node " & machine["node"], "Nanoseconds an item, less is better")
nbText: &"""
Measured on {machine["machine"]}, in {machine["browser"]}, the fastest of eight rounds, one page for each number. *Today* is narry's backend compiled with `nim js`. *There* means that the numbers live in
WebAssembly, and each answer is given back by hand at once, which is the best case. *No vectors* is the same, compiled without vector instructions. *numpy-ts* is the library of [A backend in WebAssembly](../a-backend-in-webassembly/), called without narry.

- **The product gains most**, and vector instructions make it about twice as fast again: {ns("browser", "plain", "matmul", 300)} ns without them, {ns("browser", "wasm", "matmul", 300)} with. Nothing else gains much from them, and we did not look into why.
- **We are as fast as numpy-ts where it counts**: {ns("browser", "wasm", "matmul", 300)} beside {ns("browser", "alone", "matmul", 300)} for the product, and {ns("browser", "wasm", "sort", 100000)} beside {ns("browser", "alone", "sort", 100000)} for a long sort. No faster library has to be borrowed.
- **A call costs about {int(round(time("browser", "wasm", "add", 10) * 10))} nanoseconds** there, all included, for an answer of ten numbers. Today's loops take {int(round(time("browser", "cpu", "add", 10) * 10))}. So small arrays lose, though by less than one would fear.
- **A copy costs a few nanoseconds a number.** That ruins an addition ({faster("wasm", "add", 1000000)} times faster becomes {short(time("browser", "copies", "add", 1000000) / time("browser", "cpu", "add", 1000000))} times slower) and vanishes in a product, which uses every number hundreds of times.

## Who gives the memory back?

On C, Nim knows the moment an array is not used any more, and frees it. In a page Nim leaves that to the browser's *collector*, which looks from time to time for objects that nobody can reach. The collector sees our
handle, a few bytes. It does not see the eight million bytes behind it, so it is in no hurry.

JavaScript can ask to be told when an object is gone (`FinalizationRegistry`), and the backend does. But the message comes only when the program pauses and goes back to the browser. So we
added two arrays again and again, dropping each answer:
"""
type MemoryRow = object
  what, turns, back, held: string
var memoryRows: seq[MemoryRow]
for (key, what) in [("sync 1000 100000", "one long loop"), ("sync 1000000 1000", "one long loop"), ("breathe 1000 20000", "a pause after each"),
                    ("breathe 1000000 1000", "a pause after each"), ("now 1000000 1000", "given back by hand")]:
  let m = memory[key]
  memoryRows.add MemoryRow(what: what & ", " & (if m[1] == "1000000": "a million" else: "1,000") & " items", turns: (if m[5].strip == "": insertSep(m[2], ',') else: "stopped at " & lastTurn), back: (if m[0] == "now": "all" else: insertSep(m[3], ',')), held: megabytes(key))
let memoryTable = tabella(memoryRows):
  tabHeader "What stays in WebAssembly's memory", "Adding two arrays and dropping the answer, in Node"
  colsLabel:
    what: ""
    turns: "Turns"
    back: "Given back"
    held: "Memory taken"
  colsAlign(alRight, ["turns", "back", "held"])
  colsWidth {"what": "36%", "turns": "22%", "back": "19%", "held": "23%"}
  optCssTheme()
nbTable memoryTable
nbText: &"""
In one long loop **nothing** is given back, and at 4 GB, the most a memory of 32 bits can have, the program stops. A fit is such a loop. A page that draws after each step is safe, though it holds {megabytes("breathe 1000000 1000")} for what needs
{megabytes("now 1000000 1000")}. This is not a mistake of the experiment: numpy-ts tells the browser in the same way, and [ran full in the same way](../a-backend-in-webassembly/).

A program could give arrays back by hand, or open a block at whose end everything made inside is dropped. Both ask the user to think of memory, in a page and nowhere else. A program that runs on every backend without a change is
the point of narry, so we would not start there.

## So copy, and copy only what pays

If the numbers are only visitors, there is nothing to give back. The copy is worth it where a call does much work on each number, and those are few: the matrix product and the sort. (`exp` gains too,
{faster("copies", "exp", 1000000)} times, but its last digit would then depend on where it was computed.)

For two loops nobody needs the other {short(bytes["vectors"][0].float / 1e6)} MB. Here they are, alone, in Nim, knowing nothing of narry:
"""
nbText: codeOf("heavy.nim", "product", "sorted")
nbText: &"""
The product takes four steps at a time, and each number of the answer still takes its products from the first to the last, as narry's plain loops do. Floats are rounded at every step, so the order decides the last digit: the same order
gives **the same bits**, and the benchmark checks that they are.

Compiled, this is {insertSep($bytes["heavy"][0], ',')} bytes. That is so little that it needs no file beside the page: it travels inside the program as text, and the browser compiles it at the first call, on the spot. Chrome used to refuse that above
4 KB, and we are below.

| In a browser | Today | Whole library, copied | Two loops, copied | |
|---|---|---|---|---|
| `a ∙ b`, 10 by 10 | {ns("browser", "cpu", "matmul", 10)} ns | {ns("browser", "copies", "matmul", 10)} | {ns("browser", "carried", "matmul", 10)} | {faster("carried", "matmul", 10)} times faster |
| `a ∙ b`, 100 by 100 | {ns("browser", "cpu", "matmul", 100)} | {ns("browser", "copies", "matmul", 100)} | {ns("browser", "carried", "matmul", 100)} | {faster("carried", "matmul", 100)} times |
| `a ∙ b`, 300 by 300 | {ns("browser", "cpu", "matmul", 300)} | {ns("browser", "copies", "matmul", 300)} | {ns("browser", "carried", "matmul", 300)} | {faster("carried", "matmul", 300)} times |
| `sort(a)`, 1,000 | {ns("browser", "cpu", "sort", 1000)} | {ns("browser", "copies", "sort", 1000)} | {ns("browser", "carried", "sort", 1000)} | {faster("carried", "sort", 1000)} times |
| `sort(a)`, 100,000 | {ns("browser", "cpu", "sort", 100000)} | {ns("browser", "copies", "sort", 100000)} | {ns("browser", "carried", "sort", 100000)} | {faster("carried", "sort", 100000)} times |

The first column goes through narry and the last through a bare function, so on the smallest table part of the difference is narry's own work around a call.
"""

nbText: """
## The proposal
"""
nbNote("""
**No WebAssembly backend.** The CPU backend of a page carries the product and the sort in WebAssembly, for floats, and copies the numbers in and out. The plain loops stay for small arrays, for old browsers, and for pages whose
security rules forbid WebAssembly (a page with a `Content-Security-Policy` for its scripts must allow it by name). A program asks for nothing: it only gets faster. This is
[decision 0119](../../decisions/#0119-in-a-page-the-heavy-loops-come-along-in-webassembly), proposed.
""", nkQuestion, "For Pietro")
nbText: """
What this gives up is the rest of figure 2: long formulas and `exp` stay as fast as they are today. The slope of a fit, a table times a vector with an `exp` in the middle, reads each number once or twice, so a copy
costs as much as it saves. If a page ever needs that, a GPU is the better answer, and its backend will have to say who frees an array anyway.

## What was not checked

- **Firefox and Safari.** The vector instructions are in both (from versions 89 and 16.4), and the times there will differ.
- **How much a whole program gains.** `solve`, `eigh` and `svd` spend much of their time in products; the step that builds this measures them.
- The checks and the memory were run in Node, the times in Node and in Chromium. CI runs none of it, since it needs a C compiler for WebAssembly.

## What this changes for narry

- **`acosh` of a number below -1 is NaN** with every C library.
- **The library with a C interface compiles without threads**, and where an `int` has 32 bits: `src/narry/capi.nim` takes no lock where there is nobody to wait for.
- **A new step on the roadmap**, *The product and the sort of a page, in WebAssembly*, in phase 6, starts from `heavy.nim`.
- **For the GPU in a page**: whoever keeps numbers outside JavaScript meets this same collector. That step must decide who frees a buffer before it decides anything else.

## Sources

- MDN: [`FinalizationRegistry`](https://github.com/mdn/content/blob/main/files/en-us/web/javascript/reference/global_objects/finalizationregistry/index.md), and
  [`Content-Security-Policy`](https://github.com/mdn/content/blob/main/files/en-us/web/http/reference/headers/content-security-policy/index.md) with its `wasm-unsafe-eval`.
- [Which browser has which part of WebAssembly](https://github.com/WebAssembly/website/blob/main/features.json), the list behind webassembly.org.
- Chrome's limit on compiling at once: [4 KB, then 8 MB](https://chromium.googlesource.com/chromium/src/+/d1a1a8fdd9b28feaf5d3accc0578092444a1083e), and [the plan to remove it](https://groups.google.com/a/chromium.org/g/blink-dev/c/nJw2zwaiJ2s).
- [wasi-libc](https://github.com/WebAssembly/wasi-libc), the C library of the experiment, built on [musl](https://musl.libc.org/).
- [numpy-ts](https://github.com/dupontcyborg/numpy-ts) by Nicolas Dupont, version 1.8.0, the library compared with.
- In this devlog: [A backend in WebAssembly](../a-backend-in-webassembly/) and [Array libraries in JavaScript](../array-libraries-in-javascript/).
"""

nbSave
