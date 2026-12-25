## devlog: 25 Dec 2026 F research.9 | Complex numbers, for two compilers and a browser | Three ways to store a complex array, timed on C, on Nimony and in a browser; the hard cases, asked of NumPy, of C and of two standard libraries; a product that NumPy itself does not always give the same; and how to type an imaginary number in Nim.
## kind: research
import std/[json, os, strutils, strformat, sequtils]
import nimib
import ../blocks
import nimarray, nimarray/draw
import nimarray/compat/single
import data/what_does_a_plus_b_times_c_cost/chart
include nimarray/compat/canfail

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0052-a-complex-array-is-pairs-of-floats.md", "The record this post proposes.")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/chart.nim", "The bar charts, from an earlier post.")

let here = docsDir / "devlog" / "data" / "complex_numbers"
let measured = parseFile(here / "measured.json")
let cases = parseFile(here / "cases.json")
let machines = parseFile(here / "machines.json")
let rules = parseFile(here / "rules.json")
let usage = parseFile(here / "usage.json")
let typed = readFile(here / "tryout.nim")

# ---- the timings
const million = 1_000_000
proc at(target, key: string, n = million): float =
  for r in measured["runs"]:
    if r["target"].getStr == target:
      for s in r["sizes"]:
        if s["n"].getInt == n: return s[key].getFloat
  raiseAssert "no timing " & target & " " & key
func ns(x: float): string =
  if x >= 9.95: $int(x + 0.5) else: formatFloat(x, ffDecimal, 1)
func times(a, b: float): string = formatFloat(a / b, ffDecimal, 1)
const nimC = "C"
const nimonyC = "C, by Nimony"
const browser = "browser"

proc bars(target, what: string): seq[Bar] =
  for i, way in ["pairs", "split", "objects"]:
    result.add Bar(name: ["pairs", "two buffers", "objects"][i], value: at(target, what & "_" & way), colour: i)

proc timingTable(): string =
  result = "| | pairs | two buffers | objects |\n|---|--:|--:|--:|\n"
  for target in [nimC, nimonyC, browser]:
    result.add "| **" & (if target == browser: "In a browser" elif target == nimC: "On C, by Nim 2" else: "On C, by Nimony") & "** | | | |\n"
    for (name, what) in [("`z + w`", "add"), ("`z * w`", "mul"), ("`abs(z)`", "abs"),
                         ("`real(z) + real(w)`", "real"), ("Fourier transform", "fft")]:
      result.add "| " & name
      for way in ["pairs", "split", "objects"]: result.add " | " & ns(at(target, what & "_" & way))
      result.add " |\n"

# ---- the hard cases
proc answer(row: JsonNode, who: string): string =
  if row{who} == nil or row[who].kind == JNull: return "—"
  proc short(s: string): string =
    ## Four digits are enough here; the sign of a zero stays.
    if s in ["inf", "-inf", "nan", "0.0", "-0.0"]: return s.replace(".0", "")
    result = formatFloat(parseFloat(s), ffDefault, 4)
    if 'e' notin result and '.' in result: result = result.strip(leading = false, chars = {'0'}).strip(leading = false, chars = {'.'})
    let e = result.find('e')
    if e > 0: result = result[0 ..< e].strip(leading = false, chars = {'0'}).strip(leading = false, chars = {'.'}) & result[e .. ^1]
  let re = short(row[who][0].getStr)
  let im = short(row[who][1].getStr)
  if row["name"].getStr.startsWith("abs"): return re
  result = re & (if im.startsWith("-"): " - " & im[1 .. ^1] else: " + " & im) & "i"
proc sameAs(row: JsonNode, who: string): bool = row[who] == row["numpy"]
proc caseTable(names: openArray[string]): string =
  result = "| | NumPy | C | Nim 2 | Nimony |\n|---|---|---|---|---|\n"
  for name in names:
    for row in cases["cases"]:
      if row["name"].getStr == name:
        result.add "| " & row["shown"].getStr
        for who in ["numpy", "c", "nim", "nimony"]:
          let a = answer(row, who)
          result.add " | " & (if a == "—" or who == "numpy" or sameAs(row, who): a else: "**" & a & "**")
        result.add " |\n"
for row in cases["cases"]:
  doAssert row["nim"] == row["js"], "Nim 2 differs between C and JavaScript: " & row["name"].getStr
var nimWrong, nimonyWrong, nimonyAsked, cWrong = 0
for row in cases["cases"]:
  if not sameAs(row, "nim"): inc nimWrong
  if not sameAs(row, "c"): inc cWrong
  if row["nimony"].kind != JNull:
    inc nimonyAsked
    if not sameAs(row, "nimony"): inc nimonyWrong

# ---- how far NumPy moves
proc moved(function, machine: string, dtype = "complex128"): JsonNode =
  for r in machines["rows"]:
    if r["function"].getStr == function and r["machine"].getStr == machine and r["dtype"].getStr == dtype: return r
  raiseAssert "no row " & function
proc farthest(function, key: string): float =
  for r in machines["rows"]:
    if r["function"].getStr == function: result = max(result, r[key].getFloat)
var still, movers: seq[string]
for r in machines["rows"]:
  let f = r["function"].getStr
  if f == "textbook product" or f in still or f in movers: continue
  if farthest(f, "changed") == 0: still.add f else: movers.add f
for f in ["add", "subtract", "divide", "reciprocal", "conj", "sum", "matmul"]: doAssert f in still, f
doAssert still.len == 7 and still[^1] == "matmul"
let product = moved("multiply", "no AVX2")
doAssert machines["textbook"]["no AVX2|complex128"].getInt == 0 and machines["textbook"]["no AVX2|complex64"].getInt == 0
let fused = readFile(here / "fma.txt").strip.splitLines
doAssert fused.len == 3 and fused[0] == "0.0" and fused[2] == "0.0"

# ---- use
proc uses(lib, what: string): int = usage[lib]["uses"]{what}.getInt
let literals = uses("SciPy", "a literal, `1j`")
let calls = uses("SciPy", "a call, `complex(re, im)`")
let partsRead = uses("SciPy", "a part, `z.real` or `real(z)`")
let conjugates = uses("SciPy", "the conjugate, `conj(z)` or `z.conj()`")

proc formula(name: string): string =
  ## The lines of one block of tryout.nim, without the line that opens it and the prints.
  var inside = false
  var body: seq[string]
  for line in typed.splitLines:
    if line.strip.startsWith("block:"): inside = name in line
    elif line.len > 0 and not line.startsWith("    "): inside = false
    elif inside and "show " notin line and line.strip.len > 0: body.add line
  doAssert body.len > 0, name
  body.join("\n").dedent

nbText: &"""
A complex number is two floats, a real part and an imaginary part, with rules for working on
the pair. nimarray has the names `complex64` and `complex128` and nothing behind them. The next step
builds them. This post finds out what that step should do.

## What we found

- **Store pairs in the buffer we already have**: real, imaginary, real, imaginary, in a seq of
  floats. It is what NumPy, C and PyTorch do, and in a browser it costs nothing extra. A seq
  of complex *objects*, the obvious way in Nim, takes {times(at(browser, "mul_objects"), at(browser, "mul_pairs"))} times as long there for a product.
- **The real part is then a view**: every other float of the same memory. No copy is made.
- **Neither compiler's `std/complex` can do the arithmetic.** On {cases["cases"].len} hard cases, Nim 2's gives
  another answer than NumPy on {nimWrong}. `1 / (1e200 + 1e200i)` is zero, and `sqrt(-4 - 0i)`
  has the wrong sign.
- **NumPy does not agree with itself on a product.** On a processor with a certain instruction
  {(product["changed"].getInt * 100 + product["values"].getInt div 2) div product["values"].getInt}% of our random products end in other digits. Measured the right way the
  difference is tiny, and the referee has to learn that way.
- **An imaginary number can be typed almost as in Python**: `1 + 2'j`, on all three targets.

[Decision 0052](../../decisions/) says all this.
"""

nbNote(&"""
Checked: the timings, on one machine, for `complex128`; {cases["cases"].len} hard cases on NumPy {cases["numpy_version"].getStr}, gcc's C library,
Nim 2 on C and on JavaScript, and Nimony; {movers.len + still.len} functions of NumPy on four machines, three of them
simulated; three formulas that give NumPy's numbers to six decimals on the three targets. Not checked:
the speed of `complex64`; anything on an ARM processor; any browser but Chromium.
""", nkDone, "What was checked")

nbText: """
## Three ways to store them

Take three numbers: 1 + 2i, 3 + 4i and 5 + 6i. They can lie in memory as

- **pairs**: `1 2 3 4 5 6`, one buffer of floats;
- **two buffers**: `1 3 5` and `2 4 6`;
- **objects**: a `seq[Complex[float]]`, each item an object with the fields `re` and `im`.

On C the first and the last are the same bytes. In JavaScript they are not: there an object is
a thing of its own somewhere in memory, and the seq holds references to them.

Pairs have a property that is easy to miss. They are a float array with one more axis, of
length 2, so nimarray can already hold them:
"""

nbCode:
  let pairs = reshape(asarray(@[1.0, 2.0, 3.0, 4.0, 5.0, 6.0]), @[3, 2])
  let realPart = pairs[_, 0]
  let imagPart = pairs[_, 1]
  echo realPart, " ", imagPart

nbFigure "The real part, and the memory it reads. It steps by 2, over the imaginary parts. Nothing was copied.":
  draw(realPart, memory = true)

nbText: &"""
So `real(z)` and `imag(z)` can be views, as they are in NumPy, where writing into `z.real`
changes `z`. And adding two complex arrays is adding two float arrays that are twice as long:
the loop exists.

### What others chose

| Library | Runs in | Stores |
|---|---|---|
| C's own complex type | C | pairs: the standard asks for the layout of "an array type containing exactly two elements" |
| NumPy, PyTorch | C | pairs; the parts are views |
| numpy-ts | a browser | pairs; the parts are views |
| stdlib-js | a browser | pairs, in a `Float64Array` |
| Arraymancer | C | objects, `Tensor[Complex[float64]]` |
| TensorFlow.js | a browser | two buffers: a complex tensor owns two real ones |
| jax-js | a browser | no complex dtype; its Fourier transform takes and returns `real` and `imag`, two arrays |
| FFTW | C | pairs, or two buffers in its advanced interface |

FFTW's manual says why pairs lose nothing: you "can always express an interleaved array in
terms of a split array with appropriate pointers and strides". The reverse is not true. A
function written for two buffers can read pairs, with a stride of 2.

### Timed

The same arithmetic was written three times by hand, over the three ways. Here is a product of two
arrays of a million complex numbers, in a browser:
"""

nbSvg(barChart(bars(browser, "mul"), "nanoseconds a number, in Chromium", "Time of a complex product in a browser: pairs, two buffers, objects"),
  "`z * w` on a million numbers in a browser. Shorter is faster.")

nbText: &"""
And everything, in nanoseconds for one complex number, on a million of them (the transform on
{measured["runs"][0]["sizes"][1]["fft_n"].getInt}):

{timingTable()}
What the table says:

- **Objects are out.** On C they are as good as pairs. In a browser they are {times(at(browser, "add_objects"), at(browser, "add_pairs"))} times slower
  on a sum and {times(at(browser, "fft_objects"), at(browser, "fft_pairs"))} times on a transform. With the `*` of `std/complex`, which makes a new object for
  each answer, a product in a browser takes {ns(at(browser, "mul_operator"))} ns against {ns(at(browser, "mul_pairs"))}. That `*` is slow on C under Nim 2
  too ({ns(at(nimC, "mul_operator"))} ns against {ns(at(nimC, "mul_objects"))} for the same formula written in the loop); we did not look into why. Under Nimony it is not.
- **Two buffers win when one part is read**: `real(z) + real(w)` takes {ns(at(nimC, "real_split"))} ns against {ns(at(nimC, "real_pairs"))}, because
  the pairs bring the imaginary parts along from memory. On a thousand numbers, which fit in the
  nearest cache, they also win the product on C, {ns(at(nimC, "mul_split", 1000))} against {ns(at(nimC, "mul_pairs", 1000))}.
- **Pairs win the large transform**, {ns(at(nimC, "fft_pairs"))} against {ns(at(nimC, "fft_split"))} on C. It jumps about in memory, and with pairs each jump
  brings both parts. That is the program complex numbers are for.

One row is less firm than the others: from one run to the next, `abs` in the browser moved between 17 and 32 ns for pairs and for objects.

Neither pairs nor two buffers win everywhere, so speed does not decide. Pairs win on the rest: the parts are
views, a buffer can be handed to C or to Python as it is, and the library needs no new kind of
buffer.
"""

nbNote("""
The buffer of a `complex128` array is a `seq[float64]`, the one a `float64` array has. The array says that it reads
two floats for each item. Strides keep counting items, as decision 0021 says, and the loops double them.
Today an array takes its dtype from its buffer. A `real(z)` that shares the buffer of `z` needs a dtype of
its own, so that field is the first change of the build step.
""", nkNim, "What it changes in the library")

nbText: &"""
## Where the arithmetic is hard

The textbook gives (a + bi) / (c + di) as (ac + bd) / (c² + d²) for the real part, and something alike
for the other. Take 1 / (1e200 + 1e200i). The answer is about 5e-201, an ordinary float. But
c² is 1e400, which no float holds, so it becomes infinity, and the quotient becomes zero.

NumPy divides by the larger of c and d first, so that nothing is squared. C does something
similar. Nim 2 and Nimony use the textbook. In bold, what differs from NumPy:

{caseTable(["div big", "div small", "div huge", "div zero", "div inf"])}
NumPy is not perfect either: it cannot divide 1e308 + 1e308i by itself. We copy that, since NumPy
says the values (decision 0004).

### Infinity and nan

{caseTable(["mul inf", "mul inf nan", "abs inf nan", "exp big", "exp inf", "tanh big", "pow zero"])}
C has a rule that NumPy does not follow. In Annex G of its standard, a number with one infinite part "is regarded
as an infinity (even if its other part is a NaN)", and an infinity times any number but zero (or nan) must be an
infinity. So when a product comes out as nan + nan i, C looks at the operands again and repairs
it; the annex prints the code, some thirty lines more than the textbook's. The array standard allows both, and says that behaviour is "unlikely to be consistent
across implementations". We follow NumPy, which is also the shorter code.

### Two sides of a line

Every number has two square roots. For −4 they are 2i and −2i, and `sqrt` must pick one. Walk
round zero on a circle and look at the root: it changes slowly, and after a full
turn it has become the *other* root. So there has to be a line where the
function jumps. By convention that line, the **branch cut**, is the negative real axis: just above it the root of −4 is
near 2i, just below it near −2i.

And on the line itself? Floats have two zeros, `0.0` and `-0.0`, and here the difference has a
use. −4 + 0i is the upper side and −4 − 0i the lower one. William Kahan made this argument in 1987: with a signed
zero these functions "can all be continuous up to and onto their boundary slits". C made it a rule: its functions are
"continuous onto both sides of their branch cuts, taking into account the sign of zero".

{caseTable(["sqrt above", "sqrt below", "log above", "log below", "asin above", "asin below", "sqrt thin"])}
Both compilers' `sqrt` ignores the sign and gives 2i for both sides. Nim 2's `arcsin` gives the
lower side for both. Nimony's `sqrt` also loses a small part (5e-11 becomes 0) by subtracting two numbers that are
almost equal, and its module has no `arcsin`.

Over all the cases Nim 2 differs from NumPy on {nimWrong} of {cases["cases"].len}, the same ones on C and on JavaScript;
Nimony on {nimonyWrong} of the {nimonyAsked} it has a function for; C itself on {cWrong}.
One of Nim 2's is only a last digit, in `sqrt(1e308 + 1e308i)`, where Nimony overflows.
"""

nbNote("""
NumPy's own versions of these functions are in one file, `npy_math_complex.c.src`: 18 functions, most of them taken
from FreeBSD's library, used where the system's C library is missing one or gets a cut wrong. They call only real functions
(`exp`, `sin`, `hypot` and so on), which nimarray has on the three targets. So the build step ports that file, licence notice included, instead of
writing formulas of its own.
""", nkReference, "Where to take them from")

nbText: &"""
## A product that is not always the same

The referee compares nimarray with stored NumPy values, to the bit where it can. Is NumPy's complex
product always the same number? We asked one NumPy the same {product["values"].getInt} products with all of the processor's
instructions and with some switched off. {product["changed"].getInt} answers changed.

The cause is one instruction, the **fused multiply-add**: it computes `x * y + z` and rounds once,
where two instructions round twice. The real part of a product, `a*c - b*d`, is where it shows. Let
ε be 2⁻⁵², the gap between 1 and the next float, and multiply (1 + ε + 1i) by (1 − ε/2 + 1i). The real part should be
about 1.1e-16. With one rounding it is. With two it is exactly 0.

Counted in units in the last place, which is how the referee counts, that is hopeless: one part was off
by {farthest("multiply", "part_ulp").int} units, and nothing stops it from being a million. But the number as a whole has barely moved. Measured
against its modulus (its distance from zero), no product moved by more than {formatFloat(farthest("multiply", "number_eps"), ffDecimal, 1)} ε.

So a complex tolerance has to be **about the whole number**. Here is how far each function moved, on
both dtypes, over a processor without the instruction and another C library (musl):
"""

block:
  var t = "| | one part, in last places | the number, in ε |\n|---|--:|--:|\n"
  for f in ["multiply", "square", "abs", "sqrt", "exp", "expm1", "log", "log1p", "sin", "tan", "tanh", "asin", "atanh", "pow"]:
    doAssert f in movers, f
    t.add &"| `{f}` | {farthest(f, \"part_ulp\").int} | {formatFloat(farthest(f, \"number_eps\"), ffDecimal, 1)} |\n"
  nbText: t

nbText: &"""
The number in ε stays small for all but one. NumPy computes `log1p(z)` from the modulus of 1 + z, which loses the digits of a small z, and the answer
moves by thousands. Its cases must stay away from there, or say so.

{still.len} functions never moved: {still.mapIt("`" & it & "`").join(", ")}. The first six can be compared to the bit. The
matrix product cannot be trusted from this test: NumPy hands it to another library, OpenBLAS, which our switches do not reach. It keeps the tolerance
it has for real numbers, made whole.

### The product can be exact too

Without the fused instruction, NumPy's product was the textbook formula to the last bit, on all
{product["values"].getInt} products of both dtypes. So the values are to be stored from a NumPy with that instruction switched off (one
environment variable), and nimarray computes the textbook. Two things can still spoil it.

**A compiler can fuse by itself.** The C standard lets it, unless the program says no; the standard's own
example of a complex product starts by saying no. gcc fuses when the processor has the instruction. The product
above, written in Nim and compiled as usual, then with `-mfma`, then with `-mfma -ffp-contract=off`:

```text
{fused.join("\n")}
```

The usual x86 build does not have the instruction. A 64-bit ARM processor always has it, so
nimarray on a recent Mac may already give other last digits in `a * b - c`. We have no such machine to try. The build step should pass
`-ffp-contract=off`.

**`complex64` in a browser.** JavaScript computes in 64 bits. For one operation, rounding the answer
to 32 bits gives the right `float32`. A product is three operations, and each needs its own
rounding:
"""

nbCode:
  var differ = 0
  for k in 1 .. 1000:
    let a = toSingle(1.0 / float(k))
    let b = toSingle(1.0 / float(k + 1))
    let c = toSingle(1.0 / float(k + 2))
    let d = toSingle(1.0 / float(k + 3))
    let atTheEnd = toSingle(a * c - b * d)
    let eachTime = toSingle(toSingle(a * c) - toSingle(b * d))
    if atTheEnd != eachTime: inc differ
  echo differ, " of 1000 real parts differ"

nbText: &"""
## How a user types one

Python has a literal, `2j`. SciPy's own files use it {literals} times, and call `complex(re, im)` {calls} times. They read a
part {partsRead} times and conjugate {conjugates} times. The literal nearly always stands in a formula: `exp(-2j * pi * k / n)`,
`1j * w`.

| Language | An imaginary number |
|---|---|
| Python | `1 + 2j` |
| Julia | `1 + 2im`, with `im` a constant |
| Rust (num-complex) | `Complex::new(1.0, 2.0)` |
| Nim, `std/complex` | `complex(1.0, 2.0)`, `1.0 + 2.0 * im(float)` |
| Arraymancer | `complex(re, im)`, on numbers and on tensors |
| PyTorch, TensorFlow.js | `complex(real, imag)`, on two tensors |

Julia's manual says why its constant is not `i` or `j`: "they are such popular index variable names". That holds
in Nim. A constant `j` would be hidden by the first `for j in ...`, without an error.

Nim has another way: a number followed by `'` and a name calls a function of that name. So `2'j` can be an
imaginary number, and a variable `j` does not touch it. It works on Nim, on JavaScript and on
Nimony. Three formulas, over a try-out that keeps pairs in today's nimarray:

**How much of each frequency a filter lets through** (`1 / (1 + 1j * w)` in NumPy)

```nim
{formula("low-pass")}
```

**Points round a circle** (`np.exp(2j * np.pi * k / 5)`)

```nim
{formula("circle")}
```

**A Fourier transform by its definition** (`np.exp(-2j * np.pi * (n[:, None] * n) / 4)`)

```nim
{formula("Fourier")}
```

All three print NumPy's numbers, on the three targets.

### Two arrays into one

Python users build a complex array as `x + 1j * y`. It has a trap:

```python
x = np.array([1.0, np.inf]);  y = np.array([np.inf, 0.0])
{rules["rules"][2]["code"].getStr}
# {rules["rules"][2]["printed"].getStr}
```

The first number should be 1 + inf i. But `1j` is 0 + 1i, and 0 times infinity is nan. `complex(x, y)` puts the
two parts side by side and computes nothing, so nimarray should have it, although the array standard does not.

C met the same trap and has two ways out. One is a macro, `CMPLX(x, y)`, which does what our `complex` does.
The other is a type for purely imaginary numbers, with no real part to multiply: there infinity times i is just
infinity i. That type is optional, and gcc does not have it: its `INFINITY * I` is nan + inf i, as in NumPy.

### Names that mislead

In Nim's library `Complex64` is two 64-bit floats. In NumPy that is `complex128`, and `complex64` is two
32-bit ones. The two names look the same and differ by a factor of two. nimarray keeps NumPy's names
for its dtypes, and should not hand on Nim's.

And with `std/complex` alone, `1 + 2'j` does not compile: its `+` wants two floats of one type, and 1 is an integer.
The library has to add a `+` for that.

## Which is larger, 1 or 100i?

There is no order of the complex numbers that fits their arithmetic, and the standard defines none. NumPy compares the real parts, then the
imaginary ones: `np.max` of 1 and 100i is 1. It also turns a complex array into a real one when asked, by dropping the
imaginary parts with a warning; the array standard forbids it. C is split: `<` on complex numbers does not
compile, and a cast to a real type drops the imaginary part.

We propose to fail in both cases. A user who wants the largest number means `max(abs(z))` or
`max(real(z))`, and the message can say so.

## What the referee needs

The cases to add before the code, as every function gets its cases first:

| Cases | Why |
|---|---|
| the {cases["cases"].len} hard ones above, for both dtypes | overflow, infinity, nan, the cuts |
| each function with a cut, on both sides of it with both zeros | the sign of a zero is part of the answer |
| random products, from NumPy without the fused instruction | to the bit |
| a real number beside a complex array: `1i * inf` | NumPy makes the real number complex first, so a nan appears |
| a real array beside a complex one, and a cast between them | the promotion |
| sums of 3, 4, 64, 65, 1000 and 10,000 numbers, and of a view | a complex sum adds in another order than a real one |
| views: `real(z)`, `z[_, 1]`, a transpose, a negative step | the doubled strides |
| `isinf` and `isnan` of inf + nan i | both are true |
| `z < w`, `max(z)`, a cast to `float64` | must fail |

The sum was a surprise. NumPy adds a real array with eight running totals, and a complex one with
four for each part. So the real part of a sum is not the sum of the real parts, in the last
digits. The float loop can be reused for `+` and not for `sum`.
"""

nbNote("""
`1 + 2'j` beside `complex(1.0, 2.0)`. The apostrophe is Nim's own way to mark a number, and the letter is Python's. The other ways are the call
alone, which makes formulas longer, or a constant such as `im`. We recommend having the first two.

**Pietro's answer**, 25 December 2026: yes.
""", nkQuestion, "For Pietro: is `2'j` the right spelling?")

nbNote("""
NumPy answers `z < w`, `sort(z)` and `max(z)`; we propose that nimarray fails, with a message that names `abs` and `real`. A ported formula
that relies on NumPy's order would stop instead of running. We expect few.

**Pietro's answer**, 25 December 2026: yes, refuse.
""", nkQuestion, "For Pietro: refuse to order complex numbers?")

nbText: """
## What this changes for nimarray

- [Decision 0052](../../decisions/): pairs in the float buffer, parts as views, NumPy's
  arithmetic, a tolerance on the whole number, `2'j`, and no order.
- The step *Complex numbers* on the [roadmap](../../roadmap/) says how a complex array is stored and
  which cases come first.
- The page [Nim 2 and Nimony](../../two-compilers/) has two new rows: the two `std/complex`, and a compiler
  that fuses a product with a sum.
- Fourier transforms, in phase 4, get the layout that was the fastest on a large one.

## Sources

- The [Array API standard](https://github.com/data-apis/array-api/tree/2025.12), 2025.12: its pages on complex numbers, `multiply`, `divide`, `sqrt` and `log`.
- [NumPy 2.5.5](https://github.com/numpy/numpy/tree/v2.5.5/numpy/_core/src): `umath/loops.c.src`, `umath/loops_arithm_fp.dispatch.c.src`, `umath/loops_utils.h.src`, `npymath/npy_math_complex.c.src`.
- William Kahan, [Branch Cuts for Complex Elementary Functions, or Much Ado About Nothing's Sign Bit](https://people.freebsd.org/~das/kahan86branch.pdf), 1987.
- The C standard, in its public drafts [N1570](https://port70.net/~nsz/c/c11/n1570.html) (C11) and [N3220](https://www.open-std.org/jtc1/sc22/wg14/www/docs/n3220.pdf) (C23): the layout (6.2.5), contracted expressions (6.5), `<complex.h>` (7.3) and Annex G, *IEC 60559-compatible complex arithmetic*. LLVM's code for the product is [`muldc3.c`](https://github.com/llvm/llvm-project/blob/main/compiler-rt/lib/builtins/muldc3.c).
- The code of [numpy-ts](https://github.com/dupontcyborg/numpy-ts), [stdlib-js](https://github.com/stdlib-js/stdlib), [TensorFlow.js](https://github.com/tensorflow/tfjs), [jax-js](https://github.com/ekzhang/jax-js), [Arraymancer](https://github.com/mratsim/Arraymancer) and [num-complex](https://github.com/rust-num/num-complex), read on 24 December 2026.
- PyTorch's page [Complex Numbers](https://docs.pytorch.org/docs/stable/complex_numbers.html); Julia's manual, [Complex and Rational Numbers](https://github.com/JuliaLang/julia/blob/master/doc/src/manual/complex-and-rational-numbers.md); [FFTW](https://github.com/FFTW/fftw3)'s manual, *Interleaved and split arrays*.
- `std/complex` of Nim 2.4.4 and of Nimony at the pin.
"""

nbSave
