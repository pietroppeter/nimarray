## devlog: 25 Dec 2026 A | Casts, limits, and one way to print a float | What a float becomes as an integer that cannot hold it, where NumPy gives two answers; the limits of a dtype; and arrays that print the same text in a browser.
## kind: build
import std/[strutils, strformat, json, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import ../../tools/conformance

nbInit
nb.usePost()
nb.builtWith("src/nimarray/limits.nim", "finfo, iinfo, resultType with arrays and numbers, and the inspection functions, whole.")
nb.builtWith("src/nimarray/compat/floattext.nim", "How a float becomes text, whole.")
nb.builtWith("tests/test_casting.nim", "What the referee cannot check: the casts NumPy has no single answer for, and the text.")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: this step added `build_casting`.")

let root = docsDir.parentDir
let casts = parseFile(docsDir / "devlog" / "data" / "casts_and_limits" / "numpy_casts.json")

proc source(path, first, last: string): string =
  ## The lines of a source file from the one that starts with `first` up to the one before the
  ## next that starts with `last`, as a fence.
  var on = false
  for line in readFile(root / path).splitLines:
    if on and line.startsWith(last): break
    if line.startsWith(first): on = true
    if on: result.add line & "\n"
  doAssert result.len > 0, "nothing in " & path & " starts with " & first
  result = "```nim\n" & result.strip & "\n```\n"

let tally = conformance(bkCpu, true)
let pairs = promotion(true)
doAssert tally.errors == 0 and pairs.errors == 0

nbText: &"""
An array's numbers have a type, its dtype. A program asks a few things about it: turn these
floats into bytes, how large can this integer be, what do these two become together. This step
of [phase 2](../../roadmap/) answers them, and lets the library describe itself. It also
settles how an array prints.

## The findings, first

- **NumPy gives two answers for one cast, on one machine.** -3e9 as a `uint32` is one number
  when it is alone in its array and another when it has company. So there was no NumPy value to
  copy, and nimarray has a rule of its own: the nearest integer the dtype has, and 0 for a NaN
  ([decision 0047](../../decisions/), proposed, open to Pietro's review).
- **Three dtypes together are not two and then one.** `int8`, `uint16` and `float32` make
  `float32` when they are looked at together, and `float64` pair by pair. `concat` took them pair
  by pair until today, and so gave a wider answer than NumPy.
- **An array prints the same text on the three targets.** The digits were already the same;
  only their layout was not.
- **A sum with a `dtype` is cut into parts of 8192 numbers**, because NumPy casts that many at a
  time, and the last bit of the answer shows it.
- The library passes {tally.casesCompared} cases of the referee today, with no error, on Nim 2, on
  Nimony and on JavaScript.

## A float as an integer

`astype` converts an array to another dtype. From a float to an integer the fraction is cut off,
towards zero. It does not round: `round` does.
"""

nbCode:
  let x = asarray(@[1.9, -1.9, 254.6])
  echo astype(x, dtInt64), " ", astype(round(x), dtInt64)

nbText: """
The hard part is a number the integer has no room for. A `uint8` holds 0 to 255. What is 300.7?
What is an infinity, or a NaN? The standard calls the last two implementation-dependent. C, which
NumPy is written in, leaves all of them undefined, and NumPy's release notes say that such a cast
"may return an undefined result, with a warning set".

Undefined sounds like theory, so we asked. The same seven `float32` numbers, cast twice on
one machine: each alone in an array of its own, then all at the start of a longer array, where
NumPy uses instructions that convert several at a time.
"""

block:
  type Row = object
    number, dtype, alone, together: string
  var rows: seq[Row]
  for r in casts["rows"]:
    for k in 0 ..< casts["numbers"].len:
      let (a, b) = (r["alone"][k].getStr, r["together"][k].getStr)
      if a != b: rows.add Row(number: casts["numbers"][k].getStr, dtype: r["dtype"].getStr, alone: a, together: b)
  doAssert rows.len == 3
  let t = tabella(rows, rownameCol = "number"):
    tabHeader "One number, two answers", "NumPy " & casts["numpy"].getStr & " on " & casts["machine"].getStr & ", from float32"
    colsLabel:
      dtype: "as"
      alone: "alone"
      together: "in a longer array"
    optCssTheme()
  nbTable t

nbFold "All the answers, for six integer dtypes":
  type Row = object
    dtype, number, alone, together: string
  var rows: seq[Row]
  for r in casts["rows"]:
    for k in 0 ..< casts["numbers"].len:
      rows.add Row(dtype: r["dtype"].getStr, number: casts["numbers"][k].getStr,
                   alone: r["alone"][k].getStr, together: r["together"][k].getStr)
  let t = tabella(rows, rownameCol = "number", groupnameCol = "dtype"):
    colsLabel:
      alone: "alone"
      together: "in a longer array"
    optCssTheme()
  nbTable t

nbText: """
Our reference does not have a value there, so the referee has no case there: it casts only
floats the integer can hold. For the others there were three ways: fail, copy what an x86 machine
gives, or pick a rule. The rule is the one Rust has for `as`: the nearest integer there is.
"""

nbCode:
  let wild = asarray(@[300.7, -1.5, inf, -inf, nan])
  echo astype(wild, dtUint8)
  echo astype(wild, dtInt8)

nbText: """
It is one small procedure per kind of integer, called by the CPU backend's loop for each number.
`bits` is a constant in that loop, so the compiler keeps one branch of each `if` on it:
"""

nbText source("src/nimarray/kernels.nim", "proc floatToSigned", "proc floatToUnsigned")

nbNote("""
The comparison is with `half`, two to the 63 for an `int64`, and not with the largest `int64`.
That one, 9223372036854775807, is not a float: the nearest float is one more, which is already out of
range. Two to a power is always a float exactly, so the test is exact too. A NaN is asked about
first, because every comparison with a NaN is false.
""", nkNim, "Why it compares with a power of two")

nbNote("""
**Decision 0047: is the nearest integer the right answer, or should the cast fail?** The thread
that built this chose the nearest one, and it is easy to change: two procedures
and a test. For it: one rule on every machine and target, and no other function fails on the
numbers inside an array. Against it: a wrong scale passes in silence, where NumPy at least warns.

**Pietro's answer**, 25 December 2026: "Ok nearest integer". [Decision 0047](../../decisions/) is accepted, and the cast stays as it is.
""", nkQuestion, "For Pietro: a float that does not fit")

nbText: """
## What several dtypes become

`resultType` says which dtype holds two others. It now takes arrays, plain numbers and lists. A
plain number has a kind and no dtype of its own, so beside an `int8` the number 1 is an `int8`,
and 1.5, which no integer holds, makes a `float64`. It is what the operators do.
"""

nbCode:
  let small = asarray(@[1, 2, 3], dtInt8)
  echo resultType(small, dtInt32), " ", resultType(small, 1), " ", resultType(small, 1.5)
  echo canCast(small, dtInt16), " ", canCast(small, dtUint8)

nbText: """
A list hides a trap. Take an `int8`, a `uint16` and a `float32`:
"""

nbCode:
  echo resultType(resultType(dtInt8, dtUint16), dtFloat32)   # two, then the third
  echo resultType([dtInt8, dtUint16, dtFloat32])             # the three together

nbText: """
The first two need an `int32`, to hold both a minus one and 65535. A `float32` cannot hold every
`int32`, so with the third they go to `float64`. But the `int32` was only a step on the way: a
`float32` holds every `int8` and every `uint16` exactly. NumPy looks at the three at once and says
`float32`. `concat` joined its arrays' dtypes two at a time; it now asks for the whole list. The
rule is short, because the integers have no say on each other once a float is there:
"""

nbText source("src/nimarray/dtypes.nim", "  # a float or a complex dtype decides alone", "proc resultType")

nbText: &"""
The referee checks it on every set of three dtypes that has an answer, and `tools/reference.py`
checks that NumPy's answer does not depend on their order.

## The limits of a dtype

`iinfo` is for integers and `finfo` for floats; both take a dtype or an array.
"""

nbCode:
  echo iinfo(dtInt16)
  echo finfo(dtFloat32)
  echo 1.0 + finfo(dtFloat64).eps > 1.0, " ", 1.0 + finfo(dtFloat64).eps / 2.0 > 1.0

nbText: """
`eps` is the distance from 1 to the next float: add half of it to 1 and nothing happens. It is the
constant a formula adds to a denominator, or compares a difference with.

The two ends of an integer dtype are scalars, `iinfo(d).max`, and not Nim `int`s. An `int64` goes
down to -9223372036854775808 and a `uint64` up to 18446744073709551615, and no Nim integer holds
both. `toInt` takes the number out where it fits.

## A sum in another dtype

`sum` and `prod` take the dtype to add in. The numbers are cast first:
"""

nbCode:
  let bytes = asarray(@[100, 100, 100], dtUint8)
  echo sum(bytes), " ", sum(bytes, dtype = dtUint8), " ", sum(bytes, dtype = dtFloat32)

nbText source("src/nimarray/functions.nim", "proc foldAs", "proc sum*")

nbText: """
The first branch is there for one bit. NumPy does not cast a whole array and then add it: it casts
8192 numbers into a buffer, adds those, and goes on. A sum of floats depends on the order of the
additions ([The first thirty functions](../the-first-thirty-functions/) tells the story), so the
parts have to be the same parts. It covers an array summed whole. A sum along one axis of an array
of more than 8192 numbers, with a cast, is not cut that way, and may differ from NumPy's in the
last bit.

## One text for a float

Until today `echo a` could print one thing from a program and another in a web page: a Nim float
becomes text one way in C and another in JavaScript.

| the float | Nim on C, and Nimony | Nim on JavaScript |
|---|---|---|
| 1e-7 | `0.0000001` | `1e-7` |
| 1.25e-7 | `0.000000125` | `1.25e-7` |
| 1e17 | `1e+17` | `100000000000000000.0` |
| 1e22 | `1e+22` | `1e+22` |

The digits are the same in every row: each target looks for the fewest digits that read back as
the same float, and there is one answer. They only disagree on when to use an exponent. So an
array now takes the digits from the target and lays them out itself, as Nim on C does, and nothing
changed for programs that do not
run on JavaScript.
"""

nbCode:
  echo asarray(@[1.0e-7, 1.25e-7, 0.1, 1.0e17, 1.0e22])

nbText: """
The test writes twenty thousand floats of every size as text and takes a checksum: it is the same
number on the three targets, and the same that Python gives from its own digits. A plain Nim
float, `echo toFloat(a[0])`, is still Nim's to print.

## What the library says of itself

Code that works with any array library asks the library what it can do. The standard has a function
for that, `__array_namespace_info__()`. In Nim it is `arrayNamespaceInfo()`, and the rest is called
on what it gives, as in Python:
"""

nbCode:
  let info = arrayNamespaceInfo()
  echo info.defaultDevice, " ", info.devices, " ", info.defaultDtypes.realFloating
  echo info.dtypes("integral")
  echo info.capabilities.dataDependentShapes

nbText: """
It answers for what is there. As this post is written an array of bools cannot go between the
brackets, so `booleanIndexing` is false, and `dtypes()` has no complex dtype. The steps that
bring them change the answers.

Two small things came with it. The constant `e` is beside `pi`. A name of one letter handed to
every program looks risky, but a program's own `e` wins where it is declared, so
`except ArrayError as e` still means the error. And an array of one integer is an index, which
is what Python's `__index__` is for:
"""

nbCode:
  let prices = asarray(@[30, 10, 20])
  let order = argsort(prices)
  echo prices[order[0]], " ", e

nbText: &"""
## What was checked, and what was not

- Every real dtype cast to every other, with NumPy's values; all {pairs.casesCompared + 8} pairs of dtypes,
  and the sets of three; the limits; the sums and products with a `dtype`. On both backends of
  the library, on the three targets.
- NumPy's two answers were seen on one x86 machine. We did not run NumPy on an ARM one.
- `astype` and `resultType` are *started* and not *done* on the [Coverage map](../../coverage/), for
  one reason: the standard also asks for complex numbers, which are a step of their own.

## What this changes for nimarray

- The [User guide](../../guide/#what-an-array-holds-dtypes) shows casts, limits and sums with a `dtype`.
- Code that joins several arrays gives `resultType` the whole list, never two at a time: a
  rule in [AGENTS.md](../../agents/).
- The step on complex numbers and the one on indexing with arrays change what `dtypes` and
  `capabilities` answer.

## Sources

- The Array API standard: [`astype`](https://data-apis.org/array-api/latest/API_specification/generated/array_api.astype.html),
  which calls the cast of a NaN or an infinity implementation-dependent, and its pages on
  [data types](https://data-apis.org/array-api/latest/API_specification/data_type_functions.html) and
  [inspection](https://data-apis.org/array-api/latest/API_specification/inspection.html).
- NumPy's [release notes for 1.24](https://numpy.org/doc/stable/release/1.24.0-notes.html), where the
  warning came in.
- The Rust Reference on [casts from a float](https://github.com/rust-lang/reference/blob/master/src/expressions/operator-expr.md).
- What NumPy answers is from NumPy {casts["numpy"].getStr} itself: the script and its output are in the footer.
"""

nbSave
