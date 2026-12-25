## devlog: 25 Dec 2026 AX build.19 | Products, diagonals and norms | Seven functions of linear algebra that need no decomposition, and a diagonal that is the table itself: write into it and the table changes.
## kind: build
import std/[os, strutils, strformat]
import nimib
import ../blocks
import nimarray, nimarray/draw

nbInit
nb.usePost()
nb.builtWith("src/nimarray/linalg.nim", "The new module, whole, as it is today (the post quotes it as it was on 25 December 2026).")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: `build_products` and `linalg` are this step's part.")
nb.builtWith("tools/chains.py", "Asks NumPy for the strides of chains of views: `diag0` and `diag1` are this step's part.")
nb.builtWith("tests/test_linalg.nim", "The tests of this step beside the referee.")

# how many cases NumPy answered for each new function, counted in the files the referee reads
const newNames = ["diagonal", "trace", "outer", "cross", "matrix_power", "vector_norm", "matrix_norm"]
proc casesOf(name: string): int =
  for line in readFile(repoDir / "reference" / "values" / (name & "_values.nim")).splitLines:
    if line.startsWith("case "): inc result
var newCases = 0
var caseRows = ""
for name in newNames:
  newCases += casesOf(name)
  caseRows.add &"| `{name}` | {insertSep($casesOf(name), ',')} |\n"
var diagonalChains = 0
for line in readFile(repoDir / "reference" / "chains.nim").splitLines:
  if "diag" in line.split('|')[0]: inc diagonalChains

# how scikit-learn touches a diagonal (diagonals.py wrote the file)
var throughFlat, throughHelper, reads = 0
var flatLines = ""
for line in readFile(docsDir / "devlog" / "data" / "products_diagonals_and_norms" / "diagonals.txt").splitLines:
  let parts = line.split(" | ")
  if parts.len < 4: continue
  case parts[0]
  of "write through flat":
    inc throughFlat
    flatLines.add parts[1] & ":" & parts[2] & "  " & parts[3 .. ^1].join(" | ") & "\n"
  of "fill_diagonal": inc throughHelper
  else: inc reads

nbText: &"""
The linear algebra phase starts with what needs no decomposition: the functions that are only sums and
products. Seven are new today, and the three that were there (`matmul`, `tensordot`, `vecdot`) now
count for the extension too.

## The findings, first

- **A diagonal is not computed, it is read.** In memory the diagonal of a table is already there, at
  regular steps. `diagonal(A)` is a view of `A` with one stride, and copies nothing.
- **It can be written through.** `diagonal(A) += 0.1` changes `A`. NumPy's diagonal is read-only;
  Pietro chose today that ours is not ([decision 0095](../../decisions/#0095-a-diagonal-is-a-view-and-is-written-through)).
- **The backends learnt one request, `diagonal`.** Everything else is written with what they could already
  do: `trace` is a sum of that view, `outer` a multiplication that broadcasts, a norm a sum and a square root.
- **{insertSep($newCases, ',')} new cases from NumPy pass** on Nim, Nimony and JavaScript, on both backends. Sums,
  diagonals and the common norms have NumPy's bits; a norm that goes through a power is within 4 units in the last place.
- **Three norms of a table wait.** `matrixNorm` with `ord = 2`, `-2` or `"nuc"` needs the singular values, which
  come with the decompositions. Until then they fail and say why.

What can be typed now that could not this morning:
"""

nbCode:
  let A = asarray(@[@[4.0, 1.0, 0.0], @[1.0, 3.0, 1.0], @[0.0, 1.0, 2.0]])
  echo diagonal(A), " ", diagonal(A, offset = 1), " ", trace(A)
  echo vectorNorm(asarray(@[3.0, -4.0])), " ", matrixNorm(A, ord = 1)
  echo outer(asarray(@[1, 2, 3]), asarray(@[10, 1]))
  echo cross(asarray(@[1, 0, 0]), asarray(@[0, 1, 0]))
  echo matrixPower(asarray(@[@[1, 1], @[1, 0]]), 10)

nbText: """
## A diagonal is already in memory

An array here is a way to read a row of numbers in memory: where to start (the offset), and how far to
move for one step along each axis (the strides). A table of 3 rows and 4 columns has strides 4 and 1:
one row down is four numbers further, one column to the right is one.

"""

nbFigure "A table of twelve numbers, and the memory it reads: one row down is four numbers further.":
  let table = reshape(arange(12), @[3, 4])
  draw(table, memory = true)

nbText: """
One step along the diagonal is one row down *and* one column to the right. So it is 4 + 1 = 5
numbers further, every time. The diagonal is the same memory, read with one stride of 5:
"""

nbFigure "The diagonal above the main one, of a table of twelve numbers. Nothing was copied: it starts at the second number of the memory and takes every fifth.":
  let table = reshape(arange(12), @[3, 4])
  draw(diagonal(table, offset = 1), memory = true, notes = true)

nbText: """
That is the whole function, in the CPU backend. `diagonalShape` says how long the diagonal is and in which
row and column it starts; the rest is the sum of two strides:

```nim
proc diagonal*(a: CpuArray; offset: int): CpuArray {.canFail.} =
  var row = 0
  var column = 0
  let shape = diagonalShape(a.shape, offset, row, column)
  let n = a.shape.len
  let down = a.strides[n - 2]
  let across = a.strides[n - 1]
  var strides = newSeq[int](n - 1)
  var k = 0
  while k < n - 2:
    strides[k] = a.strides[k]
    k = k + 1
  strides[n - 2] = down + across
  result = CpuArray(buf: a.buf, dt: a.dt, shape: shape, strides: strides,
                    offset: (if shape[n - 2] > 0: a.offset + row * down + column * across else: a.offset),
                    readOnly: a.readOnly)
```

Nothing in it asks how the table lies in memory. A transposed table has strides 1 and 4, a reversed one has a
negative stride, and the sum is still the step along the diagonal:
"""

nbCode:
  let table = reshape(arange(12), @[3, 4])
  echo strides(table), " ", strides(diagonal(table)), " ", diagonal(table)
  echo strides(table.T), " ", strides(diagonal(table.T)), " ", diagonal(table.T)
  let backwards = table[_ | -1, _]
  echo strides(backwards), " ", strides(diagonal(backwards)), " ", diagonal(backwards)
  echo sharesMemory(diagonal(backwards), table)

nbText: """
With more than two axes the last two are the table, as the standard says, and there is a diagonal for each
table: the axes before keep their strides.

### Why a request, and not a function

The functions of the standard are written once, with a short list of requests that every backend answers
(slice, reshape, join, take and so on). The rule is to try with those first. A diagonal can be written with
them when the table lies in memory in reading order: read it as one row, and take every fifth number. The side quest
[Fortran 90, the array language in plain sight](../fortran-90-in-plain-sight/) did that. But a reshape
of a transposed table is a copy, and a copy cannot be written through. No request there was could add two
strides, so the backends have a new one.

A backend without memory answers it another way. The tape, which records what is asked and computes later,
records exactly that slice of the table read as one row: for it nothing is a view, and the numbers are right.
"""

nbCode:
  let recorded = reshape(arange(12, backend = bkTape), @[3, 4])
  echo diagonal(recorded, offset = 1), " ", trace(recorded)

nbText: &"""
## Written through

Every view here can be written: `A[1, _] = 0` empties a row, `A.T[0, 1] = 5` writes one number. A diagonal
is one more:
"""

nbCode:
  let K = asarray(@[@[4.0, 1.0], @[1.0, 3.0]])
  diagonal(K) += 0.5              # K + 0.5 * I, with no second table
  echo K
  diagonal(K)[_] = 0              # NumPy's np.fill_diagonal(K, 0)
  echo K

nbText: &"""
NumPy's `diagonal` refuses this. The reason is in [its documentation](https://numpy.org/doc/stable/reference/generated/numpy.diagonal.html):
until version 1.7 it gave a copy, and programs wrote into the copy without harm. When it became a view, in 1.9, it
was made read-only so that those programs would fail, and not change their tables quietly. The same page says
that a future release will let it be written.

Meanwhile the programs that want to write find other ways. scikit-learn {pin.scikitLearn} has {throughFlat} lines that write a
diagonal by reading the table as one row and stepping `n + 1`, and {throughHelper} that call `np.fill_diagonal` or a helper of
its own, `_add_to_diagonal`, which its ridge regression uses. It reads a diagonal in {reads} lines.
"""

nbFold "The " & $throughFlat & " lines of scikit-learn that write a diagonal as every (n + 1)th item":
  nbText "```text\n" & flatLines & "```"

nbNote("""
**Should writing to `diagonal(A)` change `A` itself?** The options were *Yes, write through* (recommended: every
other view here can be written, and nimarray has no older programs to protect) and *No, read-only as in NumPy*.

**Pietro's answer**, 25 December 2026: *Yes, write through*. It is
[decision 0095](../../decisions/#0095-a-diagonal-is-a-view-and-is-written-through), and it is carried out in this step:
the examples above run on this page.
""", nkQuestion, "For Pietro: a diagonal that can be written")

nbText: """
One care comes with it. The brackets with a mask or a list between them give a copy, and a write into a copy
would be lost without a word. The library refuses such a write, and for that it keeps a
list of the functions that give a view of their argument. `diagonal` is in that list now, so the first line
below works and the second fails:
"""

nbCode:
  let B = zeros(@[3, 3])
  diagonal(B[0 .. 1, 0 .. 1])[0] = 7.0                         # a view of a view: B changes
  echo B
  echo refuses((diagonal(B[asarray(@[0, 1])])[0] = 7.0))       # a view of a copy: refused

nbText: """
## The rest is made of what there was

| Function | What it does | Made of |
|---|---|---|
| `trace` | the sum of a diagonal | `sum` of the view |
| `outer` | every item of a row times every item of another | a column times a row, which broadcast |
| `cross` | the vector at right angles to two vectors of three numbers | six products and three differences of views |
| `matrixPower` | a square table times itself, n times | matrix products, few of them |
| `vectorNorm` | how long a vector is | a sum, then a root |
| `matrixNorm` | how large a table is | sums along one axis, then the largest |

```nim
proc outer*(x1, x2: Array): Array {.canFail.} =
  if ndim(x1) != 1 or ndim(x2) != 1:
    fail("outer of arrays with " & $ndim(x1) & " and " & $ndim(x2) & " axes: it takes two rows, one axis each")
  result = multiply(expandDims(x1, 1), x2)

proc trace*(x: Array; offset: int = 0): Array {.canFail.} =
  result = sum(diagonal(x, offset), axis = -1)
```

Because `trace` is `sum`, it has what `sum` has: small integers are added as `int64`, so they do not wrap
around, and floats are added in NumPy's order, in pairs, so the last bit is NumPy's.

### A power in few products

The tenth power of a table is not nine products. Square the table, square the square, and again: that gives
the powers 2, 4 and 8, and 10 is 8 and 2, so four products do. In general the bits of `n` say which
squares to multiply:

```nim
var power = x
var left = n
while left mod 2 == 0:
  power = matmul(power, power)
  left = left div 2
result = power
left = left div 2
while left > 0:
  power = matmul(power, power)
  if left mod 2 == 1: result = matmul(result, power)
  left = left div 2
```

NumPy takes the same products in the same order, so whole numbers come out with its bits, and they wrap
around as its do. A table that steps Fibonacci's numbers shows it:
"""

nbCode:
  let step = asarray(@[@[1, 1], @[1, 0]])
  echo matrixPower(step, 90)[0, 1], " ", matrixPower(step, 0)

nbText: """
A negative power is the power of the inverse, and the inverse needs a decomposition: it fails for now.

### How long is a vector?

`vectorNorm` answers with the length we learn at school, the root of the sum of the squares, unless `ord`
says otherwise:
"""

nbCode:
  let v = asarray(@[3.0, 0.0, -4.0])
  echo "2 (the default)  ", vectorNorm(v)
  echo "1: sum of sizes  ", vectorNorm(v, ord = 1)
  echo "inf: the largest ", vectorNorm(v, ord = inf)
  echo "0: how many      ", vectorNorm(v, ord = 0)
  echo "3: a power       ", vectorNorm(v, ord = 3)
  echo vectorNorm(asarray(@[@[3, 4], @[6, 8]]), axis = 1)        # one length for each row

nbText: """
Two things about it are NumPy's, on purpose.

**The order of the additions.** With several axes NumPy moves them to the front, in the order given, reads them
as one row, and adds along it. The order of a sum of floats is in its last bits, so nimarray does the same,
with a permutation and a reshape:

```nim
result = normAlong(reshape(permuteDims(inFloats(x), order), target), 0, ord)
```

**The squares overflow.** The length of a vector whose numbers are near the largest float is itself a float, but
the squares on the way are not. NumPy answers infinity, and so does nimarray, where a careful routine would scale
first. It is the price of the same bits everywhere, and the right answer is one line away:
"""

nbCode:
  let huge = asarray(@[3.0e200, 4.0e200])
  echo vectorNorm(huge), " ", 1.0e200 * vectorNorm(huge / 1.0e200)

nbText: &"""
`matrixNorm` measures a table. `"fro"`, the default, is all the squares, as if the table were one long vector.
With `ord = 1` it is the largest sum of a column, and with `inf` of a row; the negative ones take the smallest.
The order is a number or a word, as two forms of the function, so `ord = 1`, `ord = inf` and `ord = "fro"` all compile.

## What was checked, and what was not

| Function | Cases from NumPy |
|---|---|
{caseRows}
- The referee compares every case on the CPU backend and on the tape, on Nim 2, on Nimony and on JavaScript: dtype,
  shape and each value. The same suite passes with a backend from outside, with Arraymancer's tensors, and with the
  CPU backend linked as a static library.
- `reference/chains.nim` has NumPy's shape, strides, offset and sharing for {diagonalChains} chains of views that take a
  diagonal (of a reshape, a transpose, a reversed table and so on), and the CPU backend gives the same on each.
- `tests/test_linalg.nim` writes through diagonals, and checks identities on tables larger than the stored cases:
  the trace of `A ∙ B` is the trace of `B ∙ A`, the fifth power is five products, a cross product is at right
  angles to both.
- **Not timed yet.** The benchmark has cases for the seven, in nimarray and in NumPy, and they give the same
  answers. Their times come with its next run: half an hour on a quiet machine, which this step did not take.
- **Not there:** the three norms that need singular values, and negative powers. Both say so when asked.

## What this changes for nimarray

- The backends answer one more request, `diagonal`, in the group of the views. The C interface has it too
  (`nimarray_diagonal`), with no new number: a new function breaks nothing.
- The sums and products of the linalg extension have a module of their own, `linalg.nim`. The decompositions get
  another, and add the three missing norms to `matrixNorm` when the singular values are there.
- scikit-learn's own tests, run through nimarray, stopped at `diagonal` 27 times, at `trace` 13 and at `outer` 6
  (the post [nimarray for Python](../nimarray-for-python/)). Those names are there now.
- A program that comes from NumPy and wrote `np.fill_diagonal(A, 0)` writes `diagonal(A)[_] = 0`. The user guide
  and `llms.txt` say so.

## Sources

- The Array API standard, [the linalg extension](https://data-apis.org/array-api/latest/extensions/linear_algebra_functions.html):
  the names, the arguments, and that a diagonal may be a view or a copy.
- NumPy {pin.numpy}: [`numpy.diagonal`](https://numpy.org/doc/stable/reference/generated/numpy.diagonal.html), for the
  history of its read-only view, and the source of `numpy/linalg/_linalg.py` (`norm`, `vector_norm`, `matrix_power`) and
  of `cross` in `numpy/_core/numeric.py`, read for the order of their operations.
- scikit-learn {pin.scikitLearn}, its source: the lines that read or write a diagonal, found by `diagonals.py` in
  this post's data folder.
- [Fortran 90, the array language in plain sight](../fortran-90-in-plain-sight/), which found the diagonal as a
  stride, and [decision 0095](../../decisions/#0095-a-diagonal-is-a-view-and-is-written-through).
"""

nbSave
