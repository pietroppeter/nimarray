## devlog: 25 Dec 2026 AK perf.9 | Two machines, one benchmark | The same benchmark on a cloud machine and on a Mac. On a million items nimarray goes from slower than NumPy to even with it, and Arraymancer's matrix product from much faster than ours to slower. Which reasons belong to the machine, and which to us.
## kind: performance
import std/[json, math, strformat]
import nimib
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("tools/bench/run.py", "What builds and runs the programs on either machine, and compares the answers.")
nb.builtWith("docs/benchmarks.nim", "What reads a run and draws it.")

const
  here = docsDir / "devlog" / "data" / "two_machines_one_benchmark"
  million = 1_000_000
let cloud = readBench(here / "cloud.json")
let mac = readBench(here / "mac.json")
let tries = parseFile(here / "reasons_mac.json")

proc r(b: Bench; group, name: string; n = million; program = "nim"; beside = "numpy"): string = short(b.ratio(group, name, n, program, beside))
proc t(b: Bench; program, group, name: string; n = million): string = short(b.ns(program, group, name, n))
proc counts(b: Bench; n: int; program = "nim"; beside = "numpy"): string =
  &"{b.count(n, vFaster, program, beside)} · {b.count(n, vEven, program, beside)} · {b.count(n, vSlower, program, beside)}"
proc typical(b: Bench; n: int; program = "nim"; beside = "numpy"): string = short(benchmarks.typical(b, n, program, beside))
proc tried(which, name: string): float = tries[which][name].getFloat
proc sooner(program: string; n = million): string =
  ## How many times less time the Mac takes than the cloud, for the typical operation.
  var logs = 0.0
  let all = mac.ratios(n)
  for x in all: logs += ln(cloud.ns(program, x.group, x.name, n) / mac.ns(program, x.group, x.name, n))
  short(exp(logs / float(all.len)))

const functions = ["exp(s)", "expm1(s)", "log(a)", "log1p(a)", "log2(a)", "log10(a)", "logaddexp(a, s)", "sin(s)", "cos(s)", "tan(u)", "asin(u)", "acos(u)", "atan(s)",
  "atan2(s, a)", "sinh(s)", "cosh(s)", "tanh(s)", "asinh(s)", "acosh(c)", "atanh(u)", "hypot(a, b)", "a ^ b"]
let share = block:
  ## How much of the change of the typical time between the machines comes from these functions. That time is a mean of logarithms, so each operation has its part in it.
  var part, whole = 0.0
  for x in cloud.ratios(million):
    let change = ln(x.ratio) - ln(mac.ratio(x.group, x.name, million))
    whole += change
    if x.group == "elementwise" and x.name in functions: part += change
  int(round(100 * part / whole))

nbNote(&"""
- **On a million items nimarray is even with NumPy on the Mac.** The typical operation takes {typical(mac, million)} times NumPy's time there, and {typical(cloud, million)} times in the cloud.
- **The mathematical functions are the largest single reason**, {share}% of the change. In the cloud NumPy has loops for the newest Intel instructions, and its `exp`, `sinh` or `asin` are 5 to 14 times faster than ours. On
  the Mac they are even.
- **`float32` is worse on the Mac**, {r(mac, "dtypes", "float32: f + g")} times NumPy's time for `f + g`. The missing word we found this morning mends it there too.
- **Arraymancer's matrix product changes sides.** For `float64` at side 400 it is {r(cloud, "product", "matmul(s, r)", 400, "nim", "arraymancer")} times faster than ours in the cloud and {r(mac, "product", "matmul(s, r)", 400, "arraymancer", "nim")} times slower on the Mac: its
  fast kernels are written for Intel's processors.
- **What stays slow on both is ours to mend**: `round`, `any`, `all`, `arange`, `repeat`, `nonzero`, sorting.
- **Every answer was NumPy's**, on both machines, in every program.
""", nkDone, "What we found")

nbText: &"""
Pietro had seen, with other libraries, that a cloud machine and his Mac give different results, and asked for the [benchmark](../../benchmark/) of nimarray on both, and then for both again
with [Arraymancer as a backend](../arraymancer-as-a-backend/). This post compares the two runs. The first run, [Is nimarray as fast as NumPy?](../as-fast-as-numpy/), says how the timing is done.

| | cloud | Mac |
|---|---|---|
| processor | {cloud.data["cpu"].getStr}, {cloud.data["cores"].getInt} cores of a shared machine | {mac.data["cpu"].getStr}, {mac.data["cores"].getInt} cores |
| C compiler | {cloud.data["cc"].getStr} | {mac.data["cc"].getStr} |
| Nim | {cloud.data["nim"].getStr} | {mac.data["nim"].getStr} |
| NumPy's matrix product | {cloud.data["blas"].getStr} | {mac.data["blas"].getStr}, Apple's own |
| between passes the middle case moved by | {int(round((cloud.data["spread"]["nim"][0].getFloat - 1) * 100))}% | {int(round((mac.data["spread"]["nim"][0].getFloat - 1) * 100))}% |

The processor and the compiler change together, so when nimarray gains we cannot always say which of the two did it.

## The two pictures

Each tile is an operation on a million items, by its time beside NumPy's on the same machine: on the left nimarray is faster.
"""
nbSvg(tiles(cloud, million), &"**The cloud machine**: {cloud.count(million, vFaster)} faster than NumPy, {cloud.count(million, vEven)} even, {cloud.count(million, vSlower)} slower.")
nbSvg(tiles(mac, million), &"**The Mac**: {mac.count(million, vFaster)} faster, {mac.count(million, vEven)} even, {mac.count(million, vSlower)} slower.")
nbHowMade: """
Each operation falls in a column by its time over NumPy's; a column is a factor of the square root of two. It is the drawing of the page *Benchmark*, asked for two runs.
""" & codeOf("docs/benchmarks.nim", "tiles")

nbText: &"""
Faster, even and slower than NumPy, and the typical time beside NumPy's:

| nimarray on Nim 2 | cloud | Mac |
|---|---|---|
| 10 items | {counts(cloud, 10)}, × {typical(cloud, 10)} | {counts(mac, 10)}, × {typical(mac, 10)} |
| 1,000 | {counts(cloud, 1000)}, × {typical(cloud, 1000)} | {counts(mac, 1000)}, × {typical(mac, 1000)} |
| a million | {counts(cloud, million)}, × {typical(cloud, million)} | {counts(mac, million)}, × {typical(mac, million)} |

Both libraries are faster on the Mac, by different amounts. For the typical operation on a million items nimarray takes {sooner("nim")} times less time there than in the cloud, and NumPy {sooner("numpy")} times.

## The mathematical functions: the machine

This morning's post found that `exp` and its family are slow beside NumPy because NumPy uses the newest vector instructions: told to leave them out, it is even with us. The Mac is a
second test, on a processor that does not have those of Intel. Times NumPy's time, a million items:

| | cloud | cloud, NumPy without the newer instructions | Mac |
|---|---:|---:|---:|
""" & (block:
  var rows = ""
  for name in ["exp(s)", "log(a)", "log1p(a)", "sinh(s)", "tanh(s)", "asin(u)", "atan(s)"]:
    rows.add &"| `{name}` | " & r(cloud, "elementwise", name) & " | " & r(cloud, "elementwise", name, beside = "numpy sse") & " | " & r(mac, "elementwise", name) & " |\n"
  rows) & &"""

The two last columns nearly agree. These {functions.len} functions make {share}% of the change between the two machines; the rest is spread over many operations, most of all the simple arithmetic below. So for these functions a faster nimarray on Intel needs vector loops of its own or borrowed ones, and on a Mac NumPy is not ahead.

## `float32`: ours, and worse on the Mac

Every `float32` result passes through a small procedure that Nim 2 leaves in another C file, so that each number waits for a call. We tried the word that mends it, `inline`, on the Mac as well.
Nanoseconds an item, and for the product, of side 100, for each multiplication and addition:

| on the Mac | as it is | with `inline` | NumPy |
|---|---:|---:|---:|
| `f + g` | {short(tried("as it is", "float32: f + g"))} | {short(tried("inline", "float32: f + g"))} | {t(mac, "numpy", "dtypes", "float32: f + g")} |
| `sqrt(f)` | {short(tried("as it is", "float32: sqrt(f)"))} | {short(tried("inline", "float32: sqrt(f)"))} | {t(mac, "numpy", "dtypes", "float32: sqrt(f)")} |
| `sum(f)` | {short(tried("as it is", "float32: sum(f)"))} | {short(tried("inline", "float32: sum(f)"))} | {t(mac, "numpy", "dtypes", "float32: sum(f)")} |
| `matmul(f, f)` | {short(tried("as it is", "float32: matmul(f, f)"))} | {short(tried("inline", "float32: matmul(f, f)"))} | {t(mac, "numpy", "product", "float32: matmul(f, f)", 100)} |

With one word the arithmetic is even with NumPy. The call costs about the same on both machines, {t(cloud, "nim", "dtypes", "float32: f + g")} and {t(mac, "nim", "dtypes", "float32: f + g")} ns, but the Mac could have done the addition
in {short(tried("inline", "float32: f + g"))}: the faster the machine, the more a wasted call shows. Two other changes that we tried in the cloud did nothing here: the separate loop for items in a row, and building for this very processor.

## Where the Mac makes nimarray faster

Simple arithmetic is even in the cloud, where both wait for memory. On the Mac nimarray is ahead at a million items: `-a` takes {t(mac, "nim", "elementwise", "-a")} ns an item and in NumPy {t(mac, "numpy", "elementwise", "-a")}, `a + b`
{t(mac, "nim", "elementwise", "a + b")} and {t(mac, "numpy", "elementwise", "a + b")}. The same `a + b` on 10,000 items is nearly even, {t(mac, "nim", "curves", "a + b", 10_000)} and {t(mac, "numpy", "curves", "a + b", 10_000)}, so the loops are alike and
the difference comes with the size. A clue is `zeros(n)`, which only asks for memory: {t(mac, "nim", "making", "zeros(n)")} ns an item here, {t(mac, "numpy", "making", "zeros(n)")} in NumPy. Our guess is that NumPy pays for fresh memory at each large answer, and
nimarray gets back the piece it has just freed. We did not test it.

At 10 million items it turns: `a + b` takes {t(mac, "nim", "curves", "a + b", 10_000_000)} ns in nimarray and {t(mac, "numpy", "curves", "a + b", 10_000_000)} in NumPy. We do not know why.

## Arraymancer on a Mac

The [backend](../arraymancer-as-a-backend/) works there as it is, and gives NumPy's answers. Apple's C compiler comes without OpenMP, the threads Arraymancer uses, so on the Mac it ran on one thread only;
the benchmark now finds that out by itself. Beside our own CPU backend, one thread each:

| Arraymancer | cloud | Mac |
|---|---|---|
| 10 items: faster · even · slower | {counts(cloud, 10, "arraymancer", "nim")}, × {typical(cloud, 10, "arraymancer", "nim")} | {counts(mac, 10, "arraymancer", "nim")}, × {typical(mac, 10, "arraymancer", "nim")} |
| a million | {counts(cloud, million, "arraymancer", "nim")}, × {typical(cloud, million, "arraymancer", "nim")} | {counts(mac, million, "arraymancer", "nim")}, × {typical(mac, million, "arraymancer", "nim")} |

Those are alike. The matrix product, the reason to choose this backend, is not. Nanoseconds for each multiplication and addition, side 400:

| | CPU backend | Arraymancer | NumPy |
|---|---:|---:|---:|
| `float64`, cloud | {t(cloud, "nim", "product", "matmul(s, r)", 400)} | {t(cloud, "arraymancer", "product", "matmul(s, r)", 400)} | {t(cloud, "numpy", "product", "matmul(s, r)", 400)} |
| `float64`, Mac | {t(mac, "nim", "product", "matmul(s, r)", 400)} | {t(mac, "arraymancer", "product", "matmul(s, r)", 400)} | {t(mac, "numpy", "product", "matmul(s, r)", 400)} |
| `float32`, cloud | {t(cloud, "nim", "product", "float32: matmul(f, f)", 400)} | {t(cloud, "arraymancer", "product", "float32: matmul(f, f)", 400)} | {t(cloud, "numpy", "product", "float32: matmul(f, f)", 400)} |
| `float32`, Mac | {t(mac, "nim", "product", "float32: matmul(f, f)", 400)} | {t(mac, "arraymancer", "product", "float32: matmul(f, f)", 400)} | {t(mac, "numpy", "product", "float32: matmul(f, f)", 400)} |

The innermost piece of such a product, its *kernel*, is written for each family of vector instructions. Arraymancer has seven kernels, all for Intel's and AMD's processors, and
[takes them in only there](https://github.com/mratsim/Arraymancer/blob/544515d3f66d213d4044cf1de7d8582eb0c656da/src/arraymancer/laser/primitives/matrix_multiplication/gemm_ukernel_dispatch.nim). On any other it falls back on a general one. That its `float32` product still beats ours on the
Mac is our missing word again: with `inline`, ours takes {short(tried("inline", "float32: matmul(f, f)"))} at side 100, where Arraymancer takes {t(mac, "arraymancer", "product", "float32: matmul(f, f)", 100)}.

NumPy's product is far ahead of both on the Mac, {r(mac, "product", "matmul(s, r)", 400)} times faster than ours, where in the cloud it is {r(cloud, "product", "matmul(s, r)", 400)}. It is Apple's library, Accelerate, and it takes the same time whether we ask it for one thread or for all,
{t(mac, "numpy", "product", "matmul(s, r)", 400)} and {t(mac, "numpy threads", "product", "matmul(s, r)", 400)}.

## Slow on both machines

These are slow whatever the processor, some more in the cloud, so they are work for us. Times NumPy's time, a million items:

| | cloud | Mac |
|---|---:|---:|
""" & (block:
  var rows = ""
  for (group, name) in {"elementwise": "round(s)", "reductions": "any(no)", "reductions": "all(yes)", "dtypes": "complex128: conj(z)", "making": "arange(n)", "making": "repeat(a, 3)",
      "picking": "nonzero(m)", "sorting": "sort(a)", "dtypes": "float32: sum(f)"}:
    rows.add &"| `{name}` | " & r(cloud, group, name) & " | " & r(mac, group, name) & " |\n"
  rows) & &"""

Two are slow mostly on the Mac: `max(a)`, {r(mac, "reductions", "max(a)")} times against {r(cloud, "reductions", "max(a)")}, and `signbit(s)`, {r(mac, "comparisons", "signbit(s)")} against {r(cloud, "comparisons", "signbit(s)")}. We did not look for the reason.

## What this changes for nimarray

- **A gap measured on one machine is not a fact about the library.** The page [Benchmark](../../benchmark/) now has a section on other machines, and one on Arraymancer.
- **The step on [slow loops](../../roadmap/) stays first, and `inline` first in it.** It pays on both machines, and more on the Mac. `max` and `min` join its list.
- **For [what to borrow](../../roadmap/)**: Arraymancer's product helps on Intel and AMD only. On a Mac the fast one is already installed with the system, Accelerate. Vector loops for `exp` and its family gain nothing there.
- **For a user of the Arraymancer backend**: on a Mac, choose it for its tensors, not for its speed.
- **Not known**: Arraymancer with threads on a Mac, which needs another compiler or a library to install; why NumPy is slower on large answers there; a phone.

## Sources

- The two runs, `cloud.json` and `mac.json`, and the experiments on the Mac, `reasons_mac.json`, are below. The experiments are those of [this morning's script](../as-fast-as-numpy/), adapted to macOS and with a build for Apple's processor in place of the one for newer Intel ones.
- Arraymancer 0.7.33, at the commit that `tools/arraymancer.sh` names. NumPy {mac.data["numpy"].getStr} from pip on both.
- The Mac was plugged in, with other programs open but little work going on; its passes agree much better than the cloud's.
"""
nbSave
