## devlog: 25 Dec 2026 P | A plugin that knows arrays | A small program that the compiler runs on our formulas. It can no longer save an array, since the library already does. It can turn twelve operations into one loop, six times faster, and few formulas are like that.
## kind: side
import std/[strutils, strformat, json, math, os]
import nimib
import ../blocks
import data/what_does_a_plus_b_times_c_cost/chart
import data/a_plugin_that_knows_arrays/walks

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0062-no-plugin-on-array.md", "The record this post proposes.")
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
  before, nim, nimony, joined, loops, steps: int
  sizes, why: seq[string]
var formulas: seq[Formula]
for line in lines(here / "counts.txt"):
  if line.startsWith("#"): continue
  let w = line.split(' ')
  proc list(s: string): seq[string] = (if s == "-": @[] else: s.split(','))
  formulas.add Formula(name: w[0], before: parseInt(w[1]), nim: parseInt(w[2]), nimony: parseInt(w[3]),
                       joined: parseInt(w[4]), loops: parseInt(w[5]), steps: parseInt(w[6]), sizes: list(w[7]), why: list(w[8]))
var before, onNim, onNimony, withPlugin, loops, steps, longest = 0
for f in formulas:
  before += f.before; onNim += f.nim; onNimony += f.nimony; withPlugin += f.joined
  loops += f.loops; steps += f.steps
  doAssert f.sizes.len == f.loops and f.why.len == f.steps
  for s in f.sizes: longest = max(longest, parseInt(s))
proc because(why: string): int =
  for f in formulas:
    for w in f.why:
      if w == why: inc result
doAssert because("no-axes") + because("shape") + because("dtype") == steps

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
- **To save arrays, a plugin gains nothing any more.** On the {formulas.len} formulas of our collection the library makes {onNimony} arrays on
  Nimony. It made {before} before [the operators learned to write over an operand](../an-array-nobody-can-name/). By its rule, our plugin can only save some of the same ones.
- **To save walks through memory, it gains a lot, on long expressions.** Twelve operations on a million floats go from
  {ns(chainNow)} to {ns(chainLoop)} nanoseconds an item ({times(chainNow, chainLoop)} times faster; NumPy takes {ns(chainNumpy)}). On ten floats
  they are {times(at("nimony", 10, "twelve"), at("joined", 10, "twelve"))} times faster.
- **Few real formulas are like that.** The plugin found {loops + steps} expressions to join, and only {loops} could run as one loop. The longest has {longest}
  operations.
- **So the library stays as it is.** The plugin is a toy in this post's folder, and works on Nimony only.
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
  let made = answer(m)      # one new array
  let z = numbers(made)
  let y0 = numbers(x0)
  let y1 = numbers(x1)
  let y2 = numbers(x2)
  var i = 0
  while i < count(m):
    z[i] = at(y0, i) + at(y1, i) * at(y2, i)
    i = i + 1
  made
else:
  x0 + x1 * x2              # as it was
```

(The names are ours: the compiler makes its own.) A program asks for it with two lines, and its formulas do not change:

```nim
import nimarray, onepass
oneLoop()

proc sigmoid(z: Array): Array = 1 / (1 + exp(-z))
```

It knows `+ - * /`, a minus in front, and `exp`, `log`, `sqrt` and `abs`. It works on the library's real `Array`, in
a copy with a few procedures added, since the library does not export the address of its numbers.
"""

nbFold "How the plugin writes the loop's body":
  nbText: source("joined.nim", "proc write(", "proc rewrite(t: var NifBuilder; n: var NifCursor)\n")
  nbText: """
The same procedure writes the expression twice: with `inLoop` on one item, without it on whole arrays. A leaf is an array
or a number the expression starts from. A name used twice is one leaf.
"""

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
                         ("`1 / (1 + exp(-z))`", "sigmoid"), ("`(x - m) / s`, by columns", "centred")]:
      table.add &"| {name} | {ns(at(\"nimony\", n, what))} | {ns(at(\"joined\", n, what))} | {ns(at(\"numpy\", n, what))} |\n"
    nbText: table

nbText: &"""
Read three things in these tables.

- **Two operations gain little**: nothing on a thousand items, a loss on ten, and {int(round((1 - at("joined", million, "two") / at("nimony", million, "two")) * 100))}% on a million.
- **Small arrays gain from twelve.** Starting an operation costs more than adding ten numbers, and one loop starts once.
- **What does not fit pays for being asked.** `(x - m) / s` takes the mean of each column from a table, so the shapes differ and
  the loop cannot run. On ten items it takes {ns(at("joined", 10, "centred"))} ns an item with the plugin and {ns(at("nimony", 10, "centred"))} without.

The sigmoid needs a warning: part of its gain is that the plugin's loop checks no index, and today's loop for `exp` still does. The
step *Faster loops* is working on that one, with no plugin. NumPy's `exp` is faster than both.

## What real formulas look like

Twelve operations in a row are our own invention. So we ran the plugin over the {formulas.len} formulas written for
[How array formulas are written](../how-array-formulas-are-written/), with NumPy's inputs:
"""

nbMermaid(&"""flowchart LR
  A["{loops + steps} expressions"] --> B["{loops}: ran as one loop"]
  A --> D["{because("no-axes")}: a number inside an array"]
  A --> E["{because("shape")}: shapes that broadcast"]
  A --> F["{because("dtype")}: complex or integer"]
""", "The expressions of two operations or more. Only the first group ran as one loop; the others ran as they do today. A number inside an array is what `mean(x)` or a learning rate is: an array with no axes.")

block:
  var table = "| formula | operations in each loop | arrays today | arrays with the plugin |\n|---|---|---:|---:|\n"
  for f in formulas:
    if f.loops > 0 or f.joined > f.nimony:
      let done = if f.loops > 0: f.sizes.join(" and ") else: "none ran"
      table.add &"| {f.name} | {done} | {f.nimony} | {f.joined} |\n"
  nbText: table

nbText: &"""
In all, {onNimony} arrays become {withPlugin}. One formula makes an array *more*: the plugin gives each array a name of its own to look at it,
and then the operator sees one owner too many.

The second group could be helped: a number inside an array is read once, before the loop. That would make the plugin
run on {loops + because("no-axes")} expressions of {loops + steps}. Broadcasting needs a loop inside a loop. Every such case is one more way to write the loop, and the
arrays, dtypes and shapes multiply. This is why Eigen and Julia, whose types say all this when the program is compiled, can do it well.

## What was checked, and what was not

- **The plugin changes no bit.** Every formula gives the same bits with it and without it, and so do the expressions of
  `edges.nim`: views, transposed arrays, broadcasting, integers, two dtypes, empty arrays, the recording backend, an array assigned
  over its own name, and a failure, with its message.
- **One thing does change.** If an expression fails, the calls further right in it have already run, and before they had not. We know
  this from how the code is written; no formula shows it.
- Not tried: Nim 2 and the browser, `float32`, programs with threads, how much longer a program takes to compile.
- The counts and times come from `measure.sh`; the page only reads them. {measured["about"].getStr}
  Machine: {measured["machine"].getStr}.

## What this taught nimarray

""" & """
Nothing changes in `src/`.

1. **No plugin on `Array`.** [Decision 0062](../../decisions/#0062-no-plugin-reads-a-program-s-formulas) says so, and what would make us look again.
2. **For the step [Faster loops](../../roadmap/):** reuse is finished, for `+ - * /`. On small arrays the cost is in starting an operation, and this is
   now measured from another side. Filed there.
3. **Three rows for [Nim 2 and Nimony](../../two-compilers/)**: what a plugin for a whole module sees, how to
   compare a name in one, and what a template must spell out afterwards.
"""

nbNote("""
[Decision 0062](../../decisions/#0062-no-plugin-reads-a-program-s-formulas) is **proposed**: the library does not carry a plugin. The other way
is to ship `oneLoop()` as an extra for Nimony, for programs with long formulas on large arrays of floats. We chose against it because it
would be the first speed that only one of the two compilers has, and few formulas would use it.
""", nkQuestion, "For Pietro: is one compiler enough for an extra?")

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
