## devlog: 25 Dec 2026 AH perf.8 | Is nimarray as fast as NumPy? | 176 operations timed beside NumPy at three sizes, and ten of them at five. On ten items nimarray is faster, on a million it is often even and often slower. Where, and why, each reason with a measurement.
## kind: performance
import std/[json, math, os, strformat, strutils]
import nimib
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("tools/bench/bench.nim", "The cases, in nimarray.")
nb.builtWith("tools/bench/bench.py", "The same cases, in NumPy.")
nb.builtWith("tools/bench/run.py", "What builds and runs them, and compares the answers.")
nb.builtWith("docs/benchmarks.nim", "What reads a run and draws it.")
nb.builtWith("docs/decisions/0080-how-nimarray-is-timed-beside-numpy.md", "The record of how it is measured.")

const
  here = docsDir / "devlog" / "data" / "as_fast_as_numpy"
  million = 1_000_000
let run = readBench(here / "bench.json")
let first = readBench(here / "first.json")
let reasons = parseFile(here / "reasons.json")

proc tried(which, name: string): float = reasons[which][name].getFloat
proc r(group, name: string; n = million; beside = "numpy"): string =
  ## How many times NumPy's time.
  short(run.ratio(group, name, n, beside = beside))
proc gain(group, name: string; n = million): string =
  ## How many times less than NumPy's time.
  short(1 / run.ratio(group, name, n))
proc t(program, group, name: string; n = million): string = short(run.ns(program, group, name, n))
func kilobytes(s: string): float = parseFloat(s.strip(chars = {'K'}))
let caches = [run.data["caches"][0].getStr.kilobytes, run.data["caches"][1].getStr.kilobytes]
let slowByInstructions = run.typical(million) / run.typical(million, beside = "numpy sse")

nbNote(&"""
- **On ten items nimarray is faster**: in {run.count(10, vFaster)} of {run.ratios(10).len} operations, and the typical one takes {short(run.typical(10))} times NumPy's time.
- **On a thousand it depends**: {run.count(1000, vFaster)} faster, {run.count(1000, vEven)} even (within a factor of 1.25), {run.count(1000, vSlower)} slower.
- **On a million, arithmetic and sums are even**, because both wait for memory. In all {run.count(million, vFaster)} are faster, {run.count(million, vEven)} even, {run.count(million, vSlower)} slower; the
  typical one takes {short(run.typical(million))} times NumPy's time.
- **The largest single reason to be slower is vector instructions.** NumPy has loops written for the newest ones: `exp`, `log`, the
  trigonometry, sorting, the matrix product.
- **One is a mistake of ours, and a word mends it.** Every result in `float32` goes through a small procedure that the C compiler
  cannot write into the loop. With the word, the `float32` matrix product is {short(tried("as it is", "float32: matmul(f, f)") / tried("inline", "float32: matmul(f, f)"))} times faster.
- **Every answer was compared** with NumPy's, at every size.
""", nkDone, "What we found")

nbText: """
Pietro asked whether the backend that mirrors NumPy is as fast as NumPy, and guessed: about the same, sometimes faster, sometimes slower. The new page
[Benchmark](../../benchmark/) answers for every function, and will be kept up to date. This post tells the first run, and where the differences come from.

## What is compared

Every function of nimarray that computes, typed as a user types it, and the same line in NumPy, on the same random numbers. nimarray is an ordinary `-d:release` build, with
Nim 2 unless a line says otherwise. NumPy is what pip installs, called from Python, on **one thread**, because nimarray has one. The two programs take turns and
the fastest round of each counts. The [page](../../benchmark/#how-it-is-measured) has the details.

"""
nbText: &"""
### Why these sizes

A processor keeps what it used last in small fast memories, its *caches*. On the machine of this run a core has one of {int(round(caches[0]))} KB and one of {int(round(caches[1] / 1024))} MB.
An item of `float64` takes 8 bytes, and `a + b` touches three arrays.

- **10 items** show the price of a call: the numbers themselves take a few nanoseconds.
- **1,000**, 8 KB each, all fit in the first cache. Nothing hides a slow loop.
- **10,000**, 80 KB each, no longer fit in the first cache, and fit in the second.
- **A million**, 8 MB each, are past the second.
- **10 million**, 80 MB each, are {int(round(80_000.0 / 1.024 / caches[1]))} times the second. A simple loop mostly waits for memory, however good it is.

Pietro asked for the last one and for 10,000. They take long, so ten typical operations run at all five sizes and every function at three.

## The picture

Each tile is an operation. On the left nimarray is faster, in the middle the two are even, on the right NumPy is faster.
"""
for n in threeSizes:
  nbSvg(tiles(run, n), &"**{items(n)} items**: {run.count(n, vFaster)} faster, {run.count(n, vEven)} even, {run.count(n, vSlower)} slower.")
nbHowMade: """
Each operation falls in a column by its time over NumPy's: a column is a factor of the square root of two, and the first and the last hold everything beyond them. The
colour says faster, even or slower, so a column at the edge of "even" can hold two colours.
""" & codeOf("docs/benchmarks.nim", "tiles")

nbText: """
The same, for ten operations at five sizes. The lines are nanoseconds an item.
"""
nbSvg(curves(run), "nimarray in blue, NumPy in purple; both axes are logarithmic. Where the lines cross, one overtakes the other.")
nbHowMade: """
Every panel covers three and a half powers of ten, from a little below its fastest time, so that a distance between two lines means the same in all of them.
""" & codeOf("docs/benchmarks.nim", "curves")

nbText: &"""
Read `a + b` first. At ten items both lines are high: that is the call, shared by few items. NumPy's is higher. Then they meet, and at the end both go up together,
because both wait for memory. `exp(a)` starts the same way and then the lines part, since there each item is real work.

## Small arrays: the price of a call

`a + b` on ten numbers takes {short(run.ns("nim", "elementwise", "a + b", 10) * 10)} ns here and {short(run.ns("numpy", "elementwise", "a + b", 10) * 10)} in NumPy. Neither is the time to add ten numbers. NumPy is
called from Python, which has to find the method, and NumPy to look at the types; nimarray is called from a compiled program, and most of its time goes to
[asking for memory](../the-price-of-a-small-array/). So this compares a Nim user with a Python user, not two loops.

The exceptions are operations nimarray builds out of several others. `a[m]`, `a[x]` and `countNonzero(m)` take {r("picking", "a[m]", 10)}, {r("picking", "a[x]", 10)} and {r("reductions", "countNonzero(m)", 10)} times NumPy's time.
Each step makes an array, and on ten items an array costs more than its numbers.

## Where nimarray is faster on large arrays

**Tables with short rows.** `sum(t, axis = 1)` on rows of ten is {gain("reductions", "sum(t, axis = 1)")} times faster, `max(t, axis = 0)` {gain("reductions", "max(t, axis = 0)")} times. In NumPy a row of ten
costs {short(tried("masks numpy", "rows of 10"))} ns an item to sum and a row of a thousand {short(tried("masks numpy", "rows of 1000"))}: it starts its loop again for each row, and a short row does not pay for the start. This is why
*standardise* and *distances*, two of the whole formulas, are {gain("formulas", "standardise")} and {gain("formulas", "distances")} times faster.

**Picking with a mask.** `a[m]` is {gain("picking", "a[m]")} times faster. A processor guesses which way each test will go and works ahead; a wrong guess costs it the work. With a mask that has no pattern NumPy
takes {short(tried("masks numpy", "no pattern"))} ns an item, with one that repeats {short(tried("masks numpy", "a pattern"))}. nimarray takes {short(tried("masks nimarray", "no pattern"))} and {short(tried("masks nimarray", "a pattern"))}: its loop has [no test to guess](../every-loop-over-plain-rows/).

**Running sums.** `cumulativeSum(a)` is {gain("reductions", "cumulativeSum(a)")} times faster. We did not look for the reason.

## Where NumPy is faster, and why

### Vector instructions

A processor can compute several numbers with one instruction. Those that every 64-bit processor has take two `float64` at a time, newer ones four, the newest eight. NumPy
has many loops written several times, and picks the widest when it starts. nimarray is compiled once, for any processor.

NumPy can be told to leave the newer ones out. That splits the difference in two:

| a million items, times NumPy's time | as installed | without the newest (up to four at a time) | with the oldest (two) |
|---|---:|---:|---:|
| `exp(s)` | {r("elementwise", "exp(s)")} | {r("elementwise", "exp(s)", beside = "numpy avx2")} | {r("elementwise", "exp(s)", beside = "numpy sse")} |
| `log(a)` | {r("elementwise", "log(a)")} | {r("elementwise", "log(a)", beside = "numpy avx2")} | {r("elementwise", "log(a)", beside = "numpy sse")} |
| `asin(u)` | {r("elementwise", "asin(u)")} | {r("elementwise", "asin(u)", beside = "numpy avx2")} | {r("elementwise", "asin(u)", beside = "numpy sse")} |
| `sinh(s)` | {r("elementwise", "sinh(s)")} | {r("elementwise", "sinh(s)", beside = "numpy avx2")} | {r("elementwise", "sinh(s)", beside = "numpy sse")} |
| `sort(a)` | {r("sorting", "sort(a)")} | {r("sorting", "sort(a)", beside = "numpy avx2")} | {r("sorting", "sort(a)", beside = "numpy sse")} |
| `uniqueValues(few)` | {r("sorting", "uniqueValues(few)")} | {r("sorting", "uniqueValues(few)", beside = "numpy avx2")} | {r("sorting", "uniqueValues(few)", beside = "numpy sse")} |
| `matmul`, side 400 | {r("product", "matmul(s, r)", 400)} | {r("product", "matmul(s, r)", 400, "numpy avx2")} | {r("product", "matmul(s, r)", 400, "numpy sse")} |
| all operations, the typical one | {short(run.typical(million))} | {short(run.typical(million, beside = "numpy avx2"))} | {short(run.typical(million, beside = "numpy sse"))} |

So the mathematical functions are even as soon as NumPy has to do without its newest instructions. We read this as both then computing one number at a time; we did not look into NumPy's code for each. Sorting needs the
oldest ones to be nearly even: NumPy's sort is itself made of vector instructions. `uniqueValues` is a sort in both: in NumPy the sort takes {short(tried("masks numpy", "sort(few)"))} ns an item of {short(tried("masks numpy", "unique_values(few)"))}.

The product needs one more word. With all its {run.data["cores"].getInt} threads NumPy is {r("product", "matmul(s, r)", 400, "numpy threads")} times faster at side 400, on one {r("product", "matmul(s, r)", 400)}. These two move more than the
others: the run an hour earlier gave {short(first.ratio("product", "matmul(s, r)", 400, beside = "numpy threads"))} and {short(first.ratio("product", "matmul(s, r)", 400))}. The post
[Every loop over plain rows](../every-loop-over-plain-rows/) gave a larger number without saying that NumPy had used every core.

Building nimarray for a newer processor is not the answer by itself. We tried it (vectors of four): `floor(s)` goes from {short(tried("in a row", "floor(s)"))} to {short(tried("new processor", "floor(s)"))} ns, because the old instructions have none that rounds down, and `exp(s)` stays at
{short(tried("new processor", "exp(s)"))}: a function that works on one number is not made wider by a compiler.

### A word that was missing

`float32` should be faster than `float64`: twice as many fit in a vector. In nimarray on Nim 2 `f + g` takes {t("nim", "dtypes", "float32: f + g")} ns an item, about as much as with `float64`, and NumPy {t("numpy", "dtypes", "float32: f + g")}. The matrix
product is much worse, {r("product", "float32: matmul(f, f)", 100)} times NumPy's time at side 100. On Nimony neither happens, and that was the clue.

Every `float32` result is rounded by a small procedure, `single`, that lives in a module of its own, because JavaScript has to round by hand. Nim 2 turns each module into a C file, and a C compiler cannot write a procedure of
another file into a loop. So each number waited for a call. The word `inline` puts the procedure in every file that uses it:
"""
nbText: """
```nim
proc single*(x: float): float32 {.inline.} =
```
"""
nbText: &"""
| ns an item | as it is | with `inline` | NumPy |
|---|---:|---:|---:|
| `f + g` | {short(tried("as it is", "float32: f + g"))} | {short(tried("inline", "float32: f + g"))} | {t("numpy", "dtypes", "float32: f + g")} |
| `f / g` | {short(tried("as it is", "float32: f / g"))} | {short(tried("inline", "float32: f / g"))} | {t("numpy", "dtypes", "float32: f / g")} |
| `sum(f)` | {short(tried("as it is", "float32: sum(f)"))} | {short(tried("inline", "float32: sum(f)"))} | {t("numpy", "dtypes", "float32: sum(f)")} |
| `matmul(f, f)`, side 100 | {short(tried("as it is", "float32: matmul(f, f)"))} | {short(tried("inline", "float32: matmul(f, f)"))} | {t("numpy", "product", "float32: matmul(f, f)", 100)} |

### Loops written for any step

`sqrt(a)` takes {r("elementwise", "sqrt(a)")} times NumPy's time, with the oldest instructions too ({r("elementwise", "sqrt(a)", beside = "numpy sse")}). Here NumPy has nothing we lack. Our loop walks any array, also one that skips items, and a compiler takes two
at a time only when it can see that they follow each other. The arithmetic already has a loop of its own for that case. With one for these functions, `sqrt(a)` goes from {short(tried("as it is", "sqrt(a)"))} to {short(tried("in a row", "sqrt(a)"))} ns, and NumPy takes {t("numpy", "elementwise", "sqrt(a)")}.
Not every function gained: `sqrt(f)` in `float32` stayed at {short(tried("in a row", "float32: sqrt(f)"))}, so this needs more care than the missing word.

### Functions that make more than they need

The slowest beside NumPy, apart from those above, are written with other operations of ours, or number by number. We read their code; we did not time a better one.

- `repeat(a, 3)`, {r("making", "repeat(a, 3)")} times: it writes a list of three million positions, one by one, and then picks.
- `all(yes)`, {r("reductions", "all(yes)")} times: it looks at each item, where NumPy looks at many at once. Both take little: {t("nim", "reductions", "all(yes)")} ns an item against {t("numpy", "reductions", "all(yes)")}.
- `round(s)`, {r("elementwise", "round(s)")} times: NumPy's rule, to the even neighbour, written with tests, where the processor has an instruction.
- `arange(n)`, {r("making", "arange(n)")} times: the numbers are made as a list and then copied into the array.
- `nonzero(m)`, {r("picking", "nonzero(m)")} times: it makes every position, then picks those where the mask is true.

We have not looked into the others at this end: `conj(z)` ({r("dtypes", "complex128: conj(z)")} times), `abs(z)` of complex numbers ({r("dtypes", "complex128: abs(z)")}), `copysign(a, s)` ({r("elementwise", "copysign(a, s)")}) and `ones(n)` ({r("making", "ones(n)")}).

## Nimony and JavaScript

"""
nbText: &"""
Typical time beside NumPy's, at 10, 1,000 and a million items:

| | 10 | 1,000 | a million |
|---|---:|---:|---:|
| Nim 2 | {short(run.typical(10))} | {short(run.typical(1000))} | {short(run.typical(million))} |
| Nimony | {short(run.typical(10, "nimony"))} | {short(run.typical(1000, "nimony"))} | {short(run.typical(million, "nimony"))} |
| JavaScript | {short(run.typical(10, "js"))} | {short(run.typical(1000, "js"))} | {short(run.typical(million, "js"))} |

**Nimony** is ahead on small arrays, where the call counts, and about the same on large ones. An exception is `a // b`, where on a thousand items it takes {t("nimony", "elementwise", "a // b", 1000)} ns an item and Nim 2 {t("nim", "elementwise", "a // b", 1000)}; `a % b` is alike, and we do not know why. **JavaScript** keeps up with NumPy on ten items. On a million it is far behind, most of all with whole numbers of 64 bits: `i + j` takes
{short(run.ratio("dtypes", "int64: i + j", million, "js"))} times NumPy's time and `a + b` {short(run.ratio("elementwise", "a + b", million, "js"))}. JavaScript has no such whole number among its fast ones.

## What this changes for nimarray

- **The page [Benchmark](../../benchmark/) is kept up to date**, and every significant update comes with a post of this new kind, *performance*. Seven older posts have moved to it.
- **A step on the roadmap**, *The slow loops that need nothing borrowed*, has what this post found: first the missing `inline` and the loop for items in a row, both tried here, then `repeat`, `all`, `round`, `arange`, `nonzero`.
- **For [what to borrow](../../roadmap/)**: beside the matrix product and `exp`, sorting now has a number too. With one thread the product's gap is about five times, not the larger one we had.
- **Not known**: the same on a processor of Apple or of a phone; why the running sum is faster; memory.

## Sources

- NumPy {run.data["numpy"].getStr}, and [how it picks its loops](https://numpy.org/doc/stable/reference/simd/build-options.html) for a processor. We turned them off with the environment variable `NPY_DISABLE_CPU_FEATURES` that this documentation describes.
- The machine: {run.data["cpu"].getStr}, virtual, {run.data["cores"].getInt} cores; Nim {run.data["nim"].getStr}, gcc {run.data["gcc"].getStr}, Nimony `{run.data["nimony"].getStr}`, Node {run.data["node"].getStr}. A shared machine: between passes the middle case moved by
  {int(round((run.data["spread"]["nim"][0].getFloat - 1) * 100))}% and one in ten by more than {int(round((run.data["spread"]["nim"][1].getFloat - 1) * 100))}%, which is why the fastest round counts and small differences are called even.
  A whole run an hour earlier counted {first.count(million, vFaster)} faster, {first.count(million, vEven)} even and {first.count(million, vSlower)} slower at a million, where this one has {run.count(million, vFaster)}, {run.count(million, vEven)} and {run.count(million, vSlower)}.
- [Every loop over plain rows](../every-loop-over-plain-rows/), [How array loops get fast](../how-array-loops-get-fast/), [Where a fit spends its time](../where-a-fit-spends-its-time/), [The price of a small array](../the-price-of-a-small-array/).
"""
nbSave
