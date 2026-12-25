## devlog: 25 Dec 2026 AZ build.20 | QR, eigenvalues and singular values | Seven functions of linear algebra in plain Nim, on every backend and in a browser, checked on the tables that break a solver.
## kind: build
import std/[strutils, strformat, json, os, math]
import nimib, tabelline, tabelline/nimib
import nimarray
import nimarray/draw
import ../blocks, ../benchmarks
import ../../tools/[referee, decompositions]
import data/qr_eigenvalues_and_singular_values/judged

nbInit
nb.usePost()
nb.builtWith("src/nimarray/decompositions.nim", "the functions a user calls")
nb.builtWith("src/nimarray/factors.nim", "the solvers under them")
nb.builtWith("tests/test_factors.nim", "the test, on every backend")

let here = docsDir / "devlog" / "data" / "qr_eigenvalues_and_singular_values"
let run = readBench(here / "run.json")          # the benchmark of the code that is merged
let first = readBench(here / "first_run.json")  # the same, before the two changes this post tells
let sides = [10, 50, 200]

let pinvCount = parseReference(singleAnswerCases()[0]).cases.len
let all = judgedAll()
var worst = 0.0
var refusals = 0
for j in all:
  doAssert j.found.ok, j.function & " " & j.label
  if j.refused: inc refusals
  for d in [j.found.back, j.found.square, j.found.values]:
    if d == d: worst = max(worst, d)
proc count(function: string): int =
  for j in all:
    if j.function == function: inc result
proc worstOf(function: string): float =
  for j in all:
    if j.function == function:
      for d in [j.found.back, j.found.square, j.found.values]:
        if d == d: result = max(result, d)

proc times(x: float): string =
  ## A ratio in words a reader can compare: 3.2 times, or 0.4 times.
  if x >= 10: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc beside(b: Bench; name: string; side: int; program = "nim"): string = times(b.ratio("decompositions", name, side, program))

nbText: &"""
nimarray now has `qr`, `eigh`, `eigvalsh`, `svd`, `svdvals`, `pinv` and `matrixRank`. They are plain Nim, written once, and they run on every
backend, on Nim 2, on Nimony and in a browser.

- **They are right on the tables that break a solver.** All {all.len} hard tables of [the post before this one](../when-two-decompositions-are-the-same/) pass
  the judge, on the three targets. The answer farthest from perfect is {formatFloat(worst, ffDecimal, 1)} roundings away, where the limit is {int(allowed)}.
  The {refusals} tables NumPy's `svd` refuses, ours refuses.
- **They take a few times NumPy's time.** On a table with 200 columns `svd` takes {run.beside("svd(s)", 200)} times as long, `eigh` {run.beside("eigh(h)", 200)},
  `qr` {run.beside("qr(s)", 200)}. With 10 columns all seven are faster than NumPy's.
- **In a browser they were {times(first.ns("js", "decompositions", "svd(s)", 200) / run.ns("js", "decompositions", "svd(s)", 200))} times slower than they are now**, for a reason that had nothing to do with linear algebra:
  [an array that Nim's JavaScript copies](#an-array-that-was-copied-is-slow-in-a-browser).
- Pietro answered the question of the last post: the sign of a vector stays as it falls. Decision
  [0092](../../decisions/#0092-a-decomposition-is-judged-by-what-it-must-satisfy) is accepted.

## What they do

A decomposition writes a table as a product of simpler ones. Three of them carry the rest.
"""

nbCode:
  let A = asarray(@[@[3.0, 0.0], @[4.0, 5.0], @[0.0, 0.0]])
  template tidy(x: Array): Array = round(x * 1000.0) / 1000.0 + 0.0

  let d = svd(A, fullMatrices = false)
  echo tidy(d.S)                       # the stretches, largest first
  echo tidy((d.U * d.S) ∙ d.Vh)        # the three parts give the table back

nbText: """
`svd` writes any table as a turn (`Vh`), a stretch along the axes (`S`) and another turn (`U`). The stretches are the *singular values*. A table that
squashes the plane onto a line has one of them at zero, which is what `matrixRank` counts, and `pinv` undoes the stretches that are not zero.
"""

nbCode:
  let S = asarray(@[@[2.0, 1.0], @[1.0, 2.0]])
  let e = eigh(S)
  echo tidy(e.eigenvalues)
  echo tidy(abs(e.eigenvectors))       # without their signs: a vector may point either way
  let (Q, R) = qr(A)
  echo tidy(abs(R))                    # a triangle
  echo matrixRank(A), " ", tidy(pinv(A) ∙ A)

nbText: """
`eigh` is for a symmetric table: the directions it only stretches (the *eigenvectors*, one in each column) and by how much (the *eigenvalues*). `qr`
writes a table as `Q`, whose columns have length one and stand at right angles, times a triangle, `R`.

## How one is found

All three are found the same way, in two steps. The method is the one of [LAPACK](https://github.com/Reference-LAPACK/lapack)'s plain routines, the
ones without blocks, and the code follows them closely enough that the file says so in its first line.
"""

nbMermaid("""flowchart TD
  A["a table"] --> B["mirrors make it thin:<br>two or three diagonals"]
  B --> C["small turns walk the numbers<br>off the side diagonal"]
  C --> D["the values, on the diagonal"]
  B -.-> E["the mirrors, kept"]
  C -.-> F["the turns, applied to the mirrors"]
  E --> G["the vectors"]
  F --> G
""", "The two steps of `eigh` and of `svd`. The first takes a known number of operations. The second repeats until the numbers beside the diagonal are nothing, a few sweeps for each value. `qr` is the first step alone, stopped at a triangle.")

nbText: """
### A mirror

A *Householder mirror* reflects space in a plane, chosen so that one column lands on an axis: all of its numbers but one become zero, and no length
changes. One mirror for each column makes a triangle, and that is `qr`. This is the whole of it: `t` collects what each column has along the mirror's
direction `v`, and then that much of `v` is taken away twice.
""" & codeOf("src/nimarray/factors.nim", "reflect") & """

`addTimes` is the loop `y = y + a x` along a row. Everything here walks along rows, because a table is kept row after row and memory is
read fastest in the order it lies. `w` is 1 for real numbers and 2 for complex ones, which are two floats side by side: one code serves both.
"""

nbFigure "**A table and its triangle.** `qr` used four mirrors, one for each column, and each emptied its column under the diagonal. The zeros are exact, not small numbers.":
  let table = reshape(randomState(7).uniform(1.0, 9.0, 24), @[6, 4])
  draw(round(abs(qr(table).R) * 10.0) / 10.0)

nbText: """
For `eigh` the mirrors work from both sides, so the table stays symmetric, and they cannot empty it down to a diagonal: three diagonals are left. For
`svd` a mirror from the left empties a column and one from the right a row, in turns, and two diagonals are left.

### A walk

What is left is thin, and a thin table is cheap to work on. A *turn* mixes two neighbouring rows so that one number beside the diagonal becomes
zero. It makes the next one a little larger than zero, the next turn chases that, and so on down the table. After each such sweep the numbers beside the diagonal are smaller. When
one is nothing, the table falls in two smaller ones.
""" & codeOf("src/nimarray/factors.nim", "turn", "gone") & """

`gone` decides when a number is nothing, and it has two questions for a reason. With the first alone (nothing beside the largest number of the whole
table) the walk never ended on one of the hard tables, the one whose singular values are all equal: the numbers went down to a few roundings of their neighbours
and stayed there, above the limit. The second question, nothing beside its two neighbours, is LAPACK's, and with it that table ends at once.

### Before any of it
""" & codeOf("src/nimarray/decompositions.nim", "tableAt") & """

Two things happen before a solver sees a table, and both come from the last post, whose trial solver failed in exactly two ways.

- **The table is divided by a power of two.** A mirror squares numbers, and the square of 1e200 is infinite. A power of two changes the exponent of a float and
  none of its digits, so the answer loses nothing, and the values are multiplied back at the end.
- **A NaN is looked for first.** A walk on a table that holds one never ends, because no comparison with a NaN is true. Then `qr` and `eigh` answer NaN and
  `svd` fails, each as NumPy does.

The work is done in `float64` also for a `float32` table, whose answer is rounded at the end. Whole numbers become `float64`, as in NumPy.

## Judged on the hard tables
"""

type Line = object
  function: string
  cases: int
  worst: float
var lines: seq[Line]
for f in ["qr", "eigh", "svd"]: lines.add Line(function: "`" & f & "`", cases: count(f), worst: worstOf(f))
let judgedTable = tabella(lines):
  tabHeader("The library's answers, judged", &"distances in roundings; the limit is {int(allowed)}")
  colsLabel:
    function: ""
    cases: "Hard tables"
    worst: "Farthest answer"
  fmtNumber "worst", decimals = 1
  fmtMarkdown "function"
  optCssTheme()
nbTable judgedTable

nbText: &"""
The tables are the ones collected to break a solver: values that are equal, values sixteen digits apart, numbers near the ends of the range, tables with no rows,
stacks of tables, complex numbers, `float32`. The judge asks what a decomposition must satisfy (the parts give the table back, the vectors stand at
right angles, the values are NumPy's) and never compares a vector with NumPy's, because a vector may point either way.

`pinv` and `matrixRank` have one right answer, so they are compared with NumPy's own: {pinvCount} tables each, on every backend. Tables of three kinds are left out of
those, on purpose: the ones where a singular value sits within a rounding of the limit under which it counts as zero. There the rank NumPy gives depends
on its last bit, and so would ours.
"""

nbNote(&"""
`tests/test_factors.nim` runs all of it on every backend (the CPU's and the one that records; CI adds one from outside the library) on Nim 2, on Nimony and
on JavaScript. `eigvalsh` and `svdvals` must give the values of `eigh` and `svd` to the bit. Not checked: an array of `rtol`, one for each table of a stack, which the
standard allows and nimarray does not take.
""", nkDone, "What was checked")

nbText: """
## Beside NumPy

The time of nimarray on Nim 2 over NumPy's, on one thread. Under 1, nimarray is faster.
"""

type Timed = object
  name, a, b, c, ny, js: string
var timed: seq[Timed]
for name in run.cases("decompositions"):
  timed.add Timed(name: "`" & name.split("(")[0] & "`", a: run.beside(name, 10), b: run.beside(name, 50), c: run.beside(name, 200),
                  ny: run.beside(name, 200, "nimony"), js: run.beside(name, 200, "js"))
let timedTable = tabella(timed):
  tabHeader("Times NumPy's time", "square tables; the last two columns are Nimony and JavaScript at 200 columns")
  colsLabel:
    name: ""
    a: "10 columns"
    b: "50"
    c: "200"
    ny: "Nimony, 200"
    js: "JS, 200"
  fmtMarkdown "name"
  optCssTheme()
nbTable timedTable

nbText: &"""
- **Small tables are faster here.** With 10 columns NumPy spends most of its time getting to LAPACK and back.
- **Large ones are a few times slower, and we know why.** LAPACK applies its mirrors in blocks that fit the processor's cache, where ours go one at a time over
  the whole table. And for the vectors NumPy calls a newer method, divide and conquer, where ours walks. Both are known ways to go
  faster, for a later step: the functions a user calls would not change.
- **The values alone are cheaper**: `svdvals` takes {int(round(run.ns("nim", "decompositions", "svdvals(s)", 200) / run.ns("nim", "decompositions", "svd(s)", 200) * 100))} in 100 of `svd`'s time, because the turns have no vectors to turn.
- **Nim 2 and Nimony take about the same. JavaScript takes {times(run.ns("js", "decompositions", "svd(s)", 200) / run.ns("nim", "decompositions", "svd(s)", 200))} times as long as C** for `svd` at 200 columns, which is more than for most loops of the library.

The run is in this post's data folder (`run.json`), made by `tools/bench/run.py --groups decompositions` on the cloud machine, five passes; the page
[Benchmark](../../benchmark/#decompositions) has the same numbers. Both programs must give the same values, or the run stops.

## An array that was copied is slow in a browser

The first run in JavaScript took {times(first.ratio("decompositions", "svd(s)", 200, "js"))} times NumPy's time for `svd` at 200 columns. Now it takes {run.beside("svd(s)", 200, "js")}. Nothing in the method changed between the two.

A JavaScript engine keeps an array of floats in one of two ways: as plain floats side by side, or as a list of pointers to numbers, each a small object of its own. The second
is for arrays that may hold anything, and a loop over it is several times slower, with garbage to collect after every store. Which one an array gets is decided where it is
made.

Nim's JavaScript backend copies a seq whenever it is assigned from a call (`result = newGrid(...)`), through one function that copies any seq of any type. To the engine
that function is a place where arrays of anything are made. So every table that went through an assignment, which was every table, was kept the slow way. The loop
was right, and the profile showed all the time inside it:

```js
y_p0[(yo_p1 + k)] = (y_p0[(yo_p1 + k)] + (re_p6 * x_p2[(xo_p3 + k)]));
```

The CPU backend had met this before and has a word for the cure, `hand`: give an array on without a copy. So in `factors.nim` nothing is assigned from a call any more:
""" & codeOf("src/nimarray/factors.nim", "floats", "give") & &"""

The same run found a second, smaller thing. Every index was checked, and on JavaScript each check is a call. The indices follow from the sides of a table, and
the tests run every hard table with the checks on, so a release build now leaves them out in this one file, as the CPU backend does in its loops. On C
that took `qr` at 200 columns from {first.beside("qr(s)", 200)} times NumPy's time to {run.beside("qr(s)", 200)}.
"""

nbNote("""
A loop that is slow in a browser and fast in C is probably not the loop. Look at how the array was made: AGENTS.md already said to look for `nimCopy`, and now says why it
matters more than the copy itself.
""", nkNim, "What to remember")

nbText: """
## What a user types

The names are the standard's, and that includes five capitals: `svd(x).U`, `.S`, `.Vh`, `qr(x).Q`, `.R`. Every other name of nimarray starts small. A capital is
a table in every textbook, and `x.T` is one already, so they stay as the standard has them.
"""

nbNote("""
Decision [0097](../../decisions/#0097-the-decompositions-keep-the-standard-s-names-and-are-plain-nim-on-every-backend) is proposed. It also says where the work is done (outside the backends, in `float64`),
which is ours to choose. The part that is yours: `d.U`, `d.S`, `d.Vh`, or `d.u`, `d.s`, `d.vh`? Nothing waits for it, and before a release it is a change of five names.
""", nkQuestion, "For Pietro: capitals for the parts, as the standard has them?")

nbText: """
## What this changes for nimarray

- Seven rows of the [coverage map](../../coverage/) say done. The [user guide](../../guide/#decompositions) has a section on them, with the warning about signs.
- 89 of the 136 tests of scikit-learn that nimarray did not pass stopped at one of these ([nimarray for Python](../nimarray-for-python/)). They are run again in the step
  that builds PCA and linear regression on top.
- `matrixNorm` has the three norms that are singular values, `2`, `-2` and `"nuc"`, which [the step on products and norms](../products-diagonals-and-norms/) left failing until now. They are NumPy's within 8 units in the last place on the referee's cases.
- `eig`, for a table that is not symmetric, is the next step, and reuses the mirrors and the turns.
- AGENTS.md has where the decompositions live, and that a walk asks beside its neighbours.
- [The research on what to borrow for speed](../what-to-borrow-for-speed/) ran beside this step, and Pietro's answer there was to borrow nothing for now. So the way to go faster is ours: the same mirrors applied in blocks, on our own matrix product. That is written into the roadmap's step on fast versions, and would sit behind the same seven names.

## Sources

- LAPACK 3.12.0, the routines this follows: [`zgeqr2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/zgeqr2.f) and [`zlarfg`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/zlarfg.f) (mirrors),
  [`zhetd2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/zhetd2.f) (to three diagonals), [`dsteqr`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dsteqr.f) (the walk for eigenvalues),
  [`zgebd2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/zgebd2.f) (to two diagonals), [`dbdsqr`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dbdsqr.f) and
  [`dlas2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dlas2.f) (the walk for singular values). BSD-3-Clause; the notice is in `NOTICE`.
- NumPy's [`numpy/linalg/_linalg.py`](https://github.com/numpy/numpy/blob/main/numpy/linalg/_linalg.py), for the defaults of `pinv` and `matrix_rank` and for which routine each function calls.
- The Array API standard, [the linalg extension](https://data-apis.org/array-api/2025.12/extensions/linear_algebra_functions.html), for the names and the parts.
- Not read for this post: Golub and Van Loan's *Matrix Computations*, the usual book on these methods. What is said here about the methods comes from LAPACK's sources and their comments.
"""

nbSave
