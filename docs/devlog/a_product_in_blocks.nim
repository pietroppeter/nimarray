## devlog: 26 Dec 2026 21:45 build.32 | A matrix product in blocks | On a GPU narry's matrix product was the textbook's, and slow. Fourteen kernels tried on a Mac, the simple one that won, and why the product a model needs most wanted something else.
## kind: build
import std/[strformat, strutils, tables, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_product_in_blocks"

proc linesOf(file: string): seq[string] = readFile(here / file).splitLines
proc key(m, k, n: string): string = m & " x " & k & " x " & n

# ---- narry's times and NumPy's and MLX's, in milliseconds: the better of two runs
type Time = object
  cpu, plain, blocks, offPlain, offBlocks: float
var narry: Table[string, Time]          # "mac|1024 x 1024 x 1024"
var others: Table[string, float]        # "numpy|1024 x 1024 x 1024"
for machine in ["mac", "linux"]:
  for line in linesOf(machine & ".txt"):
    let p = line.split(" | ")
    if p[0] == "time":
      let id = machine & "|" & key(p[1], p[2], p[3])
      var t = narry.getOrDefault(id, Time(cpu: 1e9, plain: 1e9, blocks: 1e9))
      t.cpu = min(t.cpu, parseFloat(p[4])); t.plain = min(t.plain, parseFloat(p[5])); t.blocks = min(t.blocks, parseFloat(p[6]))
      t.offPlain = parseFloat(p[11]); t.offBlocks = parseFloat(p[12])
      narry[id] = t
    else:
      let w = line.splitWhitespace
      if w.len == 8 and w[5] in ["numpy", "mlx"]:
        let id = w[5] & "|" & key(w[0], w[2], w[4])
        others[id] = min(others.getOrDefault(id, 1e9), parseFloat(w[6]))

# ---- the kernels that were tried
var tried: Table[string, float]         # "block4x4|checked|1024 x 1024 x 1024"
var otherBits = 0.0                     # of all the numbers of an answer, the share with another last digit
for file in ["kernels_mac", "cooperative_mac"]:
  for line in linesOf(file & ".txt"):
    let w = line.splitWhitespace
    if w.len > 8 and w[5].endsWith(".wgsl"):
      let name = w[5][0 .. ^6]
      if file == "cooperative_mac" and not name.startsWith("coop"): continue
      if not line.contains("apart 0.0e+00"):             # every kernel gave the bits of the plain one, but one that has no checks
        doAssert name == "block4x4" and w[6] == "unchecked", line
        otherBits = max(otherBits, parseFloat(w[13]) / parseFloat(w[15]))
      let id = [name, w[6], key(w[0], w[2], w[4])].join("|")
      tried[id] = min(tried.getOrDefault(id, 1e9), parseFloat(w[7]))

const side1024 = "1024 x 1024 x 1024"
const side2048 = "2048 x 2048 x 2048"
const wide = "32 x 100000 x 8"
const tall = "100000 x 32 x 8"
proc mac(shape: string): Time = narry["mac|" & shape]
proc ms(x: float): string = formatFloat(x, ffDecimal, if x < 20: 1 else: 0).strip(chars = {'.'}, leading = false)
proc times(a, b: float): string = formatFloat(a / b, ffDecimal, if a / b < 10: 1 else: 0).strip(chars = {'.'}, leading = false)
proc attempt(name, shape: string; checks = "checked"): string =
  let id = [name, checks, shape].join("|")
  if id in tried: ms(tried[id]) else: "–"

proc inHundred(): string = formatFloat(100 * otherBits, ffDecimal, 0).strip(chars = {'.'})

nbText: &"""
A matrix product is what a GPU is known for, and narry's was its weakest spot. It worked as the textbook says: one worker for each number of the answer. Now a worker makes a small block of the answer instead.

What came out, on GitHub's Mac:

- **Two tables of side 1,024 take {ms(mac(side1024).blocks)} ms, where they took {ms(mac(side1024).plain)}.** NumPy needs {ms(others["numpy|" & side1024])} there, with Apple's own library on the processor. At side 2,048 it is {ms(mac(side2048).blocks)} ms, from {ms(mac(side2048).plain)}, and NumPy's {ms(others["numpy|" & side2048])}.
- **The simplest of the better kernels won.** Tiles in fast memory lost. The GPU's own instruction for small products helped at side 1,024 and not at 2,048, and today a program cannot ask for it.
- **A model needs another product more**, a wide table times a tall one, and blocks alone did not save it. Added in pieces it takes {ms(mac(wide).blocks)} ms in place of {ms(mac(wide).plain)}, and comes out nearer to the exact answer.
- **MLX, Apple's library, is still about twice as fast** on large tables.

## One number, two thousand fetches

A matrix product fills a table of answers. Each answer takes a row of the left table and a column of the right one, multiplies them number by number, and adds the products up. For two tables of side 1,024 that is a million answers of 1,024 products each.

The products of different answers do not wait for each other, so it looks made for a crowd: give each worker one answer. That was our kernel. The trouble is the fetching. For one answer a worker reads 1,024 numbers on the left and 1,024 on the right. Its neighbour reads the same row again, with another column. In all, each number is fetched
1,024 times.
"""

proc table(x, y: int; rows, cols: seq[int]; colour: string; tile = 13): string =
  ## Eight by eight squares, some rows and columns of them coloured; with both, only where they meet.
  for r in 0 .. 7:
    for c in 0 .. 7:
      let on = (rows.len == 0 or r in rows) and (cols.len == 0 or c in cols)
      result.add &"""<rect x="{x + c * tile}" y="{y + r * tile}" width="{tile - 2}" height="{tile - 2}" fill="{(if on: colour else: "none")}" stroke="{(if on: colour else: "var(--line)")}"/>"""

proc picture(): string =
  proc words(x, y: int; text: string; weight = "400"): string =
    &"""<text x="{x}" y="{y}" font-size="13" font-weight="{weight}">{text}</text>"""
  for (top, title, rows, cols, note) in [
      (0, "One worker, one number", @[2], @[5], "16 fetched for 1 number"),
      (166, "One worker, a block of 4 by 4", @[0, 1, 2, 3], @[4, 5, 6, 7], "64 fetched for 16 numbers: 4 for each")]:
    result.add words(0, top + 13, title, "700")
    result.add table(0, top + 24, rows, @[], "var(--secondary)")
    result.add words(108, top + 80, "∙")
    result.add table(121, top + 24, @[], cols, "var(--secondary)")
    result.add words(228, top + 80, "=")
    result.add table(242, top + 24, rows, cols, "var(--primary)")
    result.add words(0, top + 147, note)
  result = &"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 346 320" role="img" aria-label="What a worker fetches for one number of the answer, and for a block of sixteen" fill="currentColor">{result}</svg>"""
nbSvg(picture(), "Two tables of 8 by 8, and what one worker fetches (blue) for what it makes (purple).")
nbHowMade "Three tables of squares for each case. A square is coloured when its row and its column are in the lists that the picture is given.\n\n```nim\n" & codeOf("", "table") & "\n```"

nbText: &"""
If a worker makes four rows by four columns, each number it fetches serves four answers. The arithmetic is the same, and the fetching is a quarter.

## The kernel

This is the middle of it, as narry writes it for `float32`. `xs` is the left table, `ys` the right one, and `s0` to `s3` are the four rows of the block, four numbers each:
"""
block:
  let all = linesOf("text.txt")
  var shown: seq[string]
  var on = false
  for line in all:
    if line.strip.startsWith("for (; k + 4"): on = true
    if on and not line.strip.startsWith("s1 ") and not line.strip.startsWith("s2 "): shown.add line
    if on and line.startsWith("  }"): break
    if on and line.strip == "s0 += xs[a0] * y3; a0 += ka;": shown.add "    // ... the same for s1 and s2"
  nbText: "```c\n" & shown.join("\n") & "\n```"
nbFold "The whole kernel":
  nbText: "```c\n" & readFile(here / "text.txt") & "\n```"

nbText: &"""
`y0` is four neighbours of a row of the right table. `xs[a0] * y0` multiplies all four by one number of the left table, in one instruction. Four steps are written out one after the other, so that the question *are we done?* is asked once for four of them.

`ka`, `kb` and `sb` are how far the next number is along each axis. A transposed table, every second row, a table read backwards: for the kernel they are other values of these three. So narry copies nothing to prepare a product.

Each answer still adds its products from the first to the last, as before. The kernels in the next table gave **the same bits** as the plain one, on random tables of nine shapes.

## What we tried

There are well-known ways to make a product fast, and we did not know which one a GPU of today rewards. So we wrote them down as kernels and let GitHub's Mac choose.
"""

block:
  type Row = object
    what, a, b, c: string
  var rows: seq[Row]
  for (name, words) in [("plain", "one number for a worker: before"), ("block4x4", "**blocks of 4 by 4**, tables that lie in order"), ("loose4x4", "**blocks of 4 by 4**, any strides"),
                        ("block8x4", "blocks of 8 by 4, in order"), ("loose8x8", "blocks of 8 by 8, any strides"), ("tiles32", "tiles of 32 by 32 in the group's memory"),
                        ("tiles64", "tiles of 64 by 64 in the group's memory"), ("coop32", "the GPU's own products of 8 by 8")]:
    rows.add Row(what: words, a: attempt(name, side1024), b: attempt(name, side2048), c: attempt(name, wide))
  rows.add Row(what: "Apple's MLX", a: ms(others["mlx|" & side1024]), b: ms(others["mlx|" & side2048]), c: ms(others["mlx|" & wide]))
  let t = tabella(rows):
    tabHeader "Kernels on GitHub's Mac", "milliseconds, the best of seven, for two square tables and for 32 by 100,000 times 100,000 by 8"
    colsLabel {"what": "", "a": "side 1,024", "b": "side 2,048", "c": "wide by tall"}
    fmtMarkdown "what"
    colsAlign(alRight, ["a", "b", "c"])
    colsWidth {"what": "46%", "a": "18%", "b": "18%", "c": "18%"}
    optCssTheme()
  nbTable t

nbText: &"""
**Blocks of 4 by 4** win by being simple. narry uses the version that takes any strides. It is somewhat slower than the one for tables in order, and it needs no second kernel and no copy.

**Tiles** are the classic. The 64 workers of a group share a small, fast memory. They fetch a tile of each table there together, and multiply from there. MLX does this, with tiles of 64 by 64 or 32 by 32 ([its kernel](https://github.com/ml-explore/mlx/blob/main/mlx/backend/metal/kernels/steel/gemm/gemm.h), under the MIT licence, is
where we read how). Written in WGSL, the language of WebGPU, they lost to plain blocks here. On a graphics card with memory of its own, where fetching costs more, that may turn around; we had none to ask.

**The GPU's own products.** Apple's GPUs have an instruction that multiplies two tables of 8 by 8, and MLX is built on it. WebGPU has no word for it, but wgpu-native, the library under our backend, lists an experimental one. Asking for it always fails, because the library itself says that experiments are off. We changed that word, built
the library on GitHub's Mac, and there it worked: {attempt("coop32", side1024)} and {attempt("coop32", side2048)} ms, against {attempt("block4x4", side1024)} and {attempt("block4x4", side2048)} for the best blocks. That is something at the first size and nothing at the second, and not enough to carry a build of our own. It is on the page [Upstream debt](../../upstream/).

**No checks.** WebGPU looks at every index before it reads, so that no kernel sees memory that is not its own. wgpu-native can leave that out. The plain kernel became {times(tried["plain|checked|" & side2048], tried["plain|unchecked|" & side2048])} times faster, and narry's blocks gained nothing. We keep the checks: a mistake of ours should not read memory that is not ours. And one of the kernels without them, the first with blocks of 4 by 4, gave another last digit for up to {inHundred()} numbers in a hundred. We do not know why that one alone.

So why is MLX still ahead? We do not know. It is not the instruction alone. Its kernel is written in Metal, Apple's own language, and it hands the tiles to the groups along a winding path, so that neighbours in memory are read at about the same time. We did not try that.

## The product that a model needs

A model that learns, such as the logistic regression of `examples/`, does two products in each round, over and over. With 100,000 rows of 32 numbers and 8 classes they are:

- `X ∙ w`, 100,000 by 32 times 32 by 8: what the model says about each row;
- `X.T ∙ e`, 32 by 100,000 times 100,000 by 8: from the error of each row, which way to change the model.

The second is the hard one, and the last column of the table above shows it. Its answer has 256 numbers. A GPU has thousands of workers, and with one worker for a number nearly all of them stand around, while 256 go through 100,000 steps each. Blocks make it worse: 16 workers.

So the long way is cut into pieces of 512 steps. Each piece is a product of its own, with its own workers, and at the end their answers are added. In narry that is a view and two operations it already has:
"""
nbText: "```nim\n" & (block:
  var got = ""
  var on = false
  for line in linesOf("product_that_day.nim"):
    if line.startsWith("  let pieces = "): on = true
    if line.startsWith("  if shape.len != whole.len"): break
    if on: got.add line & "\n"
  got) & "```"
nbText: """
`inPieces` turns 32 by 100,000 into 195 tables of 32 by 512 without moving a number, and what is left over, 160 steps, is a small product of its own.
"""

block:
  type Row = object
    what, cpu, numpy, plain, blocks, mlx: string
  var rows: seq[Row]
  for (shape, words) in [(tall, "`X ∙ w`, 8 classes"), (wide, "`X.T ∙ e`, 8 classes"), ("100000 x 32 x 1", "`X ∙ w`, one column"), ("32 x 100000 x 1", "`X.T ∙ e`, one column"),
                         ("32 x 100000 x 32", "`X.T ∙ X`"), (side1024, "side 1,024"), (side2048, "side 2,048")]:
    let t = mac(shape)
    rows.add Row(what: words, cpu: (if t.cpu == 0: "–" else: ms(t.cpu)), numpy: ms(others["numpy|" & shape]), plain: ms(t.plain), blocks: ms(t.blocks), mlx: ms(others["mlx|" & shape]))
  let t = tabella(rows):
    tabHeader "narry's products on GitHub's Mac", "milliseconds, with the wait for the answer; X has 100,000 rows and 32 columns"
    tabSpanner("processor", columns = ["cpu", "numpy"])
    tabSpanner("GPU", columns = ["plain", "blocks", "mlx"])
    colsLabel {"what": "", "cpu": "narry", "numpy": "NumPy", "plain": "before", "blocks": "now", "mlx": "MLX"}
    fmtMarkdown "what"
    colsAlign(alRight, ["cpu", "numpy", "plain", "blocks", "mlx"])
    colsWidth {"what": "30%", "cpu": "14%", "numpy": "14%", "plain": "14%", "blocks": "14%", "mlx": "14%"}
    optCssTheme()
  nbTable t

nbText: &"""
For the products with few columns NumPy on the processor is still as fast or faster, at this size. An answer of the GPU costs about a millisecond of waiting whatever it is, and these take little more than that. In a fit nobody waits after each product, so the next step, a model that learns on the GPU, will say more.

narry's own processor loops are slow in the square products on this Mac, because its [wide product](../a-product-as-wide-as-the-processor/) is for Intel and AMD.

## Nearer to the exact answer

Adding in pieces changes the order of the additions, so the last digits change. In which direction? We made the same products in `float64`, whose roundings are far smaller, and looked at the number that was farthest away:

| | from the first to the last | in pieces of 512 |
| --- | --- | --- |
| `X.T ∙ e`, one column | {mac("32 x 100000 x 1").offPlain:.5f} | {mac("32 x 100000 x 1").offBlocks:.5f} |
| `X.T ∙ e`, 8 classes | {mac(wide).offPlain:.5f} | {mac(wide).offBlocks:.5f} |
| `X.T ∙ X` | {mac("32 x 100000 x 32").offPlain:.5f} | {mac("32 x 100000 x 32").offBlocks:.5f} |

A long sum in one go adds small numbers to a large one, and each time the end of the small one is cut off. In pieces the sums stay small until the end. NumPy adds a long row in pieces for the same reason. Pietro said yes to another last digit for long sums on a GPU, and [decision 0123](../../decisions/#0123-on-a-gpu-a-product-is-made-in-blocks-and-a-long-one-in-pieces) proposes the same
for long products.
"""
nbNote("""
The new test compares 120 products of random shapes with the plain kernel: vectors, stacks, tables transposed, reversed, or read every second row. It passes with both compilers, and on Nimony it said `850 compiled` where Nim said `582`. Some kernels were compiled again each time they were used.

A kernel is found again by its name. Nimony keeps a short text inside the variable that holds it, and we had asked for its address in a procedure that was over by the time the address was read. The new names, such as `block 3 4 4`, are short. No answer was wrong, only late. Both compilers say 582 now, and the test counts.
""", nkNim, "A short name on Nimony")

nbText: &"""
## What this changes for narry

- `∙` on a GPU works in blocks, for `float32`, `int32` and `uint32`, stacks and views included. A program changes nothing.
- The plain kernel is still there as the check. `gpuPlainProducts(true)` brings it back.
- A product with a small answer and 1,024 steps or more is added in pieces: decision 0123, which waits for Pietro.
- Next is a model that learns on the GPU, and its two products are ready.

Not checked: graphics cards of NVIDIA and AMD, and a Mac that is not shared. On Linux, where a processor plays the GPU, blocks are {times(narry["linux|" & side1024].plain, narry["linux|" & side1024].blocks)} times faster than before at side 1,024.

## Sources

- MLX: [the kernel of its product](https://github.com/ml-explore/mlx/blob/main/mlx/backend/metal/kernels/steel/gemm/gemm.h), and [how it chooses the tiles](https://github.com/ml-explore/mlx/blob/main/mlx/backend/metal/matmul.cpp). Read, not copied.
- [Tattletale](https://github.com/mratsim/tattletale), by Mamy Ratsimbazafy, writes products for GPUs in Nim, and its page reports 94 to 99 percent of the speed of that same MLX kernel from side 1,024 on, on an M4 Max and with inputs of 16 bits. We found no licence in the repository, so we read that page and not its kernels.
- wgpu's [notes on cooperative matrices](https://github.com/gfx-rs/wgpu/blob/v29/docs/api-specs/cooperative_matrix.md), the experimental word for the GPU's own products.
- The [WGSL specification](https://www.w3.org/TR/WGSL/) says what a kernel may read and what happens outside an array.
"""

nbSave
