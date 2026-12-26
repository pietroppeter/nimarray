## The benchmark, docs/benchmark/index.html: how long nimarray takes beside NumPy, and how that is measured. Kept
## up to date: the numbers are the last run of tools/bench/run.py on each machine (docs/data/bench/), and every significant
## update is published with a post of kind `performance` (AGENTS.md, The benchmark).
import std/[algorithm, json, math, os, sequtils, sets, strformat, strutils, times]
import nimib
import tabelline, tabelline/nimib
import blocks, benchmarks

let run = readBench(docsDir / "data" / "bench" / "cloud.json")   # the machine the page tells in detail
let others = block:   # the last run of every other machine, by its label
  var found: seq[Bench]
  for path in sorted(toSeq(walkFiles(docsDir / "data" / "bench" / "*.json"))):
    if path.extractFilename != "cloud.json": found.add readBench(path)
  found
let about = run.data
const million = 1_000_000

# every function of the standard that computes is timed: a new one without a case stops the build
const notTimed = {
  "asarray": "from a sequence of ten numbers only", "emptyLike": "as `empty`", "fullLike": "as `full`", "onesLike": "as `ones`",
  "broadcastShapes": "arithmetic on two short lists", "canCast": "a look in a table", "finfo": "a look in a table",
  "iinfo": "a look in a table", "isdtype": "a look in a table", "resultType": "a look in a table",
  "matrixTranspose": "`t.T`", "arrayNamespaceInfo": "no computation", "uniqueAll": "",
  # in tools/bench since the step Products, norms and what needs no decomposition: timed from the next run on
  "diagonal": "next run", "trace": "next run", "outer": "next run", "cross": "next run", "matrixPower": "next run",
  "vectorNorm": "next run", "matrixNorm": "next run"}
const asOperators = {"add": "a + b", "subtract": "a - b", "multiply": "a * b", "divide": "a / b", "floorDivide": "a // b",
  "remainder": "a % b", "pow": "a ^ b", "negative": "-a", "equal": "a == b", "notEqual": "a != b", "less": "a < b",
  "lessEqual": "a <= b", "greater": "a > b", "greaterEqual": "a >= b", "bitwiseAnd": "i and j", "bitwiseOr": "i or j",
  "bitwiseXor": "i xor j", "bitwiseInvert": "not i", "bitwiseLeftShift": "i shl j", "bitwiseRightShift": "i shr j",
  "astype": "float64 to float32"}
var words, names: HashSet[string]
var nCases = 0
for group, its in about["times"]["numpy"]:
  for name, _ in its:
    names.incl name
    if group in inGroups: inc nCases
    var word = ""
    for c in name & " ":
      if c in IdentChars: word.add c
      elif word.len > 0: (words.incl word; word = "")
for f in parseFile(docsDir / "data" / "coverage.json")["functions"]:
  let name = f["nim"].getStr
  if f["status"].getStr != "done" or f["kind"].getStr != "function" or f["section"].getStr in ["Inspection", "Data types"] and name != "astype": continue
  var found = name in words
  for (n, spelled) in asOperators: found = found or n == name and spelled in names
  for (n, _) in notTimed: found = found or n == name
  doAssert found, "the benchmark has no case for " & name & ": add it to tools/bench/bench.nim and bench.py, or say in docs/benchmark.nim why not"

let day = parse(about["date"].getStr, "yyyy-MM-dd").format("d MMMM yyyy")
func kilobytes(s: string): float = parseFloat(s.strip(chars = {'K'}))
func size(kb: float): string = (if kb >= 1024: &"{int(round(kb / 1024))} MB" else: &"{int(round(kb))} KB")
let caches = [about["caches"][0].getStr.kilobytes, about["caches"][1].getStr.kilobytes, about["caches"][2].getStr.kilobytes]
func spread(b: Bench; program: string; i: int): string = $int(round((b.data["spread"][program][i].getFloat - 1) * 100)) & "%"

nbInit
nb.doc.filename = docsDir / "benchmark" / "index.html"
nb.usePage(section = "Benchmark", cadence = "kept up to date", title = "Benchmark · nimarray", homeHref = "../",
           description = "How long nimarray takes beside NumPy, operation by operation, and how it is measured.")

nbTitle "Benchmark · kept up to date", "Is nimarray as fast as NumPy?", &"""
{nCases} operations at three sizes, on the same machine, in the same hour, with the same answers. The numbers are the
last run, of {day}; [the posts about speed](#history) say why they are what they are.
"""

nbToc

nbNote """
Pietro, 26 December 2026, on why this library does not push speed far: "that kind of work requires real expertise to steer AI correctly and I lack it. AI
can steer itself with benchmark but those easily lie".

nimarray is written by AI agents, and most numbers here come from the machine easiest for them, a virtual one in the cloud. Yours is probably different, and
[so are the answers](#claude-s-cloud-and-pietro-s-mac). Read this page as a check that nothing is slow for no good reason, not as a promise.
If speed matters to you, time your own program on your own machine. It is also one more reason why
[our own backends stay small](../decisions/#0088-our-own-backends-need-nothing-and-stay-small).
""", nkWarning, "Benchmarks easily lie"

nbText: &"""
## The last run

On small arrays nimarray is faster, on large ones NumPy often is. Each tile below is one operation, placed by its time beside NumPy's: on the
left nimarray (Nim 2) is faster, in the middle the two are within a quarter of each other, on the right NumPy is faster.
"""

for n in threeSizes:
  nbSvg(tiles(run, n), &"**{items(n)} items**: {run.count(n, vFaster)} operations faster than NumPy, {run.count(n, vEven)} even, {run.count(n, vSlower)} slower. The typical one takes {short(run.typical(n))} times NumPy's time.")

nbText: "The same count for each way to build nimarray (faster, even, slower; the typical time beside NumPy's):"

block:
  type Row = object
    program, ten, thousand, million: string
  proc cell(program: string; n: int): string =
    &"{run.count(n, vFaster, program)} · {run.count(n, vEven, program)} · {run.count(n, vSlower, program)}<br>× {short(run.typical(n, program))}"
  var rows: seq[Row]
  for (program, name) in {"nim": "Nim 2", "nimony": "Nimony", "js": "JavaScript", "arraymancer": "Arraymancer",
      "arraymancer threads": "Arraymancer, all cores"}:
    if run.ran(program): rows.add Row(program: name, ten: cell(program, 10), thousand: cell(program, 1000), million: cell(program, million))
  let t = tabella(rows, rownameCol = "program"):
    colsLabel {"ten": "10", "thousand": "1,000", "million": "a million"}
    fmtMarkdown "ten"
    fmtMarkdown "thousand"
    fmtMarkdown "million"
    optCssTheme()
  nbTable t

nbText: &"""
The machine: {about["cpu"].getStr}, a virtual machine with {about["cores"].getInt} cores. Nim {about["nim"].getStr} and {about["cc"].getStr}, Nimony at
`{about["nimony"].getStr}`, Node {about["node"].getStr}; NumPy {about["numpy"].getStr} from pip on Python {about["python"].getStr}, one thread. nimarray at commit
`{about["commit"].getStr}`.
"""

if run.ran("arraymancer"):
  nbText: &"""
## With Arraymancer's tensors

An array can also live on the [Arraymancer backend](../backends/), for a program on Nim 2 that asks for it: the numbers are then a tensor of
[Arraymancer](https://github.com/mratsim/Arraymancer). The two last rows above are that backend, on one thread and with OpenMP on all {about["cores"].getInt} cores, always beside
NumPy on one. On this machine, beside our own CPU backend, the matrix product gains the most, and large arrays gain from the cores; small arrays lose. The post
[Arraymancer as a backend](../devlog/arraymancer-as-a-backend/) says why. Nanoseconds for each
item of a million, and in the products, of side 400, for each multiplication and addition; *ours* is the CPU backend:
"""
  block:
    type Row = object
      name, own, tensor, cores, numpy: string
    var rows: seq[Row]
    proc add(title, group, name: string; n: int) =
      proc cell(program: string): string = (if run.ran(program): short(run.ns(program, group, name, n)) else: "")
      rows.add Row(name: title, own: cell("nim"), tensor: cell("arraymancer"), cores: cell("arraymancer threads"), numpy: cell("numpy"))
    add "product", "product", "matmul(s, r)", 400
    add "product, `float32`", "product", "float32: matmul(f, f)", 400
    for (group, name) in {"elementwise": "a + b", "elementwise": "sqrt(a)", "elementwise": "exp(s)", "reductions": "sum(a)", "sorting": "sort(a)",
        "views": "v + v", "formulas": "softmax"}:
      add &"`{name}`", group, name, million
    let t = tabella(rows):
      colsLabel {"name": "", "own": "ours", "tensor": "tensors", "cores": "all cores", "numpy": "NumPy"}
      fmtMarkdown "name"
      optCssTheme()
    nbTable t
  for b in others:
    if b.ran("arraymancer"):
      proc beside(name: string): string = short(b.ratio("product", name, 400, "arraymancer", "nim"))
      nbText: &"""
On the machine *{b.label}* ({b.data["cpu"].getStr}), one thread, the same products take {beside("matmul(s, r)")} times the time of ours, and {beside("float32: matmul(f, f)")} times for `float32`: Arraymancer's fast
ones are written for the processors of Intel and AMD ([Two machines, one benchmark](../devlog/two-machines-one-benchmark/)).
"""

if others.len > 0:
  nbText: """
## Claude's cloud and Pietro's Mac

Claude, who writes nimarray, works on a virtual machine in the cloud, and runs the benchmark there because it is at hand. Pietro has a Mac. The nanoseconds of two
machines say which one is faster. The time beside NumPy's says how nimarray does on each, since both ran there in the same hour.
nimarray on Nim 2: operations faster than NumPy, even, slower, and the typical time.
"""
  block:
    type Row = object
      machine, ten, thousand, million: string
    var rows: seq[Row]
    for b in @[run] & others:
      proc cell(n: int): string = &"{b.count(n, vFaster)} · {b.count(n, vEven)} · {b.count(n, vSlower)}<br>× {short(b.typical(n))}"
      rows.add Row(machine: b.label, ten: cell(10), thousand: cell(1000), million: cell(million))
    let t = tabella(rows, rownameCol = "machine"):
      colsLabel {"ten": "10", "thousand": "1,000", "million": "a million"}
      fmtMarkdown "ten"
      fmtMarkdown "thousand"
      fmtMarkdown "million"
      optCssTheme()
    nbTable t
  for b in others:
    if b.label == "mac":
      proc both(group, name: string; n = million): string = &"{words(run.ratio(group, name, n))} | {words(b.ratio(group, name, n))}"
      nbText: &"""
The same line of code can get opposite verdicts:

| nimarray on Nim 2 is | in the cloud | on the Mac |
|---|---|---|
| `exp`, a million items | {both("elementwise", "exp(s)")} |
| `a + b`, a million items | {both("elementwise", "a + b")} |
| matrix product, side 400 | {both("product", "matmul(s, r)", 400)} |
| `sort`, a million items | {both("sorting", "sort(a)")} |

The reasons are mostly outside nimarray. NumPy has loops for `exp` and for sorting written for the wide registers of Intel's processors, which a Mac lacks, and on the Mac it
multiplies matrices with Apple's own library. Our wide matrix product is for Intel's and AMD's processors too, so the Mac keeps the plain loops.
[Two machines, one benchmark](../devlog/two-machines-one-benchmark/) takes the reasons one by one.

Two more warnings. "The cloud" is not one machine: two runs of 25 December got two different processors. And a loop for `max` that was faster with
clang, a Mac's C compiler, was up to four times slower with gcc, the cloud's ([The slow loops, one reason each](../devlog/the-slow-loops/)), so an agent that looks at one machine can make the other worse.
"""
      if b.data["commit"].getStr == "98d1aeb":
        nbText: "The Mac's run is older than the cloud's: several loops were made faster after it, so part of the difference is the age of the code."
    nbText: &"""
**{b.label}**: {b.data["cpu"].getStr}, {b.data["cores"].getInt} cores; Nim {b.data["nim"].getStr} and {b.data["cc"].getStr}; NumPy {b.data["numpy"].getStr}, which multiplies matrices
with {b.data["blas"].getStr}. Run of {b.data["date"].getStr}, nimarray at commit `{b.data["commit"].getStr}`. The operations whose place beside NumPy differs most from the cloud's, at a million items:
"""
    type Row = object
      name, here, there: string
    var apart: seq[tuple[by: float, row: Row]]
    for r in run.ratios(million):
      if not b.has("nim", r.group, r.name, million): continue
      let there = b.ratio(r.group, r.name, million)
      apart.add (abs(ln(there / r.ratio)), Row(name: &"`{r.name}`", here: words(r.ratio), there: words(there)))
    apart.sort(proc (x, y: auto): int = cmp(y.by, x.by))
    let t = tabella(apart[0 ..< min(12, apart.len)].mapIt(it.row)):
      colsLabel {"name": "nimarray on Nim 2 is", "here": run.label, "there": b.label}
      fmtMarkdown "name"
      optCssTheme()
    nbTable t

nbText: &"""
## Why these sizes

An array of `float64` takes 8 bytes an item. A processor keeps what it used last in small fast memories, the *caches*: on this machine {size(caches[0])} for the
first and {size(caches[1])} for the second, both for one core. The third says {size(caches[2])}, but it belongs to the whole computer, which our virtual machine shares with others.
Each size asks another question. An operation such as `a + b` touches three arrays.

| Items | One array | What it shows |
|---|---|---|
| 10 | 80 bytes | The price of a call. The numbers take a few nanoseconds; finding out what to do with them, and memory for the answer, takes the rest. |
| 1,000 | 8 KB | How good the loop is. All three arrays fit in the first cache, so nothing hides a slow loop. |
| 10,000 | 80 KB | One array no longer fits in the first cache, all three fit in the second. A loop's advantage starts to shrink. |
| a million | 8 MB | Past the second cache: what a core waits for is mostly the shared one. A size people really have. |
| 10 million | 80 MB | {int(round(80_000.0 / 1.024 / caches[1]))} times the second cache. A simple loop waits for memory, and a good one waits as long as a plain one. |

Every operation runs at 10, 1,000 and a million. Ten typical ones run at all five, because the largest takes ten times as long as a million, and more for sorting.

## Ten operations at five sizes

Nanoseconds an item, so a line that goes down is a call whose fixed price is shared by more items, and a line that goes up at the
end is an array that no longer fits. Both axes are logarithmic. Where the lines cross, one overtakes the other.
"""

nbSvg(curves(run), "The ten operations; `few` holds a hundred different values, `m` is true for half of the items without a pattern, `x` is a random order. Rest the pointer on a mark for its number.")

nbFold "The same as a table":
  type Row = object
    name, ten, thousand, tenThousand, million, tenMillion: string
  var rows: seq[Row]
  for name in run.cases("curves"):
    proc cell(n: int): string = &"{short(run.ns(\"nim\", \"curves\", name, n))}<br>{short(run.ns(\"numpy\", \"curves\", name, n))}"
    rows.add Row(name: &"`{name}`", ten: cell(10), thousand: cell(1000), tenThousand: cell(10_000), million: cell(million), tenMillion: cell(10_000_000))
  let t = tabella(rows):
    tabHeader "Nanoseconds an item", "nimarray on Nim 2 above, NumPy below"
    colsLabel {"name": "", "ten": "10", "thousand": "1K", "tenThousand": "10K", "million": "1M", "tenMillion": "10M"}
    for column in ["name", "ten", "thousand", "tenThousand", "million", "tenMillion"]: fmtMarkdown column
    optCssTheme()
  nbTable t

proc compared(group: string; sizes: seq[int]) =
  ## The table of a group: how nimarray on Nim 2 compares, then the nanoseconds of all at the largest size.
  type Row = object
    name, a, b, c: string
  var rows: seq[Row]
  for name in run.cases(group):
    proc cell(i: int): string = (if i < sizes.len: words(run.ratio(group, name, sizes[i])) else: "")
    rows.add Row(name: &"`{name}`", a: cell(0), b: cell(1), c: cell(2))
  let t = tabella(rows):
    colsLabel {"name": "nimarray on Nim 2 is", "a": items(sizes[0]), "b": items(sizes[1]), "c": items(sizes[2])}
    fmtMarkdown "name"
    optCssTheme()
  nbTable t

proc nanoseconds(group: string; n: int; title: string) =
  type Row = object
    name, nim, nimony, js, numpy: string
  var rows: seq[Row]
  for name in run.cases(group):
    rows.add Row(name: &"`{name}`", nim: short(run.ns("nim", group, name, n)), nimony: short(run.ns("nimony", group, name, n)),
                 js: short(run.ns("js", group, name, n)), numpy: short(run.ns("numpy", group, name, n)))
  let t = tabella(rows):
    tabHeader title
    colsLabel {"name": "", "nim": "Nim 2", "nimony": "Nimony", "js": "JS", "numpy": "NumPy"}
    fmtMarkdown "name"
    optCssTheme()
  nbTable t

nbText: """
## Whole formulas

What a program runs is a formula, where the prices of its parts add up.
"""
compared "formulas", @threeSizes
nbFold "What the formulas are, and their nanoseconds":
  nbText: """
- **standardise**: each column of a table of ten columns less its mean, over its standard deviation.
- **softmax**: `exp(t) / sum(exp(t), axis = 1, keepdims = true)`, each row turned into probabilities.
- **logistic loss**: `sum(logaddexp(0, -y * s)) / n`, what a logistic regression makes small.
- **gaussian**: the bell curve at every item.
- **distances**: from every row of the table to each of five points, by broadcasting; time is given for each item of the table.
"""
  nanoseconds "formulas", million, "Nanoseconds an item, a million items"

nbText: """
## The matrix product

The size is the side of the two square tables. NumPy hands this product to OpenBLAS, a library written for it alone, nimarray has a plain
loop in blocks.
"""
compared "product", @[10, 100, 400]
nbText: &"""
With all of NumPy's threads, {about["cores"].getInt} here, the product of side 400 is {short(run.ratio("product", "matmul(s, r)", 400, beside = "numpy threads"))} times faster than nimarray's, instead of
{short(run.ratio("product", "matmul(s, r)", 400))} on one.

## Decompositions

`qr`, `eigh`, `svd` and what stands on them. The size is the side of a square table, and what is compared is what has one right answer: the values, or
the numbers without their signs. NumPy calls LAPACK, which works in blocks; nimarray's are plain Nim, the same on every backend
([QR, eigenvalues and singular values](../devlog/qr-eigenvalues-and-singular-values/)). This group was timed by itself, after the rest of the run and on a slightly slower processor: read the times beside NumPy's, which ran next to them.
"""
compared "decompositions", @[10, 50, 200]
nbText: """

## Fourier transforms

One signal of so many numbers: `z` complex, `a` real; and the same numbers as a table of ten columns, `w` and `t`. NumPy calls PocketFFT, in C++; nimarray's are plain Nim, the same on every backend
([Fourier transforms](../devlog/fourier-transforms/)). This group was timed by itself, after the rest of the run and on a slightly slower processor: read the times beside NumPy's, which ran next to them.
"""
compared "transforms", @threeSizes
nbText: """

## Views and single numbers

What makes no numbers takes the same time whatever the size. Nanoseconds a call:
"""
nanoseconds "calls", 1, "Nanoseconds a call"

nbText: """
## Every operation

By the kind of work. Each table says how nimarray on Nim 2 compares with NumPy: `2.3 faster` takes 2.3 times less time, `even` is within a factor of 1.25.
"""
for (group, title) in {"elementwise": "Arithmetic and mathematics", "comparisons": "Comparisons, logic and bits", "reductions": "Sums and other reductions",
    "picking": "Picking items", "sorting": "Sorting, searching and sets", "making": "Making and joining arrays, random numbers",
    "dtypes": "Other dtypes, and from one to another", "views": "Arrays that do not lie in order"}:
  var n = 0
  for name in run.cases(group): inc n
  nbFold &"{title} ({n})":
    compared group, @threeSizes
    nanoseconds group, million, "Nanoseconds an item, a million items"

nbText: &"""
## How it is measured

**The same work.** `tools/bench/bench.nim` and `tools/bench/bench.py` have the same cases under the same names. Both draw their numbers with
`RandomState(1)`, which gives the same bits in nimarray and in NumPy ([The same random numbers](../devlog/the-same-random-numbers/)). Each case sums up its answer, and the run stops when the sums differ by more than the last digits.

**Each as its user has it.** nimarray is built with `-d:release` and nothing else; every line is what a user types. NumPy is the package that
pip installs, called from Python, and its price for a call is a part of what is timed. It gets **one thread**, since nimarray has one. In NumPy only the
products use more, so those are timed a second time with all.

**The fastest round.** A round repeats the operation for at least 10 ms. Of {about["rounds"].getInt} rounds in each of {about["passes"].getInt} passes the fastest counts: a
machine shared with others slows a round down and never speeds it up. The programs take turns, one at a time. Between passes the middle case
moved by {run.spread("nim", 0)} for nimarray and {run.spread("numpy", 0)} for NumPy, and nine in ten by less than {run.spread("nim", 1)} and {run.spread("numpy", 1)}.

**Even** means within a factor of 1.25, since a difference smaller than that can change with the machine or the compiler. **The typical time** is the geometric mean of the ratios: twice as fast here and half as fast there make 1.

**NumPy with fewer instructions.** A processor adds several numbers with one *vector instruction*, and new ones add more at a time. NumPy looks at the
processor when it starts and takes the newest it has; a C compiler told nothing takes those that every processor since 2003 has. So NumPy is timed twice more, with its
newer instructions turned off. Held to about those that nimarray uses, NumPy's typical time beside ours at a million is no longer {short(run.typical(million))} but
{short(run.typical(million, beside = "numpy sse"))}.

**Not measured.** Memory; {(if others.len > 0: "the processor of a phone" else: "a processor of another make, such as those of phones and of Apple")}; a real browser (Node has the engine of Chrome, not Firefox's or Safari's); arrays past the
memory of the machine; the time to compile a program, or to start Python.

The choices are in [decision 0080](../decisions/).

## Run it yourself

On a quiet machine, Linux or a Mac, with Node and [uv](https://docs.astral.sh/uv/); the first line installs Nim and Nimony. Each machine has a name and a file of its own, so a run on one never
overwrites another's:
"""
nbText: """
```sh
sh tools/setup.sh
python3 tools/bench/run.py --check       # a minute: does it build here, and are the answers NumPy's?
python3 tools/bench/run.py --label mac   # half an hour, writes docs/data/bench/mac.json
```

`--with arraymancer` adds the Arraymancer backend to either, on one thread and, where the C compiler has OpenMP, on all cores. Apple's has none.

It does not run on every change to the library: the numbers of shared machines move too much to compare.

## History

Every significant update of this page comes with a post that says why. The posts about speed, newest first:
"""
nbCards "the posts about speed":
  for p in devlogPosts():
    if p.kind == "performance": nbPostCard(p, "../devlog/")
nbSave
