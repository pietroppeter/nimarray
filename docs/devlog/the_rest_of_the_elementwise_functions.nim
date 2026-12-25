## devlog: 24 Dec 2026 Z build.10 | The rest of the elementwise functions | A power, the bits of integers, the hyperbolic functions and thirty others: what each operator means in Nim, and three functions that are harder than they look.
## kind: build
import std/[strutils, strformat, json, tables, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import ../../tools/difftest

nbInit
nb.usePost()
nb.builtWith("src/nimarray/kernels.nim", "Each operation on one number, whole, as it is today (the post quotes it as it was on 24 December 2026).")
nb.builtWith("src/nimarray/compat/maths.nim", "The maths functions the three targets do not spell alike.")
nb.builtWith("src/nimarray/operators.nim", "The operators: `^`, the words for bits, and the rest.")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: `build_elementwise` is this step's part.")
nb.builtWith("tests/test_elementwise.nim", "The tests of this step beside the referee.")

let here = docsDir / "devlog" / "data" / "the_rest_of_the_elementwise_functions"

# the conformance test, run when the page is built
let tally = conformance(bkCpu, true)
doAssert tally.errors == 0

# the counts of the day, from what the referee printed then
var refereeLine = ""
for line in readFile(here / "referee.txt").splitLines:
  if line.startsWith("conformance cpu:"): refereeLine = line
doAssert refereeLine.len > 0
let nFunctions = refereeLine.split(" functions")[0].split(" ")[^1]
let nCases = refereeLine.split(" cases")[0].split(" ")[^1]
let nValues = refereeLine.split(" values")[0].split(" ")[^1]

# NumPy beside itself on other machines
let machines = parseFile(here / "machines.json")
var changed, asked, farthest: OrderedTable[string, int]
for r in machines["rows"]:
  let f = r["function"].getStr
  changed.mgetOrPut(f, 0) = max(changed.getOrDefault(f), r["changed"].getInt)
  if r["changed"].getInt == changed[f]: asked[f] = r["values"].getInt
  farthest.mgetOrPut(f, 0) = max(farthest.getOrDefault(f), r["max_ulp"].getInt)
var still, moving: seq[string]
var most = 0
for f, far in farthest:
  if far == 0: still.add "`" & f & "`"
  else: moving.add f
  most = max(most, far)

nbText: &"""
The Array API standard has 67 functions that work item by item. nimarray had about half. This
step builds the others, for real numbers and for bools: a power, the inverse and hyperbolic
functions, logarithms, signs, the bits of integers, and `/` between whole numbers. Only
`conj`, `real` and `imag` are left, which wait for complex numbers.

## The findings, first

- **`-x ^ 2` is not what a Python user expects.** Nim gives the minus to the number first, so
  it is `(-x) ^ 2`. A bell curve copied from Python goes the wrong way up, without an error.
- **`flags and mask == mask` is the other trap**, and this one now fails with a message that says
  where the parentheses go.
- **1.0 divided by 0.1, rounded down, is 9.** Three functions look like one line and are not:
  the division that rounds down, its remainder, and the next float.
- **NumPy does not agree with itself on {moving.len} of these functions**: on another processor, or with
  another C library, the last digits move by up to {most} units. The other {still.len} measured are the same
  bits everywhere, and there nimarray must give the same bits too.
- **{nCases} cases pass** for {nFunctions} functions, {nValues} values, on Nim, Nimony and JavaScript. The
  referee caught one real mistake on the way, in a number near 10 to the -292.

Everything here can be typed today:
"""

nbCode:
  let x = asarray(@[-2.0, -0.5, 0.0, 3.0])
  echo x ^ 2
  echo sign(x), " ", copysign(1.0, x)
  echo 7 / asarray(@[1, 2, 4])
  echo hypot(asarray(@[3.0, 5.0]), asarray(@[4.0, 12.0]))
  echo asarray(@[1, 2, 3]) shl 4

nbText: """
## A power, and the minus in front of it

Python writes a power `**`. Nim lets a library define `**`, but it decides how strong an
operator is from how it is spelled, and one that starts with `*` is as strong as `*`. Then
`2 * x ** 2` would be read from the left, as `(2 * x) ** 2`. Nim's own operator is `^`, the
strongest between two values, so `2 * x ^ 2` squares first, as it should. The survey of
[How array formulas are written](../how-array-formulas-are-written/) had already pointed there.

One thing differs from Python. An operator in front of a value (a minus, a `not`) goes before
*every* operator between two values. Here on Nim's own numbers, with no array in sight:
"""

nbCode:
  import std/math
  let two = 2.0
  echo -two ^ 2.0, " ", -(two ^ 2.0)

nbText: """
Which languages do the same? I asked the ones on this machine for minus two squared:
"""

block:
  var table = "| Language | Written | Answer |\n|---|---|---|\n"
  for line in readFile(here / "minus.txt").splitLines:
    if line.len == 0 or line[0] == '#': continue
    let cells = line.split('|')
    table.add &"| {cells[0]} | `{cells[1]}` | {cells[2]} |\n"
  nbText: table

nbText: """
Python, Ruby, Perl, PHP and awk follow the mathematics, and so do Julia and R by their manuals. Nim and `bc`, the old Unix
calculator, take the minus first. JavaScript refuses to guess and asks for parentheses.

It matters because the most common formula with a minus and a power is the bell curve,
`exp(-x ** 2)` in Python. Typed the same way here:
"""

nbCode:
  let d = asarray(@[0.0, 1.0, 2.0])
  echo "copied:  ", round(exp(-d ^ 2) * 1000) / 1000
  echo "meant:   ", round(exp(-(d ^ 2)) * 1000) / 1000

nbText: """
The first line grows where it should fall. nimarray cannot change how Nim reads a line. It
could look at the program's text and refuse the first form, as JavaScript does. I left it as
Nim has it, because a power of arrays then reads like a power of numbers, and wrote the trap
in the three places a user looks: the Reference, the user guide and `llms.txt`, which is what
an assistant reads before it writes the formula.

With a number as exponent, three powers are not computed as powers. NumPy does the same: 2
is a product, 0.5 a square root, -1 a division. They are faster, and exact where a general
power may be off by one digit. The code is what it sounds like:

```nim
proc powerOf(x: Array; n: float): Array {.canFail.} =
  if n == 2.0: result = square(x)
  elif n == 0.5: result = sqrt(x)
  elif n == -1.0: result = reciprocal(x)
  else: result = pow(x, beside(x, n))
```

`beside(x, n)` turns the number into an array with no axes and the dtype of `x`, as every
operator here does with a number.

### A power of whole numbers

Between integers a power is products, and it wraps around as products do. Multiplying 13 times
to get a 13th power is wasteful. Squaring is better: 13 is 8 + 4 + 1, so the 13th power is the
8th times the 4th times the 1st, and each of those is the square of the one before. Five
products instead of twelve:

```nim
proc powerSigned*(a, b: int64; bits: int): int64 =
  result = 1'i64
  var square = a
  var left = b
  while left > 0'i64:
    if left mod 2'i64 == 1'i64: result = wrapSigned(result *% square, bits)
    left = left div 2'i64
    if left > 0'i64: square = wrapSigned(square *% square, bits)
```

`*%` is Nim's product that wraps instead of failing, and `wrapSigned` brings the answer back
into 8, 16, 32 or 64 bits.

A negative exponent has no whole answer (2 to the -1 is a half). NumPy raises an error, and so
does nimarray, which says what to write:
"""

nbCode:
  let whole = asarray(@[1, 2, 4])
  echo whole ^ 13
  try: discard whole ^ -1
  except ArrayError as e: echo e.msg
  echo whole ^ -1.0

nbText: """
## Bits, with Nim's words

An integer is also a row of bits, and programs use it as a row of small switches: 6 is `110`,
so its second and third switches are on. `and` keeps the switches that are on in both
numbers, `or` those on in either, `xor` those on in exactly one, `not` turns each around, and
`shl` and `shr` move the whole row left or right. Those are Nim's words for its own integers,
so they are the words for arrays too:

| Python | nimarray | The function |
|---|---|---|
| `a & b` | `a and b` | `bitwiseAnd(a, b)` |
| `a \| b` | `a or b` | `bitwiseOr(a, b)` |
| `a ^ b` | `a xor b` | `bitwiseXor(a, b)` |
| `~a` | `not a` | `bitwiseInvert(a)` |
| `a << 2` | `a shl 2` | `bitwiseLeftShift(a, 2)` |
| `a >> 2` | `a shr 2` | `bitwiseRightShift(a, 2)` |

The same words already combined arrays of bools, as in `x > 0 and x < 2`. That line needs no
parentheses, because in Nim `and` comes *after* a comparison. In Python `&` comes before it,
and forgetting the parentheses is a mistake every NumPy user has made.

But the price is on the other side. To ask which numbers have the third switch on:
"""

nbCode:
  let flags = asarray(@[1, 6, 7, 12])
  echo (flags and 4) == 4
  try: echo flags and flags == 4
  except ArrayError as e: echo e.msg

nbText: """
Without the parentheses Nim reads `flags and (flags == 4)`: integers beside bools. NumPy's
rule for that pair is to count true as 1 and go on, so a program would run and answer
something else. Here the operator refuses the pair, in one small procedure that every one of
these operators calls first:

```nim
proc sameLogic(op: string; d1, d2: DType) {.canFail.} =
  if (d1 == dtBool) != (d2 == dtBool):
    fail("`" & op & "` between " & name(d1) & " and " & name(d2) & ": it takes two arrays of bools or two " &
         "of integers. In Nim it is weaker than a comparison: write (a " & op & " b) == c")
```

Who means it calls the function: `bitwiseAnd` mixes the two as NumPy does, and the referee
checks that it does.

A shift hides one more difference between languages. Moving a row of 8 bits by 8 places or more
leaves nothing, and NumPy says 0. C calls it undefined, and a processor often moves by the
remainder instead, so 8 places become none. The kernel checks first:

```nim
of bBitwiseLeftShift: result = (if b >= uint64(bits): 0'u64 else: wrapUnsigned(a shl b, bits))
```

## Three functions that are not one line

### Rounding a division down

`a // b` on floats looks like `floor(a / b)`. Here are both, for 1 divided by a tenth:
"""

nbCode:
  let one = asarray(@[1.0])
  let tenth = asarray(@[0.1])
  echo floor(one / tenth), " ", one // tenth, " ", one % tenth

nbText: """
Ten or nine? The number 0.1 cannot be written exactly in binary. The float nearest to it is a
little *more* than a tenth, so it fits into 1.0 nine times, with almost a tenth left over. The division `1.0 / 0.1`
is 9.99999..., which rounds to the nearest float, 10, before `floor` sees it.

NumPy answers 9, as Python does, and the way there is to take the remainder first. `mod`
between floats is exact: no digit is lost. What is left after taking it away divides almost
evenly, and a rounding in that last division is put right by going to the nearest whole number:

```nim
proc floorDivideFloat*(a, b: float; single: bool): float =
  if b == 0.0 or a != a or b != b: return a / b
  let rest = a mod b
  var quotient = a - rest
  if single: quotient = toSingle(quotient)
  quotient = quotient / b
  if single: quotient = toSingle(quotient)
  if rest != 0.0 and ((b < 0.0) != (rest < 0.0)): quotient = quotient - 1.0
  if quotient != 0.0:
    result = floor(quotient)
    if quotient - result > 0.5: result = result + 1.0
  else:
    result = 0.0
    if isNegative(a / b): result = -0.0
```

`single` is for `float32`. The kernels compute in 64 bits, and NumPy rounds to 32 after each
step, so this procedure does too; rounding once at the end gives other answers. The last line
is about the sign of a zero, which the referee also compares.

### The next float

`nextafter(a, b)` is the float right after `a` on the way to `b`. A C library does it by
reading the float's 64 bits as an integer and adding one. JavaScript has no such view of a
number that is cheap and simple, and a `cast` is written another way on each target. A paper
of 2009 by Siegfried Rump, Paul Zimmermann, Sylvie Boldo and Guillaume Melquiond does it with
one product and one sum.

The idea: the distance from `a` to the next float is between one and two times `a` times 2 to
the -53. Add a bit more than half of that distance and the sum falls between the two floats,
nearer to the next one. The computer rounds to the nearest float, and that is the answer:

```nim
result = size + up * (size * (half64 * (1.0 + 2.0 * half64)))
```

`size` is `a` without its sign, `up` is 1 or -1, `half64` is 2 to the -53.
"""

nbCode:
  echo nextafter(asarray(@[1.0, 1000.0]), inf)
  echo nextafter(asarray(@[1.0, 1000.0]), inf) - asarray(@[1.0, 1000.0])

nbText: """
This works as long as the small product is itself a normal float. Below 2 to the -1022 floats
lose digits (they are called *subnormal*), so for a tiny `a` the step is computed on a number
scaled up, and scaled back. **The referee found my mistake here.** I had put the border one
power of two too low, at 2 to the -970, and just above it the step had lost its last digit. Of
the values NumPy gave for `nextafter`, chosen around the borders of the format, two came back
wrong. The border is 2 to the -969, and with it all of them are right on the three targets. I would not have
thought of testing that number by hand, but the list of cases had been written before the
code, from the places where floats change behaviour.

### The logarithm of a sum of exponentials

`logaddexp(a, b)` is `log(exp(a) + exp(b))`, which is how probabilities are added when only
their logarithms fit in a float. Computed as written it fails for any number above 709, where
`exp` is infinite. Taking the larger one out of the sum avoids it: the answer is the larger, plus
`log(1 + exp(the difference))`, with a difference that is never positive.
"""

nbCode:
  let p = asarray(@[-1000.0, 1000.0])
  echo log(exp(p) + exp(p)), " ", logaddexp(p, p)

nbText: """
`log(1 + y)` for a tiny `y` loses `y`, so that part is `log1p`, a function of its own. C and
JavaScript both have it, Nimony's library has it, and Nim 2's does not. It is borrowed on Nim 2
in a module for such things, `compat/maths.nim`, with its companion `expm1`. The same module repairs one answer of
JavaScript: 1 to the power of a NaN is 1 in C and in NumPy, and NaN in a browser.

## Where a function lives

Most of the new functions are one line each in the maths library of C or of JavaScript. What
nimarray adds is the way to them, in four places. Here is `sinh`, whole:

```nim
# ops.nim: its name, and the dtypes it is for
of uSinh: result = "sinh"
# kernels.nim: what it does to one number
of uSinh: result = sinh(a)
# cpu.nim: the branch that makes the operation a constant, so its loop holds nothing else
of uSinh:
  const theOp {.inject.} = uSinh
  body
# functions.nim: the public name, with its documentation and an example that runs
proc sinh*(x: Array): Array {.canFail.} =
  result = apply(uSinh, x)
```

The third is there for speed: the choice among the operations is made once per call, not once
per number ([The reference CPU backend](../the-reference-cpu-backend/) tells why). The tape,
the backend that records, needed no change at all: it stores the name and runs it later on the
CPU.

Dividing whole numbers needed one new question in `ops.nim`: what the two arrays become
*before* the operation.

```nim
proc operandDType*(op: BinaryOp; d: DType): DType =
  if op == bDivide and (d == dtBool or isInteger(d)): result = dtFloat64
  else: result = d
```

## When NumPy disagrees with itself
"""

doAssert operandDType(bDivide, dtInt8) == dtFloat64 and operandDType(bDivide, dtFloat32) == dtFloat32

nbText: &"""
nimarray's values are NumPy's, to the bit, except where NumPy has more than one answer
([decision 0009](../../decisions/)). `sin` is an approximation, and NumPy picks a different
one according to the processor it runs on. So before allowing a function to be a little off, I
asked the same NumPy the same questions on four machines: with all of this processor's
instructions, without AVX-512, without AVX2 too, and with another C library, musl, in place of
glibc. How many answers changed, at the most, and how far, counted in floats:
"""

block:
  type Row = object
    function: string
    asked, changed, farthest: int
  var rows: seq[Row]
  for f in moving: rows.add Row(function: f, asked: asked[f], changed: changed[f], farthest: farthest[f])
  let t = tabella(rows, rownameCol = "function"):
    tabHeader "Functions whose last digits move", "one dtype on one machine, the worst of each; the distance is in floats"
    colsLabel:
      asked: "values"
      changed: "changed"
      farthest: "farthest"
    optCssTheme()
  nbTable t

nbText: &"""
Nothing moves by more than {most}, so {most} is what these functions may differ by, as `exp` and `sin`
already could. {still.join(", ")} never moved, and there the referee accepts only the same bits.

`hypot` and `logaddexp` are why the fourth machine is there. NumPy leaves them to the C library, so
changing the processor changed nothing, and I had first written them down as exact. Only another
library showed that they are not.
"""

nbNote("""
Nothing here had Pietro's yes: he was away, and had left the choices to the threads until his
review. They are written down as [decision 0046](../../decisions/#0046-a-power-is-and-bits-are-nim-s-words),
and each is a few lines to change.

1. **`-x ^ 2` is `(-x) ^ 2`**, as Nim reads it, with warnings in the documentation. The other
   way is to refuse it when the program is compiled, as JavaScript does; it costs a macro that
   looks at the program's text. **Pietro's answer**, 25 December 2026: it is normal to him, "no refusal"
   ([decision 0046](../../decisions/)).
2. **`and`, `or`, `xor` refuse a bool beside an integer**, where NumPy goes on.
3. **`sqrt`, `exp` and the others refuse whole numbers.** The standard allows it. NumPy turns
   them into floats, of 16, 32 or 64 bits depending on the integer. Giving `float64` always
   would be friendlier.

**Pietro's answer** on the rest of the record, the same day: ok, with the parentheses where Nim asks for them.
""", nkQuestion, "For Pietro: three choices about how it feels")

nbText: """
## What this changes for nimarray

- Every elementwise function of the standard is there for real numbers and bools. The
  [Coverage map](../../coverage/) says which ones still wait for complex numbers.
- Two real formulas lose a detour: the mean squared error is `mean((y - pred) ^ 2)`, as in
  NumPy.
- The [user guide](../../guide/) has a power, the bits, the two traps, and the reasons.
- `tools/reference.py` now has the places where floats change behaviour as a list, which the
  next functions can use.
- The step *Complex numbers* can start: it widens the kernels this step finished.
- Speed was not measured here. The page of the step *Faster loops* will do it.

## Sources

- Siegfried M. Rump, Paul Zimmermann, Sylvie Boldo, Guillaume Melquiond, [Computing predecessor
  and successor in rounding to nearest](https://link.springer.com/article/10.1007/s10543-009-0218-z),
  BIT Numerical Mathematics 49, 2009. The method is theirs. I did not have the paper's text at hand
  while writing the code: the referee is what checks the result.
- The Array API standard 2025.12, [elementwise functions](https://data-apis.org/array-api/latest/API_specification/elementwise_functions.html):
  read from its [stubs](https://github.com/data-apis/array-api/blob/d016d578040d151707a5b7dd2ba1e55f48a8d511/src/array_api_stubs/_2025_12/elementwise_functions.py).
- NumPy 2.5.5: the division of floats in
  [npy_math_internal.h.src](https://github.com/numpy/numpy/blob/v2.5.5/numpy/_core/src/npymath/npy_math_internal.h.src),
  the powers that are not powers in
  [number.c](https://github.com/numpy/numpy/blob/v2.5.5/numpy/_core/src/multiarray/number.c).
- How strong an operator is: [Nim's manual](https://nim-lang.org/docs/manual.html),
  [Python's reference](https://github.com/python/cpython/blob/3.14/Doc/reference/expressions.rst),
  [Julia's manual](https://docs.julialang.org/en/v1/manual/mathematical-operations/),
  [R's help page on syntax](https://github.com/wch/r-source/blob/trunk/src/library/base/man/Syntax.Rd).
  The table of minus two squared was run, not read.
- The four machines are one machine: the processor's instructions were turned off with NumPy's
  own switch, and musl came with another Python. An ARM processor was not tried.
"""

nbSave
