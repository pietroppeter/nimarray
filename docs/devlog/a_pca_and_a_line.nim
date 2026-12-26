## devlog: 26 Dec 2026 08:10 build.26 | A PCA and a line | Two of the most used models of scikit-learn, written with nimarray: one turns thirteen measurements of a wine into two, the other draws a line through 442 people. And scikit-learn's own tests now all pass on our arrays.
## kind: build
import std/[strutils, strformat, json, math]
import nimib, tabelline, tabelline/nimib
import nimarray
import ../blocks
import ../../examples/scikit_learn/[linear_regression, pca]
import data/a_pca_and_a_line/[tables, pictures]

nbInit
nb.usePost()
nb.builtWith("examples/scikit_learn/pca.nim", "the PCA, whole")
nb.builtWith("examples/scikit_learn/linear_regression.nim", "the linear regression, whole")
nb.builtWith("examples/scikit_learn/checks.nim", "what both ask of a table before they start")
nb.builtWith("tests/test_linear_models.nim", "the test, on every backend")
nb.builtWith("tools/fits.py", "scikit-learn's answers and the exact ones")

let here = docsDir / "devlog" / "data" / "a_pca_and_a_line"
let theirs = parseFile(here / "theirs.json")
let measured = parseFile(here / "times.json")
let tests = parseFile(here / "tests.json")
let testsBefore = parseFile(docsDir / "devlog" / "data" / "nimarray_for_python" / "results.json")

proc numbers(name: string): seq[float] =
  if theirs[name].kind != JArray: return @[theirs[name].getFloat]
  for v in theirs[name]:
    if v.kind == JArray: (for w in v: result.add w.getFloat)
    else: result.add v.getFloat
var farthest = 0.0
proc same(got: Array; name: string) =
  ## Fails unless scikit-learn said the same, to nearly all the digits.
  let want = numbers(name)
  let v = values(got).f
  doAssert v.len == want.len, name
  for k in 0 ..< v.len: farthest = max(farthest, abs(v[k] - want[k]) / max(1.0, abs(want[k])))
  doAssert farthest < 1e-10, name & " " & $farthest

let wineTable = readTable(readFile(here / "wine.txt"))
let sickTable = readTable(readFile(here / "diabetes.txt"))
let wine = asarray(wineTable.numbers).reshape([wineTable.rows, wineTable.columns])
let people = asarray(sickTable.numbers).reshape([sickTable.rows, sickTable.columns])

let nowPass = tests["named"]["passed"].getInt
let nowFail = tests["named"]["failed"].getInt
let before = testsBefore["sklearn"]["plain"]["passed"].getInt
let stopped = testsBefore["sklearn"]["plain"]["failed"].getInt
doAssert before + stopped == nowPass and nowFail == 0 and tests["oneError"]["failed"].getInt == 2

nbText: &"""
This phase built linear algebra into nimarray: ways to take a table of numbers apart and put it together again. The question of this step is whether somebody can *use* it. So we wrote two models of [scikit-learn](https://scikit-learn.org/), the library most people do machine learning with in Python, as a user of nimarray would write them.

- **A PCA** (principal component analysis) looks at rows with many numbers and finds the few directions that tell the rows apart best. Below, 178 wines with 13 measurements each become 178 points on a page, and the three growers who made them can be seen.
- **A linear regression** draws the straight line that misses a cloud of points least. Below, it goes through 442 people with diabetes.
- **Both give scikit-learn's answers**, on Nim 2, on Nimony and in JavaScript.
- **scikit-learn's own tests now all pass on nimarray.** In [nimarray for Python](../nimarray-for-python/) we ran the {nowPass} of its tests that accept another library's arrays. {stopped} stopped, each at a piece of linear algebra we did not have. Now all {nowPass} pass.

## Thirteen numbers for a wine

A chemist measured 178 wines from one region of Italy: the alcohol, the acids, the colour, thirteen numbers each. Three growers made them. Do the growers' wines differ? With two numbers for each wine we would draw a point for each and look. With thirteen, there is no such page.

A **PCA** finds the best page. Think of the wines as a cloud of points and walk around it. From one side the points hide behind each other, from another they are spread out. The PCA finds the side from which they are spread the most, and gives each point its place in that view.

Here are the first three wines, with their first five measurements:
"""

nbCode:
  let X = wine[_, 0 .. 12]          # the measurements
  let grower = wine[_, 13]          # who made it: 0, 1 or 2
  for row in 0 .. 2: echo X[row, 0 .. 4]

nbText: """
The first direction it finds holds nearly all of the spread:
"""

nbCode:
  let careless = pca(nComponents = 2).fit(X)
  echo round(careless.explainedVarianceRatio * 1000.0) / 1000.0
  echo "the largest part in the first direction: column ", argmax(abs(careless.components[0]))

same(careless.explainedVarianceRatio, "rawRatio")

nbText: """
That looks wonderful and says nothing. Column 12 is proline, an amino acid, and its numbers are around 750, while the acids are around 2. The points are spread along proline because its *unit* is small, and not because it matters more. So each column is first measured in its own terms: how far from the mean of all wines, counted in the usual distance from that mean (the standard deviation). A 1 then means the same in every column.
"""

nbCode:
  let Z = (X - mean(X, axis = 0)) / std(X, axis = 0)
  let model = pca(nComponents = 2).fit(Z)
  let places = model.transform(Z)
  echo shape(Z), " became ", shape(places)
  echo round(model.explainedVarianceRatio * 1000.0) / 1000.0

same(model.components, "components")
same(model.explainedVarianceRatio, "ratio")
same(places, "transformed")

nbText: """
The two directions hold 36 and 19 hundredths of the spread, a little over half. This is the view:
"""

nbSvg winePicture(values(places).f, values(grower).f,
  "178 wines as points on a plane, in three groups: the first grower's at the upper right, the second's below in the middle, the third's at the upper left"),
  """**178 wines, seen from the best side.** Each mark is a wine. The PCA was never told who made which: the marks were chosen afterwards, and the three growers sit in three places."""

nbHowMade """
The code above the picture computes the places. The drawing is this:
""" & codeOf("docs/devlog/data/a_pca_and_a_line/pictures.nim", "mark", "winePicture") & """

**References**: the measurements are those of M. Forina and others (PARVUS, University of Genoa), from the UCI Machine Learning Repository, as they come with scikit-learn (`load_wine`). `theirs.py`, at the end of the page, writes them to a file.
"""

nbText: """
A direction is a recipe: so much of each measurement. The five largest parts of the first one say what tells the wines on the right from those on the left:
"""

type Part = object
  measure: string
  part: float
var parts: seq[Part]
let first = values(model.components[0]).f
let order = values(argsort(abs(model.components[0]), descending = true)).i
for k in 0 ..< 5:
  parts.add Part(measure: theirs["wineNames"][int(order[k])].getStr.replace("_", " ").replace("od280/od315 of diluted wines", "OD280/OD315"), part: first[order[k]])
let partsTable = tabella(parts):
  colsLabel {"measure": "measurement", "part": "part in the first direction"}
  fmtNumber "part", decimals = 2
  optCssTheme()
nbTable partsTable

nbText: &"""
The wines on the right have more flavanoids and more phenols, two families of substances that come from the skins and the seeds of the grapes, and fewer of the phenols that are not flavanoids. OD280/OD315 compares how much light of two colours the diluted wine lets through.

## How a PCA is written

The middle of the cloud is taken out, and then the directions are read off a decomposition. nimarray has two that will do. The *singular value decomposition*, `svd`, takes the table itself apart. `eigh` takes apart a much smaller table, of how each column goes together with each other column. The second is faster when there are many rows, and can lose half of the digits. scikit-learn takes it when there are ten times more rows than columns, and so do we:

{codeOf("examples/scikit_learn/pca.nim", "fit")}

One line is there for the comparison. A direction and its opposite are the same direction: the picture could be mirrored, and be as right. Which of the two a decomposition gives [depends on the machine](../when-two-decompositions-are-the-same/), and nimarray leaves it as it falls. scikit-learn decides afterwards, so that the largest part is positive, and `pointed` does the same:

{codeOf("examples/scikit_learn/pca.nim", "pointed")}

## A line through 442 people

The second table has 442 people with diabetes: age, sex, body mass index, blood pressure, six measures of the blood, and a number for how far the illness went in the year after. Can that number be guessed from the others?

Start with one, the body mass index. A **linear regression** looks for the straight line for which the misses, squared and added up, are least:
"""

nbCode:
  let bmi = people[_, 2 .. 2]       # one column, still a table
  let progress = people[_, 10]
  let line = linearRegression().fit(bmi, progress)
  echo "slope ", round(line.coef * 100.0) / 100.0, ", starting at ", round(line.intercept * 100.0) / 100.0
  echo "score ", round(line.score(bmi, progress) * 1000.0) / 1000.0

same(line.coef, "oneCoef")
same(line.intercept, "oneIntercept")
doAssert abs(line.score(bmi, progress) - theirs["oneScore"].getFloat) < 1e-12

nbSvg linePicture(values(bmi).f, values(progress).f, toFloat(line.coef[0]), toFloat(line.intercept),
  "442 people as points, their body mass index across and how far the illness went upwards, with a line rising through them"),
  """**One line, 442 people.** Each point of the index adds about ten to the guess. The people are far above and below it, so the index tells something, and far from everything."""

nbHowMade """
The code above the picture finds the line, and this draws it:
""" & codeOf("docs/devlog/data/a_pca_and_a_line/pictures.nim", "linePicture") & """

**References**: the data are from Bradley Efron, Trevor Hastie, Iain Johnstone and Robert Tibshirani, *Least Angle Regression* (2004), as they come with scikit-learn (`load_diabetes`, with `scaled=False`).
"""

nbText: """
The **score** says how much of the ups and downs the line explains: 1 would be all of them, and 0 is no better than always answering the mean. Here it is about a third. With all ten columns the line becomes a flat surface in eleven dimensions, which nobody can draw, and the code is the same:
"""

nbCode:
  let everything = people[_, 0 .. 9]
  let plane = linearRegression().fit(everything, progress)
  echo "score ", round(plane.score(everything, progress) * 1000.0) / 1000.0

same(plane.coef, "coef")
same(plane.intercept, "intercept")
doAssert abs(plane.score(everything, progress) - theirs["score"].getFloat) < 1e-12

nbText: &"""
A little over half. (These are the same people it learned from. A fair test asks about people it has not seen.)

The model itself is short, because the [last step](../a-triangle-and-a-least-squares/) wrote `lstsq`, the least squares. What is left is to take the means out before, and to put them back after:

{codeOf("examples/scikit_learn/linear_regression.nim", "fit")}

"""

nbNote(&"""
On these two tables everything the page prints and draws is scikit-learn's answer too, checked when the page is built: the numbers agree to {int(floor(-log10(farthest)))} digits.

The tests ask harder questions. 22 small tables (few rows, many columns, columns that repeat each other, a single column) carry scikit-learn's answers and the exact ones, computed with 120 digits. The coefficients and the directions are within 8 roundings of the exact ones, counting how much each table magnifies a rounding. They pass on Nim 2, on Nimony and in JavaScript, on every backend.
""", nkDone, "Checked")

nbText: """
## How fast

The time of one fit beside scikit-learn's, both on one processor core. Below 1 nimarray is faster:
"""

type SpeedRow = object
  model, table: string
  ours, theirs, times, js: float
var speeds: seq[SpeedRow]
for (key, name) in [("pca", "PCA"), ("line", "line")]:
  for (t, shape) in [("wine", "178 × 13"), ("diabetes", "442 × 10"), ("10000x20", "10,000 × 20"), ("300x200", "300 × 200")]:
    let a = measured["nim"][key][t].getFloat / 1e6
    let b = measured["sklearn"][key][t].getFloat / 1e6
    speeds.add SpeedRow(model: name, table: shape, ours: a, theirs: b, times: a / b, js: measured["js"][key][t].getFloat / 1e6)
proc ratio(model, table: string): float =
  for s in speeds:
    if s.model == model and s.table == table: return s.times
doAssert ratio("PCA", "178 × 13") < 0.2 and ratio("line", "10,000 × 20") > 3.0
let speedTable = tabella(speeds):
  colsHide ["ours", "theirs", "js"]
  colsLabel {"table": "rows × columns", "times": "nimarray over scikit-learn"}
  fmtNumber "times", decimals = 1
  optCssTheme()
nbTable speedTable

nbFold "The times, in milliseconds":
  let allTimes = tabella(speeds):
    colsHide "times"
    colsLabel {"table": "table", "ours": "nimarray", "theirs": "scikit-learn", "js": "nimarray, JavaScript"}
    fmtNumber ["ours", "theirs", "js"], decimals = 2
    optCssTheme()
  nbTable allTimes

nbText: &"""
On small tables scikit-learn spends most of its time on checks and on Python, and nimarray has neither. On larger ones the decomposition decides, and LAPACK, the library under scikit-learn, is faster than our `svd`: by about four times for the line through 10,000 rows. Part of that has a known remedy, since a tall table can be reduced to a small one first. It is in the [roadmap](../../roadmap/), in the step on faster linear algebra.

## scikit-learn's own tests, again

A good part of scikit-learn can work on arrays that are not NumPy's, if their library has the functions of the [Array API standard](https://data-apis.org/array-api/latest/). It has tests for that, and *nimarray for Python* ran them on our arrays, through a small Python package around the library. Then: {before} passed and {stopped} stopped, all at a missing name such as `svd`, `diagonal` or `eigh`. All those names exist now. We gave them to the package and ran the same tests:

| | passed | failed |
|---|---:|---:|
| **before linear algebra** | {before} | {stopped} |
| **with it** | {tests["oneError"]["passed"].getInt} | {tests["oneError"]["failed"].getInt} |
| **and with an error of its own for a table without an inverse** | {nowPass} | {nowFail} |

The two that failed at first are worth a look. A Ridge regression solves a system of equations. When the system has no single answer, scikit-learn catches the error and goes another way, through the `svd`. To catch it, it must know *that* error from any other, and Python's libraries give it a name, `LinAlgError`. nimarray has one kind of error, `ArrayError`, with a sentence that says what happened. That is good to read, and a program cannot act on it without reading the sentence. The package of this post does just that: it looks for the words "has no inverse", which would break on the day somebody rewords them.

{tests["named"]["skipped"].getInt} more tests are skipped, as they were before.
"""

nbNote("""
Should a program be able to tell "this table has no inverse" from other errors? Python code expects it, and scikit-learn's Ridge is a real case. It could be a kind of `ArrayError`, or a field in it. The question is written into the step `python-package` of the [roadmap](../../roadmap/), which will need an answer. Nothing is decided.
""", nkQuestion, "An error with a name")

nbText: """
## What was left out

- **PCA**: scikit-learn can also find the first directions of a very large table by a random sample (`randomized`) or one after the other (`arpack`), and can choose the number of directions itself (`"mle"`). Ours always does the whole decomposition, so on a very large table it does more work for the same answer.
- **Linear regression**: weights for the rows, coefficients that must be positive, and sparse tables.

## What this changes for nimarray

- `examples/scikit_learn/` has two more models, `pca.nim` and `linear_regression.nim`, tested on every backend.
- The linear algebra holds up in use. Nothing was missing from the library for these two models, and nothing in it had to be changed.
- The names of an example's options can clash with the library's on Nimony: `full`, for a full decomposition, was taken for the function `full`. They are `fullSvd` and `autoSolver` here, and the rule is in the [notes for agents](../../agents/).
- `solveTriangular` and `choSolve`, which the last step wrote as an example, will join the library ([decision 0111](../../decisions/#0111-solving-with-a-triangle-joins-the-library)).

## Sources

- scikit-learn 1.10.0: `PCA`, `LinearRegression`, `svd_flip` and the tests of its array API support, read and run; the wine and diabetes tables come with it.
- [nimarray for Python](../nimarray-for-python/), for the package and the first run of the tests; [A triangle, and the answer that misses least](../a-triangle-and-a-least-squares/), for `lstsq`.
"""

nbSave
