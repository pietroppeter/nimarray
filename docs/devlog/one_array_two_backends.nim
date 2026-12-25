## devlog: 24 Dec 2026 A build.1 | One array, two backends | The step The concepts: an array is one type that carries its dtype and its backend as values, the concepts check the backends inside the library, and two measurements say what that costs.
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
nb.builtWith("tools/conformance.nim")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: this step added `result_type` for every pair of dtypes and the mixed additions.")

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

var elementwiseInStandard = 0
for f in parseFile(docsDir / "data" / "coverage.json")["functions"]:
  if f["section"].getStr == "Elementwise": inc elementwiseInStandard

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

### The type, as it is written

The code in the grey boxes from here on is copied from the library, with its doc comments
taken out to keep it short. Each box names its file. This is the array
([`backend.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/backend.nim)):

```nim
type
  Backend* = enum
    bkToy, bkTape

  Array* = object
    case bk: Backend
    of bkToy: toy: ToyArray
    of bkTape: tape: TapeArray
```

An `object` with a `case` inside is what Nim calls a variant: one type whose fields depend on
a value it carries. An `Array` whose `bk` is `bkToy` has a field `toy`, the toy backend's own
array; one whose `bk` is `bkTape` has a field `tape`. The set of backends is this `enum`, so
it is closed: a new backend is a new line here, inside nimarray.

There is no dtype in `Array`. Each backend keeps it with its numbers, and `dtype(a)` asks.

The numbers travel between your program, the backends and the referee in one plain type
([`values.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/values.nim)):

```nim
type
  Values* = object
    dtype*: DType
    shape*: seq[int]
    f*: seq[float]     # the numbers of a float dtype
    i*: seq[int64]     # of a signed integer dtype, and of bool
    u*: seq[uint64]    # of an unsigned integer dtype
```

Only one of the three seqs is filled, the one the dtype says. A `float32` sits in a `float`
that was rounded to single precision; an `int8` in an `int64` that was wrapped to 8 bits. It
is wide and slow on purpose: it is the exchange format, not how a real backend stores its
numbers.
"""

nbNote("""
Pietro asked where this comes from, and whether it is a known design. Honestly: the *role* is
a known one, the *layout* is a shortcut of this step.

**Where it comes from.** It is the referee's own type, carried into the library. The files of
NumPy's values already held an array as a dtype, a shape and three wide seqs (`RefArray` in
`tools/referee.nim`), because that reads the same on C, on JavaScript and on Nimony with no
`cast`. `Values` is that with the dtype as an enum. It was not copied from another library.

**What it resembles.** Burn has the same piece in the same place:
[`TensorData`](https://github.com/tracel-ai/burn/blob/main/crates/burn-std/src/data/tensor/base.rs),
"the values of the tensor (as bytes)", a shape and a dtype. Every Burn backend makes a tensor
from one and gives one back (`from_data`, `into_data`), and the documentation of `into_data`
advises reading several tensors back together, "for better performance". NumPy's `tolist` and `asarray` of a list play the same part.
The difference is that Burn packs the numbers as bytes at their real width, and `Values`
keeps every number 64 bits wide: simpler to write for three targets, and up to eight times
the room.

**What it is not.** It is not how libraries hand arrays to each other at speed. That is
[DLPack](https://github.com/dmlc/dlpack/blob/main/include/dlpack/dlpack.h), which the standard
uses (`from_dlpack`): a pointer to the numbers with a device, a dtype, a shape and strides, so
two libraries share one buffer and nothing is copied. It needs raw memory, so it belongs to
native builds and to the step *The C ABI*, where it is on the reading list.

**Can it end up on a hot path?** Between two operations, no: `binary` goes from a backend's
array to a backend's array, and `Values` is crossed only at the edges (making an array from a
seq, printing, moving to another backend, the tests). Today there are two exceptions, both
known: the toy *stores* a `Values`, which the reference CPU backend ends; and `item` answers
one element as a whole `Values`, which is too heavy for a loop over elements. The second is a
real weakness of this step's concepts, and it goes on the list of the CPU backend, with the
question whether `Values` should pack its numbers as Burn does.
""", nkInfo, "Is Values a known design?")

nbText: """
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
That is `Stored`: every backend's array says what it holds, and numbers can be put in and
taken out. `Self` is the type being checked. There are two more, one per capability, and this
is the whole of [`concepts.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/concepts.nim):

```nim
type
  Stored* = concept
    proc dtype(a: Self): DType
    proc shape(a: Self): seq[int]
    proc load(a: var Self; v: Values)
    proc values(a: Self): Values

  Elementwise* = concept
    proc unary(op: UnaryOp; a: Self): Self
    proc binary(op: BinaryOp; a, b: Self): Self
    proc astype(a: Self; to: DType): Self

  Indexed* = concept
    proc item(a: Self; index: seq[int]): Values
    proc setItem(a: var Self; index: seq[int]; v: Values)
```

Nine procedures in all. A backend satisfies the concepts it can: `toy` all three, `tape` the
first two.

Notice what `Elementwise` does not have: an `add`, a `sqrt`, a `multiply`. It has `unary` and
`binary`, which take the operation as a value of an enum ([`ops.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/ops.nim)):

```nim
type
  UnaryOp* = enum
    uNegative, uAbs, uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos, uLogicalNot

  BinaryOp* = enum
    bAdd, bSubtract, bMultiply, bDivide, bFloorDivide, bRemainder, bEqual, bLess,
    bLogicalAnd, bLogicalOr, bLogicalXor
```

So a new elementwise function is a new name in an enum and a line in each backend's loop, not
a new requirement in a concept and a new procedure in every backend.

### The one module that knows the backends

[`backend.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/backend.nim) is the only place that names a backend. It reaches each of them
in two small steps. First, one procedure per requirement, generic over a concept:

```nim
proc dtypeOn[B: Stored](a: B): DType = dtype(a)
proc valuesOn[B: Stored](a: B): Values {.canFail.} = values(a)
proc unaryOn[B: Elementwise](op: UnaryOp; a: B): B {.canFail.} = unary(op, a)
proc binaryOn[B: Elementwise](op: BinaryOp; a, b: B): B {.canFail.} = binary(op, a, b)
proc itemOn[B: Indexed](a: B; index: seq[int]): Values {.canFail.} = item(a, index)
```

`[B: Elementwise]` reads "for any type `B` that is `Elementwise`". This is where the concepts
do their work: `unaryOn(op, a.tape)` compiles only if the tape's array has everything
`Elementwise` asks. (`canFail` marks a procedure that can fail; it comes back
[below](#when-something-does-not-fit).)

Second, the procedures on `Array`, each a `case` on the backend:

```nim
proc binary*(op: BinaryOp; a, b: Array): Array {.canFail.} =
  sameBackend(name(op), a, b)
  case a.bk
  of bkToy: result = Array(bk: bkToy, toy: binaryOn(op, a.toy, b.toy))
  of bkTape: result = Array(bk: bkTape, tape: binaryOn(op, a.tape, b.tape))

proc item*(a: Array; index: seq[int]): Values {.canFail.} =
  case a.bk
  of bkToy: result = itemOn(a.toy, index)
  of bkTape: fail("the backend tape has no indexing: read its values first")
```

That `case` is "reached directly, without a function table" of decision 0015: the compiler
sees which procedure each branch calls, and can inline it. And it is where "closed" shows: a
third backend makes every such `case` incomplete, and the compiler lists them. In `item`, the
tape has no branch that calls it, because the tape is not `Indexed`; writing
`itemOn(a.tape, index)` there would not compile.

### A function of the standard, written once

Above that module nothing names a backend. This is the whole of addition
([`functions.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/functions.nim)):

```nim
proc apply*(op: BinaryOp; x1, x2: Array): Array {.canFail.} =
  let t = resultType(dtype(x1), dtype(x2))
  result = binary(op, astype(x1, t), astype(x2, t))

proc add*(x1, x2: Array): Array {.canFail.} =
  result = apply(bAdd, x1, x2)

proc `+`*(x1, x2: Array): Array {.canFail.} =
  result = add(x1, x2)
```

`apply` finds the dtype that holds both (`resultType`, the next section's table), converts
each argument to it, and asks the backend for one operation. The other elementwise functions
are the same two lines with another name from the enum.
"""

nbMermaid """flowchart TD
  U[your program: Array] --> F[functions.nim: add, sqrt, ... written once]
  F --> B[backend.nim: the one module that knows the backends]
  B -->|checked by the concepts| T[toy: computes]
  B -->|checked by the concepts| P[tape: records]
  C[conformance test: the referee's cases] -.-> T
  C -.-> P
""", "The same path as a drawing. A function of the standard is written once. One module chooses the backend, with a case. The concepts check each backend when the library is compiled; the conformance test checks its values."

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
  proc copy(a: Bare): Bare = a          # asked by Stored since the CPU backend
  proc fill(a: var Bare; dtype: DType; shape: seq[int]; s: Scalar) =
    a.n = shape.len                     # asked by Stored since the first thirty functions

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
### Where is the list of operations?

Pietro's doubt, reading this (24 December): when the concept was going to be the interface,
it was also *the list*, one place that said every operation an array has. With one `Array`
type, where did that list go? It is a fair doubt, because the answer is that there are now
three lists, each for a different reader.

| the list of | lives in | read by | kept honest by |
| --- | --- | --- | --- |
| what a program may call | the procedures exported on `Array` (`functions.nim`, `backend.nim`) | you, on the [Reference](../../api/) | the build fails without a doc comment and an example; the [coverage map](../../coverage/) sets it against the standard |
| the elementwise operations there are | two enums, and `supports` (`ops.nim`) | the functions and the backends | a `case` over an enum must name every value, or it does not compile |
| what a backend must provide | the three concepts (`concepts.nim`) | `backend.nim` | the compiler |

The second one is a list a program can read while it runs, which a concept never was:
"""

nbCode:
  var unaryNames, binaryNames: seq[string]
  for op in UnaryOp: unaryNames.add name(op)
  for op in BinaryOp: binaryNames.add name(op)
  echo unaryNames.join(" ")
  echo binaryNames.join(" ")
  echo "sqrt of an int32: ", supports(uSqrt, dtInt32), ", of a float32: ", supports(uSqrt, dtFloat32)

nbText: """
So "we have a list of ops too": yes, and it is data. `supports` is the part of it that says
which dtypes an operation takes, in one place for every backend
([`ops.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/ops.nim)):

```nim
proc supports*(op: UnaryOp; d: DType): bool =
  case op
  of uNegative, uAbs: result = isInteger(d) or isRealFloat(d)
  of uSqrt, uFloor, uCeil, uTrunc, uExp, uLog, uSin, uCos: result = isRealFloat(d)
  of uLogicalNot: result = d == dtBool
```

**What happens when a backend lacks something.** It depends on what it lacks.

- *A procedure of a concept* (the tape with no `binary`): `backend.nim` does not compile. The
  library cannot be built with half a backend.
- *A whole capability* (the tape has no indexing): that is allowed, and said out loud. The
  `case` in `backend.nim` has a branch that fails with a message, and `has` answers first.
- *One operation of an enum* (a backend whose loop forgot `uCos`): if its `case` has no
  `else`, it does not compile. The toy's kernels do have an `else` in places (an operation
  that floats do not have answers 0 there, and `supports` refuses it first), so there the
  net is the conformance test, which runs every operation on every backend against NumPy.
  That is the weakest of the three checks, and a reason to write the reference backend's
  loops without `else`.
"""

nbCode:
  let onTape = asarray(@[1.0, 2.0], dtFloat64, bkTape)
  echo "ask first: ", has(bkTape, capIndexed)
  try:
    discard item(onTape, @[0])
  except ArrayError as e:
    echo e.msg
  try:
    discard sqrt(asarray(@[1, 2], dtInt32))
  except ArrayError as e:
    echo e.msg

nbText: &"""
**What a new operation costs.** For an elementwise one, say `tan`: its cases from NumPy
(`tools/reference.py`, first); a name in `UnaryOp`, with its line in `name` and in `supports`
(`ops.nim`: the compiler points at both); one branch in the kernel (`kernels.nim`); and the
function itself, two lines with its doc comment and example (`functions.nim`). The concepts,
`backend.nim` and the tape do not change: the tape records any operation of the enum.

For one that is not elementwise, say `sum` or `reshape`, there is nothing to hang it on yet.
It needs a requirement in a concept (or a fourth concept, such as one for reductions), a
procedure in each backend that has that capability, one more `case` in `backend.nim`, and the
function. That is where the concepts grow, and it is the work of the steps that follow.

**What was given up.** With the concept as the interface, a function of yours could say in
its signature "I need only elementwise arrays", and the compiler would hold a backend to it.
Now it takes an `Array`, and finds out when it runs, or asks `has`. That is the price decision
0015 named. And the list of *everything* an array can do is no longer one type declaration:
it is the Reference page. The standard itself is made that way: what it lists is a namespace
of functions, and an array has few methods of its own.

**The other way to keep one list.** Put every function in the concepts: `Elementwise` would
have `add`, `subtract`, `sqrt` and the rest, 22 requirements today, instead of `unary` and
`binary`. Then one declaration lists every operation, and a backend that lacks `cos` does not
compile, with no `else` to hide behind. The cost: each backend writes 22 procedures (the
tape, 22 that each record one step), `backend.nim` has 22 `case`s, and a new function touches
the concept, every backend and `backend.nim`, instead of an enum and a kernel. The standard
has {elementwiseInStandard} elementwise functions.
"""

nbNote("""
Decision 0018 as proposed: one `Array` type; the concepts check the backends inside the
library; elementwise operations are two enums; the user's list is the Reference.

1. **Accept it as it is.**
2. **Every function in the concepts**: one declaration lists them all and the compiler holds
   each backend to each function, at the cost above.
3. **Not yet**: something is still unclear.

**Pietro's answer** (24 December 2026): accepted. "I think I am ok with the decision", once
it was clear why a type and not a concept: the backend is known only when the program runs,
and a concept exists only when it is compiled. [Decision 0018](../../decisions/) records it.
""", nkQuestion, "For Pietro: decision 0018")

nbText: """
## Two toy backends

A design with one backend proves nothing about choosing a backend: every `case` would have one
branch, and nobody could tell whether the functions above it really avoid knowing where the
numbers live. So there are two. Neither is meant to last or to be fast. They are there to
push on the design from two sides, so they are as different as two small backends can be: one
answers at once, the other answers later.

### The toy backend: it computes

**Why it exists.** Something has to give NumPy's answers today, so that the referee has
values to compare and the functions have something to run on. The reference CPU backend will
do that properly (typed buffers, views, broadcasting) and is a step of its own. Until then the
toy does it in the plainest way there is, and the next step replaces it. (It did, the same
day: [The reference CPU backend](../the-reference-cpu-backend/). The code below is the toy as
it was; on this page the examples that named it now name the default backend.)

**Why it is built this way.** Its array is a `Values` and nothing else: the exchange format
of the library is also its storage. So putting numbers in and taking them out is a copy of
one field, and there is no second representation to get wrong. This is the whole backend
([`backends/toy.nim`](https://github.com/pietroppeter/nimarray/blob/e9f074fa163336746336fb64658e300df3346f5b/src/nimarray/backends/toy.nim)):

```nim
type
  ToyArray* = object
    data: Values

proc dtype*(a: ToyArray): DType =
  result = a.data.dtype

proc shape*(a: ToyArray): seq[int] =
  result = a.data.shape

proc load*(a: var ToyArray; v: Values) {.canFail.} =
  if v.dtype == dtFloat32: a.data = castValues(castValues(v, dtFloat64), dtFloat32)
  else: a.data = v

proc values*(a: ToyArray): Values =
  result = a.data

proc unary*(op: UnaryOp; a: ToyArray): ToyArray {.canFail.} =
  result = ToyArray(data: unaryValues(op, a.data))

proc binary*(op: BinaryOp; a, b: ToyArray): ToyArray {.canFail.} =
  result = ToyArray(data: binaryValues(op, a.data, b.data))

proc astype*(a: ToyArray; to: DType): ToyArray {.canFail.} =
  result = ToyArray(data: castValues(a.data, to))

proc item*(a: ToyArray; index: seq[int]): Values {.canFail.} =
  result = elementAt(a.data, flatIndex(a.data.shape, index))

proc setItem*(a: var ToyArray; index: seq[int]; v: Values) {.canFail.} =
  setElementAt(a.data, flatIndex(a.data.shape, index), v)
```

Those are the nine procedures of the three concepts, by name, and each is one line except
`load`. Line by line:

- `dtype`, `shape`, `values` read the field. `Stored` asks for no more.
- `load` has the one thing a backend must decide when numbers come in. A `Values` carries a
  `float32` inside a 64-bit float, and a caller may hand over a number that no `float32` can
  hold exactly, such as 0.1. The toy rounds it on the way in (to 64 bits and back to 32), so
  that what it holds is always a real `float32`. NumPy does the same when it makes an array.
- `unary`, `binary`, `astype` each call one procedure of `kernels.nim` and wrap the answer.
  A new array is made every time: nothing is changed in place, which is decision 0014 for
  free.
- `item` and `setItem` turn an index such as `[1, 2]` into a position in the flat seq
  (`flatIndex`) and read or write there. `setItem` is the only procedure that changes an
  array, and it takes a `var`.

The arithmetic itself is in
[`kernels.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/kernels.nim).
It came from the referee, which already had NumPy's answer for one number at a time; this
step moved it into the library and put a loop around it:

```nim
proc unaryValues*(op: UnaryOp; x: Values): Values {.canFail.} =
  if not supports(op, x.dtype):
    fail(name(op) & " is not here for " & name(x.dtype))
  result = emptyValues(x.dtype, x.shape)
  let nbits = bits(x.dtype)
  var k = 0
  case kind(x.dtype)
  of dkFloat:
    let single = x.dtype == dtFloat32
    while k < x.f.len:
      let v = unaryFloat(op, x.f[k])
      result.f.add (if single: toSingle(v) else: v)
      k = k + 1
  of dkSigned:
    while k < x.i.len:
      result.i.add unarySigned(op, x.i[k], nbits)
      k = k + 1
  of dkUnsigned:
    while k < x.u.len:
      result.u.add unaryUnsigned(op, x.u[k], nbits)
      k = k + 1
  of dkBool:
    while k < x.i.len:
      result.i.add truth(x.i[k] == 0'i64)
      k = k + 1
  of dkComplex: fail("complex values are not here yet")
```

It refuses what the operation is not defined for (a square root of integers), then picks one
loop by the kind of dtype, and in the loop calls a procedure for one number. For floats that
procedure is this, and the ones for integers wrap around at the dtype's width (`nbits`), as
NumPy's integers do:

```nim
proc binaryFloat(op: BinaryOp; a, b: float): float =
  case op
  of bAdd: result = a + b
  of bSubtract: result = a - b
  of bMultiply: result = a * b
  of bDivide: result = a / b
  else: result = 0.0
```

**What is wrong with it, on purpose.** Every number is 64 bits wide whatever its dtype, so an
`int8` array takes eight times the room. The `case` on the operation runs once per number,
inside the loop. A slice would be a copy, because there is no view. And on JavaScript the
whole array is copied at each operation (measured below). None of that touches the values,
which is all the toy is asked for. Each is on the list of the reference CPU backend.

### The tape backend: it records

**Why it exists.** If the only backend computed at once, the design could quietly assume
that every backend does: that after `a + b` the numbers exist, that an element can always be
read, that a mistake shows up at the line that made it. Real backends break all three. A GPU
backend queues work and reads the numbers back late. A tracer records what was asked and builds a program from it. The
tape is the smallest backend of that family: an operation computes nothing and writes a line
on a tape, and the tape runs when somebody reads the numbers. It is here so that the library
meets that kind of backend on its first day, and not when a GPU arrives.

**What it proves.** Three things the toy alone could not: that a backend may satisfy some
concepts and not others (the tape is not `Indexed`); that `dtype` and `shape` must be
answerable without computing; and that the functions of the standard do not care, since the
same `sqrt(x) * x - x` ran on both at the top of this post.

**Why it is built this way.** Its array is the list of steps that computes it, with what is
known of the answer before running
([`backends/tape.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/backends/tape.nim)):

```nim
type
  StepKind = enum skLeaf, skUnary, skBinary, skCast

  Step = object
    kind: StepKind
    leaf: Values        # skLeaf: the numbers
    unaryOp: UnaryOp    # skUnary
    binaryOp: BinaryOp  # skBinary
    to: DType           # skCast
    left, right: int    # the steps this one reads, by position on the tape

  TapeArray* = object
    steps: seq[Step]
    dtype: DType
    shape: seq[int]

proc leafStep(v: Values): Step =
  result = Step(kind: skLeaf, leaf: v, unaryOp: uNegative, binaryOp: bAdd, to: v.dtype,
                left: -1, right: -1)
```

There are four kinds of step: numbers that were given (a leaf), an operation on one earlier
step, an operation on two, and a conversion. A step points at the steps it reads by their
position on the tape (`left`, `right`), a plain `int`. The last step of the tape is the
array. `Step` is a plain object with every field always there, and not a variant with a field
per kind: it is wasteful, and it is the same simple code on Nim 2, on JavaScript and on
Nimony. `leafStep` fills the fields a step does not use with something harmless.

`dtype` and `shape` are kept beside the tape, so they are answered without running anything:

```nim
proc dtype*(a: TapeArray): DType =
  result = a.dtype

proc shape*(a: TapeArray): seq[int] =
  result = a.shape

proc load*(a: var TapeArray; v: Values) =
  a.steps = @[leafStep(v)]
  a.dtype = v.dtype
  a.shape = v.shape
```

`load` starts a tape of one step, the numbers themselves. An operation then adds a step:

```nim
proc unary*(op: UnaryOp; a: TapeArray): TapeArray {.canFail.} =
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skUnary
  s.unaryOp = op
  s.left = a.steps.len - 1
  result.steps.add s

proc astype*(a: TapeArray; to: DType): TapeArray {.canFail.} =
  if a.dtype == to: return a
  result = a
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skCast
  s.to = to
  s.left = a.steps.len - 1
  result.steps.add s
  result.dtype = to
```

The answer is a copy of `a`'s tape with one more step, which reads the step that was last
(`a.steps.len - 1`). The first line of `unary` matters: what the operation would refuse is
refused *now*. If the tape recorded a square root of integers and failed only when run, the
error would appear at some `echo` far from the line that asked for it. Recording backends
are known for that, and checking at recording time is the cure, which is why a backend must
know `dtype` and `shape` early. `astype` also updates the dtype it promises.

`binary` has two tapes to join:

```nim
proc binary*(op: BinaryOp; a, b: TapeArray): TapeArray {.canFail.} =
  if a.dtype != b.dtype:
    fail(name(op) & " of " & name(a.dtype) & " and " & name(b.dtype) & " without promotion")
  if not sameShape(a.shape, b.shape):
    fail(name(op) & " of shapes " & shapeText(a.shape) & " and " & shapeText(b.shape) &
         ": broadcasting is not here yet")
  if not supports(op, a.dtype): fail(name(op) & " is not here for " & name(a.dtype))
  result = a
  let offset = a.steps.len
  for s0 in b.steps:
    var s = s0
    if s.left >= 0: s.left = s.left + offset
    if s.right >= 0: s.right = s.right + offset
    result.steps.add s
  var s = leafStep(emptyValues(a.dtype, @[0]))
  s.kind = skBinary
  s.binaryOp = op
  s.left = offset - 1
  s.right = result.steps.len - 1
  result.steps.add s
  result.dtype = resultDType(op, a.dtype)
```

The same three checks the kernels would make, made early. Then `b`'s steps are copied after
`a`'s, and since they have moved by the length of `a`'s tape, their positions are shifted by
that much (`offset`). The new step reads the last step of each part. `resultDType` is why
`less` of two `int8` arrays promises a `bool`.

This is the wasteful part: `t * t + t` holds the numbers of `t` three times, because each
array carries its whole tape by value. A real tracer keeps one shared tape and hands out
positions on it. That needs a shared, growing structure behind a reference (or a global,
which Nimony refuses without synchronisation, see below), and nothing the tape is here to
prove needs it. Copying keeps an array a plain value, so `b = a` and passing arrays around
cannot go wrong.

Reading the numbers runs the tape:

```nim
proc values*(a: TapeArray): Values {.canFail.} =
  var done: seq[Values] = @[]
  for s in a.steps:
    case s.kind
    of skLeaf:
      if s.leaf.dtype == dtFloat32: done.add castValues(castValues(s.leaf, dtFloat64), dtFloat32)
      else: done.add s.leaf
    of skUnary: done.add unaryValues(s.unaryOp, done[s.left])
    of skBinary: done.add binaryValues(s.binaryOp, done[s.left], done[s.right])
    of skCast: done.add castValues(done[s.left], s.to)
  if done.len == 0: fail("an empty tape")
  result = done[done.len - 1]
```

Steps only read earlier steps, so one pass from the first to the last is enough: `done[k]` is
the answer of step `k`, and the last one is the array. The arithmetic is the toy's, the same
`unaryValues` and `binaryValues`: the two backends differ in *when* they compute, not in
what, and that is why both can pass the same conformance test. The answer is not kept:
`values` takes its array without `var`, as `Stored` asks, so reading twice runs the tape
twice. A real backend would remember.

And there is no `item` and no `setItem`. Writing one element of an array that is a list of
steps has no good meaning before the tape has run, so the tape does not pretend: it is not
`Indexed`, `has(bkTape, capIndexed)` says so, and `backend.nim` answers with a message.
"""

nbCode:
  let t = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape)
  let u = t * t + t                     # recorded, not computed
  echo name(dtype(u)), " ", shapeText(shape(u))   # known without running
  echo u                                # reading the numbers runs the tape
  echo "default indexed: ", has(defaultBackend, capIndexed), ", tape indexed: ", has(bkTape, capIndexed)
  echo "an element of the tape fails: ", fails(item(u, @[0]))
  echo "two backends in one call fail: ", fails(u + asarray(@[1.0, 2.0, 3.0]))
  echo "moved first, it works: ", to(u, defaultBackend) + asarray(@[1.0, 2.0, 3.0])

nbText: &"""
The last three lines are what decision 0015 warned about: mistakes that a type parameter
would have caught when compiling are now found when the program runs. Each has a message that
names the backend, a test, and a way to ask first (`has`).

### What a third backend would take

A module in `backends/` with an array type and the procedures of the concepts it can satisfy;
a name in `Backend`; a field in `Array`; a branch in each `case` of `backend.nim`; its
capabilities in `has`; and the conformance test below passing. `functions.nim` and a user's
program do not change.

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

nbText: """
The whole policy is this, in [`compat/failing.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/compat/failing.nim) (the template
`fails`, for tests, is left out):

```nim
when defined(nimony):
  type ArrayError* = ref object of Exception
else:
  type ArrayError* = object of CatchableError

when defined(nimarrayStop):
  proc fail*(msg: string) {.noreturn.} =
    quit("nimarray: " & msg)
else:
  when defined(nimony):
    proc fail*(msg: string) {.noreturn, canFail.} =
      raise ArrayError(msg: msg)
  else:
    proc fail*(msg: string) {.noreturn.} =
      raise newException(ArrayError, msg)
```

and the mark that every procedure that can fail carries, in a file of six lines that the
modules include (`compat/canfail.nim`):

```nim
when defined(nimony) and not defined(nimarrayStop):
  {.pragma: canFail, raises: ArrayError.}
else:
  {.pragma: canFail.}
```

On Nimony `canFail` is `raises: ArrayError`; on Nim 2, and with the switch, it is nothing. A
check in the library is then one line, such as the tape's
`if not supports(op, a.dtype): fail(...)` above.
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
"""

nbText: """
## An open set at the same price?

Pietro read the code above and asked, the same day: can the set of backends be open, with no
indirect call, by registering a backend through metaprogramming? I tried it, on a small copy
of the design (`docs/devlog/data/one_array_two_backends/open/`, with a `run.sh`). The answer
is yes, on the three targets, with one condition.

**What works.** The `enum`, the `Array` type and every `case` of `backend.nim` are written by
a macro, from a list of names. The library's own backends are always on the list. A program
adds others when it is compiled:

```sh
nim c -d:nimarrayBackends=loud --path:where/loud/is program.nim
```

`loud` is a backend in a module outside the library, with an array type `LoudArray` and the
procedures the concept asks. The program then has a `bkLoud`, and the same `Array`:

```nim
let y = asarray(Values(f: @[1.0, 2.0]), bkLoud)
echo values(binary(bMultiply, binary(bAdd, y, y), y)).f
```

The macro writes the same `case` a person would, so the call is as direct as before. The
concept still checks: a `loud` without `binary` does not compile, on either compiler.

**The condition.** The list is closed when the program is compiled, by the program, on its
command line. A package cannot add its backend just by being imported: nimarray is compiled
before the modules that import it, on both compilers, so by then `Array` is already made.
Somebody building the program names the backend. It is "open to other packages", not "open
while the program runs"; a backend loaded while running would be the function table again.

**What it costs.** Adding two arrays of 4 numbers on the prototype's toy backend, on C, three
runs each:
"""

block:
  let open = parseFile(here / "open" / "results.json")
  type OpenRow = object
    version, ns: string
  proc runs(key: string): string =
    var parts: seq[string]
    for x in open["ns_per_call"][key]: parts.add formatFloat(x.getFloat, ffDecimal, 1)
    parts.join(", ")
  let rows = @[
    OpenRow(version: "the `case` written by hand, two backends", ns: runs("hand")),
    OpenRow(version: "the `case` written by the macro, two backends", ns: runs("macro")),
    OpenRow(version: "the macro, with `loud` added", ns: runs("open"))]
  let t = tabella(rows):
    colsLabel {"version": "the prototype", "ns": "ns per call, three runs"}
    fmtMarkdown "version"
    optCssTheme()
  nbTable t
  let cleanSeconds = open["nimony_clean_seconds"].getFloat
  let againSeconds = open["nimony_again_seconds"].getFloat
  nbText: &"""
The first two are the same code, and the same time. The third is faster, which I did not
expect and have not explained (the object is laid out differently with a third branch; I did
not look further). What it shows is only that a third backend does not make the first slower.
On Nimony the macro is a small program compiled once: a clean build of the prototype took
{cleanSeconds} s, the next one {againSeconds} s.
"""

nbText: """
**What Nimony needed.** Its macros exist "for Nim 2 backwards compatibility", and at the pin
they are narrower: the macro sits in a module of its own; its body sees none of its module's
procedures and no `seq`, so it builds the code as text, with strings only; it is given the
name of a constant and not its value, so it reads the compile switch itself; and an `import`
it writes is not found, so the program's backends are imported by one module with a fixed
name (`nimarray_backends.nim`, two lines, in the program). With that, one macro body serves
both compilers, under two headers: the compatibility piece is six lines.

**What it would change.** The `case`s of `backend.nim` would be written by a macro and no
longer by hand, so a mistake in a backend is reported at the macro's line, and the
[reference](../../api/) could not read those procedures' doc comments as it does today (a
smaller macro that writes only the `case` inside a hand-written procedure would keep them; not
tried). Decision 0015 says "closed inside nimarray, reached directly": the second half stays,
and the first would become "closed when the program is compiled". That is a new decision
record, and Pietro's to make.
"""

nbNote("""
Should the set of backends be opened this way?

1. **Later, as a step of its own**, after the reference CPU backend: this step merges with the
   closed set, and the roadmap gets a step *An open set of backends* that carries the
   prototype into the library. Until a second real backend exists there is nothing to
   register.
2. **Now**, in this step, before it merges.
3. **Keep the set closed**, and the prototype as a record that the door opens cheaply.

**Pietro's answer** (24 December 2026): later, as a step of its own. This step merges with
the closed set of decision 0015, and the [roadmap](../../roadmap/) has the step *An open set
of backends*, after the reference CPU backend; the decision record that amends 0015 is
written there.
""", nkQuestion, "For Pietro: open the set of backends?")

nbText: &"""
## What Nim 2 and Nimony disagreed on

Twelve new rows on the page [Nim 2 and Nimony](../../two-compilers/). The ones that shaped the
code:

| | Nim 2 | Nimony |
| --- | --- | --- |
| raising an error | any procedure may | the routine and all its callers are marked |
| `quit` | in `system` | in `std/syncio` |
| a template | may use a variable it was not given, and take a field's name | is checked when declared: give it everything |
| a procedure that reads a global variable | accepted | refused without synchronisation |
| an object with a variant part | works | works |

The fourth matters for a later day: a registry where backends from other packages sign up is
a global variable. The closed set of decision 0015 has no registry, and so no such problem;
neither has the list of the section above, which exists only while compiling.

## What was checked, and what was not

- Checked: the tests, the conformance test and the examples of the
  [reference](../../api/) on Nim 2 (C), on Nim 2 (JavaScript, run by Node) and on Nimony at
  the pin. A type that lacks a requirement is refused by both compilers.
- Checked: the cause of the JavaScript numbers, by reading the JavaScript that Nim wrote.
- Checked, on a prototype and not in the library: an open set of backends written by a macro,
  on the three targets, with a backend from outside the library.
- Not checked: a browser (Node ran the JavaScript); Nimony's own JavaScript backend; a real
  backend behind the C ABI, which is the step `c-abi`. The measurements were made once, on
  one machine.
- Not here yet, on purpose: broadcasting, views, complex numbers, writes to a read-only array,
  a float converted to an integer. The functions fail with a message when asked.

## What this changes for nimarray

- **There is an array.** [The reference](../../api/) lists what it has, each with an example
  that runs when the site is built, and the [coverage map](../../coverage/) shows {startedEntries}
  entries of the standard as started.
- **[Decision 0018](../../decisions/) is accepted**: one array type over a closed set of
  backends, the concepts as a check on backends, the capabilities, `Values`. It is the shape
  of the public interface, so it waited for Pietro, who accepted it after reading the code.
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
