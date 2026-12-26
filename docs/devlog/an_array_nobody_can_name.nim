## devlog: 25 Dec 2026 L perf.5 | An array nobody can name | In a + b * c the sum is now written over the product, += makes no array, and the recording backend works in blocks. The first way to do it gave wrong numbers and no error: how it was found, and the rule that replaced it.
## kind: performance
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import narry
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0058-only-an-operand-without-a-name.md", "The record this post proposes.")
nb.builtWith("tests/test_reuse.nim", "The attempts to have an array overwritten, as tests.")
nb.builtWith("tests/test_tape.nim", "The recording backend against the CPU backend.")

let root = docsDir.parentDir
let here = docsDir / "devlog" / "data" / "an_array_nobody_can_name"
let measured = parseFile(here / "measured.json")

const million = 1_000_000

proc at(program: string; n: int; what: string): float =
  ## Nanoseconds an item: `what`, on `n` items, in one of the programs of measure.sh.
  for row in measured[program]["sizes"]:
    if row["n"].getInt == n: return row[what].getFloat
  raiseAssert program & " has no size " & $n
proc ns(x: float): string =
  ## Nanoseconds for a reader: two decimals under one, one under ten, none above.
  if x >= 9.95: $int(round(x))
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  else: formatFloat(x, ffDecimal, 2)
proc times(slow, fast: float): string =
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)

proc source(path, first, last: string): string =
  ## The lines of a source file from the one that starts with `first` up to the one before the
  ## next that starts with `last`, as a fence.
  var on = false
  for line in readFile(root / path).splitLines:
    if on and line.startsWith(last): break
    if line.startsWith(first): on = true
    if on: result.add line & "\n"
  doAssert result.len > 0, "nothing in " & path & " starts with " & first
  result = "```nim\n" & result.strip(leading = false).dedent & "\n```\n"

proc growth(path, post: string; k: int): float =
  ## The milliseconds of the row `k` in what a post's tape.nim printed: its last column.
  var on = post.len == 0
  for line in readFile(path).splitLines:
    if line.startsWith("# "): on = line[2 .. ^1] == post
    elif on and line.startsWith($k & " "): return parseFloat(line.split(' ')[^1])
  raiseAssert path & " has no row " & $k

let
  exprBefore = at("c_before", million, "expression")
  exprAfter = at("c_after", million, "expression")
  exprNumpy = at("numpy", million, "expression")
  chainBefore = at("c_before", million, "chain")
  chainAfter = at("c_after", million, "chain")
  chainNumpy = at("numpy", million, "chain")
  data = docsDir / "devlog" / "data"
  lifeBefore = growth(data / "game_of_life_on_an_array" / "tape.txt", "", 4)
  lifeAfter = growth(here / "tape_growth.txt", "game_of_life_on_an_array", 4)
  soundBefore = growth(data / "a_sound_as_a_picture" / "tape.txt", "", 64)
  soundAfter = growth(here / "tape_growth.txt", "a_sound_as_a_picture", 64)

nbNote(&"""
- **`a + b * c` on a million floats takes {ns(exprAfter)} nanoseconds an item**, from {ns(exprBefore)}. NumPy
  takes {ns(exprNumpy)}. Twelve operations in a row take {ns(chainAfter)}, from {ns(chainBefore)}; NumPy {ns(chainNumpy)}.
- **`a += b` makes no array**: {ns(at("c_after", million, "in_place"))} ns, from {ns(at("c_before", million, "in_place"))}.
- **The way the research proposed was wrong on Nim 2.** `maximum(t, t + a)` compared the sum with itself: a wrong number, and no
  error. The new rule: only an operand that the program cannot *name* is written over.
- **A browser gains too**, though nobody counts owners there: `a + b * c` is {times(at("js_before", million, "expression"), at("js_after", million, "expression"))}
  times faster, and adding bytes {times(at("js_before", million, "bytes"), at("js_after", million, "bytes"))} times.
- **The recording backend no longer copies its tape.** Four generations of the Game of Life went from {int(round(lifeBefore))}
  milliseconds to {formatFloat(lifeAfter, ffDecimal, 1)}.
""", nkDone, "What changed")

nbText: """
## The plan

`a + b * c` makes an array for the product, reads it once and throws it away.
[How array loops get fast](../how-array-loops-get-fast/) measured what others do about it, and
[decision 0054](../../decisions/) put four things in order:

1. write the loops over plain rows of numbers;
2. write the answer over an operand nobody needs any more;
3. make `+=` work in place;
4. let the backend that records run its operations in blocks.

This step built the four, on the three targets. The second one changed on the way, and
that is the part to read if you read only one.

## Loops over plain rows

A row is the address of the first number on C, and the array of numbers itself on JavaScript
(`compat/rows.nim`). This is the loop that writes over the first operand:
"""

nbText: """
```nim
proc rowsOverFirst[T: Plain](op: BinaryOp; w: var Walk; x, y: Row[T]; xlen, ylen: int) {.noinline, canFail.} =
  ## Over the first array's numbers.
  perPlain(op):
    var k = 0
    while nextRun(w):
      checkRun(w, xlen, ylen)
      var i = w.i
      var j = w.j
      let si = w.si
      let sj = w.sj
      let last = k + w.n
      while k < last:
        x[i] = plain(theOp, x[i], y[j])
        i = i + si
        j = j + sj
        k = k + 1
```
"""

nbText: """
- `perPlain` compiles the loop once for each operation, so nothing is decided for each item.
- `T` is the dtype's own type. Bytes used to be added through 64 bits. Now they are added as bytes, so one
  instruction adds sixteen of them.
- The checks of Nim are off in here, in every build. `checkRun` stands in their place, once for each run:
"""

nbText: """
```nim
proc checkRun(w: Walk; xlen, ylen: int; zlen: int = 0; k: int = 0) {.canFail.} =
  ## The check that stands in place of one for each item: the two ends of a run, in each row.
  ## It is made in every build. Only a mistake in the strides of a view could make it fail.
  if not staysInside(xlen, w.i, w.n, w.si) or not staysInside(ylen, w.j, w.n, w.sj) or
      (zlen > 0 and not staysInside(zlen, k, w.n, 1)):
    fail("a loop would leave the numbers of its array: a mistake of narry's, please report it")
```
"""

nbText: """
Only the cheap operations have these loops: `+`, `-`, `*`, `/` on floats, the larger and the smaller of two. A power
takes longer to compute than to store, so it stays as it was.

### Why the loop is inside

At first the loop was a small procedure called for each run, as the plan said. A table with five columns
has a run every five items, and it became slower. With the walk from run to run inside the
procedure it is about where it was on C.

## Who can still read this array?

An array may be written over when nobody will read it again. The research had a neat answer: count.
Nim 2 and Nimony know how many owners a reference has, and an operator that asks for its operand as `sink`
becomes the owner of an array that is not used again.

It passed thirteen cases. Then came a fourteenth: the array used twice *in one line*. This is the
operator in small, on a box with one number:
"""

nbCode:
  type Box = ref object
    n: int

  proc both(x, y: Box): string = $x.n & " and " & $y.n

  proc plus(x, y: sink Box): Box =
    if isUniqueRef(x):            # nobody else has x: write over it
      x.n += y.n
      result = x
    else: result = Box(n: x.n + y.n)

  proc fiveAndSix(): string =
    let one = Box(n: 1)
    let t = Box(n: 5)
    both(t, plus(t, one))

  echo fiveAndSix()

nbText: """
It should say *5 and 6*. What happens:
"""

nbMermaid("""sequenceDiagram
  participant P as the program
  participant B as both
  participant O as plus
  P->>B: lends t (no owner more)
  Note over P: t is not used after this, so it can be given away
  P->>O: gives t (one owner)
  O->>O: writes 6 over t
  O->>B: answers 6
  Note over B: reads t: 6
""", "The array is lent and given away in the same line. The count says one owner, and it is true: a loan is not counted.")

nbText: """
With arrays, `maximum(t, t + a)` compared the sum with itself. No error, no warning. Without the
overwriting it is not safe either: the operator then drops `t`, and `both` reads memory that was given back.

Nimony keeps `t`, and gives the operator a second owner. So on Nimony the research's way stands. On Nim 2 it had
to go.
"""

nbNote("""
The thirteen cases of the research all used the array again on *another* line. A case that passes says
nothing about the ones nobody wrote. `lend.nim`, in this post's folder, has twenty ways to lend an array and use it in the same
breath. It was run on JavaScript, where nothing is ever reused, and its lines are what the others must print.
""", nkWarning, "Why it was missed")

nbText: """
### The rule: an operand without a name

`b * c` in `a + b * c` has no name. No other line can read it, and no other argument of the same call either.
So the question becomes *how is the operand written?*, and Nim 2 can choose a procedure by that:
"""

nbText: source("src/narry/operators.nim", "  type Given", "    proc symbol*(x1: Given{call}; x2: float")

nbText: """
`Given{call}` matches `b * c` and `sqrt(b)`. It does not match `b`, `box.b`, `rows[0]`, or a procedure that
answers with a loan (`lent Array`). For those the ordinary `+` is chosen, which makes a new array.

A call can still answer with an array that somebody holds, as `keep(t)` does when it returns `t`. So the owners are
counted too, when the program runs, for the array and for its numbers: a view is another owner of the numbers. And
the answer must lie in memory exactly as a new array would, or a later sum would add in another order and end in
other last digits.
"""

nbCode:
  proc keep(x: Array): Array = x
  let a = asarray(@[1.0, 2.0, 3.0])
  let t = a * a
  echo maximum(t, t + a)
  echo keep(t) + a, " ", t

nbText: &"""
What is lost on Nim 2: `let t = b * c`, and `t + a` as its last use, makes a new array. Write `t += a` when it matters.

### Every other step

The first version of the rule was right, and slow: twelve operations on a million floats took
nearly twice the time Nimony took with the same loops. Each answer was *also* still held by the
hidden variable of the operand it was written over, until the end of the line. So the next operator counted two owners and made
a new array, the one after that reused, and so on. The operand is now *given* to the operator (`sink`), which is safe for
one that has no name. A test notes where each answer of a chain lies, and wants one address.

## `+=` in place

`a += b` used to compute `a + b` and copy it over `a`. It now computes over `a`, with the same loops.
The trap is an operand that reads what is being written:
"""

nbCode:
  let steps = asarray(@[1, 1, 1, 1, 1])
  steps[1 .. 4] += steps[0 .. 3]     # not a running sum: b is read as it was
  echo steps
  var z = complex(asarray(@[1.0, 2.0]), asarray(@[10.0, 20.0]))
  z.real += imag(z)                  # two views of the same numbers, side by side
  echo z

nbText: """
When the two share numbers and do not lie in the same places, `b` is copied first. The rest is as before: another dtype,
a shape that would grow or a read-only array take the old way, which says why it fails.

## One tape, in blocks

The backend `bkTape` writes operations down and runs them when a number is read. Each array had a tape of its
own, and an operation copied the tapes of its operands. An array used twice was written down twice, so a loop
that feeds its answer back doubled the tape, or worse, at every turn. Three side quests ran into it.

An array is now one step, which names the steps it reads:
"""

nbMermaid("""flowchart LR
  a --> m["a * b"]
  b --> m
  m --> s["+ 1"]
  m --> d["- 1"]
  s --> p["product"]
  d --> p
""", "`let t = a * b`, then `(t + 1) * (t - 1)`: the array t is used twice, and is one step.")

block:
  var table = "| milliseconds | before | now |\n|---|---:|---:|\n"
  proc row(name, post: string; k: int): string =
    let old = growth(data / post / "tape.txt", "", k)
    let new = growth(here / "tape_growth.txt", post, k)
    &"| {name} | {formatFloat(old, ffDecimal, 1)} | {formatFloat(new, ffDecimal, 2)} |\n"
  table.add row("[Game of Life](../game-of-life-on-an-array/), four generations", "game_of_life_on_an_array", 4)
  table.add row("[Mandelbrot set](../a-mandelbrot-set-broadcast/), nine turns", "a_mandelbrot_set_broadcast", 9)
  table.add row("[Fourier transform](../a-sound-as-a-picture/), 64 samples", "a_sound_as_a_picture", 64)
  nbText: table

nbText: """
Since the whole expression is known when the tape runs, it can do what an operator cannot: take 1024 items through
all twelve operations, then the next 1024. What is computed in between stays in the processor's nearest cache.
This is the heart of `runInBlocks`:
"""

nbText: source("docs/devlog/data/an_array_nobody_can_name/tape_that_day.nim", "  var start = 0", "  answer = reshape")

nbText: &"""
Twelve operations and a sum, on a hundred thousand floats, take {ns(at("c_after", 100_000, "tape_sum_of_chain"))} ns an item. Before it was
{ns(at("c_before", 100_000, "tape_sum_of_chain"))}. The CPU backend takes {ns(at("c_after", 100_000, "sum_of_chain"))} for the same formula, so blocks
win nothing here yet: on a million the two are level ({ns(at("c_after", million, "tape_sum_of_chain"))} and {ns(at("c_after", million, "sum_of_chain"))}). Each block still makes its arrays anew, and
new memory is filled with zeros first. Blocks written by hand, in the research, took less than half of that.

Two choices came with it, both in decision 0058. Reading an array **keeps** its numbers in its step, so
nothing is computed twice. And a tape a thousand steps long runs by itself, or a loop that never reads its
array would grow for ever.

## The numbers
"""

nbSvg(barChart(@[
  Bar(name: "a + b * c: before", value: exprBefore, colour: 0),
  Bar(name: "a + b * c: now", value: exprAfter, colour: 2),
  Bar(name: "a + b * c: NumPy", value: exprNumpy, colour: 1),
  Bar(name: "twelve operations: before", value: chainBefore, colour: 0),
  Bar(name: "twelve operations: now", value: chainAfter, colour: 2),
  Bar(name: "twelve operations: NumPy", value: chainNumpy, colour: 1)],
  "nanoseconds an item, a million float64, on C, -d:release",
  "Bar chart: narry before and now, and NumPy, in nanoseconds an item"),
  "**A million floats, before and after the step.** Built as most programs are, with `-d:release`.")

block:
  for (n, title) in [(10, "ten items"), (1000, "a thousand items"), (million, "a million items")]:
    var table = &"| {title}, ns an item | C | Nimony | JavaScript | NumPy |\n|---|---:|---:|---:|---:|\n"
    for (name, what) in [("`a + b`", "add"), ("`a + b * c`", "expression"), ("twelve operations", "chain"), ("`a += b`", "in_place"),
                         ("bytes, `p + q`", "bytes"), ("rows of 5 less a column", "rows_of_5")]:
      table.add "| " & name
      for target in ["c", "nimony", "js"]:
        table.add &" | {ns(at(target & \"_before\", n, what))} → **{ns(at(target & \"_after\", n, what))}**"
      table.add (if what == "rows_of_5": " | |\n" else: &" | {ns(at(\"numpy\", n, what))} |\n")
    nbText: table

nbText: &"""
**What did not get faster.** A short run of a few items: `table - column`, with rows of five, takes {ns(at("c_after", 1000, "rows_of_5"))}
ns an item on C ({ns(at("c_before", 1000, "rows_of_5"))} before), and on Nimony it is slower than it was, {ns(at("nimony_after", 1000, "rows_of_5"))} against
{ns(at("nimony_before", 1000, "rows_of_5"))}. Starting a fast loop costs more than five items give back.

**In a browser** every operation still makes an array: nobody counts there. The gain is the loops, and integers. `nim js`
adds an `int32` through an integer of any size. A 32-bit operation of JavaScript does the
same {times(at("js_before", million, "int32"), at("js_after", million, "int32"))} times faster.
"""

nbNote("""
[Decision 0058](../../decisions/#0058-only-an-operand-the-program-cannot-name-is-written-over) says it: on Nim 2 only an operand written as a call is reused, and Nimony also reuses the
last use of a name, so the same program may make one array more on Nim 2. The other way was to reuse on neither what only one can do safely.
We kept Nimony's, since what a program computes is the same on both.

**Pietro's answer**, 25 December 2026: yes.
""", nkQuestion, "For Pietro: two ways for two compilers?")

nbFold "How it was measured":
  nbText: &"""
`measure.sh` in the post's folder builds `bench.nim` against the library at commit `{measured["before"].getStr}` and as it is now, for
C, Nimony and JavaScript (in Node), and runs them in turns with NumPy. {measured["about"].getStr} This page times nothing when it is built.

The table of the tape compares what the three posts measured in their own day with the same programs run now.

Machine: {measured["machine"].getStr}. It is shared and not quiet: at ten items a number can move by half between two runs, at a million by a fifth.
"""

nbText: """
## What was checked, and what was not

- The library's tests pass on Nim 2, Nimony and JavaScript, with the backend from outside, and on Nimony with
  `-d:narryStop`. The referee and the formulas have NumPy's values, to the bit, as before.
- `tests/test_reuse.nim` also passes with `--mm:arc`, `--mm:refc` and `-d:danger`. It tries second names, views, fields, items of a seq,
  transposed arrays, the two parts of complex numbers and failures halfway.
- `tests/test_tape.nim` compares the tape with the CPU backend, digit by digit, on fifteen programs and six sizes around 1024.
- Not checked: any compiler but gcc, any processor but one from Intel, a program with threads.
- The danger of `sink` was seen on Nim 2.4.4. Other versions were not tried.

## What this changes for narry

- **A new rule in the file for agents**: on Nim 2, no parameter that takes over an `Array` with a name.
- **A backend can say it reuses** (`capReused`): it answers `binaryOver` and `update`. One that does not say it is asked for a
  new array, as before.
- **[Faster loops](../../roadmap/) is shorter.** The loops over plain rows are there for the comparisons, the functions of one
  array and the reductions to use. Small arrays got the fix that
  [The price of a small array](../the-price-of-a-small-array/) had ready.
- **[Nim 2 and Nimony](../../two-compilers/) has four new rows**: the loan and the gift, overloads by how an argument is
  written, narrow integers on JavaScript, templates that are given a type.

## Sources

- Nim's manual on [`sink` parameters](https://nim-lang.org/docs/destructors.html#sink-parameters) and on
  [parameter constraints](https://nim-lang.org/docs/manual_experimental.html#ast-based-overloading), the `{call}` above.
- [How array loops get fast](../how-array-loops-get-fast/), for the plan and what the others do, and
  [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/), where it started.
- The rest is this repository: the tests, the programs in the post's folder and what they printed.
"""

nbSave
