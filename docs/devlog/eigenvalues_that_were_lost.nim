## devlog: 26 Dec 2026 06:20 build.24 | Eigenvalues that were lost | Asked for twenty numbers that should be 1, 2, 3, up to 20, nimarray answered eighteen zeros and 105 twice, with no error. Why it happened, and how it was put right.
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

type RootRow = object
  right: int
  before, now, numpy: float
var rootRows: seq[RootRow]
let numpySays = readFile(here / "numpy.txt").strip.splitLines
for k in 0 ..< 20:
  proc nth(line: string): float = parseFloat(line.split(", ")[k].splitWhitespace[0])
  rootRows.add RootRow(right: k + 1, before: nth(before[0]), now: nth(now[0]), numpy: parseFloat(numpySays[k]))
  doAssert abs(rootRows[k].now - float(k + 1)) < 0.15 and abs(rootRows[k].numpy - float(k + 1)) < 0.15
doAssert rootRows[17].before == 0.0 and rootRows[18].before == 105.0

let all = judgedAll()
var worst = 0.0
for j in all:
  doAssert j.found.ok, j.label
  for d in [j.found.back, j.found.square, j.found.values]:
    if d == d: worst = max(worst, d)

nbText: """
nimarray has a function, `eigvals`, that takes a square table of numbers and gives back its *eigenvalues*: a few numbers that say what the table does (the next section explains them). For some tables it gave the wrong ones.

We found out with a table whose right answer is known beforehand, because it was built to have it:

| | the twenty eigenvalues |
|---|---|
| **the right answer** | 1, 2, 3, 4, and so on up to 20 |
| **what nimarray answered** | 0, eighteen times, and 105, twice |
| **what it answers now** | 1.00, 2.00, 3.00, and so on up to 20.00, the worst of them off by about a tenth |

So all twenty numbers were wrong. Worse, nothing said so: no error and no warning, only a list of numbers that looks like any other. NumPy, the Python library that nimarray is compared with, answers the same table correctly, so the mistake was ours.

In short:

- **Why it happened.** The table holds very large numbers and very small ones, and the small ones were lost in the rounding.
- **What we did.** `eigvals`, and its sister `eig`, now first *balance* the table: they rewrite it so that its numbers are of similar size, without changing its eigenvalues. NumPy does the same.
- **Why our tests had not seen it.** They checked an answer in a way that a lost small number does not disturb. They now compare with the exact eigenvalues.
- **What it costs.** Almost no time, and nothing changes in how the functions are called.

## What an eigenvalue is

Multiply a table by an arrow (a list of numbers, here two) and you get another arrow. Most arrows come out pointing somewhere else. A few come out pointing the same way as before, only longer or shorter. Take this table, and the arrow (1, 1):
"""

nbCode:
  let small = asarray([[2.0, 1.0],
                       [1.0, 2.0]])
  echo small ∙ asarray([1.0, 1.0])
  echo small ∙ asarray([1.0, -1.0])

nbText: """
(1, 1) became (3, 3): the same direction, 3 times as long. (1, -1) came out as it went in, so it is 1 times as long. Those two numbers, 3 and 1, are the **eigenvalues** of the table, and the two arrows are its **eigenvectors**. `eigvals` finds the numbers without being told the arrows, and `eig` finds both:
"""

nbCode:
  echo eigvals(small)

nbText: """
The first is 3 with a rounding error in its last digit. (They are printed as *complex numbers*, numbers with a second part, written with a `j`. That second part is 0 here. A table that turns every arrow has no direction that stays, and then the second part is what tells how it turns.)

People ask for eigenvalues to know what happens when a thing is repeated: whether a bridge swings more or less with every gust, whether a population grows or dies out. Above 1, it grows; below 1, it fades; 0 means that a whole direction is flattened to nothing. So answering 0 in place of 18 is not a small slip. It says something else about the table altogether.

## Three tables that went wrong

For each of these, the right answer is known without a computer.

### The numbers from 1 to 20

The first one comes from an equation. Multiply out (x − 1)(x − 2)(x − 3) and so on up to (x − 20), and you have a polynomial that is zero exactly when x is 1, 2, 3, up to 20: those are its *roots*. There is a standard way to write a polynomial as a table whose eigenvalues are its roots: its coefficients, the numbers in front of the powers of x, go in the first row with their signs turned, and a line of ones goes under the diagonal. With three roots, 1, 2 and 3, the polynomial is x³ − 6x² + 11x − 6, and the table is small enough to look at:
"""

nbCode:
  let three = fromRoots(@[1.0, 2.0, 3.0])
  for row in 0 .. 2: echo three[row]
  echo "eigenvalues: ", round(real(eigvals(three)) * 1e3) / 1e3

nbText: """
(`fromRoots` multiplies the polynomial out and builds the table; it is at the end of the page.)

With twenty roots the largest number in the first row is about 14 billion billions, and the ones under the diagonal are still ones. This is what became of the eigenvalues:
"""

let rootsTable = tabella(rootRows):
  colsLabel {"right": "right answer", "before": "before", "now": "now", "numpy": "NumPy"}
  fmtNumber ["before", "now", "numpy"], decimals = 2
  optCssTheme()
nbTable rootsTable

nbText: &"""
The numbers of now are not perfect either: those in the middle are off by up to about a tenth, as NumPy's are. This table is hard for every program, since the smallest change to one of its numbers moves the roots a lot, and the side quest [Roots that fly](../roots-that-fly/), where we met it, shows that with pictures. But they are the right numbers with a small error, and before they were not.

### A triangle

When all the numbers above the diagonal are zeros, the eigenvalues are simply the numbers on the diagonal. This table has 1, 2 and 3 there, and enormous numbers under it (10³⁰ is a 1 with thirty zeros):

| | | |
|---:|---:|---:|
| 1 | 0 | 0 |
| 10²⁰ | 2 | 0 |
| 10³⁰ | 10²⁵ | 3 |

| | eigenvalues |
|---|---|
| **the right answer** | 1, 2, 3 |
| **before** | {before[1]} |
| **now** | {now[1]} |

(1.9e-23 is how a computer writes 1.9 divided by a 1 with 23 zeros: nothing, practically.)

### A large turn beside a small one

This table does two things that have nothing to do with each other. It takes the first two numbers of an arrow, turns them by a quarter of a circle and makes them ten billion (10¹⁰) times longer. It takes the last two, turns them too, and makes them ten billion times shorter. Each turn has two eigenvalues, one with a plus and one with a minus, written with an *i* because no direction stays where it was:

| | eigenvalues |
|---|---|
| **the right answer** | −10¹⁰i, −10⁻¹⁰i, 10⁻¹⁰i, 10¹⁰i |
| **before** | {before[2]} |
| **now** | {now[2]} |

The small turn had disappeared: its two eigenvalues were given as 0.

## Why small numbers get lost

The three tables have one thing in common: very large numbers and small ones side by side.

A computer keeps about 16 digits of a number and drops the rest. To find the eigenvalues, the program (the *solver*) adds multiples of rows and columns to each other, thousands of times, and each sum is cut to 16 digits. Add 1 to a number of twenty digits, and the 1 is among the digits that are dropped. The sum is the large number, as if there had been no 1:
"""

nbCode:
  echo 1e19 + 1.0 == 1e19

nbText: """
In most tables that does no harm, because the numbers are of similar size and what is dropped is tiny beside all of them. In our first table it does. The ones under the diagonal are what makes it the table of that polynomial. Lose them, and the solver finds the eigenvalues of some other table.

## Balancing

The way out is to give the solver another table: one with the same eigenvalues, and with numbers of similar size.

Such a table exists because of a rule. Take the second column and multiply it by some number, then take the second row and divide it by the same number: the eigenvalues do not change. It is like measuring one of the axes in metres where it was in kilometres: the numbers are written differently, and what the table does is the same. The rule holds for the third column and row, and for every other pair.

**Balancing** uses it on every pair. Where the column holds small numbers and its row large ones, the column is multiplied and the row divided until the two are about the same size. Then the next pair, and around again until nothing changes any more. The multipliers are always 2, 4, 8 and so on (or a half, a quarter): a computer counts in twos, so these can be applied without dropping a single digit.

Here is the table of a smaller polynomial, with the roots 1, 10, 100 and 1000, before and after:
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

nbText: "**Before**: the largest number is over a million, beside ones.\n\n" & written(steep)
nbText: "**After**, with the same eigenvalues: the ones have grown and the large numbers have shrunk. The zeros stay zeros, and the diagonal does not change, because its numbers are multiplied by their column and divided by their row.\n\n" & written(even)

nbText: """
(The page balances it with `balanced`, the short version written for *Roots that fly*, whose file is at the end of the page.)

None of this is new. Osborne described it in 1960, and Parlett and Reinsch gave it this form in 1969. LAPACK, the library of linear algebra that NumPy calls for its eigenvalues, does it too. When we wrote our solver we left this step out.

This is the version now in nimarray, in `src/nimarray/schur.nim`. The table is stored as one long row of numbers, two for each place (a complex number has two parts):
"""

nbFold "`balance`, whole":
  nbText: codeOf("src/nimarray/schur.nim", "balance")

nbText: """
Three details in it matter.

**It first takes out the eigenvalues that need no work.** If a row is all zeros except for its number on the diagonal, that number is an eigenvalue. So it is noted down, its row and column are set aside, and the search goes on in the smaller table that is left. A triangle comes apart completely this way: that is how the second table now gives exactly 1, 2 and 3.

**It counts the diagonal when it compares a column with its row.** Older versions of LAPACK left the diagonal out, since balancing never changes it. That sounds harmless, but James, Langou and Lowery showed in 2014 that it can turn a good table into a bad one. Their example is a table that needs no balancing, with one tiny number in its corner. Without the diagonal, that tiny number is all the first column has, and the column is multiplied by an enormous number to make up for it. The code asks for one of its eigenvectors, from the table as it is and from the table pulled out of shape in that way:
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
The right eigenvector is (1, 3, 6, 6), and the second line is wrong. When the diagonal is counted, every column is already about the size of its row, and the table is left alone.

**It decides what is "too small to matter" for each part of the table on its own.** The solver works with complex numbers. When a table should give plain ones, rounding can leave a tiny second part behind, a sort of dust, and the solver sweeps it away ([decision 0100](../../decisions/#0100-eig-is-computed-in-complex-numbers-and-sweeps-the-dust-of-a-real-table)). It used to call dust whatever was tiny beside the largest number of the whole table. In the third table the small turn is tiny beside the large one, so it was swept away as dust. Now a table that is made of separate parts is split into them, and each part is compared only with itself.

## Why the tests had not seen it

nimarray is tested on tables chosen to be difficult, and still these answers had passed. The reason is how an answer was checked.

By definition, the table times an eigenvector is that eigenvector times its eigenvalue. So the tests computed both sides and looked at the difference. The two sides are never exactly equal, because of the rounding, so some difference has to be allowed, and we allowed an amount in proportion to the largest number of the table. With a largest number of 14 billion billions, the allowance is well over a thousand. An eigenvalue of 1 that is given as 0 makes a difference of 1. It passed.

Comparing with NumPy's answers would not do either: on difficult tables NumPy's are a little wrong too, as the table above shows.

So the tests now know the **exact eigenvalues**. A script computes them once, with 120 digits in place of 16, and keeps them beside each difficult table. An answer is compared with those, one eigenvalue at a time. How much difference is allowed is computed for each eigenvalue as well. Some move a lot when the table changes a little, and no program that keeps 16 digits can do better than that. Others hardly move, and are held to nearly all their digits. The measure is a **rounding**: the difference that comes from cutting the numbers of the table to 16 digits, once.

Seven tables that mix large and small numbers joined the tests. So did a wrong answer, the first table with one eigenvalue given as 0 where it is 1: the old check accepts it, and the new one has to refuse it. This is how far nimarray's answers are now from the exact ones, in roundings:"""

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
  colsLabel {"table": "table", "away": "roundings from exact"}
  fmtNumber "away", decimals = 2
  optCssTheme()
nbTable judgedTable

nbText: &"""
We allow {int(allowed)}. Over all {all.len} tables that `eig` is tested on, the farthest is {formatFloat(worst, ffDecimal, 1)}. The solver as it was failed on six of these seven: its best was 900,000 roundings away, and its worst 3 · 10²⁷, a 3 with 27 zeros.

## What it costs

The time for random tables, which need no balancing and so only pay for the look, in microseconds (millionths of a second):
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
The smallest tables take about 0.2 microseconds more, a sixth of their time. From 10 columns on there is no difference to speak of. Where the new one looks faster, that is chance: the times of this machine, a shared one in the cloud, move by that much from one run to the next. The two versions took turns, and each number is the best of six runs. The [benchmark](../../benchmark/) was not run again.

## What was checked, and what was not

- The difficult tables pass on Nim, on Nimony (the compiler that is to become Nim 3) and in JavaScript, with each of the ways nimarray has to store an array.
- **Balancing can make an eigenvector a little worse.** For the polynomial with the roots 1, 10, 100, up to 100,000, the eigenvalues are right with balancing and without it. The eigenvectors are 17 roundings off with it, and less than one without. NumPy's are 88 off. We do as LAPACK does, and that table is not in the tests.
- The other examples of the [paper by James, Langou and Lowery](https://arxiv.org/abs/1401.5766) were not run.
- Two related functions are not balanced: `eigh`, the eigenvalues of a table that is its own mirror image across the diagonal, and `svd`. LAPACK does not balance them either. So with a table that mixes large and small numbers, their smallest values can still be wrong, in nimarray and in NumPy.

## What this changes for nimarray

- `eig` and `eigvals` are right on these tables, where they were wrong and did not say so. Both functions are newer than the last release, 0.1.2, so no released version has the mistake.
- The tests compare the eigenvalues of `eig` with the exact ones, and a difficult table added later gets them from the same script (`tools/decompositions.py`).
- It was found by a side quest, a playful post that uses the library on something famous, and not by a test. That is one reason to write them.

## Sources

- Rodney James, Julien Langou and Bradley R. Lowery, [On matrix balancing and eigenvector computation](https://arxiv.org/abs/1401.5766) (2014): read, with Osborne's and Parlett and Reinsch's methods as they tell them.
- LAPACK's [`dgebal`](https://github.com/Reference-LAPACK/lapack/blob/master/SRC/dgebal.f): read, so that ours stops balancing when LAPACK does. Ours is written from the description of the method.
- [Roots that fly](../roots-that-fly/), where the wrong answer was found, and [The eigenvalues of any table](../the-eigenvalues-of-any-table/), on how the solver works.
"""

nbSave
