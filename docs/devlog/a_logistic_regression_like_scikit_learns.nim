## devlog: 25 Dec 2026 AE build.17 | A logistic regression like scikit-learn's | The program this library was started for. It takes scikit-learn's steps, ends at its coefficients, and reads handwritten digits with the same mistakes.
## kind: build
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray
import ../../examples/scikit_learn/logistic_regression
import ../../tests/answers
import ../../tools/referee
import ../../reference/scikit_learn/logistic_regression as theirs
import data/a_logistic_regression_like_scikit_learns/[digits, pictures]

nbInit
nb.usePost()
nb.builtWith("examples/scikit_learn/logistic_regression.nim", "The regression, whole.")
nb.builtWith("examples/scipy/special.nim", "The functions between scores and probabilities.")
nb.builtWith("tests/test_logistic_regression.nim", "The test beside scikit-learn, on the three targets.")
nb.builtWith("reference/scikit_learn/logistic_regression.nim", "scikit-learn's answers for the nine fits.")

let here = docsDir / "devlog" / "data" / "a_logistic_regression_like_scikit_learns"
let told = parseJson(readFile(here / "answers.json"))
proc sci(x: float): string =
  if x == 0.0: return "0"
  if x >= 0.0001: return formatFloat(x, ffDecimal, 4)
  let s = formatFloat(x, ffScientific, 0)
  let e = s.find('e')
  s[0 ..< e].strip(chars = {'.'}) & "e-" & $abs(parseInt(s[e + 1 .. ^1]))

# the nine fits kept from scikit-learn
type Fitted = object
  name: string
  steps, theirSteps: int
  apart, off: float
var fits: seq[Fitted]
var worst = 0.0
for c in parseReference(logisticRegressionCases).cases:
  let m = logisticRegression(alpha = arg(c, "alpha").floatValue, fitIntercept = arg(c, "intercept").boolValue,
                             maxIter = arg(c, "maxSteps").intValue).fit(given(c, "X", bkCpu), given(c, "y", bkCpu))
  proc far(coef, intercept: string): float =
    max(number(max(abs(m.coef - wanted(c, coef, bkCpu)))), number(max(abs(m.intercept - wanted(c, intercept, bkCpu)))))
  let f = Fitted(name: c.label.replace("-", " "), steps: m.nIter, theirSteps: int(answer(c, "steps").i[0]),
                 apart: far("coef", "intercept"), off: far("lowestCoef", "lowestIntercept"))
  doAssert f.steps == f.theirSteps
  worst = max(worst, f.apart)
  fits.add f
doAssert worst < 1e-12

nbText: """
scikit-learn comes with 1797 small pictures of handwritten digits: 8 by 8 pixels, each a number from 0 for paper to 1 for ink. `X` has a picture in each row, and `y`
says which digit it is. A logistic regression learns from the first 1200, and is asked about the other 597:
"""

let (X, y) = digits(readFile(here / "digits.txt"))
nbCode:
  let model = logisticRegression().fit(X[0 ..< 1200, _], y[0 ..< 1200])
  let (new, truth) = (X[1200 .. ^1, _], y[1200 .. ^1])
  echo model.nIter, " steps: ", model.why
  echo "it reads ", model.predict(new[0 .. 9, _])
  echo "they are ", truth[0 .. 9]
  echo "right: ", model.score(new, truth)

let answered = model.predict(new)
proc table(rows: JsonNode): Array =
  var s: seq[seq[float]]
  for row in rows:
    var r: seq[float]
    for v in row: r.add v.getFloat
    s.add r
  asarray(s)
proc list(row: JsonNode): seq[int] =
  for v in row: result.add v.getInt
let digitsApart = toFloat(max(abs(model.coef - table(told["coef"]))))
doAssert model.nIter == told["steps"].getInt and digitsApart < 1e-8
doAssert toInts(answered) == list(told["predictions"]) and model.score(new, truth) == told["score"].getFloat
let wrong = toInt(sum(astype(answered != truth, dtInt64)))

nbNote(&"""
- **It is scikit-learn's fit.** On these digits: the same {model.nIter} steps, the 650 numbers it learns less than {sci(digitsApart * 1.5)} apart, the same answer for all 597 pictures, and so the same {wrong} mistakes.
- **On the nine small fits kept from scikit-learn** the steps are as many every time, and the coefficients agree within {sci(worst)}. We had asked for 0.000001. It holds on Nim, on Nimony and in JavaScript.
- **In one place it does better.** scikit-learn says the logarithm of a small probability is minus infinity. Ours gives the number.
- **The library did not have to change.** What was awkward is listed near the end.
""", nkDone, "What was found")

nbText: &"""
## From a row to a class

A regression of this kind gives every class a **score**: each number of the row times a coefficient, added up, plus one number of the class's own, the intercept. The class with the highest
score is the answer. For ten classes and 64 pixels that is 640 coefficients and 10 intercepts, and `X ∙ coef.T + intercept` is every score of every row.

Scores become **probabilities** by taking their exponentials and dividing by the sum. For two classes one score is enough, and the formula is shorter. These functions are SciPy's, and
are now a module of their own, `examples/scipy/special.nim`:
{codeOf("examples/scipy/special.nim", "expit", "logExpit", "largest", "logsumexp", "softmax")}
The formulas fit in a line. What `largest` does is what makes them safe: `exp(1000)` is too big for a float, so the largest score of a row is subtracted first, which changes no probability.

**Learning** is to look for the coefficients that make the known classes least surprising. The post [Watch a line learn](../watch-a-line-learn/) explains it from the start, with points you can place. Here it is, for any number of classes:
{codeOf("examples/scikit_learn/logistic_regression.nim", "lossAndSlope")}
`surprise` is one number for each row. The last part of `value` is the **penalty**, which grows with the square of the coefficients and keeps them small; `alpha` says how much. The intercept is left out of it, as in scikit-learn.

Two details are there because of what we found before:

- The textbook writes the surprise with `log(p)`, and `p` can be 0. That gave NaN in an ordinary fit. `logaddexp(0.0, z) - Y * z` is the same quantity and has no such place. The code above gets it together with the probabilities, from [one exponential](../where-a-fit-spends-its-time/).
- The slope is `off`, how wrong each probability is, carried back to the coefficients by a matrix product. One line serves two classes and ten.

**Fitting** checks what it was given, counts the classes and hands the walk to [the optimiser](../an-optimiser-beside-scipys/):
{codeOf("examples/scikit_learn/logistic_regression.nim", "fit")}
`uniqueInverse` turns classes such as 10, 20, 30 into 0, 1, 2. Comparing that column with `arange` gives `Y`, a column for each class.
For two classes, one column is enough. The settings of the optimiser (`ftol`, 50 looks) are the ones scikit-learn passes to SciPy, since other ones would stop somewhere else.

## Beside scikit-learn

The nine fits were made to be different: with and without a penalty or an intercept, two classes and three, columns of very different sizes, and one that is stopped after three steps.
"""

block:
  var t = "| Fit | Steps | scikit-learn's | Apart | From the lowest point |\n|---|---:|---:|---:|---:|\n"
  for f in fits: t.add &"| {f.name} | {f.steps} | {f.theirSteps} | {sci(f.apart)} | {sci(f.off)} |\n"
  nbText: t

let closer = logisticRegression(tol = 1e-8, maxIter = 2000).fit(X[0 ..< 1200, _], y[0 ..< 1200])
let changed = toInt(sum(astype(closer.predict(new) != answered, dtInt64)))
let closerApart = toFloat(max(abs(closer.coef - table(told["closeCoef"]))))
doAssert closer.converged and closerApart < 1e-4 and changed <= 3

nbText: &"""
*Apart* is the largest difference from scikit-learn's numbers. The last column is the largest from the true lowest point, found with 50 digits: both programs stop well before it, at the same place,
because the default tolerance says so. This is how [decision 0069](../../decisions/) compares a fit.

Does stopping early matter? We fitted the digits again with a tolerance ten thousand times smaller. It took {closer.nIter} steps instead of {model.nIter}, and scikit-learn {told["closeSteps"].getInt}: on so long a walk
the last bits of each sum add up, and the two part ways a little, by {sci(closerApart)} at the end. Of the 597 answers, **{changed}** changed, and {toInt(sum(astype(closer.predict(new) != truth, dtInt64)))} are wrong where {wrong} were.

## What it learnt

A coefficient for each pixel can be drawn as a picture. Purple is where ink makes a digit more likely, blue where it makes it less likely:
"""

proc rowsOf(a: Array): seq[seq[float]] =
  for i in 0 ..< shape(a)[0]: result.add toFloats(a[i, _])

nbSvg(coefficientsPicture(rowsOf(model.coef)),
  "**What each pixel says for each digit.** For 0, ink in the middle speaks strongly against: a 0 has a hole there. These are not portraits of digits. They are what tells one digit from the nine others.")

nbHowMade """
1. `model.coef` has ten rows of 64 numbers. Each row is folded into 8 rows of 8 squares, in the order of the pixels.
2. The colour is the sign and its strength the size, on one scale for all ten: the strongest square is the largest coefficient of the model.

""" & codeOf("pictures.nim", "squares", "coefficientsPicture") & """

The pictures are the [digits data set](https://scikit-learn.org/stable/datasets/toy_dataset.html#digits-dataset) of scikit-learn, collected by Ethem Alpaydin and Cenk Kaynak.
"""

let truths = toInts(truth)
let said = toInts(answered)
var onesAsNines: seq[int]
for i in 0 ..< truths.len:
  if truths[i] == 1 and said[i] == 9: onesAsNines.add i
let known = toInts(y[0 ..< 1200])
proc firstOf(digit: int): seq[seq[float]] =
  ## The first five of the pictures it learnt from.
  for i, c in known:
    if c == digit and result.len < 5: result.add toFloats(X[i, _])
var mistaken: seq[seq[float]]
for i in onesAsNines[1 .. 5]: mistaken.add toFloats(new[i, _])

# the pixel that speaks most for a 9, and how much ink the three kinds have there
let strongest = toInt(argmax(model.coef[9, _]))
proc ink(which: Array; mask: Array): string = $int(round(toFloat(mean(which[_, strongest][mask])) * 100.0)) & "%"
let (seenX, seenY) = (X[0 ..< 1200, _], y[0 ..< 1200])

nbText: &"""
## What it gets wrong

{wrong} of 597. The most common mistake, {onesAsNines.len} times, is to take a 1 for a 9:
"""

nbSvg(rowsPicture(@[("Five 1s it learnt from", firstOf(1)), ("Five 1s it took for a 9", mistaken), ("Five 9s it learnt from", firstOf(9))],
  "Three rows of five handwritten digits: ones it learnt from, ones it took for nines, and nines it learnt from"),
  &"**The stem of these 1s is where a 9 has its right side.** The pixel that speaks most for a 9 is in row {strongest div 8 + 1}, column {strongest mod 8 + 1}. On average its darkness is {ink(seenX, seenY == 1)} in the 1s it learnt from, {ink(seenX, seenY == 9)} in the 9s, and {ink(new, (truth == 1) and (answered == 9))} in the {onesAsNines.len} it got wrong.")

nbHowMade """
1. The top and bottom rows are the first five pictures of a 1 and of a 9 among the 1200. The middle row is five of the mistakes, the second to the sixth, in the order of the file.
2. A square is as dark as its pixel.

""" & codeOf("pictures.nim", "rowsPicture")

nbText: &"""
To us they are plainly 1s. But a regression does not see a stem and a flag: it adds up pixels, one by one, and a shape moved one column to the right is another set of pixels.

The mistakes are also close together: all but one are between places {onesAsNines[1]} and {onesAsNines[^1]} of the 597. And scikit-learn's notes say that the pictures come from 13 people. Perhaps most are by one hand that the first 1200 did not have; the
file does not say who wrote what.

## The one place where it differs

A score far below zero is a very small probability. Six points are enough to show it:
"""

nbCode:
  let line = asarray(@[@[-2.0], @[-1.0], @[0.5], @[-0.5], @[1.0], @[2.0]])
  let small = logisticRegression().fit(line, asarray(@[0, 0, 0, 1, 1, 1]))
  let far = asarray(@[@[2.0], @[30.0], @[60.0], @[1000.0]])
  echo small.predictLogProba(far)[_, 0]          # the logarithm of the probability of class 0

proc saysAt(x: float): string =
  for r in told["far"]:
    if r["x"].getFloat == x: return r["log"][0].getStr
doAssert saysAt(60.0) == "-inf" and saysAt(1000.0) == "-inf"
doAssert abs(parseFloat(saysAt(30.0)) - toFloat(small.predictLogProba(far)[1, 0])) < 1e-4

nbText: &"""
scikit-learn answers {parseFloat(saysAt(2.0)):.4f}, {parseFloat(saysAt(30.0)):.4f}, and then `-inf` twice, with a warning. For two classes it computes one probability and takes the other as `1 - p`. When `p` is
so near 1 that a float cannot tell them apart, the other is 0, and its logarithm minus infinity. It matters to whoever adds up logarithms of probabilities: a single such row makes the sum infinite.

Ours never subtracts from 1. The score of the first class is the second's with the sign changed, so each is computed by itself:
{codeOf("examples/scikit_learn/logistic_regression.nim", "predictProba", "predictLogProba")}

## Settings, and what was learnt

In scikit-learn a model is one object: `fit` writes into it, and `predict` before `fit` is an error when the program runs. Here `fit` gives back another object, and only that one can be asked. So the mistake does not compile:
"""

nbCode:
  echo compiles(logisticRegression().predict(new))
  echo compiles(logisticRegression().fit(X, y).predict(new))

nbNote("""
[Decision 0078](../../decisions/) says it, for this model and for the next ones: settings and fitted model are two types. The line `logisticRegression().fit(X, y).predict(new)` reads as in Python. What
changes for a Python user is that `model.fit(X, y)` alone on a line does not compile: it is `let fitted = model.fit(X, y)`. The other way is scikit-learn's, one object that `fit` changes.

**Pietro's answer**, 25 December 2026: yes. It is a decision about an example, not about the library, so it now stands in a section of its own on the page [Decisions](../../decisions/#the-examples).
""", nkQuestion, "For Pietro: does fit give back a new object?")

nbText: &"""
## What the library lacked, or made awkward

- **Classes with names.** `"cat"` and `"dog"` cannot be in an array, so `y` is numbers or bools, and the names stay in a list beside it. scikit-learn takes them as they are.
- **Every new array must be told where it lives**: `zeros(@[k], backend = backend(X))`. Leave it out, and the program works on the default backend, and on another fails with *move one of them first*.
- **`asarray(x, bkTape)` does not compile**, because the second place is the dtype. It is `backend = bkTape`, and the message lists every other way to call `asarray`.
- **`include nimarray/compat/canfail`** again, for a program that should compile on Nimony both ways. The optimiser had found it too.
- **`expit`, `logsumexp`, `softmax`** were written here for the third time. They are SciPy's and not the standard's, so they are an example now, not a part of the library.

They go on the list of the [step that closes this phase](../../roadmap/), which gives each a place or a reason to leave it.

## What was checked, and what was not

- The nine fits beside scikit-learn 1.10.0: steps, coefficients, predictions and probabilities, and how far from the lowest point. On Nim, on Nimony and in JavaScript, on both backends.
- The four functions of `special.nim`, on SciPy's answers for ordinary numbers, for 800, for infinities and NaN, on the same targets.
- The digits when this page is built, on Nim, and once by hand in JavaScript, with the same steps and answers. Not on Nimony, and not on the backend that records.
- Not written: weights for rows or classes, a warm start, the penalty that sets coefficients to zero (`l1_ratio`), sparse rows, and scikit-learn's other solvers. The answer is always `float64`, where scikit-learn keeps
  `float32` rows in `float32`.
- That the mistakes are one person's writing is a guess, as it says there.
- How long a fit takes is the question of the [next step](../../roadmap/).

## What this changes for nimarray

- `examples/scikit_learn/logistic_regression.nim`, `examples/scipy/special.nim`, and `tests/test_logistic_regression.nim`. The step *Where a fit spends its time* can start.
- [Decision 0078](../../decisions/), accepted, and a section for the examples on the page Decisions.
- With this and [Many searches at once](../many-searches-at-once/), both halves of milestone M4 have their proof: a piece of scikit-learn and a piece of SciPy.

## Sources

- scikit-learn 1.10.0: [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_logistic.py) for what a fit does, and
  [`_base.py`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_base.py) for how it answers.
- SciPy 1.18.1, [`scipy.special`](https://docs.scipy.org/doc/scipy-1.18.1/reference/special.html), for the four functions.
- E. Alpaydin and C. Kaynak, [*Optical Recognition of Handwritten Digits*](https://archive.ics.uci.edu/dataset/80/optical+recognition+of+handwritten+digits), UCI Machine Learning Repository, 1998, under the licence
  [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Here each picture is written as a line of letters. The 1797 pictures are the copy that
  [comes with scikit-learn](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/datasets/descr/digits.rst), whose description says that 43 people wrote the digits, and that these are by 13 of them.
- The earlier posts [Two answers for every fit](../two-answers-for-every-fit/), [How an optimiser stops](../how-an-optimiser-stops/) and [An optimiser beside SciPy's](../an-optimiser-beside-scipys/).
"""

nbSave
