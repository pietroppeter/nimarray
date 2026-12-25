## devlog: 25 Dec 2026 P side.11 | A plugin that knows arrays | A small program that the compiler runs on our formulas. It can no longer save an array, since the library already does. It can turn twelve operations into one loop, many times faster, and not change a bit of the answer.
## kind: side
import std/[strutils, strformat, json, math, os]
import nimib
import ../blocks
import data/what_does_a_plus_b_times_c_cost/chart
import data/a_plugin_that_knows_arrays/walks

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0062-one-loop-when-asked.md", "The record this post proposes.")
nb.builtWith("formulas/formulas.nim", "The formulas that were counted.")

let here = docsDir / "devlog" / "data" / "a_plugin_that_knows_arrays"
let measured = parseFile(here / "measured.json")
const million = 1_000_000

proc at(who: string; n: int; what: string): float =
  ## Nanoseconds an item: `what`, on `n` items.
  for row in measured[who]:
    if row["n"].getInt == n: return row[what].getFloat
  raiseAssert who & " has no size " & $n
proc ns(x: float): string =
  ## Nanoseconds for a reader: two decimals under one, one under ten, none above.
  if x >= 9.95: $int(round(x))
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  else: formatFloat(x, ffDecimal, 2)
proc times(slow, fast: float): string = formatFloat(slow / fast, ffDecimal, 1)

type Formula = object
  name: string
  before: string            # "-" for a formula written since
  nim, nimony, joined, loops, steps: int
  sizes, why: seq[string]
var formulas: seq[Formula]
for line in lines(here / "counts.txt"):
  if line.startsWith("#"): continue
  let w = line.split(' ')
  proc list(s: string): seq[string] = (if s == "-": @[] else: s.split(','))
  formulas.add Formula(name: w[0], before: w[1], nim: parseInt(w[2]), nimony: parseInt(w[3]),
                       joined: parseInt(w[4]), loops: parseInt(w[5]), steps: parseInt(w[6]), sizes: list(w[7]), why: list(w[8]))
var onNim, onNimony, withPlugin, loops, steps, longest = 0
for f in formulas:
  onNim += f.nim; onNimony += f.nimony; withPlugin += f.joined
  loops += f.loops; steps += f.steps
  doAssert f.sizes.len == f.loops and f.why.len == f.steps
  for s in f.sizes: longest = max(longest, parseInt(s))
proc because(why: string): int =
  for f in formulas:
    for w in f.why:
      if w == why: inc result
doAssert because("no-axes") + because("shape") + because("dtype") == steps
var before = 0
for f in formulas:
  if f.before != "-": before += parseInt(f.before)
  else: raiseAssert f.name & " was not counted before the step"

let compiled = parseFile(here / "compile.json")
proc seconds(who, program, what: string): string = formatFloat(compiled[who][program][what].getFloat, ffDecimal, 1)
let edges = readFile(here / "edges.txt").strip.splitLines[^1]       # "one loop: 56, step by step: 47"
let edgesJoined = edges.split(", ")[0].split(": ")[1]
let edgesNot = edges.split(": ")[^1]
let suite = readFile(here / "suite.txt").strip.splitLines[^1]       # "ok: 23 test files"
doAssert suite.startsWith("ok: ")
proc linesOf(files: varargs[string]): int =
  for file in files:
    for line in lines(here / file): inc result

proc toy(kind: string): seq[seq[string]] =
  ## What a toy vector printed: the expression, the vectors made, the answer.
  var on = false
  for line in lines(here / "toy.txt"):
    if line.startsWith("# "): on = line == "# " & kind
    elif on: result.add line.split(" | ")

proc source(file, first, last: string): string =
  ## The lines of a file from the one that starts with `first` to the one before `last`, as a fence.
  var on = false
  for line in lines(here / file):
    if on and line.startsWith(last): break
    if line.startsWith(first): on = true
    if on: result.add line & "\n"
  doAssert result.len > 0, "nothing in " & file & " starts with " & first
  "```nim\n" & result.strip(leading = false) & "\n```\n"

let
  chainNow = at("nimony", million, "twelve")
  chainLoop = at("joined", million, "twelve")
  chainNumpy = at("numpy", million, "twelve")

nbNote(&"""
- **It makes long formulas much faster.** Twelve operations on a million floats go from
  {ns(chainNow)} to {ns(chainLoop)} nanoseconds an item ({times(chainNow, chainLoop)} times faster; NumPy takes {ns(chainNumpy)}). On ten floats
  they are {times(at("nimony", 10, "twelve"), at("joined", 10, "twelve"))} times faster. Two operations gain little.
- **It changes no bit of an answer.** What cannot be one loop runs as it is written.
- **It works on the library's real operators, on Nimony**, in two ways: a module asks for it with a line, or every program gets it.
  On Nim 2 the operators stay the plain ones.
- **We would let a module ask.** For every program it works too, but Nimony today has two faults with any module that a
  plugin has read, and programs that do not need the speed would meet them.
""", nkDone, "What we found")

nbText: """
## A program that reads your program

When Nimony compiles a module it can hand it to a *plugin*: a small program that reads the code as a
tree, changes it and gives it back. The compiler then goes on with the changed code.

A function sees only its two operands. In `a + b * c`, the `+` gets `a` and a finished product. A plugin sees the
whole line, before anything runs. Nimony comes with one, `avoidtemps`, for types that copy their
numbers on assignment. An earlier post tried it, and it
[overwrote an operand](../what-does-a-plus-b-times-c-cost/) of a type that *shares* them, as our `Array` does.

This side quest writes two plugins for a type that shares:

1. one that saves **arrays**: the first operation makes a new array, the others write over it;
2. one that saves **walks**: the whole expression becomes one loop.

## The first plugin: write over what has no name

The answer of an operator is always a new array, and in `a + b * c` nobody else can see the product. So the sum can be written
over it. In the text, that is a change of one word:

```nim
a + b * c                              # as you write it
overSecond(opAdd, a, b * c)            # as the plugin gives it back
```

`overSecond` adds, and puts the sum where its second operand was. This is the heart of the plugin:
"""

nbText: source("overfirst.nim", "proc rewrite", "proc transform")

nbText: """
It looks at both operands. If one of them is itself an operation, that one is written over. It never touches `a`, `keep(a)` or
a variable, because it cannot know who else holds them.

We tried it on a toy vector, next to the same vector with ordinary operators, and one that does what nimarray does since
that step: it takes its operands over (`sink`), and counts their owners when the program runs.
"""

block:
  let plain = toy("plain")
  let handed = toy("handed")
  let shared = toy("shared")
  var table = "| vectors made | ordinary | with the plugin | as nimarray does |\n|---|---:|---:|---:|\n"
  for i, row in plain:
    if row.len < 3: continue           # a line that shows an answer, and counts nothing
    doAssert row[0] == handed[i][0] and row[2] == handed[i][2] and row[2] == shared[i][2]
    table.add &"| `{row[0]}` | {row[1]} | {shared[i][1]} | {handed[i][1]} |\n"
  nbText: table

nbText: """
The answers are the same in all three, and no operand changed.

The plugin loses one: in `let t = b * c; t + a` the product has a name. The library
sees that `t` is never used again, and writes over it. **So the plugin came too late.** It knows
less than the count of owners knows, and it only runs on one of our two compilers.
""" & &"""

On the real formulas the counts are {before} arrays before that step, {onNim} today on Nim 2, {onNimony} on Nimony. The arrays that are left
come from functions, comparisons, masks and reductions. No plugin about `+` and `*` can save those.

## The second plugin: one loop

What the library still cannot do is look at two operations at once. It writes all the products, then walks through memory
again to add. A plugin can put both in one loop:
"""

nbSvg(walks(), "**When is each number computed?** Each square is one result; the number in it says when it is made. Above, all the products and then all the sums: two walks. Below, each product is followed by its sum: one walk, and a product can stay inside the processor.")

nbHowMade """
The number in a square is computed, not typed. An operation at a time, item `i` of row `r` is written at step `r * items + i + 1`: a whole row, then the next. In one loop it is step `i * 2 + r + 1`: down, then right. The rest is squares and words, as SVG text.
""" & codeOf("walks.nim", "grid", "walks") & """

**References**

- Joining two loops into one is *loop fusion*: [Loop fission and fusion](https://en.wikipedia.org/wiki/Loop_fission_and_fusion).
- The question in this library: [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/).
"""

nbText: """
There is a catch. The text says `a + b * c`, but not what the arrays *hold*. For us that is known only when the program
runs: the dtype, the shape and the backend are values. So the plugin writes **both** ways, and
a test that chooses:

```nim
let x0 = a
let x1 = b
let x2 = c
var m = noMatch()
# one shape? float64? one block of memory?
match(m, x0); match(m, x1); match(m, x2)
if fits(m, 2):              # 2 operations
  let made = answerOf(m)    # one new array
  # ... 256 items at a time:
  while i < size:
    z[i] = y0[i] + y1[i] * y2[i]
    i = i + 1
  made
else:
  x0 + x1 * x2              # as it was
```

(The names are ours: the compiler makes its own.) It knows `+ - * /`, a minus in front, `x ^ 2`, and ten functions of one number, such as
`exp`, `log` and `sqrt`. A number inside an array, such as what `mean(x)` gives, is copied 256 times, so the loop reads it like any other array.

It works on the library's real `Array`, in a copy with a few procedures added, since the library does not export the address of
its numbers. It finds the operators by where they are declared, so a type of yours with a `+` of its own is left alone.
"""

nbFold "How the plugin writes the loop's body":
  nbText: source("joined.nim", "proc write(", "proc rewrite(t: var NifBuilder; lib: Library; n: var NifCursor)\n")
  nbText: """
The same procedure writes the expression twice: with `inLoop` on one item, without it on whole arrays. A leaf is an array
or a number the expression starts from. A name used twice is one leaf.
"""

nbText: """
## What a user would get

The same plugin can be put to work in two ways. We built both.
"""

nbText: &"""
| | a module asks for it | on for every program |
|---|---|---|
| what you write | `import nimarray/oneloop`, then `oneLoop()` on a line of its own | nothing |
| what changes | the formulas of that module | every formula of every program |
| the answers | the same bits | the same bits |
| what does not fit | runs as it is written | runs as it is written |
| on Nim 2 and in a browser | the line does nothing | nothing |
| if Nimony trips on a plugin | take the line away | every program meets it |

A program that asks looks like this. The formula does not change:

```nim
import nimarray, nimarray/oneloop
oneLoop()

proc sigmoid(z: Array): Array = 1 / (1 + exp(-z))
```

**What does not fit** is seen in two places. Some of it in the text: an expression where a function of yours could change an array halfway is left
alone, because the loop would read all the arrays first. The rest when the program runs: another dtype, shapes that broadcast, a
transposed array, the recording backend. Looking costs about {int(round((at("joined", 10, "centred") - at("nimony", 10, "centred")) * 10))} nanoseconds an expression, once, however large the arrays are.

**Compiling** takes five to twelve seconds more the first time, and after a change we could not tell the difference:

| seconds, Nimony | without | asked for | for every program |
|---|---:|---:|---:|
| a program with one formula, the first time | {seconds("now", "small", "first")} | {seconds("asked", "small", "first")} | {seconds("always", "small", "first")} |
| the same, after a change | {seconds("now", "small", "again")} | {seconds("asked", "small", "again")} | {seconds("always", "small", "again")} |
| the {formulas.len} formulas, the first time | {seconds("now", "everything", "first")} | {seconds("asked", "everything", "first")} | {seconds("always", "everything", "first")} |
| the same, after a change | {seconds("now", "everything", "again")} | {seconds("asked", "everything", "again")} | {seconds("always", "everything", "again")} |

The first time includes the library, and the plugin itself, which is a program that has to be compiled too.

**Looking after it** means {linesOf("joined.nim", "onepass.nim", "oneloop.nim", "doors.nim")} lines, comments included, and {linesOf("always.nim")} more to have it on for every program. They stand on an interface of Nimony's
that still changes, so a new version may break them.
"""

nbNote("""
With the plugin on for every program, two things that compile today stop compiling. We tried them with a plugin that *changes nothing*, and they
fail in the same way, so the fault is in Nimony and not in our plugin:

- a procedure whose body turns out empty, such as one with only a `when` that is false, stops the compiler;
- a template that says `let v = e`, with `e` untyped, is refused. `let v: int = e` is accepted.

A module that asks can take its line away, or change the two lines of code. A program that never asked would not know where to look.
""", nkWarning, "What goes wrong when a plugin reads every module")

nbText: """
## How much faster
"""

nbSvg(barChart(@[
  Bar(name: "two operations, a + b * c: today", value: at("nimony", million, "two"), colour: 0),
  Bar(name: "two operations: one loop", value: at("joined", million, "two"), colour: 2),
  Bar(name: "two operations: NumPy", value: at("numpy", million, "two"), colour: 1),
  Bar(name: "twelve operations: today", value: chainNow, colour: 0),
  Bar(name: "twelve operations: one loop", value: chainLoop, colour: 2),
  Bar(name: "twelve operations: NumPy", value: chainNumpy, colour: 1)],
  "nanoseconds an item, a million float64, Nimony",
  "Bar chart: nimarray today, the plugin's one loop, and NumPy, for two and for twelve operations"),
  "**A million floats: shorter bars are faster.** With one loop, twelve operations cost about as much as two: most of the time goes in moving numbers to and from memory, and that happens once.")

block:
  for (n, title) in [(10, "ten items"), (1000, "a thousand items"), (million, "a million items")]:
    var table = &"| {title}, ns an item | today | one loop | NumPy |\n|---|---:|---:|---:|\n"
    for (name, what) in [("`a + b` (not joined)", "one"), ("`a + b * c`", "two"), ("twelve operations", "twelve"),
                         ("`1 / (1 + exp(-z))`", "sigmoid"), ("`w - rate * g`, the rate in an array", "step"), ("`(x - m) / s`, by columns", "centred")]:
      table.add &"| {name} | {ns(at(\"nimony\", n, what))} | {ns(at(\"joined\", n, what))} | {ns(at(\"numpy\", n, what))} |\n"
    nbText: table

nbText: &"""
Read three things in these tables.

- **Two operations gain little**: about as much as before on ten items, and {int(round((1 - at("joined", million, "two") / at("nimony", million, "two")) * 100))}% on a million.
- **Small arrays gain from twelve.** Starting an operation costs more than adding ten numbers, and one loop starts once.
- **What does not fit pays for being asked.** `(x - m) / s` takes the mean of each column from a table, so the shapes differ and
  the loop cannot run. On ten items it takes {ns(at("joined", 10, "centred"))} ns an item with the plugin and {ns(at("nimony", 10, "centred"))} without.

## What real formulas look like

Twelve operations in a row are our own invention. So we ran the plugin over the {formulas.len} formulas written for
[How array formulas are written](../how-array-formulas-are-written/), with NumPy's inputs:
"""

nbMermaid(&"""flowchart LR
  A["{loops + steps} expressions"] --> B["{loops}: ran as one loop"]
  A --> D["{because("no-axes")}: only single numbers"]
  A --> E["{because("shape")}: shapes that broadcast"]
  A --> F["{because("dtype")}: complex or integer"]
""", "The expressions of two operations or more. Only the first group ran as one loop; the others ran as they do today. Single numbers are arrays with no axes, such as what `mean(x)` gives: with nothing longer beside them there is nothing to loop over.")

block:
  var table = "| formula | operations in each loop | arrays today | arrays with the plugin |\n|---|---|---:|---:|\n"
  for f in formulas:
    if f.loops > 0 or f.joined > f.nimony:
      let done = if f.loops > 0: f.sizes.join(" and ") else: "none ran"
      table.add &"| {f.name} | {done} | {f.nimony} | {f.joined} |\n"
  nbText: table

nbText: &"""
In all, {onNimony} arrays become {withPlugin}. One formula, `power-iteration`, makes one more: a loop always writes into a new array,
while the operators can write over one that nobody needs any more.

Broadcasting would need a loop inside a loop, and `float32` a second copy of every loop. Every such case is one more way to write
the loop, and the arrays, dtypes and shapes multiply. This is why Eigen and Julia, whose types say all this when the program is compiled, can do it well.
We would wait for a program that needs them.

## What was checked, and what was not

- **The plugin changes no bit.** Every formula gives the same bits with it and without it. So do the expressions of
  `edges.nim`, {edgesJoined} that ran as one loop and {edgesNot} that could not: views, transposed arrays, broadcasting, integers, two dtypes, empty arrays, infinities and NaN, the
  recording backend, an array assigned over its own name, a call that changes an array halfway, and a failure, with its message.
- **The library's own tests pass** with the plugin on for every program ({suite.split(": ")[1]}), also with a backend from outside. With `-d:nimarrayStop`, which makes a failure
  stop the program, one test file meets the first of the two faults above; the others pass.
- **One thing does change.** If two parts of an expression would fail, the message can be about the other one: the loop takes its arrays before it computes.
- Not tried: `float32`, programs with threads, a newer Nimony than ours.
- The counts and times come from `measure.sh`; the page only reads them. {measured["about"].getStr}
  Machine: {measured["machine"].getStr}.

## What this taught nimarray

""" & """
What is measured here is a prototype, in the post's folder. The library's own `oneLoop()` came from it.

1. **One loop, when a module asks.** [Decision 0062](../../decisions/#0062-on-nimony-a-module-can-ask-for-one-loop-per-formula) says so.
2. **For the step [Faster loops](../../roadmap/):** reuse is finished, for `+ - * /`. On small arrays the cost is in starting an operation, and this is
   now measured from another side.
3. **Rows for [Nim 2 and Nimony](../../two-compilers/)**: what a plugin for a whole module sees, how to
   compare a name in one, how it finds a name of the library, and the two faults.
"""

nbNote("""
[Decision 0062](../../decisions/#0062-on-nimony-a-module-can-ask-for-one-loop-per-formula) is where this is written down. Its first version said that the library
carries no plugin. On 25 December 2026 you were open to reversing it, because plugins are an advantage that Nimony already offers.
What was left to choose: a module asks for it (what we recommended), every program has it, or not now.

**Pietro's answer**, 25 December 2026: a module asks for it. [Decision 0062](../../decisions/#0062-on-nimony-a-module-can-ask-for-one-loop-per-formula) is accepted, and [the user guide](../../guide/#one-loop-for-a-formula-on-nimony) says how to ask.
""", nkQuestion, "For Pietro: asked for, or for everybody?")

nbText: """
Two side quests are proposed:

- **One loop in a browser.** Nobody counts owners in JavaScript, so there every operation still makes an array. A macro of Nim 2
  sees a whole expression too: how much would it save there? It takes a place in the short list.
- **A formula that knows its slope.** A program that reads a formula can also write its derivative. Give it a loss, and check the
  gradient it writes against the one in our collection.

## Sources

- Nimony at the pin: its [guide to plugins](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/doc/plugins.md)
  and [`avoidtemps`](https://github.com/nim-lang/nimony/blob/26f2211905e14a2dd85bf632e31a509c88907201/lib/std/deps/avoidtemps.nim), by
  Andreas Rumpf and the Nimony contributors, which the first plugin follows in spirit.
- [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/), which proposed this quest,
  [How array loops get fast](../how-array-loops-get-fast/), for how Eigen, Julia and the others join loops, and
  [An array nobody can name](../an-array-nobody-can-name/), which did the first half without a plugin.
"""

nbSave
