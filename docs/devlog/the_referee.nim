## devlog: 23 Dec 2026 E tool.2 | The referee | NumPy's answers, kept in files, and a program that tells on three targets whether nimarray gives the same ones, to the last bit.
## kind: tooling
import std/[strutils, strformat, json, os, tables, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import ../../tools/[referee, difftest]
import ../../reference/values/index
import ../../reference/values/logical_and_values

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "the_referee"
let machines = parseFile(here / "machines.json")
let coverage = parseFile(docsDir / "data" / "coverage.json")

# what the files hold
var nFunctions, nCases, nValues = 0
for item in referenceValues():
  let file = parseReference(item[1])
  inc nFunctions
  nCases += file.cases.len
  for c in file.cases: nValues += c.expected.len

# what difftest printed on each target (targets.sh)
type TargetLine = object
  target, function: string
  notSame, farthest: int
var targetLines: seq[TargetLine]
var summaries: Table[string, string]
for line in readFile(here / "targets.txt").splitLines:
  let parts = line.split('|')
  if parts.len != 2: continue
  let words = parts[1].split(' ')
  if parts[1].startsWith("difftest: ") and "functions compared" in parts[1]:
    summaries[parts[0]] = parts[1]
  elif "values are not NumPy's bits" in parts[1]:
    targetLines.add TargetLine(target: parts[0], function: words[1].strip(chars = {':'}),
                               notSame: parseInt(words[2]), farthest: parseInt(words[10]))
doAssert summaries.len == 3, "targets.txt must have the three targets: run targets.sh"
for target, s in summaries: doAssert s.endsWith(" 0 errors"), target & ": " & s
let comparedValues = summaries["nim"].split(", ")[2].split(' ')[0]

# what moved between machines (machines.py)
var movedRows, stillRows, movedMax = 0
for r in machines["rows"]:
  if r["changed"].getInt > 0:
    inc movedRows
    movedMax = max(movedMax, r["max_ulp"].getInt)
  else: inc stillRows

nbText: &"""
nimarray follows two references ([decision 0004](../../decisions/)): the Array API standard
says which functions exist, and NumPy says which values they return. The second half needs a
judge. This post is about that judge, the referee: where NumPy's answers are kept, how they
are compared, and what the comparison already found before there is a single array.

## The findings, first

- **NumPy's answers are in the repository.** A Python script asks NumPy {pin.numpy}
  {nCases} questions about {nFunctions} functions and writes the {nValues} values it returns
  to `reference/values/`. CI never runs Python: it reads the files.
- **The referee runs on the three targets**: Nim, Nimony and JavaScript. It is one Nim file
  that opens no file and looks at no byte, because the three do not share a way to do either.
- **It sees one bit.** A value that differs in its last bit is caught, and so is a `-0.0`
  where NumPy has `0.0`. The referee tests this on itself before it tests anything else.
- **Arithmetic agrees to the bit everywhere.** With no array yet, the referee compared Nim's
  own arithmetic, one number at a time, with NumPy's: {comparedValues} values, the same bits
  on the three targets. Getting there took three corrections, and each is something the
  library will need: a float32 that JavaScript does not have, integers that wrap around, and
  a division that rounds down.
- **NumPy does not agree with itself on `exp`, `log`, `sin` and `cos`.** The same NumPy on the
  same computer returns values up to {movedMax} units in the last place apart, depending on
  which instructions of the processor it may use. So "the same value as NumPy" cannot mean
  the same bits for these. That is a decision for Pietro, [asked below](#a-question-for-pietro).
- **The standard is a list, and now a page.** The [coverage map](../../coverage/) has every
  one of the {coverage["functions"].len} entries of the standard, read from the stubs the
  standard publishes.
"""

nbMermaid """flowchart LR
  NP[NumPy, at the pin] -->|tools/reference.py| V[reference/values]
  V --> D[tools/difftest.nim]
  L[nimarray] --> D
  D --> A[Nim]
  D --> B[Nimony]
  D --> C[JavaScript]
""", "Python runs once, on a laptop. The values are committed, and the comparison runs on every change, on the three targets."

nbText: """
## What a referee is

A port has a simple way to know it is right: run the original, run the port, compare.
[nimaki](https://github.com/pietroppeter/nimaki) and
[gleam-in-nim](https://github.com/pietroppeter/gleam-in-nim) both work this way, and both call
the program that compares the *difftest*.

nimarray is not a port, but most of what its functions must return is already decided: SciPy
and scikit-learn were written against NumPy, and their tests expect NumPy's numbers. So NumPy
is the original here.

Running NumPy in CI would mean installing Python on every run and trusting that the same
NumPy gives the same answers there. Instead, NumPy is asked once and its answers are written
down. A *case* is one call: the arguments, and what came back.

## A case, as it is written

Here is the whole file for `logical_and`, the smallest one:
"""

nbText: "```text\n" & logicalAndCases.strip & "\n```\n"

nbText: """
- `function` is the name in the standard, and in NumPy.
- `case` starts a call and names it.
- `tol` is how far an answer may be from NumPy's. 0 means the same bits. More on it below.
- `in` is an argument that is an array: its name, its dtype, its shape, a colon, its elements
  in a row.
- `out` is what NumPy returned, written the same way.
- An argument that is not an array (`axis=0`, `keepdims=True`) is an `arg` line.

The four elements of `x1` and `x2` are every pair of `False` and `True`, so the `out` line is
the truth table of *and*.

The text sits inside a Nim module, as a constant. That is the one unusual choice, and the
reason is the three targets:
"""

nbNote("""
- Nim reads a file when it compiles (`staticRead`) or when it runs (`readFile`).
- Nimony at the pin has no `staticRead` that we found, and its `readFile` must be wrapped in
  a `try`.
- JavaScript in a browser cannot open a file at all.

A constant in a module needs none of this: the compiler of each target already knows how to
import a module. So a file of `reference/values/` is a Nim module with one string in it, and
`index.nim` beside them lists them all.
""", nkNim, "Why the values are inside Nim modules")

nbText: """
## A float, without losing a bit

How do you write `0.1` in a text file? Not as `0.1`. A float64 is 64 bits, and `0.1` is only
the shortest decimal that reads back to the same 64 bits. The number those bits really hold is
0.1000000000000000055511151231257827. Reading decimals back exactly is hard to get right, and
each of the three targets has its own code for it.

So the files hold the bits themselves, as 16 hexadecimal digits. This is `0.1`:
"""

nbCode:
  var ok = false
  let tenth = float64FromHex("3fb999999999999a", ok)
  echo tenth, " ", tenth == 0.1

nbText: """
The 64 bits have three parts: 1 bit for the sign, 11 for the exponent (which power of two),
52 for the mantissa (the digits). The referee can take a float apart and put it back:
"""

nbCode:
  let p = parts(0.1, single = false)
  echo "sign: ", (if p.negative: "-" else: "+"), "  exponent: ", p.exponent, "  mantissa: ", p.mantissa
  echo hexOfFloat(0.1, single = false)

nbNote("""
The usual way to get at the bits of a float is to look at its bytes (`cast`). The library
may not do that ([decision 0008](../../decisions/)): on JavaScript a number has no bytes to
look at. So the referee builds a float with arithmetic instead. The mantissa is a whole
number below 2^53, which a float holds exactly; multiplying it by a power of two only changes
the exponent, and that is exact too. Taking a float apart is the same, backwards.

It is slower than a cast, and it does not matter: the referee reads a few thousand numbers.
""", nkNim, "No bytes, only arithmetic")

nbText: """
## One unit in the last place

The famous example. In every language with float64, `0.1 + 0.2` is not `0.3`:
"""

nbCode:
  echo hexOfFloat(0.1 + 0.2, single = false)
  echo hexOfFloat(0.3, single = false)
  echo ulpDistance(0.1 + 0.2, 0.3, single = false)

nbText: """
The two differ in the last digit: they are neighbours. The distance between two floats,
counted in floats, is measured in *ulp*, units in the last place. Neighbours are 1 ulp apart.

A referee that compared with a small tolerance, as tests of numeric code often do, would call
these two equal. Ours does not: unless a case says otherwise, the answer must be the very
float NumPy returned. Two more things follow from "the same bits":

- `-0.0` is not `0.0`. They are equal for `==`, and they are different floats: `1 / -0.0` is
  minus infinity.
- A NaN (not a number) is a NaN. NaNs have a sign and spare bits too, and those do change
  from machine to machine, so the referee does not look at them.
"""

nbCode:
  echo sameBits(0.0, -0.0), " ", sameBits(notANumber(), notANumber()), " ", sameBits(0.3, 0.3)

nbText: """
## The referee, refereed

A judge that sees nothing passes everything, and a green check would mean nothing. So before
it compares the library, difftest tests itself: it takes NumPy's answer, breaks it in one
small way, and expects to be caught. Among the lines of `selfTest` in `tools/difftest.nim`:

- a value one bit away is caught;
- minus zero for zero is caught;
- an infinity for a NaN is caught, and a NaN for a NaN passes;
- another dtype, or another shape, is caught;
- when 1 ulp is allowed, 1 passes and 2 is caught;
- an integer one away is caught, at both ends of int64 and at the end of uint64;
- a line of a file that the reader does not understand is reported, never skipped;
- every float of the files survives being written to hexadecimal and read again.
"""

nbCode:
  echo "problems found by the self test: ", selfTest()

nbText: &"""
## What was compared, with no array

The library has no array and no function yet. But the files do not need one to be useful:
each case holds its arguments, so anything that can add two numbers can be asked the same
questions. For now that is `tools/candidates.nim`: Nim's own `+`, `*`, `sqrt` and the others,
one number at a time. These are the kernels a backend is made of, and the step that builds the
backend will replace the file with calls to the library.

{nFunctions} functions have cases: the arithmetic of floats (float64 and float32), of
integers (five dtypes, signed and unsigned), comparisons, rounding, booleans, four functions
that are only approximate, and `sum`. The inputs are the awkward values (zeros, infinities,
NaN, the largest and smallest numbers, every pair of them) and random ones.

On each target, difftest says this at the end:

```text
{summaries["nim"]}
```

Three things had to be corrected to get to 0 errors. None is a surprise to someone who knows
NumPy well, and all three would have been bugs in the library.
"""

nbNote("""
With `nim js`, a `float32` is an ordinary JavaScript number, 64 bits wide.
`float32(16777217.0)` should round to 16777216, the nearest float32, and on JavaScript it
stays 16777217. Arithmetic on float32 is not rounded either.

The fix is `Math.fround`, which rounds a number to the nearest float32. For `+`, `-`, `*`, `/`
and `sqrt`, computing in 64 bits and rounding once gives exactly the float32 result (a known
property of these five operations), and the referee confirms it on every case.
""", nkNim, "1. JavaScript has no float32")

nbNote("""
In NumPy, `int8(127) + int8(1)` is -128: integers wrap around. In Nim, `+` on integers raises
an overflow error instead. The kernels use the wrap-around operators (`+%`, `-%`, `*%`), and
for the narrow dtypes compute in 64 bits and fold the result back into range.
""", nkReference, "2. NumPy's integers wrap around")

nbNote("""
`-7 // 2` is -4 in NumPy (it rounds down) and `-7 div 2` is -3 in Nim (towards zero). The
remainder follows: -7 % 2 is 1 in NumPy, -1 in Nim. And an integer divided by zero is 0 in
NumPy, with a warning, where Nim stops the program.

One more was found on the way: `high(int64) div -1` raises an overflow on Nim's JavaScript
backend, where the answer fits. It is on the page [Nim 2 and Nimony](../../two-compilers/).
""", nkReference, "3. NumPy's division rounds down")

nbText: """
## `sum` is not a loop

`sum` has cases and nothing to compare them with yet. It is there to show that the format
carries shapes and arguments such as `axis`, and for a second reason: adding numbers left to
right does not give NumPy's sum. This runs the float64 cases against the plainest loop:
"""

nbCode:
  var same, different = 0
  for item in referenceValues():
    if item[0] != "sum": continue
    for c in parseReference(item[1]).cases:
      if c.args.len != 1 or c.expected.dtype != "float64": continue   # no axis, float64
      var total = 0.0
      for x in arrayArg(c, "x").f: total += x
      if sameBits(total, c.expected.f[0]): inc same
      else:
        inc different
        echo c.label, ": ", ulpDistance(total, c.expected.f[0], single = false), " ulp from NumPy's"
  echo same, " cases the same, ", different, " different"

nbText: &"""
NumPy adds in pairs (*pairwise summation*): it splits a long array in halves, sums each, and
adds the two. The result is closer to the true sum, and it is a different float. The step
that writes `sum` will have to add in NumPy's order, and the cases are waiting for it.

## Does NumPy agree with itself?

Before asking nimarray for NumPy's bits, it is fair to ask NumPy. NumPy has several versions
of its inner loops and picks one when it starts, from what the processor can do: plain
instructions, AVX2, AVX-512 (wider and wider instructions that work on several numbers at
once). An environment variable takes instruction sets away, so one computer can stand in for
three. `machines.py`, beside this post, asks the referee's {nCases} cases three times.

Of {movedRows + stillRows} combinations of function, dtype and machine, {stillRows} return
the same bits as with everything on. These {movedRows} do not:
"""

block:
  type Row = object
    function, dtype, machine: string
    changed: string
    ulp: int
  var rows: seq[Row]
  for r in machines["rows"]:
    if r["changed"].getInt == 0: continue
    rows.add Row(function: "`" & r["function"].getStr & "`", dtype: r["dtype"].getStr, machine: r["machine"].getStr,
                 changed: $r["changed"].getInt & " of " & $r["values"].getInt, ulp: r["max_ulp"].getInt)
  let t = tabella(rows):
    colsLabel {"machine": "instead of AVX-512", "changed": "values that change", "ulp": "farthest, in ulp"}
    fmtMarkdown "function"
    optCssTheme()
  nbTable t

nbText: """
Addition, multiplication, division, `sqrt`, rounding, comparisons, integers and `sum` do not
move: IEEE 754, the standard for floats, says exactly what they return, and every processor
follows it. `exp`, `log`, `sin` and `cos` move. No standard says what their last bit is,
because computing it correctly is expensive, and NumPy's fast loops trade it for speed, each
in its own way.
"""

nbNote("""
The Array API standard says the same in words. It asks for a correctly rounded result only of
`+`, `-`, `*`, `/`, `%`, `reciprocal` and `sqrt`; for the other mathematical functions it
says the result is an *implementation-dependent approximation*
([Accuracy](https://data-apis.org/array-api/2025.12/design_topics/accuracy.html), as read by
the thread that researches the standard; its article will say more).
""", nkReference, "What the standard asks")

nbText: """
## Three targets, three maths libraries

The other side has the same problem. Where does `exp` come from in nimarray?

- On **Nim**, from the maths library of C.
- On **Nimony**, from its own standard library, where these functions are written in Nim.
- On **JavaScript**, from the engine's `Math`.

Three libraries, three last bits. This is how many of the stored values each target misses,
and by how much at most:
"""

block:
  type Row = object
    function: string
    nim, nimony, js: string
  var rows: seq[Row]
  var order: seq[string]
  var cell: Table[string, string]
  for l in targetLines:
    if l.function notin order: order.add l.function
    cell[l.function & "/" & l.target] = &"{l.notSame}, up to {l.farthest} ulp"
  for f in order:
    rows.add Row(function: "`" & f & "`", nim: cell.getOrDefault(f & "/nim", "0"),
                 nimony: cell.getOrDefault(f & "/nimony", "0"), js: cell.getOrDefault(f & "/js", "0"))
  let t = tabella(rows):
    colsLabel {"nim": "Nim", "nimony": "Nimony", "js": "JavaScript"}
    fmtMarkdown "function"
    optCssTheme()
  nbTable t

nbText: &"""
Each function has {2 * 64} values here, half float64 and half float32. Every other function
is the same bits on the three targets. The misses are all within 2 ulp, which is also how far
NumPy is from itself.

## A question for Pietro
"""

nbNote("""
What should "the same value as NumPy" mean for `exp`, `log`, `sin`, `cos` and the functions
like them?

The referee is built so that each case carries its own tolerance, and three answers fit:

1. **A tolerance, in ulp, only for the functions where NumPy itself moves** (the proposal,
   [decision 0009](../../decisions/)). Today 2 ulp for these four, the largest move measured.
   Everything else stays to the bit.
2. **NumPy's bits on one named machine.** nimarray would port NumPy's own loops for these
   functions. The three targets would agree with that machine, and the port is large.
3. **Correct rounding.** The three targets would agree with each other, and none with NumPy,
   which is not correctly rounded.

Until Pietro decides, the files carry answer 1, and decision 0009 is *proposed*.

**Pietro's answer** (23 December 2026): answer 1, a tolerance where NumPy moves. Decision 0009
is [accepted](../../decisions/), and the files already carry it.
""", nkQuestion, "For Pietro: what is the same value?")

nbText: &"""
## The coverage map

The second half of the step is a list. The standard publishes its functions as Python files
with the signatures and no code (*stubs*), one file per section. `tools/coverage.py` reads
them and writes `docs/data/coverage.json`: {coverage["functions"].len} entries, each with its
name in nimarray (camelCase), its section and its status. The [coverage map](../../coverage/)
shows it, with the number of cases NumPy has answered for each function.

Everything is `planned` today. The steps that build functions change that, one row at a time.

## What was checked, and what was not

- Checked: the tests and difftest on Nim {pin.nim}, on Nimony at `{pin.shortNimony}` and on
  JavaScript run by Node; the values written by NumPy {machines["numpy"].getStr}, on Linux,
  on an x86-64 processor with AVX-512.
- Not checked: another processor family (Arm), another operating system, a real browser.
  The tolerance of 2 ulp is measured on one computer standing in for three; a Mac may move
  more.
- Not checked: complex numbers. The format can write them and no case uses them yet.
- The inputs are made only of operations that every machine rounds the same way, so the
  script should write the same inputs anywhere. The first version did not: it built its
  random numbers with a power, and the inputs themselves moved by an ulp between runs.

## What this changes for nimarray

- **A function is done when difftest says so**, on the three targets:
  `nim r tools/difftest.nim`, `sh tools/nimonytest.sh tools/difftest.nim`,
  `nim js -d:nodejs -r tools/difftest.nim`. The tests run it too, so CI needs no new job.
- **New cases come before new code.** `tools/reference.py` gains the cases of a function,
  `uv run tools/reference.py` writes them, and the function is written against them.
- **float32 needs `Math.fround` on JavaScript**, in the backend, behind `when defined(js)`.
  It is the first use of that switch ([Switches](../../switches/)).
- **Integer kernels wrap around and divide as NumPy does.** The ones in
  `tools/candidates.nim` pass every case and can move into the backend as they are.
- **`sum` must add in pairs**, as NumPy does. That is a port of a piece of NumPy, with its
  licence notice, when the step comes.
- **Five new rows** on [Nim 2 and Nimony](../../two-compilers/), one of them a bug of Nim's
  JavaScript backend.
- **Decision 0009 is proposed**, and waits for Pietro's answer to the question above.

## Sources

- [NumPy](https://numpy.org), version {pin.numpy}: the values, and
  [how it picks its loops](https://numpy.org/doc/stable/reference/simd/build-options.html)
  (`NPY_DISABLE_CPU_FEATURES`).
- [The Array API standard {pin.arrayApi}](https://data-apis.org/array-api/{pin.arrayApi}/), and
  its [stubs](https://github.com/data-apis/array-api/tree/main/src/array_api_stubs) (MIT), read
  with Python's `ast` module.
- [IEEE 754](https://en.wikipedia.org/wiki/IEEE_754), the standard for floating point
  arithmetic, and [unit in the last place](https://en.wikipedia.org/wiki/Unit_in_the_last_place).
- [Pairwise summation](https://en.wikipedia.org/wiki/Pairwise_summation), which NumPy uses
  for `sum`.
- [`Math.fround`](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Math/fround).
- nimaki's and gleam-in-nim's difftest, which this one is named after.
- In this repository: `tools/reference.py`, `tools/referee.nim`, `tools/difftest.nim`,
  `tools/candidates.nim`, `tools/coverage.py`, and `docs/devlog/data/the_referee/`.
"""

nbSave
