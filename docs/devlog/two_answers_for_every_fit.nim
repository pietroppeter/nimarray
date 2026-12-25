## devlog: 25 Dec 2026 X tool.7 | Two answers for every fit | A fit written in Nim has to be compared with scikit-learn's. But scikit-learn stops before the lowest point, so we keep both: where it stopped, and where it was going.
## kind: tooling
import std/[strutils, strformat, json, math, os]
import nimib
import ../blocks
import nimarray
import data/two_answers_for_every_fit/walk

nbInit
nb.usePost()
nb.builtWith("tools/fits.py", "The script that asks scikit-learn and SciPy, and finds the lowest points.")
nb.builtWith("tests/test_fits.nim", "The test that reads the files on Nim, on Nimony and in JavaScript.")
nb.builtWith("reference/scikit_learn/logistic_regression.nim", "Nine logistic regressions: the data, the settings, and both answers.")
nb.builtWith("reference/scipy/optimize.nim", "SciPy's optimiser on three functions.")
nb.builtWith("reference/scipy/special.nim", "Three functions of scipy.special.")
nb.builtWith("docs/decisions/0067-programs-live-in-examples.md", "The record this post proposes.")

let measured = parseFile(docsDir / "devlog" / "data" / "two_answers_for_every_fit" / "machines.json")

proc power(x: float): string =
  ## A small number for a reader: 3.6 × 10⁻⁴, in words a phone shows.
  if x == 0.0: return "0"
  let e = int(floor(log10(x)))
  formatFloat(x / pow(10.0, float(e)), ffDecimal, 1) & "e" & $e

proc fit(name: string): JsonNode =
  for f in measured["fits"]:
    if f["case"].getStr == name: return f
  doAssert false, "no fit called " & name

var nearest = 1.0
var farthest, moved, closeMoved, closeFar, descents = 0.0
var changedSteps = 0
for f in measured["fits"]:
  if f["case"].getStr == "three-steps": continue
  nearest = min(nearest, f["far"].getFloat)
  farthest = max(farthest, f["far"].getFloat)
  closeFar = max(closeFar, f["close far"].getFloat)
for m in measured["machines"]:
  moved = max(moved, m["fits"].getFloat)
  closeMoved = max(closeMoved, m["close fits"].getFloat)
  descents = max(descents, m["descents"].getFloat)
  changedSteps += m["steps that changed"].getInt
  doAssert m["lowest points"].getFloat == 0.0
doAssert changedSteps == 0

nbNote(&"""
- **scikit-learn's answer is not the lowest point of the loss.** At its defaults its coefficients stop between
  {power(nearest)} and {power(farthest)} of the largest coefficient away from it. It is meant to: it stops when it is close enough.
- **So a file with its coefficients alone would be a bad judge.** A better fit than scikit-learn's would look wrong. For each of nine
  regressions we keep two answers: where scikit-learn stopped, and the lowest point, found with 50 digits.
- **The processor matters a billion times less.** With other instructions the same fits move by {power(moved)} at most,
  and take the same number of steps. Asked for more digits, one of them moves by {power(closeMoved)}.
- **The formula is already right.** nimarray gives scikit-learn's loss at a given point, to the last bit, in all nine. What is left
  to write is the optimiser.
- **The programs will live in `examples/`**, beside the library, and will see only what a user sees
  ([decision 0067](../../decisions/)).
""", nkDone, "What we found")

nbText: """
## What a fit is

The next steps of the [roadmap](../../roadmap/) write a **logistic regression** with nimarray and compare it with
scikit-learn's. It answers a question with two answers: is this mail spam, will this customer come back. Each
row has a few numbers. The model multiplies each by a **coefficient**, adds them up with one more number, the
**intercept**, and turns the sum into a probability.

To fit is to choose the coefficients. For that there is a **loss**: one number that says how badly some coefficients explain
the rows. An **optimiser** starts from zero and walks downhill on it, step by step, until it decides to stop.

And that is the trouble for whoever wants to compare. `add(a, b)` has one right answer, and
[our referee](../the-referee/) asks NumPy for it bit by bit. A walk downhill ends where the walker is satisfied.

## How far from the bottom scikit-learn stops

scikit-learn hands the walk to SciPy's `L-BFGS-B`, which stops when the slope is less than `tol`, 0.0001 unless you say otherwise, or when the loss
has nearly stopped falling. We fitted nine small regressions, and measured the distance between where it stopped and the lowest point, first with its defaults and
then with `tol` 1e-8:
"""

var excerpt = "```text\n"
block:
  ## some lines of the first case, as they are in the file, cut to what a phone shows
  var on = false
  for line in readFile(repoDir / "reference/scikit_learn/logistic_regression.nim").splitLines:
    if line == "case two-classes": on = true
    if on and (line.split(' ')[0] in ["case", "arg", "end"] or line.startsWith("in X") or line.startsWith("answer steps") or line.startsWith("answer stop") or
               line.startsWith("answer coef") or line.startsWith("answer lowestCoef")):
      excerpt.add (if line.len > 60: line[0 ..< 57] & "..." else: line) & "\n"
    if on and line == "end": break
  excerpt.add "```\n"

const what = {"two-classes": "Two classes, all defaults", "no-intercept": "No intercept", "weak-penalty": "A weak penalty, `alpha` 0.01",
              "strong-penalty": "A strong penalty, `alpha` 100", "no-penalty": "No penalty", "uneven-columns": "Columns of sizes 1, 100 and 0.01",
              "three-classes": "Three classes", "three-classes-no-intercept": "Three classes, no intercept",
              "three-steps": "The first one, stopped after three steps"}
block:
  var table = "| Fit | Steps | Distance | With `tol` 1e-8 |\n| --- | ---: | ---: | ---: |\n"
  for (name, title) in what:
    table.add &"| {title} | {fit(name)[\"steps\"].getInt} | {power(fit(name)[\"far\"].getFloat)} | {power(fit(name)[\"close far\"].getFloat)} |\n"
  nbText: &"""
{table}
The distance is the largest difference between two coefficients, over the largest coefficient: `3.6e-4` is four parts
in ten thousand. Asked for more, scikit-learn gets there: with
the smaller `tol` the first fit takes {fit("two-classes")["close steps"].getInt - fit("two-classes")["steps"].getInt} more steps, and none of the nine ends more than {power(closeFar)} away.

None of this is a fault. Four digits are plenty for a prediction, and scikit-learn's
[own page](https://scikit-learn.org/stable/modules/generated/sklearn.linear_model.LogisticRegression.html) says that coefficients may differ slightly between machines and
versions, and to use a smaller `tol` if that matters.

## What goes wrong with one answer

Here is the case at the top of the table, read from the file with the referee's own reader. The data came from a seed, so nothing was downloaded,
and nimarray's [random numbers](../the-same-random-numbers/) could draw it again.
"""

nbCode:
  import ../../tools/[referee, conformance]
  import ../../reference/scikit_learn/logistic_regression

  proc toArray(a: RefArray): Array =
    var ok = true
    asarray(toValues(a, ok), bkCpu)

  let fits = parseReference(logisticRegressionCases)
  let first = fits.cases[0]
  let X = toArray(arrayArg(first, "X"))
  let y = astype(toArray(arrayArg(first, "y")), dtFloat64)
  let stopped = concat([toArray(answer(first, "coef"))[0], toArray(answer(first, "intercept"))])
  let lowest = concat([toArray(answer(first, "lowestCoef"))[0], toArray(answer(first, "lowestIntercept"))])
  echo first.label, ": ", shape(X)[0], " rows of ", shape(X)[1]
  echo "scikit-learn stopped at ", stopped
  echo "the lowest point is     ", lowest

nbText: """
Now a fit of our own, the plainest there is: compute the slope, take a step against it, repeat. It has no
memory and no cleverness. Two hundred steps are enough.
"""

nbCode:
  let n = float(shape(X)[0])
  let rows = concat([X, ones(@[shape(X)[0], 1])], axis = 1)     # the intercept is one more column, of ones
  let penalty = asarray(@[1.0, 1.0, 1.0, 0.0]) / n             # alpha is 1, and the intercept pays nothing

  proc slope(w: Array): Array =
    let p = 1.0 / (1.0 + exp(-(rows ∙ w)))
    rows.T ∙ (p - y) / n + penalty * w

  proc away(w, target: Array): float =
    values(max(abs(w - target)) / max(abs(target))).f[0]

  var w = zeros(@[4])
  var toScikit, toLowest: seq[(int, float)]
  for step in 1 .. 200:
    w = w - 2.0 * slope(w)
    if step mod 4 == 0:
      toScikit.add (step, away(w, stopped))
      toLowest.add (step, away(w, lowest))
  echo "from scikit-learn's answer: ", away(w, stopped)
  echo "from the lowest point:      ", away(w, lowest)

doAssert away(w, stopped) > 1e-4 and away(w, lowest) < 1e-14
nbSvg(walkChart(@[Trace(name: "from scikit-learn's answer", colour: 0, points: toScikit),
                  Trace(name: "from the lowest point", colour: 1, points: toLowest)],
                "The distance of our walk from two answers. From scikit-learn's it falls to about 4e-4 and stays there. From the lowest point it falls to about 1e-16."),
      "How far our walk is from each answer, after every fourth step. Each label is ten thousand times smaller than the one above. **Measured from scikit-learn's answer, the walk seems to get stuck.** It did not: it went past it.")

nbHowMade("""
1. Two hundred steps of the walk above. After every fourth, `away` measures how far the coefficients are from each of the two answers.
2. Each distance is a tile. Its height is the logarithm of the distance, so the same drop on the page is always the same number of digits gained.
3. A walk that gains the same digits at every step draws a straight line, and one that is measured from the wrong place goes flat.

The walk is the code just above the picture. This drew it:
""" & codeOf("walk.nim", "walkChart") & """

Going down the slope in steps of one size is gradient descent, which any textbook has. The data and both answers are the first case of
[the file of regressions](https://github.com/pietroppeter/nimarray/blob/main/reference/scikit_learn/logistic_regression.nim).
""")

nbText: &"""
With scikit-learn's coefficients alone, we would have looked for a mistake that is not there. Or we would have allowed a difference of one in a thousand,
and then a real mistake in the fourth digit would pass. With the lowest point beside it, an optimiser can be asked for ten
digits.

scikit-learn's own numbers still say something the lowest point cannot: what a user of scikit-learn gets, and in how many steps.
So both stay. How close to each of the two a fit must be is not in the files: the step *How an optimiser walks, and when it stops* says it, and the
one who compares writes it down. That research, which ran beside this step, asked for three more numbers, and each fit has them:

- **why scikit-learn stopped**: the slope was small, the loss had stopped falling, or it ran out of steps. The last one is not an answer, and nothing should be compared with it;
- **the slope that was left** there;
- **how far that slope can carry**, the `reach`. Near the lowest point, no coefficient is farther from it than about `reach` times the largest slope. For
  the first fit that is {fit("two-classes")["reach"].getFloat:.1f} times {power(fit("two-classes")["slope left"].getFloat)}, or {power(fit("two-classes")["reach"].getFloat * fit("two-classes")["slope left"].getFloat)}. It comes from
  how fast the slope changes at the bottom: a flat bottom has a long reach. With it a fit can be judged from its own slope.

## How the lowest point was found

With another method, in another arithmetic. **Newton's method** uses the slope and also how the slope itself changes, solves a small linear system at each step, and
roughly doubles the right digits each time. We ran it in [mpmath](https://pypi.org/project/mpmath/), which computes with as many digits as you ask, and asked for
50. At the end each number is rounded once to a float. This is the heart of it, from `tools/fits.py`:

```python
w = mp.zeros(k * p, 1)
for _ in range(100):
    loss, grad, hess = look(w)
    far = max(abs(g) for g in grad)
    if far < mp.mpf(10) ** -30:
        return ...                          # rounded to floats here, and only here
    step = mp.lu_solve(hess, grad)
    size = mp.mpf(1)
    while far > 1e-9 and look(w - size * step, False)[0] > loss:
        size /= 2                           # far from the bottom a whole step can overshoot
    w = w - size * step
```

Two things check it. scikit-learn's fit with a small `tol`, which shares no code with it, lands {power(fit("two-classes")["close far"].getFloat)} away on the first fit. And our test
computes the slope there with nimarray: it is zero, up to rounding, in all nine.

With three classes there is one more thing to know. Adding the same number to every class's intercept changes no probability, so there is a whole line of
lowest points. scikit-learn picks the one where the intercepts add up to zero, and so do we.

## And on another machine?

The last bits of a sum of products change with the instructions of the processor. We ran the script again with some
of them turned off, one library at a time, and compared:
"""

block:
  var table = "| Settings | Fits move by | With `tol` 1e-8 | Lowest points | SciPy's walks move by |\n| --- | ---: | ---: | ---: | ---: |\n"
  for m in measured["machines"]:
    let name = m["machine"].getStr
    table.add &"| {name[0].toUpperAscii & name[1 .. ^1]} | {power(m[\"fits\"].getFloat)} | {power(m[\"close fits\"].getFloat)} | {power(m[\"lowest points\"].getFloat)} | {power(m[\"descents\"].getFloat)} |\n"
  nbText: &"""
{table}
- **The steps never changed**: on every row each fit and each walk took as many as before.
- **The lowest points never changed**, not by a bit: 50 digits leave no room for a processor.
- **At the defaults the fits move a billion times less than they stop short.** What separates two correct optimisers there is where they stop, not the machine.
- **Asked for more digits, the machine is felt**: one fit moves by {power(closeMoved)}. A step of that size near the bottom changes the loss by less than its last digit, so
  the walk cannot tell which way is down.
- **SciPy's walks on functions without data move more**, up to {power(descents)}. Two of the three end in a flat valley, and we
  think that is why: a small difference on the way becomes a longer one along the bottom.

The script asks for the first row's settings by itself, so here it writes the same files every time. Another C library, or a processor from ARM, may change last bits.

This was one machine with parts turned off, not six machines, so we have not tried either.

## What is in the files

Three files in `reference/`, written by `uv run tools/fits.py` with scikit-learn {pin.scikitLearn} and SciPy {pin.scipy}, which are now in
[the pin](https://github.com/pietroppeter/nimarray/blob/main/reference/PIN) and at the foot of every page:

- `scikit_learn/logistic_regression.nim`: the nine fits of the table above.
- `scipy/optimize.nim`: `L-BFGS-B` on a bowl and on Rosenbrock's curved valley, with 2 and 10 variables.
- `scipy/special.nim`: `expit`, `log_expit` and `logsumexp`, also at the sizes where the textbook formula fails.

The next piece of SciPy gets its place there when it is chosen: one function in the script, one line in its list.

They are Nim modules that hold text, as [the referee's](../the-referee/) are, so Nim, Nimony and JavaScript all read them, and CI never runs Python. NumPy's
files have one answer for a call. A fit has many, so a case can now have a line for each, by name:

{excerpt}
## What can be checked today

There is no optimiser yet, and still most of a regression can be compared. Each case has one more point, `at`, which is no answer to
anything, with scikit-learn's loss and slope there. If a fit goes wrong later, this says whether the formula or
the walk is to blame. The whole formula, for the case above:
"""

nbCode:
  proc loss(w: Array): Array =
    let z = rows ∙ w
    mean(log1p(exp(z)) - y * z) + sum(penalty * w ^ 2) / 2.0

  let at = toArray(arrayArg(first, "at"))[0]
  echo "loss,  nimarray:     ", loss(at)
  echo "loss,  scikit-learn: ", toArray(answer(first, "lossAt"))
  echo "slope, nimarray:     ", slope(at)
  echo "slope, scikit-learn: ", toArray(answer(first, "slopeAt"))[0]

nbText: """
The test does this for all nine cases, with three classes too, on both backends and on the three targets. It also draws the data again from its seed, looks for the
slope at the lowest point, and computes scikit-learn's probabilities and predictions from its coefficients. **The loss at that point is the same to the last bit in all
nine**; slopes and probabilities differ in the sixteenth digit.

## Where the programs will live

The regression and the piece of SciPy are not parts of the library. Before anyone writes them they need a place.

| Place | For | Against |
| --- | --- | --- |
| Inside `src/` | Nothing to set up | Shipped and supported like the library, and it can reach inside, which hides the gaps we look for |
| In a post's folder | As side quests do | A dated post stands still, and the regression needs the optimiser of another post |
| A repository of their own | Where a real port would live | Today each gap found takes two pull requests in two places |
| **`examples/`, here** | One pull request adds a function and uses it. CI compiles both | It must be kept from leaning on the inside: that is a rule |

[Decision 0067](../../decisions/) takes the last. An example imports `nimarray` and what else a user may import, and nothing marked internal. The library never imports
an example. When one needs something the library lacks, that is a finding, and is written down. The path says what it is
compared with: `examples/scikit_learn/logistic_regression.nim` has its answers in `reference/scikit_learn/logistic_regression.nim`.
"""

nbNote("""
For Pietro: is `examples/` in this repository the right place, or would you rather start a repository for them now? Nothing is hard to undo, since an example sees only
what a user sees and the folder can move as it is.

**Pietro's answer**, 25 December 2026: here, with no plan to move them for now.
""", nkQuestion, "Where they live")

nbText: &"""
## What this changes for nimarray

- `tools/fits.py`, three files of answers, and `tests/test_fits.nim`, which reads them on the three targets.
- The referee reads a case with several answers, and has `apart`, the distance used on this page. Its self test covers both.
- `reference/PIN` has SciPy and scikit-learn.
- AGENTS.md has a section, *Examples: programs written with nimarray*, and the steps that build the two pieces say where their answers are.
- **Two small things were awkward**, for the list that closes the phase:
  - reading the one number of `sum(x)` takes `item(a, [])`, and on the backend that records even that is refused; the way that always works is `values(a).f[0]`;
  - `asarray([1.0, 2.0])` does not compile: it wants a seq, `@[1.0, 2.0]`.
- scikit-learn {pin.scikitLearn} calls the strength of the penalty `alpha`, and is retiring `C`, its inverse. Ours will start from `alpha`.

## Sources

- scikit-learn {pin.scikitLearn}, [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/{pin.scikitLearn}/sklearn/linear_model/_logistic.py) (what it asks
  of SciPy, the sum of the intercepts, `alpha` and `C`) and [`_linear_loss.py`](https://github.com/scikit-learn/scikit-learn/blob/{pin.scikitLearn}/sklearn/linear_model/_linear_loss.py) (the loss).
- [LogisticRegression](https://scikit-learn.org/stable/modules/generated/sklearn.linear_model.LogisticRegression.html), its page: the note on machines and `tol`.
- SciPy {pin.scipy}, [`_lbfgsb_py.py`](https://github.com/scipy/scipy/blob/v{pin.scipy}/scipy/optimize/_lbfgsb_py.py): when `L-BFGS-B` stops.
- [mpmath](https://pypi.org/project/mpmath/) 1.4.1, for the 50 digits.
"""

nbSave
