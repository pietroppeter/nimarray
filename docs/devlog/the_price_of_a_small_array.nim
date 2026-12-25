## devlog: 25 Dec 2026 I perf.4 | The price of a small array | Adding ten numbers to ten numbers takes nimarray seventy times what the loop takes. The array is taken apart, each piece is timed, and a change of twenty lines makes a browser five times faster.
## kind: performance
import std/[strutils, strformat, os, json, math, algorithm]
import nimib
import ../blocks
import nimarray
import data/what_does_a_plus_b_times_c_cost/chart
import data/the_price_of_a_small_array/pieces

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "the_price_of_a_small_array"
let m = parseJson(readFile(here / "measured.json"))

proc num(j: JsonNode): float = j.getFloat
proc ns(x: float): string =
  ## Nanoseconds for a reader: one decimal under ten, none above.
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc times(slow, fast: float): string =
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)
proc less(before, after: float): string = $int(round((1.0 - after / before) * 100.0)) & "%"
proc rung(target, name: string): float = num(m[target]["rungs"][name])
proc op(target, name: string): float = num(m[target]["operations"][name])
proc pieces(name: string): int = m["pieces"]["operations"][name].getInt
proc median(target, name: string): float =
  ## The median of the twelve turns of versions.nim.
  var turns: seq[float]
  for t in m["versions"][target][name]: turns.add num(t)
  sort turns
  (turns[(turns.len - 1) div 2] + turns[turns.len div 2]) / 2.0
proc steps(name: string): int = m["instructions"][name].getInt

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, as it is in the repository: up to the
  ## next blank line that is followed by a line without indentation.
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
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

type Library = object
  ## A library in the table of sizes: its name, and its nanoseconds by size.
  name: string
  row: JsonNode
proc prefixed(target, prefix: string): JsonNode =
  ## The sizes of bench.nim are named `nimarray 10`, `hand 10`.
  result = newJObject()
  for key, value in m[target]["sizes"]:
    if key.startsWith(prefix & " "): result[key[prefix.len + 1 .. ^1]] = value
proc half(row: JsonNode): int =
  ## Where half of the time is arithmetic: the time of an array of one item, over the time of one item more.
  let start = num(row["1"])
  let each = (num(row["1000"]) - start) / 999.0
  int(round(start / each))

let
  loop = rung("c", "loop")
  library = rung("c", "library")
  mine = prefixed("c", "nimarray")
  cToday = median("C", "today")
  cCheaper = median("C", "cheaper")
  webToday = median("browser", "today")
  webCheaper = median("browser", "cheaper")
  nyToday = median("Nimony", "today")
  nyCheaper = median("Nimony", "cheaper")
  numpyTen = num(m["numpy"]["sizes"]["10"])
  bytes = m["pieces"]["bytes"]["10"].getInt
  cheaperPieces = m["pieces_cheaper"]["operations"]["a + b"].getInt

nbNote(&"""
- **Ten additions take {ns(loop)} ns, and `a + b` takes {ns(library)}.** For ten items,
  {less(library, loop)} of the time of an addition in nimarray, on C, is not adding. NumPy, called
  from Python, takes {ns(numpyTen)}; C++'s xtensor, whose shapes are as free as ours, {ns(num(m["cpp"]["xarray"]["10"]))}.
- **An array is six pieces of memory, not four**, as we had written until now, and `a + b` asks for
  {pieces("a + b")}: three are copies that nothing needs.
- **Those copies are recent.** They came with the step that taught an answer to lie in memory as its
  arguments do, and made a small addition {times(cToday, median("C", "before the memory order"))} times as slow. No test looks at time, so nobody saw it.
- **In a browser the price is one object.** `a + b` takes {ns(rung("browser", "library"))} ns there. The
  largest part is Nim's JavaScript copying the small object that says how to walk the
  array, field by field.
- **About twenty lines give much of it back.** Tried on a copy of the library: {times(webToday, webCheaper)} times
  faster in a browser, {less(cToday, cCheaper)} less time on C, {less(nyToday, nyCheaper)} less on Nimony, and every test
  passes. It is left, as a patch, to the step that makes loops fast.
""", nkDone, "What was found")

nbText: """
## The question

Most of what is written about fast arrays is about large ones. But a point is three numbers, a
colour is three or four, and a row of a small table is ten. A program that works on such things one
at a time calls the library thousands of times, and each call adds almost nothing. It is not a
detail: [How NumPy started](../how-numpy-started/) tells how numarray, fast on large arrays,
was slow on small ones, and SciPy stayed away from it.

The post [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) found that one operation
of nimarray has a price that does not depend on what it computes. This one asks where that price goes.
"""

nbCode:
  let a = asarray(@[1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0])
  let b = asarray(@[10.0, 9.0, 8.0, 7.0, 6.0, 5.0, 4.0, 3.0, 2.0, 1.0])
  echo a + b

nbText: """
## How small is small?

One addition, from one item to a thousand, in nimarray, in NumPy, in Julia and in two C++
libraries. Every one of them makes a new array for its answer. *By hand* is a loop in Nim over plain
`seq`s, which makes a new `seq`.
"""

block:
  let rows = @[
    Library(name: "by hand, a `seq`", row: prefixed("c", "hand")),
    Library(name: "C++, Eigen", row: m["cpp"]["eigen"]),
    Library(name: "C++, `xtensor`", row: m["cpp"]["xtensor"]),
    Library(name: "Julia, `Vector`", row: m["julia"]["sizes"]),
    Library(name: "C++, `xarray`", row: m["cpp"]["xarray"]),
    Library(name: "**nimarray**", row: mine),
    Library(name: "NumPy", row: m["numpy"]["sizes"])]
  var table = "| `a + b`, ns | 1 | 10 | 100 | 1000 | half at |\n|---|---:|---:|---:|---:|---:|\n"
  for r in rows:
    table.add "| " & r.name
    for n in ["1", "10", "100", "1000"]: table.add " | " & ns(num(r.row[n]))
    table.add " | " & $half(r.row) & " |\n"
  nbText: table

nbText: &"""
Read a row from the left. nimarray takes {ns(num(mine["1"]))} ns for **one** item and
{ns(num(mine["10"]))} for ten: up to some tens of items, the numbers are free and the array is all there
is to pay for. NumPy is the same, and higher; about {ns(op("numpy", "an empty call"))} ns of it is Python calling
an empty function, which its timing cannot avoid.

The last column, *half at*, is the length at which half of the time is arithmetic and the other
half is getting ready: the time for one item divided by the time each further item adds.
nimarray has to be given about {half(mine)} items to get there. (A low number is not a medal by
itself. A library with slow loops has one too. Read it beside the times.)

What the fast ones do differently is known **before the program runs**:

- Eigen knows the dtype and that the array is a row. The program only has to find its length.
- xtensor has two arrays. `xtensor` knows its dtype and how many axes it has; `xarray` finds the number of axes when the
  program runs. That one freedom takes a ten-item addition from {ns(num(m["cpp"]["xtensor"]["10"]))} ns to {ns(num(m["cpp"]["xarray"]["10"]))}.
- When even the length is in the type, there is no memory to ask for at all: ten items take
  {ns(num(m["cpp"]["eigen_fixed"]["10"]))} ns in Eigen, and {ns(num(m["julia"]["tuple"]["10"]))} as a tuple in Julia.

nimarray finds the dtype, the shape and the backend when the program runs, by choice (decisions
[0011 and 0015](../../decisions/)). `xarray` is the closest relative in the table, though it too
knows its dtype. It shows that such an array does not have to cost {ns(library)} ns.

## What an array is made of

Every piece of memory a program asks for has to be found, written, and given back. So the first
thing to count is pieces. Nim counts them when asked to (`-d:nimAllocStats`): `a + b` asks for {pieces("a + b")}.
"""

nbSvg(piecesOfASum("The nine pieces of memory of one addition in nimarray: Array, CpuArray, shape, strides, Buffer and the numbers are the answer; a copy of the shape and of two strides are thrown away"),
  &"**What `a + b` asks for, for ten float64.** The numbers are one piece of nine, in purple. A box points at the boxes one step further in below it. The last three are gone by the time the answer is handed back.")

nbHowMade """
How many pieces there are was counted by Nim (`-d:nimAllocStats`). What each of them is, the drawing has as a list written by hand: a number, how far inside it is, a name and what it holds.
""" & codeOf("pieces.nim", "row", "piecesOfASum") & """

**References**

- How an array is made: `src/nimarray/backends/cpu.nim`, explained in [The reference CPU backend](../the-reference-cpu-backend/).
- NumPy's three pieces: [`ctors.c`](https://github.com/numpy/numpy/blob/v2.5.0/numpy/_core/src/multiarray/ctors.c) and [`alloc.c`](https://github.com/numpy/numpy/blob/v2.5.0/numpy/_core/src/multiarray/alloc.c).
"""

nbText: &"""
The numbers take 80 bytes and the whole array {bytes}. NumPy's array of the same ten numbers takes
{m["numpy"]["bytes"]["10"].getInt}, and Julia's {m["julia"]["bytes"]["10"].getInt}. Until now our notes said that an
array is four pieces. They forgot the `Array` around the backend's own array, and the `Buffer`
around the numbers.

NumPy has three pieces: the object, one block that holds both the shape and the strides, and the numbers.
And it rarely asks the system for the last two: freed small blocks are kept in a drawer, seven
of each size, and handed out again (*"very simplistic small memory block cache"*, says the comment
in its source).

## A ladder, from the loop to the library

To put a time on each piece, the post's folder has a toy that starts from the loop and adds one
thing at a time, each written as the library writes it. The first two rungs:
"""

nbText: code("ladder.nim", "proc loopInto", "proc newNumbers")

nbText: """
And the fifth and the sixth, where the array has everything a program sees, and then the three copies are made:
"""

nbText: code("ladder.nim", "proc withBackend", "proc copied", "proc withCopies")

const rungs = [
  ("loop", "the loop, into numbers that are there"), ("numbers", "+ a new row of numbers"),
  ("dtype", "+ a buffer that knows its dtype"), ("shape", "+ an array with a shape and strides"),
  ("backend", "+ the array a program holds"), ("copies", "+ three copies, for the walk"),
  ("walk", "+ the walk, written down in an object"), ("library", "nimarray itself: a + b")]
proc ladderChart(target, where: string): string =
  var bars: seq[Bar]
  for k, (key, name) in rungs:
    bars.add Bar(name: name, value: rung(target, key), colour: (if key == "library": 2 elif key in ["copies", "walk"]: 0 else: 1))
  barChart(bars, "nanoseconds for one a + b, ten float64, " & where,
    "Bar chart: the time of adding ten numbers, from the loop by hand to nimarray, one piece more at each bar, " & where)

nbSvg(ladderChart("c", "on C"),
  &"**The ladder on C.** Each bar is the one above it with one thing more. Purple bars are what is spent on getting ready to walk; the last bar is the library. The step from one bar to the next is what that thing costs.")

nbText: &"""
What each step of the ladder adds, on C:

- **New numbers**: {ns(rung("c", "numbers") - rung("c", "loop"))} ns. One piece of memory, filled with zeros.
- **The dtype**: {ns(rung("c", "dtype") - rung("c", "numbers"))} ns, for one piece more and choosing the loop. Asking what the
  dtype is costs next to nothing. That was the fear behind a dtype that is only known when the program runs, and it is not where the time goes.
- **The shape and the strides**: {ns(rung("c", "shape") - rung("c", "dtype"))} ns for three pieces.
- **The backend**: {ns(rung("c", "backend") - rung("c", "shape"))} ns for one piece. The choice of a backend is a
  comparison; the box around the array is what is paid for.
- **The three copies**: {ns(rung("c", "copies") - rung("c", "backend"))} ns.
- **The walk**: {ns(rung("c", "walk") - rung("c", "copies"))} ns. The library writes down how to visit the items in
  a small object with four lists in it. For one straight row all four stay empty, and the object is made twice.
- **What is left**: {ns(rung("c", "library") - rung("c", "walk"))} ns. The toy knows one operation and two dtypes. The
  library looks up whether the operation exists for the dtype, asks in which order the axes lie, and
  passes through five procedures between `+` and the loop. It was not split further.

So the array that has everything a program sees costs {ns(rung("c", "backend"))} ns, and getting ready to
walk it costs more than that again.

## The copies nobody asked for

The three copies have a date. The step [What the formulas waited for](../what-the-formulas-waited-for/)
taught a new array to lie in memory in the order of its arguments, as NumPy's does: adding two
transposed arrays became almost three times faster. To walk in another order, the shape and the
strides are first put in that order:

```nim
walk2(w, reordered(a.shape, order), reordered(a.strides, order), a.offset,
      reordered(b.strides, order), b.offset)
```

When there is nothing to reorder, which is nearly always, `reordered` begins with
`if order.len == 0: return s`. It reads as *do nothing*. For a `seq` in Nim it means *hand back a
copy*. Three calls, three copies.

| `a + b` on ten items, C | ns | instructions |
|---|---:|---:|
| before that step | {ns(median("C", "before the memory order"))} | {steps("before the memory order")} |
| today | {ns(cToday)} | {steps("today")} |

(Two more steps were merged between the two, and they are in the difference. Counted right after the
first one, nearly all of the new instructions were already there.)
The step was right to do what it did, and it asked, on the roadmap, for exactly this measurement. But
the tests check values, and no run of them would have said a word.

## In a browser, it is one object

The same ladder, compiled with `nim js`, in Chromium:
"""

nbSvg(ladderChart("browser", "in a browser"),
  &"**The ladder in a browser.** Everything up to the copies takes {ns(rung(\"browser\", \"copies\"))} ns. Writing the walk down in an object multiplies it by {times(rung(\"browser\", \"walk\"), rung(\"browser\", \"copies\"))}.")

nbText: &"""
On C the walk is a step like the others. Here it is {less(rung("browser", "library"), rung("browser", "library") - (rung("browser", "walk") - rung("browser", "copies")))} of
the time of `a + b`. The source is innocent:

```nim
result = Walk(outer: @[], sx: @[], sy: @[], index: @[], i: xo, j: yo, n: 1, ...)
```

and this is what `nim js` makes of it (with the names shortened):

```js
result = nimCopy(result, {{outer: [], sx: [], sy: [], index: [], i: xo, j: yo, n: 1, ...}}, NTI_Walk);
```

A new object is made, and then it is **copied**: `nimCopy` reads a description of the type, and goes through
the object field by field, four empty lists included. A profile in Node says that about 70% of the time of a
small addition is spent in `nimCopy` and the function under it. It is the trap that
[What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) found for a `seq` on its way out of a
procedure, met again with an object. An object behind a `ref` is not copied, which is
why the arrays themselves do not pay for it.

One more victim: reading a single number, `item(a, [3])`, takes {ns(op("c", "item(a, [3])"))} ns on C and
{ns(op("browser", "item(a, [3])"))} in a browser. The number travels in a `Scalar`, a small object, and `nimCopy` runs five times before it arrives.

## Everything else costs the same, or twice

Addition is not special. Other things a program does with an array of ten items:
"""

block:
  var table = "| | nimarray, C | pieces | NumPy | nimarray, browser |\n|---|---:|---:|---:|---:|\n"
  for name in ["a + b", "-a", "a < b", "a + 1.0", "a + one", "a + i", "t += a", "sum(a)", "a[2 .. 5]", "a[3]",
               "item(a, [3])", "reshape(a, [2, 5])", "asarray(x)"]:
    let numpy = (if m["numpy"]["operations"].hasKey(name): ns(op("numpy", name)) else: "")
    table.add "| `" & name & "` | " & ns(op("c", name)) & " | " & $pieces(name) & " | " & numpy & " | " & ns(op("browser", name)) & " |\n"
  nbText: "Nanoseconds. `one` is an array of one item, `i` an array of int32, `x` a `seq` (a list in Python).\n\n" & table

nbText: &"""
- **A plain number costs an array.** `a + 1.0` makes a whole array to hold `1.0`, then broadcasts it:
  {pieces("a + 1.0")} pieces, {times(op("c", "a + 1.0"), op("c", "a + b"))} times `a + b`. It is the most common thing written in a formula.
- **A view is not free.** `a[2 .. 5]` copies no number, and takes {ns(op("c", "a[2 .. 5]"))} ns and {pieces("a[2 .. 5]")} pieces. NumPy takes {ns(op("numpy", "a[2 .. 5]"))}.
  This row and `a[3]` are the two where NumPy, Python included, is clearly faster.
- **`t += a` is slower than `a + b`**, although it needs no new array: it makes one and copies it over `t`, as the
  step [No temporaries](../../roadmap/) already knows.

## Twenty lines, tried on a copy

A side quest does not change the library. It can try a change on a copy, and `cheaper.patch` in the post's
folder is one. It does three things:

1. when there is nothing to reorder, it hands over the shape and the strides as they are;
2. it fills the `Walk` that is already there, field by field, instead of making another;
3. for one axis it does not ask in which order the axes lie.

The heart of it:

```nim
var order: seq[int] = @[]
if a.shape.len > 1: order = memoryOrder(a.shape, [a.strides, b.strides])   # one axis has one order
if order.len == 0: walk2(w, a.shape, a.strides, a.offset, b.strides, b.offset)
else: walk2(w, reordered(a.shape, order), ...)
```
"""

nbSvg(barChart(@[
  Bar(name: "browser, today", value: webToday, colour: 0),
  Bar(name: "browser, with the patch", value: webCheaper, colour: 2),
  Bar(name: "C, today", value: cToday, colour: 0),
  Bar(name: "C, with the patch", value: cCheaper, colour: 2),
  Bar(name: "C by Nimony, today", value: nyToday, colour: 0),
  Bar(name: "C by Nimony, with the patch", value: nyCheaper, colour: 2)],
  "nanoseconds for one a + b, ten float64",
  "Bar chart: one addition of ten numbers in a browser, on C and on C by Nimony, today and with the patch"),
  &"**The patch.** In a browser one addition goes from {ns(webToday)} to {ns(webCheaper)} ns. On C, where the copies were a smaller part, from {ns(cToday)} to {ns(cCheaper)}, and `a + b` asks for {cheaperPieces} pieces instead of {pieces(\"a + b\")}.")

nbText: &"""
The library's tests pass with it on Nim, on Nimony and on JavaScript.

Three options of the compiler were tried too. They change no code, and what they save was read in instructions, which are counted,
not timed: `-d:lto`, which lets gcc see all the modules together, takes a small addition from {steps("today")} to {steps("today, lto")} instructions ({less(float(steps("today")), float(steps("today, lto")))} less), and
together with the patch to {steps("cheaper, lto")}. `--cc:clang` changes little ({steps("today, clang")}). `-d:useMalloc`, which asks C for memory instead of Nim's own allocator, makes it worse ({steps("today, malloc")}).

## Further down

After the patch, {cheaperPieces} pieces are left, and they are the array. To go lower the array itself has to change, so
the ladder has two more toys. In the first, the shape and the strides live **inside** the array, with room for
four axes. In the second, the `Array` and the backend's array are also **one object**.
"""

nbSvg(barChart(@[
  Bar(name: "as today: six pieces", value: rung("c", "backend"), colour: 0),
  Bar(name: "shape and strides inside: four pieces", value: rung("c", "shape_inside"), colour: 2),
  Bar(name: "and one object: three pieces", value: rung("c", "one_object"), colour: 2),
  Bar(name: "C++'s xarray, for comparison", value: num(m["cpp"]["xarray"]["10"]), colour: 1)],
  "nanoseconds for one a + b, ten float64, toys on C",
  "Bar chart: the toy array with six, four and three pieces of memory, beside xarray"),
  &"**Fewer pieces, on C.** The toys leave out the library's checks and its walk, so compare them with each other. Moving the shape and the strides inside is most of the gain.")

nbText: &"""
Three pieces, {ns(rung("c", "one_object"))} ns: what `xarray` takes. But it is a gain on C only. In a browser the array with everything inside is
**slower** than today's ({ns(rung("browser", "shape_inside"))} ns against {ns(rung("browser", "backend"))}), probably because a small fixed array inside an object is one more thing to copy.
The first of the two is also the cheap one to try, since a backend keeps its shape as it likes and nothing outside would see it. The second
would change what a backend is.

## What was checked, and what was not

- Checked: every way of adding gives the numbers of the loop. The pieces and the
  instructions are counts, the same on every run. The patch passed the library's tests on the three targets.
- The library measured is the one of commit {m["commits"]["now"].getStr}. Since then it has grown.
- The times come from one virtual machine that is not quiet: for seconds at a time everything takes one
  and a half times as long. A ladder time is the smallest of three runs; the comparison with
  the patch is the median of twelve turns, taken alternately. Distrust a difference smaller than a tenth.
- The C++ is compiled by g++ with `-O3` for any x86-64 processor; Julia compiles for the machine it runs on. NumPy
  runs in Python and the others do not. The table says how much each call costs its user, not whose loops are better.
- Only one row of float64 for the ladder. With two axes the question about their order is asked, and the patch helps less; that was not timed.
- Not tried: Julia's StaticArrays; an array of nimarray whose length is in its type.

"""

nbFold "How it was measured":
  nbText: &"""
`measure.py` in the post's folder builds everything and writes `measured.json`, which this page reads; nothing is timed when the page is built.
The ladder is in `ladder.nim`, and `bench.nim` times it and the library, with the clock of the earlier post: the work is repeated for at least 20 ms, the clock is read
once for hundreds of runs, and the fastest of eleven rounds is kept. `versions.nim` is one addition, compiled with each version of the library. The instructions were counted by valgrind's callgrind.
The other libraries are timed the same way by `small_numpy.py`, `small_julia.jl` and `small_cpp.cpp`.

Machine: {m["machine"].getStr}. {m["tools"].getStr}, {m["julia"]["target"].getStr}, {m["numpy"]["target"].getStr}.
"""

nbText: &"""
## What this taught nimarray

Nothing changes in `src/` here. The findings are in the [roadmap](../../roadmap/):

1. **Faster loops** starts with the patch: the smallest change here, and the largest gain. Then, in the order
   of what they would save: a plain number beside an array without making an array of it; the shape and the strides inside the
   CPU backend's array; a view and a reshape with fewer pieces. In a browser, no `Walk` and no
   `Scalar` that is copied on its way.
2. **It also gets a guard.** The copies came in unseen, and would again. Pieces of memory are a count, the
   same on every machine, so a test can hold them: *`a + b` on one row asks for no more than so many*. It costs CI next to nothing
   and says what a timing on a shared runner never could.
3. **For the side quests**: on a machine that is not quiet, a count (pieces, instructions) is worth having beside every time. In this
   post the count is what showed that a first measurement of the patch was wrong. The [guidelines](../../side-quests/) say so now.
4. **An array is six pieces**, and the roadmap no longer says four.

Two side quests are proposed:

- **Many small arrays, or one large?** A thousand points as a thousand arrays of three numbers, and as one array of a thousand
  rows. The same small simulation written both ways, and timed: the best answer to the price of a small array may be not to make one.
- **A drawer for small blocks.** NumPy keeps freed blocks in a drawer, seven of each size. Build the same as a toy in Nim, and see what it saves
  beside Nim's own allocator.

## Sources

- NumPy 2.5.0's source: [`alloc.c`](https://github.com/numpy/numpy/blob/v2.5.0/numpy/_core/src/multiarray/alloc.c) for the drawer of small
  blocks, quoted, and [`ctors.c`](https://github.com/numpy/numpy/blob/v2.5.0/numpy/_core/src/multiarray/ctors.c), where the shape and the strides
  are asked for in one block.
- [Eigen](https://eigen.tuxfamily.org/) 5.0.1, [xtensor](https://github.com/xtensor-stack/xtensor) 0.28.0 and [Julia](https://julialang.org/) 1.13.4 were
  timed as packaged by [conda-forge](https://conda-forge.org/).
- This repository: [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) for the question, the clock and the chart;
  [What the formulas waited for](../what-the-formulas-waited-for/) for the memory order.
"""

nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/timing.nim", "the clock, from an earlier post")
nbSave
