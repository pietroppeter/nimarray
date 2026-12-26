## devlog: 26 Dec 2026 15:15 build.29 | A backend with no float64 | A graphics card has no numbers of 64 bits, and narry took them for granted in every function that makes an array. Now each backend says what it has, and 51 of our 56 formulas run on one with 32 bits without a change.
## kind: build
import std/[os, strformat, strutils, tables, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_backend_with_no_float64"

proc part(file, first, last: string): string =
  ## The lines of a file of the data folder from the one that starts with `first` to the one that starts with `last`.
  var inside = false
  for line in readFile(here / file).splitLines:
    if line.startsWith(first): inside = true
    if inside: result.add line & "\n"
    if inside and line.startsWith(last): return result.strip
  doAssert false, file & " has no " & first

# ---- the fits
type Fit = object
  name, ours, theirs, why, coef, chance: string
proc scientific(x: float): string =
  ## A distance as one part in so many, with one digit.
  if x > 0.01: return $int(round(x * 100)) & "%"
  let unit = pow(10.0, floor(log10(1 / x)))
  let parts = int(round(1 / x / unit) * unit)
  if parts >= 1_000_000: "1 in " & $(parts div 1_000_000) & " million" else: "1 in " & insertSep($parts, ',')
var fits: seq[Fit]
for line in readFile(here / "fits.txt").splitLines:
  if line.startsWith("#") or line.len == 0: continue
  let words = line.split(" ")
  if "scikit-learn" in line: fits.add Fit(name: words[0].replace("-", " "), ours: words[1], theirs: words[4].strip(chars = {','}), why: line.split(", ")[^1])
  elif " coef: " in line: fits[^1].coef = scientific(parseFloat(words[^1]))
  else: fits[^1].chance = scientific(parseFloat(words[^1]))
var sameSteps = 0
for f in fits:
  if f.ours == f.theirs: inc sameSteps

# ---- what a check costs
var before, after: OrderedTable[string, float]
for line in readFile(here / "cost.txt").splitLines:
  let p = line.split(" | ")
  if p.len != 2: continue
  let (name, time) = (p[1].rsplit(' ', 1)[0], parseFloat(p[1].rsplit(' ', 1)[1]))
  if p[0] == "before": before[name] = min(before.getOrDefault(name, 1e9), time)
  else: after[name] = min(after.getOrDefault(name, 1e9), time)
var most = 0.0
for name, time in before: most = max(most, after[name] - time)

nbText: &"""
A computer keeps a number in a fixed number of bits. `float64` has 64, and holds about 16 digits; `float32` has half of them, and holds 7. NumPy makes `float64` when nobody says otherwise, and narry does
the same. A graphics card, which this phase of narry is about, mostly has no `float64` at all, and through WebGPU, the way in we chose, no number of 64 bits of any kind.

So before a line for a graphics card is written, one question has to have an answer everywhere in the library: **what is `zeros(3)` where `float64` does not exist?** This step gives it, with no graphics card
in sight: a small backend, `half`, computes on the processor and refuses everything wider than 32 bits.

What came out:

- **A program that names no dtype runs there as it is.** Of the 56 formulas we collected from scikit-learn, SciPy and textbooks, 51 run without a change of a letter, and their answers agree with NumPy's to 6 digits. Four of the others need complex numbers, which `half` lacks, and one names `float64`.
- **A dtype that is named is never changed behind your back.** It fails, and says what there is instead.
- **NumPy's cases agree too**: {insertSep("6494", ',')} of our {insertSep("19356", ',')} can be put to a backend with four dtypes, and all of them pass.
- **scikit-learn's logistic regression, in half the digits, takes the same steps** in {sameSteps} fits of {fits.len}. The ninth stops early, and the reason is worth knowing before a graphics card is blamed for it.
"""

nbNote("""
What should `zeros(3)` answer there? It can be `float32`, the most the backend has, or it can fail until the program writes `dtFloat32`, so that nobody gets fewer digits without having asked. The second needs one procedure to answer
differently (`fitted`, below).

**Pietro's answer** (26 December 2026): yes, `float32` there. [Decision 0115](../../decisions/#0115-a-backend-without-64-bits-makes-float32-when-no-dtype-is-asked-for) is accepted, and this post is how it works.
""", nkQuestion, "For Pietro")

nbText: """
## The same program twice

Here is what a user sees. The program makes whole numbers, divides them, and asks a few questions. No line of it names a dtype:
"""
nbText: "```nim\n" & part("same_program.nim", "proc show", "show(bkHalf)") & "\n```"
nbText: "```text\n" & part("same_program.txt", "bkCpu", "  sum of bools") & "\n" & part("same_program.txt", "bkHalf", "  sum of bools") & "\n```"
nbText: """
The questions have the same answers. A seventh has fewer digits: `0.1428571492433548` is the `float32` nearest to 1/7, and only its first seven digits are right.

And when a dtype *is* named:
"""
nbText: "```nim\n" & part("same_program.nim", "try: discard zeros", "except ArrayError as e: echo \"  \", e.msg\nx".split("\nx")[0]) & "\n" & part("same_program.nim", "let measured", "echo \"  \", to(") & "\n```"
nbText: "```text\n" & part("same_program.txt", "a dtype that is named", "  [1.5") & "\n```"
nbText: """
An array does not lose half its digits by being moved, either: the program says `astype`, in the line where it happens.

## Named, or not?

The whole rule fits in a drawing:
"""
nbMermaid("""flowchart TD
  A{Did the program<br>name a dtype?} -- "yes: dtFloat64" --> B{Does the backend<br>have it?}
  A -- "no: zeros(3)" --> C[narry's usual one:<br>float64, int64]
  B -- yes --> D[that dtype]
  B -- no --> E[it fails, and lists<br>the ones there are]
  C --> F{Does the backend<br>have it?}
  F -- yes --> D
  F -- no --> G[its 32-bit one:<br>float32, int32]
""", "A dtype the program names stays as it is. One that narry picks is the backend's own.")
nbText: """
The code is as small as the drawing. A dtype that narry picks goes through the first procedure, and one that the program names through the second:
"""
nbText: "```nim\n" & part("defaults_that_day.nim", "proc fitted", "  of dkComplex") & "\n\n" & part("defaults_that_day.nim", "proc checkHeld", "  fail(") & "\n```"
nbText: """
A backend says what it has in one constant, whose name follows from its own. A backend without it has everything, so those that exist did not change:
"""
nbText: "```nim\n" & part("half_that_day.nim", "const halfDTypes", "const halfDTypes") & "\n```"

nbText: """
## Where a library takes 64 bits for granted

`zeros` is the easy one. The rest of the work was to find every other place where narry chose a dtype and nobody had asked for one. There are more kinds than we expected:

| What the program writes | What narry chose for it |
| --- | --- |
| `zeros(3)`, `linspace(0.0, 1.0, 5)`, a list of floats | `float64` for new numbers |
| `arange(5)`, a list of whole numbers | `int64` for counting |
| `days / 7`, `mean(days)`, `inv(table)` | `float64` for whole numbers that become fractions |
| `sum(days > 3)` | `int64` for a sum of something small, so that it does not overflow |
| `argsort(x)`, `nonzero(x)`, `argmax(x)` | `int64` for positions |
| `x[[2, 0]]`, `x[x > 1]` | `int64` positions, which the brackets make on the way |
| `int32` + `float32` | `float64`, NumPy's own rule for the two together |
| random numbers | `float64` draws, `int64` whole numbers |

The last but one surprised us. No dtype of 64 bits goes in, and one comes out, because a `float32` cannot hold every `int32`. NumPy plays safe and doubles the bits. Where they cannot be doubled the sum is
`float32`, and whole numbers over 16 million lose their last digits in it.

### A default that cannot tell

One pattern had to go. This was `linspace` until this step:

```nim
proc linspace*(start, stop: float; num: int; endpoint = true; dtype = dtFloat64; backend = defaultBackend): Array
```

Inside, `linspace(0, 1, 5, backend = bkHalf)` and `linspace(0, 1, 5, dtype = dtFloat64, backend = bkHalf)` look the same: `dtype` is `float64` in both. The first should give `float32`, and the second should
fail. So `linspace`, `arange`, `eye` and the random whole numbers have two forms now, one without a `dtype` and one that requires it. Programs are written as before.

NumPy and most Python libraries use a value that means *nothing was said*, `dtype=None`. Nim could do it with an `Option`, and then every caller would type `some(dtFloat64)`.

## Do the answers agree?

`half` is the CPU backend behind a door that lets four dtypes through. That is on purpose: when an answer is wrong here, it is narry that took something for granted, and not a graphics card that computes in its own way.

**NumPy's cases.** The referee compares narry with what NumPy answered. A case for `half` is asked with whole numbers in 32 bits when they fit, and NumPy's `float64` answer is rounded to `float32`, with two units in the last
place allowed for what was rounded on the way. The cases that are *about* a dtype it lacks, two of every three, are left out and counted as such.

**narry's own tests** run on it, on Nim, on JavaScript and on Nimony. Those that promise something of a dtype `half` does not have, such as what a cast to `int8` gives, skip it.

**The formulas** are the closest thing we have to a user's program, and they are typed as a user types them. On `half`, 51 of 56 answer, and the worst of them is off by 1 part in 5 million, which is as good as `float32` gets.
The one that names `float64` turns classes into columns of zeros and ones, and says `astype(y == classes, dtFloat64)`. It fails on `half` with the message above. That is the rule working, and it is also a habit to lose:
`where(y == classes, 1.0, 0.0)` names nothing and runs everywhere.

## Learning in half the digits

Our own examples had the same habit. The logistic regression and the optimiser under it turned everything they were given into `float64`, because SciPy's optimiser does. scikit-learn keeps the dtype of the data, and now ours do.
The nine fits we compare with scikit-learn, given `float32` numbers:
"""

block:
  type Row = object
    name, steps, coef, chance: string
  var rows: seq[Row]
  for f in fits: rows.add Row(name: f.name, steps: f.ours & " / " & f.theirs, coef: f.coef, chance: f.chance)
  let t = tabella(rows):
    tabHeader "Nine fits in float32", "beside scikit-learn's in float64; a weight is off beside the largest weight"
    colsLabel {"name": "data", "steps": "steps, ours / theirs", "coef": "weights off by", "chance": "probabilities off by"}
    colsAlign(alRight, ["steps", "coef", "chance"])
    colsWidth {"name": "28%", "steps": "18%", "coef": "26%", "chance": "28%"}
    optCssTheme()
  nbTable t

nbText: """
The steps are the same in eight of nine, one by one, with half the digits. The exception, *uneven columns*, has one column a hundred times larger than the others and one a hundred times smaller.

A fit goes downhill on a **loss**, a number that says how wrong the predictions are, and stops when the ground is flat or when a step no longer lowers the loss. The weight of the tiny column hardly
moves the loss: around step 26 a step lowers it from 0.44603097 to 0.44603095. `float32` cannot tell the two apart. The loss reads the same before and after, and the fit concludes that it has arrived, 19 steps early. The two other
weights are right to three digits, and the one of the tiny column stopped at a third of its value (-0.029, where it should be -0.093). It hardly matters to the answers, so the *probabilities* are off by 1 in 2,000.

A graphics card will do exactly this, and it will not be the card's fault. The remedy is scikit-learn's usual advice, to bring the columns to the same scale first. What a fit should say when its digits run out is a question for the step that fits a model on
a graphics card.

## What it costs everyone else

Every array is now made after a look at what its backend holds, also on the CPU backend, which holds everything. On arrays of three numbers, where nothing else hides it:
"""

block:
  type Row = object
    call, was, now: string
  const said = {"a+b": "a + b", "a*2": "a * 2.0", "w/2": "days / 2", "sum": "sum(days)", "zeros": "zeros([3])", "arange": "arange(3)", "a[a>1]": "a[a > 1.0]"}.toTable
  var rows: seq[Row]
  for name, time in before: rows.add Row(call: "`" & said[name] & "`", was: $int(round(time)), now: $int(round(after[name])))
  let t = tabella(rows):
    tabHeader "Three numbers, in nanoseconds", "Nim 2 on C, the best of 45 rounds"
    colsLabel {"call": "", "was": "before", "now": "after"}
    fmtMarkdown "call"
    colsAlign(alRight, ["was", "now"])
    optCssTheme()
  nbTable t

nbText: &"""
At most {int(ceil(most))} ns on a call. From a few hundred numbers on it cannot be seen.

## What this changes for narry

- A backend can lack dtypes: it names the ones it has in one constant. The page [Backends](../../backends/#a-backend-that-lacks-some-dtypes) says how, and the [user guide](../../guide/#what-an-array-holds-dtypes) how a program asks.
- `half` is in CI, on the three targets, in the same run as the other backend from outside, so it costs seconds and not another build.
- A rule for whoever writes a function: a dtype that nobody named goes through `fitted`, and a `dtype` that may be left out is a second form of the procedure, never a default of `float64`.
- The examples compute in the dtype of their data.
- The next step, a [first backend on a graphics card](../../roadmap/), starts with this question answered and with a list of 6,494 cases that a backend with four dtypes must pass.

## Sources

- The Array API standard, [default data types](https://data-apis.org/array-api/latest/API_specification/data_types.html#default-data-types): they may vary with the device, and a library must say so.
- The WebGPU shading language, [its types](https://www.w3.org/TR/WGSL/#scalar-types): `bool`, `i32`, `u32`, `f32`, and `f16` where the card has it.
- The posts [The plan for a GPU](../the-plan-for-a-gpu/), where the early stop was first seen, [A right answer in float32](../a-right-answer-in-float32/) and [How array formulas are written](../how-array-formulas-are-written/).
- scikit-learn, [Preprocessing data](https://scikit-learn.org/stable/modules/preprocessing.html): why columns are brought to one scale.
"""

nbSave
