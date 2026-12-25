## devlog: 25 Dec 2026 AL perf.10 | Arraymancer as a backend | A nimarray array whose numbers are an Arraymancer tensor. It gives NumPy's answer in every case we have, multiplies matrices much faster and can use every core. The rest is often slower on one thread. What it took, what it cannot do, and the whole benchmark.
## kind: performance
import std/[json, strformat, strutils]
import nimib
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("tools/arraymancer.sh", "Fetches Arraymancer and gives Nim the flags the backend needs.")
nb.builtWith("tests/arraymancer")
nb.builtWith("tools/bench/run.py", "The benchmark, with its new option `--with arraymancer`.")
nb.builtWith("docs/decisions/0084-arraymancer-is-a-backend-you-ask-for.md", "The record of the decision.")

const
  here = docsDir / "devlog" / "data" / "arraymancer_as_a_backend"
  backend = "src/nimarray/backends/arraymancer.nim"
  million = 1_000_000
let run = readBench(here / "run.json")
let test = readFile(docsDir.parentDir / "tests" / "arraymancer" / "test_arraymancer.nim")
let sharing = test[test.find("# a tensor becomes") ..< test.find("# the same function")].strip
let look = parseFile(here / "first_look.json")

proc t(program, group, name: string; n = million): string = short(run.ns(program, group, name, n))
proc gain(name: string; n = 400; program = "arraymancer"; beside = "nim"; group = "product"): string =
  ## How many times less than the time of `beside`.
  short(1 / run.ratio(group, name, n, program, beside))
proc loss(group, name: string; n = million; program = "arraymancer"; beside = "nim"): string =
  short(run.ratio(group, name, n, program, beside))
proc counts(n: int; program: string): string =
  &"{run.count(n, vFaster, program, \"nim\")} faster, {run.count(n, vEven, program, \"nim\")} even, {run.count(n, vSlower, program, \"nim\")} slower"
proc typical(n: int, program: string): string = short(run.typical(n, program, "nim"))
proc ms(build: string; k: int): string = short(look["product"][build][k].getFloat)

nbNote(&"""
- **It works.** The whole test suite passes with arrays that are Arraymancer's tensors, and every answer is NumPy's. An array and a tensor
  share their numbers in both directions, with no copy.
- **The matrix product is the gain.** At side 400 it is {gain("matmul(s, r)")} times faster than our own loops for `float64` and {gain("float32: matmul(f, f)")} times for `float32`. On four
  cores it is {gain("matmul(s, r)", program = "arraymancer threads")} and {gain("float32: matmul(f, f)", program = "arraymancer threads")} times.
  Most of the `float32` gain was a fault of ours: later the same day [our loops were mended](../the-slow-loops/), and Arraymancer's product is now 1.5 times faster there, not
  tens of times. This post keeps the times of its own run; the page [Benchmark](../../benchmark/) has the latest.
- **On one thread the rest is often slower.** Of {run.ratios(million).len} operations on a million items, {counts(million, "arraymancer")} than the CPU backend; the typical one
  takes {typical(million, "arraymancer")} times as long. On ten items it is {typical(10, "arraymancer")} times.
- **Four cores turn that around on large arrays**: {counts(million, "arraymancer threads")}, and the typical one takes {typical(million, "arraymancer threads")} times the time. On small ones they cost: {typical(10, "arraymancer threads")} times on ten items.
- **It fits in a 0.1.x**, as a module that nothing imports: nimarray still depends on no package. `bkCpu` stays the default.
- **It is for Nim 2 on C.** Arraymancer compiles neither on Nimony nor to JavaScript.
""", nkDone, "What we found")

nbText: """
Pietro asked to try Arraymancer as a backend, to see whether it fits in a 0.1, and to run the benchmark with it if it works.
[Arraymancer](https://github.com/mratsim/Arraymancer), started by Mamy Ratsimbazafy, is the tensor library that Nim has had for years. We
already borrowed its matrix product twice, for [Python](../nimarray-for-python/) and to [time a fit](../where-a-fit-spends-its-time/). Here
the whole array is Arraymancer's.

## An array that is a tensor

A nimarray array says what it holds when the program runs, and an Arraymancer `Tensor[T]` when it is compiled. So the backend's own array
has a tensor for each type, and uses one of them:

"""
nbText: codeOf(backend, "type")

nbText: """
A view costs nothing on either side: a tensor has a shape, strides and an offset, counted in items, as our arrays have. Transposing or slicing makes
another tensor on the same storage. Only the read-only mark had to be added beside it.

That gives the way in and out:
"""
nbText: codeOf(backend, "asTensor", "fromTensor")
nbText: """
This is the test that checks it. A write on one side is seen on the other:
"""
nbText: "```nim\n" & sharing & "\n```"

nbText: """
## Who does what

The aim was NumPy's answers with Arraymancer's machinery, and the two do not agree on everything. So the work is divided:

| | Whose |
|---|---|
| the storage, the views | Arraymancer's tensors |
| the loops over floats and `int64`, and their threads | Arraymancer's `forEach` |
| what is computed for each item | nimarray's kernels, which have NumPy's answers |
| the matrix product of floats | Arraymancer's, plain Nim, with no BLAS to install |
| thin and small products | nimarray's loop, on the tensor's memory |
| `sum`, `max` and `min` of floats | nimarray's folds, on the tensor's memory |
| everything else: sorting, joining, picking, narrow integers, complex numbers | the CPU backend, on a copy |

A loop is short to write. The body is ours, the walk is Arraymancer's:
"""
nbText: codeOf(backend, "mapped", "mappedPairs", "combined")
nbText: """
Arraymancer has a `sum` of its own, and we do not use it. It adds from left to right, NumPy adds in pairs, and the last digits differ. The last row of the table
is the plain way out: `onCpu` copies the numbers to the CPU backend, which answers, and `fromCpu` copies the answer back.
"""
nbText: codeOf(backend, "onCpu", "take")

nbText: """
The product is one call for each matrix of the stack:
"""
nbText: codeOf(backend, "matrixProduct")

nbText: &"""
## What went wrong on the way

**A C file of {short(look["size"]["first"].getFloat)} MB.** The first version gave every dtype and every operation a loop of its own. Arraymancer's loops are macros: each use writes the
code again, for numbers in a row and for numbers apart. The C compiler did not finish in 100 seconds. Now floats and `int64` have loops, the
narrow integers go to the CPU backend, and the file has {short(look["size"]["now"].getFloat)} MB.

**An array with no axes.** For Arraymancer a tensor with no axes has no item, for the standard it has one. In `a > 2.0` the 2.0 is such an array, and it came out as 0.
The backend now asks for the memory of one item itself.

**A benchmark of the wrong backend.** The first run said that Arraymancer was even with the CPU backend everywhere, the matrix product included. We had just measured
the product by hand and it was three times faster. The benchmark had compiled the CPU backend twice. It now asks each program which backend it
times, and stops if it is the wrong one.

**Hundreds of tiny products.** `vecdot` on 400 rows is 400 products of a row and a column. Arraymancer prepares both sides before it multiplies, and doing so 400 times made it ten
times slower than our loop. Small and thin products now take ours.

## The benchmark

The [benchmark](../../benchmark/) of nimarray, whole: the same cases, the same numbers, NumPy on one thread, and every answer compared. Two programs are new. **Arraymancer** is this
backend on one thread, and **four cores** the same with OpenMP (`-d:openmp`). Both are built with `-d:danger`, for a reason below; the CPU backend is an ordinary `-d:release` build.

### The matrix product

Nanoseconds for each multiplication and addition:

| | CPU backend | Arraymancer | four cores | NumPy | NumPy, four cores |
|---|---:|---:|---:|---:|---:|
""" & (block:
  var rows = ""
  for (name, n) in [("matmul(s, r)", 10), ("matmul(s, r)", 100), ("matmul(s, r)", 400), ("float32: matmul(f, f)", 100), ("float32: matmul(f, f)", 400), ("matmul(s, x)", 400), ("vecdot(s, r)", 400)]:
    rows.add &"| `{name}`, side {n} |"
    for program in ["nim", "arraymancer", "arraymancer threads", "numpy", "numpy threads"]: rows.add " " & t(program, "product", name, n) & " |"
    rows.add "\n"
  rows) & &"""

NumPy keeps a lead of {loss("product", "matmul(s, r)", 400, beside = "numpy")} times at side 400 on one thread. Its product, OpenBLAS, uses the newest vector instructions of this processor, which take eight numbers
at a time; Arraymancer's uses those that take four. With `-d:avx512` it uses the newest too, and a product takes {ms("-d:danger -d:avx512", 0)} ms instead of {ms("-d:danger", 0)}. The program then needs a processor that has them.

The `float32` product goes through `float64`, because Arraymancer's compiles for one type in a program (see below). It still wins by far, since ours for `float32` is
slow for [a reason we know](../as-fast-as-numpy/) and can mend by itself.

### Everything else

Each tile is an operation on a million items, by its time beside NumPy's: on the left nimarray is faster.
"""
nbSvg(tiles(run, million, "nim"), &"**The CPU backend**: {run.count(million, vFaster)} faster than NumPy, {run.count(million, vEven)} even, {run.count(million, vSlower)} slower.")
nbSvg(tiles(run, million, "arraymancer"), &"**Arraymancer**: {run.count(million, vFaster, \"arraymancer\")} faster than NumPy, {run.count(million, vEven, \"arraymancer\")} even, {run.count(million, vSlower, \"arraymancer\")} slower.")
nbSvg(tiles(run, million, "arraymancer threads"), &"**Arraymancer on four cores**, beside NumPy on one: {run.count(million, vFaster, \"arraymancer threads\")} faster, {run.count(million, vEven, \"arraymancer threads\")} even, {run.count(million, vSlower, \"arraymancer threads\")} slower.")
nbHowMade: """
Each operation falls in a column by its time over NumPy's; a column is a factor of the square root of two. It is the drawing of the page *Benchmark*, asked for another program.
""" & codeOf("docs/benchmarks.nim", "tiles")

nbText: """
Nanoseconds an item, on a million items:

| | CPU backend | Arraymancer | four cores | NumPy |
|---|---:|---:|---:|---:|
""" & (block:
  var rows = ""
  for (group, name) in [("elementwise", "a + b"), ("elementwise", "sqrt(a)"), ("elementwise", "exp(s)"), ("elementwise", "sign(s)"), ("reductions", "sum(a)"),
      ("making", "full(n, 7.0)"), ("making", "concat([a, b])"), ("sorting", "sort(a)"), ("views", "v + v"), ("views", "t - row"), ("dtypes", "uint8: p + q"),
      ("dtypes", "complex128: z * z"), ("formulas", "a + b * c"), ("formulas", "softmax"), ("formulas", "logistic loss")]:
    rows.add &"| `{name}` |"
    for program in ["nim", "arraymancer", "arraymancer threads", "numpy"]: rows.add " " & t(program, group, name) & " |"
    rows.add "\n"
  rows)

nbText: &"""
What the table says:

- **Faster on one thread, and a hint for us.** `sqrt(a)` takes half the time of our CPU backend, and `full(n, 7.0)` {loss("making", "full(n, 7.0)")} of it. The kernels are ours in both, so what differs is the loop
  around them. The CPU backend can have the same gain without Arraymancer: a lead for the step on slow loops.
- **Slower where the numbers travel.** Joining arrays, narrow integers and complex numbers go to the CPU backend on a copy, and come back on another. For cheap work the
  copies are most of the time: `z * z` takes {loss("dtypes", "complex128: z * z")} times as long. Each of them can get a loop of its own when somebody needs it.
- **Slower on numbers that are not in a row.** `v + v`, on every second item, takes {loss("views", "v + v")} times as long. Arraymancer's loop finds its place again at each item; ours walks a whole row at a time.
- **`sign(s)` is {loss("elementwise", "sign(s)")} times slower**, and we did not look for the reason.
- **Threads need large arrays.** On a million items `exp(s)` takes {loss("elementwise", "exp(s)", program = "arraymancer threads")} of the CPU backend's time. On a thousand, `a + 1.0` takes {loss("elementwise", "a + 1.0", 1000, "arraymancer threads")} times
  as long, and asking for the memory of ten numbers takes {t("arraymancer threads", "calls", "empty(10)", 1)} ns instead of {t("nim", "calls", "empty(10)", 1)}: waking the threads costs more than the work.
- **Every call costs more.** `t[1]` takes {t("arraymancer", "calls", "t[1]", 1)} ns instead of {t("nim", "calls", "t[1]", 1)}.

The four cores are beside NumPy on one core, so they say what a user gains by building with `-d:openmp`, not which code is better.

## What it cannot do

- **Nimony and JavaScript.** Arraymancer compiles on neither.
- **More than 6 axes**, unless the program is built with `-d:LASER_MAXRANK=8`. Fourteen of the referee's cases, all of `tile`, need 8.
- **Threads with Nim's checks on.** With `-d:release -d:openmp` the C that comes out of Arraymancer does not compile (*invalid branch to/from OpenMP structured block*). It does with `-d:danger`.
  On one thread both compile, and `-d:danger` makes a product take {ms("-d:danger", 0)} ms instead of {ms("-d:release", 0)}.
- **A product in two float types.** In one program Arraymancer's product compiles for `float64` or for `float32`, not for both: Nim 2.4.5 says *cannot bind another '=destroy' to: Tiles*.
- **Build by itself.** The vector instructions need flags for the C compiler. They are in Arraymancer's own `nim.cfg`, which a program that uses Arraymancer does not read, so
  `tools/arraymancer.sh` repeats them.
- **Be fast on an Apple processor.** The times above are from an Intel machine, with Linux and gcc. On an M3 Pro every answer is NumPy's too, but Arraymancer's `float64` product at
  side 400 was 2.6 times slower than our CPU backend's, because it takes in its fast kernels only on Intel and AMD. So on other processors the backend now uses nimarray's own
  product. The page [Benchmark](../../benchmark/) follows both machines.

## Does it fit in a 0.1?

Yes. [Decision 0084](../../decisions/) says how: the module is in nimarray's package, nothing imports it, and Arraymancer is not among what nimarray requires. Who
installs nimarray gets what they got before. A program asks for the backend with two lines and a switch; the page [Backends](../../backends/) says which.

The cost is ours. The backend has about 800 lines, uses some of Arraymancer's internal modules, and has to follow every new request a backend gets. The test suite
runs on it in CI, for about a minute, against a fixed commit of Arraymancer.
"""

nbNote("""
Ship it as 0.1.2, right after 0.1.1 is published? 0.1.1 is ready and says that nothing a program types has changed, so this would not go into it. The other way is a package
of its own, `nimarray_arraymancer`, which requires both.

**Pietro's answer**, 25 December 2026: yes, as 0.1.2, inside nimarray's package. It is [decision 0084](../../decisions/).
""", nkQuestion, "For Pietro")

nbText: """
## What this changes for nimarray

- **The interface fits an array it was not written for.** No request changed, and none was added. That was the point of the step *A bridge to Arraymancer*, planned for phase 5.
- **A backend can start small.** `fromCpu(request(onCpu(a)))` is a right answer to any request. The loops worth having come after, one at a time.
- **The benchmark takes a second backend** (`--with arraymancer`), and checks which one it times.
- **Two leads for the CPU backend**: `sqrt` and `full`, whose loops can be faster in plain Nim.
- **Three things for Arraymancer**, if Pietro wants to tell its authors: the product in two types, the flags that do not reach a program, and `-d:openmp` with Nim's checks on.

## Sources

- [Arraymancer](https://github.com/mratsim/Arraymancer), version 0.7.33 at commit `544515d`: `laser/strided_iteration/foreach.nim`, `laser/tensor/`, `laser/primitives/matrix_multiplication/`, `nim.cfg`.
- [nimblas](https://github.com/SciNim/nimblas) and [nimlapack](https://github.com/SciNim/nimlapack), which it imports.
- [Is nimarray as fast as NumPy?](../as-fast-as-numpy/), for the benchmark; [An open set of backends](../an-open-set-of-backends/), for how a program adds one.
"""

nbSave
