## devlog: 24 Dec 2026 R build.6 | An open set of backends | A program can now bring a backend of its own when it is built, and reach it as directly as the library's: a macro writes the branches from a list. What it took on two compilers, and what a call costs before and after.
## kind: build
import std/[strutils, strformat, os, json, tables]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray

nbInit
nb.usePost()
nb.builtWith("src/nimarray/compat/backends.nim", "The macro declareBackends, under its two headers: one for Nim 2, one for Nimony.")
nb.builtWith("src/nimarray/compat/backendsbody.nim", "The body of the macro, whole: the list of the requests, and the text it writes for each.")
nb.builtWith("src/nimarray/dispatch.nim", "The module where the macro is called: what it writes lives here.")
nb.builtWith("src/nimarray/backend.nim", "Every request under its name, with its documentation: what a program sees.")
nb.builtWith("tests/outside", "The backend from outside, tally, and the module that lists it.")
nb.builtWith("tests/test_open.nim", "The test of the open set.")
nb.builtWith("tools/apidoc.nim", "The API as data: it learned where a name that a macro writes is documented.")
nb.builtWith("tools/conformance.nim", "Computes every case of the referee on every backend of the build.")

let here = docsDir / "devlog" / "data" / "an_open_set_of_backends"
let written = readFile(here / "written.txt")
let demo = readFile(here / "demo.txt").strip
let conformanceOut = readFile(here / "conformance.txt").strip
let ciOut = readFile(here / "ci.txt").strip
let measured = parseFile(here / "measured.json")

proc piece(text, start: string): string =
  ## The lines of `text` from the one that starts with `start` to the next declaration.
  var on = false
  for line in text.splitLines:
    if line.startsWith(start): on = true
    elif on and (line.startsWith("proc ") or line.startsWith("type")): break
    if on: result.add line & "\n"
  doAssert result.len > 0, "written.txt has no line that starts with " & start
  result = result.strip

proc fence(code: string; language = "nim"): string = "```" & language & "\n" & code.strip & "\n```"

# the timings: the fastest of the three runs of each build
var best: Table[string, float]
for run in measured["runs"]:
  for backend, numbers in run["ns"]:
    for what, ns in numbers:
      let key = [run["target"].getStr, backend, what, run["build"].getStr].join(" ")
      if key notin best or ns.getFloat < best[key]: best[key] = ns.getFloat

proc ns(target, backend, what, build: string): float = best[[target, backend, what, build].join(" ")]

var worst = 0.0     # how far, in percent, the library's own backends moved, at most
for target in ["c", "js", "nimony"]:
  for backend in ["cpu", "tape"]:
    for what in ["add4", "sum1000"]:
      for build in ["after", "open"]:
        let change = (ns(target, backend, what, build) / ns(target, backend, what, "before") - 1) * 100
        if change > worst: worst = change

# for scale: how far apart two runs of one build are, the build before the step
var spread = 0.0
block:
  var lo, hi: Table[string, float]
  for run in measured["runs"]:
    if run["build"].getStr != "before": continue
    for backend, numbers in run["ns"]:
      for what, ns in numbers:
        let key = [run["target"].getStr, backend, what].join(" ")
        if key notin lo or ns.getFloat < lo[key]: lo[key] = ns.getFloat
        if key notin hi or ns.getFloat > hi[key]: hi[key] = ns.getFloat
  for key, low in lo:
    spread = max(spread, (hi[key] / low - 1) * 100)
let runsEach = measured["runs"].len div 9
let worstPercent = int(worst + 0.5)
let spreadPercent = int(spread + 0.5)
doAssert worstPercent < spreadPercent, "a library's backend moved by more than the runs of one build differ: look at measured.json"

let writtenLines = written.strip.splitLines.len
var requestCount = 0
for line in readFile(docsDir.parentDir / "src" / "nimarray" / "compat" / "backendsbody.nim").splitLines:
  if line.startsWith("request(code, list,"): inc requestCount

var conformanceCases = ""
for line in conformanceOut.splitLines:
  if line.startsWith("conformance tally:"):
    let found = line.split(", ")[1]
    doAssert conformanceCases.len == 0 or conformanceCases == found, "the three targets do not agree: " & conformanceOut
    conformanceCases = found
doAssert conformanceOut.count("0 errors") == 3 and "ERROR" notin conformanceOut

nbText: &"""
## What changed

- **A program can add a backend when it is built.** `-d:nimarrayBackends=tally` puts a backend
  named `tally`, written outside the library, beside the library's own `cpu` and `tape`. It
  becomes `bkTally`, and every function of nimarray works on its arrays.
- **It is reached as directly as the library's own.** No table of functions, no indirect
  call: a macro writes, for each of the {requestCount} requests, a procedure with one branch per backend
  of the list. The library's own backends go through the same macro.
- **The proof is a backend that lives outside `src/`.** `tests/outside/tally.nim` passes the
  conformance test on Nim 2, on JavaScript and on Nimony: {conformanceCases}, the same
  bits as NumPy.
- **A call costs what it cost.** On the three targets, the fastest run of the library's own
  backends is within {worstPercent}% of what it was before the step, and two runs of the same
  build differ by up to {spreadPercent}%.
- **What a user types did not change.** Two names are new, for who writes a backend: `own`
  and an `asarray` that takes a backend's own array.

The choice is [decision 0037](../../decisions/), which Pietro accepted: the question and his
answer are [at the end](#for-pietro). How to add a backend is on a new page that is kept up to
date, [Backends](../../backends/).

## Why the set was closed

[Decision 0015](../../decisions/) made the backend of an array a value, read when the program
runs, and chose that an operation reaches its backend *directly*: in the one module that knows
the backends, each request is a `case` with a branch per backend.

```nim
proc unary*(op: UnaryOp; a: Array): Array =
  case a.bk
  of bkCpu: result = Array(bk: bkCpu, cpu: unaryOn(op, a.cpu))
  of bkTape: result = Array(bk: bkTape, tape: unaryOn(op, a.tape))
```

The other way is a table of functions that each backend fills, and a call through the table.
A table is open (anyone can fill a new row) and costs an indirect call per operation. Pietro
chose the direct way, "the interface should not add costs", and the record said what it
closed: a `case` lists its branches in the source, so a backend from another package had no
place to be.

The same day he asked whether the branches could be written by metaprogramming instead of by
hand. A prototype in the data folder of [One array, two backends](../one-array-two-backends/)
said yes on the three targets. This step does it in the library.
"""

nbMermaid """flowchart TD
  B["the build: -d:nimarrayBackends=tally"] --> L["the list: cpu, tape, tally"]
  L --> M["the macro declareBackends"]
  M --> E["the enum Backend: bkCpu, bkTape, bkTally"]
  M --> A["the type Array: one field per backend"]
  M --> R["one procedure per request, with a branch per backend"]
  R --> P["backend.nim: unary, reduce, slice... call them"]
""", "The list is known when the program is built. The macro turns it into what a programmer used to write by hand."

nbText: """
## A backend from outside

The backend the tests run with is `tally`. It computes with the library's CPU backend and
keeps, with each array, the tally of the requests that made it. It lives in `tests/outside/`,
which is not in the library: for nimarray it is a package like any other. Its start:

```nim
import nimarray/[dtypes, values, scalars, ops, shapes, concepts]
import nimarray/compat/failing
import nimarray/backends/cpu
include nimarray/compat/canfail

type TallyArray* = object
  ## An array of the CPU backend, and how many requests it took to make it.
  inner: CpuArray
  asked*: int

const tallyCapabilities* = {capElementwise, capIndexed, capViews, capShaped,
                            capReduced, capArranged, capMultiplied}

proc emptyTallyArray*(): TallyArray =
  result = TallyArray(inner: emptyCpuArray(), asked: 0)

proc after(inner: CpuArray; asked: int): TallyArray =
  ## The answer of a request: what the CPU backend computed, and one more on the tally.
  result = TallyArray(inner: inner, asked: asked + 1)

proc unary*(op: UnaryOp; a: TallyArray): TallyArray {.canFail.} = after(unary(op, a.inner), a.asked)
proc binary*(op: BinaryOp; a, b: TallyArray): TallyArray {.canFail.} =
  after(binary(op, a.inner, b.inner), a.asked + b.asked)
```

The rest is the same line for each request: the whole file is in the fold at the end of
this page. Three things in it are what nimarray looks for, and they all follow from the
name `tally`:

| nimarray looks for | which is |
| --- | --- |
| `TallyArray` | the backend's own array type |
| `emptyTallyArray()` | an array with no item, to load values into |
| `tallyCapabilities` | the concepts it says it satisfies, as a set |

**Why names and not a registration call?** A call (`register(TallyArray)`) runs when the
program runs, or at best when the user's module is compiled, and nimarray is compiled
*before* the modules that import it: by then `Array` has its fields. A name is something the
macro can write into the text of the library without knowing anything else.

**Why a set of capabilities, when the compiler could check the concepts by itself?** Because
neither compiler says which requirement is missing when a type does not satisfy a concept. If
the library asked "is `TallyArray` indexed?", a backend with one misspelled procedure would
quietly become a backend without indexing. With the set, the backend says what it means to
be, and one that says `capIndexed` and lacks a request does not compile.

The program then has a module that lists its backends, named `nimarray_backends`:

```nim
import tally
export tally
```

and is built with the switch. This is a program that uses it, and what it prints on the
three targets:
"""

nbText: fence(readFile(here / "demo.nim"))
nbText: fence(demo, "text")

nbNote("""
`mean(t * 2)` took 3 requests: a multiplication, a sum and a division. The function `mean`
is written once in the library with two requests, and the backend never hears the word
*mean*. The tally counts an array used twice, twice. It is a toy, and already a small tool:
it says what a function of the standard costs a backend, in requests.
""", nkNim, "What the tally says")

nbText: &"""
## What the macro writes

The macro builds Nim as text and hands it to the compiler. For the list `cpu, tape, tally` it
writes {writtenLines} lines. These are the first of them, the two types:
"""

nbText: fence(piece(written, "type"))

nbText: """
Then one procedure per request. This is the one for `unary`, an elementwise operation:
"""

nbText: fence(piece(written, "proc unaryAt"))

nbText: """
It is the `case` of decision 0015, with a third branch. The `when` is where the set of
capabilities is read: it is decided when the library is compiled, so a branch holds either the
call or the failure, never a test. `item`, one element read in place, shows the other side:
the tape is not indexed, and its branch fails by name.
"""

nbText: fence(piece(written, "proc itemAt"))

nbText: """
`unaryOn` and `itemOn` are the procedures that were already there, each generic over a
concept. They are why a backend that says `capIndexed` and has no `item` does not compile:

```nim
proc unaryOn[B: Elementwise](op: UnaryOp; a: B): B {.canFail.} = unary(op, a)
proc itemOn[B: Indexed](a: B; index: openArray[int]): Scalar {.canFail.} = item(a, index)
```

And the procedure a program calls is now one line, with its documentation above it:

```nim
proc unary*(op: UnaryOp; a: Array): Array {.canFail.} =
  ## `op` on every element, on the array's backend.
  result = unaryAt(op, a)
```

**Why two layers, `unary` and `unaryAt`?** The Reference is made from the source: every
exported name has a doc comment and an example that is run. A procedure that a macro writes
has no place in the source to carry them. So the macro writes the part that depends on the
list, and the part a reader looks for stays written by hand.

## How the macro is written

The whole macro is a list of requests. Each line gives the procedure's header, what chooses
the branch, the capability, the branch of a backend that has it, and the branch of one that
does not. `$f` is the backend's name, `$T` its type, `$K` its place in the enum:

```nim
request(code, list, "unaryAt(op: UnaryOp; a: Array): Array {.canFail.}", "a.bk", "capElementwise",
  "result = Array(bk: $K, $f: unaryOn(op, a.$f))",
  "result = a\nlacks($K, \"elementwise operations\")")
request(code, list, "itemAt(a: Array; index: openArray[int]): Scalar {.canFail.}", "a.bk", "capIndexed",
  "result = itemOn(a.$f, index)",
  "result = scalar(false)\nlacks($K, \"indexing: read its values first\")")
```

and `request` writes the `case`:

```nim
proc request(code: var string; list, header, chosenBy, capability, yes, no: string) =
  ## One procedure with a branch per backend. A backend that says it has the capability gets
  ## the branch `yes`, which calls it; one that does not gets `no`, which fails by name.
  ...
  code.add "proc " & starred & " =\n  case " & chosenBy & "\n"
  var i = 0
  while i < count(list):
    let name = nth(list, i)
    code.add filled("of $K:", name, 2)
    if capability.len == 0:
      code.add filled(yes, name, 4)
    else:
      code.add filled("when " & capability & " in $fCapabilities:", name, 4)
      code.add filled(yes, name, 6)
      code.add "    else:\n"
      code.add filled(no, name, 6)
    i = i + 1
```

**Why text, and loops with a counter, in 2026?** Because of Nimony, which is the next section.
A new request is now three small things: its `...On` procedure, one `request(...)` line, and
its documented procedure in `backend.nim`.

## What the two compilers needed

On Nim 2 a macro runs inside the compiler. On Nimony at the pin a macro is compiled into a
program of its own, which the compiler runs. Four things follow, and each shaped the code.

| Nimony at the pin | What the library does |
| --- | --- |
| A macro's body sees no procedure of its module, and takes no seq. | The body is strings and integers only, with its helpers declared inside it. One file, `backendsbody.nim`, included under two headers. |
| A macro receives the name of a constant, not its value. | On Nimony the macro declares the switch itself; on Nim 2 it reads the constant. That is the only difference between the two headers. |
| An `import` that a macro writes is not found. | The program's module has a fixed name, `nimarray_backends`, and the library imports it under `when defined(nimarrayBackends)`. |
| **New, found in this step:** a type that a macro declares is unknown to the lines after the call in the same module. A module that imports it sees it. | The macro is called in a module of its own, `dispatch.nim`, and `backend.nim` imports it. |

The last one cost the first design. `backend.nim` called the macro and went on with the
documented procedures: Nim 2 and JavaScript passed, and Nimony answered `undeclared
identifier: Backend` for every line below the call. The procedures the macro had written
were found; the types were not. With the macro's output in its own module, the three agree.
The finding is a new row on the page [Nim 2 and Nimony](../../two-compilers/).

One trap of the step before this one does not apply. Nimony runs a macro through one file
per macro name, so two modules that call the same macro at once can read each other's answer.
`declareBackends` is called once, by the library, from one module: nothing to mix with. It
is the reason the rules still say *do not write a macro the library's users call*.

## A name that a macro writes, in the Reference

`Backend` and `Array` used to be declared in `backend.nim`, with their doc comments. Now a
macro writes them, and the tool that makes the Reference found two names with no
documentation and thirty-odd procedures (`unaryAt`...) that no reader should meet.

The tool learned one rule. A module whose doc comment starts with `Internal:` is left out,
and a name of it that a program may use is exported again by name, with its doc comment
under that line:

```nim
export dispatch.Backend
## The backends there are: `bkCpu`, the reference implementation, which computes; `bkTape`,
## which records and computes when the numbers are read; then one name for each backend the
## program was built with. `-d:nimarrayBackends=tally` adds `bkTally` (decision 0037). The
## set is closed once the program is compiled.
```

So the [Reference](../../api/) still shows `Backend` and `Array` under `nimarray/backend`,
where they were, and `own` beside them, with an example that is run like the others.

"""

nbText: &"""
## What a call costs, before and after

The roadmap asked that "the time per call of the library's own backends has not changed".
The program `bench.nim` adds two arrays of 4 float64, where the call itself is most of the
time, and sums an array of 1000, where the loop is. It was built against the library before
the step, after it, and after it with `tally` added, on the three targets; each build ran
{runsEach} times, taking turns. The table has the fastest run of each, in nanoseconds per call.
"""

block:
  type Row = object
    what: string
    before, after, open: float
  var rows: seq[Row]
  for target in ["c", "js", "nimony"]:
    for backend in ["cpu", "tape"]:
      for what in ["add4", "sum1000"]:
        rows.add Row(what: (case target
                            of "c": "C"
                            of "js": "JavaScript"
                            else: "Nimony") & ": " & backend & ", " & (if what == "add4": "add 4" else: "sum 1000"),
                     before: ns(target, backend, what, "before"), after: ns(target, backend, what, "after"),
                     open: ns(target, backend, what, "open"))
  let t = tabella(rows):
    colsLabel {"what": "target: backend, call", "before": "before", "after": "after", "open": "with tally"}
    fmtNumber(["before", "after", "open"], decimals = 0)
    tabSourceNote "Nanoseconds per call, the fastest of " & $runsEach & " runs. " & measured["machine"].getStr & "."
    optCssTheme()
  nbTable t

nbText: &"""
The largest move upwards of a library's backend is {worstPercent}%. For scale, two runs of the same
build, the one before the step, differ by up to {spreadPercent}%: the machine is shared, and a
busy second shows. The file `measured.json`, in the fold at the end, has every run. Some rows
went down, which is the same noise. Nothing here says the step made a call slower or faster.

And the backend from outside, in the same build:
"""

block:
  type Row = object
    target: string
    cpuAdd, tallyAdd, cpuSum, tallySum: float
  var rows: seq[Row]
  for target in ["c", "js", "nimony"]:
    rows.add Row(target: (case target
                          of "c": "Nim 2, C"
                          of "js": "Nim 2, JavaScript"
                          else: "Nimony"),
                 cpuAdd: ns(target, "cpu", "add4", "open"), tallyAdd: ns(target, "tally", "add4", "open"),
                 cpuSum: ns(target, "cpu", "sum1000", "open"), tallySum: ns(target, "tally", "sum1000", "open"))
  let t = tabella(rows):
    colsLabel {"target": "target", "cpuAdd": "cpu", "tallyAdd": "tally", "cpuSum": "cpu", "tallySum": "tally"}
    tabSpanner("add 4", ["cpuAdd", "tallyAdd"])
    tabSpanner("sum 1000", ["cpuSum", "tallySum"])
    fmtNumber(["cpuAdd", "tallyAdd", "cpuSum", "tallySum"], decimals = 0)
    tabSourceNote "Nanoseconds per call, the fastest of " & $runsEach & " runs, in the build with tally added."
    optCssTheme()
  nbTable t

nbText: &"""
`tally` does what `cpu` does plus a small object around the answer. Where it is slower, that
object is the cost (on JavaScript, where Nim copies an object that is returned inside
another, it shows most), not the way it is reached: it is reached by the same `case`.

## The same referee

A backend is in when it passes the conformance test (decision 0015): every case NumPy
answered, computed on that backend through the one array type, the same bits. The tests
loop over `Backend`, so a build with `tally` runs them on `tally` with no line changed. What
the referee printed for it:
"""

nbText: fence(conformanceOut, "text")

nbNote(&"""
- The tests on Nim 2 (C and JavaScript) and on Nimony, with and without `tally`, and on
  Nimony with `-d:nimarrayStop`.
- The conformance test on `tally`, on the three targets: {conformanceCases}.
- `tests/test_open.nim`: the backend is in the enum after the library's own, its tally
  counts, an array of another backend is refused, a view shares, a write does not leak.
- `nim r tools/apidoc.nim --check`: every exported name documented, every example run.
- One test named `bkCpu` where it meant *a backend with views*, and failed on `tally`. It now
  asks `has(backend, capViews)`, and that is a rule in the working notes.
""", nkDone, "What was checked")

nbNote("""
- Two backends from outside in one build: the macro takes a list, and the tests add one.
- A backend from outside that lacks a capability: the tape is the one that lacks two, and it
  goes through the same `when`.
- A backend that is a real package, installed by a package manager. `tally` is on the path of
  the tests, which is all the library asks, and nothing was published.
- A backend behind a C ABI (decision 0003): a later step.
""", nkWarning, "What was not")

nbText: &"""
## What CI gained, and what it costs

Three more runs of the tests, with `tally`: on Nim 2 for C and for JavaScript, and on
Nimony. They catch a change to the macro, to the concepts or to a test that works for the
library's backends only. Measured here, one run each:
"""

nbText: fence(ciOut, "text")

nbText: """
The runs go in the jobs that already have the compilers, so nothing new is installed.
"""

nbText: """
## For Pietro
"""

nbNote("""
Decision 0037 was *proposed* when this was written. It replaces one line of decision 0015, which you made, and it
adds a switch that a program's build may use, so it waits for you. What is built:

1. **A program lists its backends when it is built**: `-d:nimarrayBackends=tally`, and a
   module `nimarray_backends` that imports them.
2. **Everything follows from the backend's name**: `TallyArray`, `emptyTallyArray()`,
   `tallyCapabilities`, `bkTally`.
3. **The set is closed once the program is compiled**: no backend is added while the
   program runs, or just by importing a package.

The fact against it: point 3 is less than "open" may suggest. Two libraries that each bring
a backend cannot register themselves; the program that uses both must name both in its
build. Going further means a table of functions for the backends from outside, and so an
indirect call for them, which decision 0015 turned down for the library's own.

**Pietro's answer** (24 December 2026): "Accept as built, and merge", on the card that asked
"Accept decision 0037: a program lists its backends when it is built?". The record is
[accepted](../../decisions/), and what it says is carried out in the pull request of this
post.
""", nkQuestion, "Decision 0037: accept it as built?")

nbText: """
## What this changes for nimarray

- The phase *Another backend* no longer has to ask whether the set opens: a lazy CPU backend
  or an Arraymancer bridge can start outside the library, as `tally` does, and move in when
  it passes the conformance test.
- A request to the backends is added in three places (`dispatch.nim`, one line of
  `backendsbody.nim`, `backend.nim`) instead of one `case` per backend.
- Tests ask for a capability, not for a backend's name.
- The page [Backends](../../backends/) is where a writer of a backend starts, and it is kept
  up to date.
- `tally` is a tool the side quests can use: what `a + b * c` costs in requests is one line.
- When Nimony's macros can call their module's procedures and take a seq, the macro's body
  can be ordinary Nim. Until then it is text.

## Sources

- [Decision 0015](../../decisions/), *The backend is chosen at run time, from a closed set,
  reached directly*, and [decision 0018](../../decisions/), *One array type over a closed set
  of backends; the concepts check the backends*.
- [One array, two backends](../one-array-two-backends/), the post whose data folder has the
  prototype (`open/`), with Pietro's question and his answer, "Later, as its own step".
- [Operators and brackets](../operators-and-brackets/), where the trap of a macro called from
  two modules was found.
- [Nimony](https://github.com/nim-lang/nimony) at the pin of this page's footer: the
  behaviour of its macros was observed by running the tests, not read from its source.
"""

nbSave
