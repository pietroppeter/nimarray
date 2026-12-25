## devlog: 25 Dec 2026 AC | An optimiser beside SciPy's | L-BFGS, written with nimarray, looks where SciPy's looks, as many times, until the end. Except in one kind of place, where SciPy stops halfway and calls it a success.
## kind: build
import std/[strutils, strformat, os, json, math, tables]
import nimib
import ../blocks
import nimarray
import ../../examples/scipy/optimize
import ../../tests/answers
import ../../tools/referee
import ../../reference/scipy/optimize as scipys
import ../../reference/scikit_learn/logistic_regression
import data/an_optimiser_beside_scipys/pictures

nbInit
nb.usePost()
nb.builtWith("examples/scipy/optimize.nim", "The optimiser, whole.")
nb.builtWith("examples/scipy/search.nim", "The search along a direction: a port of SciPy's C.")
nb.builtWith("tests/test_optimize.nim", "The test beside SciPy and scikit-learn, on the three targets.")
nb.builtWith("tests/answers.nim", "The functions and the fits that the test and this page share.")
nb.builtWith("reference/scipy/optimize.nim", "SciPy's answers.")
nb.builtWith("tools/fits.py", "The script that asks SciPy.")

let here = docsDir / "devlog" / "data" / "an_optimiser_beside_scipys"
let told = parseJson(readFile(here / "no_number.json"))

proc speed(file: string): Table[string, float] =
  for line in readFile(here / file).strip.splitLines:
    let cells = line.split("|")
    result[cells[0].strip & " " & cells[1].strip] = parseFloat(cells[2].strip)
let onC = speed("speed_c.txt")
let onJs = speed("speed_js.txt")
let ofScipy = speed("speed_scipy.txt")

proc sci(x: float): string =
  if x == 0.0: return "0"
  if x >= 0.0001: return formatFloat(x, ffDecimal, 4)
  let s = formatFloat(x, ffScientific, 0)
  let e = s.find('e')
  s[0 ..< e].strip(chars = {'.'}) & "e-" & $abs(parseInt(s[e + 1 .. ^1]))

let descents = parseReference(optimizeCases)
let regressions = parseReference(logisticRegressionCases)
proc caseOf(label: string): RefCase =
  for c in descents.cases:
    if c.label == label: return c
  doAssert false, label

type Fitted = object
  name: string
  steps, theirs: int
  apart, off: float
var fitted: seq[Fitted]
var worstFit = 0.0
for c in regressions.cases:
  let (w, fit) = fitOf(c, 1e-4, arg(c, "maxSteps").intValue, bkCpu)
  let apart = number(max(abs(fit - withIntercept(c, "coef", "intercept", bkCpu))))
  worstFit = max(worstFit, apart)
  fitted.add Fitted(name: c.label.replace("-", " "), steps: w.nit, theirs: int(answer(c, "steps").i[0]), apart: apart,
                    off: number(max(abs(fit - withIntercept(c, "lowestCoef", "lowestIntercept", bkCpu)))))
doAssert worstFit < 1e-12

var searches = 0
var looksOfSearches = 0
for c in descents.cases:
  if c.function == "search":
    inc searches
    looksOfSearches += answer(c, "looks").f.len - 1

nbText: """
A regression is fitted by an optimiser: it looks at a place, is told the height and the slope there, and chooses where to look next, until it is near the lowest
point. scikit-learn borrows SciPy's, which is called L-BFGS-B. This is ours, on nimarray:
"""

nbCode:
  proc valley(x: Array): (float, Array) =
    ## Rosenbrock's: a curved valley whose lowest point is (1, 1).
    let (a, b) = (toFloat(x[0]), toFloat(x[1]))
    let off = b - a * a
    result = ((1 - a) * (1 - a) + 100 * off * off,
              asarray(@[-2 * (1 - a) - 400 * a * off, 200 * off]))

  var w = lbfgs(asarray(@[-1.2, 1.0]))
  while w.why == walking:
    let (value, slopes) = valley(w.x)
    w.tell(value, slopes)
  echo w.x
  echo w.nit, " steps, ", w.nfev, " looks: ", w.why

doAssert w.nit == int(answer(caseOf("rosenbrock"), "steps").i[0]) and w.nfev == int(answer(caseOf("rosenbrock"), "evaluations").i[0])

nbNote(&"""
- **It takes SciPy's steps.** {int(answer(caseOf("rosenbrock"), "steps").i[0])} steps and {int(answer(caseOf("rosenbrock"), "evaluations").i[0])} looks is also what SciPy needs in that valley. On eleven walks and
  eighteen fits, the steps are as many as SciPy's or scikit-learn's every time, on Nim, on Nimony and in JavaScript.
- **The nine regressions of scikit-learn end within a millionth of a millionth of its coefficients.** [We had proposed](../how-an-optimiser-stops/) to ask for 0.000001.
- **SciPy can stop halfway and report success**, when the function has no number somewhere. Ours turns back and arrives.
- **A step costs about what SciPy's does**: {int(round(onC["coefficients 650"]))} µs against {int(round(ofScipy["coefficients 650"]))} for 650 coefficients.
- **The backend that records is {int(round(onC["records 40"] / onC["cpu 40"] / 10) * 10)} times slower here.** It computes the past again at every step, and a program has no way to say *compute this now*.
""", nkDone, "What was found")

nbText: &"""
## The walk, in three pieces

The post [How an optimiser stops](../how-an-optimiser-stops/) explains the method from scratch and had a first draft. The optimiser is now a program in
`examples/scipy/`, {readFile(repoDir / "examples/scipy/optimize.nim").countLines} lines, plus {readFile(repoDir / "examples/scipy/search.nim").countLines} for the search along a direction. Three of its procedures do the work.

**Which way.** Downhill, corrected by what the last ten steps told about how the ground curves:
{codeOf("examples/scipy/optimize.nim", "downhill")}
Each remembered step is a pair: `s`, the step, and `y`, what it did to the gradient. Their products are kept with them, since every later step asks for them.

`q = q - ...` makes a new array where `q -= ...` would write into the old one. It is on purpose: a backend that records cannot be written to, and this way the same lines
run on it.

**How far.** The search is given the height and slope along the line and says which length to try. It is plain numbers with no arrays, a port of SciPy's C.
When it is satisfied, the step is taken; when it has looked twenty times and is not, the walk goes back to where the step began:
{codeOf("examples/scipy/optimize.nim", "giveUp")}
The draft did not have this part. What an optimiser remembers can be wrong for the ground it has reached. So it forgets everything and tries straight down
once more, and only if that fails too does it say `stuck`.

**What to do with an answer.** `tell` is the procedure a program calls. It ends with SciPy's rules, in SciPy's order:
{codeOf("examples/scipy/optimize.nim", "tell")}
The order matters. A fit that arrives exactly at its last permitted step is *out of steps* for SciPy, and so for scikit-learn, which then warns. The draft had it the other way round, and would
have disagreed on that one step.

### Two checks at the door

The first lines of `tell` came from thinking about how it would be misused:

- **A gradient of another shape would not fail.** It would broadcast. One slope given for three coefficients moves all three by it, and the walk goes on, wrong. So the shapes must be the same.
- **The gradient is copied.** In nimarray `b = a` shares the numbers. A function that writes each gradient over the last one would change what the optimiser remembers, and every `y` would be zero. The test has
  such a function.

## The search, on the functions of its authors

The search is the delicate part: it is full of cases, and the walks above never entered five of them. Jorge Moré and David Thuente, who designed it, tried it on six functions
made to be hard, each from a first step that is far too short, about right and far too long. We did the same, and added two that no search can satisfy: one that falls for ever, and one whose
slopes are a lie.

This is their third, a V with a rounded tip and a wave on it. Its lowest point is near 1, among many false ones:
"""

block:
  var places = answer(caseOf("bumpy-0.1"), "looks").f
  for p in places.mitems: p = p * 0.1
  nbSvg(looksPicture(bumpy, 0.0, 2.3, 0.0, 1.35, 0.0, @[0.0, 0.5, 1.0, 1.5, 2.0], @[Looks(name: "SciPy and nimarray", colour: 0, places: places[1 .. ^1])],
    "A wavy V, and eight places where the search looked: 0.1, 0.5, 2.1, 0.65, 0.95, 1.52, 1.07 and 0.99"),
    "**Eight looks, the first at the top.** The search starts at 0 and first tries 0.1. While the ground falls, it goes four times farther. At 2.1 it is too high, so the place it wants is in between. From then on it closes in, until at 0.99 it is low enough and flat enough.")

nbHowMade """
1. The places are SciPy's, from the case `bumpy-0.1` of the file of answers: a small Python function notes down every place where SciPy calls it. The test asks our search for the same places, so one set of squares stands for both.
2. The curve is drawn from 600 points. Below it, each look is a row, so that looks at nearly the same place do not cover each other.

The function and the drawing:
""" & codeOf("pictures.nim", "bumpy", "looksPicture") & """

The six functions are in the paper by Moré and Thuente, *Line search algorithms with guaranteed sufficient decrease* (1994). MINPACK-2 is where the code comes from, and SciPy's version of it is
[`lbfgsb.c`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/optimize/src/lbfgsb.c).
"""

nbText: &"""
Eight functions, four first steps each: {searches} searches and {looksOfSearches} looks. **Ours looks at the same places, every time**, to nine digits. We also counted which branches ran: 19 of the 20 that we marked. The
one left is for a step of length exactly 0, which we could not provoke.

This comparison found one difference. When there is no room left between two places, SciPy's C code asks once more about the place it has just seen. SciPy's Python layer notices, and hands back the last answer without
calling the function. Ours called it. Now the search ends there by itself.

## The regressions

The same optimiser, on the nine fits kept from scikit-learn, with scikit-learn's settings:
"""

block:
  var table = "| Fit | Steps | scikit-learn's | Apart | From the lowest point |\n|---|---:|---:|---:|---:|\n"
  for f in fitted: table.add &"| {f.name} | {f.steps} | {f.theirs} | {sci(f.apart)} | {sci(f.off)} |\n"
  nbText: table

nbText: &"""
*Apart* is the largest difference from scikit-learn's coefficients, and the last column the largest from the true lowest point. Both stop at the same place, well before the bottom, because that is where the default tolerance says to stop. (*three
steps* is not allowed more than three.) Asked for a tolerance of 0.00000001, the steps are again the same.

This is the check that [decision 0069](../../decisions/) proposes, and it leaves the next step, the logistic regression itself, with only the regression to get right.

## Where there is no number

So far ours copies. Here it should not.

`x - log(x)` is lowest at 1, and has no value at 0 or below. Functions like it are common: a logarithm of a size, a spread, a probability. The usual advice is to answer infinity
outside, so that any optimiser will keep away. We start at 10:
"""

let others = parseJson(readFile(here / "other_methods.json"))
doAssert others["rows"][0]["success"].getBool and abs(others["rows"][0]["x"].getFloat - 5.0) < 1e-9

proc othersTable(): string =
  result = "| Method | Ends at | Says success |\n|---|---:|---|\n"
  for r in others["rows"]:
    let yes = if r["success"].getBool: "yes" else: "no"
    result.add "| " & r["method"].getStr & " | " & formatFloat(r["x"].getFloat, ffDecimal, 3) & " | " & yes & " |\n"

let ours = block:
  var places: seq[float]
  var d = lbfgs(asarray(@[10.0]))
  while d.why == walking:
    places.add toFloat(d.x[0])
    let (value, slopes) = functionAt("barrier", d.x)
    d.tell(value, slopes)
  doAssert d.success and abs(toFloat(d.x[0]) - 1.0) < 1e-5
  places
let theirPlaces = block:
  var places: seq[float]
  for p in told["rows"][0]["places"]: places.add p[0].getFloat
  places
doAssert told["rows"][0]["success"].getBool and told["rows"][0]["x"][0].getFloat == 5.0 and theirPlaces.len == 5
doAssert not told["nelson"]["success"].getBool
doAssert told["rows"][1]["success"].getBool and told["rows"][2]["success"].getBool and not told["rows"][3]["success"].getBool

nbSvg(looksPicture(proc (x: float): float = x - ln(x), -5.0, 10.4, 0.0, 9.0, 0.0, @[1.0, 5.0, 10.0],
  @[Looks(name: "SciPy: stops at 5, success", colour: 1, places: theirPlaces), Looks(name: "nimarray: arrives at 1", colour: 0, places: ours)],
  "The curve of x - log(x), lowest at 1. SciPy looks at 10, 9, 5, far to the left where there is nothing, then 5 again, and stops. nimarray comes back in smaller steps and ends at 1"),
  &"**Both step from 10 to 9 to 5, and then look where there is nothing** (an arrow is a place farther left than the picture). SciPy goes back to 5 and stops. nimarray halves the step until there is a number, and needs {ours.len} looks to arrive.")

nbHowMade """
1. SciPy's places are noted down by `no_number.py`, which calls `scipy.optimize.minimize` with the function in the picture and infinity at 0 and below. Ours are noted down while this page is built. Our function answers NaN there, as `log` does.
2. Each look is a row, the first at the top, under a curve drawn from 600 points. The grey part has no curve because the function has no value.

""" & codeOf("tests/answers.nim", "functionAt") & "\nThe drawing is the same procedure as the picture above.\n"

nbText: &"""
SciPy's message is `{told["rows"][0]["message"].getStr}`: a convergence, with `success` true. What happens is this. The search draws a curve through the values it has seen. With an infinity among them the curve has no lowest place, and
the next length comes out as *not a number*. A `fmax(NaN, 0)` in the C code turns that into 0. So the next place is the one it stands on, where the function has not
fallen at all, and *it no longer falls* is one of the two signs of having arrived.

If the function answers NaN instead, luck decides. From 10, SciPy walks on into the void, four times farther at every look, as far as -400 billion. After twenty looks it gives up, forgets what it remembers and tries straight down from 5. That happens to land near 1. From (30, 2), with two variables, it finds no way down at all.

The question is not new. In 2016 [Andrew Nelson asked](https://www.python.org/pipermail/scipy-dev/2016-June/021382.html) on SciPy's list what optimisers should do with such numbers, since a fit "would appear to
succeed" and "the output would be garbage". His example, a function that is NaN everywhere, is no longer called a success in the version we tried.

**Is it a bug?** It looks like one. It is older than the C code (SciPy 1.14.1, still in Fortran, stops at the same place), and it belongs to this method. SciPy's others, on the same function from the same start:

{othersTable()}

On SciPy's tracker, [issue 5161](https://github.com/scipy/scipy/issues/5161) of 2015 was about a success reported for NaN, and a [change of 2019](https://github.com/scipy/scipy/pull/10756) repaired that. It does not mention infinity. The question of 2016 is
[issue 6264](https://github.com/scipy/scipy/issues/6264), still open. We found no issue there about infinity and this method, though our search was not exhaustive. Two other projects met it this year and wrote it down on their own side, [paramrf](https://github.com/gvcallen/paramrf/issues/352) and
[pyhs3](https://github.com/scipp-atlas/pyhs3/issues/441).

Ours has a rule for it, in the search:

```nim
if not isNumber(v) or not isNumber(slope):        # too far: half as far, and never again beyond here
  s.wall = min(s.wall, s.t)
  s.t = s.near + 0.5 * (s.t - s.near)
  return
```

And a start with no number ends the walk at once, with the reason *{lost}*. When every look gives a number, as in all the comparisons above, none of this runs.
"""

nbNote("""
[Decision 0075](../../decisions/) says this: SciPy's steps wherever there are numbers, and ours where there are none. The other way is to copy SciPy there too. A test beside SciPy would then have no exception to explain, and a
fit could stop halfway and say it is done.

**Pietro's answer**, 25 December 2026: ours may differ, since this is an example, and it looks like a bug of SciPy's, to be checked there. What we found is above.
""", nkQuestion, "For Pietro: may ours differ here?")

nbText: &"""
## What a step costs

Without the function's own time, on one core of an Intel Xeon at 2.1 GHz:

| Coefficients | nimarray, C | nimarray, JavaScript | SciPy |
|---:|---:|---:|---:|
| 4 | {int(round(onC["coefficients 4"]))} µs | {int(round(onJs["coefficients 4"]))} µs | {int(round(ofScipy["coefficients 4"]))} µs |
| 650 | {int(round(onC["coefficients 650"]))} µs | {int(round(onJs["coefficients 650"]))} µs | {int(round(ofScipy["coefficients 650"]))} µs |
| 100,000 | {onC["coefficients 100000"] / 1000:.1f} ms | {onJs["coefficients 100000"] / 1000:.1f} ms | {ofScipy["coefficients 100000"] / 1000:.1f} ms |

SciPy's numbers include its Python layer, and its method does more: it is ready for bounds, which we left out. So this is not a race. It says that the optimiser will not be what makes a fit
slow. Where the time of a fit goes is the question of a [later step](../../roadmap/).

### The backend that remembers too much

nimarray has a second backend, a toy that writes operations on a tape and computes only when a number is read. The optimiser runs on it unchanged, and gives the same steps. It is slow, and gets slower as it walks. Per step,
650 coefficients, the function included:

| Steps | CPU | Records | Records, with each place and gradient read out |
|---:|---:|---:|---:|
| 10 | {onC["cpu 10"] / 1000:.2f} ms | {onC["records 10"] / 1000:.1f} ms | {onC["records, read 10"] / 1000:.1f} ms |
| 20 | {onC["cpu 20"] / 1000:.2f} ms | {onC["records 20"] / 1000:.1f} ms | {onC["records, read 20"] / 1000:.1f} ms |
| 40 | {onC["cpu 40"] / 1000:.2f} ms | {onC["records 40"] / 1000:.1f} ms | {onC["records, read 40"] / 1000:.1f} ms |

The tape keeps the numbers of what was *read*, and only that. The optimiser reads products such as `s ∙ y`, never `s` or `y`. So each time, `y` is computed again from two gradients, and those from their places, and those
from the steps before. Reading the places and gradients out helps by about half, and it is a trick, not something a program should have to know.

A library that records can have a word for this: MLX has [`eval`](https://github.com/ml-explore/mlx/blob/62eeb3b/docs/src/usage/lazy_evaluation.rst). We have none. It is written down for the phase that builds a real backend of this kind.

## What the library lacked, or made awkward

- **No way to say *compute this now***, as above. The most important one.
- **A product of two vectors is an array**, and an optimiser wants a number: `toFloat(a ∙ b)`, wrapped in a `dot` of our own. The same for the largest slope, `toFloat(max(abs(g)))`.
- **Only one axis.** The coefficients of three classes are a matrix, and the program that calls the optimiser reshapes them on the way in and out. SciPy asks the same of scikit-learn.
- **`include nimarray/compat/canfail`**, for a program that should compile on Nimony both when failures raise and when they stop. A user should not have to look into a folder called `compat` for that.

Nothing was missing that stopped the work, and `src/` did not change.

## What was checked, and what was not

- Eleven walks beside SciPy: the reason for stopping, the number of steps and of looks, the height after every step, the last place. Two of them end early on purpose, and one is not allowed a second look along its first direction.
- Nine regressions at two tolerances, beside scikit-learn's coefficients and the lowest point. The {searches} searches. All of it on Nim, on Nimony and in JavaScript, and the walks and fits on both backends.
- SciPy 1.18.1 only, on one machine. We did not look at whether other versions stop at 5 as well.
- Bounds are not there, nor SciPy's other optimisers, nor slopes estimated from differences: the caller has to know the gradient. **A wrong gradient can look like a success**, in SciPy and here: no way down is found, the
  function stands still, and that counts as arriving. The case `wrong-slope` keeps an example. Check the gradient first.

## What this changes for nimarray

- `examples/scipy/optimize.nim` and `search.nim`, with `tests/test_optimize.nim`. The step *A logistic regression* can call it.
- `tools/fits.py` asks SciPy for {searches + 9} more cases, and `reference/scipy/optimize.nim` keeps them.
- [Decision 0075](../../decisions/).
- The [roadmap](../../roadmap/) has the question of *compute this now* under the phase on backends.
- AGENTS.md: how the optimiser is called, and that a program copies an array it keeps.

## Sources

- SciPy 1.18.1, [`lbfgsb.c`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/optimize/src/lbfgsb.c) and [`_lbfgsb_py.py`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/optimize/_lbfgsb_py.py), read line by line beside the port.
- Jorge J. Moré and David J. Thuente, *Line search algorithms with guaranteed sufficient decrease*, ACM Transactions on Mathematical Software 20(3), 1994, for the search and the six functions. The paper itself was not opened for this post: the
  functions are written from memory of it, and what is compared is our search and SciPy's on them.
- SciPy-Dev, June 2016, [*what should happen if objective functions return non-finite numbers?*](https://www.python.org/pipermail/scipy-dev/2016-June/021382.html), quoted.
- SciPy's issues [4793](https://github.com/scipy/scipy/issues/4793), [5161](https://github.com/scipy/scipy/issues/5161) and [6264](https://github.com/scipy/scipy/issues/6264), and pull request [10756](https://github.com/scipy/scipy/pull/10756).
- The earlier posts [How an optimiser stops](../how-an-optimiser-stops/) and [Two answers for every fit](../two-answers-for-every-fit/).
"""

nbSave
