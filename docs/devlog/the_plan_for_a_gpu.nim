## devlog: 26 Dec 2026 11:50 plan.8 | The plan for a GPU | On Apple's GPU the hyperbolic tangent of 100 is not a number. What we tried before planning, and the order in which narry gets there.
## kind: plan
import std/[strutils, strformat, json, os, tables]
import nimib
import ../blocks
import data/the_plan_for_a_gpu/pictures

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/a_gpu_for_narry/wgpu.nim", "The way to WebGPU that the trial uses, from A GPU for narry.")

let here = docsDir / "devlog" / "data" / "the_plan_for_a_gpu"
let plan = parseFile(here / "plan.json")
let counts = parseFile(docsDir / "devlog" / "data" / "a_gpu_for_narry" / "counts.json")
let linux = readFile(here / "linux.txt")
let mac = readFile(here / "mac.txt")

proc step(target, version, way, steps: string): float =
  ## Microseconds of a step of the optimiser, from remembers.txt.
  for line in lines(here / "remembers.txt"):
    let p = line.split(" | ")
    if p.len == 5 and p[0 .. 3] == @[target, version, way, steps]: return parseFloat(p[4])
  doAssert false
proc units(run, name: string): float = numbersOf(run, "far", name)[2]
proc many(x: float): string = insertSep($int(x + 0.5), ',')

var titles, kinds: Table[string, string]
for s in plan["steps"]:
  titles[s["id"].getStr] = s["title"].getStr
  kinds[s["id"].getStr] = s["kind"].getStr

nbText: &"""
[Linear algebra is closed](../milestone-five/), and the next phase puts an array on a GPU, the graphics card of a computer. This is what we will do, in which order, and why. The steps are on the [roadmap](../../roadmap/).

## In short

- **No new word to type.** An array on a GPU computes late: it writes down what you ask, and works when a number is read. We feared a program would have to say *compute this now*. It does not, if the recording remembers what it computed.
  A step of our optimiser went from {step("c", "old", "records", "40") / 1000:.1f} ms to {step("c", "new", "records", "40") / 1000:.2f}.
- **A GPU's functions are fast, and some are wrong.** On Apple's, tanh(100) is not a number. So before the first backend we say what a right answer is, and we write the bad functions ourselves. We tried two: they are right, and cost little.
- **There, a number has 32 bits.** An array made without naming a dtype will be `float32` on such a backend, if Pietro agrees.
- **Being right comes first, being fast second.** The first backend answers everything, and sends to the processor what it cannot do yet.
- **Ten steps, eight side quests** with shaders and floats beside them. At the end a model of scikit-learn learns on a GPU.

## Three words

A **GPU** is thousands of small workers that do the same thing at once, each to a number of its own. The program they run is a **kernel**, a few lines of text that is compiled while your program runs; in graphics it is called a *shader*. Handing over a kernel costs next to nothing.
Waiting for the answer costs about as much as adding a million numbers on the processor. So a GPU wins when it gets much work and is asked for few answers. [A GPU for narry](../a-gpu-for-narry/) tells this from the start, and why we go through **WebGPU**: the same kernels run on a Mac,
on Linux, on Windows and in a web page.

A backend that writes down the operations and runs them later exists already: `bkTape`, the *tape*. It runs on the processor. The GPU backend is the tape with another way to run, so what is wrong with the tape would be wrong with it.

## Trial one: a tape that remembers

An optimiser goes round and round, and carries arrays from one round to the next. On the tape as it is, each round makes the story longer:
"""

nbText: """
```nim
var w = zeros(3, bkTape)
for round in 1 .. 40:
  # written down, not computed:
  w = w - 0.1 * slope(w)
  # a number is read, so the tape runs:
  echo loss(w)
```
"""

nbText: &"""
Only the array that was *read* kept its numbers, here the loss. `w` was computed on the way and thrown away. So round 40 computes all the forty rounds again.

The way out other libraries chose is a word. In MLX, Apple's library for its GPUs, you write `mx.eval(w)` once a round. The people of the Array API standard discuss such a word [too](https://github.com/data-apis/array-api/issues/839), and it is open.
We tried something else: **while the tape runs, whatever it computes for an array that the program still holds, it keeps**. Whether somebody holds an array is a question Nim can answer, since it counts who refers to an object.

| L-BFGS, 650 numbers to learn | The tape today | A tape that remembers | No tape |
| --- | ---: | ---: | ---: |
| C, 10 steps | {many(step("c", "old", "records", "10"))} | {many(step("c", "new", "records", "10"))} | {many(step("c", "new", "cpu", "10"))} |
| C, 40 steps | {many(step("c", "old", "records", "40"))} | {many(step("c", "new", "records", "40"))} | {many(step("c", "new", "cpu", "40"))} |
| JavaScript, 40 steps | {many(step("js", "old", "records", "40"))} | {many(step("js", "new", "records", "40"))} | {many(step("js", "new", "cpu", "40"))} |

Microseconds for one step. In JavaScript nobody counts who holds an array, so everything is kept that might be needed, and the times are still good.

The heart of the change is a few lines, run when an array on the tape has been read for the last time:
"""

nbText: """
```nim
# nobody on the tape needs step r any more
if left[r] == 0:
  # but does the program still hold it?
  let held = not alone(t.steps[r])
  if held and t.steps[r].kind != skHeld:
    keep(t.steps[r], done[r])
  # if not, the memory can go
  t.steps[r] = nothing
  done[r] = none
```
"""

nbText: """
It is not finished. One of the tape's tests fails: after a run that stops with an error, the arrays cannot be read again. That is the first thing the step will mend.

## Trial two: how right is a GPU?

A `float32` has about seven digits. The distance between it and the next one is a **unit in the last place**, and a good function on a processor is wrong by about one of them. We asked GPUs for their functions at two hundred thousand points each, and looked at the worst answer.
"""

nbSvg(distances(mac, [("square root", "sqrt", ""), ("division", "division", ""), ("exp", "exp", ""), ("power", "pow", ""), ("log", "log", "our log"), ("log near 1", "log near 1", "our log near 1"),
    ("tanh near 0", "tanh near 0", "our tanh near 0"), ("sin", "sin", ""), ("sin near 1000", "sin of a large number", "")]),
  "**The worst answer of each function on Apple's GPU, against the right `float32`.** To the left is better, and each line of the grid is a hundred times worse than the one before. The circles are the GPU's own functions; the squares are two we wrote.")

nbHowMade """
The program asks the GPU for a function at 200,000 points between two ends, computes the same in `float64` on the processor, and keeps the largest distance, counted in units of the last place of the right answer. It ran on GitHub's free Mac, whose GPU is Apple's, shared:
""" & codeOf("trial.nim", "howFar") & """

The drawing is SVG, written as text when the page is built:
""" & codeOf("pictures.nim", "distances") & """

**References**: how far a function may be is in the [accuracy table](https://www.w3.org/TR/WGSL/#floating-point-accuracy) of WGSL, the language of WebGPU's kernels.
"""

nbText: &"""
Some of it is what the rules allow. WebGPU asks that a logarithm near 1 be right to about six decimals, not to seven digits, and close to 1 a logarithm is itself close to 0. So {many(units(mac, "log near 1"))} units is an answer with one good digit, and allowed. Machine learning takes many
logarithms near 1.

The GPU that Linux plays on the processor, which our CI has, is no better at `log` and `tanh`, and better at `sin`: {units(linux, "sin"):.1f} units where Apple's has {many(units(mac, "sin"))}. **A test that passes there proves nothing about a Mac.**

Then the odd numbers. Infinity and NaN, *not a number*, are part of how floats work, and WebGPU lets a GPU act as if they never came up:

| On Apple's GPU | Answer | Right |
| --- | --- | --- |
| `tanh(100)` | NaN | 1 |
| `NaN == NaN` | true | false |
| `NaN * 0` | 0 | NaN |
| `max(NaN, 1)` | 1 | NaN, in the standard |

What works on both machines is to look at the bits of the number, which are only a whole number and no float at all.

### Writing them ourselves

A kernel is text, so a function of ours is a few lines more. This is our tanh: a formula with `exp` for the large numbers, and a short sum for the small ones, where the formula would lose its digits.
"""

nbText: """
```rust
fn our_tanh(x: f32) -> f32 {
  if (is_nan(x)) { return x; }
  let a = min(abs(x), 10.0);                       // beyond, the answer is 1
  if (a > 0.55) {
    let y = 1.0 - 2.0 / (exp(2.0 * a) + 1.0);
    return select(y, -y, x < 0.0);
  }
  let z = a * a;
  return x + x * z * (-0.33333333 + z * (0.13333333 + z * (-0.05396825 + z * (0.02186949 + ...))));
}
```
"""

block:
  let (log1, tanh1) = (numbersOf(linux, "care", "log"), numbersOf(linux, "care", "tanh"))
  let (log2, tanh2) = (numbersOf(mac, "care", "log"), numbersOf(mac, "care", "tanh"))
  nbText: &"""
The worst answer is {units(mac, "our tanh"):.1f} units away for tanh and {units(mac, "our log"):.1f} for log, on Apple's GPU. The price, for ten million numbers:

| Milliseconds | The GPU's own | Ours |
| --- | ---: | ---: |
| log, Apple's GPU | {log2[0]:.1f} | {log2[1]:.1f} |
| tanh, Apple's GPU | {tanh2[0]:.1f} | {tanh2[1]:.1f} |
| log, a GPU played by the processor | {log1[0]:.1f} | {log1[1]:.1f} |
| tanh, a GPU played by the processor | {tanh1[0]:.1f} | {tanh1[1]:.1f} |

A shared Mac moves a lot: in a second run our tanh took 9.3 ms there and the GPU's own 3.8. So a careful log costs about a third more, and for tanh we only know that the price is small.
"""

nbText: &"""
## Trial three: a model in 32 bits

If numbers there have seven digits, does a model still learn? We took the nine logistic regressions that we compare with scikit-learn's, and fitted them on the processor in `float32`. No GPU yet, only the digits.

- **All nine give the same classes** as in `float64`, for every point.
- **Seven are as close to the best answer** as they were, after the same number of steps.
- **Two stop because the loss stands still.** It is a sum over all the points, and near the bottom it changes by less than its last digit. In one it does no harm. In the other, where one column is ten thousand times larger than another, the fit stops at step 26 of 45, a tenth away from the
  best coefficients.

So the examples can run in `float32`, and one thing in them has to change. It is better to know it now, when it cannot be blamed on a GPU.

One more thing came out: our examples turned everything into `float64` themselves. On a GPU they would have failed on their first line.

## What nobody named

`zeros(3)` is `float64` today, as in NumPy. WebGPU has no `float64`, and no whole numbers of 64 bits either. So what is `zeros(3, bkGpu)`?

"""

nbNote("""
The standard lets the default change with the device, when one device cannot hold it, and asks a library to [warn about it clearly](https://data-apis.org/array-api/latest/API_specification/data_types.html#default-data-types). MLX makes `float32` everywhere, and so do PyTorch and, unless told otherwise, JAX.
""", nkReference, "What others do")

nbNote("""
**Proposed in [decision 0115](../../decisions/#0115-a-backend-without-64-bits-makes-float32-when-no-dtype-is-asked-for):** on a backend without 64 bits, what nobody named is `float32`, and a whole number `int32`. Every other backend stays as it is. A dtype that a program names is never changed: `zeros(3, dtFloat64, bkGpu)` fails, and says why.

The other way is to fail in both cases, so that nobody gets seven digits without having asked. It is stricter, and then a program that names no dtype does not run on a GPU without a change, which is what this phase is for.

**Pietro's answer** (26 December 2026): yes, `float32` there. The record is accepted, and the post [A backend with no float64](../a-backend-with-no-float64/) carries it out.
""", nkQuestion, "For Pietro")

nbText: """
## The plan

Five stretches. The steps of a stretch can run at the same time, and the side quests run beside them.
"""

block:
  var t = "| Stretch | Steps | Beside them |\n| --- | --- | --- |\n"
  var built, beside = 0
  for i, stretch in plan["order"].getElems:
    var steps, quests: seq[string]
    for id in stretch["steps"]: (steps.add titles[id.getStr] & " (" & kinds[id.getStr] & ")"; inc built)
    for id in stretch["side"]: (quests.add titles[id.getStr]; inc beside)
    t.add "| **" & $(i + 1) & ". " & stretch["title"].getStr & "** | " & steps.join("; ") & " | " & quests.join("; ") & " |\n"
  doAssert built == 10 and beside == 8, $built & " " & $beside      # said in the section In short
  nbText: t

let waits = block:      # told by the library, asked again and again
  var w: seq[float]
  for line in mac.splitLines:
    if line.startsWith("wait | ") and w.len == 0:
      for p in line.split(" | ")[1 .. ^1]: w.add parseFloat(p)
  w
let five = (linux: numbersOf(linux, "five", "10000000"), mac: numbersOf(mac, "five", "10000000"))
nbText: &"""
**1. Before the GPU.** The three trials become three steps: the tape remembers, the interface knows a backend without 64 bits, and the referee, which compares us with NumPy, learns what a right `float32` is. Only the last one needs GPUs, to try our functions on, and each would have stopped the first backend. The
backend without 64 bits is tried on a small one that computes on the processor, so that when something fails later we know it is not that. Beside them goes the research on **WebAssembly**, the fast way to run code in a web page, because it waits for nothing.

**2. A GPU, slowly.** Every operation has a kernel of its own, or goes to the processor and back. That is slow and right, so the whole suite runs from the first day; of the {many(counts["cases"].getFloat)} cases of the referee, {many(counts["fit_webgpu"].getFloat)} use only what WebGPU has, and the first stretch
adds more in `float32`. A counter says how often the processor was asked. Decompositions and Fourier transforms stay there; MLX too leaves its decompositions to the processor.

**3. A GPU, well used.** Two things make it fast, and they do not touch each other. A **whole formula in one kernel**: five operations on ten million numbers took {wholeNumber(five.linux[0])} ms one by one and {wholeNumber(five.linux[1])} together on the GPU played by the processor. On the shared Mac
one run gave {five.mac[0]:.1f} and {five.mac[1]:.1f}, and the next 13.7 and 6.3, so we do not know yet what it is worth there. And a **matrix product** that uses the GPU: ours takes 83 ms on Pietro's Mac for a side of 2,048, NumPy 12, MLX 4.4.

**4. Use it.** The logistic regression and the PCA learn on the GPU, as they are written. From which size is it worth it? Perhaps from a size few people have, and then the post says so. And a research takes the same kernels to a web page, where a program is not allowed to wait.

**5. Close the phase**, with milestone M6.

## What changes in the milestone

M6 asked for *a program* that gives *its answers* on a GPU. Two words were too loose:

- **Its answers in `float32`.** They are compared with what the same program gives in `float32` on the processor. Seven digits cannot give sixteen.
- **Two programs, by name**: the logistic regression, which waits for a number at every step, and the PCA, which is mostly one product. They ask opposite things of a GPU.

## What can go wrong

- **The GPU never wins for a fit.** A step of the optimiser waits for a number, and a wait costs between {waits[1]:.1f} and {waits[0]:.1f} ms on the shared Mac, depending on how we ask. In that time the processor does a whole step on small data. So the step that uses it counts the waits first.
- **The times are not to be trusted.** GitHub's Mac is shared, and moved by a factor of two between runs. Times that decide something are taken on a real Mac.
- **Nimony cannot compile the way to WebGPU.** We try first. If so, it is an exception written in a record, as for [Arraymancer](../arraymancer-as-a-backend/).
- **Each GPU is wrong in its own way.** We have two, and need a third before we write limits.

## What this changes for narry

- Phase 5 has an order on the [roadmap](../../roadmap/), and eight new steps.
- The Array API standard's open question about *compute this now* is on the page [Upstream debt](../../upstream/), with what we found.
- Nothing in `src/` yet: the tape that remembers is a patch, below.
- Pietro asked for side quests with shaders. Four are in the order: *What is a shader?*, *Drawing with distances*, *The game of life, on a GPU* and *How deep can a picture go?* Each runs beside a step whose ideas it explains.

## Sources

- What was run is below, with what it printed: `trial.nim` for the two GPUs (a processor that plays one through Mesa's llvmpipe, and GitHub's virtual Mac with an Apple M1), `remembers.patch` with `remembers.txt`, `fit32.nim` with `fit32.patch` and `fit32.txt`. All on 26 December 2026.
- No NVIDIA or AMD card was tried, and nothing here was run on Pietro's Mac; its numbers are from [A GPU for narry](../a-gpu-for-narry/).
- [WGSL](https://www.w3.org/TR/WGSL/), the language of the kernels: how far each function may be, and that infinities and NaN may be assumed away.
- The Array API standard on [lazy and eager arrays](https://data-apis.org/array-api/latest/design_topics/lazy_eager.html), which it leaves to each library, and the issues [748](https://github.com/data-apis/array-api/issues/748) and [839](https://github.com/data-apis/array-api/issues/839).
- MLX on [lazy evaluation](https://ml-explore.github.io/mlx/build/html/usage/lazy_evaluation.html) and on [dtypes](https://ml-explore.github.io/mlx/build/html/python/data_types.html).
- Our logarithm has the shape, and two constants, of the one in [FreeBSD's library](https://github.com/freebsd/freebsd-src/blob/main/lib/msun/src/e_logf.c), which comes from Sun's fdlibm of 1993, with a shorter sum.
- That PyTorch's default is `float32` is general knowledge, not checked here.
"""

nbSave
