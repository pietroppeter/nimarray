## devlog: 26 Dec 2026 13:20 research.22 | A right answer in float32 | We asked four GPUs for forty-four functions. For most of the hard ones the worst answer was thousands of times too far, so we wrote our own.
## kind: research
import std/[strutils, strformat, os, tables, math]
import nimib, tabelline, tabelline/nimib
import ../blocks
import data/a_right_answer_in_float32/pictures

nbInit
nb.usePost()
nb.builtWith("tools/judge32.nim", "The judge: the numbers to ask for, the distance, and the limits.")
nb.builtWith("tests/test_float32.nim", "The test that asks every backend of narry.")

let here = docsDir / "devlog" / "data" / "a_right_answer_in_float32"
let apple = readRun(readFile(here / "mac.txt"))
let windows = readRun(readFile(here / "windows.txt"))
let linux = readRun(readFile(here / "linux.txt"))
let chrome = readRun(readFile(here / "chrome.txt"))
let runs = [apple, windows, linux, chrome]

var numpy: Table[string, float]
for l in lines(here / "numpy.txt"):
  let p = l.split(" | ")
  if p.len == 5: numpy[p[0]] = parseFloat(p[1])

const nearest = ["negative", "abs", "sign", "floor", "ceil", "trunc", "round", "sqrt", "reciprocal", "add", "subtract", "multiply", "divide", "remainder", "copysign",
  "nextafter", "maximum", "minimum", "equal", "less", "less_equal"]
proc limitOf(name: string): float = (if name in nearest: 0.5 elif name == "floor_divide": 2.0 else: 4.0)
proc many(x: float): string = (if x >= 1e6: "1M+" elif x >= 1000: &"{x / 1000:.1f}K" elif x >= 100: $int(x + 0.5) else: &"{x:.1f}")
proc passes(r: Run; name, whose: string): bool =
  let f = r.far[(name, whose)]
  f.worst <= limitOf(name) and f.oddWrong == 0
proc cell(r: Run; name, whose: string): string =
  if (name, whose) notin r.far: return (if name in r.refused: "refused" else: "")
  let f = r.far[(name, whose)]
  let mark = (if r.passes(name, whose): "✓\u00a0" else: "✗\u00a0")
  mark & many(f.worst) & (if f.oddWrong > 0: "\u00a0∞" else: "")

var hard: seq[string]             # the ones we wrote
for name in apple.names:
  if (name, "ours") in linux.far: hard.add name
proc count(r: Run; whose: string): int =
  for name in hard:
    if (name, whose) in r.far and r.passes(name, whose): inc result

proc table(title, subtitle, whose: string; names: seq[string]) =
  var rows: seq[tuple[function, apple, windows, linux, chrome: string]]
  for name in names: rows.add (name, apple.cell(name, whose), windows.cell(name, whose), linux.cell(name, whose), chrome.cell(name, whose))
  let t = tabella(rows):
    tabHeader title, subtitle
    colsLabel:
      function: ""
      apple: "Apple"
      windows: "Windows"
      linux: "Linux"
      chrome: "Chrome"
    colsWidth {"function": "30%", "apple": "17%", "windows": "19%", "linux": "17%", "chrome": "17%"}
    optCssTheme()
  nbTable t

proc ours(first, after: string): string =
  ## A piece of careful.wgsl, from one line to another.
  let source = readFile(here / "careful.wgsl")
  "```wgsl\n" & source[source.find(first) ..< source.find(after)].strip & "\n```"

proc everyday(r: Run; name, whose: string): string = many(r.far[(name, whose)].everyday)
for r in runs: doAssert r.count("ours") == hard.len and r.refused.len == 0, r.machine

nbText: &"""
This is a step of [the GPU phase](../the-plan-for-a-gpu/). A GPU counts with 32 bits and has functions of its own, and the plan had caught Apple's giving *not a number* for the hyperbolic tangent of 100. Before narry puts an array there, we need to know what a right answer is, and who gives it.

## In short

- **A limit.** NumPy's own functions in `float32` are at most {numpy["log"]:.1f} steps from the exact answer. So narry's may be 4 steps away, on every backend, and not one more.
- **The GPU's own functions do not hold it.** We wrote {hard.len} functions again. Of the GPU's own, {apple.count("its own")} hold the limit on Apple's GPU, and {windows.count("its own")}, {linux.count("its own")} and {chrome.count("its own")} on the three others.
- **Ours do**, all {hard.len} on all four. On Apple's GPU they take about the same time.
- **A sum of ten million numbers is right to the last digit** on a GPU, and wrong in the sixth when one number is added after the other.
- [You can ask the GPU of your phone](#ask-your-own-gpu), on this page.

## A step

A `float32` has 32 bits, which is about seven digits. So the numbers it can hold are not everywhere: after 1 comes 1.00000012, and after 1,000 comes 1,000.00006. The gap from one to the next is called a *unit in the last place*. Here we say **a step**.

Take the logarithm of 0.9:
"""

nbCode:
  import std/math
  let exact = ln(float64(0.9'f32))      # 64 bits: right to sixteen digits
  let near = float32(exact)             # the nearest float32
  let step = 1.0 / float64(1 shl 27)    # the gap between the float32 numbers around it
  echo exact
  echo near.float64
  echo (near.float64 - exact) / step, " steps away"

nbText: """
The nearest `float32` is never more than half a step away. That is the best there is. A good function in 32 bits is one to four steps away, which costs a digit at most. A function that is a thousand steps away has lost three of its seven digits.

## The judge

What is a right answer? We asked NumPy, because a user of narry compares with it. Its functions in `float32` count with 32 bits too. On four million numbers, the worst answer of each:
"""

nbText: &"""
| Function | Steps | | Function | Steps |
| --- | --- | --- | --- | --- |
| `log` | {numpy["log"]:.1f} | | `log10` | {numpy["log10"]:.1f} |
| `tan` | {numpy["tan"]:.1f} | | `sin` | {numpy["sin"]:.1f} |
| `arctan2` | {numpy["arctan2"]:.1f} | | `tanh` | {numpy["tanh"]:.1f} |
| `arcsin` | {numpy["arcsin"]:.1f} | | `power` | {numpy["power"]:.1f} |
| `expm1` | {numpy["expm1"]:.1f} | | `sqrt` | {numpy["sqrt"]:.1f} |
| `exp` | {numpy["exp"]:.1f} | | `+ - * /` | {numpy["add"]:.1f} |

So the limits, which are [decision 0117](../../decisions/#0117-what-a-right-answer-in-float32-is), proposed:

- **4 steps** for exponentials, logarithms, sines, powers and their like.
- **Half a step**, the nearest number there is, for `+ - * /`, the square root, the remainder and the roundings. Every processor does that.
- **Infinity and NaN where NumPy has them.** NaN is *not a number*, the answer to 0 / 0. It is part of how a program finds its own mistakes.
- **Below 1.2e-38, 0 is a right answer.** Smaller numbers exist, with fewer and fewer digits, and most GPUs drop them.

The judge is `tools/judge32.nim`. It takes one in every four thousand of all the `float32` there are, from the tiniest to the largest, and the 2,000 neighbours on each side of the places where functions go wrong: 0, 1, quarter turns, the end of `exp`.
For functions of two numbers it takes a million pairs. The right answer is computed with 64 bits. The heart of it:
"""

nbText: codeOf("judge_that_day.nim", "judge")

nbText: """
narry's CPU backend computes a `float32` function with 64 bits and rounds the result. It is half a step away everywhere, and `floor_divide` at most two, as in NumPy. A new test asks that of every backend, on Nim, on Nimony and on JavaScript.

## What the GPUs answered

Four machines, each with another program between us and the hardware, its *driver*:

- **Apple**: the GPU of GitHub's free Mac, through Metal. The only real GPU here.
- **Windows**: a GPU that Microsoft plays on the processor, through DirectX 12.
- **Linux**: a GPU that the Mesa project plays on the processor, through Vulkan. It is what our tests can use.
- **Chrome**: a GPU that Google plays on the processor, called SwiftShader, inside a browser.

First Apple's, with ordinary arguments only, between 0.001 and 100.
"""

nbSvg(distances(apple, ["sqrt", "asin", "acos", "divide", "atan", "exp", "cosh", "pow", "sinh", "atanh", "log1p", "expm1", "acosh", "asinh", "log2", "log10", "log", "tanh", "sin", "cos", "tan"], 4.0),
  "**The worst answer on Apple's GPU, for arguments between 0.001 and 100.** The first line of the grid is the limit, 4 steps. From 1,000 on, each line is a hundred times worse than the one before. Circles are the GPU's own functions, squares are ours.")

nbHowMade """
Each function runs on the GPU for every number of the judge. The answers come back, and the judge keeps the worst. This is the formula of each function, as the GPU has it and as we wrote it; `kernelOf` puts it in a loop:
""" & codeOf("ask.nim", "asked", "kernelOf") & """

The drawing is SVG, written as text when the page is built:
""" & codeOf("pictures.nim", "distances") & """

**References**: how far a function may be is in the [accuracy table of WGSL](https://www.w3.org/TR/WGSL/#floating-point-accuracy), the language in which one writes for these GPUs.
"""

nbText: &"""
A sine millions of steps away sounds like a broken GPU. It is not. The worst places are where the answer is close to 0: the sine of a number next to π, the logarithm of a number next to 1 ({apple.far[("log", "its own")].at[0..9]} is the worst there). The error is still a small number, but the right answer is smaller,
and none of its seven digits is left.

And it is allowed. WGSL is the language in which one writes programs for a GPU through WebGPU, and its rules say:

| Function | What the rules ask |
| --- | --- |
| `log`, between 0.5 and 2 | an error under 0.0000005, however small the answer |
| `sin`, `cos` | an error under 0.0005, and only between -π and π |
| `atan` | 4,096 steps |
| `tanh` | whatever comes out of `sinh(x) / cosh(x)` |
| infinity and NaN | the GPU may act as if they never came |

These functions were made for pictures, where an error of a thousandth is less than a shade of grey. For a model that learns, the logarithm next to 1 is where it spends its last steps.

Now all of them, on all the numbers. A ✓ is within the limit, 1.3K is 1,300 steps, 1M+ is over a million, and ∞ says that an infinity or a NaN was wrong too.
"""

table("The GPU's own functions", "Steps from the right float32, at worst", "its own", hard)

nbText: &"""
Three things in this table:

- **Each machine is wrong in its own way.** `maximum(1, NaN)` is 1 on every one of them, where the standard says NaN. `atan(NaN)` is a number, {windows.far[("atan", "its own")].firstOdd.split(' ')[^1][0..5]}, on two.
- **Even division fails** on Apple's GPU: {apple.far[("divide", "its own")].everyday:.1f} steps for ordinary numbers, and it breaks near the largest ones. So does its square root, by {apple.far[("sqrt", "its own")].worst:.1f} steps. The rules allow 2.5.
- **Chrome and Linux agree on little**, though neither has a GPU. A test that passes on one says nothing about the others.

The functions that are not in the table are right everywhere: `+`, `-`, `*`, `negative` and the four roundings.

## Ours

Here are the same numbers with the functions we wrote.
"""

table("Our functions", "Steps from the right float32, at worst", "ours", hard)

nbText: """
They use what the rules do promise: `+`, `-` and `*` to the last step, whole numbers, and the bits of a number. All of them are in one file of WGSL, `careful.wgsl`, at the end of this page. Two of them show how it is done.

## How a logarithm is written

A `float32` is stored as a fraction and a power of two, as 12 is 1.5 times 2³. The logarithm of a product is the sum of the logarithms. So `log(12) = 3 · log(2) + log(1.5)`, and only the logarithm of numbers around 1 is left to compute. A short polynomial does it: a few multiplications and additions, whose numbers are chosen so that the largest error is as small as can be (`fit.py`).

Two places lose digits, and both have a remedy.

**Next to 1.** The logarithm of 1.0000001 is 0.0000001. If the power of two is taken carelessly, 0.9999999 becomes 1.9999998 times 1/2, and its logarithm the difference of two numbers near 0.69: seven digits minus seven digits, and nothing left. So the fraction is taken between 0.71 and 1.41, and
around 1 the power is 0. Then `f` is how far the fraction is from 1, which is exact, and the polynomial starts from `f` itself.

**The product `3 · log(2)`.** log(2) has no end, and a `float32` keeps seven digits of it. So it is stored in two parts: 0.693145752, which has zeros at its end so that a small whole number times it is exact, and 0.00000142860677, the rest.

This is our logarithm in Nim, with 32 bits only, beside a careless one:
"""

nbCode:
  proc logNear(f: float32): float32 =
    ## log(1 + f), for 1 + f between 0.71 and 1.41
    let s = f / (2'f32 + f)
    let z = s * s
    let r = z * (0.666666656'f32 + z * (0.400003456'f32 + z * (0.285366028'f32 + z * 0.235963342'f32)))
    let h = 0.5'f32 * f * f
    f - (h - s * (h + r))

  proc carefulLog(x: float32): float32 =
    var (m, k) = frexp(x)               # x is m * 2^k, with m from 0.5 to 1
    if m < 0.70710678'f32: (m, k) = (m * 2, k - 1)
    let kf = float32(k)
    kf * 0.693145752'f32 + (logNear(m - 1) + kf * 1.42860677e-6'f32)

  proc carelessLog(x: float32): float32 =
    let (m, k) = frexp(x)
    float32(k) * 0.693147181'f32 + logNear(m * 1.4142135'f32 - 1) - 0.34657359'f32

  for x in [0.9999999'f32, 1.001'f32, 3'f32, 1e30'f32]:
    echo x, "  careful ", carefulLog(x), "  careless ", carelessLog(x), "  right ", float32(ln(float64(x)))

nbText: """
The method is old. The one in every processor's library goes back to [fdlibm](https://www.netlib.org/fdlibm/e_log.c), which Sun gave away in 1993, and our polynomial has the shape of that one. The same in WGSL, with what it stands on:
"""

nbText: ours("// log(1 + f), for 1 + f", "fn c_log2(")

nbText: &"""

## How a sine is written

The sine of 1,000 is the sine of what is left when whole turns are taken away: 1,000 is 636 quarter turns and 0.97. The trouble is in *what is left*. With seven digits, 1,000.000 minus 999.0265 leaves four. With 10,000,000 nothing is left at all, and that is why the GPU's own sine is no answer there.

The way out is from 1983, by Mary Payne and Robert Hanek: multiply by 2/π, with as many digits of 2/π as the number needs. A `float32` can be as large as 3 followed by 38 zeros. The digits of 2/π that turn it into whole turns do not matter, because a sine forgets whole turns.
So for each `x` only 96 bits of 2/π are needed, picked from a table of 256. In whole numbers this is exact:
"""

nbText: ours("// 2 / pi in binary", "fn sin_near(")

nbText: &"""

After that, a polynomial for the sine and one for the cosine, and the quarter says which. Ours is {apple.far[("sin", "ours")].worst:.1f} steps away at worst on Apple's GPU, for every number we asked.

## What the compilers did

A GPU's driver translates the program again, and may change it on the way. Three of the four did something we did not write:

| Where | What happened | What we did |
| --- | --- | --- |
| Apple | 2¹²⁷ as `2⁶⁴ · 2⁶³`, to multiply in two steps: it multiplied the two first, and `exp(88.5)` was infinite | add to the exponent, in the bits |
| Windows | `-0`, the zero with a minus, came back as `0` from a division | keep the answer a whole number until its last line |
| Windows | its compiler stopped with *internal error* on `asinh` | a shorter `asinh` |
| Linux | `sinh` gave nonsense when it had several `return` | one `return` |
| Everywhere | an infinity cannot be written as a constant | keep its bits in a variable |

So **our functions are tested, not promised**. The rules let a compiler move additions around, and the next driver may. A GPU backend has to run the judge on each new machine, and [decision 0117](../../decisions/#0117-what-a-right-answer-in-float32-is) says so.

## What it costs

Milliseconds for ten million numbers.
"""

block:
  var rows: seq[tuple[function, a, b, c, d: string]]
  for name in ["exp", "log", "sin", "tanh", "atan", "sqrt", "divide", "remainder", "pow", "maximum"]:
    proc t(x: float): string = (if x < 100: &"{x:.1f}" else: wholeNumber(x))
    let (m, l) = (apple.time[name], linux.time[name])
    rows.add (name, t(m[0]), t(m[1]), t(l[0]), t(l[1]))
  let t = tabella(rows):
    tabHeader "The GPU's own, and ours", "Milliseconds for ten million float32"
    colsLabel:
      function: ""
      a: "Apple, own"
      b: "ours"
      c: "Linux, own"
      d: "ours"
    colsWidth {"function": "24%", "a": "22%", "b": "16%", "c": "22%", "d": "16%"}
    colsAlign(alRight, ["a", "b", "c", "d"])
    optCssTheme()
  nbTable t

proc ratio(r: Run): float =
  ## The middle one of the ratios, ours by the GPU's own.
  var all: seq[float]
  for name in hard:
    if name in r.time: all.add r.time[name][1] / r.time[name][0]
  for i in 0 ..< all.len:
    for j in i + 1 ..< all.len:
      if all[j] < all[i]: swap(all[i], all[j])
  all[all.len div 2]

nbText: &"""
On Apple's GPU the two cost the same, within the noise: the middle function of the {hard.len} takes {ratio(apple):.1f} times as long as the GPU's own. Reading and writing forty megabytes is most of the work there, and the arithmetic is nearly free. `pow` is the exception, about twice.
Where a processor plays the GPU, arithmetic is dear: {ratio(linux):.1f} times on Linux and {ratio(windows):.1f} on Windows. Nobody would use those for speed.

GitHub's Mac is shared, and its times move by half from one run to the next. Read the table for *the same or twice*, not for the digits.

## A sum of ten million

One more thing goes wrong in 32 bits, and it is not a function. Add ten million numbers between 0 and 1, one after the other. The sum grows to five million, where a step is 0.5. Every number after that is rounded to a half before it is added.

A GPU cannot add one after the other anyway: it has thousands of workers. Each takes a few numbers, and then the sums are added two by two, as in a tournament. A number then goes through a few dozen additions in place of ten million.
"""

block:
  var t = "| How | Steps from the right sum | Apple, ms | Linux, ms |\n| --- | --- | --- | --- |\n"
  for i, (way, far, ms) in apple.sums:
    let speed = (if ms == 0: "| |" else: &"| {ms:.1f} | {linux.sums[i][2]:.1f} |")
    t.add &"| {way} | {far:.1f} {speed}\n"
  nbText: &"""
{t}
All the ways that end two by two give the nearest `float32` to the exact sum, on the three machines where we added. NumPy adds in pairs too, and so does narry's CPU backend. How many numbers a worker adds before the tournament does not change the answer here, and a longer run is faster where a processor plays the GPU: a round of the tournament makes 256 workers wait for each other.
The numbers were all positive. With a sum that cancels to nearly nothing, no way of adding in 32 bits keeps its digits.

## Ask your own GPU

This button asks the GPU of the device you hold for the same {hard.len} functions, and judges the answers here, in the page. It takes a few seconds. Nothing leaves the page. We have seen it work in Chrome on Linux only: no phone has run it yet.
"""

nbInteractive("judge", "", "**The functions of your GPU, and ours, on it.** ✓ is within the limit of decision 0117. *Copy the results* puts all the lines on the clipboard, in the form of the files below.")
nbAppScript "data/a_right_answer_in_float32/app.nim"

nbHowMade """
The figure is a Nim program compiled to JavaScript: narry's CPU backend gives the right answers in the browser, `browser.nim` speaks to the GPU through WebGPU, and the judge is the one of the tests.
""" & codeOf("app.nim", "ask")

nbText: &"""
## What this changes for narry

- **[Decision 0117](../../decisions/#0117-what-a-right-answer-in-float32-is)**, proposed: 4 steps, or half a step for plain arithmetic, on every backend. `tests/test_float32.nim` checks it from today.
- **The first GPU backend starts from `careful.wgsl`**, and uses the GPU's own functions only where they pass on every machine: `+`, `-`, `*`, `negative` and the roundings.
- **Tests on Linux are not enough.** Apple's driver found a mistake in `exp` that the other three did not show, so the backend is tested on GitHub's Mac too, and on Windows.
- A sum on a GPU adds runs of numbers, then two by two.
- A user can only have our functions, not the GPU's. If some day one wants the fast and loose ones, it will be on a machine where they are faster, and we have not seen it.

## Sources

- The rules of WGSL: [accuracy](https://www.w3.org/TR/WGSL/#floating-point-accuracy) and [what may be ignored](https://www.w3.org/TR/WGSL/#differences-from-ieee754).
- [fdlibm](https://www.netlib.org/fdlibm/), for the shape of [the logarithm](https://www.netlib.org/fdlibm/e_log.c), and for [the reduction of an angle](https://www.netlib.org/fdlibm/e_rem_pio2.c). No code was copied.
- M. H. Payne and R. N. Hanek, *Radian reduction for trigonometric functions*, SIGNUM Newsletter 18(1), 1983. We did not read the paper itself, only fdlibm's use of the method.
- Runs of 26 December 2026: `mac.txt` ({apple.machine}), `windows.txt` ({windows.machine}), `linux.txt` ({linux.machine}) and `chrome.txt`. The first three went through [wgpu-native](https://github.com/gfx-rs/wgpu-native) 29.0.1.1. NumPy's numbers are from `numpy_float32.py`.
- Not checked: a GPU by Nvidia, AMD or Intel, and a phone's.
"""

nbSave
