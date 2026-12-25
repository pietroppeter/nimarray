## devlog: 24 Dec 2026 T perf.2 | What does `a + b * c` cost? | An array library computes one operation at a time, and each one makes a whole new array. Measured against the one loop a programmer would write, on C and in a browser, with three ways to get the loop back and Nimony's plugin that removes temporaries.
## kind: performance
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray, nimarray/draw
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "what_does_a_plus_b_times_c_cost"
let measured = parseJson(readFile(here / "measured.json"))

proc target(section, name: string): JsonNode =
  ## The measurements of one program (`section`) on one target.
  for t in measured[section]:
    if t.hasKey("target") and t["target"].getStr.startsWith(name) and
        (name != "C" or t["target"].getStr == "C"): return t
  doAssert false, "no target " & name & " in " & section
proc at(section, name: string; n: int; what: string): float =
  ## Nanoseconds an item: `what`, for `n` items, by `section` on the target `name`.
  for row in target(section, name)["sizes"]:
    if row["n"].getInt == n: return row[what].getFloat
  doAssert false, "no size " & $n
proc ns(x: float): string =
  ## Nanoseconds for a reader: one decimal under ten, none above.
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc times(slow, fast: float): string =
  ## How many times `slow` is `fast`.
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)
proc whole(section, name: string; n: int; what: string): string =
  ## Nanoseconds for the whole expression on `n` items.
  ns(at(section, name, n, what) * float(n))
proc percentLess(slow, fast: float): string = $int(round((1.0 - fast / slow) * 100.0))

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line that is
  ## followed by a line without indentation: the code as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len:
    if lines[j].len == 0 and (j + 1 >= lines.len or not lines[j + 1].startsWith(" ")): break
    inc j
  lines[i ..< j].join("\n")

proc code(file: string, starts: varargs[string]): string =
  ## A Nim fence with those declarations of `file`.
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

const
  million = 1_000_000
  ten = 10
let
  browser = "JavaScript, browser"
  oneLoopC = at("loops", "C", million, "one_loop")
  twoLoopsC = at("loops", "C", million, "two_loops")
  libraryC = at("library", "C", million, "expression")
  numpyC = at("library", "NumPy", million, "expression")
  oneLoopJs = at("loops", browser, million, "one_loop")
  twoLoopsJs = at("loops", browser, million, "two_loops")
  libraryJs = at("library", browser, million, "expression")
  plugin = target("avoidtemps", "C, by Nimony")
  copies = measured["avoidtemps"][0]["copies"]
  sharing = measured["avoidtemps"][1]["sharing"]
proc chained(n: int; what: string): float =
  for row in plugin["sizes"]:
    if row["n"].getInt == n: return row[what].getFloat
  doAssert false

let
  newArrayC = oneLoopC - at("loops", "C", million, "one_loop_into")
  secondWalkC = at("loops", "C", million, "two_loops_into") - at("loops", "C", million, "one_loop_into")
  blocksC = at("fused", "C", million, "recorded_in_blocks")
  perItemC = at("fused", "C", million, "recorded_per_item")
  savedTwo = percentLess(chained(million, "plain_b_times_c_plus_a"), chained(million, "chained_b_times_c_plus_a"))
  savedThree = percentLess(chained(million, "plain_three"), chained(million, "chained_three"))

nbNote(&"""
- **The temporary costs about {percentLess(twoLoopsC, oneLoopC)}% of the time.** On a million
  float64, by hand on C, `a + b * c` as two loops with a temporary array takes
  {ns(twoLoopsC)} nanoseconds an item; as one loop, {ns(oneLoopC)}. In a browser,
  {ns(twoLoopsJs)} against {ns(oneLoopJs)}.
- **Both halves of it count.** A new array of a million floats costs about
  {ns(newArrayC)} ns an item, the second walk through memory about {ns(secondWalkC)}. Two
  loops that write the sum over the temporary, instead of into a new array, take
  {ns(at("loops", "C", million, "two_loops_in_place"))} ns. Two loops on 1024 items at a time
  take {ns(at("loops", "C", million, "in_blocks"))}, what the one loop takes.
- **nimarray is {times(libraryC, oneLoopC)} times the one loop** on a million items
  ({ns(libraryC)} ns an item) and NumPy is at {ns(numpyC)}: NumPy has, since 2017, written
  the sum over a temporary that nobody else holds. In a browser nimarray is
  {times(libraryJs, oneLoopJs)} times the one loop.
- **On ten items the temporary is not the problem, the array is.** The whole expression takes
  {whole("library", "C", ten, "expression")} ns in nimarray,
  {whole("library", "NumPy", ten, "expression")} in NumPy, {whole("loops", "C", ten, "one_loop")} by hand.
- **Nimony's `avoidtemps` works as it says**, on a toy value type: `a * b + c - d` goes from
  {copies[2]["plain"].getInt} copies of a whole vector to {copies[2]["chained"].getInt}, and from
  {ns(chained(million, "plain_three"))} to {ns(chained(million, "chained_three"))} ns an item.
  It does nothing for `a + b * c` as written, and **it cannot be put on nimarray's `Array`**:
  it needs `x = a` to copy, and for an array `b = a` shares.
""", nkDone, "What was found")

nbText: """
## The question

An array library lets a program say an operation once for a whole array: `b * c` multiplies
a million numbers. [Why arrays?](../why-arrays/) praised that, and proposed to measure its
price. The price is in how the expression `a + b * c` is run. Nim, like Python, sees two
calls, one inside the other: `a + (b * c)`. The inner one runs first and must return
something, so it returns **a whole new array**. Only then does the outer one start.
"""

nbCode:
  let a = asarray(@[1.0, 2.0, 3.0, 4.0])
  let b = asarray(@[10.0, 10.0, 10.0, 10.0])
  let c = asarray(@[0.5, 1.0, 1.5, 2.0])
  let t = b * c      # what the library does first
  let e = a + t      # then this
  echo toFloats(e) == toFloats(a + b * c)

nbFigure "**The temporary.** The four products exist as an array of their own before any sum is made. Nobody asked for it, and it is thrown away as soon as the sum is done.":
  draw(t)

nbFigure "**The answer.** A second new array, the one that was asked for.":
  draw(e)

nbText: """
A programmer who wrote the loop by hand would not make the array in the middle:

```nim
for i in 0 ..< n:
  e[i] = a[i] + b[i] * c[i]
```

So `a + b * c` in a library costs three things the loop does not: memory is asked for one
more time, the numbers are walked over twice instead of once, and the products go to memory
and come back instead of staying in the processor. With four numbers none of it matters.
With a million, each array is 8 MB.

## By hand, both ways

Before timing any library, the two ways were written by hand on plain `seq[float]`, so that
nothing else is in the timing. There are three small loops, each a procedure:
"""

nbText: code("loops.nim", "proc plusTimes", "proc times", "proc plus(")

nbText: """
And the two ways to compute `a + b * c` with them: the loop a programmer writes, and what a
library does.
"""

nbText: code("loops.nim", "proc oneLoop(", "proc twoLoops(")

nbSvg(barChart(@[
  Bar(name: "one loop", value: oneLoopC, colour: 1),
  Bar(name: "two loops: a new temporary, a new answer", value: twoLoopsC, colour: 0),
  Bar(name: "two loops: the sum written over the temporary", value: at("loops", "C", million, "two_loops_in_place"), colour: 2),
  Bar(name: "two loops, 1024 items at a time", value: at("loops", "C", million, "in_blocks"), colour: 2),
  Bar(name: "two loops, no new memory at all", value: at("loops", "C", million, "two_loops_into"), colour: 2),
  Bar(name: "one loop, no new memory at all", value: at("loops", "C", million, "one_loop_into"), colour: 1)],
  "nanoseconds an item, a million float64, on C",
  "Bar chart: a plus b times c by hand on C, six ways, in nanoseconds an item"),
  &"**`a + b * c` by hand, on C, a million items.** The first two bars are the question: {ns(oneLoopC)} ns an item for the loop, {ns(twoLoopsC)} for what a library does, {times(twoLoopsC, oneLoopC)} times as much. The other bars take the difference apart.")

nbText: &"""
The four other bars are ways in between, to see where the {ns(twoLoopsC - oneLoopC)} ns go.

- **The sum written over the temporary**: `t = b * c`, then `a` is added to `t` where it
  is, and `t` is the answer. Still two walks, but only one new array:
  {ns(at("loops", "C", million, "two_loops_in_place"))} ns.
- **1024 items at a time**: the two loops run on a block of 1024 items, then on the next.
  The temporary is one small array of 8 KB, always the same, which never leaves the
  processor's nearest cache: {ns(at("loops", "C", million, "in_blocks"))} ns, the time of
  the one loop.
- **No new memory at all**: the temporary and the answer are arrays that are already there
  and are written again each time. Two loops then take
  {ns(at("loops", "C", million, "two_loops_into"))} ns and the one loop
  {ns(at("loops", "C", million, "one_loop_into"))}.

So a new array of a million floats costs about {ns(newArrayC)} ns an item on this machine
each time it is asked for (the one loop with and without it), and the second walk through
memory costs about {ns(secondWalkC)} (two loops against one, both without new memory). One
array more and one walk more: together they are the {ns(twoLoopsC - oneLoopC)} ns between
the first two bars.

New memory is slow because it is new: the system hands out pages that the processor has
never seen, and each one has to be mapped and filled with zeros before the loop writes its
first number there. And writing the sum over the temporary saves more than the new array:
its second walk reads `a` and writes where it has just read, two places in memory instead
of three.

The same for every size, on C and in a browser (what `nim js` makes of the same file):
"""

block:
  var table = "| items | C: one loop | C: two loops | browser: one loop | browser: two loops |\n|---:|---:|---:|---:|---:|\n"
  for row in target("loops", "C")["sizes"]:
    let n = row["n"].getInt
    table.add "| " & $n
    for name in ["C", browser]:
      table.add " | " & ns(at("loops", name, n, "one_loop")) & " | " & ns(at("loops", name, n, "two_loops"))
    table.add " |\n"
  nbText: "Nanoseconds an item.\n\n" & table

nbText: &"""
The temporary costs something at every size, between one and a half and two times on C.
Compiled by Nimony, or run by Node, the same file tells the same story; those numbers are
in `measured.json`. On ten
items it is not memory traffic: asking for a small array takes about
{whole("loops", "C", ten, "fresh_seq")} ns, as long as the arithmetic on ten numbers. The size
1048576 is there because [Are smaller strides faster?](../are-smaller-strides-faster/)
found that a power of two can change everything; here it changes nothing, since every walk
goes straight through memory.
"""

nbFold "How it was measured":
  nbText: &"""
`measure.sh` in the post's folder compiles `loops.nim`, `library.nim` and `fused_bench.nim`
with `-d:danger` (no bounds checks) and runs them on C, on Node and in a headless Chromium
(`browser.cjs`), compiles `loops.nim` and `avoidtemps.nim` with Nimony, runs
`numpy_temps.py` with uv, and writes `measured.json`, which this page reads. The page times
nothing when it is built. An expression is repeated for at least 20 ms and the time
divided; that is one round, and the number kept is the fastest of eleven rounds
(`timing.nim`). Every answer is checked once against the loop by hand, and one item of every
answer is read, so that no compiler can skip the work.

Machine: {measured["machine"].getStr}. {measured["tools"].getStr}.

It is a shared virtual machine, and it is not quiet: a number can move by a tenth or two of
a nanosecond from one run to the next on C, and by a nanosecond or two in JavaScript. Read
the ratios, and distrust a difference smaller than that.
"""

nbText: &"""
## nimarray, and NumPy

Now the library. The same expression, written with nimarray's operators on arrays of
float64, and with NumPy at the pin:
"""

nbSvg(barChart(@[
  Bar(name: "by hand: one loop", value: oneLoopC, colour: 1),
  Bar(name: "by hand: two loops, a temporary", value: twoLoopsC, colour: 0),
  Bar(name: "nimarray: a + b * c", value: libraryC, colour: 2),
  Bar(name: "nimarray: t = b * c, then t += a", value: at("library", "C", million, "in_place"), colour: 2),
  Bar(name: "NumPy: a + b * c", value: numpyC, colour: 1)],
  "nanoseconds an item, a million float64, on C",
  "Bar chart: a plus b times c in nimarray and NumPy beside the loops by hand, in nanoseconds an item"),
  &"**The libraries, on C, a million items.** nimarray takes {ns(libraryC)} ns an item: {times(libraryC, twoLoopsC)} times the two loops by hand, {times(libraryC, oneLoopC)} times the one loop. NumPy takes {ns(numpyC)}.")

nbText: &"""
Three things to read in it.

**NumPy is at the one loop, not at the two.** Since version 1.13, of 2017, NumPy avoids
"creating temporaries in expression involving basic numeric types": its release notes say
that `d = a + b + c` "is transformed to `d = a + b; d += c`", which "can improve performance
for large arrays as less memory bandwidth is required". When `a + t` is asked for and `t` is
an array that only the expression itself holds, the sum is written over `t`. It is the
third bar of the first chart, done by the library without the user knowing. The longer
`a * b + c - d` shows it better: {ns(at("library", "NumPy", million, "three_operations"))} ns
an item in NumPy, {ns(at("library", "C", million, "three_operations"))} in nimarray, which
makes three new arrays for it.

**nimarray's own operations are a little slower than the loops by hand.** One operation,
`a + b`, takes {ns(at("library", "C", million, "one_operation"))} ns an item, and the
expression takes more than two of them. The step *The reference CPU backend* already found
that its loops are slower than loops by hand and left it to the step
[Faster loops, and what is left](../../roadmap/). Why the second operation of the
expression costs more than the first was not looked into here.

**`+=` does not help yet.** Writing `t = b * c` and then `t += a` asks, in words, for the
third bar of the first chart. In nimarray it is slower than the expression
({ns(at("library", "C", million, "in_place"))} ns), because `t += a` today computes `t + a`
as a new array and then copies it over `t`. The step *Operators and brackets* said so and
left it to *Faster loops*; this is its measurement.

### On ten items

A million numbers is one end. The other end is a handful: a point, a colour, a row of a
small matrix. The post [How NumPy started](../how-numpy-started/) tells how numarray was
fast on large arrays and lost SciPy over small ones. Here is the whole expression on ten
items, in nanoseconds:

| | C | browser |
|---|---:|---:|
| by hand, one loop | {whole("loops", "C", ten, "one_loop")} | {whole("loops", browser, ten, "one_loop")} |
| by hand, two loops | {whole("loops", "C", ten, "two_loops")} | {whole("loops", browser, ten, "two_loops")} |
| nimarray, `a + b * c` | {whole("library", "C", ten, "expression")} | {whole("library", browser, ten, "expression")} |
| nimarray, `a + b` alone | {whole("library", "C", ten, "one_operation")} | {whole("library", browser, ten, "one_operation")} |
| NumPy, `a + b * c` | {whole("library", "NumPy", ten, "expression")} | |

An operation of nimarray on ten items costs about
{ns((at("library", "C", ten, "expression") - at("library", "C", ten, "one_operation")) * 10.0)} ns
on C whatever it computes: finding the dtypes, the shapes, the backend, and making an array,
which is four pieces of memory. It is {times(at("library", "C", ten, "expression"), at("loops", "C", ten, "two_loops"))}
times the two loops by hand, and about half of NumPy, which has Python to go through. The
numbers of the library include reading one item of the answer, which takes
{whole("library", "C", ten, "read_one_item")} ns on C and {whole("library", browser, ten, "read_one_item")}
in the browser. On small arrays, joining the loops would save one array out of two and not
much else: the cost to bring down is the cost of one operation.

### In a browser

On a million items in Chromium, nimarray's `a + b * c` takes {ns(libraryJs)} ns an item, the
two loops by hand {ns(twoLoopsJs)}, the one loop {ns(oneLoopJs)}. A profile of the
expression in Node says where nimarray's time goes: about three fifths in the loop of the
operation itself and about one fifth in making the new arrays. So in a browser the first
thing to fix is the loop, before the temporaries.

One trap of `nim js` was found on the way, in the loops by hand. A procedure that makes a
seq with `result = newSeq[float](n)` makes it and then **copies it**, on JavaScript only:
{ns(at("loops", browser, million, "fresh_seq_copied"))} ns an item for a new seq of a million
floats, against {ns(at("loops", browser, million, "fresh_seq"))} with `newSeq(result, n)`,
which does not copy. The CPU backend makes its buffers inside an object, which does not
copy; but the JavaScript of the library has the copying form in 19 other places, such as the
numbers handed out by `toFloats` ({ns(at("library", browser, million, "read_out"))} ns an
item in the browser, {ns(at("library", "C", million, "read_out"))} on C).

## Getting the loop back

The roadmap asked what "recording the operations and running them together would save".
nimarray has a backend that records: the tape. But the tape of today records the operations
and then runs them one by one on the CPU backend, each with its whole array, so it saves
nothing, and it copies the numbers in and out on the way:
{ns(at("library", "C", million, "tape"))} ns an item. It is a toy to keep the library
honest about backends, not a way to go fast.

So three toys were written for this post, in `fused.nim`. They are not in the library.

**Recorded, run one item at a time.** `a + b * c` on a `Lazy` computes nothing: it builds a
small tree, a `+` whose right side is a `*`. Asking for the numbers walks the tree once for
every item:
"""

nbText: code("fused.nim", "proc valueAt", "proc runPerItem")

nbText: """
**Recorded, run a block at a time.** The same tree, but each operation runs as a loop over
at most 1024 items, into a small block that belongs to it; then the next 1024. This is how
[NumExpr](https://github.com/pydata/numexpr) works: "the array operands are split into small
chunks that easily fit in the cache of the CPU", and "all temporaries and constants in the
expression are also chunked" (its README; its blocks are of 1024 items too).
"""

nbText: code("fused.nim", "proc runBlock", "proc runInBlocks")

nbText: """
**Joined when the program is compiled.** A macro reads `fused(a + b * c)` and writes the
loop: every name `x` becomes `x[i]`. What runs is the loop by hand, because it *is* the loop
by hand.
"""

nbText: code("fused.nim", "proc indexed")

nbSvg(barChart(@[
  Bar(name: "by hand: one loop", value: at("fused", "C", million, "by_hand"), colour: 1),
  Bar(name: "joined when compiled: fused(a + b * c)", value: at("fused", "C", million, "fused_at_compile_time"), colour: 1),
  Bar(name: "recorded, run 1024 items at a time", value: at("fused", "C", million, "recorded_in_blocks"), colour: 2),
  Bar(name: "by hand: two loops, a temporary", value: twoLoopsC, colour: 0),
  Bar(name: "recorded, run one item at a time", value: at("fused", "C", million, "recorded_per_item"), colour: 0)],
  "nanoseconds an item, a million float64, on C",
  "Bar chart: three toys that join the loops, beside the loops by hand, in nanoseconds an item"),
  &"**Three ways to get the loop back, on C, a million items.** Recording and running in blocks is as fast as the loop by hand, without a compiler: {ns(blocksC)} ns. Walking the tree for every item is the one way that is worse than the temporary: {ns(perItemC)} ns.")

nbText: &"""
The blocks are the surprise. They need nothing from the compiler, they work for an
expression that is only known when the program runs, and on a million items they cost what
the loop by hand costs. Their price is on small arrays: on ten items the recorded expression
takes {whole("fused", "C", ten, "recorded_in_blocks")} ns for the tree and its block,
against {whole("fused", "C", ten, "by_hand")} by hand; still a quarter of what nimarray takes
today. In the browser the blocks are less of a gain ({ns(at("fused", browser, million, "recorded_in_blocks"))}
ns an item, against {ns(twoLoopsJs)} for the two loops by hand and {ns(at("fused", browser, million, "by_hand"))}
for one loop): this toy reads its blocks through a reference at every item, which a
JavaScript engine does not optimise as gcc does.

The macro is a toy in another way: it knows floats and seqs of one length. A real one has to
know dtypes, shapes and broadcasting before it writes a loop, and on Nimony it would be a
plugin, as the next section's is.

## Nimony's `avoidtemps`

The Nimony of the pin has a plugin for exactly this, written by Andreas Rumpf:
[`std/deps/avoidtemps`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/deps/avoidtemps.nim).
It is a *type plugin*: a pragma on a type, and from then on the compiler hands every module
that uses the type to the plugin, which rewrites it. Its own description: for a type that
carries it,

```nim
let e = a*b + c - d
```

becomes

```nim
var e = a
e *= b
e += c
e -= d
```

One copy of `a`, then every operation in place: no temporary at all. It is what NumPy does
when the program runs, done when the program is compiled. It does not join the loops: there
are still three walks, over `e` each time. Nimony's own `std/vectors` uses it for its small
vectors.

To try it, two toy vectors, the same but for the pragma (`vecs.nim`). They are values:
`x = y` copies the numbers, and a counter counts those copies. The operators are written as
the plugin asks: `a + b` is a copy of `a` followed by `+=`.

```nim
type
  Plain* = object
    items*: seq[float]
  Chained* {{.plugin: "std/deps/avoidtemps".}} = object
    items*: seq[float]
```

How many whole vectors each expression copies, counted by the program (`avoidtemps.nim`):
"""

block:
  var table = "| expression | without the plugin | with it |\n|---|---:|---:|\n"
  for row in copies:
    table.add "| `" & row["expression"].getStr & "` | " & $row["plain"].getInt & " | " & $row["chained"].getInt & " |\n"
  nbText: table

nbText: &"""
The plugin does what it says, and the table shows its edges. It follows a chain from its
**leftmost** operand, so `b * c + a` becomes one copy and two operations in place, and
`a + b * c`, the expression of this post, is left alone: its leftmost operand is `a`, the
chain from it has one step, and `b * c` on the right is a chain of one step too, which the
plugin does not think worth a temporary of its own. Addition does not care about the order,
but the plugin cannot know that `+` on a type it has never seen can be turned around.

And the times, on a million items, compiled by Nimony:
"""

nbSvg(barChart(@[
  Bar(name: "a + b * c, without the plugin", value: chained(million, "plain_a_plus_b_times_c"), colour: 0),
  Bar(name: "a + b * c, with it: nothing changes", value: chained(million, "chained_a_plus_b_times_c"), colour: 2),
  Bar(name: "b * c + a, without the plugin", value: chained(million, "plain_b_times_c_plus_a"), colour: 0),
  Bar(name: "b * c + a, with it", value: chained(million, "chained_b_times_c_plus_a"), colour: 2),
  Bar(name: "a * b + c - d, without the plugin", value: chained(million, "plain_three"), colour: 0),
  Bar(name: "a * b + c - d, with it", value: chained(million, "chained_three"), colour: 2),
  Bar(name: "by hand on Nimony: one loop for a + b * c", value: at("loops", "C, by Nimony", million, "one_loop"), colour: 1)],
  "nanoseconds an item, a million float64, C by Nimony",
  "Bar chart: Nimony's avoidtemps plugin on three expressions, with and without, in nanoseconds an item"),
  &"**`avoidtemps` on the toy vectors.** Where it applies it takes away {savedTwo}% of the time of two operations and {savedThree}% of three. It lands where the third bar of the first chart is: no temporary, still one walk for each operation.")

nbText: &"""
### Why it cannot go on `Array`

The plugin's description opens with its condition: it is for "value types with in-place
arithmetic", and attaching it "is a promise by the type's author" that `x op y` means
*copy `x`, then `op=` in place*. The first line it writes, `var e = a`, has to be a copy.

For nimarray's `Array` it is not. `b = a` shares the numbers
([decision 0014](../../decisions/)), and an `Array` is a reference
([decision 0023](../../decisions/)). To see what the plugin does with such a type, two
more toys carry it: `Shared`, a reference, and `Handle`, an object that holds a reference to
its numbers. In both, `x = y` copies nothing, and `+` and `*` make new numbers, as
nimarray's do. Then `let e = b * c + a`, with `b` full of 2 before:

| the type | `e` | `b` afterwards |
|---|---:|---:|
| `Shared`, a reference | {ns(sharing["reference"]["e"].getFloat)} | {ns(sharing["reference"]["b_after"].getFloat)} |
| `Handle`, an object holding a reference | {ns(sharing["handle"]["e"].getFloat)} | {ns(sharing["handle"]["b_after"].getFloat)} |

On the reference, the plugin at the pin rewrites nothing: the answer is right and nothing is
saved. On the object that holds a reference it rewrites, `var e = b` shares `b`'s numbers,
and `e *= c` then multiplies `b` itself: the answer is right and **`b` has been overwritten**.
No error, no warning: the promise was broken by the type, not by the plugin.

So `avoidtemps` as it is cannot serve `Array`. What it shows is the right shape for Nimony:
a plugin on the type sees the whole expression before it is run. One for arrays would have
to start from a new array instead of a copy (`e = b * c` as a new array, then `e += a` in
place), which is safe when sharing is the rule, and needs a `+=` that really is in place.
"""

nbText: &"""
## What was checked, and what was not

- Checked: every timing is in `measured.json` with the machine and the tools. Every way of
  computing gives the numbers of the loop by hand, compared before it is timed. The counts
  of copies are counted by the program, with every operand used again afterwards (an operand
  that is not used again is moved, not copied, and the count would be lower). The loops by
  hand ran on Nim 2, on Nimony and on JavaScript.
- One machine, a virtual one, not quiet. Read the ratios. The fresh memory of a million
  floats is the most machine-dependent number here: another system hands out pages
  differently.
- Only float64, one dimension, arrays that lie in memory in order, and two expressions.
  Nothing on views, on broadcasting or on mixed dtypes, where a joined loop is harder to
  write.
- nimarray itself was not timed on Nimony, only the loops by hand and the toy vectors. Only
  Chromium was tried in the browser, and the profile was taken in Node.
- Not diagnosed: why nimarray's expression costs more than twice one operation, and why the
  plugin leaves a type that is a reference alone.
- The three toys are toys: no dtypes, no shapes, no failures.

## What this taught nimarray

Nothing changes in the library in this pull request: a thread is opening the set of
backends, and this post only measures. What it found is added to the step
[Faster loops, and what is left](../../roadmap/), in this order of what a million items
gain for the work it takes:

1. **Write over a temporary that nobody else holds**, as NumPy does. By hand it takes
   `a + b * c` from {ns(twoLoopsC)} to {ns(at("loops", "C", million, "two_loops_in_place"))}
   ns an item, most of the way to the one loop, and it needs no new idea in the backends:
   one request that writes its answer over one of its operands. The hard part is knowing
   that nobody else holds the temporary. On Nimony a plugin on the type can see it in the
   program's text; on Nim 2 the module that already looks at the text of the brackets
   (`compat/syntax.nim`) could.
2. **Make `+=` in place.** It is the same request, asked for by the user.
3. **Blocks of 1024 items**, for the backend that records. They bring a recorded expression
   to the time of the loop by hand without a compiler. It is what the tape could become,
   and a reason to keep a backend that records.
4. **One loop written when the program is compiled** gains nothing over the blocks on a
   million items here. It is the last to try, not the first.

And three findings that are not about temporaries:

- **On ten items the cost is the operation**, about
  {ns((at("library", "C", ten, "expression") - at("library", "C", ten, "one_operation")) * 10.0)}
  ns each on C. Small arrays need a cheaper array before they need fewer temporaries.
- **In a browser the cost is the loop** of an operation, then the new arrays.
- **On JavaScript, `result = newSeq[T](n)` copies the seq it has just made.** The library's
  JavaScript has that form in 19 places. `newSeq(result, n)` does not copy. The page
  [Nim 2 and Nimony](../../two-compilers/) has it as a new row.

`avoidtemps` stays out: it is for values, and an `Array` shares. No decision changes.

Three side quests are proposed, added to the list of the [side quests](../../side-quests/):

- **A plugin that knows arrays.** `avoidtemps` rewritten as a toy for a type that shares:
  the first operation makes the new array, the others write over it. On Nimony, with the
  toy vectors of this post, and a count of what it saves on the 34 formulas of
  [How array formulas are written](../how-array-formulas-are-written/).
- **Where does a new array's time go?** Asking for 8 MB costs a quarter of the one loop
  here. Follow one request for memory down to the system: the pages, the zeros, what Nim's
  allocator keeps and gives back, and what a pool of buffers would save, on C and in a
  browser.
- **The price of a small array.** What an `Array` of ten items is made of, piece by piece,
  timed: the four pieces of memory, the dtype, the shape, the choice of the backend. And
  how small a NumPy array, a Julia one and a C++ one are.

## Sources

- Andreas Rumpf, [`lib/std/deps/avoidtemps.nim`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/deps/avoidtemps.nim)
  in Nimony at the pin, MIT: its description is quoted, and the plugin was run as it is.
  [`lib/std/vectors.nim`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/vectors.nim)
  for how a type carries it.
- NumPy, [release notes of 1.13.0](https://numpy.org/doc/stable/release/1.13.0-notes.html),
  the section *Temporary elision*, quoted. NumPy {target("library", "NumPy")["target"].getStr.split(" ")[1]}
  was asked directly (`numpy_temps.py`); that its numbers here come from that elision is
  this post's reading of them, not something that was traced inside NumPy.
- [NumExpr](https://github.com/pydata/numexpr), its README (*How NumExpr achieves high
  performance*), quoted, and `numexpr/numexpr_config.hpp` for the size of a block. NumExpr
  itself was not run.
- This repository: [Why arrays?](../why-arrays/), which proposed the question;
  [Are smaller strides faster?](../are-smaller-strides-faster/) for the way of timing;
  [Operators and brackets](../operators-and-brackets/) for `+=`;
  [How NumPy started](../how-numpy-started/) for small arrays.
"""

nbSave
