## devlog: 25 Dec 2026 AM side.16 | A matrix product that fits the cache | The matrix product inside Arraymancer, taken apart one idea at a time and built again beside ours. Its author said that you need to know your processor and its memory. Ours already knew the memory.
## kind: side
import std/[json, strformat, strutils, math]
import nimib
import ../blocks
import data/a_product_that_fits_the_cache/[toy, app, pictures]

nbInit
nb.usePost()

const here = docsDir / "devlog" / "data" / "a_product_that_fits_the_cache"
let measured = parseFile(here / "measured.json")

proc t(way: string; side = "1000"): float = measured["times"][way][side].getFloat
proc ns(x: float): string = formatFloat(x, ffDecimal, (if x < 0.1995: 3 elif x < 0.995: 2 else: 1))
proc ns(way: string; side = "1000"): string = ns(t(way, side))
proc times(slow, fast: string; side = "1000"): string =
  let r = t(slow, side) / t(fast, side)
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)
proc speed(way, beside: string; side = "1000"): string = $int(round(100 * t(beside, side) / t(way, side)))
  ## The speed of one way as a percentage of another's.
proc millions(way, side: string; level: int): string =
  formatFloat(measured["counts"][way][side][level].getFloat / 1e6, ffDecimal, 1)
proc ended(way: Way): Machine =
  result = start(way)
  result.toEnd()

# every way of the toy makes the same 512 multiplications
for way in Way: doAssert ended(way).products == 512

nbNote(&"""
Times are nanoseconds for one multiplication and its addition, on one thread, for two square tables of `float64` with a side of 1000.

- **Our product was already good to the cache.** It takes {ns("ours")} ns. The full recipe, on the same instructions, takes {ns("blocksOfTwo")}: {100 - parseInt(speed("ours", "blocksOfTwo"))}% less.
- **What we lack is width.** nimarray multiplies two numbers at a time. The same recipe with four at a time takes {ns("blocksOfFour")} ns, and with eight {ns("blocksOfEight")}: {times("ours", "blocksOfEight")} times faster than ours.
- **All of that keeps every bit of the answer.** We expected blocks to change the last digits. They need not, if each block goes on from where the one before stopped.
- **One more step changes the digits.** With an instruction that multiplies and adds with one rounding, it takes {ns("fusedEight")} ns. That is as fast as Arraymancer's ({ns("laserEight")}), and {speed("fusedEight", "numpy")}% of the speed of NumPy's ({ns("numpy")}).
- **In JavaScript there is nothing to gain** from blocks.
""", nkDone, "What we found")

nbText: """
[Arraymancer is now a backend](../arraymancer-as-a-backend/) of nimarray, and its matrix product is the reason to choose it. Mamy Ratsimbazafy wrote that product, in Nim, for a library called
[Laser](https://github.com/mratsim/laser). Pietro asked for a side quest to celebrate it. This is also the one that *Are smaller strides faster?* had [proposed](../are-smaller-strides-faster/): multiply in tiles that fit the cache.

In 2020 Mamy [wrote](https://github.com/mratsim/Arraymancer/issues/422):

> Regarding performance, you don't need Assembly to reach BLAS performance, but you do need to know your CPU and memory.

BLAS is the family of libraries that NumPy borrows its product from. So this post gets to know both, the memory first. We start from the definition of a product and change one thing at a time. The ideas are Kazushige Goto's and Robert van de Geijn's, then BLIS's and Laser's. The code is ours, written for this page.

## The definition

A number of the answer `z` is a row of `x` times a column of `y`: multiply them pair by pair, and add.
""" & codeOf("product.nim", "byColumns") & &"""
Two tables with a side of 1000 need a billion multiplications. This way takes {ns("byColumns")} ns for each, so {ns(t("byColumns"))} seconds in all.

With a side of 1024 it takes **{ns("byColumns", "1024")} ns**, {int(round(t("byColumns", "1024") / t("byColumns")))} times as long, for tables that are hardly larger. Something other than arithmetic takes the time.

## The memory

A processor does not fetch one number from memory. It fetches a **line** of eight neighbours, and keeps the last lines it used close by, in its **cache**. A row lies in memory in one piece, so eight of its numbers come with one fetch. In a column each number is on a line of its own.

Here is a small product to step through. Its lines have 4 numbers, and its cache has room for 10 lines. Press **play**, then try the other two ways.
"""

nbInteractive("product", firstPanel(), """
**A product of 8 by 8.** `x` is on the left, `y` above, and `z` where they cross. The outlines are the lines of memory. In the corner is what the cache holds.
""")

nbHowMade """
1. Each way of multiplying is a list of moments. A moment says which numbers it asks of memory, and which stay in the registers.
2. Every number asked goes through a toy cache. It keeps the last ten lines and counts those it has to fetch. It is the toy of [Are smaller strides faster?](../are-smaller-strides-faster/), checked there against Valgrind's cachegrind.
3. The drawing is SVG text, made by the same Nim here and in your browser.

""" & codeOf("toy.nim", "momentsOf", "step") & codeOf("board.nim", "board")

nbText: &"""
To the end, the three ways do this:

| | steps | lines fetched |
|---|--:|--:|
| the definition | {ended(wDefinition).at} | {ended(wDefinition).fetched} |
| by rows | {ended(wRows).at} | {ended(wRows).fetched} |
| in tiles | {ended(wTiles).at} | {ended(wTiles).fetched} |

All three make the same 512 multiplications.

## By rows

The second way only exchanges two loops:
""" & codeOf("product.nim", "byRows") & &"""
Nothing goes down a column any more. It takes {ns("byRows")} ns, and {ns("byRows", "1024")} with a side of 1024: the trap is gone. There is a second gain. The inner loop does the same thing to numbers in a row, so the C compiler makes it work on two at a time.

nimarray's product is this one with two improvements, from [Every loop over plain rows](../every-loop-over-plain-rows/). It takes four numbers of `x` in one walk, so `z` is read and written a quarter as often. And it goes through `y` 64 rows at a time, which stay in the cache. It takes **{ns("ours")} ns**.

## A tile in the registers

Now the third way. The numbers a processor computes with are in its **registers**. They are even closer than the cache, and there are few: 16 on most Intel and AMD processors, 32 on some. By rows, each number of `z` is fetched and put back for every multiplication, or every four.

Instead, take a small tile of `z` into the registers. Keep it there for hundreds of steps, and put it back once. Each step multiplies a few numbers of `x`, down, with a few of `y`, across. That small product is the **kernel**, and everything else exists to feed it:
""" & codeOf("product.nim", "kernel") & """
How large should the tile be? As large as the registers allow, with a few left for the numbers of `x` and `y`. Laser has this calculation in [a long comment](https://github.com/mratsim/laser/blob/master/laser/primitives/matrix_multiplication/gemm_tiling.nim), and it is a good place to learn it.

## Blocks

The kernel goes through a slice of `y`, a few columns wide and as long as the table. The next tile needs the same slice again, so it should still be in the cache. If the slice is too long, it is not.

So the steps are cut in blocks of 256. A slice of 256 by 8 numbers takes 16 KB, a third of this machine's first cache. The rows of `x` go in blocks of 96, and such a block fits in the second cache. Laser uses the same two numbers for `float64`.

## Copies

One trouble is left. A slice of `y` is a few numbers here, then a few numbers a whole row further. With a side of 1024 those places compete for [the same shelves of the cache](../are-smaller-strides-faster/), and push each other out.

The answer sounds wasteful: copy the block first, in the order in which the kernel will read it.
"""

nbSvg(packing(), "**The same 32 numbers, before and after the copy.** The kernel reads the first four columns of `y`, one row of four at a time. In memory they have gaps between them. In the copy they follow each other.")
nbHowMade """
Each number of the table gets the place in which the kernel reads it. The two strips draw the same numbers, first by where they lie in the table, then by that place.

""" & codeOf("pictures.nim", "packing")

nbText: codeOf("product.nim", "packRight", "packLeft") & """
A copied number is used hundreds of times, so the copy pays for itself on large tables. This is the whole product, around any kernel:
""" & codeOf("product.nim", "inBlocks") & &"""

### What each idea brings

To see blocks and copies by themselves, we timed one kernel without either, then with blocks, then with both. This is the kernel for four numbers at a time, explained below.

| ns | side 400 | 1000 | 1024 | 2000 |
|---|--:|--:|--:|--:|
| the kernel alone | {ns("onlyKernel", "400")} | {ns("onlyKernel")} | **{ns("onlyKernel", "1024")}** | {ns("onlyKernel", "2000")} |
| with blocks | {ns("blocksInPlace", "400")} | {ns("blocksInPlace")} | **{ns("blocksInPlace", "1024")}** | {ns("blocksInPlace", "2000")} |
| with blocks and copies | {ns("blocksOfFour", "400")} | {ns("blocksOfFour")} | **{ns("blocksOfFour", "1024")}** | {ns("blocksOfFour", "2000")} |

On ordinary sizes blocks alone bring almost nothing here, and the copies {100 - parseInt(speed("blocksInPlace", "blocksOfFour"))}% at side 1000. At 1024 they bring {times("onlyKernel", "blocksOfFour", "1024")} times. This processor has a large second cache, 2 MB for each core, and guesses well what will be read next. On a smaller one, blocks should matter more.

Cachegrind counts instead of timing. These are millions of lines fetched into the first cache, for 125 million multiplications or a few more:

| | side 500 | side 512 |
|---|--:|--:|
| the definition | {millions("byColumns", "500", 0)} | **{millions("byColumns", "512", 0)}** |
| by rows | {millions("byRows", "500", 0)} | {millions("byRows", "512", 0)} |
| the kernel alone | {millions("onlyKernel", "500", 0)} | {millions("onlyKernel", "512", 0)} |
| with blocks and copies | {millions("blocksOfFour", "500", 0)} | {millions("blocksOfFour", "512", 0)} |

## The processor

So the memory is solved. How much did that give us? Here is the full recipe, with the kernel in plain Nim as you saw it: {ns("plainBlocks")} ns. Ours takes {ns("ours")}.

That was a surprise. The step that made our product six times faster had already found most of what the memory has to give. And yet NumPy is {times("ours", "numpy")} times faster than ours.

The rest is **width**. A register can hold more than one number, and one instruction multiplies all of them. How many depends on the processor:

| numbers of `float64` at a time | instructions | in processors from Intel |
|--:|---|---|
| 2 | SSE2 | every one of 64 bits |
| 4 | AVX2 | most since 2013 |
| 8 | AVX-512 | many for servers since 2017 |

A program compiled for every processor may only use the first line. nimarray is such a program. NumPy's library, OpenBLAS, has a kernel for each kind of processor, and asks which one it is running on. Arraymancer does so too.

### Naming the registers

Can the C compiler do it, when it is told which processor to compile for? Partly, and not reliably. Even for two numbers at a time, look at what the shape of the tile does to the plain kernel, at side 400:

| tile | 2 by 4 | 4 by 4 | 4 by 6 | 4 by 8 | 6 by 8 | 8 by 8 |
|---|--:|--:|--:|--:|--:|--:|
| ns | {ns("tile_2_4", "400")} | {ns("tile_4_4", "400")} | {ns("tile_4_6", "400")} | {ns("tile_4_8", "400")} | **{ns("tile_6_8", "400")}** | **{ns("tile_8_8", "400")}** |

Two more rows, and it is {times("tile_6_8", "tile_4_8", "400")} times slower: gcc no longer keeps the tile in registers. Mamy gave [the reason](https://www.mail-archive.com/nim-general@lists.nim-lang.org/msg04109.html) for writing the instructions by hand on the Nim forum: "I use intrinsics because the compiler cannot derive the best schedule".

Laser's kernels are written by a Nim macro. It is given the names of a processor's instructions, and [writes the kernel](https://github.com/mratsim/laser/blob/master/laser/primitives/matrix_multiplication/gemm_ukernel_generator.nim) when the program is compiled, with one variable for each register. Seven processor families fit in seven short files.

We tried something in between. gcc and clang have a type for a few numbers that are computed together, on any processor. A tile is then a small table of those, and `target` says which processor a kernel is for:
""" & codeOf("lanes.nim", "kernelOf") & &"""
A program can ask the processor before it calls a kernel. So it needs no flag, and still runs everywhere.
"""

nbSvg(ladder(@[
  Bar(name: "the definition", ns: t("byColumns"), colour: "--neutral-5"),
  Bar(name: "by rows", ns: t("byRows"), colour: "--neutral-5"),
  Bar(name: "nimarray today", ns: t("ours"), colour: "--primary"),
  Bar(name: "blocks and copies, 2 at a time", ns: t("blocksOfTwo"), colour: "--secondary"),
  Bar(name: "4 at a time", ns: t("blocksOfFour"), colour: "--secondary"),
  Bar(name: "8 at a time", ns: t("blocksOfEight"), colour: "--secondary"),
  Bar(name: "8 at a time, one rounding", ns: t("fusedEight"), colour: "--warning"),
  Bar(name: "Arraymancer, 8 at a time, one rounding", ns: t("laserEight"), colour: "--neutral-7"),
  Bar(name: "NumPy (OpenBLAS)", ns: t("numpy"), colour: "--neutral-7")],
  "Nanoseconds for a multiplication, for nine ways to multiply two tables of side 1000"),
  "**Nanoseconds for one multiplication and its addition, side 1000, one thread.** The blue bars give the same bits as ours. The yellow one does not.")

nbText: &"""
Beside the professionals, each with the same instructions:

| ns, one rounding | side 100 | 400 | 1000 | 2000 |
|---|--:|--:|--:|--:|
| ours, 4 at a time | {ns("fusedFour", "100")} | {ns("fusedFour", "400")} | {ns("fusedFour")} | {ns("fusedFour", "2000")} |
| Arraymancer, 4 | {ns("laserFour", "100")} | {ns("laserFour", "400")} | {ns("laserFour")} | {ns("laserFour", "2000")} |
| NumPy, 4 | {ns("numpyFour", "100")} | {ns("numpyFour", "400")} | {ns("numpyFour")} | {ns("numpyFour", "2000")} |
| ours, 8 at a time | {ns("fusedEight", "100")} | {ns("fusedEight", "400")} | {ns("fusedEight")} | {ns("fusedEight", "2000")} |
| Arraymancer, 8 | {ns("laserEight", "100")} | {ns("laserEight", "400")} | {ns("laserEight")} | {ns("laserEight", "2000")} |
| NumPy, 8 | {ns("numpy", "100")} | {ns("numpy", "400")} | {ns("numpy")} | {ns("numpy", "2000")} |

In the same discussion Mamy wrote that "you can capture 80% of the speed by doing 1D/2D/3D tiling + vectorization". This page got {speed("fusedEight", "numpy")}% at side 1000, in about 200 lines. The rest is the craft of a few people over twenty years. Laser fetches numbers before they are needed, which ours does not. Its README measured 97% to 102% of OpenBLAS on its author's machine.
Here Arraymancer reaches {speed("laserEight", "numpy")}%, on a processor that came years later, with a newer OpenBLAS.

## The last digits

Adding floats in another order gives another last digit. Laser starts every tile from zero, and adds it to the answer at the end of a block. So with 1000 steps in blocks of 256, four sums are added, instead of one sum from the first number to the last.

Our kernel takes the tile out of `z` first, and goes on from there. Each number of the answer is then added from the first product to the last, exactly as in the definition. The blocks change when a product is added, and never the order.

We checked it on Nim, on Nimony and in JavaScript. On seven shapes, with sides that fit the blocks and sides that do not, every way gives the bits of `matmul`:
"""
nbText: "```text\n" & readFile(here / "targets.txt").strip & "\n```"

nbText: &"""
One thing does change them. Processors with AVX2 can also multiply and add in one instruction, with one rounding instead of two. It is more exact and faster, and its answer is not the one of a processor that rounds twice. nimarray [turns it off](../complex-numbers/), so that the same program gives the same numbers on every machine.
At side 1000 that costs {times("blocksOfEight", "fusedEight")} times on this product.

## Where it does not help

- **In JavaScript.** At side 400 the full recipe takes {ns("js_plainBlocks", "400")} ns, by rows {ns("js_byRows", "400")}, and ours {ns("js_ours", "400")}. JavaScript multiplies one number at a time, and that is what it waits for. At side 10 the copies make it {times("js_plainBlocks", "js_ours", "10")} times slower than ours.
- **On thin tables, less.** The digits' [logistic regression](../where-a-fit-spends-its-time/) multiplies 1797 by 64 with 64 by 10. Ours takes {ns("ours", "1797x64x10")} ns there, eight at a time {ns("blocksOfEight", "1797x64x10")}, four at a time {ns("blocksOfFour", "1797x64x10")}, and NumPy {ns("numpy", "1797x64x10")}. Ten columns do not fill a tile of sixteen.

## What was checked, and what was not

- Each time is the fastest of several runs in each of two passes, on one virtual machine whose processor has AVX-512. The programs take the same tables. NumPy and Arraymancer were kept to one thread.
- NumPy's rows with four at a time come from asking OpenBLAS for the kernel of an older processor (`OPENBLAS_CORETYPE=Haswell`).
- **Not tried:** a processor from AMD, a Mac, `float32` and whole numbers, several cores, and the time on Nimony. On a Mac a register holds two numbers, so width has less to give there.
- The named registers are for gcc and clang. Nimony compiled the plain version; we did not try the other.
- The original paper by Goto and van de Geijn could not be opened from here. We read BLISlab, a tutorial of which van de Geijn is an author, and the comments in Laser.

## What this taught nimarray

- **A step for the product is on the [roadmap](../../roadmap/):** *A matrix product as wide as the processor*. It could make large products of `float64` about {times("ours", "blocksOfFour")} times faster with AVX2, and {times("ours", "blocksOfEight")} times with AVX-512, with the same bits.
- **What it would cost:** about 200 lines, with a kernel for each width and one for `float32`. A question to the processor when the program runs. A second way through the code, only for gcc and clang. And a rule for when a product is too small or too thin.
- **A choice inside it:** one rounding would add another {times("blocksOfEight", "fusedEight")} times, and the last digits would depend on the processor. We suggest keeping the bits. Who wants the most speed has Arraymancer's backend.
- **It matters for [What to borrow](../../roadmap/).** Plain Nim can take more of the product than we thought, so a borrowed BLAS has less to add.
- **A guideline for [side quests](../../side-quests/):** to say why something is slow, change one thing and keep the rest. We were about to thank the cache for what the registers did.

Three side quests are proposed:

- **A picture made of small pictures.** Rebuild a photograph from thousands of tiny ones, each spot with its closest match. Finding the matches is one very large matrix product, for the Arraymancer backend.
- **Seven products instead of eight.** In 1969 Volker Strassen found that two tables of 2 by 2 need only seven multiplications. Try it on large tables, and see what it does to the last digits.
- **One product, every core.** There are five loops to share between the cores. Which one, and why Laser chose two.

## Sources

- Mamy Ratsimbazafy: [Laser](https://github.com/mratsim/laser) and [Arraymancer](https://github.com/mratsim/Arraymancer) at commit `544515d`, folder `laser/primitives/matrix_multiplication`, under the Apache License 2.0: read and timed, not copied. [Issue 422](https://github.com/mratsim/Arraymancer/issues/422) of Arraymancer, and a
  [post on the Nim forum](https://www.mail-archive.com/nim-general@lists.nim-lang.org/msg04109.html) of 12 November 2020, read in an archive.
- Jianyu Huang and Robert A. van de Geijn, [BLISlab: A Sandbox for Optimizing GEMM](https://arxiv.org/abs/1609.00076), 2016. The best next step for who wants to write one.
- Tyler M. Smith and Robert A. van de Geijn, [The MOMMS Family of Matrix Multiplication Algorithms](https://arxiv.org/abs/1904.05717), 2019, for what Goto's algorithm brought.
- Kazushige Goto and Robert A. van de Geijn, *Anatomy of High-Performance Matrix Multiplication*, ACM Transactions on Mathematical Software 34(3), 2008. Not read, see above.
- [OpenBLAS](https://github.com/OpenMathLib/OpenBLAS), inside NumPy 2.5.5, and [Valgrind](https://valgrind.org/)'s cachegrind.
"""

nbAppScript "data/a_product_that_fits_the_cache/app.nim"
nbSave
