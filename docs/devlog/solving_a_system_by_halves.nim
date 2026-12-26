## devlog: 26 Dec 2026 05:10 build.22 | Solving a system by halves | `solve`, `inv`, `det`, `slogdet` and `cholesky` in plain Nim: a table is cut in two until 16 columns are left, and what stands between the halves is one matrix product.
## kind: build
import std/[strutils, strformat, json, math]
import nimib, tabelline, tabelline/nimib
import nimarray
import ../blocks, ../benchmarks
import ../../tools/decompositions
import data/heal_a_picture/[heal, scene, picture]
import data/solving_a_system_by_halves/[judged, work, pictures]

nbInit
nb.usePost()
nb.builtWith("src/nimarray/systems.nim", "the solver")
nb.builtWith("src/nimarray/decompositions.nim", "the functions a user calls")
nb.builtWith("tests/test_systems.nim", "the test, on every backend")
nb.builtWith("tools/decompositions.py", "the hard tables, and the exact determinants")

let here = docsDir / "devlog" / "data" / "solving_a_system_by_halves"
let run = readBench(here / "run.json")
let measured = parseFile(here / "measured.json")

let all = judgedAll()
var worst, worstNumpy = 0.0
var refusals, lucky, determinants, closer, farther = 0
for j in all:
  doAssert j.found.ok, j.function & " " & j.label
  if j.refused: inc refusals
  if j.numpyRefused and not j.refused: inc lucky
  worst = max(worst, max(j.found.back, j.found.values))
  worstNumpy = max(worstNumpy, max(j.numpys.back, j.numpys.values))
  if j.function in ["det", "slogdet"] and not j.refused:
    inc determinants
    if j.found.values < j.numpys.values: inc closer
    if j.found.values > j.numpys.values: inc farther

proc times(x: float): string = (if x >= 10: $int(round(x)) else: formatFloat(x, ffDecimal, 1))
proc beside(name: string; side: int; program = "nim"): string = times(run.ratio("decompositions", name, side, program))
proc share(n: int): string =
  let w = workOf(n)
  $int(floor(100.0 * w.inProducts / w.total))
let largest = measured["large"][1]
let seconds = formatFloat(largest["ms"].getFloat / 1000.0, ffDecimal, 1)

nbText: &"""
nimarray can solve systems of equations: `solve`, and with it `inv`, `det`, `slogdet` and `cholesky`. They were the last names missing from the standard's linear algebra extension, which is now complete.

- **Beside NumPy, on one thread**: `solve` with 200 equations takes {beside("solve(p, x)", 200)} times NumPy's time, `inv` {beside("inv(p)", 200)}, `cholesky` {beside("cholesky(p)", 200)}. With 10 equations they take
  {beside("solve(p, x)", 10)}, {beside("inv(p)", 10)} and {beside("cholesky(p)", 10)}.
- **The largest system in scikit-learn's examples**, {largest["n"].getInt} equations, takes {seconds} seconds.
- **The speed is the matrix product's.** With 1000 equations, {share(1000)} multiplications in 100 are done by the library's own product. The solver is a few short procedures that cut a table in halves.
- **All {all.len} hard tables pass**, on every backend and on the three targets. An answer is put back, and must give what was asked; a determinant is compared with the exact one, computed with fractions.

## What a system is

Two coffees and a cake cost 7. A coffee and three cakes cost 11. How much is each? Take half of the first order away from the second, and the coffees are gone: two and a half cakes cost 7.5. So a cake costs 3, and
then a coffee costs 2.

That is all there is to it. Each step takes a multiple of one row away from another, to make a zero, until the table is a triangle; then the last unknown is alone in its row, and the others follow, from the bottom up. For any number of equations, the
schoolbook way is this:
"""

nbCode:
  proc schoolbook(table: seq[seq[float]]; given: seq[float]): seq[float] =
    var a = table
    var b = given
    let n = b.len
    for c in 0 ..< n:                           # column by column, down to a triangle
      for r in c + 1 ..< n:
        let f = a[r][c] / a[c][c]
        for j in c ..< n: a[r][j] -= f * a[c][j]
        b[r] -= f * b[c]
    result = b
    for r in countdown(n - 1, 0):               # from the last row up
      for j in r + 1 ..< n: result[r] -= a[r][j] * result[j]
      result[r] = result[r] / a[r][r]
  echo schoolbook(@[@[2.0, 1.0], @[1.0, 3.0]], @[7.0, 11.0])
  echo solve(asarray([[2.0, 1.0], [1.0, 3.0]]), asarray([7.0, 11.0]))

nbText: """
## Why the largest number comes up

The schoolbook divides by the number it finds on the diagonal. When that is zero it cannot go on, and when it is very small it goes on and is wrong. Take these two equations: a very small number times `x`, plus `y`, is 1, and `x` plus `y` is 2.
Both `x` and `y` are 1, but for some twenty digits.
"""

nbCode:
  let tiny = @[@[1e-20, 1.0], @[1.0, 1.0]]
  echo schoolbook(tiny, @[1.0, 2.0])
  echo solve(asarray(tiny), asarray([1.0, 2.0]))

nbText: """
The schoolbook says that `x` is 0. It took the first row, times 1e20, away from the second, and the second row's own numbers were lost beside it. The cure is to look down the column first, bring up the row with the largest number, and divide by that: no multiple is ever larger
than 1, so no row is drowned by another. LAPACK does this, and so does `solve`. It also says when a table has no answer: if everything left in the column is zero, there is nothing to divide by.

## By halves

Three loops, one inside the other, are enough for a small table. For a large one they are slow, because the innermost loop is a subtraction that walks over the whole table again for every column. The matrix product does the same number of multiplications much faster, since it
goes [a block at a time](../a-product-as-wide-as-the-processor/). So the elimination is arranged to be mostly a matrix product:
"""

nbSvg halvesPicture(), """**The four steps.** Purple is what a step works out, blue is a matrix product, grey is done. The left half is made two triangles, U above and L below, by these same four steps on half as many columns. Then the block beside
it is solved. Then everything the left half has to take away from the rest is taken away at once: L times U. What is left is a table with half the side, and goes through the same four steps."""

nbHowMade """
The picture is SVG written as text by a few lines of Nim, a square for each step and the same three pieces in each.
""" & codeOf("pictures.nim", "corner", "halvesPicture") & """

**References**: elimination that calls itself on halves of the columns is Sivan Toledo's, [*Locality of reference in LU decomposition with partial pivoting*](https://doi.org/10.1137/S0895479896297744) (1997), and LAPACK has it as
[`dgetrf2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dgetrf2.f). Neither was read for this post: the steps follow from the picture.
"""

nbText: "This is the whole of it. The first part is the loop for up to 16 columns, with the search for the largest number; the last lines are the four steps." & codeOf("src/nimarray/systems.nim", "eliminate")

type Share = object
  n: int
  share: string
var shares: seq[Share]
for n in [20, 50, 200, 1000, 6309]: shares.add Share(n: n, share: share(n))
let sharesTable = tabella(shares):
  tabHeader("Who does the multiplications", "of 100, how many are done by the library's matrix product")
  colsLabel:
    n: "Equations"
    share: "By the product"
  optCssTheme()
nbTable sharesTable

nbText: """
Counted by walking through the recursion without any numbers (`work.nim`, in this post's data folder). A product of fewer than 20,000 multiplications is done on the spot, because handing it to the library means copying its two sides.

The triangles are solved by halves in the same way, `cholesky` works by halves, and `inv` is `solve` with a table of ones on the diagonal. All of them meet in one procedure:
""" & codeOf("src/nimarray/systems.nim", "minusProduct") & """

It also has a trick for **complex numbers**. The library's fast product is for real ones, and a complex product is four of those. Here it is one, with more numbers. A complex number lies in memory as two floats, real part and imaginary part. The left side stays as it lies. On the right, every row becomes
two: the row itself, and the row times `i`. A row of the left side times those gives real and imaginary parts, in turn, just as the answer should lie. In numbers, `(1 + 2i)(3 + 4i)`:
"""

nbCode:
  echo asarray([[1.0, 2.0]]) ∙ asarray([[3.0, 4.0], [-4.0, 3.0]]), " and ", (1 + 2'j) * (3 + 4'j)

nbText: """
## Half the work, when the table allows it

A table of covariances is symmetric, and its eigenvalues are above zero. Such a table is a triangle times itself on its side, `L ∙ L.T`, a square root of a kind. `cholesky` finds `L` with half the multiplications of an elimination, and never has to look for a largest number. It
is also the quickest way to ask whether a table is of that sort: it fails when it is not.
"""

nbCode:
  let covariances = asarray([[4.0, 2.0], [2.0, 5.0]])
  let L = cholesky(covariances)
  echo L, " ", L ∙ L.T

nbText: """
## How many digits an answer has

[A decomposition has more than one right answer](../when-two-decompositions-are-the-same/). A system has one, and still its digits cannot be compared with NumPy's, because the table decides how many of them can be known. Hilbert's table, 1 over 1, 2, 3, ..., is
the famous bad one. Here the right side is made so that every unknown is 1:
"""

nbCode:
  for n in [4, 8, 12]:
    let i = arange(1.0, float(n + 1))
    let hilbert = 1.0 / (i[_, newaxis] + i - 1.0)
    let x = solve(hilbert, sum(hilbert, axis = 1))
    let away = toFloat(max(abs(x - 1.0)))
    let left = toFloat(max(abs(hilbert ∙ x - sum(hilbert, axis = 1))))
    echo n, " unknowns: ", int(floor(-log10(away))), " digits right; put back: ", int(floor(-log10(left))), " digits right"

nbText: """
The unknowns lose digits as the table grows, yet put back into the equations they give the right side to about the last digit. That is the most a solver can promise. So the judge puts an answer back, and counts what is left in roundings of the table times the answer. NumPy's own answers go through the same judge.

**A determinant** is compared with the exact one. A float is a fraction, so a determinant of floats can be worked out without a single rounding, with Python's `Fraction`. How far may ours be away? As far as it would move if each number of the table moved by a rounding; that is worked out with
fractions too, and kept beside it.
"""

type Line = object
  name: string
  cases: int
  ours, numpys: string
var lines: seq[Line]
for f in ["solve", "inv", "det", "slogdet", "cholesky"]:
  var line = Line(name: "`" & f & "`")
  var a, b = 0.0
  for j in all:
    if j.function == f:
      inc line.cases
      a = max(a, max(j.found.back, j.found.values))
      b = max(b, max(j.numpys.back, j.numpys.values))
  line.ours = formatFloat(a, ffDecimal, 2)
  line.numpys = formatFloat(b, ffDecimal, 2)
  lines.add line
let judgedTable = tabella(lines):
  tabHeader("The farthest answer, in roundings", &"the limit is {int(allowed)}")
  colsLabel:
    name: ""
    cases: "Hard tables"
    ours: "nimarray"
    numpys: "NumPy"
  fmtMarkdown "name"
  optCssTheme()
nbTable judgedTable

nbText: &"""
Of the {determinants} determinants and logarithms, nimarray's is nearer to the exact one {closer} times and NumPy's {farther} times; the others are equally near. NumPy adds up logarithms, and `det` is the exponential of the sum.
Ours multiplies, and keeps the power of two apart, so that no product on the way is too large or too small for a float. That is why this prints `-2.0`, where NumPy prints `-2.0000000000000004`:
"""

nbCode:
  echo det(asarray([[1.0, 2.0], [3.0, 4.0]]))
  # one with 400 zeros in front is too small for a float; its logarithm is not
  let d = slogdet(eye(400) * 0.1)
  echo det(eye(400) * 0.1), " ", d.sign, " ", round(d.logabsdet)

nbText: """
## A table without an inverse, by luck

The table that everybody types first has no inverse: its middle row is halfway between the other two. `solve` answers all the same:
"""

nbCode:
  let nine = asarray([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0], [7.0, 8.0, 9.0]])
  echo solve(nine, asarray([1.0, 2.0, 4.0]))
  echo det(nine), " ", matrixRank(nine)

nbText: &"""
The last number to divide by should be zero, and is a rounding instead, so the answer is a rounding turned upside down: about 1e16, and meaningless. On this machine NumPy refuses the table. But that is luck. When OpenBLAS is told to work as on an older processor
(`OPENBLAS_CORETYPE=Sandybridge`), one without the instruction that multiplies and adds with a single rounding, NumPy gives the same three numbers as nimarray, to the digits it prints, and the same determinant, `6.66133814775094e-16`.

nimarray rounds in the same way everywhere, so it gives the same answer everywhere: here, the unlucky one. A table that is exactly without an inverse, with two equal rows or a row of zeros, does fail. For the others there is no line to draw that is right for everybody, and `solve` does not draw one, as NumPy
does not. `matrixRank` asks the question properly. The [user guide](../../guide/#systems-of-equations) says so.

## A picture healed in one step

[*Heal a picture*](../heal-a-picture/) filled a hole by making each missing pixel the mean of its four neighbours, again and again, until nothing moved. But "each missing pixel is the mean of its neighbours" is a system, with an equation for each of them, and can be solved at once.
"""

nbCode:
  let bay = scene()
  let hole = disc(28.0, 71.0, 11.0)
  let damaged = lose(bay, hole)
  let at = nonzero(hole)
  let many = size(at[0])
  var number = full([rows, columns], -1)            # which unknown a pixel is
  number[hole] = arange(many)
  let A = 4.0 * eye(many)                           # four times a pixel, less its neighbours, is nothing
  let b = zeros(many)
  for (down, right) in [(-1, 0), (1, 0), (0, -1), (0, 1)]:
    let beside = number.pointsAt(at[0] + down, at[1] + right)
    let known = beside < 0
    A.setPointsAt(arange(many)[not known], beside[not known], -1.0)
    b[known] += bay.pointsAt(at[0] + down, at[1] + right)[known]
  let whole = copy(damaged)
  whole[hole] = solve(A, b)

let slowly = heal(damaged, still = 1e-9)
let gap = toFloat(max(abs(slowly.settled - whole)))
doAssert gap < 1e-5

nbSvg panels([Panel(p: damaged, words: $many & " pixels lost"), Panel(p: whole, words: $many & " equations solved")], 2,
  "The bay with a round hole over the lighthouse, and the same picture with the hole filled by solving a system"), &"""**{many} missing pixels, {many} equations.** Letting the pixels settle, until none moves by more than a billionth in a turn, takes {slowly.settling} turns and gets to the same picture. Neither knows that there
was a lighthouse: a mean cannot."""

nbHowMade """
The hole is a disc, and the lines above the picture build the system and solve it. The bay is painted by the post *Heal a picture*, and drawn by its code:
""" & codeOf("docs/devlog/data/heal_a_picture/scene.nim", "scene", "disc", "lose") & codeOf("docs/devlog/data/heal_a_picture/picture.nim", "panels") & """

**References**: that filling a hole with means is a system of equations, the discrete Laplace equation, is told in [*Heal a picture*](../heal-a-picture/), with its sources.
"""

nbText: """
## Beside NumPy
"""

type Timed = object
  name, a, b, c, ny, js: string
var timed: seq[Timed]
for name in ["solve(p, x)", "solve(p, s)", "inv(p)", "det(p / n)", "slogdet(p)", "cholesky(p)"]:
  let shown = (if name == "solve(p, x)": "solve, a column" elif name == "solve(p, s)": "solve, a table" else: name.split("(")[0])
  timed.add Timed(name: shown, a: beside(name, 10), b: beside(name, 50), c: beside(name, 200), ny: beside(name, 200, "nimony"), js: beside(name, 200, "js"))
let timedTable = tabella(timed):
  tabHeader("Times NumPy's time", "one thread, with 10, 50 and 200 equations; Nimony and JavaScript with 200")
  colsLabel:
    name: ""
    a: "10"
    b: "50"
    c: "200"
    ny: "Nimony"
    js: "JS"
  optCssTheme()
nbTable timedTable

let his = measured["inverse"]
nbText: &"""
Below 1 is faster than NumPy. What is left between us and OpenBLAS is the last 16 columns, where a subtraction is too short to fill the processor's registers, and the copies around each product. It is about within the three to five times that
[Pietro accepted](../what-to-borrow-for-speed/) for large tables, so nothing more was done about it. Nimony's product is still the plain one. The last column sets a browser's engine beside NumPy's machine code: a system of 200 equations takes {formatFloat(run.ns("js", "decompositions", "solve(p, x)", 200) * 8e6 / 1e6, ffDecimal, 1)} milliseconds there.

An inverse much older than NumPy, LAPACK and OpenBLAS is Iverson's, of 1967, which [*Iverson's examples, run again*](../iversons-examples-run-again/) typed line for line. `inv` agrees with it to {int(floor(-log10(his[2]["apart"].getFloat)))} digits on a table of 200 columns, and is
{times(his[2]["iverson"].getFloat / his[2]["inv"].getFloat)} times faster there ({times(his[0]["iverson"].getFloat / his[0]["inv"].getFloat)} times on one of 10).

## What this changes for nimarray

- **The linear algebra extension of the standard is complete** on the [coverage map](../../coverage/). `matrixPower` takes negative powers.
- Least squares by the textbook's formula is a line, `solve(X.T ∙ X, X.T ∙ y)`. It is the 56th [real formula](../how-array-formulas-are-written/) that nimarray writes; one waits, for a median.
- The [user guide](../../guide/#systems-of-equations) has a section on systems, with the warning on tables that almost have no inverse.
- A faster matrix product now makes the solver faster too. The solvers of triangles inside it are what the next step on linear algebra, SciPy's `solve_triangular` and `cho_solve` as examples, starts from.
- Side quests that waited for this can start: *Lights out*, among others on the [roadmap](../../roadmap/).
"""

nbNote(&"""
`tests/test_systems.nim` runs the {all.len} hard tables on every backend, on Nim 2, Nimony and JavaScript, then tables with 16, 17, 33 and 75 columns, real and complex, which are cut in halves that do not come out even: solutions and inverses are put back, the logarithms of the determinants of a table and
its inverse add up to nothing, and `L ∙ L.T` is the table. In {lucky} cases ours answers where NumPy refuses: all are the table of nine numbers. **Not checked**: other machines than the cloud's, and systems larger than {largest["n"].getInt} equations.
""", nkDone, "What was checked")

nbText: """
## Sources

- The Array API standard: [`solve`](https://data-apis.org/array-api/2025.12/extensions/generated/array_api.linalg.solve.html), [`slogdet`](https://data-apis.org/array-api/2025.12/extensions/generated/array_api.linalg.slogdet.html),
  [`cholesky`](https://data-apis.org/array-api/2025.12/extensions/generated/array_api.linalg.cholesky.html).
- NumPy 2.5.5, run for the values and the times. That it takes the exponential of a sum of logarithms is in [`umath_linalg.cpp`](https://github.com/numpy/numpy/blob/v2.5.5/numpy/linalg/umath_linalg.cpp).
- The solver was written from the method, not ported. LAPACK's routines for the same work are [`dgesv`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dgesv.f) and [`dpotrf2`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.0/SRC/dpotrf2.f); they are named to compare with, and were not read for this step.
- [What to borrow for speed](../what-to-borrow-for-speed/), for the first trial of an elimination on our own product, and for the largest systems scikit-learn's examples ask for.
"""

nbSave
