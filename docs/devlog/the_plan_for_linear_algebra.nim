## devlog: 25 Dec 2026 AS plan.6 | The plan for linear algebra | What a decomposition is, how far plain Nim goes beside LAPACK, and the order in which we build 37 names of the standard.
## kind: plan
import std/[strutils, strformat, json, os, tables, math, algorithm]
import nimib
import nimarray
import ../blocks
import data/the_plan_for_linear_algebra/[eigen, pictures]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "the_plan_for_linear_algebra"
let trial = parseFile(here / "eigen.json")["rows"].getElems
let plan = parseFile(here / "plan.json")
let asks = parseFile(docsDir / "devlog" / "data" / "nimarray_for_python" / "results.json")["sklearn"]["plain"]
let coverage = parseFile(docsDir / "data" / "coverage.json")["functions"].getElems

var titles, kinds: Table[string, string]
var isDone: Table[string, bool]
for s in plan["steps"]:
  titles[s["id"].getStr] = s["title"].getStr
  kinds[s["id"].getStr] = s["kind"].getStr
  isDone[s["id"].getStr] = s["done"].getBool

# every name of the two extensions belongs to one step of the plan
var planned: seq[string]
for id, names in plan["names"]:
  for name in names: planned.add name.getStr
var wanted: seq[string]
for f in coverage:
  if f["section"].getStr in ["The linalg extension", "The fft extension"]: wanted.add f["name"].getStr
doAssert planned.sorted == wanted.sorted, "a name of the extensions belongs to no step, or to two"
let toBuild = planned.len - 2          # matmul and matrix_transpose are built

proc row(n: int; way: string): JsonNode =
  for r in trial:
    if r["n"].getInt == n and r["way"].getStr == way: return r
  doAssert false
proc times(n: int): float = row(n, "householder")["ms"].getFloat / row(n, "householder")["numpy_ms"].getFloat

nbText: &"""
The phase that [used the library](../milestone-four/) is closed, and linear algebra is next: two extensions of the standard, {planned.len} names, {toBuild} of them still to build.
This is what we will do, in which order, and why. The steps are on the [roadmap](../../roadmap/).

## In short

- **Plain Nim goes further than we thought.** We tried one decomposition before planning. Up to about 50 columns it is as fast as LAPACK, the library NumPy calls. At 500 columns it takes {wholeNumber(times(500))} times as long.
- **So we build first and borrow later.** The plain versions do not wait for the decision on what to borrow, and that decision becomes a smaller one: it is about large tables.
- **First we say what a right answer is.** Two correct decompositions have different numbers in them. That is a step of its own, before the first one is built.
- **We use what we build, again.** Two models of scikit-learn join the phase, and so do its own tests: {asks["failed"].getInt} of them stop today because a name of linear algebra is missing.
- **Two names belonged to no step**, `eig` and `eigvals`. Now they do.

## What a decomposition is

A table of numbers is also a **movement**. Multiply a 2 by 2 table by a point and you get another point; do it to all the points of a circle and you see what the table does.
"""

nbCode:
  let table = asarray(@[1.6, 0.6, 0.6, 0.9]).reshape(@[2, 2])
  let turn = linspace(0.0, 2.0 * PI, 73)
  let circle = stack([cos(turn), sin(turn)])        # 2 rows, x and y; a column is a point
  let moved = table ∙ circle

proc points(a: Array): seq[(float, float)] =
  for k in 0 ..< a.shape[1]: result.add (toFloat(a[0, k]), toFloat(a[1, k]))

let (stretches, directions) = householder(Square(n: 2, at: @[1.6, 0.6, 0.6, 0.9]))
nbSvg(stretchPicture(points(circle), points(moved), @[(directions.at[0], directions.at[1]), (directions.at[2], directions.at[3])], stretches),
  "**A circle (dashed) and what the table makes of it (blue).** Every point moves. But along two directions, at right angles, a point only slides away from the middle or towards it: the small empty square goes to the full one. How far is written beside each.")

nbHowMade """
`circle` and `moved` are computed above with nimarray. The two directions come from the solver this post tries out, asked for a table of two rows:
""" & codeOf("", "points") & codeOf("eigen.nim", "householder") & """

The drawing is SVG, written as text when the page is built:
""" & codeOf("pictures.nim", "stretchPicture") & """

**References**: that a symmetric table only stretches, along directions at right angles, is the *spectral theorem*, in any book of linear algebra. The picture of the circle and the ellipse is an old one too.
"""

nbText: &"""
Those directions are the table's **eigenvectors**, and the amounts, {max(stretches):.2f} and {min(stretches):.2f}, its **eigenvalues**. Finding them is a *decomposition*: the table is written as simpler movements, one after the other. This one is called `eigh`, and it works for
a symmetric table, one that is equal to its transpose.

| Name | Takes the table apart into | Who wants it |
| --- | --- | --- |
| `eigh` | a turn, a stretch along the axes, the turn back | The directions in which data spread most |
| `svd` | a turn, a stretch, another turn; for a table of any shape | PCA, the best simple copy of a table, least squares |
| `qr` | a turn and a triangle | Least squares, and it is a tool for the other two |
| `cholesky` | a triangle and its mirror image | A system with a symmetric table, Gaussian processes |

A **triangle** is a table with zeros on one side of the diagonal. It is worth the trouble because a system with one is solved a line at a time, from the short end.

## What we tried

How far does a plain version go? The [plan of the last phase](../two-ways-from-here/) could only ask. So we wrote `eigh` twice, in Nim with no library, and put both beside NumPy on one thread:

- **Jacobi's turns**, of 1846. Pick a number off the diagonal and turn two axes until it is zero. Others come back, but smaller. Go round until nothing is left. It is thirty lines, and easy to believe.
- **Householder's mirrors**, of 1958, then QL. A few reflections leave numbers only on the diagonal and beside it. What is left is quick to finish. LAPACK starts the same way.
"""

block:
  proc ms(x: float): string = (if x < 0.1: &"{x:.3f}" elif x < 10: &"{x:.2f}" else: $int(x + 0.5))
  var t = "| Columns | Jacobi | Householder | NumPy | Householder in JavaScript |\n| ---: | ---: | ---: | ---: | ---: |\n"
  for n in [10, 50, 200, 500]:
    let h = row(n, "householder")
    t.add &"| {n} | {(if n < 500: ms(row(n, \"jacobi\")[\"ms\"].getFloat) else: \"\")} | {ms(h[\"ms\"].getFloat)} | {ms(h[\"numpy_ms\"].getFloat)} | {ms(h[\"js_ms\"].getFloat)} |\n"
  let fifty = row(50, "householder")
  nbText: &"""
{t}
Milliseconds, for the values and the vectors. The eigenvalues are NumPy's to {-int(floor(log10(row(500, "householder")["values_apart"].getFloat))) - 1} decimals, with 500 columns too.

- **At 10 columns ours takes less than half of NumPy's time, at 50 columns {times(50):.1f} times as long.** From there LAPACK pulls away: {times(200):.1f} times at 200, {times(500):.1f} at 500. It works in blocks that fit the processor's memory, and ours reads the
  whole table again for every mirror.
- **Many programs live at the small end.** PCA decomposes a table as wide as the columns of the data, when there are fewer of those than rows. A table of 20 or 50 measurements needs nothing borrowed.
- **In JavaScript it works too**, three to four times slower than in C (the smallest table is timed while the engine still warms up). In a browser LAPACK is not at hand.

It is one machine, one kind of decomposition and random tables. The SVD does more work, and may cross over sooner.

### The same answer, with other numbers

One result matters more than the times. Of the 50 vectors, **{fifty["other_sign"].getInt} point the other way** from NumPy's. Neither is wrong: a direction has no front. When the signs are made equal, the two agree to {-int(floor(log10(fifty["vectors_apart_after_signs"].getFloat))) - 1} decimals.

It gets worse when two eigenvalues are equal. A circle that becomes a larger circle has no special directions at all, and any two at right angles will do. And our referee, until now, asked for
[NumPy's numbers](../../decisions/), one by one.

What can be checked is what the parts must do: multiplied together they give the table back. Ours do, to {-int(floor(log10(fifty["gives_back_a"].getFloat))) - 1} decimals, and so do NumPy's.
"""

nbNote("""
scikit-learn meets the same problem and fixes the signs itself: after an SVD it calls [`svd_flip`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/utils/extmath.py), which turns every direction so that its largest number is positive. The step
*When are two decompositions the same?* asks whether we do so inside, or leave the sign as it falls.
""", nkReference, "How scikit-learn lives with it")

nbText: """
## The plan

Six stretches. The steps of a stretch run at the same time, and the side quests run beside them.
"""

block:
  var t = "| Stretch | Steps | Beside them |\n| --- | --- | --- |\n"
  for i, stretch in plan["order"].getElems:
    var steps, quests: seq[string]
    for id in stretch["steps"]:
      let id = id.getStr
      if isDone[id] or id == "plan-4": continue
      steps.add titles[id] & " (" & kinds[id] & ")"
    for id in stretch["side"]: quests.add titles[id.getStr]
    t.add "| **" & $(i + 1) & ". " & stretch["title"].getStr & "** | " & steps.join("; ") & " | " & quests.join("; ") & " |\n"
  nbText: t

nbNote("""
**Pietro's answer** (26 December 2026, in a review of this page): linear algebra and Fourier transforms are full of playful uses, and the side quests here are too few: at least twice as many, if not three times.
Carried out in [What linear algebra and Fourier transforms are for](../what-linear-algebra-is-for/), which plans 27 more, 16 of them beside these stretches. The table above is as it was written.
""", nkQuestion, "More side quests")

block:
  proc tests(names: varargs[string]): int =
    for a in asks["asks"]:
      if a["name"].getStr in names: result += a["tests"].getInt
  nbText: &"""
**1. Say what a right answer is.** The research on comparing comes first, with the tables that break a solver: equal eigenvalues, zeros, huge and tiny numbers, no rows at all. Beside it, the products that need no decomposition: `trace`, `diagonal`, `outer` and
the norms. They are small, and {tests("diagonal", "trace", "outer")} of scikit-learn's tests wait for them. The awkward lines [a user types first](../milestone-four/) are settled here too, before there are more programs to change.

**2. The decompositions.** The SVD and `eigh` first, because [scikit-learn calls them most](../two-ways-from-here/): {tests("svd", "eigh", "eigvalsh", "qr", "pinv")} tests wait for that step. Solving a system runs beside it. So does the research on borrowing, which now has something of
ours to measure against, and a [matrix product as wide as the processor](../a-product-that-fits-the-cache/), which changes what a borrowed one would add.

**3. Use them.** A least squares and a triangular system, which SciPy has and the standard does not, written as an example. On them, two models: a **PCA** and a **linear regression**, with scikit-learn's answers. The last phase found its best facts this way.

**4. Waves, and what turns.** The Fourier transforms, {plan["names"]["fft"].len} names, and the eigenvalues of a table that is not symmetric. Such a table can turn as well as stretch, so its eigenvalues are complex numbers. scikit-learn hardly calls either, so they come later; but
they share nothing with stretch 3 and need not wait for it.

**5. Make it fast.** What is borrowed goes behind a switch, with the plain version as the default ([decision 0006](../../decisions/)). By then the plain versions are right, and the fast ones are compared with them.

**6. Close the phase**, with milestone M5.

### Every name has a step

A milestone that counts names must have a step for each. In phase 2 seven had none, so now the page checks it when it is built. That is how `eig` and `eigvals` were found.
"""
  var t = "| Step | Names |\n| --- | --- |\n"
  for id, names in plan["names"]:
    var list: seq[string]
    for name in names: list.add "`" & name.getStr & "`"
    t.add &"| {titles[id]} | {list.join(\", \")} |\n"
  nbText: t & """

`matmul` and `matrix_transpose` are built. The names are the standard's; in Nim they are in camelCase.

## What changes in the milestone

M5 said that every name is checked against NumPy, and its fast version against the plain one. Two things change:

- **Not every name gets a fast version.** Only what is borrowed has one, and that is compared with ours.
- **Two models join the proof**, the PCA and the linear regression. Names in a table say that something is built. A program says that it is what somebody needs.

## What can go wrong

- **A solver that is right on random tables and wrong on a real one.** Random tables have no equal eigenvalues and no rows that repeat; real data have both. So the hard tables are collected in stretch 1, before there is a solver to defend.
- **We polish plain versions that will be replaced.** A plain version is done when it is right and not foolish. Its speed at 500 columns is for stretch 5.
- **The first dependency slips in.** Nothing is borrowed before Pietro has decided, and the plain phase does not need it.

"""

nbNote("""
- **What a user types first** changes the public interface, so its record will wait for him. It is the first thing he will be asked.
- **What to borrow** is a decision made with a quiz, in stretch 2: a fact and a question at a time.

Nothing else in the phase waits for him.
""", nkQuestion, "For Pietro, later")

nbText: """
## What this changes for nimarray

- Phase 4 has an order on the [roadmap](../../roadmap/), and four new steps: how to compare decompositions, `eig`, what SciPy has and the standard does not, and two models.
- One new side quest, *A picture in few numbers*: a slider that shows how little of a picture a decomposition needs.
- What to borrow no longer holds up the plain versions. Comparing decompositions does.
- The proof of milestone M5 counts two programs beside the names.
- Nothing in `src/`.

## Sources

- The times and the agreement with NumPy 2.5.5 are from `eigen.nim` and `eigen.py`, below: one thread, the best of several runs, on a shared machine, so read the ratios. The solver is written from the textbook methods, and has not been compared line by line with
  EISPACK's. It is a trial, not the library's `eigh`.
- What scikit-learn calls is counted in [Two ways from here](../two-ways-from-here/), and its tests were run in [nimarray for Python](../nimarray-for-python/), both on 25 December.
- [The linalg extension](https://data-apis.org/array-api/2025.12/extensions/linear_algebra_functions.html) and [the fft extension](https://data-apis.org/array-api/2025.12/extensions/fourier_transform_functions.html) of the standard.
- The years of Jacobi's and Householder's methods, how LAPACK works in blocks, and when PCA decomposes the small table are general knowledge, not checked here.
"""

nbSave
