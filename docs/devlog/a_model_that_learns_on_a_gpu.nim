## devlog: 26 Dec 2026 23:15 build.33 | A model that learns on a GPU | A logistic regression waited for the GPU 124 times to take nine steps. Where its optimiser should live, what to believe when the loss stops moving, and from which size the GPU wins.
## kind: build
import std/[os, strformat, strutils, tables, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_model_that_learns_on_a_gpu"

# ---- the times on the Mac, in milliseconds: the better of two runs, and what the backend counted
type Fit = object
  ms: float
  steps, waits: int
var fits: Table[string, Fit]
block:
  var before = false
  for line in readFile(here / "mac.txt").splitLines:
    if line.startsWith("====="): before = "before" in line
    let p = line.split(" | ")
    if p.len < 7: continue
    let key = (@[p[0], p[1], p[2], p[3], p[4]] & (if before: @["before"] else: @[])).join("|")
    let ms = parseFloat(p[5])
    if key notin fits or ms < fits[key].ms:
      fits[key] = Fit(ms: ms, steps: parseInt(p[6]), waits: (if p.len > 7: parseInt(p[7]) else: 0))

const (processor, gpu, trip) = ("cpu float32", "gpu float32", "gpu float32, the trip too")
const (theirs, torch) = ("scikit-learn, NumPy", "scikit-learn, PyTorch on the GPU")
proc regression(rows, columns, classes: int; who: string): Fit = fits[["regression", $rows, $columns, $classes, who].join("|")]
proc directions(rows, columns: int; who: string): Fit = fits[["pca", $rows, $columns, "0", who].join("|")]
proc shown(x: float): string = formatFloat(x, ffDecimal, if x < 10: 1 else: 0).strip(chars = {'.'}, leading = false)
proc ms(f: Fit): string = shown(f.ms)
proc times(a, b: Fit): string = shown(a.ms / b.ms)

# ---- the walk of the fit with uneven columns: the distance from the lowest point after each step
var walks: Table[string, seq[float]]
block:
  var part = ""
  for line in readFile(here / "walk.txt").splitLines:
    if line.startsWith("====="): part = line[6 .. ^1]
    let p = line.split(" | ")
    if p.len == 4 and p[3] == "out of steps": walks.mgetOrPut(part & " " & p[0], @[]).add parseFloat(p[2])
var nine: Table[string, seq[string]]
block:
  var part = ""
  for line in readFile(here / "nine.txt").splitLines:
    if line.startsWith("====="): part = line[6 .. ^1]
    let p = line.split(" | ")
    if p.len > 4 and p[0] == "uneven-columns": nine[part] = p
let (oldWalk, newWalk, wideWalk) = (walks["before dtFloat32"], walks["now dtFloat32"], walks["now dtFloat64"])
doAssert walks["before dtFloat64"] == wideWalk, "the walk in float64 has changed"
let theirOff = parseFloat(nine["scikit-learn"][3].split(' ')[1])
proc inThousand(x: float): string = shown(x * 1000)

let small = regression(1000, 32, 2, gpu)
let smallBefore = regression(1000, 32, 2, gpu & "|before")
let (middle, middleBefore) = (regression(100_000, 32, 8, gpu), regression(100_000, 32, 8, gpu & "|before"))
let (middleCpu, middleTheirs, middleTorch) = (regression(100_000, 32, 8, processor), regression(100_000, 32, 8, theirs), regression(100_000, 32, 8, torch))
doAssert middle.ms < middleTorch.ms and middle.ms < middleTheirs.ms and middle.ms < middleCpu.ms

proc copied(first, last: string): string =
  ## The lines of that_day.nim from the one that starts with `first` to the one before `last`.
  var inside = false
  for line in readFile(here / "that_day.nim").splitLines:
    if line.startsWith(first): inside = true
    elif inside and line.startsWith(last): return result.strip(leading = false)
    if inside: result.add line & "\n"
  doAssert false, "that_day.nim has no " & first

nbText: &"""
A logistic regression is a model that learns to tell classes apart: this mail is spam, that one is not. narry has one in `examples/`, written as a user would write it, and it now learns on a GPU too. It ran there from the start, and badly.

What came out, on GitHub's Mac:

- **With 100,000 rows, 32 columns and 8 classes a fit takes {ms(middle)} ms.** It took {ms(middleBefore)} on the GPU before, and takes {ms(middleCpu)} on narry's processor loops. scikit-learn takes {ms(middleTheirs)} on the processor, and {ms(middleTorch)} on the same GPU through PyTorch.
- **The GPU was not slow. It was asked too often.** Nine steps waited for it {smallBefore.waits} times. Now they wait {small.waits} times.
- **One fit of nine stopped too early in `float32`**, a tenth away from the answer. It arrives now, nearer than scikit-learn's own does in `float32`.
- **On small tables the processor wins, by a lot.** With 1,000 rows it takes {ms(regression(1000, 32, 2, processor))} ms, and the GPU {ms(small)}.

## How a model learns

The table `X` has a row for each mail and a column for each thing we count in it. The model has one number for each column, a *coefficient*: how much that thing speaks for spam. To learn is to find good coefficients.

It goes in steps. The *loss* is one number that says how surprised the model is by the true classes, and lower is better. Its *slopes* say, for each coefficient, which way the loss goes down. A program called an *optimiser* looks at the loss and the slopes, moves the coefficients, and looks again, until the slopes are almost flat. Ours is L-BFGS, the one scikit-learn uses, and it takes [the same steps as SciPy's](../an-optimiser-beside-scipys/).

So there are two kinds of numbers. The table is large, and each look reads all of it. The coefficients are few, here 33, and the optimiser is busy with them all the time.

## Who waits for whom

When a program reads a number that the GPU has computed, it must stop until the GPU is done. On this Mac that is about [a millisecond](../an-array-in-a-gpu/#what-a-wait-costs), whatever the size.

L-BFGS remembers its last ten steps, and compares the slopes with each of them to choose a direction. Each comparison is a small product, whose answer it needs before the next one. That is up to twenty numbers read in a step. When everything is on the GPU, each of them is a wait, to multiply 33 numbers by 33.
"""

nbMermaid("""
flowchart TB
  subgraph G["The GPU"]
    L["The loss and its slopes, from all the rows"]
  end
  subgraph P["The processor"]
    O["The optimiser chooses the next coefficients"]
  end
  O -->|"33 coefficients"| L
  L -->|"33 slopes and the loss: one wait"| O
""", "One look, now. The rows never move. What travels is as long as the coefficients.")

nbText: &"""
The table stays on the GPU, and the optimiser lives with the processor. In the example this is one word, `bkCpu`, and two calls of `to`, which takes an array from one backend to another:

```nim
{copied("  # the optimiser reads", "# ---- examples/scipy")}
```

`slopesAndLoss` returns one array, the slopes and then the loss, because two arrays would be two waits. When the rows are with the processor too, `to` has nothing to do.

It is also what scikit-learn does. When it is given PyTorch arrays it computes the loss on the GPU, and SciPy walks on the processor. We read it in its source after we had arrived at the same place.
"""

nbFold "The loss and its slopes, in one array":
  nbText: "```nim\n" & copied("proc slopesAndLoss", "# the walk") & "\n```\n\n`logaddexpAndExpit` and `logsumexpAndSoftmax` give two answers from the same exponentials, which are most of the work."

nbText: &"""
**A direct road.** `to` used to turn every number into 64 bits and back, on any trip between two backends. Between the GPU and the processor it now copies the memory as it is:

```nim
{copied("proc gpuToCpu", "# the end of the file")}
```

Any backend can have two such procedures, as [the page Backends](../../backends/#adding-your-own) says. Without them the numbers take the long way, which always works.

**The labels were sorted twice.** To find the classes the example called `uniqueInverse`, which says for each row which class it has. It sorts, and sorting is done by the processor, so the labels went back and forth. `uniqueValues` sorts once, and the rest is a comparison, `y == classes`, that the GPU does. With a million rows the labels now take half the time.

## When the loss stops moving

A `float32` has seven digits. Near the lowest point a step may lower the loss by less than the seventh. Then the loss after the step is the same number as before, and an optimiser that asks only *did it go down?* hears no, and stops.

In [the plan](../the-plan-for-a-gpu/) one test of nine did that. Its three columns are of very different sizes, one 10,000 times another. The ground around the answer is a long, flat valley, and the walk stopped at its entrance.
"""

proc chart(): string =
  const (left, right, top, bottom) = (46.0, 334.0, 12.0, 222.0)
  proc px(step: int): float = left + float(step - 1) / 47 * (right - left)
  proc py(off: float): float = top - log10(off) / 5 * (bottom - top)
  proc one(x: float): string = formatFloat(x, ffDecimal, 1)
  for (off, words) in [(1.0, "1"), (0.1, "0.1"), (0.01, "0.01"), (0.001, "0.001"), (0.0001, "0.0001"), (0.00001, "0.00001")]:
    result.add &"""<line x1="{one(left)}" x2="{one(right)}" y1="{one(py(off))}" y2="{one(py(off))}" stroke="var(--line)"/><text x="{one(left - 5)}" y="{one(py(off) + 4)}" text-anchor="end" font-size="10">{words}</text>"""
  for step in [1, 10, 20, 30, 40]:
    result.add &"""<text x="{one(px(step))}" y="{one(bottom + 15)}" text-anchor="middle" font-size="10">{step}</text>"""
  result.add &"""<text x="{one(right)}" y="{one(bottom + 15)}" text-anchor="end" font-size="10">steps</text>"""
  var y = bottom + 38
  for (walk, words, colour, dash) in [(newWalk, "float32, now", "var(--secondary)", ""), (wideWalk, "float64, as SciPy walks", "var(--ink)", "3 4"), (oldWalk, "float32, before: it stops here", "var(--primary)", "")]:
    var points: seq[string]
    for k, off in walk: points.add one(px(k + 1)) & "," & one(py(off))
    let line = "stroke=\"" & colour & "\" stroke-width=\"" & (if dash.len > 0: "1.8" else: "2.6") & "\" fill=\"none\"" & (if dash.len > 0: " stroke-dasharray=\"" & dash & "\"" else: "")
    result.add "<polyline points=\"" & points.join(" ") & "\" " & line & "/>"
    if dash.len == 0: result.add &"""<rect x="{one(px(walk.len) - 4)}" y="{one(py(walk[^1]) - 4)}" width="8" height="8" fill="{colour}"/>"""
    result.add &"""<line x1="{one(left)}" x2="{one(left + 26)}" y1="{one(y - 4)}" y2="{one(y - 4)}" {line}/><text x="{one(left + 34)}" y="{one(y)}" font-size="11">{words}</text>"""
    y += 18
  result = &"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 346 {int(y)}" role="img" aria-label="The distance from the answer after each step, for three walks" fill="currentColor">{result}</svg>"""
nbSvg(chart(), &"How far the coefficients are from the best ones after each step, as a part of the largest. Lower is better, and each line of the grid is ten times nearer. All three walk together until step {oldWalk.len}, on the flat.")
nbHowMade: &"""
1. The best coefficients of this case are known to 50 digits (`tools/fits.py`).
2. `walk.nim` fits the same table with at most 1 step, then 2, then 3, and prints the distance each time, in both dtypes. It ran on the library before this step and after it, and `walk.txt` has what it printed.
3. The picture draws those lines, with the distance in powers of ten:

```nim
{codeOf("", "chart")}
```
"""

nbText: &"""
The slopes still know. Each of them is a sum of its own, small near the bottom, and a small number in `float32` has its seven digits too. If the ground falls by 3 for each metre where a step begins, and by 1 where it ends, it fell by about 2 for each metre in between. So the mean of the two slopes, times the length of the step, is how far down it went. That needs no subtraction of two nearly equal numbers:

```nim
{copied("proc seen", "# ---- src")}
```

It is used only when the loss has moved by no more than 16 units of its last digit, and only in `float32`. In `float64` the steps are SciPy's, as before.

| the fit with uneven columns, in `float32` | steps | from the best coefficients |
| --- | --- | --- |
| narry, before | {nine["before"][2]} | {inThousand(oldWalk[^1])} parts in 1,000 |
| scikit-learn 1.10 | {nine["scikit-learn"][2]} | {inThousand(theirOff)} parts in 1,000 |
| narry, now | {nine["now"][2]} | {formatFloat(newWalk[^1] * 1000, ffDecimal, 2)} parts in 1,000 |

The other eight take the same steps as in `float64`. This is a difference from SciPy that we want, and [decision 0124](../../decisions/#0124-the-rows-are-on-the-gpu-the-optimiser-s-few-numbers-with-the-processor) proposes it.

## From which size

The same tables for everybody, of random numbers, with `float32` in all of them. The rows are where the fit runs. Every program takes the same number of steps, but for one fit where scikit-learn takes {regression(100_000, 32, 8, theirs).steps} and the others {middle.steps}.
"""

block:
  type Row = object
    what, cpu, gpu, numpy, torch: string
  proc row(what: string; get: proc (who: string): Fit): Row =
    var best = 1e9
    for who in [processor, gpu, theirs, torch]: best = min(best, get(who).ms)
    proc cell(who: string): string = (if get(who).ms == best: "**" & ms(get(who)) & "**" else: ms(get(who)))
    Row(what: what, cpu: cell(processor), gpu: cell(gpu), numpy: cell(theirs), torch: cell(torch))
  var rows: seq[Row]
  for (columns, classes) in [(32, 2), (32, 8), (256, 2)]:
    for n in [1000, 10_000, 100_000, 1_000_000]:
      if columns * n > 64_000_000: continue
      rows.add row(insertSep($n, ',') & (if n == 1000: &" rows, {columns} columns, {classes} classes" else: ""),
                   proc (who: string): Fit = regression(n, columns, classes, who))
  let t = tabella(rows):
    tabHeader "Logistic regression on GitHub's Mac", "milliseconds for a whole fit, the best of six; bold is the fastest of its row"
    tabSpanner("narry", columns = ["cpu", "gpu"])
    tabSpanner("scikit-learn", columns = ["numpy", "torch"])
    colsLabel {"what": "", "cpu": "processor", "gpu": "GPU", "numpy": "NumPy", "torch": "GPU"}
    fmtMarkdown ["cpu", "gpu", "numpy", "torch"]
    colsAlign(alRight, ["cpu", "gpu", "numpy", "torch"])
    colsWidth {"what": "32%", "cpu": "19%", "gpu": "16%", "numpy": "17%", "torch": "16%"}
    optCssTheme()
  nbTable t

nbText: &"""
**With two classes the GPU wins late**, between a hundred thousand rows and a million. There is little to compute for each row, and a processor is good at little. **With eight classes it wins soon**: at 10,000 rows it is level with narry's processor loops, and at 100,000 it is {times(middleCpu, middle)} times faster. What counts is not how many rows there are but how much work each number that is read gives.

Taking the rows there first adds little: {ms(regression(100_000, 32, 8, trip))} ms in place of {ms(middle)} in the fit of 100,000 rows and 8 classes.

**Beside PyTorch** narry is faster up to a hundred thousand rows with 32 columns, where waits and small kernels count, and PyTorch is faster at a million, where only the kernels do. Its fit of a million rows and 8 classes takes {ms(regression(1_000_000, 32, 8, torch))} ms, and ours {ms(regression(1_000_000, 32, 8, gpu))}. scikit-learn's GPU support is young too, and this Mac is a slice of a shared machine, whose times move by a third from one run to the next.

## The other model: a PCA

A PCA finds the directions in which the rows differ most, so that many columns become a few. For a tall table it needs one product on the GPU, `X.T ∙ X`, and then the directions of a small square table. The second part is plain Nim on the processor, for every backend.

It needed no change. In milliseconds, on the same Mac:

| | narry, processor | narry, GPU | scikit-learn, NumPy | scikit-learn, GPU |
| --- | --- | --- | --- | --- |
""" & (block:
  var lines = ""
  for (n, d) in [(1000, 256), (100_000, 32), (100_000, 256), (1_000_000, 32)]:
    lines.add &"| {insertSep($n, ',')} by {d} | {ms(directions(n, d, processor))} | {ms(directions(n, d, gpu))} | {ms(directions(n, d, theirs))} | {ms(directions(n, d, torch))} |\n"
  lines) & &"""

In the last three lines the product is most of the work, and the GPU is two to three times faster than narry's processor loops. NumPy, with Apple's own library on the processor, is still the fastest in every line.

The first line is the lesson. With 1,000 rows and 256 columns the table is not tall, so narry takes its singular values instead, which are found by plain Nim on the processor whatever the backend. That is {ms(directions(1000, 256, processor))} ms where NumPy, with LAPACK, needs {ms(directions(1000, 256, theirs))}. No GPU helps there.

## What this changes for narry

- The logistic regression waits once for each look, on any backend that lives elsewhere. The rule for the next model with an optimiser is in [decision 0124](../../decisions/#0124-the-rows-are-on-the-gpu-the-optimiser-s-few-numbers-with-the-processor).
- In `float32` all nine fits arrive, and a test holds them to it.
- `to` between the GPU and the processor copies memory. A backend from outside can do the same with two procedures.
- On the GPU of the tests, on Linux and on the Mac, both models give the answers they give in `float32` on the processor: the regression within a thousandth of the largest coefficient, the PCA's directions too.

Not tried: an NVIDIA or AMD card, and a Mac that is not shared.

## Sources

- scikit-learn 1.10, [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_logistic.py): the optimiser is SciPy's, on NumPy arrays, and the loss is computed where the rows are.
- scikit-learn, [Array API support](https://scikit-learn.org/stable/modules/array_api.html): which of its models take PyTorch arrays, and how to turn it on.
- J. Nocedal and S. Wright, *Numerical Optimization*, chapter 7: L-BFGS, and its memory of steps.
- W. Hager and H. Zhang, [A survey of nonlinear conjugate gradient methods](https://people.clas.ufl.edu/hager/files/cg_survey.pdf): near a minimum their search also leaves the function and looks at the slopes, which can be computed with more digits. We know it from a search and a summary, and have not read it whole.
"""

nbSave
