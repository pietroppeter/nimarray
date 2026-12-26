## devlog: 26 Dec 2026 19:30 build.31 | One kernel for a whole formula | On a GPU narry now joins the operations of a formula into a single kernel, with the sum at its end. What has to wait for that, why the last bits first moved and then did not, and the times on a Mac.
## kind: build
import std/[os, strformat, strutils, tables, algorithm, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "one_kernel_for_a_whole_formula"

proc part(file, first, last: string): string =
  ## The lines of a file of the data folder from the one that starts with `first` to the next one that starts with `last`.
  var inside = false
  for line in readFile(here / file).splitLines:
    if line.startsWith(first): inside = true
    if inside: result.add line & "\n"
    if inside and line.startsWith(last): return result.strip(leading = false)
  doAssert false, file & " has no " & first

# ---- the times, in microseconds: the better of the runs on each machine
type Time = object
  cpu, each, joined: float
  kernelsEach, kernelsJoined: int
var times: Table[string, Time]
var firsts: Table[string, float]
var gpus: Table[string, string]
for machine in ["mac", "linux"]:
  for line in readFile(here / machine & ".txt").splitLines:
    let p = line.split(" | ")
    if p[0] == "gpu": gpus[machine] = p[1]
    if p[0] == "first":
      let key = machine & "|" & p[1]
      firsts[key] = min(firsts.getOrDefault(key, 1e9), parseFloat(p[3]))
    if p[0] != "time": continue
    doAssert p[8] == "true", "other bits: " & line
    let key = [machine, p[1], p[2]].join("|")
    var t = times.getOrDefault(key, Time(cpu: 1e12, each: 1e12, joined: 1e12))
    t.cpu = min(t.cpu, parseFloat(p[3]))
    t.each = min(t.each, parseFloat(p[4]))
    t.joined = min(t.joined, parseFloat(p[5]))
    t.kernelsEach = parseInt(p[6])
    t.kernelsJoined = parseInt(p[7])
    times[key] = t

const sizes = [1000, 10_000, 100_000, 1_000_000, 10_000_000]
const names = ["tanh-of-a-product", "central-difference", "sigmoid", "two-branches-recorded", "clip-probabilities", "mean-squared-error", "log-loss",
               "hinge-loss", "trapezoid", "mean-of-finite-recorded", "logsumexp", "softmax", "standardize", "normalize-rows"]
let written = {
  "tanh-of-a-product": "tanh(x * y) + 0.01 * x", "central-difference": "(f[2 .. _] - f[_ .. ^3]) / (2 * h)", "sigmoid": "1 / (1 + exp(-z))",
  "two-branches-recorded": "where(x >= 0, exp(x) - 1, 1 - exp(-x))", "clip-probabilities": "clip(p, eps, 1 - eps)", "mean-squared-error": "mean((y - pred) ^ 2)",
  "log-loss": "-mean(y * log(p) + (1 - y) * log(1 - p))", "hinge-loss": "mean(maximum(0, 1 - y * z))", "trapezoid": "sum(d * (y[1 .. _] + y[_ .. ^2]) / 2.0)",
  "mean-of-finite-recorded": "sum(where(ok, x, 0)) / countNonzero(ok)", "logsumexp": "m + log(sum(exp(a - m)))", "softmax": "e / sum(e, axis = 1, keepdims = true)",
  "standardize": "(X - mean(X, axis = 0)) / std(X, axis = 0)", "normalize-rows": "X / norms[_, newaxis]"}.toTable

proc time(machine, what: string; n: int): Time = times[[machine, what, $n].join("|")]
proc ms(us: float): string =
  let x = us / 1000
  formatFloat(x, ffDecimal, if x < 1: 2 elif x < 20: 1 else: 0).strip(chars = {'.'}, leading = false)
proc gain(machine, what: string; n: int): float =
  let t = time(machine, what, n)
  t.each / t.joined
proc oneDecimal(x: float): string = formatFloat(x, ffDecimal, 1)
proc middleGain(machine: string; n: int): float =
  var all: seq[float]
  for what in names: all.add gain(machine, what, n)
  sort(all)
  (all[all.len div 2] + all[(all.len - 1) div 2]) / 2
const most = 10_000_000
proc gains(machine: string; n: int): seq[float] =
  for what in names: result.add gain(machine, what, n)
proc firstOf(machine: string): seq[float] =
  for what in names: result.add firsts[machine & "|" & what]

var moved: Table[string, int]          # how many items of 100,000 change without `kept`
for line in readFile(here / "moved.txt").splitLines:
  let p = line.split(" | ")
  if p[0] == "bits" and p[2] != "0": moved[p[1]] = parseInt(p[2])
proc movedText(): string =
  var lines: seq[string]
  for what in names:
    if what in moved: lines.add &"{insertSep($moved[what], ',')} in `{written[what]}`"
  &"Of 100,000 numbers each, other last digits came out for {lines[0 .. ^2].join(\", \")} and {lines[^1]}. On Linux none did."

proc softmaxCode(): string =
  ## The formula, from formulas/formulas.nim.
  var inside = false
  for line in readFile(docsDir / ".." / "formulas" / "formulas.nim").splitLines:
    if line.startsWith("# formula: "): inside = line == "# formula: softmax"
    elif inside: result.add line & "\n"
  result = result.strip

nbText: &"""
Write `tanh(a * b) + 0.01 * a` in narry and four operations happen one after the other. On a GPU each was a small program of its own, a **kernel**, and each read its numbers from the GPU's memory and wrote an answer back that only the next one wanted. Now the four are one kernel.

What came out:

- **On GitHub's Mac a formula of ten million numbers takes about {oneDecimal(middleGain("mac", most))} times less than before** (the middle one of {names.len} formulas from scikit-learn, SciPy and textbooks). The best gains {oneDecimal(max(gains("mac", most)))} times, the worst {oneDecimal(min(gains("mac", most)))}.
- **Not one bit of any answer changed**, on both machines we test on. It was not so at first: a program made at random found a zero that had changed its sign.
- **The first time costs more than all the others.** Compiling a formula's kernels takes from {int(round(min(firstOf("mac"))))} to {int(round(max(firstOf("mac"))))} ms on that Mac, so narry does it once for each formula, whatever its numbers and sizes.
- **A program changes nothing to get this.**
"""

nbText: "## Before and after\n\nThe same line of narry, first with a kernel for each operation and then joined:"
nbText: "```nim\n" & part("first.nim", "let a", "  echo gpuCounts") & "\n```"
nbText: "```text\n" & readFile(here / "first.txt").strip & "\n```"
nbMermaid("""flowchart LR
  subgraph B[Four kernels]
    direction TB
    M1[(memory)] --> K1[a * b] --> M2[(memory)] --> K2[tanh] --> M3[(memory)] --> K3[plus] --> M4[(memory)]
    M1 --> K4[0.01 * a] --> M5[(memory)] --> K3
  end
  subgraph A[One kernel]
    direction TB
    N1[(memory)] --> J["a * b, tanh, 0.01 * a, plus"] --> N2[(memory)]
  end""", "Each arrow is a walk through the whole array. Three of the walks on the left write numbers that nobody asked for.")
nbText: """
A GPU has thousands of workers, and for simple arithmetic they are not what one waits for: the memory is. An addition of two numbers takes a worker almost no time, and fetching the two takes far longer. So the gain is in the walks that do not happen.

## Written down, not run

To join `a * b` with what comes after it, the backend must not compute it when it is asked for. It has to wait and see. So the numbers of an array on the GPU are now one of two things: a place in the GPU's memory, or the operation that will give them.
"""
nbText: "```nim\n" & part("gpu_that_day.nim", "  Numbers = ref object", "    given: seq") & "\n```"
nbText: """
`given` leads to the arrays that the operation reads, and each of these may be an operation that waits too. So a formula is a small tree, and nothing has happened yet.

It is computed when somebody needs its numbers, and these need them:

- a program that reads a number;
- a matrix product, a sort, and whatever else is not done item by item;
- a slice or a transpose *of the formula*, because one of its numbers would then have to be found somewhere else;
- a formula over a larger shape. In `x - mean(x, axis = 0)` the ten means are computed first, and not again for each row.

A sum is written down too. When its turn comes, its workers compute the numbers they add: in `mean((y - pred) ^ 2)` a worker reads 128 numbers of `y` and of `pred`, and writes one.

Joining has a limit, 16 operations and six arrays. WebGPU promises that a kernel may use eight arrays; the answer is one, and what the kernel is told is another. A longer formula is cut at its longest argument, and that is computed first.

## The kernel is a text

This is the kernel of the formula above, without the text of `c_tanh`, narry's own `tanh`:
"""
nbText: "```c\n" & part("text.txt", "@compute", "}") & "\n```"
nbText: """
Look at `k0`. It is the 0.01, and the kernel does not say so: it is *told*, with the lengths and the steps of the arrays. If the number were in the text, a program that changes it in each round, such as a learning rate, would need a new kernel in each round, and compiling one
takes longer than running it. The side quest [What is a shader?](../what-is-a-shader/) met this from the other side, with pictures that move with time, and came to the same rule.

Before a kernel runs, narry looks for it under a short name, which is made from the operations and how they hang together. For this formula it is:
"""
nbText: "```text\n" & readFile(here / "text.txt").splitLines[0][6 .. ^1] & "\n```"
nbText: """
`r0` and `r1` are numbers read from memory, `t0` one that is told, `s0` the answer of the first step. The whole text is written only when no kernel has that name.

## The zero that changed its sign

The promise of this step was the same bits. That needs a test that nobody has thought through too well, so there is one that writes programs at random: thirty steps each, additions, means, slices, writes into a row, on arrays that become each other's arguments. Each program runs
with a kernel for every operation, and again with 2, 7 and 16 operations joined, and all the bits are compared.

The first program failed. One number was `0.0` in one way and `-0.0` in the other.

`-0.0` is a number of its own for a processor: it equals `0.0`, and `1 / x` tells them apart. The program had `astype(a > a, dtFloat32) - b`. Nothing is larger than itself, so that is `0 - b`, and where `b` is `0.0` the answer is `0.0`. As two kernels it was. In one kernel, the driver's compiler
sees that `a > a` is never true, turns `0 - b` into the shorter `-b`, and `-0.0` comes out. In school arithmetic that is the same thing.

Compilers for GPUs do such things freely, and WGSL, the language of these kernels, [allows them to rearrange and to fuse](https://www.w3.org/TR/WGSL/#reassociation-and-fusion). A product followed by a sum may even become one operation that rounds once in place of twice. Between two kernels a compiler cannot do any of this, because it does not see both.

So inside one kernel we take the view away. Each number goes to the next step through a function that does nothing:
"""
nbText: "```c\nfn kept(x: f32) -> f32 { return bitcast<f32>(bitcast<u32>(x) ^ u32(told[6])); }\n```"
nbText: &"""
It takes the 32 bits of the number and flips those that are 1 in `told[6]`. That is always 0, so nothing is flipped, but only narry knows. The compiler has to take the number as it comes.

Is it needed on a Mac too? We ran the {names.len} formulas of the next section once more with a `kept` that just gives its number back. {movedText()}

## The times

Each formula ran on arrays that were in the GPU's memory already, and the program waited for the answer. Up to a million numbers it asked for eight answers and waited once, and the time is of one. In a formula with a table, such as `standardize`, the table has ten columns.
"""

block:
  type Row = object
    what, cpu, each, joined, gain: string
  var rows: seq[Row]
  for what in names:
    let t = time("mac", what, most)
    rows.add Row(what: "`" & written[what] & "`", cpu: ms(t.cpu), each: ms(t.each), joined: ms(t.joined), gain: oneDecimal(t.each / t.joined))
  let t = tabella(rows):
    tabHeader "Ten million numbers on GitHub's Mac", "milliseconds: one core of the processor, the GPU with a kernel for each operation, and with the operations joined"
    colsLabel {"what": "", "cpu": "one core", "each": "GPU, apart", "joined": "GPU, joined", "gain": "times less"}
    fmtMarkdown "what"
    colsAlign(alRight, ["cpu", "each", "joined", "gain"])
    colsWidth {"what": "40%", "cpu": "15%", "each": "15%", "joined": "15%", "gain": "15%"}
    optCssTheme()
  nbTable t

nbText: &"""
The most is gained where many small operations follow each other: the second branch of the `where` alone was three walks, and the whole formula is now one. The least is gained by the formulas that fold a table along an axis several times, `softmax` and `standardize`: most of their walks are still there. And joining does not turn every formula into one for a GPU: `{written["central-difference"]}` only fetches and subtracts, and there a single core of the processor is as fast.

The size counts. With a million numbers the middle gain is {oneDecimal(middleGain("mac", 1_000_000))}, and with a hundred thousand {oneDecimal(middleGain("mac", 100_000))}. On small arrays most of the time is the wait at the end, and joining does not change that.

On Linux, where Mesa plays the GPU with four cores of a processor, the middle gain is {oneDecimal(middleGain("linux", most))} at ten million, and `{written["mean-squared-error"]}` gains {oneDecimal(gain("linux", "mean-squared-error", most))} times.

Our first run of this gave other numbers, and they were wrong: many formulas took 7.3 ms, whatever they were. That was the wait. After two milliseconds the program goes to sleep, and [being told](../an-array-in-a-gpu/#what-a-wait-costs) that the GPU is done takes about five more. Here the program asks again and again.

Linux had a wait of its own, which ended too early. The program asks the library "are you done?", and wgpu-native answers with 8 bits where its header says 32, so narry read a yes in whatever was in the other 24. Times came out about a quarter too short. Answers were never wrong, because reading numbers waits in another way. It is mended, a test looks at it, and the numbers here are from after.

## What was computed on the way

Joining has a price that we had to look for. Here `e` is used twice:
"""
nbText: "```nim\n" & softmaxCode() & "\n```"
nbText: &"""
The sum needs every number of `e`, computes them on the way, and keeps none. Then the division needs them again. A formula cannot know this beforehand: when the sum is computed, nobody has said yet that `e` will be used once more.

We could write out every step of every formula, in case somebody asks. That costs each formula something, for the sake of a few. What narry does is remember. The first time, `e` is computed on the way. The second time somebody needs it, it is computed once more *and stays* in memory, for that one and
all the others. That is why `softmax` gains {oneDecimal(gain("mac", "softmax", most))} times here and not more: it saves a walk and computes `exp` twice.

`e` is a name in the program, so why not keep what has a name? Because Nim gives back what a formula makes on the way only at the end of a procedure, so at the moment of computing, a name and a number made on the way look alike.

## A write does not disturb what waits

If nothing is computed when it is asked for, then what about this?

```nim
let y = x * 10.0      # written down
x[0 .. 2] = -1.0      # a write
echo y                # of the old numbers, or the new ones?
```

Of the old ones, as everywhere in narry. The formula of `y` holds on to the numbers of `x`. Before the write, `x` asks whether somebody does, and if so it goes on with a copy of its own. Nim counts who holds what, so the question is one comparison.

## What this changes for narry

- The GPU backend joins formulas, and nobody has to ask for it. `gpuTogether(1)` gives each operation its kernel again, which is how the tests compare. [Decision 0122](../../decisions/#0122-on-a-gpu-a-formula-is-one-kernel-with-the-bits-of-its-steps) has the rules; it is still open for Pietro.
- `tests/gpu/test_gpu.nim` compares the bits of every formula of `formulas/` and of 40 random programs, on Linux and on a Mac, in every pull request. The random programs compile more than five hundred kernels, which adds about half a minute to each of the two jobs with a GPU. A driver's freedom with zeros is not something we would have found by thinking.
- A formula that waits holds the arrays it reads. At most 16 wait; then the oldest is computed.
- What is left for a formula like `mean`: its division by the number of items is still a kernel of its own, for a single number. It costs little on large arrays.
- Next is the matrix product, the weakest part of the backend.

Not tried: a Mac that is not shared, and graphics cards of NVIDIA and AMD. GitHub's Mac is a slice of a machine that others use, and its times move from one run to the next; the table has the better of two.

## Sources

- The formulas are in narry's [`formulas/formulas.nim`](https://github.com/pietroppeter/narry/blob/main/formulas/formulas.nim); where each comes from is told in [How array formulas are written](../how-array-formulas-are-written/).
- The [WGSL standard](https://www.w3.org/TR/WGSL/#reassociation-and-fusion) on what a compiler may do with floats, and [WebGPU's limits](https://www.w3.org/TR/webgpu/#limits), with the eight arrays.
- The posts [An array in a GPU's memory](../an-array-in-a-gpu/), [A right answer in float32](../a-right-answer-in-float32/) and [The plan for a GPU](../the-plan-for-a-gpu/), which had the first trial of joining.
"""

nbSave
