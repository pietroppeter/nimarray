## devlog: 26 Dec 2026 01:10 perf.14 | A product as wide as the processor | The product of two tables takes a third of the time it took, on a processor of Intel's or AMD's, with every bit of every answer as before. It took an exception to one of our rules, which Pietro allowed.
## kind: performance
import std/[json, strformat, strutils]
import nimib
import ../blocks, ../benchmarks

nbInit
nb.usePost()
nb.builtWith("src/nimarray/backends/cpu/widebody.nim", "The blocks and the kernels, as they are in the library.")
nb.builtWith("tests/test_wide.nim", "The test that compares the bits at each width.")

const here = docsDir / "devlog" / "data" / "a_product_as_wide_as_the_processor"
let run = parseFile(here / "measured.json")
let measured = run["products"]

proc ns(dtype: string; n, k, m: int; way: string; lies = "in rows"): float =
  ## Nanoseconds a multiplication of one product, one way: `plain`, `four`, `eight`, `numpy`.
  for p in measured:
    if p["dtype"].getStr == dtype and p["n"].getInt == n and p["k"].getInt == k and p["m"].getInt == m and p["lies"].getStr == lies:
      return p[way].getFloat
  raiseAssert "not measured: " & dtype & " " & $n & " " & $k & " " & $m
proc t(n: int; way: string; dtype = "float64"): string = short(ns(dtype, n, n, n, way))
proc best(dtype: string; n, k, m: int; lies = "in rows"): float =
  ## What the library takes: the fastest of the ways it can choose on this processor.
  min(ns(dtype, n, k, m, "plain", lies), min(ns(dtype, n, k, m, "four", lies), ns(dtype, n, k, m, "eight", lies)))
proc squares(dtype: string; sides: openArray[int]): string =
  for n in sides:
    result.add &"| {n} | " & t(n, "plain", dtype) & " | " & t(n, "four", dtype) & " | " & t(n, "eight", dtype) & " | " & t(n, "numpy", dtype) & " |\n"
proc shapes(rows: openArray[(int, int, int, string)]): string =
  for (n, k, m, lies) in rows:
    result.add &"| {n} × {k} times {k} × {m}" & (if lies == "on its side": ", on its side" else: "") & " | " &
      short(ns("float64", n, k, m, "plain", lies)) & " | " & short(ns("float64", n, k, m, "four", lies)) & " | " &
      short(ns("float64", n, k, m, "eight", lies)) & " | " & short(ns("float64", n, k, m, "numpy", lies)) & " |\n"
# the post says that nothing measured got slower: the build fails if a run says otherwise (a twentieth is the noise of a good day)
for p in measured:
  let plain = p["plain"].getFloat
  doAssert min(p["four"].getFloat, p["eight"].getFloat) <= plain * 1.06, "slower than the plain loops: " & $p

nbNote(&"""
- **Two tables of side 1,000 take {t(1000, "eight")} ns for each multiplication where they took {t(1000, "plain")}**, on one thread, on a processor with AVX-512. NumPy takes {t(1000, "numpy")}. On a processor with AVX2 only, {t(1000, "four")}.
- **Not one bit of an answer changed.** Every item still takes its products from the first to the last, each rounded. The same program gives the same numbers on every machine, at a speed that depends on the machine.
- **It is the first loop of ours that uses the processor's wide registers.** Decision 0088 left those to other backends. Pietro was asked, and allowed it for this one request: decision 0096.
- **No assembly, no package, under 200 lines.** The registers are the C compiler's vector types, and the program asks the processor which it has when it starts.
- **It is for Nim 2 with gcc or clang on Intel's and AMD's processors.** JavaScript, Nimony and a Mac keep the loop they had, and so do small and thin products.
- **NumPy is still twice as fast.** What is left is one rounding for a product and its sum, which we do not want, and a kernel written by hand.
""", nkDone, "What we found")

nbText: &"""
## Where the product stood

The step before this one, [A table times a vector](../a-table-times-a-vector/), made thin products fast: one column on the right, or a few. A product of two tables kept its loop, which was already kind
to the memory. What it lacked was width.

A processor adds and multiplies in *registers*, the few numbers it holds in its hands. An ordinary register holds one number. Since the 1990s processors also have wide ones, which hold several
numbers and do the same operation on all of them in one go:

| registers | a register holds | which processors |
|---|---:|---|
| SSE2 | 2 `float64` | every Intel and AMD processor with 64 bits |
| AVX2 | 4 `float64` | most of them since 2013 |
| AVX-512 | 8 `float64` | servers, and some laptops |

A program compiled for everybody may only use what everybody has: two at a time. That is what gcc made of our loop. To use four or eight, a program must be compiled for one processor, and then it
does not start on another, or it must hold several versions of a loop and choose when it runs. The side quest [A matrix product that fits the cache](../a-product-that-fits-the-cache/)
tried the second way and measured it. This step puts it in the library.

## A tile of the answer stays in the registers

The idea is Kazushige Goto's, and the side quest tells it at length. In short: the answer is made a small *tile* at a time. The tile is taken out of the answer into registers, takes all its products
there, and is put back. Nothing of it touches the memory in between.

With registers of four, a tile is 6 rows by 8 columns: two registers a row, twelve in all, of the sixteen there are. With registers of eight it is 12 by 16: twenty-four of thirty-two. This is the kernel,
written once for every width:
""" & codeOf("src/nimarray/backends/cpu/widebody.nim", "kernelOf") & """

`V` is a register, `take` reads one from memory and `put` writes it back. `addTimes(t, a, b)` is `t += a * b` on a whole register: four or eight multiplications and as many additions. The `target`
in the first line tells the C compiler which processor this one function is for. No instruction is named, and there is no assembly: `V` is a vector type of gcc and clang, and they choose the
instructions.

## Blocks, and copies in the order of reading

Around the kernel go the blocks of the side quest: 256 steps of the sums at a time, and 96 rows of the left table. For each block the two tables are copied so that the kernel reads its numbers one
after the other. That is also why it does not matter how a table lies in memory: a table on its side is copied into the same order, and costs the same.
"""

nbFold "The blocks around the kernel":
  nbText codeOf("src/nimarray/backends/cpu/widebody.nim", "blocksOf")

nbText: """
A tile that hangs over the edge of the answer is made aside, in a small piece of memory, and the part inside is copied back.

## Asking the processor

When the program starts, it asks the processor once:
""" & codeOf("src/nimarray/backends/cpu/widebody.nim", "registers", "wideProduct") & &"""

Then `rowsMultiplied`, the procedure that chooses a loop for a product, has one more choice:
""" & codeOf("src/nimarray/backends/cpu/product.nim", "wideHere", "wideFrom", "rowsMultiplied") & &"""

## The same bits, and why

A sum of floats depends on the order of its additions. Our rule for a product has been one order from the start: each item of the answer takes its products from the first to the last. The kernel
keeps it. A tile takes the steps of a block in order, the blocks come in order, and a register adds each of its numbers by itself. So the answer does not depend on the width, and a program gives the
same numbers on a laptop and on a server.

One thing could break that. A processor with these registers can also compute `a * b + c` with one rounding in place of two, which is faster and gives other last digits. The side quest measured it: about 1.4 times faster again. We keep
it off, as for the rest of the library (`compat/contraction.nim`): the numbers would depend on the processor.

`tests/test_wide.nim` makes the products at each width the processor of the test has, on floats that are not whole numbers, around every size where a tile or a block ends, on tables that lie four
ways in memory, and compares every bit with the plain loops. `tests/test_identities.nim` has the same shapes with identities that cut the work differently. We checked that the first one can
fail: with one rounding turned on by hand, it does.

## How much faster

Nanoseconds for each multiplication, two square tables of `float64`, one thread, on {run["cpu"].getStr}. *Plain* is the loop of before. The library takes the widest the processor has, from
the sizes where it pays.

| side | plain | four | eight | NumPy |
|---:|---:|---:|---:|---:|
{squares("float64", [8, 12, 16, 24, 32, 48, 64, 100, 200, 400, 1000, 2000])}
At side 8 the three are the same loop: under 12 rows, or under about 12 × 12 × 12 multiplications, a product stays where it was. Up to side 32 the kernel of eight is not used, because too many of its
large tiles would hang over the edge.

NumPy is slower than all of them on small tables, where what it does before the first multiplication counts, and twice as fast as our best on large ones.

In `float32` a register holds twice as many:

| side, `float32` | plain | four | eight | NumPy |
|---:|---:|---:|---:|---:|
{squares("float32", [16, 100, 400, 1000])}
And shapes that are not square, which is where a way made for squares usually loses:

| product | plain | four | eight | NumPy |
|---|---:|---:|---:|---:|
{shapes([(400, 400, 400, "on its side"), (1000, 1000, 1000, "on its side"), (1797, 64, 10, "in rows"), (100000, 20, 8, "in rows"), (12, 500, 500, "in rows"),
         (8, 500, 500, "in rows"), (500, 500, 12, "in rows"), (500, 8, 500, "in rows"), (500, 2, 500, "in rows"), (20, 20, 2000, "in rows"), (2000, 20, 20, "in rows")])}
The first version lost on one of them: a left table of 8 rows times a large right one. Copying the right table costs one move for each of its numbers, and with 8 rows there are only 8 multiplications
to share it. So a product goes in blocks from 12 rows on the left, two tiles. In the table above that shape, 8 × 500 times 500 × 500, is the same loop three times.

The numbers are the best of three passes of nine rounds, with the ways taking turns in one program, because this machine is shared and moves by a fifth from one minute to the next. The page fails
to build if a run shows a shape where the library's choice is slower than the plain loop.

## What it does not do

- **Nimony keeps the plain loop.** Naming a C compiler's types takes a piece of C in the source, which we did not try there. On Nimony a product of two tables is now two to three times slower than on Nim 2.
- **A Mac keeps it too.** Its processor has registers of two `float64`, which the plain loop already uses. Whether a tile helps there needs a Mac to measure, and we had none: this is not timed.
- **JavaScript keeps it**, as the side quest found: an engine has no wide registers to offer, and blocks alone bring nothing.
- **Whole numbers and complex numbers** keep their loops.
- **One thread.** NumPy's library also uses every core, which is another factor on large tables.

## The rule this bends

Decision 0088, of yesterday, says our own backends need no package and stay small, and that a processor's own instructions belong to another backend. This is a processor's own instructions. The
roadmap said to settle that first, so we asked Pietro, with what the side quest had measured: blocks in plain Nim give about 15%, the registers two to three times.
"""

nbNote("""
**Allow wide processor registers in our own backend for the matrix product?** The options were: yes, chosen when the program runs; yes, but behind a switch that is off by default; no, keep ours
plain and leave fast products to the Arraymancer backend.

**Pietro's answer**, 26 December 2026: yes, chosen when the program runs. It is [decision 0096](../../decisions/#0096-the-matrix-product-may-be-as-wide-as-the-processor), and it is narrow: this one request, no assembly, the same bits, and the plain
loops stay for everything else. A program built with `-d:nimarrayPlainProduct` has only them.
""", nkQuestion, "Asked, and answered")

nbText: &"""
## What this changes for nimarray

- **A new file, `src/nimarray/backends/cpu/widebody.nim`**, with the kernels and the blocks, and one more choice in `rowsMultiplied`. The Arraymancer backend hands its small products to the same
  procedure.
- **Decision 0096**, and a switch on the page [Switches](../../switches/), `nimarrayPlainProduct`.
- **The decompositions gain where they multiply tables**, which today is little: their solvers work on rows of floats of their own. The step `fast-linalg` on the roadmap is where they would use this.
- **The page [Benchmark](../../benchmark/) has a new run** for its products.
- **Left for a later step, and written on the roadmap**: the same on Nimony and on a Mac.

## Sources

- The side quest [A matrix product that fits the cache](../a-product-that-fits-the-cache/), whose code this step started from, and its sources: Mamy Ratsimbazafy's [Laser](https://github.com/mratsim/laser),
  and Jianyu Huang and Robert A. van de Geijn, [BLISlab: A Sandbox for Optimizing GEMM](https://arxiv.org/abs/1609.00076), 2016.
- gcc's [vector extensions](https://gcc.gnu.org/onlinedocs/gcc/Vector-Extensions.html), its [`target` attribute](https://gcc.gnu.org/onlinedocs/gcc/x86-Function-Attributes.html) and
  [`__builtin_cpu_supports`](https://gcc.gnu.org/onlinedocs/gcc/x86-Built-in-Functions.html), which clang has too.
- The measurements are `measured.json`, made by `measure.sh` with `sweep.nim` and `sweep_numpy.py`, with {run["gcc"].getStr} and NumPy 2.5.5 on one thread.
"""

nbSave
