## devlog: 24 Dec 2026 K | Operators and brackets | A formula now reads as it does on paper: operators with a number on either side, in-place ones, brackets as Nim writes them, on one new request to the backend. And how the matrix product came to be written `x ∙ w`.
## kind: build
import std/[strutils, strformat, os, tables]
import nimib
import ../blocks
import nimarray
import ../../tools/[difftest, referee]
import ../../reference/values/index
import ../../reference/chains

nbInit
nb.usePost()
nb.builtWith("src/nimarray/operators.nim", "The operators, whole, as they are today (the post quotes them as they were on 24 December 2026).")
nb.builtWith("src/nimarray/brackets.nim", "The brackets, whole.")
nb.builtWith("src/nimarray/compat/syntax.nim", "What looks at a program's text: a macro on Nim 2, a plugin on Nimony.")
nb.builtWith("src/nimarray/compat/plugins", "Nimony's plugin for the brackets.")
nb.builtWith("tests/test_operators.nim", "What the referee's values do not say: dtypes, sharing, what fails.")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: this step added the cases of the operators and of the brackets.")
nb.builtWith("tools/chains.py", "Asks NumPy for the strides of chains of views: this step added one item and a new axis.")
nb.builtWith("tools/conformance.nim", "Computes every case of the referee on every backend.")

let here = docsDir / "devlog" / "data" / "operators_and_brackets"

# the conformance test, run when the page is built
let cpuTally = conformance(bkCpu, true)
let tapeTally = conformance(bkTape, true)
doAssert cpuTally.errors == 0 and tapeTally.errors == 0

# the cases this step added, counted from the files
var casesOf: Table[string, int]
var numberCases = 0
for item in referenceValues():
  let file = parseReference(item[1])
  casesOf[item[0]] = file.cases.len
  for c in file.cases:
    if c.label.startsWith("number/") and item[0] notin ["less_equal", "greater", "greater_equal", "not_equal"]:
      inc numberCases
let comparisonCases = casesOf["less_equal"] + casesOf["greater"] + casesOf["greater_equal"] + casesOf["not_equal"]
let readCases = casesOf["getitem"]
let writeCases = casesOf["setitem"] + casesOf["setitem_overlap"]
let inPlaceCases = casesOf["iadd"] + casesOf["isub"] + casesOf["imul"] + casesOf["itruediv"] +
                   casesOf["ifloordiv"] + casesOf["imod"]
let before = 4897                       # the post The first thirty functions
var later = 0                           # the cases of later steps: the random numbers
for name, n in casesOf:
  if name.startsWith("random"): later += n
let added = cpuTally.casesCompared - before - later
doAssert added - numberCases - comparisonCases - readCases - writeCases - inPlaceCases == 10

var chainCount = 0
var bracketChains = 0
for line in viewChains.splitLines:
  if line.count('|') == 5:
    inc chainCount
    if "pick" in line.split('|')[0] or "new0" in line.split('|')[0]: inc bracketChains
doAssert chainCount == 1720

let regression = readFile(here / "regression.txt").splitLines
var regressionOut = ""
for line in regression:
  if line.len > 0 and not line.startsWith("#"): regressionOut.add line & "\n"

nbText: &"""
[The first thirty functions](../the-first-thirty-functions/) ended with a logistic regression
that learned and read badly: `divide(one, add(one, exp(negative(add(matmul(x, w), b)))))`.
This step makes it read as its formula, `1 / (1 + exp(-(x ∙ w + b)))`, and gives arrays
the brackets Pietro chose this morning
([decisions 0026 and 0027](../../decisions/)): Nim's own, in syntax and in meaning.

## The findings, first

- **A formula reads as on paper**, on Nim 2, on Nimony and on JavaScript: `+ - * /`, `//`
  and `%`, the six comparisons, `not and or xor`, `∙`, each with a number on either side
  where it makes sense; `+=` and its like; `a[1, 0 .. 2]`, `a[^1]`, `a[_, 0]`, read and
  written.
- **The backends did not learn the operators or the brackets.** An operator is a function
  under another name; the brackets are `slice`, `squeeze` and `expandDims`. One request was
  added, `write` (one array's numbers over another's), and it is the whole of `a[...] = x`
  and of `a += b`.
- **The matrix product is `∙`**: `x ∙ w + b`. Python's `@` is the weakest operator in Nim,
  so `x @ w + b` would mean `x @ (w + b)` and compute something else without a word. The
  first version refused that line when compiled; then Pietro chose the dot, a Unicode
  operator as strong as `*`, with `matmul` as the ASCII way. The whole story is
  [below](#the-matrix-product-from-at-to-a-dot).
- **For a Python user, three things to watch**: a range includes its end (`a[0 .. 2]` is
  three items), the last item is `^1` and not `-1`, and the matrix product is `∙`, not `@`. The first is
  the only one that can go wrong silently.
- **{added} new cases of the referee, all NumPy's values**: {cpuTally.casesCompared} cases
  on the CPU backend, {cpuTally.values} values, no error, on the three targets. And NumPy's
  strides on {chainCount} chains of views, {bracketChains} of them through the brackets.
- **Nimony's `macro` is not safe in a library yet**: two modules compiled at once read each
  other's answers. The brackets are a plugin there. It is the most useful
  thing this step found for whoever builds on Nimony.
- **Three choices about the interface** are in [decision 0029](../../decisions/): the
  matrix product, `//` and `%` as Python spells them, and one element that is a view. Pietro
  decided them. They are at the [end](#for-pietro-decision-0029).

## The regression, as its formula

The same twelve flowers and the same gradient descent as last time.
"""

nbCode:
  # petal length and width in cm; the last six are the bigger kind
  let flowers = asarray(@[@[1.4, 0.2], @[1.3, 0.2], @[1.5, 0.4], @[1.7, 0.3], @[1.4, 0.3], @[1.6, 0.2],
                          @[4.7, 1.4], @[4.5, 1.5], @[4.9, 1.5], @[4.0, 1.3], @[4.6, 1.5], @[3.3, 1.0]])
  let kind = asarray(@[0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0])

  proc predict(x, w, b: Array): Array =
    ## the chance that each row is of the bigger kind
    1 / (1 + exp(-(x ∙ w + b)))

  let w = zeros(2)
  let b = zeros(@[])
  for step in 1 .. 200:
    let error = predict(flowers, w, b) - kind          # one number per flower
    let slope = flowers.T ∙ error / 12
    w -= 0.5 * slope                                   # in place
    b -= 0.5 * mean(error)

  let chance = predict(flowers, w, b)
  echo "chances, in percent: ", round(100 * chance)
  echo "right: ", sum(astype((chance > 0.5) == (kind > 0.5), dtInt64)), " of ", size(kind)
  echo "a batch, in percent: ", round(100 * predict(flowers[4 .. 7], w, b))
  echo "the widths: ", flowers[_, 1]

nbText: &"""
Line by line against the old one:

| Before | Now |
|---|---|
| `divide(one, add(one, exp(negative(add(matmul(x, w), b)))))` | `1 / (1 + exp(-(x ∙ w + b)))` |
| `subtract(predict(flowers, w, b), kind)` | `predict(flowers, w, b) - kind` |
| `w = subtract(w, multiply(rate, slope))` | `w -= 0.5 * slope` |
| `less(full(@[], 0.5), chance)` | `chance > 0.5` |
| `take(flowers, @[4, 5, 6, 7], axis = 0)` | `flowers[4 .. 7]` |

The step is done when this runs on the three targets. The file `regression.nim` (in the fold
at the end) is the same program with `$` where Nimony's `echo` wants it; run with `nim r`,
`nim js` and Nimony, and compared with `diff`, it prints the same lines:

```text
{regressionOut.strip}
```

## An operator is a function under another name

`a + b` is `add(a, b)`. Everything `add` does, `+` does: the dtypes promote, the shapes
broadcast, nothing changes its arguments. So `operators.nim` holds no arithmetic. Here is
`+`, whole; every operator of two sides has these five forms.

```nim
proc `+`*(x1, x2: Array): Array {{.canFail.}} =
  result = add(x1, x2)

proc `+`*(x1: Array; x2: float): Array {{.canFail.}} =
  result = add(x1, beside(x1, x2))

proc `+`*(x1: Array; x2: int): Array {{.canFail.}} =
  result = add(x1, beside(x1, x2))

proc `+`*(x1: float; x2: Array): Array {{.canFail.}} =
  result = add(beside(x2, x1), x2)

proc `+`*(x1: int; x2: Array): Array {{.canFail.}} =
  result = add(beside(x2, x1), x2)
```

What is new is the number. The Array API standard lets a plain number stand beside an array,
and NumPy 2 has a rule for which dtype it takes: the array's. An `int8` array plus 1 stays
`int8`, where NumPy 1 made it `int64`. `beside` is that rule: it makes of the number an array
with no axes, of the right dtype, and the function does the rest by broadcasting.

```nim
proc beside(x: Array; v: float): Array {{.canFail.}} =
  if kind(dtype(x)) == dkFloat: result = filled(dtype(x), @[], scalar(v, dtype(x)), backend(x))
  else: result = filled(dtFloat64, @[], scalar(v), backend(x))

proc beside(x: Array; v: int; comparing: bool = false): Array {{.canFail.}} =
  let d = dtype(x)
  if d == dtBool or (comparing and not holds(d, v)): result = filled(dtInt64, @[], scalar(v), backend(x))
  else: result = filled(d, @[], fit(scalar(v), d), backend(x))
```

`fit` is the scalar's own check: 300 beside an `int8` array fails, as in NumPy 2, instead of
wrapping to 44. A comparison is the exception, because NumPy made one: `a < 300` is true for
every `uint8`, so there the number compares as an `int64`. What comes out, computed here:
"""

block:
  var table = "| The array holds | `a + 1` is | `a + 0.5` is | `a < 1` is |\n|---|---|---|---|\n"
  for d in [dtBool, dtInt8, dtUint8, dtInt64, dtFloat32, dtFloat64]:
    let a = astype(asarray(@[1, 0]), d)
    table.add &"| `{name(d)}` | `{name(dtype(a + 1))}` | `{name(dtype(a + 0.5))}` | `{name(dtype(a < 1))}` |\n"
  nbText: table

nbNote("""
`//` and `%` are Python's floor division and remainder, with Python's spelling: `-7 // 2`
is -4 and `-7 % 3` is 2. Nim's own words, `div` and `mod`, round towards zero (-3 and -1) and
are not defined on arrays, so that a word never means two things. `!=`, `>` and `>=` are not
written at all: Nim reads `a != b` as `not (a == b)`, `a > b` as `b < a` and `a >= b` as
`b <= a`, for every type, so they came with `==`, `<`, `<=` and `not`. A power (`**`) is not
here: there is no `pow` yet.
""", nkNim, "The spellings")

nbText: """
The step *How array formulas are written* then wrote real formulas against this branch and
found three things missing, added here: a function of two arrays that has no operator takes
a number as well (`maximum(z, 0)`, a neural network's ReLU), one number becomes an array
with `asarray(0.5)`, and a transpose is short, `x.T`, as the standard's attribute (for two
axes only; `x.mT` swaps the last two of any array).
"""

nbCode:
  let z = asarray(@[@[-1.5, 2.0], @[0.5, -3.0]])
  echo maximum(z, 0), " ", z.T, " ", z.T ∙ z

nbText: """
## The matrix product, from at to a dot

Python's `x @ w + b` multiplies the matrices first, then adds. Nim decides which operator
goes first by the operator's first character, and `@` is the weakest there is: weaker than
`+`, than `==`, than `and`. The same text, read two ways:
"""

nbMermaid("""flowchart TD
  subgraph Python["Python reads x @ w + b"]
    p1(["+"]) --> p2(["@"])
    p1 --> pb[b]
    p2 --> px[x]
    p2 --> pw[w]
  end
  subgraph Nim["Nim reads x @ w + b"]
    n1(["@"]) --> nx[x]
    n1 --> n2(["+"])
    n2 --> nw[w]
    n2 --> nb[b]
  end""", "The operator at the top is applied last. Python multiplies the matrices, then adds b. Nim would add w and b first, then multiply.")

nbText: """
With broadcasting, `x @ (w + b)` usually has a shape that works. The regression would run,
and learn something else.

**The first version kept `@` and made that line an error.** A library cannot change the
strength of an operator, but it can look at how it was written: `@` handed its two sides,
as text not yet computed, to a macro (a plugin on Nimony) that refused a side that was
itself an operator without parentheses. `(x @ w) + b` compiled, `x @ w + b` did not, with a
message that showed the parentheses. It worked on the three targets, and it is what the
first preview of this post showed.

**Then Pietro asked what other libraries do**, which had not been looked at, and the step
*How array formulas are written* went and read them. Two traditions: `*` is the matrix
product and the elementwise one is marked (MATLAB, Julia, and in Nim Arraymancer's `*.` and
neo's `|*|`), or `*` is elementwise and the product is spelled apart (NumPy and the standard
with `@`, R with `%*%`, Rust's ndarray with `.dot`). It also counted: about a quarter of the
`@` in scikit-learn stand beside another operator without parentheses, and each of those
lines would have needed them here.

Pietro's first thought was `*` for the product. Python tried that:
[PEP 465](https://peps.python.org/pep-0465/) tells how NumPy had two types, one where `*`
was elementwise and one where it was the matrix product, and how code that mixed them
"may crash or return incorrect results"; `@` was added so that `*` could mean one thing.
Here the cost would be the same in small: a line copied from NumPy, `a * b`, would compile
and mean something else. He kept `*` elementwise, and was convinced by neither `@` ("the @
has special meaning in Nim for sequences": `@[1, 2]` makes a seq) nor an ASCII spelling as
strong as `*`, such as `*@`. He asked about Nim's Unicode operators.

Nim has twenty of them as strong as `*`. `⊗` is, in mathematics, another operation (it sums
over nothing: two vectors of 3 and 4 give a 3 by 4 table), and is best kept for it. `∙` is
the dot of a formula on paper. **Pietro chose `∙`, with `matmul` as the ASCII way**: "picked
dot symbol since now with AI the cost of Unicode operator is zero and it helps
readability". So the product is now the simplest operator of the module, and the macro and
its plugin are gone:

```nim
proc `∙`*(x1, x2: Array): Array {.canFail.} =
  result = matmul(x1, x2)
```
"""

nbCode:
  let x = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
  let v = asarray(@[1.0, 1.0])
  echo x ∙ v, " ", x ∙ v + 0.5, " ", 0.5 + x ∙ v, " ", x ∙ (v + 0.5)
  echo x ∙ x ∙ v, " ", x.T ∙ x ∙ v, " ", x.matmul(v)

nbNote("""
- **`@` between two arrays does not compile**, so a line pasted from NumPy cannot run with
  another meaning: it has to be retyped with `∙` or `matmul`.
- **The character is the bullet operator, U+2219.** No keyboard has it: an editor's
  shortcut, a paste, or an AI types it. Three characters look like it and are not operators
  in Nim: the middle dot `·`, the dot operator `⋅` (Julia's) and the bullet `•`. With one of
  them the program does not compile, and the compiler's message is unhelpful (it says it
  cannot call `x`).
- **`x.matmul(w)` is always there**, and needs no rule about what goes first.
""", nkWarning, "Coming from Python: the matrix product")

nbText: """
## Comparisons, and one new operation

`equal` and `less` were there. `greater` is `less` with its sides swapped, and `notEqual` is
`logicalNot` of `equal`. `lessEqual` could not be written from them: `a <= b` is not
`not (b < a)` when one of them is NaN, which is neither less, nor equal, nor greater. So it
is the one operation this step adds to the backends' list, `bLessEqual`: a name in `ops.nim`,
and one more branch where the CPU backend compares.

```nim
proc lessEqual*(x1, x2: Array): Array {.canFail.} =
  result = apply(bLessEqual, x1, x2)
proc greater*(x1, x2: Array): Array {.canFail.} =
  result = apply(bLess, x2, x1)
proc greaterEqual*(x1, x2: Array): Array {.canFail.} =
  result = apply(bLessEqual, x2, x1)
proc notEqual*(x1, x2: Array): Array {.canFail.} =
  result = apply(uLogicalNot, apply(bEqual, x1, x2))
```

```nim
proc floatComparison(op: BinaryOp; w: var Walk; x, y, o: Buffer) =
  floatTrio(x, y, x):
    if op == bEqual:
      pairs(w): o.b[k] = xget(i) == yget(j)
    elif op == bLess:
      pairs(w): o.b[k] = xget(i) < yget(j)
    else:
      pairs(w): o.b[k] = xget(i) <= yget(j)
```

`a == b` is an array of bools, one per pair, as in NumPy. So `if a == b:` does not compile
(an array is not a bool), which is better than NumPy's error when the program runs. The way
to ask for one answer is `toBool(all(a == b))`; `toFloat`, `toInt` and `toBool` read an
array of one element as a Nim number. Bools can now be compared too (the regression's
`(chance > 0.5) == (kind > 0.5)` asked for it).

## In place: one request, `write`

Decision 0014 says a function never changes its arguments unless its name says so. `+=`
says so. In NumPy `a += b` writes into `a`'s own numbers: every array that shares them sees
the sum, and `a` keeps its dtype and its shape. That is three rules and one action:
"""

nbMermaid("""flowchart LR
  A["a += b"] --> B["compute a + b<br>a new array"]
  B --> C{"same shape as a?<br>may be written as a's dtype?"}
  C -- no --> F["fail"]
  C -- yes --> D["write it over a's numbers"]""", "What an in-place operator does. Only the last box changes anything, and it is the new request to the backend.")

nbText: """
```nim
proc sameKind(got, wanted: DType): bool =
  case kind(got)
  of dkBool: result = true
  of dkSigned: result = kind(wanted) == dkSigned or kind(wanted) == dkFloat
  of dkUnsigned: result = kind(wanted) == dkSigned or kind(wanted) == dkUnsigned or kind(wanted) == dkFloat
  of dkFloat: result = kind(wanted) == dkFloat
  of dkComplex: result = false

proc inPlace*(op: BinaryOp; x1, x2: Array) {.canFail.} =
  let answer = apply(op, x1, x2)
  if not sameShape(shape(answer), shape(x1)):
    fail(name(op) & " in place: the answer has the shape " & shapeText(shape(answer)) &
         ", which is not the shape " & shapeText(shape(x1)) & " of the array it is written into")
  if not sameKind(dtype(answer), dtype(x1)):
    fail(name(op) & " in place would write " & name(dtype(answer)) & " into an array of " &
         name(dtype(x1)) & ": convert the array first, with astype")
  write(x1, astype(answer, dtype(x1), copy = false))
```

```nim
proc `+=`*(x1, x2: Array) {.canFail.} =
  inPlace(bAdd, x1, x2)

proc `+=`*(x1: Array; x2: float) {.canFail.} =
  inPlace(bAdd, x1, beside(x1, x2))

proc `+=`*(x1: Array; x2: int) {.canFail.} =
  inPlace(bAdd, x1, beside(x1, x2))
```

`sameKind` is NumPy's rule for what may be written back, asked of NumPy for every pair of
dtypes (`beside.py`, in the fold): an `int8` array can take an `int64` answer, which wraps;
it cannot take a float, so `a += 0.5` on integers fails here as it does there.

The action is `write`, the one request this step adds to a backend. On the CPU backend it is
the loop of a copy, aimed at an array that exists:

```nim
proc write*(a: var CpuArray; b: CpuArray) {.canFail.} =
  if not writeable(a):
    if a.readOnly: fail("this array is a broadcast view, which is read-only: write to a copy of it")
    else: fail("this array is read-only: write to a copy of it")
  if dtype(a) != dtype(b):
    fail("writing " & name(dtype(b)) & " into an array of " & name(dtype(a)) & " without a conversion")
  var source = b
  if sharesMemory(a, b): source = copy(b)
  var ok = false
  let strides = broadcastStrides(source.shape, source.strides, a.shape, ok)
  if not ok:
    fail("a shape " & shapeText(source.shape) & " cannot be written into a shape " & shapeText(a.shape))
  let o = a.buf
  let x = source.buf
  var w = emptyWalk()
  walk2(w, a.shape, a.strides, a.offset, strides, source.offset)
  case o.dtype
  of dtBool:
    pairs(w): o.b[i] = x.b[j]
  of dtInt8:
    pairs(w): o.i8[i] = x.i8[j]
  # ... the same line for each dtype
  of dtComplex64, dtComplex128: discard
```

Two details. The source is read with the strides that stretch it to the target's shape, so
one number fills a block and a row fills a table. And when the two share numbers the source
is copied first: `a[1 .. 7] = a[0 .. 6]` must shift by one, not smear the first item along.
NumPy does the same, and the referee has both directions.

An in-place operator makes the sum in a new array, then copies it: twice the work of a loop
that adds where the numbers are. It is correct first; the loop is for the step *Faster loops*.
"""

nbCode:
  let total = asarray(@[1, 2, 3])
  let alias = total                 # shares the numbers (decision 0014)
  total += 10
  total[0 .. 1] *= 2                # through a view
  echo alias, " ", refuses(total += 0.5), " ", refuses(total /= 2)

nbText: """
The tape, the backend that records, is not written to: `+=` and `a[...] = x` fail on it, and
everything that only reads works.

## The brackets

Pietro's decision: "Brackets should be done as in nim both syntax and semantics 1 .. 2
preferred over 1 ..< 3 (same meaning) but both supported. ^1 instead of -1". And a whole
axis is `_`, as in Arraymancer. Side by side with Python, on `a = reshape(arange(12), [3, 4])`;
the last column is computed on this page:
"""

block:
  let a = reshape(arange(12), @[3, 4])
  var rows: seq[(string, string, string)]
  rows.add ("a[1]", "a[1]", $a[1])
  rows.add ("a[1, 2]", "a[1, 2]", $a[1, 2])
  rows.add ("a[0:2]", "a[0 .. 1]", $a[0 .. 1])
  rows.add ("a[0:2]", "a[0 ..< 2]", $a[0 ..< 2])
  rows.add ("a[-1]", "a[^1]", $a[^1])
  rows.add ("a[1:]", "a[1 .. ^1]", $a[1 .. ^1])
  rows.add ("a[:, 0]", "a[_, 0]", $a[_, 0])
  rows.add ("a[:, 0]", "a[0 .. ^1, 0]", $a[0 .. ^1, 0])
  rows.add ("a[0, ::2]", "a[0, _ \\| 2]", $a[0, _ | 2])
  rows.add ("a[0, 1:4:2]", "a[0, 1 .. 3 \\| 2]", $a[0, 1 .. 3 | 2])
  rows.add ("a[0, ::-1]", "a[0, _ \\| -1]", $a[0, _ | -1])
  rows.add ("a[0, 3:0:-1]", "a[0, 3 .. 1 \\| -1]", $a[0, 3 .. 1 | -1])
  rows.add ("a[:, None].shape", "shape(a[_, newaxis])", ($shape(a[_, newaxis])).replace("@", ""))
  var table = "| Python | nimarray | gives |\n|---|---|---|\n"
  for r in rows: table.add &"| `{r[0]}` | `{r[1]}` | `{r[2]}` |\n"
  nbText: table

nbNote("""
- **A range includes its end.** `a[0 .. 2]` is three items; Python's `a[0:2]` is two. The
  two-item spelling is `a[0 .. 1]`, or `a[0 ..< 2]`. Nothing fails if you get it wrong: you
  get one item more.
- **The last item is `^1`.** `a[-1]` fails, with a message that says `^1`.
- **Nothing is clipped.** Python's `a[0:100]` quietly stops at the end; `a[0 .. 100]` fails,
  as it does on a Nim `seq`. An empty range is written `a[2 .. 1]` or `a[0 ..< 0]`.
- **Backwards, both ends are still included**: `a[3 .. 1 | -1]` is items 3, 2 and 1.
  Python's `a[3:0:-1]` names the item after the last one.
- **`a[1, 2]` is an array with no axes that shares the numbers**, not a number of its own as
  in NumPy: `toFloat(a[1, 2])` is the number (decision 0029, below).
""", nkWarning, "Coming from Python: where to watch out")

nbText: """
### How they are built

Each index between the brackets becomes a value, an `Index`: what kind it is, and its two
ends, each counted from the start or from the end.

```nim
  Index* = object
    kind*: IndexKind
    first*, last*, step*: int
    firstFromEnd*, lastFromEnd*: bool
```

`index` takes the list and walks the axes. It is the whole meaning of the brackets, and all
it asks a backend is `slice` (Python's `start:stop:step`, which every backend had),
`squeeze` and `expandDims` (both a `reshape`):

```nim
proc index*(a: Array; indices: openArray[Index]): Array {.canFail.} =
  result = a
  var axis = 0
  for i in indices:
    if i.kind == ikNewAxis:
      result = expandDims(result, axis)
      axis = axis + 1
      continue
    if axis >= ndim(result):
      fail("too many indices between the brackets for an array of " & $ndim(a) & " axes")
    let n = shape(result)[axis]
    case i.kind
    of ikOne:
      if i.first < 0:
        fail("index " & $i.first & ": a negative number is not an index between the brackets. " &
             "The last item is ^1")
      let at = if i.firstFromEnd: n - i.first else: i.first
      if at < 0 or at >= n:
        fail("index " & (if i.firstFromEnd: "^" else: "") & $i.first &
             " is out of bounds for an axis of length " & $n)
      result = squeeze(slice(result, axis, at, at + 1, 1), axis)
    of ikWhole:
      if i.step != 1: result = slice(result, axis, unset, unset, i.step)
      axis = axis + 1
    of ikRange:
      # `0 ..< 0` is `0 .. -1`: an empty range, as on a seq. Any other negative number fails
      if i.first < 0 or i.last < -1 or (i.lastFromEnd and i.last < 0):
        fail("a negative number is not an index between the brackets. The last item is ^1")
      let first = if i.firstFromEnd: n - i.first else: i.first
      let last = if i.lastFromEnd: n - i.last else: i.last
      let text = (if i.firstFromEnd: "^" else: "") & $i.first & " .. " &
                 (if i.lastFromEnd: "^" else: "") & $i.last
      if i.step > 0:
        # first, first + step, ... up to last; `2 .. 1` is empty, as on a seq
        if first < 0 or first > n or last < -1 or last >= n:
          fail("the range " & text & " is out of bounds for an axis of length " & $n)
        if last < first: result = slice(result, axis, 0, 0, 1)
        else: result = slice(result, axis, first, last + 1, i.step)
      else:
        # backwards: first, first - |step|, ... down to last
        if last < 0 or last > n or first < -1 or first >= n:
          fail("the range " & text & " | " & $i.step & " is out of bounds for an axis of length " & $n)
        if first < last: result = slice(result, axis, 0, 0, 1)
        elif last == 0: result = slice(result, axis, first, unset, i.step)
        else: result = slice(result, axis, first, last - 1, i.step)
      axis = axis + 1
    of ikNewAxis: discard
```

The slice it asks for is always inside the axis and counted from the start, so Python's
rules for negative numbers and for clipping never come into play: Nim's meaning is checked
here, and the backend only walks.

What turns `1 .. ^1 | 2` or `_` into an `Index` is `ix`. It has to look at the text before
the compiler does, because a lone `_` is not a name a program can use, and because Nim reads
`0 .. 5 | 2` as `0 .. (5 | 2)`. On Nim 2 it is a macro; this is Arraymancer's idea, in
thirty lines:

```nim
macro ix*(i: untyped): untyped =
  proc range(n: NimNode): NimNode =
    # `a .. b` as it is; `a ..< b` as `a .. before(b)`
    if n[0].eqIdent("..<"):
      result = newTree(nnkInfix, ident"..", n[1], newCall(ident"before", n[2]))
    else: result = n
  proc isRange(n: NimNode): bool =
    result = n.kind == nnkInfix and (n[0].eqIdent("..") or n[0].eqIdent("..<"))
  proc convert(n: NimNode): NimNode =
    if n.kind == nnkIdent and n.eqIdent("_"):
      result = ident"wholeAxis"
    elif n.kind == nnkInfix and n[0].eqIdent("|"):
      # `_ | 2`, or a range in parentheses and a step
      result = newCall(ident"stepped", convert(n[1]), n[2])
    elif isRange(n) and n[2].kind == nnkInfix and n[2][0].eqIdent("|"):
      # `0 .. 5 | 2` is read by Nim as `0 .. (5 | 2)`: the bar binds first
      result = newCall(ident"stepped",
        newCall(ident"toIndex", range(newTree(nnkInfix, n[0], n[1], n[2][1]))), n[2][2])
    elif isRange(n):
      result = newCall(ident"toIndex", range(n))
    elif n.kind == nnkPar and n.len == 1:
      result = convert(n[0])
    else:
      result = newCall(ident"toIndex", n)
  result = convert(i)
```

The brackets themselves are templates that call it on each index. Nimony at the pin does
not take an open number of untyped arguments, so there is one form per number of indices,
up to six (`index` takes any number):

```nim
template `[]`*(a: Array; i: untyped): Array =
  index(a, [ix(i)])

template `[]`*(a: Array; i, j: untyped): Array = index(a, [ix(i), ix(j)])
template `[]`*(a: Array; i, j, k: untyped): Array = index(a, [ix(i), ix(j), ix(k)])
```

Writing is the same view, and `write`:

```nim
proc assign*(a: Array; indices: openArray[Index]; value: Array) {.canFail.} =
  let part = index(a, indices)
  write(part, astype(value, dtype(part), copy = false))

proc assign*(a: Array; indices: openArray[Index]; value: float) {.canFail.} =
  let part = index(a, indices)
  write(part, filled(dtype(part), @[], fit(scalar(value), dtype(part)), backend(part)))
```

```nim
template `[]=`*(a: Array; i, value: untyped) =
  assign(a, [ix(i)], value)

template `[]=`*(a: Array; i, j, value: untyped) = assign(a, [ix(i), ix(j)], value)
```

A float into an array of integers fails (`fit`), where NumPy cuts the fraction off and says
nothing.

## Views, checked against NumPy

The referee's cases say which values the brackets give. That nothing is copied is checked
another way: `reference/chains.nim` has NumPy's shape, strides, offset and sharing for
chains of up to three views, and the tests compare all of them. This step added two
operations to the chains, one item (`a[1]`, `a[_, 1]`) and a new axis, which took them from
1096 to {chainCount}. Two things came out, both about what NumPy does and nimarray does not:

- **NumPy's `a[1]` on a list is not a view.** When every axis has a whole number NumPy
  hands back a number of its own, a copy. nimarray's is an array with no axes that shares,
  like every other part. The chains ask NumPy for `a[1, ...]`, its spelling of the view.
  This is a difference on purpose, and it is the third point of decision 0029.
- **An axis of one item has a stride nobody reads.** NumPy keeps the one the axis had; the
  library makes `a[1]` and `a[newaxis]` with a reshape, which writes another. No item is
  read elsewhere, so after these two operations the test does not compare the stride of an
  axis of one item. The offset, the sharing and every item are compared.
""".replace("{chainCount}", $chainCount)

nbNote("""
The brackets, and `@` while it lasted, were first written as macros on both compilers, and the tests passed on
Nimony. Then, with more tests, one run in two failed there with errors that made no sense:
`the range 0 .. 6 is out of bounds for an axis of length 2`, in a file where no `0 .. 6` is
written. Another file, compiled at the same moment, has `y[0 .. 6]`.

Nimony compiles a `macro` into a small program and talks to it through files: it writes the
macro's arguments to `nimcache/macro_ix.in.nif` and reads the answer from
`macro_ix.out.nif`. One pair of files per macro, whichever module calls it; and modules are
compiled several at once. Two modules that call `ix` read each other's answers: a wrong
expansion, without a word, or an `open failed`. The lines of Nimony's source are in
`nimony_macro.txt`, in the fold.

Nimony's own mechanism, the plugin, names its files by a checksum of their content and has
no such trouble. So on Nimony `ix`, which reads an index between the brackets, is a plugin:
a program that reads the syntax tree and writes another. The library declares it in the one
module where a compiler switch is allowed:

```nim
when defined(nimony):
  template ix*(i: untyped): untyped {.plugin: "plugins/index".}
```

and this is the end of the plugin, to compare with the macro above (the whole of it is in
the fold):

```nim
  elif isRange(n):
    t.withTree CallX, info:
      t.addIdent "toIndex"
      addRange(t, child(n, 0), child(n, 1), child(n, 2), info)
  elif n.exprKind == ParX and count(n) == 1:
    convert(t, child(n, 0))
  else:
    t.withTree CallX, info:
      t.addIdent "toIndex"
      var whole = n
      t.takeTree whole

proc transform(input: NifCursor): NifBuilder =
  result = createTree()
  convert(result, callArgs(input))

saveTree transform(loadPluginInput())
```

`@` had a macro and a plugin of the same kind. The dot needs neither: an operator that is
as strong as it should be is a plain procedure.

Also found, each a row of the page [Nim 2 and Nimony](../../two-compilers/): a macro's body
is compiled alone on Nimony and does not see its module's procedures; `0 ..< ^1` leaves the
last item out on Nim 2 and is out of bounds on Nimony, so the brackets rewrite `..<`
themselves (`before`); `export module.name` is refused for a template. None of this is
reported upstream from here: everything outside the repository is read only.
""", nkNim, "What Nimony taught: a macro that two modules share")

nbText: &"""
## The referee

The rule is cases before code. It was half kept: the brackets and the operators were tried
on the three targets first (the question was whether Nimony would take them at all), then
the cases were written, then the library was run against them.

| What | Cases | How NumPy is asked |
|---|---|---|
| A number beside an array, in the functions there were | {numberCases} | `np.add(a, 3)`, `np.less(0.5, a)`, every real dtype |
| `less_equal`, `greater`, `greater_equal`, `not_equal` | {comparisonCases} | every pair of edges, NaN and both zeros included; a number on either side |
| The brackets, read | {readCases} | the index as nimarray writes it, turned into NumPy's |
| The brackets, written | {writeCases} | the array after `x[index] = value` |
| In place | {inPlaceCases} | the array after `np.add(x, y, out=x, casting="same_kind")`, also through views |
| Bools compared, under `equal` and `less` | {added - numberCases - comparisonCases - readCases - writeCases - inPlaceCases} | `np.equal(a, b)` on arrays of bools |

An index is written in the case as nimarray writes it, `0..^1|2,_`, and `tools/reference.py`
turns it into NumPy's with every number counted from the start and inside the axis. To
see that the cases can fail, an end was moved by one in `index`: 142 errors. It was moved
back.

On each of the three targets the conformance test prints the same line:
{cpuTally.casesCompared} of {cpuTally.cases} cases on the CPU backend, {cpuTally.values}
values, {cpuTally.errors} errors. The tape compares {tapeTally.casesCompared}: the
{tapeTally.lacking} it does not are the cases that write.

## For Pietro: decision 0029
"""

nbNote("""
Three choices about the public interface were made to build this, and were Pietro's to
make. He made them: the record, [decision 0029](../../decisions/), is accepted.

1. **The matrix product.** Built first: `@`, refused beside another operator without
   parentheses. **Pietro's answer**, 24 December 2026: `∙`, with `matmul` as the ASCII way;
   `*` stays elementwise; `@` is not defined on arrays. "picked dot symbol since now with AI
   the cost of Unicode operator is zero and it helps readability". Carried out in this pull
   request: [the section above](#the-matrix-product-from-at-to-a-dot) and the record.
2. **`//` and `%` as Python spells them** (built). **Pietro's answer**, 24 December 2026:
   accepted as built. `div` and `mod` are not
   defined on arrays. The other way: `div` and `mod` with NumPy's meaning, which is not
   their meaning on Nim's own numbers (`-7 div 2` is -3, NumPy's is -4).
3. **One element through the brackets is a view** (built; **Pietro's answer**, 24 December
   2026: accepted as built): `a[1, 2]` shares the
   numbers, `toFloat(a[1, 2])` is the number. NumPy gives a copy there. With a view
   `a[1, 2] += 1` works; with a copy it would add to the copy and lose it, silently, because
   Nim cannot turn `a[i] += x` into a read and a write as Python does. The price: a swap
   written `let old = a[0]; a[0] = a[1]; a[1] = old` does not swap (`old` follows `a[0]`);
   it needs `copy(a[0])`.

What other libraries do on the other two was read after these were built, when Pietro
asked; the table is in the record. Every library keeps its own language's remainder under
its own language's spelling; and on one element the standard itself asks for an array with
no axes, NumPy's number being the exception.
""", nkQuestion, "For Pietro: the operators' spellings, and one element (decision 0029)")

nbText: &"""
## What is not here

- **A power.** No `pow`, so no operator. Nim's `^` is the natural spelling and is as strong
  as it should be.
- **Integers divided into floats.** `asarray(@[1, 2]) / 2` fails, as `divide` does; NumPy
  answers with `float64`. Divide by `2.0`.
- **The bitwise operators.** `and`, `or`, `xor` and `not` are for arrays of bools.
- **An array between the brackets.** `a[mask]` and `a[[0, 6, 11]]` are still `where` and
  `take`. So is the ellipsis.
- **Speed.** Nothing was measured. `a[1]` makes two views where one would do, an in-place
  operator makes a temporary array, and a number beside an array is a small array each time.
  They are on the roadmap, in *Faster loops, and what is left*.
- **More than six indices** between the brackets: `index(a, [...])` takes any number.

## What this changes for nimarray

- Two modules, `operators.nim` and `brackets.nim`, both exported by `import nimarray`; the
  page [Reference](../../api/) has every operator with an example, run in CI.
- One request more for a backend that is indexed: `write`. One operation more:
  `bLessEqual`. Nothing else in a backend changed.
- `compat/syntax.nim` and one plugin, for the brackets: the rule, in *For coding agents*, is that nothing a
  user calls is a `macro` on Nimony until the pin moves past this.
- The coverage map has a row for every operator the library has, under its Nim spelling.
- The referee has {cpuTally.casesCompared} cases for the library and the chains of views
  are {chainCount}.
- [Decision 0029](../../decisions/) is accepted: the dot, Python's `//` and `%`, one
  element as a view. *An open set of
  backends* can start: its list of requests is the one of the last post, plus `write`.

## Sources

- Decisions [0026](../../decisions/) and [0027](../../decisions/), and Pietro's messages of
  24 December 2026 quoted in them.
- The Array API standard 2025.12, [the array object](https://data-apis.org/array-api/2025.12/API_specification/array_object.html):
  operators, in-place operators, and a Python number beside an array.
- NumPy 2.5.5, asked directly: `tools/reference.py`, `tools/chains.py` and `beside.py` (in
  the fold). The rule for a number beside an array is
  [NEP 50](https://numpy.org/neps/nep-0050-scalar-promotion.html).
- The Nim manual, [operators and their strength](https://nim-lang.org/docs/manual.html#syntax-precedence).
- Arraymancer at commit 544515d, `src/arraymancer/tensor/accessors_macros_syntax.nim` and
  `private/p_accessors_macros_desugar.nim`, for `_` and the bar. Read in the last step; its
  operators (`*` is the matrix product there, `*.` the elementwise one) are in
  [its documentation](https://mratsim.github.io/Arraymancer/).
- Nimony at the pin: `src/nimony/macro_plugin.nim`, `src/nimony/semos.nim`, `doc/plugins.md`
  and `doc/plugin_recipes.md`, read in the checkout the setup builds.
"""

nbSave
