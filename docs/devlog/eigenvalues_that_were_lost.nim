## devlog: 26 Dec 2026 06:20 build.24 | Eigenvalues that were lost | For some tables `eigvals` answered zeros and said nothing. It lost the small numbers beside the large ones. Now a table is balanced first, and the tests ask for the eigenvalues themselves.
## kind: build
import std/[strutils, strformat]
import nimib, tabelline, tabelline/nimib
import nimarray
import ../blocks
import ../../tools/decompositions
import data/eigenvalues_that_were_lost/asked
import data/roots_that_fly/roots
import data/the_eigenvalues_of_any_table/judged

nbInit
nb.usePost()
nb.builtWith("src/nimarray/schur.nim", "the solver, with the new step `balance`")
nb.builtWith("docs/devlog/data/roots_that_fly/roots.nim", "the table of a polynomial, and a toy that balances it")
nb.builtWith("tools/decompositions.nim", "the judge")
nb.builtWith("tools/decompositions.py", "the script that writes the hard tables, with the exact eigenvalues")

let here = docsDir / "devlog" / "data" / "eigenvalues_that_were_lost"
let before = readFile(here / "before.txt").strip.splitLines
let now = askAll()
doAssert before.len == 3 and now[1] == "1.00, 2.00, 3.00", now[1]
doAssert before[1] != now[1] and before[2] != now[2]

proc fives(line: string): string =
  ## The real parts, five on a line: a phone is narrow.
  let parts = line.split(", ")
  for k, p in parts:
    result.add p.splitWhitespace[0]
    if k < parts.len - 1: result.add (if k mod 5 == 4: "\n" else: ", ")

let all = judgedAll()
var worst = 0.0
for j in all:
  doAssert j.found.ok, j.label
  for d in [j.found.back, j.found.square, j.found.values]:
    if d == d: worst = max(worst, d)

nbText: &"""
The side quest [Roots that fly](../roots-that-fly/) asked `eigvals` for the eigenvalues of a table that everybody knows: the one whose eigenvalues are the whole numbers from 1 to 20. The answer was 105, 105 and eighteen zeros. There was no error. NumPy has them right.

- **`eig` and `eigvals` now balance a table first**, as LAPACK does. The twenty roots are back, and so are other eigenvalues we did not know we were losing.
- **Our tests had let it pass.** They put an answer back in the table and compared, and beside a number of 13 billion billions a lost 1 does not show. The hard tables of `eig` now carry their **exact eigenvalues**, computed with 120 digits, and each is asked for.
- **It costs little**: a fraction of a microsecond on a table of 3 by 3, and nothing that shows on a large one. Nothing changes in how the functions are called.

## Three tables

Three tables whose eigenvalues are known without a computer. This is what `eigvals` said before this step, and what it says now:

**The roots 1 to 20 of a polynomial**, as a table. Before:

```text
{fives(before[0])}
```

Now:

```text
{fives(now[0])}
```

Their imaginary parts, not shown, are under a ten thousandth. The ones from 11 to 18 are off by up to a tenth, and NumPy's are no exact match either: this table is hard for everyone, and [that post](../roots-that-fly/) shows why.

**A steep triangle**, with 1, 2 and 3 on its diagonal and numbers up to 10³⁰ under it. The eigenvalues of a triangle are the numbers on its diagonal. Before:

```text
{before[1]}
```

Now:

```text
{now[1]}
```

**A large turn beside a small one**: two quarter turns that have nothing to do with each other, one stretching 10¹⁰ times, the other shrinking as much. Before:

```text
{before[2]}
```

Now:

```text
{now[2]}
```

The small turn had disappeared.

## Why small numbers get lost

The solver mixes rows and columns again and again, and every sum is rounded to about 16 digits. When a number near 10¹⁹ and a 1 are added, the 1 falls off the end:
"""

nbCode:
  echo 1e19 + 1.0 == 1e19

nbText: """
For most tables that is fine: the answer is as good as if the table had been changed by one part in 10¹⁶ of its *largest* number, and nobody knows their data better than that. But in some tables the small numbers are the point. In the table of a polynomial the ones hold it together.

## Balancing

There is freedom to use. Multiply a column by a number and divide the row of the same place by it, and the eigenvalues stay the same. It only changes the unit in which one of the axes is measured, as writing a distance in millimetres in place of kilometres does.

So choose the units that make the numbers alike. Take each place in turn, and multiply its column and divide its row until the two are about as long; go around until nothing moves. If the numbers used are powers of two, no digit is lost, because multiplying by two changes only the exponent of a float. Here is the table of the polynomial with the roots 1, 10, 100 and 1000, before and after:
"""

let steep = fromRoots(@[1.0, 10.0, 100.0, 1000.0])
let even = balanced(steep)
proc written(a: Array): string =
  ## A table as a Markdown table, with the digits a reader needs.
  let v = values(a).f
  let n = a.shape[1]
  result = "|" & repeat(" |", n) & "\n|" & repeat("---:|", n) & "\n"
  for i in 0 ..< a.shape[0]:
    for j in 0 ..< n:
      let x = v[i * n + j]
      result.add "| " & (if x == float(int(x)): insertSep($int(x), ',') else: formatFloat(x, ffDecimal, 1)) & " "
    result.add "|\n"

nbText: "**Before**: the largest number is over a million, and the ones are lost beside it when the table is a little larger.\n\n" & written(steep)
nbText: "**After**, with the same eigenvalues: the ones have grown and the large numbers have shrunk. The zeros and the diagonal stay as they are.\n\n" & written(even)

nbText: """
(`fromRoots` multiplies a polynomial out, and `balanced` is the toy of *Roots that fly*; both files are at the end of the page.)

The idea is Osborne's (1960), and Parlett and Reinsch gave it this form in 1969. This is ours, in `src/nimarray/schur.nim`, on a table stored as one row of floats, two for each complex number:
"""

nbFold "`balance`, whole":
  nbText: codeOf("src/nimarray/schur.nim", "balance")

nbText: """
Three things in it are worth knowing.

**First, what can be read off is read off.** A row with nothing beside its diagonal gives its eigenvalue away: it is the number on the diagonal. The row and its column go to the corner, and the rest is a smaller table. A triangle comes apart completely this way, which is how the steep one is now exact.

**The diagonal counts in the lengths.** Older versions of LAPACK left it out, since balancing never changes it. James, Langou and Lowery showed in 2014 that this can spoil an answer. Their example is this table, already in good shape, with one tiny number in its corner:
"""

nbCode:
  let calm = asarray([[1.0, 1.0, 0.0, 0.0],
                      [0.0, 2.0, 1.0, 0.0],
                      [0.0, 0.0, 3.0, 1.0],
                      [1e-32, 0.0, 0.0, 4.0]])
  # the units that make its rows and columns equal, when the diagonal is not looked at
  let units = 2.0 ^ (arange(4) * -26.0)
  let pulled = calm * units / expandDims(units, 1)
  proc arrowOf4(e: tuple[eigenvalues, eigenvectors: Array]; units: Array): Array =
    # the eigenvector for 4, back in the first units, its last number made 6
    let v = real(e.eigenvectors[_, toInt(argmax(real(e.eigenvalues)))]) * units
    v / v[3] * 6.0
  echo "as it is:   ", round(arrowOf4(eig(calm), ones(4)) * 1000.0) / 1000.0
  echo "pulled:     ", round(arrowOf4(eig(pulled), units) * 1000.0) / 1000.0

nbText: """
The eigenvector for 4 is (1, 3, 6, 6). Pulled to the units that look best without the diagonal, its first two numbers become so small beside the others that they are lost, and what comes back is wrong. Counting the diagonal, the lengths say that the table needs nothing, and it is left alone.

**A rounding is now one of its own part of the table.** The solver works in complex numbers, and for a real table it sweeps away imaginary parts that are only dust ([decision 0100](../../decisions/#0100-eig-is-computed-in-complex-numbers-and-sweeps-the-dust-of-a-real-table)). Dust was measured beside the whole table, so the small turn above, 10⁻¹⁰ beside 10¹⁰, was swept out with it. Where the table falls apart into pieces, each piece now has its own measure.

## A judge that looks at the values

[The judge](../when-two-decompositions-are-the-same/) asks whether the table times a vector is the vector times its value, and counts the difference beside the largest number of the table. That question is right for the vectors and blind to a small eigenvalue. NumPy's digits are no answer either, because on a hard table they are not exact.

So each hard table of `eig` now has two more things in its file: its eigenvalues computed with 120 digits, and for each its **reach**: how far it moves when every number of the table moves by one part in one. A value may be away by its reach times a few roundings. The reach has the property we need: multiplying a column and dividing its row does not change it, so it is not impressed by large numbers.

Seven tables with numbers of very different size joined the file, and one wrong answer joined the tests of the judge itself: the twenty roots with the 1 taken for 0. The old question accepts it, and the new one does not.
"""

type JudgedRow = object
  table: string
  away: float
var judgedRows: seq[JudgedRow]
for j in all:
  if j.label in ["roots-one-to-twenty", "axes-of-many-sizes", "complex-axes-of-many-sizes", "single-precision-axes-of-many-sizes",
                 "a-large-turn-beside-a-small-one", "a-steep-lower-triangle", "almost-a-triangle"]:
    judgedRows.add JudgedRow(table: j.label.replace("-", " "), away: j.found.values)
doAssert judgedRows.len == 7
let judgedTable = tabella(judgedRows):
  colsLabel {"table": "table", "away": "roundings away"}
  fmtNumber "away", decimals = 2
  optCssTheme()
nbTable judgedTable

nbText: &"""
{int(allowed)} are allowed. Of all {all.len} tables, the farthest answer to any question is {formatFloat(worst, ffDecimal, 1)} away. The solver of before was too far away on six of these seven, by 900,000 roundings at best and 3 · 10²⁷ at worst.

## What it costs
"""

type SpeedRow = object
  columns: int
  function: string
  before, after: float
var speeds: seq[SpeedRow]
let speedLines = readFile(here / "speed.txt").strip.splitLines
for line in speedLines[1 .. ^1]:
  let p = line.splitWhitespace
  speeds.add SpeedRow(columns: parseInt(p[0]), function: p[1], before: parseFloat(p[2]), after: parseFloat(p[3]))
let speedTable = tabella(speeds):
  colsLabel {"before": "before, µs", "after": "after, µs"}
  fmtNumber ["before", "after"], decimals = 1
  optCssTheme()
nbTable speedTable
for s in speeds: doAssert s.after < (if s.columns < 10: 1.25 else: 1.06) * s.before

nbText: """
Random tables, which need no balancing, on a shared machine in the cloud; the two programs took turns, and each number is the best of six runs. The smallest tables pay about 0.2 microseconds, a sixth more. From 10 columns on the difference is as small as the machine's own unrest; where the new one looks faster, that is not a gain to count on. The [benchmark](../../benchmark/) was not run again.

## What was checked, and what was not

- The hard tables pass on every backend, on Nim, Nimony and in JavaScript. The tests of the judge find the wrong answer that they missed.
- **Balancing has a price, for some eigenvectors.** For the polynomial with the roots 1, 10, 100, up to 100,000, the eigenvalues are fine with balancing and without, but the vectors, put back, are 17 roundings away with it and less than one without. NumPy's are 88 away on the same table. We follow LAPACK here, and that table is not in the tests.
- The [paper's](https://arxiv.org/abs/1401.5766) other examples were not run.
- `eigh` and `svd` are not balanced, as in LAPACK. Their judge compares the values with NumPy's beside the largest number of the table, so a small eigenvalue of a symmetric table can still be wrong in all its digits, in both libraries.

## What this changes for nimarray

- `eig` and `eigvals` are right where they were silently wrong. They came after 0.1.2, so no release has the mistake.
- `tools/decompositions.nim` judges the eigenvalues of `eig` beside the exact ones. A new hard table gets them from the script.
- A side quest found this, by using the library on a famous example. That is what they are for.

## Sources

- Rodney James, Julien Langou and Bradley R. Lowery, [On matrix balancing and eigenvector computation](https://arxiv.org/abs/1401.5766) (2014): read, with Osborne's and Parlett and Reinsch's methods as they tell them.
- LAPACK's [`dgebal`](https://github.com/Reference-LAPACK/lapack/blob/master/SRC/dgebal.f): read, to stop where it stops. Ours is written from the description.
- [Roots that fly](../roots-that-fly/), which found it, and [The eigenvalues of any table](../the-eigenvalues-of-any-table/), the solver.
"""

nbSave
