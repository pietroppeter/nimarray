## devlog: 25 Dec 2026 AN perf.11 | The slow loops, one reason each | Rounding is 20 times faster, a sum of float32 7 times, repeating items 9 times, with the same bits as before. Six reasons why a plain loop is slow, and what each took to mend.
## kind: performance
import std/[json, math, strformat]
import nimib
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("tools/bench/run.py", "What builds and runs the programs, and compares the answers.")
nb.builtWith("docs/benchmarks.nim", "What reads a run and draws it.")

const
  here = docsDir / "devlog" / "data" / "the_slow_loops"
  million = 1_000_000
let before = readBench(here / "before.json")
let after = readBench(here / "after.json")
let tries = parseFile(here / "tried.json")

proc t(b: Bench; group, name: string; n = million; program = "nim"): string = short(b.ns(program, group, name, n))
proc r(b: Bench; group, name: string; n = million; program = "nim"): string = short(b.ratio(group, name, n, program))
proc gain(group, name: string; n = million; program = "nim"): string = short(before.ns(program, group, name, n) / after.ns(program, group, name, n))
proc counts(b: Bench; n: int): string = &"{b.count(n, vFaster)} · {b.count(n, vEven)} · {b.count(n, vSlower)}"
proc typical(b: Bench; n: int): string = short(benchmarks.typical(b, n))
proc tried(what, compiler, which: string): string = short(tries[what][compiler][which].getFloat)

nbNote(&"""
- **On a million items the typical operation took {typical(before, million)} times NumPy's time, and takes {typical(after, million)} now**, on the cloud machine. {before.count(million, vSlower)} of the operations were slower than NumPy, and {after.count(million, vSlower)} are.
- **`round` is {gain("elementwise", "round(s)")} times faster, `repeat` {gain("making", "repeat(a, 3)")}, `conj` {gain("dtypes", "complex128: conj(z)")}, `copysign` {gain("elementwise", "copysign(a, s)")}, a sum of `float32` {gain("dtypes", "float32: sum(f)")}**, and one word did the last.
- **Not one bit of an answer changed**: every test passes on Nim, Nimony and JavaScript, and on the Arraymancer backend.
- **The reasons are six**, and none is about clever code: a call in the loop, a choice in the loop, one item waiting for another, reading on when the answer is known, making a list to throw away, and a C compiler that does not see bytes in a bool.
- **`max` and `min` stay as they were.** The loop that is faster with Apple's kind of compiler is slower with gcc.
""", nkDone, "What we found")

nbText: &"""
The [first run of the benchmark](../as-fast-as-numpy/) found operations that were slow with no good reason, and the [run on a Mac](../two-machines-one-benchmark/) found most of them slow there too. This step went through them. Nothing is borrowed, and no
program needs an edit. This is why each was slow.

The times are nanoseconds an item, for a million items unless it says otherwise, on Nim 2 with gcc.

## The two pictures

Each tile is an operation on a million items, by its time beside NumPy's: on the left nimarray is faster.
"""
nbSvg(tiles(before, million), &"**Before**: {before.count(million, vFaster)} faster than NumPy, {before.count(million, vEven)} even, {before.count(million, vSlower)} slower.")
nbSvg(tiles(after, million), &"**After**: {after.count(million, vFaster)} faster, {after.count(million, vEven)} even, {after.count(million, vSlower)} slower.")
nbHowMade: """
Each operation falls in a column by its time over NumPy's; a column is a factor of the square root of two. It is the drawing of the page *Benchmark*, asked for two runs on the same machine.
""" & codeOf("docs/benchmarks.nim", "tiles")

nbText: &"""
Faster · even · slower than NumPy, and the typical time beside NumPy's:

| | before | after |
|---|---|---|
| 10 items | {counts(before, 10)}, × {typical(before, 10)} | {counts(after, 10)}, × {typical(after, 10)} |
| 1,000 | {counts(before, 1000)}, × {typical(before, 1000)} | {counts(after, 1000)}, × {typical(after, 1000)} |
| a million | {counts(before, million)}, × {typical(before, million)} | {counts(after, million)}, × {typical(after, million)} |

## A call in the loop

A processor can add four `float32` at a time, if the C compiler writes the loop so. It does when it can see all that happens to an item. Every `float32` answer passes through this small procedure, which rounds it:

```nim
proc single*(x: float): float32 =
  when defined(js): result = float32(fround(x))
  else: result = float32(x)
```

Nim writes each module into a C file of its own, and the C compiler reads one file at a time. In the file with the loops it saw only the name of `single`, so it wrote a call, for each number, one at a time. `{{.inline.}}` puts
the procedure into every file that uses it. That is the whole change:

| `float32` | before | after | NumPy |
|---|---:|---:|---:|
""" & (block:
  var rows = ""
  for name in ["float32: f + g", "float32: f / g", "float32: sum(f)", "float32: sqrt(f)", "float64 to float32"]:
    rows.add &"| `{name}` | " & t(before, "dtypes", name) & " | " & t(after, "dtypes", name) & " | " & t(after, "dtypes", name, program = "numpy") & " |\n"
  rows) & &"""

The matrix product of two `float32` tables of side 400 went from {t(before, "product", "float32: matmul(f, f)", 400)} to {t(after, "product", "float32: matmul(f, f)", 400)} ns for each multiplication and addition. Nimony never had this problem, and its times did not move.

## A choice in the loop

NumPy rounds a half to the even neighbour: 0.5 becomes 0, 1.5 becomes 2, 2.5 becomes 2. We did it as one would explain it: find the whole number below, look at the rest, and if it is exactly a half ask whether the number below is even. A
processor guesses the answer of each question before it has it, to go on meanwhile. On random numbers it guesses wrong half of the time, and starts again.

The same can be said without a question. A `float64` has 53 binary digits. From 2 to the 52 on, all of them are taken by the whole part, and none is left for a fraction. So add that number, and the fraction has to go: the
processor rounds the sum by its own rule, which is the half to the even one. Take the number away again, and what is left is the whole number.
"""
nbCode:
  let big = 4503599627370496.0             # 2 to the 52
  for x in [0.5, 1.5, 2.5, 2.4, 1234.75]:
    echo x, " becomes ", (x + big) - big
nbText: """
Around it we need only the size of the number and its sign, which on C are one bit to put aside and to put back. A number that is already past that size has no fraction and stays as it is.

""" & codeOf("src/nimarray/kernels.nim", "roundHalfEven") & &"""

Two additions and nothing to guess, for as many numbers at a time as the processor holds. `copysign` and `signbit` asked such questions about the sign, a zero's included, and `conj` chose the operation again for every number.

| | before | after | NumPy |
|---|---:|---:|---:|
""" & (block:
  var rows = ""
  for (group, name) in {"elementwise": "round(s)", "elementwise": "copysign(a, s)", "comparisons": "signbit(s)", "comparisons": "isinf(a)", "dtypes": "complex128: conj(z)"}:
    rows.add &"| `{name}` | " & t(before, group, name) & " | " & t(after, group, name) & " | " & t(after, group, name, program = "numpy") & " |\n"
  rows) & &"""

## One item waiting for another

`ones` and `full` wrote the first number and then copied each item from the one before:

```nim
move(k, k - 1)      # item k is item k - 1
```

That reads well, and one loop served every dtype. But no item can be written before the one before it is back from memory, so they go in single file. Now the number is held beside the loop, and every place gets it:

""" & codeOf("src/nimarray/backends/cpu.nim", "spread") & &"""

`ones(n)` went from {t(before, "making", "ones(n)")} ns to {t(after, "making", "ones(n)")}; in NumPy it takes {t(after, "making", "ones(n)", program = "numpy")}.

## Reading on, one by one

`any` asks whether one of the items is true. We went through all of them, one at a time, even after a yes. To stop at the first yes means a question for each item, and a loop with a way out in the middle is one that a C compiler does not
do many items at a time. So there are blocks: 128 items are asked without stopping, those that say yes are counted in a byte, and between two blocks we look at the count. A byte holds up to 255, so a block of 128 cannot overflow it, and
a processor adds sixteen bytes at a time.

| | before | after | NumPy |
|---|---:|---:|---:|
""" & (block:
  var rows = ""
  for name in ["any(no)", "all(yes)", "countNonzero(m)"]:
    rows.add &"| `{name}` | " & t(before, "reductions", name) & " | " & t(after, "reductions", name) & " | " & t(after, "reductions", name, program = "numpy") & " |\n"
  rows) & &"""

These are the worst case, where the answer comes only at the end. When the first item answers, the rest is no longer read. NumPy's `any` and `all` are still five times faster here, and we did not look for the reason.

## A bool that gcc does not know

`not m` has a loop with nothing in it but a `not`, and yet it took {t(before, "comparisons", "logicalNot(m)")} ns an item. A bool in C is a byte that may only be 0 or 1. gcc 13 does not turn bools around many at a time, in any of the nine ways of writing it that we
tried. Told that the same memory holds bytes, it does: `1 - x`. It takes {t(after, "comparisons", "logicalNot(m)")} ns now. For the same reason `all` counts the items that are true, rather than those that are not. clang, the compiler of a Mac, sees it by itself.

## A list to throw away

`repeat(a, 3)` made a list of positions, 0, 0, 0, 1, 1, 1, ..., growing it one by one, turned it into an array, and picked the items at those positions. A view does it without a list: give each item an axis of its own, read it three times
over with a stride of 0, and copy what is read.

""" & codeOf("src/nimarray/functions.nim", "eachRepeated") & &"""

`arange` and `linspace` also grew a list, and asked for each number which dtype it was for. They know the length, so they write into memory of that length. `nonzero` picks from an `arange`, and gained with it.

| | before | after | NumPy |
|---|---:|---:|---:|
""" & (block:
  var rows = ""
  for (group, name) in {"making": "repeat(a, 3)", "making": "arange(n)", "making": "linspace(0.0, 1.0, n)", "picking": "nonzero(m)"}:
    rows.add &"| `{name}` | " & t(before, group, name) & " | " & t(after, group, name) & " | " & t(after, group, name, program = "numpy") & " |\n"
  rows) & &"""

`arange` is still {r(after, "making", "arange(n)")} times slower than NumPy's: the numbers are written once as a row and once more into the array. Writing them once would need a new request to every backend, for one function.

## Nimony and a browser

Times before and after, a million items:

| | Nimony | | JavaScript | |
|---|---:|---:|---:|---:|
| | before | after | before | after |
""" & (block:
  var rows = ""
  for (group, name) in {"elementwise": "round(s)", "elementwise": "copysign(a, s)", "making": "ones(n)", "reductions": "any(no)", "reductions": "countNonzero(m)", "making": "repeat(a, 3)",
      "making": "arange(n)", "dtypes": "complex128: conj(z)", "comparisons": "signbit(s)"}:
    rows.add &"| `{name}` |"
    for program in ["nimony", "js"]: rows.add " " & t(before, group, name, program = program) & " | " & t(after, group, name, program = program) & " |"
    rows.add "\n"
  rows) & &"""

Nimony writes C as Nim 2 does, and gains where it does, but for `inline`. A browser's engine does one item at a time in any case, so only the work we no longer do shows there. The first version of `arange` was *slower* there: Nim's
JavaScript copies a list that a procedure hands back, and the new one was handed on twice. Our `hand` passes it on without the copy.

### Slower in the run, and why

Three times are worse in the new run, and we looked at each. Sorting 1,000 items on Nimony takes {t(after, "sorting", "sort(a)", 1000, "nimony")} ns an item, and took {t(before, "sorting", "sort(a)", 1000, "nimony")}. We compared the machine code of the sort in the two programs: it is the same, instruction by instruction, only
at another address. So a time can move by a third for where the code happens to lie. In a browser `signbit` on 1,000 items went from {t(before, "comparisons", "signbit(s)", 1000, "js")} to {t(after, "comparisons", "signbit(s)", 1000, "js")}, for a question that was asked in another order; it is back in the old order, and to the old time, since the run.
And random normal numbers in a browser seem slower, {t(after, "making", "rng.standardNormal(n)", 1000, "js")} ns against {t(before, "making", "rng.standardNormal(n)", 1000, "js")}. That comes from the timing program, where `linspace` runs just before in the same function. In a small program of its own `randomSample`, on which they are
built, takes the same time as before.

## Tried, and left out

- **`max` and `min`**, five times slower than NumPy on the Mac. A loop that compares and keeps any NaN apart is faster with clang, the kind of compiler a Mac has, and slower with gcc: `max(a)` went from {tried("max(a)", "clang", "before")} to {tried("max(a)", "clang", "after")} ns with the
  first, and from {tried("max(a)", "gcc", "before")} to {tried("max(a)", "gcc", "after")} with the second. The loop for both is still to be found, with a Mac to time it on.
- **`floor`, `ceil` and `trunc`** in a loop for items in a row: no gain, and `trunc` lost. An Intel processor of before 2008 has no instruction for them, a C compiler that is told nothing writes for that one, and does it in several steps.
- **Sorting, and `exp` and its family**, are the largest gaps left in the cloud. They need another way of sorting and vector loops, which is work of another kind. The [matrix product](../../roadmap/) has a step of its own.

## What this changes for nimarray

- **A small procedure that a loop calls from another module is `{{.inline.}}`.** On Nim 2 nothing else makes the C compiler see it. This is in the notes for agents now.
- **The tests have identities for the new blocks**: a single true put last, or anywhere, in lists of 127, 128, 129 and more, and `round` on halves of either sign and around 2 to the 52.
- **The page [Benchmark](../../benchmark/)** shows the new run for the cloud. The Mac's is from before this step. There we expect the most from `float32`, because `inline` alone made `f + g` seven times faster when we [tried it](../two-machines-one-benchmark/).

## Sources

- The two runs, `before.json` (this morning's, at commit {before.data["commit"].getStr}) and `after.json` (commit {after.data["commit"].getStr}), on {after.data["cpu"].getStr} with {after.data["cc"].getStr}. Between passes the middle case moved by {int(round((after.data["spread"]["nim"][0].getFloat - 1) * 100))}%, so a small difference
  between the two columns means nothing.
- `two_builds.sh` times the library before and after with gcc and with clang; `tried.json` has the loops that were left out.
- The trick with 2 to the 52 is an old one and not ours. We did not look for who wrote it first.
- `bools.c` has the ten ways to turn a bool around.
"""
nbSave
