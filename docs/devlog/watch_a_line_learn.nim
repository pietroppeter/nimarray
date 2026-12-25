## devlog: 25 Dec 2026 Y side.14 | Watch a line learn | Put points on the page and a line learns to part them, one small step at a time. What a step is, why the best ones are neither small nor big, and why a line that gets everything right never stops learning.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray
import data/watch_a_line_learn/[learn, points, plain, board, check, expected, app]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/timing.nim", "The clock of bench.nim, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "watch_a_line_learn"
let measured = parseJson(readFile(here / "measured.json"))
for line in readFile(here / "targets.txt").strip.splitLines: doAssert "learn: ok" in line, line

proc part(first: string): string =
  ## The procedure of learn.nim that starts with `first`, as a fence.
  let lines = readFile(here / "learn.nim").splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(first): inc i
  doAssert i < lines.len, "learn.nim has no line starting with " & first
  var j = i + 1
  while j < lines.len and lines[j].startsWith(" "): inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc time(way: string; many: int; what: string): float =
  for w in measured["ways"]:
    if w["target"].getStr.startsWith(way):
      for row in w["rows"]:
        if row["points"].getInt == many: return row[what].getFloat
  doAssert false, way & " " & what
proc us(ns: float): string =
  let x = ns / 1000.0
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc f(x: float; digits = 2): string = formatFloat(x, ffDecimal, digits)
proc thousands(n: int): string = insertSep($n, ',')

const restAt = 1e-4
proc learnFrom(X, y: Array; rate: float; most: int): tuple[w: Array, steps: int] =
  ## Learns from zero until it rests, or for `most` steps.
  result.w = zeros(X.shape[1])
  while result.steps < most:
    inc result.steps
    if learn(X, y, result.w, rate) < restAt: return
proc away(w: Array; from2: seq[float]): float = toFloat(max(abs(w - asarray(from2))))

# ---- the runs the text speaks of
let cloud = mixed()
let X = columns(cloud.xy, straight)
let y = cloud.kind
let cloudDots = dots(toFloats(cloud.xy), toFloats(cloud.kind))
let good = learnFrom(X, y, 1.0, 20_000)
let small = learnFrom(X, y, 0.1, 20_000)
let large = learnFrom(X, y, 10.0, 20_000)
let tooBig = learnFrom(X, y, 20.0, 2000)
doAssert small.steps < 20_000 and tooBig.steps == 2000

nbText: """
Give a computer some purple squares and some blue discs, and ask for a line with the squares on one side and the
discs on the other. It starts with a wrong line. Then it moves it a little, to where the points surprise it
less, and does that again. Here it is, with nimarray doing the arithmetic in your browser:
"""

nbInteractive("learn", firstPanel(), """
**Press learn, then tap the board while it learns.** The black line is where the regression cannot say. Beyond the dotted
lines it is sure at nine in ten, and the tiles are as strong as it is sure. Try *street*, and *ring* with *bend*.
""")

nbHowMade """
**1. The points** are two clouds from NumPy's random numbers, with a fixed seed:
""" & codeOf("points.nim", "cloud", "mixed") & """

**2. The learning** is `learn`, explained below. While it plays, the browser calls it a few times for each frame.

**3. What the line believes.** The board is cut into 20 by 20 tiles. The corners of all the tiles are one array, and one matrix product gives the score of every corner. A tile has the mean of its four corners, and the surer it is, the stronger its colour:
""" & codeOf("board.nim", "corners", "mosaic") & """

**4. The lines.** The black line is where the score is zero, the dotted ones where the chance is 9 in 10. In each tile, `level` looks for the edges whose ends lie on two sides of that number, and joins the crossings. It does not know that the line is straight, so the same code draws the ring:
""" & codeOf("board.nim", "level", "belief") & """

The other boards on this page are made by the same `belief`, after other numbers of steps.

**References**

- Finding a line in a grid of numbers this way: [Marching squares](https://en.wikipedia.org/wiki/Marching_squares).
- A board that shows what is learned: TensorFlow's [Neural Network Playground](https://github.com/tensorflow/playground). None of its code or pictures was used.
- The learning: [Gradient descent](https://en.wikipedia.org/wiki/Gradient_descent) on a [logistic regression](https://en.wikipedia.org/wiki/Logistic_regression).
"""

let street = apart()
let S = columns(street.xy, straight)
let widest = widestStreet(toFloats(street.xy), toFloats(street.kind))
type Look = object
  steps: int
  w: Array
  angle, surprise, textbook: float
var looks: seq[Look]
var firstNan = 0
block:
  let w = zeros(3)
  for step in 1 .. 100_000:
    discard learn(S, street.kind, w, 1.0)
    if firstNan == 0 and step mod 100 == 0 and textbookLoss(S, street.kind, w).isNaN: firstNan = step
    if step in [10, 100, 1000, 10_000, 100_000]:
      looks.add Look(steps: step, w: copy(w), angle: radToDeg(arctan2(toFloat(w[2]), toFloat(w[1]))),
                     surprise: loss(S, street.kind, w), textbook: textbookLoss(S, street.kind, w))
let across = if widest.angle > 180.0: widest.angle - 360.0 else: widest.angle
doAssert firstNan > 10_000 and looks[^1].textbook.isNaN
for k in 1 ..< looks.len - 1: doAssert abs(looks[k + 1].angle - across) < abs(looks[k].angle - across)

nbNote(&"""
- **The whole of the learning is four lines** of nimarray, and they read like the formula. Three more columns, and the same
  four lines draw a circle.
- **It finds scikit-learn's line.** On the overlapping points the two agree to six decimals, once scikit-learn is told not to
  hold its weights back.
- **The size of a step decides everything about the time.** The same line takes {thousands(small.steps)} steps, {good.steps} or {large.steps}. With steps
  twice as long as the last, it never arrives.
- **When a line can get every point right, the learning never ends.** After a hundred thousand steps it is still turning, towards the
  middle of the widest street between the two clouds.
- **The textbook's formula for the loss breaks on the way there**: from about step {thousands(firstNan)} it says `nan`, with nothing wrong in the weights.
""", nkDone, "What was found")

nbText: &"""
## How a line can be surprised

A line on a board is three numbers, the **weights**: one for itself, one for how far across a point is, one for how far up.
Multiply each by its part of a point, add, and you have a score. Zero is on the line, above zero is the discs' side, and the
farther from zero, the farther from the line.

The score becomes a chance, between 0 and 1, through a curve shaped like an S:
"""

nbCode:
  let score = asarray(@[-4.0, -1.0, 0.0, 1.0, 4.0])
  echo round(1 / (1 + exp(-score)) * 100) / 100     # how sure it is of a disc

nbText: &"""
Now show it the answer. A disc it had called a disc at 0.98 is no surprise. A disc at 0.02 is a big one. The **surprise** on the board is minus the
logarithm of the chance it gave to what was true, averaged over the points: 0 for someone always right and certain, {f(ln(2.0), 3)} for someone
who always says fifty-fifty. Books call it the *log loss*, and the whole thing a *logistic regression*.

With all points at once, a row for each in `X`, the chances are one line:

{part("proc chance*")}
## A step

Stand on a hill in fog and you can still walk down: feel with your foot which way the ground falls, take a step, feel again. Here the
place where you stand is the three weights and the height is the surprise. The way the ground falls is the *gradient*, a number
for each weight, and for this surprise it is short:

{part("proc gradient*")}
Read it from the inside. `chance - y` is how wrong each point is, from -1 to 1. `X.T ∙` gives each weight its share of that: a point far
to the right speaks mostly about the second weight. Then the step, against the slope:

{part("proc learn*")}
That is all. Augustin-Louis Cauchy is usually credited with the idea, in 1847.
"""

block:
  var list: seq[(string, string)]
  let w = asarray(@[0.3, -2.0, 2.0])
  for step in 0 .. 1000:
    if step in [0, 5, 20, 1000]:
      list.add ((if step == 0: "at the start" else: &"after {thousands(step)} steps"), belief(w, straight) & cloudDots)
    discard learn(X, y, w, 1.0)
  nbSvg(boards(list, "Four boards: the line at the start, after 5, 20 and 1,000 steps"),
    "**The line finds its place.** From a line that leans the wrong way to one that has the best of it. The first steps are the big ones. After 20 the line has turned past level, and the last quarter of the way takes hundreds: near the bottom the ground is nearly flat, so the steps get short.")

let sureW = asarray(mixedStraight)
let rested = learnFrom(X, y, 10.0, 100_000)
nbText: &"""
This hill has one valley and no other hollow to be stuck in, so where you start does not matter. {toInt(sum((X ∙ good.w > 0) != (y > 0)))} of
the {y.shape[0]} points stay on the wrong side, and no line does away with the surprise.

### Is it the right line?

scikit-learn {sklearnVersion}, the library this project wants to bring to Nim, was given the same points. They are the same to the last digits, since nimarray draws
NumPy's random numbers. The weights:

| | itself | across | up |
|---|---:|---:|---:|
| the line above, at rest | {f(toFloat(good.w[0]), 4)} | {f(toFloat(good.w[1]), 4)} | {f(toFloat(good.w[2]), 4)} |
| scikit-learn, told not to hold back | {f(mixedStraight[0], 4)} | {f(mixedStraight[1], 4)} | {f(mixedStraight[2], 4)} |
| scikit-learn, told nothing | {f(mixedDefault[0], 4)} | {f(mixedDefault[1], 4)} | {f(mixedDefault[2], 4)} |

The board says *at rest* when no slope is steeper than 0.0001, which is also scikit-learn's own default for stopping. The first two rows show what that
means: the walk stopped {f(away(good.w, mixedStraight), 3)} short. Walk on until the slope is a billionth and all six decimals agree.

The last row is another line altogether. Unless told otherwise, scikit-learn adds a **penalty** on large weights (all but the first), so it is
never as sure as the points would allow. We come back to why.

## How long a step?

The slope says which way, not how far. Try the three buttons:

| length of a step | steps until it rests |
|---:|---:|
| 0.1, *small steps* | {thousands(small.steps)} |
| 1, *good* | {thousands(good.steps)} |
| 10 | {thousands(large.steps)} |
| 20, *too big* | never |

Ten times longer is ten times faster, until it is not. At 20 the step goes over the bottom of the valley and lands on the other
side, just as high. From there it jumps back:
"""

block:
  discard learn(X, y, tooBig.w, 20.0)
  let first = copy(tooBig.w)
  discard learn(X, y, tooBig.w, 20.0)
  let second = copy(tooBig.w)
  discard learn(X, y, tooBig.w, 20.0)
  doAssert away(tooBig.w, toFloats(first)) < 1e-6 and away(second, toFloats(first)) > 1.0
  nbSvg(boards([("after 2,001 steps", belief(first, straight) & cloudDots), ("after 2,002 steps", belief(second, straight) & cloudDots)],
    "Two boards: two lines on either side of the best one"),
    "**Two lines, for ever.** With steps of 20 the regression comes to neither rest nor ruin. It goes back and forth between these two.")

var unitRows = ""
for scale in [1.0, 10.0, 100.0]:
  let U = X * asarray(@[1.0, scale, 1.0])
  var best = (steps: 20_000, rate: 0.0)
  for rate in [10.0, 1.0, 0.1, 0.01, 0.001]:
    let run = learnFrom(U, y, rate, best.steps)
    if run.steps < best.steps: best = (run.steps, rate)
  let unit = if scale == 1.0: "in the unit of the board" elif scale == 10.0: "in tenths of it" else: "in hundredths"
  unitRows.add &"| {unit} | " & (if best.rate == 0.0: "none came to rest | over 20,000 |\n" else: &"{best.rate:g} | {thousands(best.steps)} |\n")

nbText: &"""
### The unit matters too

The board goes from -1 to 1 both ways, and that is a choice which made this easy. Say *across* had been measured in smaller units, as centimetres
instead of metres. The points are the same and so is the best line, but the valley becomes a gorge: steep across, nearly flat along. A step short
enough not to jump the gorge is far too short to get along it. The best of five lengths, from 10 down to 0.001:

| *across* measured | best length | steps |
|---|---:|---:|
{unitRows}
This is why books tell you to bring every column to the same size before learning, and why the
[collection of formulas](../how-array-formulas-are-written/) has a `standardize`. It is also why a better walk than this plain one is worth having. scikit-learn's default remembers its last few steps and guesses the shape of the valley from them, which
is [the next step](../../roadmap/) of this phase.

## The line that never rests

Now two clouds with an empty street between them. Any line down that street gets every point right. The learning could stop, and it does not:
"""

block:
  let (c, s) = (cos(degToRad(widest.angle)), sin(degToRad(widest.angle)))
  let middle = line(asarray(@[-widest.offset, c, s]), straight)
  let points = dots(toFloats(street.xy), toFloats(street.kind))
  var list: seq[(string, string)]
  for k in [1, 2, 3, 4]: list.add (&"after {thousands(looks[k].steps)}", middle & belief(looks[k].w, straight) & points)
  nbSvg(boards(list, "Four boards: the line after 100, 1,000, 10,000 and 100,000 steps, beside the middle of the widest street"),
    "**Turning to the widest street.** The green band is the middle of the widest street, found by trying every direction. The black line had almost all points right after a hundred steps and needs ages to lie down on the green one.")

var streetRows = ""
for l in looks:
  streetRows.add &"| {thousands(l.steps)} | {f(l.angle, 1)}° | {f(l.surprise, 4)} | " & (if l.textbook.isNaN: "nan" else: f(l.textbook, 4)) & " |\n"

nbText: &"""
Once every point is on its side, being surer always costs less surprise. Double all the weights: the line stays where it is, and every
chance moves closer to 0 or 1. So there is no lowest place. The valley goes down for ever, more and more gently.

And yet the walk goes somewhere. The surest weights are held back by the few points nearest to the line, so the line turns to be as far
from those as it can, which is the middle of the widest street. In 2018 Daniel Soudry, Elad Hoffer, Mor Shpigel Nacson, Suriya Gunasekar and Nathan Srebro proved that this happens whenever there is a street and the steps are short enough, and
how slowly: the distance to that direction shrinks like one over the *logarithm* of the steps. Ten times the steps buys about
as much as the ten times before. The way straight across the widest street here is at {f(across, 1)}°:

| steps | the line's angle | surprise | surprise, by the textbook |
|---:|---:|---:|---:|
{streetRows}
(One detail: their street is measured with the line's own weight counted in, which favours streets near the middle of the board. Ours
passes close to it, and a search over both gave the same angle to a tenth of a degree.)

**So where it stops is not in the points.** It is in the rule for stopping, or in a penalty. With the penalty scikit-learn has by default, there is a lowest place
again, and the answer is a modest one: {f(apartDefault[1], 2)} for *across*, where our walk was at {int(round(toFloat(looks[^1].w[1])))} and rising.

### The surprise that was not a number

The last column went wrong first in a test, and it is worth a look. The formula in most books, and in our collection, is

{part("proc textbookLoss*")}
A point at 40 from the line has a chance that differs from 1 by less than a float can hold. So `1 - p` is 0, its logarithm is minus infinity, and
that is multiplied by the 0 of `1 - y`. Zero times infinity is not a number, and one such point spoils the mean:
"""

nbCode:
  let farAway = asarray(@[@[1.0, 40.0]])      # one point, far on the right side
  let itsKind = asarray(@[1.0])
  let weights = asarray(@[0.0, 1.0])
  echo textbookLoss(farAway, itsKind, weights)
  echo loss(farAway, itsKind, weights)

nbText: &"""
The remedy is to do the logarithm on paper, before the numbers are lost. What remains is `logaddexp`, a function the standard has for this:

{part("proc loss*")}
The *steps* never needed the loss, so the line was fine all along. A program that looks at the loss to decide when to stop would have been lost.

## A line that bends

No straight line parts a ring from its middle. But the regression never asked what the columns of `X` are. Give it three more, the squares and the product
of the two coordinates, and "zero is on the line" becomes the equation of a circle, an ellipse or any curve of that family:

{part("proc columns*")}
"""

block:
  let p = ring()
  let points = dots(toFloats(p.xy), toFloats(p.kind))
  let one = learnFrom(columns(p.xy, straight), p.kind, 1.0, 2000)
  let two = learnFrom(columns(p.xy, curved), p.kind, 1.0, 2000)
  let missed = toInt(sum((columns(p.xy, straight) ∙ one.w > 0) != (p.kind > 0)))
  nbSvg(boards([("three columns", belief(one.w, straight) & points), ("six columns", belief(two.w, curved) & points)],
    "Two boards with a ring of squares around discs: a straight line, and a closed curve around the discs"),
    &"**The same four lines of code.** With three columns {missed} of {p.kind.shape[0]} points are on the wrong side and the tiles stay pale: it knows that it does not know. With six, none are.")

nbText: &"""
The step did not change by a letter. This is most of the craft in old-school learning: choose the columns well, and a line is enough.

## What a step costs

Microseconds for one step with three columns:

| points | nimarray, C | loops, C | NumPy | nimarray, browser | loops, browser |
|---:|---:|---:|---:|---:|---:|
| 28 | {us(time("nimarray, C", 28, "learn"))} | {us(time("nimarray, C", 28, "loops"))} | {us(time("NumPy", 28, "learn"))} | {us(time("nimarray, JavaScript", 28, "learn"))} | {us(time("nimarray, JavaScript", 28, "loops"))} |
| 28,000 | {us(time("nimarray, C", 28000, "learn"))} | {us(time("nimarray, C", 28000, "loops"))} | {us(time("NumPy", 28000, "learn"))} | {us(time("nimarray, JavaScript", 28000, "learn"))} | {us(time("nimarray, JavaScript", 28000, "loops"))} |

On 28 points most of the time goes into making small arrays and not into arithmetic, so loops are {int(round(time("nimarray, C", 28, "learn") / time("nimarray, C", 28, "loops")))} times
faster, and nimarray is ahead of NumPy. On 28,000 it is {f(time("nimarray, C", 28000, "learn") / time("NumPy", 28000, "learn"), 1)} times behind, as the plan of this phase
[measured](../two-ways-from-here/) for a wider table. In the page none of this is felt: drawing the board takes {f(measured["ways"][1]["frame"].getFloat / 1e6, 1)} milliseconds, as long as {int(round(measured["ways"][1]["frame"].getFloat / time("nimarray, JavaScript", 28, "learn") / 10.0)) * 10} steps.

## What was checked, and what was not

The check runs again when this page is built:
"""

nbCode:
  echo checkLearn()

nbText: &"""
- The gradient was compared with the slope of the loss, measured by nudging each weight.
- A hundred steps agree with plain loops to 13 decimals, straight and curved, and on the backend that only records they are the same bits as on the CPU.
- At rest, both lines on the overlapping points are scikit-learn's: within 0.000001 for the straight one, 0.00001 for the curved.
- The same check passes on Nim, with `nim js` and on Nimony.
- The timings were taken once, on {measured["machine"].getStr}, a machine shared with others. Read the ratios.
- The theorem of 2018 was read, not proved. Our hundred thousand steps go the way it says and are far from arriving.
- The penalty was not built. That is the task of the phase's own regression.

## What this taught nimarray

Nothing changes in `src/`. The lessons are filed in the steps of the [roadmap](../../roadmap/) that need them:

1. **`w -= step` stops on a backend that cannot be written to**, and it is the first way anyone would write a step. `w = w - step` runs everywhere. An
   optimiser that should run on any backend has to be written that way. It is in the step *An optimiser*.
2. **The loss needs `logaddexp`.** The textbook's formula gives `nan` in an ordinary fit. It is in the step *A logistic regression*.
3. **Points that can be parted have no answer to compare**, unless there is a penalty. Two correct programs may differ there as much as they like. It is
   in the same step, for the choice of its tests.
4. **The names are the ones you guess.** `stack`, `tile`, `linspace`, `logaddexp(0.0, z)` with a plain number: written as in NumPy, and right the first time. One
   was not: `stack([a, b])` takes the brackets alone, `asarray([1.0, 2.0])` wants `@[1.0, 2.0]`. It is in the step that gathers what the phase found awkward.
5. **A figure that moves must not replace its own buttons.** A button drawn anew between the finger's down and up is never pressed. Here only the
   picture and the numbers are written again. It is in the [guidelines](../../side-quests/) for side quests.

Two side quests are proposed:

- **A step too big.** With steps of 20 the line jumps between two places. With 22 it no longer repeats every second step, and with 25 we saw no pattern in eight. Draw where it lands for
  every length of step, and see whether the famous picture of order turning into chaos is hiding in a logistic regression.
- **Let it find its own columns.** We gave the line its squares. A small neural network makes its own columns, and learns them with the same
  walk. Two layers, the gradient worked out by hand, on this board.

## Sources

- Daniel Soudry, Elad Hoffer, Mor Shpigel Nacson, Suriya Gunasekar and Nathan Srebro, [*The Implicit Bias of Gradient Descent on Separable
  Data*](https://arxiv.org/abs/1710.10345), Journal of Machine Learning Research 19, 2018: the widest street, and how slowly it is reached.
- scikit-learn, [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/d7914e80432c3d0ae44911ab67b4aeb0e3c2d391/sklearn/linear_model/_logistic.py), for the
  default tolerance of 0.0001 and the penalty; scikit-learn {sklearnVersion}, asked for its lines (`oracle.py`).
- Wikipedia, [*Gradient descent*](https://en.wikipedia.org/wiki/Gradient_descent), for Cauchy, and [*Logistic regression*](https://en.wikipedia.org/wiki/Logistic_regression).
- The board owes its idea to TensorFlow's [Neural Network Playground](https://github.com/tensorflow/playground), where a network learns to colour a plane in the browser. No code
  or picture was taken from it.
- This repository: [Two ways from here](../two-ways-from-here/), which proposed this quest, and [The same random numbers](../the-same-random-numbers/).
"""

nbAppScript "data/watch_a_line_learn/app.nim"

nbSave
