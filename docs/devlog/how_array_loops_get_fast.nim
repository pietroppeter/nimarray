## devlog: 25 Dec 2026 H perf.3 | How array loops get fast | Twelve libraries, languages and engines avoid temporaries, join loops and use vector instructions, each in its own way. Their ideas measured on nimarray's own loops, the two best tried in a copy of the library, and what to build first.
## kind: performance
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0054-plain-rows-first-then-reuse.md", "The record this post proposes.")

let here = docsDir / "devlog" / "data" / "how_array_loops_get_fast"
let measured = parseFile(here / "measured.json")

const million = 1_000_000

proc at(program: string; n: int; what: string): float =
  ## Nanoseconds an item: `what`, on `n` items, in one of the programs of measure.sh.
  for row in measured[program]["sizes"]:
    if row["n"].getInt == n: return row[what].getFloat
  raiseAssert program & " has no size " & $n
proc chain(program: string; n, ops: int; what: string): float =
  for row in measured[program]["rows"]:
    if row["n"].getInt == n and row["ops"].getInt == ops: return row[what].getFloat
  raiseAssert program & " has no such chain"
proc ns(x: float): string =
  ## Nanoseconds for a reader: two decimals under one, one under ten, none above.
  if x >= 9.95: $int(round(x))
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  else: formatFloat(x, ffDecimal, 2)
proc times(slow, fast: float): string =
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next line that is not
  ## indented: the code as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len and (lines[j].len == 0 or lines[j].startsWith(" ")): inc j
  lines[i ..< j].join("\n").strip(leading = false)
proc code(file: string; starts: varargs[string]): string =
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

let
  exprNow = at("library_now_release", million, "expression")
  exprNew = at("library_changed_release", million, "expression")
  exprNumpy = at("numpy", million, "expression")
  chainNow = at("library_now_release", million, "chain")
  chainNew = at("library_changed_release", million, "chain")
  chainNumpy = at("numpy", million, "chain")
  addNow = at("library_now_release", 1000, "add")
  addNew = at("library_changed_release", 1000, "add")
  walked = at("loop_danger", 1000, "walked")
  strided = at("loop_danger", 1000, "strided")

nbNote(&"""
- **nimarray can be about as fast as NumPy on arithmetic, with two changes.** A prototype of both, in a
  copy of the library, takes `a + b * c` on a million floats from {ns(exprNow)} nanoseconds an
  item to {ns(exprNew)}; NumPy takes {ns(exprNumpy)}. Twelve operations in a row go from
  {ns(chainNow)} to {ns(chainNew)}; NumPy {ns(chainNumpy)}.
- **First, the way the loops are written.** They read every number through a reference, and
  check every index in a normal build. Both keep the C compiler from doing several items at
  a time. The same loop over plain rows, checked once, is {times(addNow, addNew)} times
  faster on a thousand items.
- **Second, write over an array nobody needs any more.** Nim counts who holds each array, so
  the `+` of `a + b * c` can ask whether anybody else has `b * c`. It takes no macro, and
  works on Nim 2 and on Nimony.
- **Not worth it now**: vector instructions by hand, WebAssembly, typed arrays, one loop
  written by a macro. Each has a number below.
- **In a browser nobody counts**, so the second change does nothing there.
""", nkDone, "What was found")

nbText: """
## Three costs

[What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) measured one expression in
nimarray and left two steps on the roadmap: *No temporaries*, and *Faster loops*. This post comes
before them. It asks how others do it, and which of their ways fits an array whose dtype and
backend are only known when the program runs.

An operation on a large array pays for three things:

1. **The arithmetic**, item by item. A processor can add two, four or eight floats with one
   *vector instruction*, if the compiler sees that the loop allows it.
2. **The memory.** Beyond the processor's caches, numbers arrive more slowly than they are added.
3. **The temporaries.** `a + b * c` makes a whole array for `b * c`, uses it once and throws it
   away. It is new memory and one more walk through it.

## What others do

There are two questions: what happens to the temporary, and who writes the loop.
"""

nbMermaid("""flowchart LR
  E["a + b * c"] --> R["Reuse: write over the temporary. NumPy, ndarray, Lean, Koka"]
  E --> B["Blocks: 1024 items at a time. NumExpr, MonetDB/X100"]
  E --> J["Join when compiled: Eigen, Julia, Laser"]
  E --> K["Join when run: XLA, PyTorch, MLX"]
""", "Three ways to avoid the temporary, and who takes each. MLX records and evaluates later; its guide leaves compiling the graph for the future.")

nbText: """
| | what it does | what it needs |
|---|---|---|
| **NumPy** | writes over an operand with one owner, from 256 KB up | Python's count of references |
| **ndarray** (Rust) | `a + &b` writes into `a`, which is given away | ownership, written in the types |
| **Lean**, **Koka** | a pure update happens in place when nobody else holds the value | a count of references, and a compiler that moves |
| **NumExpr** | runs the expression a block at a time, on a small virtual machine | the expression, as text |
| **MonetDB/X100** | runs a database query a thousand values at a time, with loops compiled beforehand | a list of the loops to compile |
| **Eigen** (C++) | `a + b * c` is a type; the assignment writes one loop | types that say everything |
| **Julia** | `a .+ b .* c` is one loop, by the rules of the language | dots, and a compiler at run time |
| **Arraymancer**, **Laser** | `forEach x in a, y in b, z in c: x += y * z` | the loop's body, written by the user |
| **XLA** (JAX), **PyTorch** 2 | record the program, join operations, generate code | a compiler inside the program |
| **MLX** | records, and computes when a number is read | a graph |

Four of these reasons matter for us.

### NumPy asks who holds the array

The comment at the top of NumPy's `temp_elide.c` explains the trick. In Python a named array is
held by its name and by the call, so its count is at least two; "only temporaries can have a count of 1".
When the count is 1, `a + t` becomes `t += a`. It says the gain is "4x-6x" when the work then
stays in the caches.

The hard part is not the count. C code may call NumPy with an array of count 1 that it still
needs, so NumPy looks at the *call stack* to be sure that Python is the caller. That is slow, so
it does it only from 256 KB up.

### Eigen and Julia know the expression

In Eigen, as in the *expression templates* that Todd Veldhuizen described in 1995, `mat2 + mat3` computes nothing: it is an object whose C++ type says "a sum of two
matrices", and `mat1 = ...` compiles one loop for that type. Julia asks for a dot on every
operation, and [Steven Johnson's article](https://github.com/JuliaLang/www.julialang.org/blob/85a0f36/blog/2017/01/moredots.md)
says why: `X + Y` "could send an email or open a plotting window, for all the compiler
knows". The dots make joining "a *syntactic guarantee*, not a compiler optimization".

Both need the type of the numbers when the loop is compiled. nimarray's dtype is a
value, by [decision 0011](../../decisions/): one `Array` holds bytes or floats, so there is no
loop to write yet when `a + b * c` is compiled.

### NumExpr and X100 go in the middle

NumExpr's guide describes two extremes: whole arrays, which waste memory, and one item at a
time, which spends its time deciding what to do. It does "chunks of elements at a time". The
decision is made once per block, and the temporary is one small block that never leaves the
nearest cache. (The guide says 4096 items; the source at the commit read has 1024.)

Databases came to the same place. In 2005 Peter Boncz, Marcin Zukowski and Niels Nes compared
two engines: one takes a query row by row, and spends its time deciding; the other, MonetDB, takes
whole columns, and waits for memory. Their X100 takes "vectors" of 1024 values. Like nimarray, it
learns the operation only when the query runs, so its loops are compiled beforehand, one for each
operation and type. It also compiles a few *joined* ones, for expressions known to matter, such as
`(x - y)^2 / z`.

### Laser splits the loop in two

Mamy Ratsimbazafy's Laser, the loops under Arraymancer, writes the body of a loop twice: for arrays that
lie straight in memory, with a hint to use vector instructions, and for any strides. It takes the address of each
array's numbers once, before the loop. This is the part nimarray lacks.

## One loop, by hand

nimarray's loop today, reduced to one dtype and one operation:
"""

nbText: code("one_loop.nim", "proc walked")

nbText: """
It looks harmless. The same loop, with the rows taken out of their references before it starts:
"""

nbText: code("one_loop.nim", "proc strided")

nbSvg(barChart(@[
  Bar(name: "as in nimarray, checks on (-d:release)", value: at("loop_release", 1000, "walked"), colour: 0),
  Bar(name: "as in nimarray, checks off (-d:danger)", value: walked, colour: 0),
  Bar(name: "plain rows, checks on", value: at("loop_release", 1000, "strided"), colour: 2),
  Bar(name: "plain rows, checks off", value: at("loop_release", 1000, "unchecked"), colour: 2),
  Bar(name: "the same, with the widest instructions", value: at("loop_release", 1000, "cloned"), colour: 1)],
  "nanoseconds an item, a thousand float64, on C",
  "Bar chart: one sum written five ways, in nanoseconds an item"),
  &"**One sum, on a thousand floats.** Either change alone is not enough: with a check at each item the plain rows are no faster. With both, {ns(at(\"loop_release\", 1000, \"unchecked\"))} ns instead of {ns(at(\"loop_release\", 1000, \"walked\"))}.")

nbText: &"""
Two things were in the compiler's way.

**The check.** A build with `-d:release`, which is how most programs are built, checks every
index. A loop that may stop at any item cannot do four at once. The remedy is one check before the
loop, of the first and the last position of each row, and no check inside, whatever
the user's build is.

**The reference.** `x.items[i]` means: find the row, then read the item. Nim tells gcc that any
write may change anything (`-fno-strict-aliasing`), so after writing one number gcc must find
the row again. Taking the rows out first removes the doubt. Nimony does not pass that option, and its
floats are fast both ways ({ns(at("loop_nimony", 1000, "walked"))} and
{ns(at("loop_nimony", 1000, "strided"))} ns). Its bytes are not, since in C a byte may overlap anything:
{ns(at("loop_nimony", 1000, "bytes_walked"))} against {ns(at("loop_nimony", 1000, "bytes_strided"))}.

For bytes the difference is larger, because one instruction holds more of them:

| a thousand bytes, on C | ns an item |
|---|---:|
| as in nimarray, checks on | {ns(at("loop_release", 1000, "bytes_walked"))} |
| as in nimarray, checks off | {ns(at("loop_danger", 1000, "bytes_walked"))} |
| plain rows, checks off | {ns(at("loop_release", 1000, "bytes_unchecked"))} |

### Wider instructions

NumPy compiles its loops several times, for several families of processors, and picks
one when it starts. gcc can do the same for a function with one attribute, `target_clones`, so it
was easy to measure:

| floats, on C | a thousand | a hundred thousand | a million |
|---|---:|---:|---:|
| plain rows | {ns(at("loop_release", 1000, "unchecked"))} | {ns(at("loop_release", 100_000, "unchecked"))} | {ns(at("loop_release", million, "unchecked"))} |
| the same, up to AVX-512 | {ns(at("loop_release", 1000, "cloned"))} | {ns(at("loop_release", 100_000, "cloned"))} | {ns(at("loop_release", million, "cloned"))} |

It gains a third while the arrays fit in the nearest cache, and nothing after: there the processor
waits for memory. The instructions every 64-bit PC has are enough for `+` and `*`.

They are not enough for `exp`:

| `exp`, a million floats | ns an item |
|---|---:|
| nimarray | {ns(at("library_now_release", million, "exp"))} |
| NumPy, kept to its baseline instructions | {ns(at("numpy_baseline", million, "exp"))} |
| NumPy, with AVX-512 | {ns(at("numpy", million, "exp"))} |

There the arithmetic is the cost, and NumPy has its own `exp`, written for each
processor. That is a piece to borrow one day, not to write now, and its last bits
would depend on the processor.

## Several operations

Now a chain, `(a * b + a) * b + a` and so on, up to twelve operations. It was written by hand in the four
ways of the diagram, on rows that are already plain:
"""

nbText: code("chains.nim", "proc overTheLast", "proc inBlocks")

nbSvg(barChart(@[
  Bar(name: "a new array for each operation", value: chain("chains_c", million, 12, "new"), colour: 0),
  Bar(name: "reuse: each answer over the last", value: chain("chains_c", million, 12, "over"), colour: 2),
  Bar(name: "blocks of 1024 items", value: chain("chains_c", million, 12, "blocks_1024"), colour: 2),
  Bar(name: "one joined loop", value: chain("chains_c", million, 12, "joined"), colour: 1)],
  "nanoseconds an item for twelve operations, a million float64, on C",
  "Bar chart: twelve operations in a chain, four ways, in nanoseconds an item"),
  "**Twelve operations, a million floats.** Reuse halves the time. Blocks and the joined loop go further, since the numbers stay in the cache between operations.")

block:
  var table = "| a million floats, ns an item | 2 operations | 4 | 12 |\n|---|---:|---:|---:|\n"
  for (name, what) in [("a new array each time", "new"), ("reuse", "over"), ("blocks of 1024", "blocks_1024"), ("one joined loop", "joined")]:
    table.add &"| C: {name} |"
    for ops in [2, 4, 12]: table.add " " & ns(chain("chains_c", million, ops, what)) & " |"
    table.add "\n"
  for (name, what) in [("a new array each time", "new"), ("reuse", "over"), ("blocks of 1024", "blocks_1024"), ("one joined loop", "joined")]:
    table.add &"| browser: {name} |"
    for ops in [2, 4, 12]: table.add " " & ns(chain("chains_browser", million, ops, what)) & " |"
    table.add "\n"
  nbText: table

nbText: &"""
The post on `a + b * c` found that a joined loop gains almost nothing over blocks. That is
true of two operations. On twelve it is {times(chain("chains_c", million, 12, "blocks_1024"), chain("chains_c", million, 12, "joined"))}
times faster, because it keeps the numbers in the processor's registers and never writes them down.
The authors of X100 give the same reason for their joined loops, which "often perform twice as fast".

Reuse is the least of the three on long chains, and still the one to do first. It
works on ordinary expressions, computed at once, with no recording. Most formulas have two to
four operations.

**The size of a block** matters little up to 1024 items, and costs more above, when the
rows no longer fit in the nearest cache. X100's authors found the same on the processors of 2005: 1000
was best, and anything from 128 to 8192 worked well.

| items in a block | 64 | 256 | 1024 | 4096 | 16384 | 65536 |
|---|---:|---:|---:|---:|---:|---:|
| twelve operations, ns an item | {ns(chain("chains_c", million, 12, "blocks_64"))} | {ns(chain("chains_c", million, 12, "blocks_256"))} | {ns(chain("chains_c", million, 12, "blocks_1024"))} | {ns(chain("chains_c", million, 12, "blocks_4096"))} | {ns(chain("chains_c", million, 12, "blocks_16384"))} | {ns(chain("chains_c", million, 12, "blocks_65536"))} |

## Who holds this array?

Reuse is safe only when nobody will look at the operand again. The earlier post called this
the hard part, and thought of a macro on Nim 2 and a plugin on Nimony that read the program's
text. NumPy, Lean and Koka suggest something simpler: count.

Nim 2 (on C) and Nimony both count the owners of a `ref`. The count alone does not tell a
temporary from a variable, since a variable lends its array to a procedure without adding
to it. But a procedure can say it wants to *own* its argument, with `sink`. Then the compiler
does one of two things:

- the argument is not used again, as `b * c` in `a + b * c`: it is handed over, and has one owner;
- the argument is used again: it gets one more owner, and the count says so.

So the operator only has to ask. This is the toy's sum, whole:
"""

nbText: code("reuse.nim", "proc free", "proc `+`*")

nbText: """
Unlike NumPy, it needs no look at the call stack: the compiler guarantees what
`sink` means. So it can serve small arrays too. It also sees more than NumPy does. After
`let t = b * c`, a last use of `t` in `t + a` hands `t` over, though it has a name.

The danger is an array overwritten while somebody still reads it. So the toy ran on
thirteen cases, most of them attempts to make it go wrong:
"""

block:
  var table = "| case | new arrays | written over | numbers |\n|---|---:|---:|---|\n"
  for line in lines(here / "reuse_check.txt"): table.add "| " & line & " |\n"
  nbText: table

nbText: """
Every number is right, on Nim 2 with both of its counting memory managers (`--mm:orc`, the
default, and `--mm:arc`) and on Nimony. Nimony differs in one line: in `x = x + a` it does not
hand `x` over, so it makes three arrays more. When the answer is not sure, the operator makes a new
array, which is what happens today.

Nim's documentation of `isUniqueRef` warns that the count "is subject to lots of
optimizations", so these cases have to become tests, on both compilers.
"""

nbNote("""
On JavaScript the browser's own garbage collector keeps no count, so there is nothing to ask. The toy
answers "somebody holds it" and makes a new array each time.
""", nkWarning, "Not in a browser")

nbText: """
## Both, in a copy of the library

A loop by hand is not a library. So both changes went into a copy of nimarray:
`prototype.diff`, about two hundred lines with their context. It covers `+ - * /` on float64,
and `+ - *` on uint8 for the loops alone. All the library's tests pass with it on Nim 2,
the comparison with NumPy's values included.
"""

nbSvg(barChart(@[
  Bar(name: "a + b * c: nimarray today", value: exprNow, colour: 0),
  Bar(name: "a + b * c: with the prototype", value: exprNew, colour: 2),
  Bar(name: "a + b * c: NumPy", value: exprNumpy, colour: 1),
  Bar(name: "twelve operations: nimarray today", value: chainNow, colour: 0),
  Bar(name: "twelve operations: with the prototype", value: chainNew, colour: 2),
  Bar(name: "twelve operations: NumPy", value: chainNumpy, colour: 1)],
  "nanoseconds an item, a million float64, on C, -d:release",
  "Bar chart: nimarray today, with the prototype, and NumPy, in nanoseconds an item"),
  "**The library itself, before and after.** Built as most programs are, with `-d:release`.")

block:
  var table = "| ns an item | today | prototype | NumPy |\n|---|---:|---:|---:|\n"
  for (name, n, what) in [("`a + b`, 1,000 floats", 1000, "add"), ("`a + b`, 1,000,000 floats", million, "add"),
                          ("`p + q`, 100,000 bytes", 100_000, "add_bytes"),
                          ("`a + b * c`, 10 floats", 10, "expression"), ("`a + b * c`, 1,000 floats", 1000, "expression"),
                          ("twelve operations, 10 floats", 10, "chain"), ("twelve operations, 1,000 floats", 1000, "chain")]:
    table.add &"| {name} | {ns(at(\"library_now_release\", n, what))} | {ns(at(\"library_changed_release\", n, what))} | {ns(at(\"numpy\", n, what))} |\n"
  nbText: table

nbText: &"""
Ten items gain only where there are temporaries: one operation alone still costs about
{int(round(at("library_changed_release", 10, "add") * 10))} ns, whatever it computes. That is the
subject of the side quest *The price of a small array*.

With `-d:danger` the library is already faster today ({ns(at("library_now_danger", million, "expression"))}
ns for `a + b * c` on a million), and ends in the same place
({ns(at("library_changed_danger", million, "expression"))}). The prototype gives a careful build
the speed of a careless one.

One trap on the way. The bytes were first computed as the library does, through 64 bits. They stayed about eight
times slower than the loop by hand: the kernel was a procedure that might raise,
so Nim looked for an error after every item. Added as bytes, they wrap around by themselves.

What the prototype does not touch is still slow with checks on: comparing two arrays takes
{ns(at("library_now_release", million, "less"))} ns an item against NumPy's {ns(at("numpy", million, "less"))},
and `sqrt` {ns(at("library_now_release", million, "sqrt"))} against {ns(at("numpy", million, "sqrt"))}.

## In a browser

Three things could hold a row of numbers there. Written in plain JavaScript, with two small C loops
compiled to WebAssembly:

| `a + b`, ns an item | 1,000 floats | 1,000,000 floats | 1,000 bytes | 1,000,000 bytes |
|---|---:|---:|---:|---:|
| a plain array, what `nim js` uses | {ns(at("rows_browser", 1000, "plain"))} | {ns(at("rows_browser", million, "plain"))} | | |
| a typed array | {ns(at("rows_browser", 1000, "typed"))} | {ns(at("rows_browser", million, "typed"))} | {ns(at("rows_browser", 1000, "typed_bytes"))} | {ns(at("rows_browser", million, "typed_bytes"))} |
| WebAssembly | {ns(at("rows_browser", 1000, "wasm"))} | {ns(at("rows_browser", million, "wasm"))} | {ns(at("rows_browser", 1000, "wasm_bytes"))} | {ns(at("rows_browser", million, "wasm_bytes"))} |
| WebAssembly, vector instructions | {ns(at("rows_browser", 1000, "wasm_simd"))} | {ns(at("rows_browser", million, "wasm_simd"))} | {ns(at("rows_browser", 1000, "wasm_simd_bytes"))} | {ns(at("rows_browser", million, "wasm_simd_bytes"))} |

For floats the engine already does well, and a new typed array costs more than a new plain one
({ns(at("rows_browser", million, "typed_new"))} against {ns(at("rows_browser", million, "plain_new"))}
ns an item for the sum into new memory). WebAssembly pays off for bytes. It is a reason for a
backend of its own one day, not for changing the reference one.

The slow thing there is ours. A 64-bit integer in `nim js` is a BigInt, an integer of any size,
and the kernels compute bytes through 64 bits. By hand, a million bytes added that way take
{ns(at("loop_browser", million, "bytes_widened"))} ns an item, and
{ns(at("loop_browser", million, "bytes_straight"))} added as they are.

And one more trap of `nim js`, after the one found by the last post: `move` and `swap` of two
seqs copy every number. A loop that hands a seq on should keep it behind a `ref`.

## A recommendation

This is what decision 0054 proposes, in order.

1. **Loops over plain rows**, checked once at their two ends. Everything else uses them.
2. **Operators write over an operand nobody else holds**, by asking for the count.
3. **`+=` truly in place**, with the same loops.
4. **Blocks of 1024 for the backend that records.** The tape already has the
   expression, and it is the way to go beyond NumPy on long chains.

And what not to try now, with the reason:

- **One loop written by a macro.** The fastest on long chains, but the loop has to be compiled for a dtype
  that is not known then. Blocks give most of it. If a few expressions turn out to matter, X100's way fits
  better: their joined loops compiled into the library, for each dtype.
- **Vector instructions by hand, or chosen when the program runs.** A third, in the nearest cache only.
- **Typed arrays or WebAssembly in the reference implementation.** Nothing for floats.
- **Threads.** Not measured. The arrays would have to be large, a count of references is one more thing to
  protect, and NumPy's own arithmetic does without.
"""

nbNote("""
Two points of decision 0054 deserve a look. The checks inside the library's loops go away in
every build, also in one that asked for them, and one check per run stands in their place. And a temporary is recognised by
counting its owners, which Nim 2 and Nimony can do and JavaScript cannot, so the same formula makes more arrays in a browser.

**Pietro's answer**, 25 December 2026: yes to both.
""", nkQuestion, "For Pietro: decision 0054")

nbFold "How it was measured":
  nbText: &"""
`measure.sh` in the post's folder builds and runs everything in about a minute and writes `measured.json`, which
this page reads; the page times nothing when it is built. An operation is repeated for at least 10
ms and the time divided; that is one round, and the number kept is the fastest of nine. Answers are
compared before or after they are timed.

The library is timed at commit `{measured["commit"].getStr}`, as it is and with `prototype.diff`. In `one_loop.nim` the
answer goes where an answer already is, so new memory is not in those numbers; in `library.nim` it is.

Machine: {measured["machine"].getStr}. {measured["tools"].getStr}. NumPy 2.5.5, a second time with
`NPY_DISABLE_CPU_FEATURES` set to every group above its baseline. The machine is shared and not
quiet: on C a number can move by a tenth or two between runs, in the browser by one or two. Read the ratios.
"""

nbText: """
## What was checked, and what was not

- Checked: every number is in `measured.json`. The thirteen cases ran on Nim 2 and on Nimony. The library's
  tests ran on the prototype, on Nim 2 only.
- The prototype was not built with Nimony or for JavaScript, where it does not compile as it is.
- Only gcc, on one processor from Intel, and only Chromium. Apple's processors, clang and MSVC were not tried.
- Only arrays that lie straight in memory. A transposed or broadcast operand is one short run after another,
  and gains less.
- What XLA, PyTorch and X100 gain was not measured, only read.
- The thirteen cases miss one, an array used twice in one line: `maximum(t, t + a)` gives wrong numbers on
  Nim 2 when `+` takes over a named operand. [An array nobody can name](../an-array-nobody-can-name/) has
  the case, and the rule the library follows.

## What this changes for nimarray

- **The two steps are rewritten** on the [roadmap](../../roadmap/). *No temporaries* starts with
  the loops, since writing over an operand needs them, and no longer needs a macro or a plugin. *Faster loops* takes the
  same change to comparisons, functions of one array, conversions and reductions.
- **The page [Nim 2 and Nimony](../../two-compilers/) has two new rows**: asking for the owners of a
  reference, and loops that read through one.
- **Nothing changes in `src/`** in this step.

## Sources

- NumPy 2.5.5: [`temp_elide.c`](https://github.com/numpy/numpy/blob/v2.5.5/numpy/_core/src/multiarray/temp_elide.c), the
  reuse of a temporary; [the release notes of 1.13](https://github.com/numpy/numpy/blob/v2.5.5/doc/source/release/1.13.0-notes.rst);
  [how the CPU dispatcher works](https://github.com/numpy/numpy/blob/v2.5.5/doc/source/reference/simd/how-it-works.rst) and
  [its build options](https://github.com/numpy/numpy/blob/v2.5.5/doc/source/reference/simd/build-options.rst).
- NumExpr: [how it works](https://github.com/pydata/numexpr/blob/d7c9750/doc/intro.rst) and
  [the size of its blocks](https://github.com/pydata/numexpr/blob/d7c9750/numexpr/numexpr_config.hpp).
- Peter Boncz, Marcin Zukowski and Niels Nes, [MonetDB/X100: Hyper-Pipelining Query Execution](https://www.cidrdb.org/cidr2005/papers/P19.pdf),
  CIDR 2005: the two extremes, the joined loops (section 4.2) and the size of a block (section 5.1.1).
- Eigen: [lazy evaluation and aliasing](https://gitlab.com/libeigen/eigen/-/blob/52aa47b/doc/TopicLazyEvaluation.dox). Veldhuizen's idea is described here after Klaus Iglberger and others,
  [Expression Templates Revisited](https://arxiv.org/abs/1104.1729); the article of 1995 was not read.
- Julia: [More Dots: Syntactic Loop Fusion in Julia](https://github.com/JuliaLang/www.julialang.org/blob/85a0f36/blog/2017/01/moredots.md),
  by Steven G. Johnson.
- Arraymancer's [`forEach`](https://github.com/mratsim/Arraymancer/blob/544515d/src/arraymancer/laser/strided_iteration/foreach.nim) and
  [Laser](https://github.com/mratsim/laser/blob/d310294/README.md), by Mamy Ratsimbazafy.
- ndarray: [the operators](https://github.com/rust-ndarray/ndarray/blob/53df84a/src/impl_ops.rs), one for each way of giving or lending an operand.
- [Counting Immutable Beans](https://arxiv.org/abs/1908.05647), by Sebastian Ullrich and Leonardo de Moura (Lean), and the abstract of
  [Perceus](https://www.microsoft.com/en-us/research/publication/perceus-garbage-free-reference-counting-with-reuse/) (Koka).
- [XLA's architecture](https://github.com/openxla/xla/blob/db7aa29/docs/architecture.md); [PyTorch 2](https://pytorch.org/get-started/pytorch-2-x/);
  MLX on [lazy evaluation](https://github.com/ml-explore/mlx/blob/62eeb3b/docs/src/usage/lazy_evaluation.rst).
- Nim on [destructors and `sink`](https://github.com/nim-lang/Nim/blob/cf25ac0/doc/destructors.md); gcc 14 on
  [`target_clones`](https://github.com/gcc-mirror/gcc/blob/releases/gcc-14/gcc/doc/extend.texi).
- V8 on [WebAssembly's vector instructions](https://github.com/v8/v8.dev/blob/031a657/src/features/simd.md).
"""

nbSave
