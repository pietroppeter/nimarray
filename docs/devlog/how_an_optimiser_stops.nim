## devlog: 25 Dec 2026 V research.10 | How an optimiser stops | A fit is a walk downhill that ends when it is near enough. How L-BFGS chooses its steps, how far from the bottom scikit-learn stops, and why ours can still end in the same place to eleven digits.
## kind: research
import std/[strutils, strformat, os, json, math, sequtils]
import nimib
import ../blocks
import nimarray, nimarray/draw
import data/how_an_optimiser_stops/[walk, check, chart, app]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "how_an_optimiser_stops"
let fitsMeasured = parseJson(readFile(here / "stop.json"))["rows"].getElems
for line in readFile(here / "targets.txt").strip.splitLines: doAssert "walk: ok" in line, line

proc row(id: string): JsonNode =
  for r in fitsMeasured:
    if r["id"].getStr == id: return r
  doAssert false, "no fit " & id
proc at(r: JsonNode; tol: float; rule = "as scikit-learn"): JsonNode =
  for t in r["tols"]:
    if t["tol"].getFloat == tol and t["rule"].getStr == rule: return t
  doAssert false, "no tolerance " & $tol
proc sci(x: float): string =
  ## One digit and a power of ten; plain when it is not small.
  if x >= 0.01 or x == 0.0: return formatFloat(x, ffDecimal, if x >= 1.0: 1 else: 2)
  if x >= 0.0001: return formatFloat(x, ffDecimal, 4)
  let s = formatFloat(x, ffScientific, 0)
  let e = s.find('e')
  s[0 ..< e].strip(chars = {'.'}) & "e-" & $abs(parseInt(s[e + 1 .. ^1]))
proc machines(r: JsonNode; tol: string): float = r["machines"][tol]["apart"].getFloat
proc converged(r: JsonNode): bool = r["sklearn"]["steps"].getInt < 100

let (cancer, raw, digits, unscaled) = (row"breast cancer, scaled", row"breast cancer, raw", row"digits", row"small, unscaled")

proc part(file, first: string): string =
  ## The declaration that starts with `first`, up to the next empty line, as a fence.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(first): inc i
  doAssert i < lines.len, file & " has no line starting with " & first
  var j = i
  while j < lines.len and lines[j].len > 0: inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc pyPart(file, first: string): string =
  ## The lines of a script from the one that starts with `first` to the bracket that closes it.
  let text = readFile(here / file)
  let i = text.find(first)
  doAssert i >= 0, first
  text[i .. text.find("\n}", i) + 1]

# what the text says of the measurements
var nearest = 1e9
var tightest = 1e9
var loosest, furthest, worstMachine, worstLoops = 0.0
for r in fitsMeasured:
  if not converged(r): continue
  let s = r["sklearn"]
  let big = r["largest"].getFloat
  nearest = min(nearest, s["off"].getFloat)
  furthest = max(furthest, s["off"].getFloat)
  worstMachine = max(worstMachine, machines(r, "0.0001") / big)
  worstLoops = max(worstLoops, at(r, 1e-4)["loops"]["from_scipy"].getFloat / big)
  let loose = s["slope"].getFloat * r["reach"].getFloat / s["off"].getFloat
  tightest = min(tightest, loose)
  loosest = max(loosest, loose)
  doAssert s["off"].getFloat <= s["slope"].getFloat * r["reach"].getFloat, r["id"].getStr
  doAssert at(r, 1e-4)["loops"]["steps"].getInt == at(r, 1e-4)["scipy"]["steps"].getInt
  doAssert s["other_predictions"].getInt == 0
var sameSpot = 0
for r in fitsMeasured:
  if converged(r) and at(r, 1e-4)["halving"]["from_scipy"].getFloat / r["largest"].getFloat < 1e-12: inc sameSpot
doAssert worstMachine < 1e-8 and worstLoops < 1e-8
doAssert not converged(raw) and not converged(unscaled)

nbText: """
A regression is fitted by walking downhill. The ground is the loss, a height for every choice of the coefficients, and
the best fit is its lowest point. No formula says where that is, so an optimiser starts somewhere, takes a step down, looks again, and stops when it
is near enough.

*Near enough* is our problem. Soon we write scikit-learn's logistic regression [with nimarray](../two-ways-from-here/) and
compare the two. If both stop early, how close must they be?

Here is the walker scikit-learn uses, in a valley made to be hard. Press *walk*, then let it remember nothing and walk again:
"""

nbInteractive("valley", firstPanel(), """
**Rosenbrock's valley, seen from above.** Tap the map to start elsewhere. It is `walk.nim`, the code of this post, on nimarray in your browser.
""")

nbHowMade &"""
**The ground** is a function that Howard Rosenbrock made up in 1960 to give optimisers a hard time: `(1 - x)² + 100 (y - x²)²`. Its valley follows
the curve y = x², and its lowest point is (1, 1). A row of places and a column of places, broadcast, give the whole map in one line, and the logarithm keeps the valley
visible beside walls a thousand times higher:

{part("chart.nim", "proc ground(")}
The heights are sorted into 12 bands, and equal neighbours in a row become one piece of an SVG path. Each band is the same blue, more or less transparent.

**The walk** is the list of places the walker accepted. Each press of *one look* tells it the height and the slope at the empty square:

{part("app.nim", "proc look(")}
`app.nim` holds the buttons, and `chart.nim` draws; both are whole at the end of the page. The page compiles them with `nim js`. The function is described in
[Wikipedia](https://en.wikipedia.org/wiki/Rosenbrock_function), which names Rosenbrock's paper.
"""

nbNote(&"""
- **scikit-learn stops far from the lowest point**: its coefficients are off by {sci(nearest)} to {sci(furthest)} in the fits we tried. That is what
  its default tolerance asks for.
- **But it always stops at the same place.** On four settings of the machine, the coefficients of a fit that converged moved by less than {sci(1e-8)}.
- **SciPy's form of L-BFGS, with its Cholesky decomposition, and the textbook's take the same steps** when there are no bounds. We
  write the textbook's: it needs products of vectors and nothing else.
- **So a fit can be held to 1e-6 of scikit-learn's**, and not to the 0.01 one would expect. Our first try ended within 3e-12, on Nim, in JavaScript and on
  Nimony.
- **Only for fits that arrive.** One that runs out of steps has no answer to compare, not even with itself on another machine.
""", nkDone, "What was found")

nbText: """
## Which way: what L-BFGS remembers

At every place the walker is told two numbers: the height, and the slope in each direction (the *gradient*). Going straight down the slope is the
obvious step, and a poor one. In a narrow valley the steepest way points at the opposite wall, so the walk
goes from wall to wall and hardly along.

What helps is to know how the ground *curves*. Where the slope changes quickly, the bottom is near, so go a short way; where it changes slowly, go far.
Newton's method knows all the curves, in a matrix of *n* by *n* numbers. For the 650 coefficients of one of our fits, that is 422,500 numbers at every step.

**L-BFGS finds out by walking.** After each step it keeps two arrays:

- `s`, the step it took;
- `y`, how much the slope changed over that step.

Together they say how the ground curves in that one direction. It keeps the last ten pairs and forgets the older ones: the *L* is for
*limited memory*. The other letters are Broyden, Fletcher, Goldfarb and Shanno, whose method of 1970 keeps a whole matrix. Jorge
Nocedal showed in 1980 how to do without it, and Dong Liu and he made it the method we know in 1989.

The direction comes from two loops over the pairs. This is all of it, in nimarray:
"""

nbText: &"""
{part("walk.nim", "proc direction*")}
The first loop goes from the newest pair to the oldest, and takes out of the slope what each pair explains. The line in the middle guesses one size for all the
other directions, from the newest pair. The second loop goes back and puts in, for each pair, the step that suits its curve. With no pairs,
the direction is minus the slope: straight down.

How much is ten pairs worth? The valley above, and a fit with two columns that are nearly the same, until no slope is over 0.0001:
"""

nbCode:
  proc stepsOf(memory: int): (int, int) =
    var valley = walkFrom(asarray(@[-1.2, 1.0]), memory = memory, most = 100_000)
    while valley.why == walking:
      let (height, slopes) = valleyAt(valley.x)
      tell(valley, height, slopes)
    let twins = fits()[3]
    var fit = walkFrom(zeros(@[6]), memory = memory, most = 100_000)
    while fit.why == walking:
      let (loss, slopes) = lossAndSlope(twins, fit.x)
      tell(fit, loss, slopes)
    (valley.steps, fit.steps)

  for memory in [0, 1, 3, 10]:
    let (valley, twins) = stepsOf(memory)
    echo "remembers ", memory, ": ", valley, " steps in the valley, ", twins, " in the fit"

block:
  let (v0, t0) = stepsOf(0)
  let (v1, t1) = stepsOf(1)
  let (v10, t10) = stepsOf(10)
  doAssert v0 > 20 * v1 and t0 > 100 * t1 and t10 <= t1 and v10 <= v1

nbText: """
One remembered step is worth almost everything here. Ten is SciPy's default, and scikit-learn does not change it.

## How far: the search along a direction

The direction also comes with a length: take all of it. Usually that is right. To be safe, the walker looks at the place before it accepts it, and asks
two things:

1. **Is it low enough?** At least a thousandth of the fall that the slope promised.
2. **Is it flat enough?** The slope along the way must be less than nine tenths of what it was. If the ground still falls as steeply, the step was too short.

They are called the *Wolfe conditions*. When one fails, the walker draws a curve of the third degree through the two places it
knows and tries where that curve is lowest. The recipe is by Jorge Moré and David Thuente, and SciPy has it in a few hundred lines of C. It is fussy, and we ported it as it is.

It is seldom needed. When the ground is a bowl, the first try is nearly always taken:
"""

block:
  var table = "| Fit | Steps | Looks |\n|---|---:|---:|\n"
  for id in ["small", "larger", "breast cancer, scaled", "digits", "small, unscaled"]:
    let t = at(row(id), 1e-4)["scipy"]
    table.add &"| {id} | {t[\"steps\"].getInt} | {t[\"calls\"].getInt} |\n"
  nbText: table & "\nOne look comes before the first step, so a perfect walk has one more look than steps. The last fit was allowed more than scikit-learn's 100."

nbText: &"""
## When it stops

There are three rules, and scikit-learn chooses the numbers:

| Rule | scikit-learn's number | SciPy's own |
|---|---|---|
| **The slope is small**: no component of the gradient is over `tol` | 0.0001 | 0.00001 |
| **The loss stands still**: one step made it fall by less than this part of it (or of 1, when it is under 1) | 64 times the spacing of floats at 1, 1.4e-14 | 2.2e-9 |
| **Out of steps** | 100 | 15,000 |

The first two mean success; the third gives a warning. Christian Lorentzen chose these numbers for scikit-learn 1.4, in 2023, in a change that did one thing more: the loss
became a *mean* over the rows. Before, it was a sum, so its slope grew with the data, and the same `tol` asked more of a large table than of a small one.

Neither rule says how far the bottom is. **A small slope means near only if the ground is curved.** Compare a cup and a plate: at the edge of a plate the slope is
already tiny. Near the lowest point, roughly:

> distance = slope ÷ curvature

With many coefficients the curvature is a matrix, and dividing is multiplying by its inverse. The largest row of that inverse, added up without signs, says how far a coefficient can be
when no slope is over 1. We call it the **reach** of a fit:

- a cup: the fit *small* has reach {int(round(row"small"["reach"].getFloat))}. A slope of 0.0001 means a coefficient is off by {sci(1e-4 * row"small"["reach"].getFloat)} at most;
- a plate: with two columns nearly the same, the reach is {insertSep($int(round(row"small, twin columns"["reach"].getFloat)), ',')}. One coefficient can grow and the other shrink, and the loss hardly notices.

Here is what `tol` buys on the breast cancer data of scikit-learn, 569 rows and 30 columns, scaled:
"""

block:
  var table = "| `tol` | Steps | Stopped by | Off by |\n|---|---:|---|---:|\n"
  for (tol, name) in {1e-2: "0.01", 1e-4: "**0.0001**, the default", 1e-6: "0.000001", 1e-8: "0.00000001", 0.0: "0"}:
    let s = at(cancer, tol)["scipy"]
    table.add &"| {name} | {s[\"steps\"].getInt} | the {s[\"why\"].getStr} | {sci(s[\"off\"].getFloat)} |\n"
  let floorOff = at(cancer, 0.0)["scipy"]["off"].getFloat
  doAssert floorOff > 1e-7 and at(cancer, 0.0)["scipy"]["why"].getStr == "loss"
  nbText: &"""
{table}
*Off by* is the largest distance of a coefficient from the lowest point, which we found with Newton's method and 80-bit floats. The
largest coefficient is {cancer["largest"].getFloat:.1f}.

The last line is a floor. The bottom of a bowl is so flat that a coefficient can be off by {sci(floorOff)} while the loss, in 64-bit floats, no longer shows it. So a fit
is never as exact as its numbers look: about half their digits are real.

## SciPy's Cholesky, and why we leave it

[The plan of this phase](../two-ways-from-here/) had a fact against it. SciPy's optimiser, L-BFGS-**B**, solves small systems with a Cholesky decomposition, and nimarray has none.

The last *B* is for *bounds*: a coefficient may be kept, say, above zero. With bounds the walker must know the curvature restricted to the coefficients that are still free, and the two loops cannot
give that. So its authors wrote the same memory as one small matrix, 20 by 20 for ten pairs, which can be restricted and then solved.

**Without bounds the two forms are the same formula.** The paper that introduced the small matrix, by Richard Byrd, Jorge Nocedal and Robert Schnabel, says that for problems without bounds the
two are "equally efficient", and that it knows no better way than the two loops. scikit-learn's logistic regression has no bounds. In SciPy's C code the part that
looks for the bounds is then skipped after the first step, but the small matrix is still built and decomposed.

The same formula is not yet the same floats, so we tried. We wrote the two loops in NumPy, gave them SciPy's search and rules, and walked beside SciPy on nine fits. On breast cancer, after
{at(cancer, 1e-4)["scipy"]["steps"].getInt} steps, they are {sci(at(cancer, 1e-4)["loops"]["from_scipy"].getFloat)} apart.

## What moves the answer, and what does not

Three distances for each fit, all at scikit-learn's defaults:
"""

block:
  var list: seq[Dots]
  for r in fitsMeasured:
    let big = r["largest"].getFloat
    let mine = if converged(r): at(r, 1e-4)["loops"]["from_scipy"].getFloat / big else: -1.0
    list.add Dots(name: r["id"].getStr & (if converged(r): "" else: " (out of steps)"),
                  values: @[r["sklearn"]["off"].getFloat / big, machines(r, "0.0001") / big] & (if mine >= 0.0: @[mine] else: @[]))
  nbSvg(distanceChart(list, @["from scikit-learn's answer to the lowest point", "between scikit-learn's answers on four settings", "from SciPy's answer to the two loops'"], 1e-6,
    "largest difference, as a part of the largest coefficient", "For nine fits: the distance to the lowest point, between settings of the machine, and between SciPy's form and the two loops"),
    "**Far from the bottom, and always at the same place.** Left is closer. The dashed line is 1e-6, the bound we propose. The third square is missing where the fit ran out of steps.")

nbHowMade &"""
The numbers are in `stop.json`, written by `stop.py`: it fits the nine data sets with scikit-learn in four processes, each with other settings of the
environment, and finds the lowest points with Newton's method (`lowest`, in `fits.py`). The settings are these:

```python
{pyPart("stop.py", "machines = {")}
```

[`NPY_DISABLE_CPU_FEATURES`](https://numpy.org/doc/stable/reference/simd/build-options.html) is NumPy's, and `OPENBLAS_CORETYPE` belongs to OpenBLAS, the library that multiplies the matrices.

Each distance is divided by the largest coefficient of its fit, and placed by its logarithm: `distanceChart`, in `chart.nim`. A distance under 1e-16 is drawn at the left edge.
"""

nbText: &"""
The four settings are one processor pretending: as it is, without its AVX-512 instructions, without AVX2 too, and with one thread. They change the order in which a matrix product
adds, and so its last bits. We had only this processor; an ARM one was not tried.

**Why does a rough answer repeat so well?** Stopping early is not noise. Every step is computed from the ones before, by the same arithmetic. A difference of one bit at the start stays small as long as the walk is
short, and the rule stops both walks at the same step. The default tolerance even helps: it ends the walk before the differences can grow.

They do grow. Ask *digits* (1797 rows, 64 columns, 10 classes) for a `tol` of 0.00000001, and the four settings take {digits["machines"]["1e-08"]["steps"].getElems.mapIt($it.getInt).join(", ")} steps and end
{sci(machines(digits, "1e-08"))} apart. That is as far as each is from the lowest point, {sci(at(digits, 1e-8)["scipy"]["off"].getFloat)}. A long walk can be compared with the lowest
point, and no longer with another walk.

### The fits that do not arrive

Two fits ran out of steps. Both have columns of very different sizes. Breast cancer *raw*, as it was measured, has areas in the thousands beside
fractions near 0.01. After 100 steps scikit-learn warns, and its coefficients are off by {int(round(raw["sklearn"]["off"].getFloat))}, where the largest should be {int(round(raw["largest"].getFloat))}. For
{raw["sklearn"]["other_predictions"].getInt} of its 569 rows it predicts another class than the lowest point does. In every fit that arrived, that number is 0.

There, the four settings are already {sci(machines(raw, "0.0001"))} apart. Nothing can be compared with such an answer. The warning is right, and so is its advice: scale the columns.

### Another optimiser

What if we copied the two loops and not the search? We tried the simplest one: halve the step until it is low enough. On {sameSpot} of the seven fits that arrive it ends in the same place, since every first try is taken and the search has nothing to say. On *digits* it ends
{sci(at(digits, 1e-4)["halving"]["from_scipy"].getFloat)} away: as right as scikit-learn, and somewhere else. A test could not tell it from a mistake.

So **we copy SciPy's choices, all of them**. It is not that they are the best. With them, a difference from scikit-learn means a bug.

## How a fit is compared

This is [decision 0069](../../decisions/):

1. **First the loss and its gradient at one given point.** No walk, so almost no tolerance. A mistake in the formula shows here.
2. **Then the walk, with scikit-learn's own answer**: as many steps, give or take one, and coefficients within 1e-6 of the largest. For fits that arrive within 100 steps.
3. **Then the place, with the lowest point**: no further than twice the slope where it stopped times the reach. This holds for any optimiser, so it still stands on the day SciPy changes its walk.
4. **A fit that runs out of steps** is only asked to run out in the original too.

In the measurements the first number has room: the worst we saw between two settings was {sci(worstMachine)}, and between two forms {sci(worstLoops)}. The third is loose, from {tightest:.1f} to
{insertSep($int(round(loosest)), ',')} times the real distance, but it needs nobody else's steps.
"""

nbNote("""
We propose **1e-6** for "the same coefficients as scikit-learn". It is hundreds of times what we measured, and still a hundred times stricter than the nearest that scikit-learn's own answers come to the lowest
point. The other way is to compare only predictions or the loss. That is what a user cares about, but it would pass almost any optimiser, a wrong one included.

**Pietro's answer**, 25 December 2026: yes, that is the line for "the same fit". It is in [decision 0069](../../decisions/), and
the step *A logistic regression, in scikit-learn's style*, on the [roadmap](../../roadmap/), is held to it.
""", nkQuestion, "For Pietro: is 1e-6 the right line?")

nbText: &"""
## Tried with nimarray

A form that works in NumPy could still fail in ours, so we wrote it: `walk.nim`, {readFile(here / "walk.nim").countLines} lines, and `search.nim`, the port of the search. It never calls the function. It says where
to look and is told what is there:

{part("check.nim", "proc fit*")}
SciPy's code works the same way, and its Fortran ancestor did: its authors called it *reverse communication*. We took it for other reasons. There is no procedure to pass around, which
differs between Nim 2 and Nimony once it can fail. And a page can draw each step, as the valley above does.

It fits six of the nine data sets, at two tolerances, and walks down the valley beside SciPy. *Apart* is the largest difference from scikit-learn's coefficients:
"""

block:
  var table = "| Fit | `tol` | Steps | scikit-learn's | Apart |\n|---|---|---:|---:|---:|\n"
  for r in compare():
    let name = r.name & (if r.why == Why.steps: " (out of steps)" else: "")
    table.add &"| {name} | {sci(r.tol)} | {r.steps} | {r.theirs} | {sci(r.apart)} |\n"
    doAssert r.steps == r.theirs and (r.why == Why.steps or r.apart < 3e-12)
  nbText: table

nbText: "The check that every target runs, run here on Nim:"

nbCode:
  echo checkWalk(aloud = false)

nbText: """
All three targets print `ok`, with the same number of steps, and the worst of the three is 2e-12 from scikit-learn. (In the fit that runs out of steps, *unscaled*, it
is 2e-6, as the rule expects.) The logistic regression with three classes is among them.

What the library lacked, or made awkward:

- **The product of two vectors is an array.** `a ∙ b` has no axes, and the search works with plain floats, so there is a `dot` of our own that is `toFloat(a ∙ b)`. It is used nine times in a hundred lines.
- **There is no norm.** `sqrt(d ∙ d)` does it; `vectorNorm` comes with linear algebra.
- **A number at the end of an array** (the slope of the intercept) has to be reshaped before `concat` takes it.

None of these stops the step that builds the optimiser.

## What was checked, and what was not

- Nine fits: six on data made from a seed, three on data that comes with scikit-learn. All are logistic regressions with a ridge penalty or nearly none. No sample weights, no sparse data, no fit without
  any penalty.
- One processor, an Intel Xeon, on Linux. The four settings change its instructions, not the processor.
- The three data sets that come with scikit-learn were fitted only from NumPy: nimarray has not seen them.
- Nocedal's paper of 1980 was not read: what we say of it is from the paper of 1989.
- The bound with the reach is exact only near the lowest point. It held in all seven fits that arrived.

## What this changes for nimarray

- The step *An optimiser*, on the [roadmap](../../roadmap/), knows what to write: the two loops, SciPy's search and rules, no bounds, asked and told. `walk.nim` and `search.nim` are its first draft.
- The files of answers from scikit-learn keep the lowest point and the reach of each fit beside its coefficients, and why it stopped.
- [Decision 0069](../../decisions/) says how a fit is compared.
- nimarray needs no Cholesky decomposition for this phase.

## Sources

- SciPy 1.18.1, [`lbfgsb.c`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/optimize/src/lbfgsb.c) and [`_lbfgsb_py.py`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/optimize/_lbfgsb_py.py), read.
- scikit-learn 1.10.0, [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_logistic.py), and the change of 2023,
  [*scaling of LogisticRegression loss as 1/n*](https://github.com/scikit-learn/scikit-learn/pull/26721), by Christian Lorentzen.
- Dong C. Liu and Jorge Nocedal, [*On the limited memory BFGS method for large scale optimization*](https://users.iems.northwestern.edu/~nocedal/PDFfiles/limited-memory.pdf), Mathematical Programming 45, 1989.
- Richard H. Byrd, Jorge Nocedal and Robert B. Schnabel, [*Representations of quasi-Newton matrices and their use in limited memory methods*](https://users.iems.northwestern.edu/~nocedal/PDFfiles/representations.pdf), 1994, revised in 1996, quoted.
- Richard H. Byrd, Peihuang Lu, Jorge Nocedal and Ciyou Zhu, [*A limited memory algorithm for bound constrained optimization*](https://users.iems.northwestern.edu/~nocedal/PDFfiles/limited.pdf), 1994, and the
  [user's guide of L-BFGS-B](https://users.iems.northwestern.edu/~nocedal/PDFfiles/lbfgsb.pdf), for the bounds and the reverse communication.
- Jorge J. Moré and David J. Thuente, *Line search algorithms with guaranteed sufficient decrease*, ACM Transactions on Mathematical Software 20(3), 1994.
- The measurements are `stop.py`, with the data and the two optimisers in `fits.py`; the answers nimarray is compared with are from `expected.py`. All are in the fold below.
"""

nbAppScript "data/how_an_optimiser_stops/app.nim"

nbSave
