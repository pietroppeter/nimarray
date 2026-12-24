## devlog: 24 Dec 2026 A | One array, two backends | The step The concepts: an array is one type that carries its dtype and its backend as values, the concepts check the backends inside the library, and two measurements say what that costs.
## kind: build
import std/[strutils, strformat, json, os, tables]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import nimarray/concepts
import ../../tools/[difftest, referee]
import ../../reference/values/index

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "one_array_two_backends"
let measured = parseFile(here / "measurements.json")

# the conformance test, run when the page is built
let promotionTally = promotion(true)
var backendTallies: seq[(string, Tally)]
for b in Backend: backendTallies.add (name(b), conformance(b, true))
doAssert promotionTally.errors == 0
for bt in backendTallies: doAssert bt[1].errors == 0, bt[0]

# the ladder: nanoseconds per call, by target, size and variant
var ladder: Table[string, float]
for r in measured["ladder"]:
  ladder[r["target"].getStr & "/" & $r["n"].getInt & "/" & $r["variant"].getInt] = r["ns_per_call"].getFloat
proc ns(target: string; n, variant: int): float = ladder[target & "/" & $n & "/" & $variant]
proc times(a, b: float): string = formatFloat(a / b, ffDecimal, 1)
proc nsText(x: float): string =
  if x >= 100000: $int(x / 1000 + 0.5) & " µs"
  elif x >= 1000: formatFloat(x / 1000, ffDecimal, 1) & " µs"
  else: $int(x + 0.5) & " ns"

var compile: Table[string, JsonNode]
for r in measured["compile"]: compile[r["compiler"].getStr & "/" & r["style"].getStr] = r
proc percentMore(compiler, field: string): string =
  let a = compile[compiler & "/generic"][field].getFloat
  let b = compile[compiler & "/runtime"][field].getFloat
  $int((a / b - 1.0) * 100.0 + 0.5)
let nFunctions = measured["compile"][0]["functions"].getInt

# the cases added for this step: an addition of two different dtypes
var mixedCases = 0
for item in referenceValues():
  if item[0] == "add":
    for c in parseReference(item[1]).cases:
      if c.label.startsWith("mixed/"): inc mixedCases
doAssert mixedCases > 0
var startedEntries = 0
for f in parseFile(docsDir / "data" / "coverage.json")["functions"]:
  if f["status"].getStr == "started": inc startedEntries

var refused = 0
var ok = false
for a in DType:
  for b in DType:
    discard promote(a, b, ok)
    if not ok: inc refused

nbText: &"""
Yesterday the roadmap said that an array would be *a set of concepts that a backend satisfies*,
with every function generic over them. This morning Pietro decided three things that change
that: the element type is a value, the dtype ([decision 0011](../../decisions/)); the backend
is a value too, chosen when the program runs, from a closed set, reached directly
([decision 0015](../../decisions/)); and this step measures what that costs
([decision 0016](../../decisions/)). This post is the step: the first array of nimarray,
small and on toy backends, built to find out what the concepts become.

## The findings, first

- **An array is one type, `Array`.** Its dtype and its backend are values you can read and
  print. The same program runs on two backends without a generic anywhere in it.
- **The concepts stay, and move inside.** They no longer describe what a user's function
  accepts. They describe what a backend must have, and the compiler checks it, on Nim 2 and on
  Nimony. A user's program never names one.
- **Two toy backends pass one conformance test**: {backendTallies[0][1].casesCompared} cases of
  the referee each, {backendTallies[0][1].values} values, on Nim, on Nimony and on JavaScript,
  and the promotion table agrees with NumPy on {promotionTally.casesCompared} pairs of dtypes
  ({refused} are refused on purpose).
- **Choosing at run time is cheap on C.** Adding two arrays of four numbers costs
  {nsText(ns("c", 4, 1))} with nothing chosen at run time, {nsText(ns("c", 4, 3))} with the dtype
  and the backend chosen, and {nsText(ns("c", 4, 4))} through a table of functions. On 10000
  numbers the difference between reaching directly and through a table is gone.
- **It is not cheap on JavaScript, for another reason**: Nim's JavaScript backend copies an
  object that is returned inside another object. That is a finding for the next step, not
  against the decision.
- **Generic over the backend compiles slower even with toy backends**: {percentMore("nim", "clean_s")}%
  more on Nim and {percentMore("nimony", "clean_s")}% more on Nimony, for a program of
  {nFunctions} small functions.
- **An error is where the two compilers differ most.** On Nimony a function that can raise
  must be marked, and so must every caller. What a failure does was a question for Pietro,
  below, and he answered it: raise on both, with a switch for the other way.

## What an array is now

Here is the whole idea in a few lines. `asarray` makes an array from a seq; `dtype` and
`backend` say what it holds and where.
"""

nbCode:
  let a = asarray(@[1.0, 4.0, 9.0])
  let b = asarray(@[1, 2, 3], dtInt32)
  echo a, " holds ", name(dtype(a)), " on the backend ", name(backend(a))
  echo b, " holds ", name(dtype(b))
  let c = sqrt(a) + b
  echo c, " holds ", name(dtype(c))

nbText: """
`a` and `b` have the same type, `Array`, although one holds 64-bit floats and the other 32-bit
integers. In Arraymancer they would be a `Tensor[float]` and a `Tensor[int32]`, two types, and
`sqrt(a) + b` would not compile until one was converted. Here the addition looks at the two
dtypes when it runs, finds the dtype that holds both (a `float64`, NumPy's answer), converts,
and adds.

The second value an array carries is its backend: the part of the library that holds the
numbers and does the arithmetic. There are two today, and both are toys.
"""

nbCode:
  for where in Backend:
    let x = asarray(@[1.0, 4.0, 9.0], dtFloat64, where)
    let y = sqrt(x) * x - x
    echo name(backend(y)), ": ", y

nbText: """
The loop runs the same three lines on each backend. Nothing in them is generic, and nothing
names a backend except the line that makes the first array.

## What two dtypes become

When two arrays of different dtypes meet, the answer has one dtype. Which one is called
*promotion*. The Array API standard has a table for it, with holes: it says nothing about an
integer with a float, or a bool with a number. [Decision 0012](../../decisions/) fills the
holes with NumPy's answers, except one: `uint64` with a signed integer, where NumPy answers
`float64` and nimarray refuses.
"""

nbCode:
  echo resultType(dtInt8, dtInt32)      # the wider of two signed integers
  echo resultType(dtUint8, dtInt8)      # a signed integer that holds both
  echo resultType(dtInt16, dtFloat32)   # a float32 holds every int16
  echo resultType(dtInt32, dtFloat32)   # a float32 does not hold every int32
  var fits = false
  discard promote(dtUint64, dtInt8, fits)
  echo "uint64 with int8: ", (if fits: "promoted" else: "refused")

nbText: &"""
The rule is short enough to say. A bool takes the other's dtype. Two integers of the same
family take the wider. A signed and an unsigned integer take the signed type that holds both,
and there is none for `uint64`. An integer beside a float becomes a float that holds it
exactly when there is one: 32 bits for an integer of 8 or 16 bits, 64 otherwise. The referee
does not trust the rule: it asked NumPy for all {promotionTally.casesCompared} pairs
(`reference/values/result_type_values.nim`) and compares each one.
"""

nbFold "The whole table: a row with a column":
  var header = "| | "
  var rule = "| --- | "
  for b in DType:
    header.add name(b).replace("complex", "c").replace("float", "f").replace("uint", "u").replace("int", "i").replace("bool", "b") & " | "
    rule.add "--- | "
  var table = header & "\n" & rule & "\n"
  for a in DType:
    table.add "| **" & name(a) & "** | "
    for b in DType:
      let t = promote(a, b, ok)
      table.add (if ok: name(t).replace("complex", "c").replace("float", "f").replace("uint", "u").replace("int", "i").replace("bool", "b") else: "refused") & " | "
    table.add "\n"
  nbText table & "\nShort names: `b` bool, `i8` int8, `u8` uint8, `f32` float32, `c64` complex64."

nbText: """
## What became of the concepts

A *concept* in Nim is a list of things a type must be able to do. A function can then ask for
"any type that can do these", instead of one type by name. The plan was to describe an array
that way, and to write `add`, `sqrt` and the rest for any type that fits. Then the compiler
makes a copy of each function for each backend, and the backend becomes part of the type of
every array and of every function that takes one. That is what Burn, a Rust library, undid in
October, and what decision 0015 does not do.

So what are the concepts for, if a user's function takes an `Array` and nothing else? They
moved one floor down. Each backend has an array type of its own, which a user never sees, and
the concepts say what that type must have:
"""

nbCode:
  type
    StoredSketch = concept
      proc dtype(a: Self): DType
      proc shape(a: Self): seq[int]
      proc load(a: var Self; v: Values)
      proc values(a: Self): Values

nbText: """
That is `Stored`, copied from `src/nimarray/concepts.nim`: every backend's array says what it
holds, and numbers can be put in and taken out. There are two more, one per capability:
`Elementwise` (apply an operation to every element, convert a dtype) and `Indexed` (read or
write one element in place). A backend satisfies the ones it can.

One module, `src/nimarray/backend.nim`, is the only place that knows the backends. It reaches
each of them through small procedures that are generic over a concept. If a backend lacks a
requirement, that module does not compile.
"""

nbMermaid """flowchart TD
  U[your program: Array] --> F[functions.nim: add, sqrt, ... written once]
  F --> B[backend.nim: the one module that knows the backends]
  B -->|checked by the concepts| T[toy: computes]
  B -->|checked by the concepts| P[tape: records]
  C[conformance test: the referee's cases] -.-> T
  C -.-> P
""", "A function of the standard is written once. One module chooses the backend, with a case. The concepts check each backend when the library is compiled; the conformance test checks its values."

nbText: """
To see a concept at work, here is a type of our own that has what `Stored` asks, and a
procedure that accepts anything `Stored`.
"""

nbCode:
  type Bare = object
    n: int
  proc dtype(a: Bare): DType = dtBool
  proc shape(a: Bare): seq[int] = @[a.n]
  proc load(a: var Bare; v: Values) = a.n = len(v)
  proc values(a: Bare): Values = emptyValues(dtBool, @[0])

  proc describe[B: Stored](a: B): string =
    "holds " & name(dtype(a)) & ", shape " & shapeText(shape(a))
  echo describe(Bare(n: 3))

nbNote("""
Take `load` away from `Bare` and the last line does not compile, on either compiler. Nim 2
says *type mismatch*; Nimony says *Bare does not match constraint Stored*. Neither says which
requirement is missing, which the page [Nim 2 and Nimony](../../two-compilers/) already knew:
that is why each concept is tested with a small type like this one
(`tests/test_backends.nim`).
""", nkDone, "Checked on both compilers")

nbText: """
## Two toy backends

A design with one backend proves nothing about choosing a backend. So there are two, and they
are as different as two small backends can be.

**`toy` computes.** Its array is the numbers and nothing else, and each operation loops over
them at once. It stands in for the reference CPU backend, which is the next step.

**`tape` records.** An operation on a tape array computes nothing: it writes a line on a
tape, with the dtype and the shape the answer will have. The tape runs only when somebody
reads the numbers. That is how a backend looks when it compiles the work first, or sends it to
a GPU. The tape backend is `Stored` and `Elementwise`, and not `Indexed`: there is no element
to write to until the tape has run.
"""

nbCode:
  let t = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape)
  let u = t * t + t                     # recorded, not computed
  echo name(dtype(u)), " ", shapeText(shape(u))   # known without running
  echo u                                # reading the numbers runs the tape
  echo "toy indexed: ", has(bkToy, capIndexed), ", tape indexed: ", has(bkTape, capIndexed)
  echo "an element of the tape fails: ", fails(item(u, @[0]))
  echo "two backends in one call fail: ", fails(u + asarray(@[1.0, 2.0, 3.0]))
  echo "moved first, it works: ", to(u, bkToy) + asarray(@[1.0, 2.0, 3.0])

nbText: &"""
The last three lines are what decision 0015 warned about: mistakes that a type parameter
would have caught when compiling are now found when the program runs. Each has a message that
names the backend, a test, and a way to ask first (`has`).

## The conformance test

[Decision 0015](../../decisions/) says that every backend passes the same conformance test,
against the referee's values. It is `tools/conformance.nim`, and it replaces what the referee
compared until today (Nim's own arithmetic, one number at a time). For each backend it takes
each case NumPy answered, makes arrays on that backend, calls the library, and compares the
dtype, the shape and every value. It ran when this page was built:
"""

block:
  type Row = object
    backend: string
    functions, cases, values, errors: int
  var rows: seq[Row]
  for bt in backendTallies:
    rows.add Row(backend: "`" & bt[0] & "`", functions: bt[1].compared, cases: bt[1].casesCompared,
                 values: bt[1].values, errors: bt[1].errors)
  let t = tabella(rows):
    colsLabel {"functions": "functions compared", "cases": "cases", "values": "values", "errors": "errors"}
    fmtMarkdown "backend"
    optCssTheme()
  nbTable t

nbText: &"""
Among the cases are {mixedCases} that were added for this step
before the code, as the rules ask: an addition of every two real dtypes that may meet, so that
promotion is checked with values and not only with names. `sum` has cases and no function yet.
The same numbers come out on Nimony and on JavaScript, where the tests run it too
(`tests/test_referee.nim`).

## When something does not fit

Two shapes that do not fit. A square root of integers. `uint64` with `int8`. These are found
when the program runs, so the library needs to do something when it finds one. Here the two
compilers part ways more than anywhere else so far.

On Nim 2 any procedure may raise an exception, and whoever called it may catch it. On Nimony
a routine that can raise must say so with a pragma, `raises`, and so must every routine that
calls it, up to the one that catches it. Since `a + b` can fail on two shapes, that would mark
every function of the library, and every function of a user's program that adds two arrays.
Nimony does not do that to itself: an index out of range stops the program.

So the step first chose this, in one small module (`src/nimarray/compat/failing.nim`): every
failure goes through one procedure, `fail`. On Nim 2 it raised `ArrayError`, which can be
caught. On Nimony it stopped the program with the message. And every check has a twin that
answers instead of failing, as `promote` above, for code that wants to ask first. Then Pietro
answered the question below, and the code changed before this post was merged: a failure now
raises on both, and a switch gives the other behaviour.
"""

nbCode:
  try:
    discard asarray(@[1.0, 2.0]) + asarray(@[1.0, 2.0, 3.0])
  except ArrayError as e:
    echo e.msg
  try:
    discard asarray(@[1], dtUint64) + asarray(@[1], dtInt8)
  except ArrayError as e:
    echo e.msg

nbNote("""
What should a failure do: two shapes that do not fit, a dtype a function is not defined for?

1. **Raise on Nim 2, stop the program on Nimony** (what the code does today,
   [decision 0019](../../decisions/), proposed). A wrong program can recover on Nim 2 and
   stops on Nimony; code for both asks first. No function is marked on Nimony.
2. **Raise on both.** The same behaviour everywhere, and on Nimony every function that
   touches an array carries `raises`, in the library and in a user's program, or sits in a
   `try`.
3. **Stop the program on both.** The same behaviour everywhere, nothing to mark, and nothing
   to catch on Nim 2 either.

A fact against the choice made here: scikit-learn's own tests check that wrong input raises an
error, hundreds of times (`pytest.raises`). Those errors come mostly from scikit-learn's own
checks of its input, which a port can write as questions asked first. The policy is one
procedure, so changing it later touches one module.

**Pietro's answer** (24 December 2026): raise on both, as yammy does, because nimarray should
feel familiar to a Python user; and make it easy to revert, or better, let the user pick.
[Decision 0019](../../decisions/) is accepted that way. A failure raises `ArrayError` on Nim
2 and on Nimony, with its message. A program built with `-d:nimarrayStop` gets answer 3
instead. On Nimony, a procedure of yours that computes with arrays is marked
`{{.raises: ArrayError.}}`, or the program uses the switch: an unmarked one does not compile.
Checked on the three targets, and on Nimony both ways.
""", nkQuestion, "For Pietro: what does a failure do?")

nbText: &"""
## What the choice at run time costs

[Decision 0016](../../decisions/) asked for two numbers, measured once. Both are in
`docs/devlog/data/one_array_two_backends/`, with the program that made them (`measure.py`).
They come from a small cloud machine: read the ratios.

### Reaching a backend

One addition of two `float64` arrays, written five ways, each adding one thing to the one
before (`ladder.nim.in`):

1. a loop over two `seq[float]`: nothing is chosen when the program runs;
2. the dtype is a value: a `case` on it, once per call, picks a loop written for that type;
3. the backend is a value too: a second `case` reaches it directly (decision 0015);
4. the same, through a table of functions, which is what an open set of backends would need;
5. the library as it is today, on the toy backend.

On four numbers, where finding the backend is the largest share:
"""

proc ladderTable(n: int) =
  type Row = object
    way: string
    c, nimony, js: string
  var rows: seq[Row]
  let ways = ["1 nothing chosen", "2 dtype chosen", "3 and backend, directly", "4 and backend, by a table", "5 the toy, today"]
  for v in 1 .. 5:
    rows.add Row(way: ways[v - 1], c: nsText(ns("c", n, v)), nimony: nsText(ns("nimony", n, v)), js: nsText(ns("js", n, v)))
  let t = tabella(rows):
    colsLabel {"way": "the addition, written", "c": "Nim 2, C", "nimony": "Nimony", "js": "Nim 2, JavaScript"}
    optCssTheme()
  nbTable t

ladderTable(4)

nbText: "And on 10000 numbers, where the arithmetic is nearly all the time:"

ladderTable(10000)

nbText: &"""
What the two tables say:

- **On C, the two choices cost a few nanoseconds per call**: from {nsText(ns("c", 4, 1))} to
  {nsText(ns("c", 4, 3))} on Nim 2 and from {nsText(ns("nimony", 4, 1))} to
  {nsText(ns("nimony", 4, 3))} on Nimony. Most of a call on a tiny array is making the seq for
  the answer, not choosing.
- **A table of functions costs about {int(ns("c", 4, 4) - ns("c", 4, 3) + 0.5)} ns more per call**
  than reaching directly on Nim 2, and about {int(ns("nimony", 4, 4) - ns("nimony", 4, 3) + 0.5)} ns
  on Nimony. On 10000 numbers it cannot be seen. So decision 0015 is the faster of the two
  on tiny arrays, by little: the numbers agree with it and do not make it urgent.
- **The toy backend is {times(ns("c", 4, 5), ns("c", 4, 3))} times slower than rung 3 on four numbers.**
  It keeps every number in a wide form and decides what to do for each element. That is the
  difference between rung 5 and rung 2, and it is the reference backend's job to close it:
  choose the loop from the dtype once per call.
- **On JavaScript each wrapper doubles the time, even on 10000 numbers.** That is not the
  cost of choosing. The JavaScript that Nim writes for rung 3 ends with a call to `nimCopy`:
  an object returned inside another object is copied, and its seq with it. On C the same
  code moves the object. An array that keeps its numbers by value inside `Array` is copied at
  every operation in a browser.
"""

nbNote("""
The fix for JavaScript is the same thing [decision 0014](../../decisions/) needs for sharing:
the numbers sit behind a `ref`, and what is copied is the reference. The roadmap's next step
now says so. It was not tried here.
""", nkNim, "For the reference backend")

nbText: &"""
### Compile time

A program of {nFunctions} small functions, each a few operations on two arrays, called with
both backends. Written once with `Array` (the backend chosen at run time), and once generic
over the backend, as [decision 0002](../../decisions/) first said. A clean build, and a build
again after one function changed:
"""

block:
  type Row = object
    compiler, style: string
    clean, rebuild: string
  var rows: seq[Row]
  for r in measured["compile"]:
    rows.add Row(compiler: (if r["compiler"].getStr == "nim": "Nim 2" else: "Nimony"),
                 style: (if r["style"].getStr == "runtime": "one array type" else: "generic over the backend"),
                 clean: formatFloat(r["clean_s"].getFloat, ffDecimal, 2) & " s",
                 rebuild: formatFloat(r["rebuild_s"].getFloat, ffDecimal, 2) & " s")
  let t = tabella(rows):
    colsLabel {"style": "written", "clean": "clean build", "rebuild": "after one change"}
    optCssTheme()
  nbTable t

nbText: &"""
The generic program takes {percentMore("nim", "clean_s")}% longer on Nim 2 and
{percentMore("nimony", "clean_s")}% longer on Nimony. That is far from Burn's "up to 15×", and
it should be: Burn's backends are large and ours are two toys, so each copy the compiler
makes of a function is tiny. The direction is the one Burn reported, and the gap grows with
the size of a backend and with the number of backends a program uses. It does not contradict
decision 0015.

## What Nim 2 and Nimony disagreed on

Nine new rows on the page [Nim 2 and Nimony](../../two-compilers/). The ones that shaped the
code:

| | Nim 2 | Nimony |
| --- | --- | --- |
| raising an error | any procedure may | the routine and all its callers are marked |
| `quit` | in `system` | in `std/syncio` |
| a template | may use a variable it was not given, and take a field's name | is checked when declared: give it everything |
| a procedure that reads a global variable | accepted | refused without synchronisation |
| an object with a variant part | works | works |

The fourth matters for a later day: a registry where backends from other packages sign up is
a global variable. The closed set of decision 0015 has no registry, and so no such problem.

## What was checked, and what was not

- Checked: the tests, the conformance test and the examples of the
  [reference](../../api/) on Nim 2 (C), on Nim 2 (JavaScript, run by Node) and on Nimony at
  the pin. A type that lacks a requirement is refused by both compilers.
- Checked: the cause of the JavaScript numbers, by reading the JavaScript that Nim wrote.
- Not checked: a browser (Node ran the JavaScript); Nimony's own JavaScript backend; a real
  backend behind the C ABI, which is the step `c-abi`. The measurements were made once, on
  one machine.
- Not here yet, on purpose: broadcasting, views, complex numbers, writes to a read-only array,
  a float converted to an integer. The functions fail with a message when asked.

## What this changes for nimarray

- **There is an array.** [The reference](../../api/) lists what it has, each with an example
  that runs when the site is built, and the [coverage map](../../coverage/) shows {startedEntries}
  entries of the standard as started.
- **[Decision 0018](../../decisions/) is proposed**: one array type over a closed set of
  backends, the concepts as a check on backends, the capabilities, `Values`. It is the shape
  of the public interface, so it waits for Pietro.
- **[Decision 0019](../../decisions/) is accepted**: a failure raises on both compilers, and
  `-d:nimarrayStop` makes it stop the program instead. Pietro's answer to the question above.
- **The next step has three things to do that it did not know**: keep the numbers behind a
  `ref` (JavaScript, and sharing), choose the loop from the dtype once per call (rung 2, not
  rung 5), and replace the toy backend while the tape stays, so that there are always two.
- **The referee compares the library now**, once per backend. A new backend is in when the
  conformance test passes.
- **AGENTS.md has a section on arrays, dtypes and backends**, and no longer calls nimarray a
  generic interface.
- The tool that makes the reference had a small fault, found by the first long doc comments:
  it read at most twelve lines of one. Fixed here.

## Sources

- Decisions [0011, 0012, 0014, 0015 and 0016](../../decisions/), and the posts they came from:
  [Tensors and arrays in Nim](../tensors-and-arrays-in-nim/),
  [The Array API standard](../the-array-api-standard/),
  [How other languages do arrays](../how-other-languages-do-arrays/).
- Burn's [post on release 0.22.0](https://tracel.ai/blog/release-0.22.0/), for the backend that left
  the type, as quoted in *How other languages do arrays*. Not read again for this post.
- [Nimony's manual](https://github.com/nim-lang/nimony/blob/master/doc/language.md), section
  *Error handling*, and its
  [porting guide](https://github.com/nim-lang/nimony/blob/master/doc/porting.md), read at the
  pinned commit.
- [NumPy](https://numpy.org) {pin.numpy}, `result_type`, for the promotion table.
- In this repository: `src/nimarray/` (`dtypes.nim`, `concepts.nim`, `backend.nim`,
  `backends/`, `functions.nim`, `compat/failing.nim`), `tools/conformance.nim`,
  `tests/test_backends.nim`, and `docs/devlog/data/one_array_two_backends/`.
"""

nbSave
