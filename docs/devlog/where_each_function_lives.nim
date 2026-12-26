## devlog: 26 Dec 2026 11:30 research.21 | Where each function lives | SciPy and NumPy both solve equations, SciPy and scikit-learn both find clusters. Every public name of the three was listed, the doubles compared, and each given one home for the libraries that come after narry.
## kind: research
import std/[json, os, strformat, strutils, math, algorithm]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "where_each_function_lives"
let homes = parseFile(here / "homes.json")
let same = parseFile(here / "same.json")

const places = ["narry", "algy", "learny", "nowhere"]
proc named(row: JsonNode; home: string): int = row["homes"]{home}.getInt
proc total(library, home: string): int =
  for row in homes[library]: result += named(row, home)
proc total(library: string): int =
  for home in places: result += total(library, home)
proc part(library, name: string): JsonNode =
  for row in homes[library]:
    if row["part"].getStr == name: return row
  doAssert false, name
proc thousands(n: int): string = insertSep($n, ',')

# what outside.nim printed, in milliseconds
proc ours(name: string): float =
  for line in readFile(here / "outside.txt").splitLines:
    if line.startsWith(name & " ") and line[name.len + 1] in {'0'..'9'}: return parseFloat(line[name.len + 1 .. ^1])
  doAssert false, name
proc numpys(name: string): float = same["numpy_ms"][name].getFloat
proc ratio(x: float): string = (if x >= 10: wholeNumber(round(x)) else: formatFloat(x, ffDecimal, 1))
proc ms(x: float): string = formatFloat(x, ffDecimal, 2)

# the doubles of NumPy and SciPy that do not agree when called with nothing but the table
var agree, differ: seq[string]
for name, apart in same["linalg"]:
  if apart.kind == JString or apart.getFloat > 1e-10: differ.add name else: agree.add name
doAssert differ == @["cholesky", "qr"]
for name, apart in same["fft"]: doAssert apart.getFloat < 1e-10
var worst = 0.0
for name, apart in same["pairs"]: worst = max(worst, apart.getFloat)
doAssert worst < 1e-12

let distance = same["distance"]
let linalgTwice = homes["linalg_numpy_scipy"].len
let fftTwice = homes["fft_numpy_scipy"].len
let clusterNames = named(part("scipy", "cluster.hierarchy"), "learny") + named(part("scipy", "cluster.vq"), "learny")

nbText: &"""
Pietro noticed that SciPy has linear algebra and Fourier transforms, which narry has too, and clustering, which scikit-learn has too. Our own libraries, he said, should avoid duplicates as much as possible, so we should
think about where to put things. Two libraries are to come after narry: ours after SciPy and ours after scikit-learn. Here they have the working names **algy** and **learny**, which are not final. Neither exists yet, so this is the cheap moment to decide.

- **The doubles are mostly the same function.** NumPy and SciPy share {linalgTwice} names of linear algebra and {fftTwice} of Fourier transforms. Called with their defaults, all agree to the last digits except {differ.len}: `cholesky` gives the lower triangle in one and the upper in the other, and `qr` a small table or a full one.
- **One double gives a wrong number.** For two points 5 centimetres apart on a map in metres, SciPy says {distance["scipy"].getFloat:.3f} and scikit-learn {distance["scikit-learn"].getFloat:.3f}. A second copy is a second answer.
- **A home can be found with four questions**, and all {thousands(total("scipy") + total("scikit_learn"))} public names of SciPy and scikit-learn go through them. Of SciPy's {thousands(total("scipy"))}, {total("scipy", "narry")} go to narry, {thousands(total("scipy", "algy"))} to algy, {total("scipy", "learny")} to learny, and {total("scipy", "nowhere")} are left out.
- **The first proposal holds, with one correction.** Clustering goes to learny, all of it. But LU, which was going to algy, belongs in narry when somebody needs it: written outside it is {ratio(ours("lu") / ours("lu inside"))} times slower than the one `solve` already has inside.
- **Nim can have one home and two doors.** A module of algy can hand on narry's `solve` as it is, so a reader who looks for it where SciPy has it finds it. It was tried on the three targets.

## Why there are two of so many

**NumPy and SciPy.** NumPy is the small library everybody installs. LAPACK, the Fortran library that solves equations, is something NumPy can be built without, so it has a few functions and its own way to do them. SciPy always has LAPACK, and has them all.
SciPy's guide [still says so](https://docs.scipy.org/doc/scipy/tutorial/linalg.html): `scipy.linalg` *contains all the functions in* `numpy.linalg`, *plus some other more advanced ones*, and *is always compiled with BLAS/LAPACK support, while for NumPy this is optional*.
Its developers would like fewer: *Reduce duplication of functions with* `numpy.linalg` is on [SciPy's roadmap](https://docs.scipy.org/doc/scipy/dev/roadmap-detailed.html).

**SciPy and scikit-learn.** SciPy's k-means groups points around a few centres, and so does scikit-learn's. SciPy's own documentation of `kmeans` sends the reader away: *For more functionalities or optimal performance, you can use* `sklearn.cluster.KMeans`.
For clusters inside clusters (a tree of merges, called hierarchical clustering) scikit-learn calls SciPy's, unless it is told which points are neighbours.

None of these reasons is ours. narry has its linear algebra in plain Nim, in one place, and nobody has to be kept compatible with.

## The doubles, compared

Each pair was called on the same numbers, with the defaults. *The same* means that the two answers differ by less than one part in a million million.
"""

type Pair = object
  what, names, verdict: string
let pairs = @[
  Pair(what: "Solve, invert, decompose", names: "`numpy.linalg` and `scipy.linalg`", verdict: &"the same for {agree.len} names of {agree.len + differ.len}; `cholesky` and `qr` have other defaults"),
  Pair(what: "Fourier transforms", names: "`numpy.fft` and `scipy.fft`", verdict: "the same"),
  Pair(what: "The tree of clusters", names: "`hierarchy.ward`, `linkage` and `ward_tree`, `linkage_tree`", verdict: "the same: scikit-learn calls SciPy"),
  Pair(what: "k-means", names: "`vq.kmeans2` and `KMeans`", verdict: &"another method: `kmeans2` stops after 10 rounds. The best grouping was found from {same[\"kmeans\"][\"kmeans2\"].getInt} starts in 100, and from {same[\"kmeans\"][\"KMeans\"].getInt}"),
  Pair(what: "Distances between rows", names: "`distance.cdist` and `euclidean_distances`", verdict: "another formula, faster and less exact: see below"),
  Pair(what: "Take the mean away, divide by the spread", names: "`stats.zscore` and `preprocessing.scale`", verdict: "the same"),
  Pair(what: "Do the groups differ? (ANOVA)", names: "`stats.f_oneway` and `f_oneway`", verdict: "the same"),
  Pair(what: "The closest line that never goes down", names: "`optimize.isotonic_regression` and `isotonic_regression`", verdict: "the same: scikit-learn calls SciPy"),
  Pair(what: "Numbers into shares", names: "`special.softmax` and `extmath.softmax`", verdict: "the same"),
  Pair(what: "The area under a curve", names: "`integrate.trapezoid` and `metrics.auc`", verdict: "the same"),
  Pair(what: "How columns move together", names: "`numpy.cov` and `empirical_covariance`", verdict: "the same"),
  Pair(what: "A smooth curve through a histogram", names: "`stats.gaussian_kde` and `KernelDensity`", verdict: "the same, for the same width"),
]
let doubles = tabella(pairs, rownameCol = "what"):
  tabHeader "Twelve doubles", "the same question, asked to two libraries"
  colsLabel:
    names: "One, and the other"
    verdict: "Their answers"
  fmtMarkdown(["names", "verdict"])
  colsWidth {"what": "26%", "names": "42%", "verdict": "32%"}
  optCssTheme()
nbTable doubles

nbText: &"""
### The one that is wrong

The distance between two points is: subtract, square, add, take the root. scikit-learn opens the square instead, `x² - 2xy + y²`, because `xy` for all the rows at once is one matrix product, the fastest thing a computer does. For 2,000 rows by 2,000, of 50 columns, it took
{ms(distance["ms"]["scikit-learn"].getFloat)} milliseconds where SciPy took {ms(distance["ms"]["scipy"].getFloat)}.

But when the points are near each other and far from zero, the three terms are huge and almost cancel, and what is left is their rounding. Here is that formula on a map whose coordinates are metres:
"""

nbCode:
  import narry
  let p = asarray([500000.12, 5030000.34])
  let q = asarray([500000.15, 5030000.38])
  echo "subtract first: ", sqrt(sum((p - q) ^ 2.0))
  echo "open the square: ", sqrt(sum(p * p) - 2.0 * sum(p * q) + sum(q * q))

nbText: &"""
The true distance is {distance["exact"].getFloat:.3f}. The second line is wrong in another way than scikit-learn's answer, because what is left is only roundings, and they fall differently. scikit-learn knows about it (its documentation warns that the formula *is not the most precise*), and for most tables the loss does not matter. The lesson is about copies: with two functions for one question, which answer one gets depends on the door one came through.
With one, the fast formula is a choice the caller makes, written in the call.

## Four questions

Ask them in this order. The first *yes* is the home.
"""

nbMermaid("""
flowchart TD
  A[A function] --> B{Does the array standard name it?}
  B -- yes --> N[narry]
  B -- no --> C{Is it much slower written outside narry, and does somebody call it?}
  C -- yes --> N
  C -- no --> D{Does it learn from a table of samples?}
  D -- yes --> L[learny]
  D -- no --> E{Does SciPy still want it?}
  E -- yes --> G[algy]
  E -- no --> X[left out]
""", "The four questions. **algy** and **learny** are working names.")

nbText: &"""
And one rule for the direction: **learny may use algy and narry, algy may use narry, and nothing looks up.** So what both need goes down to algy, and never sideways into a copy.

### Does the standard name it?

Then it is narry's, and is there already: `solve`, `svd`, `eigh`, the 14 transforms. When SciPy's version does more, the extra gets its own function, or the same name with another argument. SciPy's `eigh(a, b)` takes a second table; algy's would be only that case, and would call narry's `eigh(a)` for the rest.

### Is it much slower outside?

This is the question that decision [0111](../../decisions/#0111-solving-with-a-triangle-joins-the-library) already answered twice: `solveTriangular` came into the library, because outside it takes a step of small arrays for each unknown, and `lstsq` stayed out, because it is one call of `svd`. The same can be asked, with a clock,
of what NumPy has and the standard does not. Each was written here with what a program can call:
"""

type Slow = object
  what: string
  outside, theirs, times: float
  home: string
var slow: seq[Slow]
for (name, what, home) in [("bincount", "`bincount`: add up weights by bin, 100,000 numbers", "narry"), ("median", "`median` of 100,000 numbers", "narry"), ("lu", "`lu_factor` of a table of 200 by 200", "narry"),
                           ("cov", "`cov` of 2,000 rows and 50 columns", "algy")]:
  slow.add Slow(what: what, outside: ours(name), theirs: numpys(name), times: ours(name) / numpys(name), home: home)
let slowTable = tabella(slow, rownameCol = "what"):
  tabHeader "Written outside narry", "milliseconds, the fastest of seven, one thread"
  colsLabel:
    outside: "With narry's functions"
    theirs: "NumPy, SciPy"
    times: "Times slower"
    home: "Home"
  fmtMarkdown(["what"])
  fmtNumber(["outside", "theirs"], decimals = 2)
  fmtNumber("times", decimals = 1)
  optCssTheme()
nbTable slowTable

nbText: &"""
`cov` is a matrix product with the means taken away, and loses nothing outside. `bincount` has to sort, because no function of the standard adds into bins, and `median` has to sort everything to find the middle. LU is already inside narry, where `solve` uses it and throws it away: there the same table takes {ms(ours("lu inside"))} milliseconds.

*And does somebody call it* keeps narry small. scikit-learn calls `bincount` in about sixty places ([Upstream debt](../../upstream/) has the list of such functions), so it comes when the first model needs it. Until then nothing is added.

### Does it learn from samples?

A table whose rows are samples goes in, and what comes out was learnt from them: groups, a curve, a model that answers for new rows. That is learny, and so are **all of SciPy's clusters, {clusterNames} names**, with the tools for the tree of merges that scikit-learn does not have (cut it, draw it, compare two).
It costs SciPy nothing: no other part of SciPy's Python code calls its clusters. `gaussian_kde` moves for the same reason, since `KernelDensity` gives the same numbers.

A test of statistics looks at samples too, but it answers a question about them and is done; so do a distance and a mean. Those are algy's.

### Does SciPy still want it?

{total("scipy", "nowhere")} names are not worth carrying. `fftpack` is what `fft` replaced, `odr` is to be removed from SciPy, `stats.mstats` is for tables with masks, which narry does not have (decision 0057), and {homes["legacy"].getInt} more SciPy itself calls legacy.

## Every part of SciPy
"""

type PartRow = object
  part: string
  narry, algy, learny, out0: int
var rows: seq[PartRow]
for row in homes["scipy"]:
  rows.add PartRow(part: "`" & row["part"].getStr & "`", narry: named(row, "narry"), algy: named(row, "algy"), learny: named(row, "learny"), out0: named(row, "nowhere"))
let partsTable = tabella(rows, rownameCol = "part"):
  tabHeader "SciPy's public names, by home", "SciPy 1.18.1"
  colsLabel:
    out0: "left out"
  fmtMarkdown(["part"])
  subZero(["narry", "algy", "learny", "out0"], zeroText = "·")
  optCssTheme()

nbText: &"""
Most of it is simply algy's: nobody else has optimisers, splines, filters or distributions. Only `linalg`, `fft` and `cluster` move much, with a few names of `special` and `stats`.
"""
nbFold "The table, part by part":
  nbTable partsTable

nbText: &"""
Of the {total("scipy", "narry")} names that go to narry, four are not there yet: the three of LU, and `quantile`. The others are, some spelled another way: `fft2` is `fftn` with two axes, and `norm` is `vectorNorm` or `matrixNorm`.

## Every part of scikit-learn

`scikit-learn` lists {total("scikit_learn")} public functions and classes. {total("scikit_learn", "learny")} stay with learny, {total("scikit_learn", "nowhere")} are its own tools (checks, settings, helpers), and **{total("scikit_learn", "algy")} go down to algy**, because they are not about learning:
"""

var down = "| | From scikit-learn | In algy |\n| --- | --- | --- |\n"
proc listed(key: string): string =
  for i, n in homes["moved"][key].getElems: result.add (if i > 0: ", " else: "") & "`" & n.getStr & "`"
down.add "| Distances | " & listed("distances") & " | one function with the name of the distance, which subtracts first |\n"
down.add "| One function, twice | " & listed("one function, twice") & " | SciPy's name for each, and `cov` |\n"
down.add "| The first directions of a large table | " & listed("a large table's first directions") & " | beside SciPy's `svds`, which answers the same question |\n"
nbText: down

nbText: """
Three more doubles are not in that list, because scikit-learn does not count them as functions:

- **Trees that find neighbours** (`KDTree` in both, `BallTree` in scikit-learn only): in algy, and learny's neighbours stand on them.
- **Newton's method with conjugate gradients.** scikit-learn has an adapted version of SciPy's, in which one call gives the value, the slopes and the curvature together; where a call is dear, that is much faster, [its code says](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/utils/optimize.py). Our optimiser never
  calls the function: it is *told* the value and the slopes ([*An optimiser beside SciPy's*](../an-optimiser-beside-scipys/)). So the reason for a copy is gone, and one in algy is enough.
- **Special functions** (`expit`, `logsumexp`): scikit-learn has its own for arrays that are not NumPy's. In algy they work on every backend, as the ones of `examples/scipy/special.nim` do today.

scikit-learn's largest debt to SciPy is another: tables that are nearly all zeros (`scipy.sparse`), two thirds of all its mentions of SciPy. They are algy's, and learny will wait for them.

## One home, two doors

The cost of one home is that a Python user does not find a function where they expect it. Nim has an answer that Python lacks: a module can **export** what it imports. It is not a copy and not a wrapper: it is the same procedure under a second address. Here is a sketch of algy's linear algebra, whole:
"""

nbText: "```nim\n" & readFile(here / "doors" / "algy" / "linalg.nim").strip & "\n```"

nbText: """
And a program that imports all three at once, with a small k-means of learny that uses algy's distance:
"""
nbText: "```nim\n" & readFile(here / "doors" / "use.nim").strip & "\n```"

let printed = readFile(here / "doors" / "nim.txt")
for other in ["js.txt", "nimony.txt"]: doAssert readFile(here / "doors" / other) == printed, other
nbText: "It prints the same on Nim 2, on Nimony and in JavaScript:\n\n```text\n" & printed.strip & "\n```"

nbText: """
`solve` arrives twice, from narry and from algy, and no compiler finds it ambiguous, because it is one procedure. `eigh` arrives with one table from narry and with two from algy, and the call says which.

**SciPy had such a door, and closed it.** `scipy.diag` was NumPy's `diag`, and hundreds of others too: since SciPy 1.4 they are [deprecated](https://docs.scipy.org/doc/scipy/release/1.4.0-notes.html), to be removed in 2.0. That door had two faults. It stood at the front of the library and led to everything,
and some of it was *not* the same: after NumPy's functions it took those of `numpy.lib.scimath` ([the list, in the proposal to remove it](https://www.python.org/pipermail/scipy-dev/2019-June/023553.html)), whose `sqrt(-1)` is a complex number. So ours is narrower: only in the module of the subject (`algy/linalg`, `algy/fft`), and only the very same procedures.

The door cannot open upwards: algy does not know learny, so whoever looks for `linkage` in algy does not find it. For that there is a table, *Where is it?*, in each library's guide, made from the data of this post.
"""

nbNote("""
**The proposal**, decision [0114](../../decisions/#0114-every-function-has-one-home): the four questions, the direction, and the doors. Two things in it could have gone the other way:

- **Clusters leave SciPy.** Somebody who wants a tree of merges and no machine learning imports learny. It costs a line, not a larger program: Nim compiles only what is called.
- **narry grows a little beyond the standard**, by what is slow outside and called by somebody. The other way is a fourth library between narry and algy, as Python has: [array-api-extra](https://github.com/data-apis/array-api-extra), which SciPy and scikit-learn both carry a copy of. It cannot make a loop fast, since it sees only what a user sees.
""", nkQuestion, "For Pietro: one home for each function?")

nbText: """
## What this changes for narry

- **Nothing moves today.** The examples already follow the rule: `examples/scikit_learn/` uses `examples/scipy/`, and neither is used by the library. The one double, the plain `solveTriangular` of `examples/scipy/linalg.nim`, is there to test the fast one.
- **LU, `bincount` and a median are the next candidates for narry**, each when its first caller arrives.
- **A new example asks the four questions first**: a line in the rules for agents.
- algy should not name a module `linalg` without thinking: narry has one, and on Nimony `linalg.solve` is then ambiguous. The program above imports it under another name.
"""

nbNote("""
The twelve doubles were run on one small table each (wine from scikit-learn, or random numbers), at the pinned versions, with their defaults. The names were listed by a program; their homes were given part by part and by hand for the exceptions, not by reading all of the functions.
The four functions written outside narry were timed on the cloud's machine, on Nim 2 only. **Not checked**: whether other parts of SciPy hide a function that is slow outside narry, which shows only when it is written; and doubles that have different names in both libraries beyond the ones listed here.
""", nkDone, "What was checked, and what was not")

nbText: """
## Sources

- NumPy 2.5.5, SciPy 1.18.1 and scikit-learn 1.10.0, installed and run. Their Python code was read by a program for who calls what, and by eye where a double is described here: SciPy's `cluster/vq`, scikit-learn's `cluster/_agglomerative.py`, `utils/optimize.py`, `isotonic.py` and `feature_selection/_univariate_selection.py`.
- SciPy's documentation: [linear algebra](https://docs.scipy.org/doc/scipy/tutorial/linalg.html), the [detailed roadmap](https://docs.scipy.org/doc/scipy/dev/roadmap-detailed.html), the [notes of version 1.4](https://docs.scipy.org/doc/scipy/release/1.4.0-notes.html).
- Eric Larson and Ralf Gommers on SciPy's mailing list, [June 2019](https://www.python.org/pipermail/scipy-dev/2019-June/023553.html), on NumPy's functions in SciPy.
- [array-api-extra](https://github.com/data-apis/array-api-extra), read in the copy that SciPy carries.
"""

nbSave
