## devlog: 26 Dec 2026 14:30 research.23 | Are sparse tables worth it? | A table that is nearly all zeros can be kept without the zeros. Four uses were measured on real tables: one needs it, two have a plainer way, and one needs only a product. A third of the models ask their table for two products only, and that is a small door to open.
## kind: research
import std/[json, os, strformat, strutils, math, algorithm]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import data/are_sparse_tables_worth_it/pictures

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "are_sparse_tables_worth_it"
proc data(name: string): JsonNode = parseFile(here / name & ".json")
let (words, categories, neighbours, system, models, cost, asks, fitPython) =
  (data("words"), data("categories"), data("neighbours"), data("system"), data("models"), data("cost"), data("asks"), data("fit_python"))
let clusters = data("clusters")
let times = readTimes(readFile(here / "crossover.txt"))
let theirs = readTimes(readFile(here / "crossover_numpy.txt"))
let theirsFour = readTimes(readFile(here / "crossover_numpy_4.txt"))

proc thousands(n: int): string = insertSep($n, ',')
proc num(j: JsonNode; key: string): float = j[key].getFloat
proc fixed(x: float; digits: int): string = (if digits == 0: wholeNumber(round(x)) else: formatFloat(x, ffDecimal, digits))
proc percent(x: float; digits = 0): string = fixed(100 * x, digits) & "%"
proc size(bytes: float): string =
  if bytes >= 1e9: fixed(bytes / 1e9, (if bytes < 1e10: 1 else: 0)) & " GB"
  elif bytes >= 1e6: fixed(bytes / 1e6, (if bytes < 1e7: 1 else: 0)) & " MB"
  else: fixed(bytes / 1e3, 0) & " KB"
proc took(seconds: float): string =
  if seconds >= 10: fixed(seconds, 0) & " s"
  elif seconds >= 1: fixed(seconds, 1) & " s"
  elif seconds >= 0.1: fixed(seconds, 2) & " s"
  else: fixed(seconds * 1000, (if seconds < 0.001: 2 elif seconds < 0.01: 1 else: 0)) & " ms"

# ---- what fit.nim printed: table, kind, seconds, steps, sum of squares, right
type Fit = tuple[seconds: float, steps: int, learnt, right: float]
proc ours(table, kind: string): Fit =
  for line in readFile(here / "fit.txt").splitLines:
    let p = line.splitWhitespace
    if p.len == 6 and p[0] == table and p[1] == kind: return (parseFloat(p[2]), parseInt(p[3]), parseFloat(p[4]), parseFloat(p[5]))
  doAssert false, table & " " & kind

# ---- the models taught twice
var both, faster, slower, same, late, unfit: int
var ratios: seq[float]
var others: seq[string]
for m in models["models"]:
  if m.hasKey("sparse") and m.hasKey("full"):
    inc both
    let r = m.num("full") / m.num("sparse")
    ratios.add r
    if r > 1.25: inc faster
    elif r < 0.8: inc slower
    if m["same"].getBool: inc same else: others.add m["model"].getStr
  elif "over 25" in m{"sparse_stopped"}.getStr or "over 25" in m{"full_stopped"}.getStr: inc late
  else: inc unfit
ratios.sort
let middle = ratios[ratios.len div 2]
var pcaRatio: float
for m in models["models"]:
  if m["model"].getStr == "PCA": pcaRatio = m.num("full") / m.num("sparse")
proc middleOf(kind: string): float =
  ## how many times faster the middle model of a kind was
  var those: seq[float]
  for m in models["models"]:
    if m["model"] in asks[kind].getElems and m.hasKey("sparse") and m.hasKey("full"): those.add m.num("full") / m.num("sparse")
  those.sort
  those[those.len div 2]

let allWords = words["by_words"][^1]
let income = categories["tables"][0]
let stays = categories["tables"][1]
let photo = system["sizes"][^1]
let digits = neighbours["sizes"][^1]
let slices = readFile(here / "system.txt").splitWhitespace       # rows, columns, seconds, steps, distance
let byProducts = asks["products"].len
proc right(row: JsonNode): string = percent(row.num("right"), 1)
let products = ours("words", "sparse")
doAssert products.steps == fitPython["words"]["steps"].getInt and abs(products.learnt / fitPython["words"].num("coef_sum_of_squares") - 1) < 1e-6

nbText: &"""
Pietro, reading [*Where each function lives*](../where-each-function-lives/), was not sure that sparse tables are always required, or worth it. Both doubts hold. A **sparse table** keeps only the numbers that are not zero, and where they are. This post takes the four
uses people have for one, measures each on real data, and asks what narry and the two libraries after it (working names **algy**, after SciPy, and **learny**, after scikit-learn) should do.

- **One use needs it: words in texts.** {thousands(words["rows_of_table"].getInt)} messages with {thousands(allWords["words"].getInt)} different words take {size(allWords.num("full_bytes"))} as a full table and {size(allWords.num("sparse_bytes"))} as a sparse one. With only the 4,000 commonest words a full table fits, but the model learns {fixed(words["by_words"][2].num("full_s") / words["by_words"][2].num("sparse_s"), 0)} times slower and is right {percent(words["by_words"][2].num("right"))} of the time, not {percent(allWords.num("right"))}.
- **Two uses have a plainer way.** Categories turned into columns need only the *position* of each 1, and a graph of nearest neighbours starts as two ordinary arrays.
- **Large systems of equations need a product, not always a table.** A photograph gives {thousands(photo["n"].getInt)} equations. narry solves them in {took(parseFloat(slices[2]))} today, with four slices.
- **A sparse table wins early.** On narry a product is faster below about {percent(times.crossing(20))} to {percent(times.crossing(1))} filled, and memory is saved below two thirds. The real tables here are between {percent(stays.num("filled"), 1)} and {percent(photo.num("filled"), 3)} filled, the small one of incomes apart.
- **One small door serves a third of the models.** {byProducts} of the {models["models"].len} models of scikit-learn that take a sparse table ask it for products: the table times something, and something times the table. Our logistic regression learnt from a sparse table with a toy of some fifty lines, took scikit-learn's steps, and finished in {took(products.seconds)} where scikit-learn takes {took(fitPython["words"].num("seconds"))}.
- **The proposal: a few models, by that door.** A small sparse table in algy, not a backend of narry's, and no support asked of every model.

## What a sparse table is

Here is a table with nine places and three numbers:
"""

nbCode:
  import narry
  import data/are_sparse_tables_worth_it/table
  let full = asarray([[0.0, 5.0, 0.0], [0.0, 0.0, 0.0], [7.0, 0.0, 2.0]])
  let few = sparse(full)
  echo "the numbers:          ", few.numbers
  echo "the column of each:   ", few.places
  echo "where each row starts: ", few.starts
  let w = asarray([[1.0], [10.0], [100.0]])
  echo (full ∙ w).T, " ", (few ∙ w).T

nbText: """
Three lists instead of a table. Row 0 is the numbers from 0 up to 1, row 1 is from 1 up to 1 (none), row 2 from 1 up to 3. It is called **CSR**, *compressed sparse rows*, and it is the most used of the seven kinds SciPy has. The others are for tables that are being filled, or whose numbers lie in
blocks or along diagonals.

A product then does no work for a zero. This is the whole of it, from the toy made for this post:
"""
let toy = readFile(here / "table.nim")
proc cut(text, first, last: string): string =
  let a = text.find(first)
  text[a ..< text.find(last, a)].strip
nbText: "```nim\n" & cut(toy, "proc `∙`*(s: SparseTable", "\nproc `∙`*(w: Array") & "\n```"

nbText: """
What it cannot do is as important. Add 1 to every number, and there are no zeros left to leave out. Take the mean of each column away, which many models ask for first, and the same happens. So a sparse table is not an array that takes less room: it is a table for which a few operations are cheap, and the rest should not be done.

Real ones are very empty. These are pieces of three tables of this post, 60 rows by 60 columns of each:
"""
nbSvg(cornersPicture(data("corners"), [("words", "words"), ("stays", "categories"), ("photo", "a photograph")]), &"""
A tile is a number that is not zero. **Words**: 60 messages, and 60 words taken evenly from the commonest to the rarest; the filled column on the left is the commonest of all. **Categories**: stays in hospital, a run of columns for each question, one 1 in each run. **A photograph**: each point and its four neighbours. The whole tables are emptier still: {percent(allWords.num("filled"), 2)}, {percent(stays.num("filled"), 1)} and {percent(photo.num("filled"), 3)} filled.
""")
nbHowMade(&"""
The three tables are made by the scripts of the measurements below. `corners.py` takes 60 rows and 60 columns of each and writes the places that are not zero, and this draws a tile for each.

{codeOf("pictures.nim", "cornersPicture")}

The words are of the [20 newsgroups](http://qwone.com/~jason/20Newsgroups/), the stays of [130 hospitals](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008), and the photograph is `china.jpg`, which comes with scikit-learn.
""")

nbText: &"""
## How empty must it be?

**For memory**, it is arithmetic. A number takes 8 bytes, and in a sparse table 4 more to say its column. So it is smaller below two thirds filled, or below one half when the numbers are `float32`.

**For time**, a full product reads memory straight ahead and does several numbers at once, and a sparse one jumps. So at the same count of numbers the full one is faster, and the sparse one has to win by having fewer. This is a table of 2,000 by 2,000 on narry, filled more and more:
"""
nbSvg(crossingPicture(times), &"""
The full product takes the same time whatever the numbers are. The sparse one is faster below {percent(times.crossing(1))} filled when the table is multiplied by one column, and below {percent(times.crossing(20))} by twenty.
""")
nbHowMade(&"""
`crossover.nim` fills a table at random, and times `table ∙ w` with narry's own product and with the toy's, nine times each, keeping the fastest. The page finds the crossing between the two nearest measurements.

{codeOf("pictures.nim", "crossing", "crossingPicture")}
""")

type Cross = object
  what: string
  one, twenty, oneLeft, twentyLeft: float
proc cross(what: string; t: Times): Cross =
  Cross(what: what, one: t.crossing(1), twenty: t.crossing(20), oneLeft: t.crossing(1, true), twentyLeft: t.crossing(20, true))
let crossings = tabella(@[cross("narry and the toy", times), cross("NumPy and SciPy", theirs), cross("NumPy with four cores, and SciPy", theirsFour)], rownameCol = "what"):
  tabHeader "Faster when less filled than", "a table of 2,000 by 2,000, times one column or twenty"
  colsLabel:
    one: "table ∙ 1"
    twenty: "table ∙ 20"
    oneLeft: "1 ∙ table"
    twentyLeft: "20 ∙ table"
  fmtPercent(["one", "twenty", "oneLeft", "twentyLeft"], decimals = 0)
  optCssTheme()
nbTable crossings
nbText: &"""
scikit-learn's advice is [*10% non-zeros max*](https://scikit-learn.org/stable/computing/computational_performance.html), with many cores and a fast library for the full product in mind, *to be checked depending on the hardware*. With NumPy the line is lower than with us, because its full product is faster. The rule is a good one all the same: **below 10% the sparse one wins or is close.** From there to 40% it depends on the machine and on the product, and a table that is fuller than that should be an ordinary one.

## Four uses, measured

### Words in texts

The commonest way to give a text to a model is to count its words: a row for each text, a column for each word of all the texts. The 20 newsgroups are messages from twenty groups of the 1990s, and the model has to say which group a message is from. It learnt from {thousands(words["rows_of_table"].getInt)} and was asked about {thousands(words["tested_on"].getInt)} others.

The full table with all the words, {size(allWords.num("full_bytes"))}, was not tried. The usual advice when a table is too wide is to keep the commonest words. So does one need the rest?
"""

type WordRow = object
  kept: string
  full, sparse, right, bayes: string
var wordRows: seq[WordRow]
for r in words["by_words"]:
  wordRows.add WordRow(kept: thousands(r["words"].getInt), full: (if r.hasKey("full_s"): size(r.num("full_bytes")) & ", " & took(r.num("full_s")) else: size(r.num("full_bytes")) & ", not tried"),
                       sparse: size(r.num("sparse_bytes")) & ", " & took(r.num("sparse_s")), right: right(r), bayes: percent(r.num("bayes_right"), 1))
let wordTable = tabella(wordRows, rownameCol = "kept"):
  tabHeader "The commonest words, and all of them", "scikit-learn's logistic regression: memory of the table, time to learn"
  colsLabel:
    full: "Full"
    sparse: "Sparse"
    right: "Right"
    bayes: "Right, naive Bayes"
  tabStubhead "Words kept"
  optCssTheme()
nbTable wordTable

let few4 = words["by_words"][2]
let svd = words["squeezed"][1]
let hashed = words["squeezed"][3]
nbText: &"""
More words help: {right(few4)} right with 4,000, {right(words["by_words"][3])} with 16,000, {right(allWords)} with all. The last step is small, and naive Bayes even loses a little there. So one can stop at 16,000 words, but not go on with a full table: it takes {size(words["by_words"][3].num("full_bytes"))}, and {fixed(words["by_words"][3].num("full_s") / words["by_words"][3].num("sparse_s"), 0)} times longer. Even where it fits, it is the wrong choice.

There are ways to squeeze the words into fewer columns and go on with an ordinary table:

- **The {svd["columns"].getInt} main directions** of the table (a truncated SVD) give {right(svd)}, about what the 4,000 commonest words give. But finding them takes products with the sparse table itself.
- **Hashing**, where words share {thousands(hashed["columns"].getInt)} columns by a rule, needs no sparse table, and gives {right(hashed)}.

So this use is real. Notice the last column too: naive Bayes, which only adds up the counts of each group, gets {percent(allWords.num("bayes_right"))} right with all the words, and learns in {took(allWords.num("bayes_sparse_s"))}.

### Categories turned into columns

A model of products cannot use *Rome* or *Milan*, so each category becomes a column with a 1 in the rows that have it (*one-hot*). It is scikit-learn's default to give a sparse table here. Two real tables: people and whether they earn more than 50,000 dollars, and stays in hospital and whether the patient is back within a month.
"""

type CatRow = object
  way: string
  income, stays: string
proc fitted(r: JsonNode; key: string): string = took(r[key].num("seconds")) & ", " & fixed(r[key].num("auc"), 3)
proc full1(r: JsonNode): string = size(r.num("full_bytes")) & ", " & fitted(r, "full")
let catRows = @[
  CatRow(way: "Columns, full", income: full1(income), stays: full1(stays)),
  CatRow(way: "Columns, sparse", income: size(income.num("sparse_bytes")) & ", " & fitted(income, "sparse"), stays: size(stays.num("sparse_bytes")) & ", " & fitted(stays, "sparse")),
  CatRow(way: "No columns: each category becomes how often its rows are a yes", income: fitted(income, "target_encoded"), stays: fitted(stays, "target_encoded")),
  CatRow(way: "No columns: trees on the numbers of the categories", income: fitted(income, "trees_on_codes"), stays: fitted(stays, "trees_on_codes")),
]
let catTable = tabella(catRows, rownameCol = "way"):
  tabHeader "Two tables of categories", "memory, time to learn, and the area under the curve (0.5 is a guess, 1 is always right)"
  colsLabel:
    income: &"Incomes: {thousands(income[\"rows\"].getInt)} rows, {thousands(income[\"columns\"].getInt)} columns"
    stays: &"Stays: {thousands(stays[\"rows\"].getInt)} rows, {thousands(stays[\"columns\"].getInt)} columns"
  colsWidth {"way": "36%", "income": "32%", "stays": "32%"}
  optCssTheme()
nbTable catTable

nbText: &"""
With a hundred columns nothing matters. With thousands the full table is hopeless. But look at what the sparse table stores for a row of {stays["categories"].getInt} categories: {stays["categories"].getInt} times the number 1, and {stays["categories"].getInt} positions. **The ones say nothing.** Keep the positions, and the product is *take the numbers they point at and add them up*. narry does this today, with an ordinary array of whole numbers:
"""

nbCode:
  let cities = asarray([0, 2, 1, 2])            # four people: Rome, Turin, Milan, Turin
  let jobs = asarray([3, 3, 4, 4])              # and two jobs, in columns 3 and 4
  let weights = asarray([1.0, 2.0, 3.0, 10.0, 20.0])
  echo take(weights, cities) + take(weights, jobs)

nbText: &"""
That takes {size(stays.num("positions_bytes"))} for the stays, where the sparse table takes {size(stays.num("sparse_bytes"))}. And the two ways without columns did as well or better on the larger table, in less time. **This use does not need a sparse table.**

### Neighbours

Several models join each point to the ones most like it and then work on that graph: clusters by spectral methods, maps in two dimensions, labels that spread. Written as a table, the graph has a row and a column for each point, so {thousands(digits["n"].getInt)} handwritten digits make {size(digits.num("full_bytes"))}.

But the search does not give a table. It gives, for each point, the positions of its 10 neighbours and their distances: **two ordinary arrays of {thousands(digits["n"].getInt)} by 10**. What comes after asks for the lowest vibrations of the graph, which can be found with products alone:
"""
type NearRow = object
  n: string
  full, sparse: string
var nearRows: seq[NearRow]
for r in neighbours["sizes"]:
  nearRows.add NearRow(n: thousands(r["n"].getInt), full: size(r.num("full_bytes")) & ", " & took(r.num("full_s")), sparse: size(r.num("sparse_bytes")) & ", " & took(r.num("sparse_s")))
let nearTable = tabella(nearRows, rownameCol = "n"):
  tabHeader "The eight lowest vibrations of a graph of digits", "memory and time, SciPy"
  colsLabel:
    full: "A full table, all by equations"
    sparse: "A sparse table, by products"
  tabStubhead "Digits"
  optCssTheme()
nbTable nearTable
nbText: &"""
The gain is not only the table's: the second column uses another method, which only ever multiplies. (There is one snag: a neighbour of mine may not have me among its own, so the graph is made even by adding the arrows the other way, and rows then have different lengths. A product can still be written from the two arrays: take what the arrows point at, and add at the positions they come from.)

### Large systems of equations

The use SciPy's part was first made for: physics on a grid or a mesh, where each unknown touches only its neighbours. Here the system smooths a photograph and keeps its edges. Every point wants to stay as it is and to be like its four neighbours, less so across an edge. That is one equation for each point, {thousands(photo["n"].getInt)} for a photograph of {photo["height"].getInt} by {photo["width"].getInt}.
"""
type SystemRow = object
  n: string
  full, split, cg, slices: string
var systemRows: seq[SystemRow]
for r in system["sizes"]:
  systemRows.add SystemRow(n: thousands(r["n"].getInt), full: (if r.hasKey("full_s"): took(r.num("full_s")) else: size(r.num("full_bytes"))), split: took(r.num("splu_s")), cg: took(r.num("cg_sparse_s")), slices: took(r.num("cg_slices_s")))
let systemTable = tabella(systemRows, rownameCol = "n"):
  tabHeader "Smoothing a photograph", "SciPy, one thread; the last full table was not made, and that is its size"
  colsLabel:
    full: "Full table"
    split: "Sparse, split in triangles"
    cg: "Sparse, by products"
    slices: "No table, by products"
  tabStubhead "Equations"
  optCssTheme()
nbTable systemTable
let sys = readFile(here / "system.nim")
nbText: &"""
From about 400 equations the full table is the slowest, and soon it does not fit. The last two columns are **conjugate gradients**: start from a guess, multiply it by the table, see what is wrong, walk, and repeat, {photo["steps"].getInt} times here. The method never looks inside the table. So the last column has none: on a grid, *the table times x* is a few slices. This is narry, with nothing added:

```nim
{unindent("  " & cut(sys, "  proc times(x: Array)", "\n  var x = zeros"), 2)}
```

The whole photograph takes narry {took(parseFloat(slices[2]))}, in {slices[3]} steps, and SciPy {took(photo.num("cg_slices_s"))} the same way and {took(photo.num("cg_sparse_s"))} with a sparse table. **On a grid no sparse table is needed.** On a mesh without rows and columns, such as the triangles of a bridge or the lines of a power network, it is. And when products take too many steps, one wants the table split into triangles (`splu`),
and that is a large piece of work of its own: SciPy's is [SuperLU](https://portal.nersc.gov/project/sparse/superlu/), a library in C.

## Every model, taught twice

scikit-learn's models say whether they accept a sparse table. All those that do, and need no other model to be made, were taught the same table twice, full and sparse: {thousands(models["rows"].getInt)} messages and their {thousands(models["columns"].getInt)} commonest words, {percent(models.num("filled"), 1)} filled. {both} of the {models["models"].len} finished both, {late} took over 25 seconds or too much memory on one of them, and {unfit} stopped at these messages with an error (most want several answers for a row, or many more columns).

- **{faster} were faster on the sparse one**, {slower} slower, and {both - faster - slower} the same within a quarter. The middle one was {fixed(middle, 1)} times faster.
- **{same} learnt the same**, within a thousandth, and {others.len} did not. Most have an excuse: at equal distances, neighbours come in another order. But some are really two programs under one name. `HDBSCAN` looks for its clusters another way when the table is sparse, and found {clusters["sparse"]["clusters"].getInt} where it found {clusters["full"]["clusters"].getInt} in the full one. `SGDClassifier` moves its intercept
  [a hundred times more slowly](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_base.py). `PCA` uses another solver, {fixed(1 / pcaRatio, 1)} times slower here.

So on a table this empty, a sparse version pays for most models that have one. That is the strongest argument for *all of them*, and the next section is the one against.

## What it costs

In scikit-learn, sparse tables are everywhere, because they can arrive anywhere:

- {cost["asks"].getInt} places in {cost["files_that_ask"].getInt} of its {cost["files_of_code"].getInt} files of code ask *is it sparse?*, and go two ways after it.
- {thousands(cost["lines_for_sparse"].getInt)} lines are in files only for sparse tables, and {cost["compiled_functions_for_sparse"].getInt} compiled functions have *sparse* or the name of a kind in their own name, most of them a second version of another.
- {cost["tests_about_sparse"].getInt} of its {thousands(cost["tests"].getInt)} tests mention one: {percent(cost.num("tests_about_sparse") / cost.num("tests"))}.
- {cost["fixes_about_sparse"].getInt} of the {thousands(cost["fixes"].getInt)} fixes in its lists of changes do: {percent(cost.num("fixes_about_sparse") / cost.num("fixes"))}.

For us each second version would cost more: it has to be right on two compilers and in a browser too.

## What the models ask for

What does a model do with its table? Reading scikit-learn's code for those that accept a sparse one sorts them into three:

| | What they ask of the table | Models |
| --- | --- | --- |
| **Products** | The table times a full one, and a full one times the table. Some also ask for the sum of the squares of each row, or of each column | {byProducts}: {asks["products_in_words"].getStr} |
| **Looking inside** | One row or one column at a time, sorted, or the distance from one row to another | {asks["inside"].len}: {asks["inside_in_words"].getStr} |
| **Passing on** | Nothing: they change the numbers one by one, choose columns, or hand the table to another model | {asks["passing"].len}: {asks["passing_in_words"].getStr} |

The gain does not tell them apart: in the middle, the first kind was {fixed(middleOf("products"), 1)} times faster on the sparse table, the second {fixed(middleOf("inside"), 1)} and the third {fixed(middleOf("passing"), 1)}. What does is the work. **All of the first kind go through the same two products**, written once. Each of the second needs a version of its own.

And the first kind has the classic models for words. Trees and neighbours can have them after the main directions, which are products too. **Even taking the mean away can be a product**: scikit-learn never fills the sparse table to centre it, but [wraps it](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/utils/sparsefuncs.py) in an object that multiplies by the table and then subtracts what the means would have added.
SciPy has a name for such an object, a `LinearOperator`: something that can multiply.

### Tried on our regression

[The logistic regression](../a-logistic-regression-like-scikit-learns/) of `examples/scikit_learn/` was written for an `Array`. In a copy, its table may be anything with those two products:
"""
nbText: "```nim\n" & cut(readFile(here / "products.nim"), "type Products", "\n  proc shape") & "\n```"

type FitRow = object
  what: string
  memory, narry, scikit: string
proc fitRow(what, table, kind: string; bytes: float): FitRow =
  let f = ours(table, kind)
  doAssert f.steps == ours(table, "sparse").steps and abs(f.learnt - ours(table, "sparse").learnt) < 1e-4
  FitRow(what: what, memory: size(bytes), narry: took(f.seconds), scikit: (if kind == "sparse": took(fitPython[table].num("seconds")) else: "·"))
proc bytesOf(table: string): (float, float) =
  let f = fitPython[table]
  (f.num("rows") * f.num("columns") * 8, f.num("nonzero") * 12 + f.num("rows") * 4 + 4)
proc num2(table: string): string = thousands(fitPython[table]["rows"].getInt) & " by " & thousands(fitPython[table]["columns"].getInt)
let fitRows = @[
  fitRow(&"Words, {num2(\"words4000\")}: an `Array`", "words4000", "full", bytesOf("words4000")[0]),
  fitRow("the sparse table", "words4000", "sparse", bytesOf("words4000")[1]),
  fitRow(&"Words, {num2(\"words\")}: the sparse table", "words", "sparse", bytesOf("words")[1]),
  fitRow(&"Stays, {num2(\"stays\")}: an `Array`", "stays", "full", bytesOf("stays")[0]),
  fitRow("the sparse table", "stays", "sparse", bytesOf("stays")[1]),
  fitRow("positions only", "stays", "positions", fitPython["stays"].num("nonzero") * 4),
]
let fitTable = tabella(fitRows, rownameCol = "what"):
  tabHeader "One regression, three kinds of table", "time to learn, one thread"
  colsLabel:
    memory: "The table takes"
    narry: "narry"
    scikit: "scikit-learn"
  fmtMarkdown(["what"])
  colsWidth {"what": "46%", "memory": "18%", "narry": "18%", "scikit": "18%"}
  optCssTheme()
nbTable fitTable
let changed = asks["lines_changed"].getInt
nbText: &"""
On each table every kind took the same steps and learnt the same numbers. On the words those are scikit-learn's too; on the stays, both were stopped at 100 steps, before they arrived, and there the numbers differ a little.

{changed} lines of the regression changed, all of them where a type, a name or a backend is said, and not one in the arithmetic. The sparse table is {toy.countLines - 1} lines and the one of positions {readFile(here / "positions.nim").countLines - 1}, and both were checked against the full one on Nim, in JavaScript and on Nimony. One trap was found on the way: in a generic procedure Nim 2 does not take `a[_, 0]`, and it has to be `a[wholeAxis, 0]`. It is now on [the page of differences](../../two-compilers/).

## A type of its own, or a backend?

A backend of narry's holds the numbers of an `Array` in its own way, so a sparse backend sounds natural: the same `Array`, and every program works. It is close to what [PyData/Sparse](https://sparse.pydata.org/) does for Python: sparse arrays with any number of axes, behind NumPy's functions. Three things speak against it here:

1. **A backend must answer everything**, or say it cannot. Of what a program asks of an array, a sparse table has a good answer to few things. Everything else would fill it, quietly, and {size(allWords.num("sparse_bytes"))} become {size(allWords.num("full_bytes"))} at an innocent `x + 1`. PyData/Sparse [keeps the value of the empty places](https://github.com/pydata/sparse/blob/0.12.0/docs/quickstart.rst) for that, so after `x + 1` they are all 1. It is clever, and it makes each function harder.
2. **What the models ask is one request of a backend's list**, the matrix product, with a table on one side only.
3. **Two backends do not mix.** An `Array` is on one, and a product here has a sparse table on one side and an ordinary array on the other.

The other libraries point the same way. JAX calls its sparse part experimental and [*no longer being actively developed*](https://docs.jax.dev/en/latest/jax.experimental.sparse.html). PyTorch's has been [*in beta*](https://docs.pytorch.org/docs/2.15/sparse.html) for years, and warns that *you might find your execution time to increase rather than decrease*. CuPy has [four of SciPy's seven kinds](https://docs.cupy.dev/en/latest/reference/scipy_sparse.html), as types of their own.

**The array standard has no sparse arrays.** Its [page on scope](https://data-apis.org/array-api/latest/purpose_and_scope.html) names PyData/Sparse only among the libraries that could adopt it. What is discussed, since September 2024, is a way to hand a sparse array from one library to another ([840](https://github.com/data-apis/array-api/issues/840)): the lists inside, with a description of the kind. It is open. When it was proposed that an array should say how it is stored, the answer was that this belongs to each library
([748](https://github.com/data-apis/array-api/issues/748)).
"""

nbNote(&"""
**A few models, by the door of products.** Decision [0118](../../decisions/#0118-sparse-tables-come-in-by-two-products):

- **narry gets nothing.** No sparse backend, and no new request.
- **algy gets one sparse table** (rows, as in the toy), with its two products and a way in and out, and the concept of *a table that can multiply*. A table of positions, for categories, is the second one. A program can bring its own.
- **learny's models that learn by products take any table that can multiply**: linear models, naive Bayes, k-means, the main directions. The others take an ordinary table, and say so.
- **Why not all**, since most would gain: each model of the second kind is a second program to write, test on two compilers and keep in step, and we saw above what happens to its answers.
- **When**: with the first model of learny that is given texts. Nothing is built before.

The two other answers are *none* (then learny cannot learn from words, beyond a few thousand of them) and *all* (as scikit-learn, at the cost counted above).

**What would change it**: a program of ours that solves equations on a mesh would need the sparse table split in triangles. It is not planned.

**Pietro's answer**, 26 December 2026: a few, those that only multiply. It is just a start, and we should not overdo it with sparse tables. The [decision](../../decisions/#0118-sparse-tables-come-in-by-two-products) is accepted, and nothing is built until the first model of learny is given texts.
""", nkQuestion, "For Pietro: none, a few, or all?")

nbText: """
## What this changes for narry

- **Nothing in the library.** The question is answered by the libraries after it, and by a [decision](../../decisions/#0118-sparse-tables-come-in-by-two-products).
- **A rule for models that learn by products**: write them so that the table is only multiplied, and never filled, centred or copied. Then the door can be opened later by changing the types, as it was here.
- **One more reason to count into bins.** Adding at positions, which the standard lacks, is what the second of the two products does. It was already on the page [*Upstream debt*](../../upstream/), and now has this post beside it.
- **A trap of generic procedures**, `a[_, 0]` on Nim 2, is written down with a program that shows it.
"""

nbNote(&"""
All times are of the cloud's machine, one thread unless it says otherwise, and the fastest of a few rounds. The answers of each way were compared with those of the others, except for the full table of all the words, which was not made. The two crossings of narry are for Nim 2 and gcc.
The models were sorted into three by reading their code for what they do with the table, not by running it, and the counts of scikit-learn's code are of words in its text: a test that mentions sparse tables may be about something else too.
**Not checked**: `float32`; tables with many more rows; a graph of neighbours or a sparse system on narry; anything on a GPU; and systems from real meshes.
""", nkDone, "What was checked, and what was not")

nbText: """
## Sources

- scikit-learn 1.10.0 and SciPy 1.18.1, run and read: `utils/sparsefuncs.py`, `linear_model/_linear_loss.py`, `linear_model/_ridge.py`, and the models named above. scikit-learn's page on [computational performance](https://scikit-learn.org/stable/computing/computational_performance.html), and SciPy's on [sparse arrays](https://docs.scipy.org/doc/scipy-1.18.0/reference/sparse.html).
- Data: the [20 newsgroups](http://qwone.com/~jason/20Newsgroups/), collected by Ken Lang, through scikit-learn; from the UCI repository [Adult](https://archive.ics.uci.edu/dataset/2/adult) (Barry Becker and Ronny Kohavi), [Diabetes 130-US hospitals](https://archive.ics.uci.edu/dataset/296/diabetes+130-us+hospitals+for+years+1999-2008) (John Clore, Krzysztof Cios, Jon DeShazo and Beata Strack) and [handwritten digits](https://archive.ics.uci.edu/dataset/80/optical+recognition+of+handwritten+digits) (Ethem Alpaydin and Cenk Kaynak).
- The array standard's issues [748](https://github.com/data-apis/array-api/issues/748) and [840](https://github.com/data-apis/array-api/issues/840), and its [scope](https://data-apis.org/array-api/latest/purpose_and_scope.html).
- The documentation of [JAX](https://docs.jax.dev/en/latest/jax.experimental.sparse.html), [PyTorch](https://docs.pytorch.org/docs/2.15/sparse.html), [CuPy](https://docs.cupy.dev/en/latest/reference/scipy_sparse.html) and [PyData/Sparse](https://sparse.pydata.org/).
"""

nbSave
