## devlog: 24 Dec 2026 C side.1 | Pictures of an array | How people have drawn the memory, the strides and the stretch of an array, and the same pictures made in Nim, with three you can press.
## kind: side
import std/[strutils, strformat, os, sequtils]
import nimib
import ../blocks
import data/pictures_of_an_array/[toy, draw, mosaic, compare, dog, cut]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "pictures_of_an_array"
let numpy = compareWithNumpy(readFile(here / "numpy_cases.txt"))
doAssert numpy.agree == numpy.chains, "the toy and NumPy differ: " & numpy.differences[0]

proc lineCount(file: string): int = readFile(here / file).strip.splitLines.len

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line that is
  ## followed by a line without indentation: the code as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len:
    if lines[j].len == 0 and (j + 1 >= lines.len or not lines[j + 1].startsWith(" ")): break
    inc j
  lines[i ..< j].join("\n")

proc code(file: string, starts: varargs[string]): string =
  ## A Nim fence with those declarations of `file`.
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

nbNote(&"""
- People draw an array in **five ways** that keep coming back: a block of memory with a header,
  two layouts side by side, colour that follows the item, ghost cells for a stretch, and the
  array shown as a picture. Each is below, with who drew it, and redrawn here by Nim.
- The picture this post is after is **a stride as a jump** between two tiles of memory. The
  NumPy paper of 2020 draws it for one axis of one array. Here it is drawn for every axis of
  any array, and you can press it.
- The library has no array yet, so the post brings a **toy array** of its own: {lineCount("toy.nim")} lines,
  a buffer, a shape, strides and a start. It runs on Nim, on Nimony and in the browser, and gives
  NumPy's answer on all {numpy.chains} chains of operations the explorer can make.
""", nkDone, "What was found")

nbText: """
## Try it first

Twelve numbers sit in memory, in a row. An array is a way to read them. Each button is
something a Python programmer writes after the name of an array, and each press shows what it
does to the memory, which is almost always nothing.
"""

nbInteractive("strides", drawArray(arange(12)), """
The explorer. On top the memory, with one arc per axis: the jump a step along that axis makes.
Under it, the array that reads the memory. Strides are counted in items; NumPy counts bytes,
eight to an item here.""")

nbHowMade """
The explorer keeps a list of arrays, one for each button pressed, and draws the last. `drawArray` hands the array's memory, shape, strides and offset to the library's `draw`:
""" & codeOf("draw.nim", "strided", "drawArray") & """

""" & codeOf("explorer.nim", "render") & """

The array is the toy of this post (`toy.nim`), which the section *The toy array* explains, and each button is one of its operations (`ops.nim`). `where` writes the sum that finds the tapped cell. In the browser it is the same Nim, compiled with `nim js`.

**References**

- The arcs, and the memory above the array: Harris and others, [Array programming with NumPy](https://www.nature.com/articles/s41586-020-2649-2), figure 1, and Nicolas P. Rougier, [From Python to NumPy](https://www.labri.fr/perso/nrougier/from-python-to-numpy/), chapter 3. The rest of this post tells what was taken from whom.
- How `draw` works: [A standard way to draw an array](../a-standard-way-to-draw-an-array/).
"""

nbText: """
Three things to try:

1. Press `.reshape(3, 4)`, then tap a cell. The line under the drawing shows the sum that finds
   it: the start, plus the index along each axis times the stride of that axis.
2. Press `.T`, then `.reshape(12)`. The first moves nothing. The second is the one operation
   here that **has to copy**, and the badge turns from *a view* to *a copy*.
3. Start over, press `[::2]`, then `.reshape(2, 3)`. Half the memory is skipped, and it is
   still a view.

The rest of the post is where these pictures come from, and the code that draws them.

## How people have drawn an array

### A block of memory, and a header

The oldest picture is in [NumPy's reference](https://numpy.org/doc/stable/reference/arrays.ndarray.html):
a long box cut into cells, a small box in front of it called *header*, and an arrow from one
cell to the item it holds. The text beside it gives the whole idea in a formula: an item with
index (n0, n1, ...) is at the sum of each index times a number per axis, the strides.

The sharpest words about that picture are Pauli Virtanen's, in the
[Advanced NumPy](https://github.com/scipy-lectures/scientific-python-lectures/blob/main/advanced/advanced_numpy/index.md)
chapter of the Scientific Python Lectures. About slices he writes: "Everything can be
represented by changing only `shape`, `strides`, and possibly adjusting the `data` pointer!"
That chapter has no drawing of a stride, only code and what it prints.

The drawing is in the first figure of [Array programming with NumPy](https://www.nature.com/articles/s41586-020-2649-2)
(Harris and others, Nature, 2020). Its panel a puts an array of shape (4, 3) beside a small
table (data, data type, shape, strides) and a row of twelve cells. A bracket under one cell
says how many bytes an element takes, and an arrow that leaps three cells says how many bytes
it is to the next row: a stride, drawn as a jump. The same figure greys the cells that a slice
skips and draws the stretched cells of a broadcast in dashes, the two ideas that come next.

The array of that figure, drawn by the toy array of this post. The paper's strides are
(24, 8) bytes; in items of eight bytes that is three and one:
"""

nbCode:
  let x = arange(12).reshape(@[4, 3])
  echo "strides in items ", x.strides

nbSvg drawArray(x), "The array of Harris and others, figure 1a. One arc per axis: a jump of three tiles to the next row, of one tile to the next column."

nbText: """
### Two layouts, side by side

Nicolas Rougier, in the chapter *Anatomy of an array* of
[From Python to NumPy](https://www.labri.fr/perso/nrougier/from-python-to-numpy/) (2017), draws
the same nine items three times with box characters: as a table, as one flat row, and as
bytes in memory. Then he takes every other row and column, `Z[::2, ::2]`, and draws all three
again, with the cells that are skipped in dashes. Nothing has moved, and the picture says so.

The pair itself is older. *The NumPy array: a structure for efficient numerical computation*
(van der Walt, Colbert and Varoquaux, 2011) uses the same nine items and the same slice to
introduce views, in a session with no drawing.

Here is that pair, drawn by this page. The memory is on top, the array under it:
"""

nbCode:
  let z = arange(9).reshape(@[3, 3])
  let v = z.slice(0, step = 2).slice(1, step = 2)   # Z[::2, ::2]
  echo "Z: shape ", z.shape, " strides ", z.strides
  echo "V: shape ", v.shape, " strides ", v.strides
  echo "V reads Z's memory: ", v.sharesMemory(z)

nbSvg drawArray(z), "`Z = np.arange(9).reshape(3, 3)`: every tile of memory is read."
nbSvg drawArray(v), "`V = Z[::2, ::2]`, after Rougier: the tiles in dashes are still in memory, and `V` steps over them."

nbText: """
### Colour that follows the item

Jay Alammar's [A Visual Intro to NumPy and Data Representation](https://jalammar.github.io/visual-numpy/)
(June 2019) draws arrays as coloured cells, and NumPy took his drawings into its own
[guide for absolute beginners](https://numpy.org/doc/stable/user/absolute_beginners.html), with
credit. In his picture of `reshape`, six cells go from light to dark blue, and the two reshaped
tables keep each cell's shade. You can follow an item with your eye, and see that reading order
is what a reshape keeps.

The tiles of this page do the same: a tile's shade is its value, wherever it is read from.
"""

nbSvg drawGrid(arange(6).reshape(@[2, 3])), "`np.arange(6).reshape(2, 3)`"
nbSvg drawGrid(arange(6).reshape(@[3, 2])), "`np.arange(6).reshape(3, 2)`: the shades run in the same order."

nbText: """
### The stretch, with ghosts

Broadcasting has its own classic: an array next to a paler copy of itself, repeated until two
shapes match. NumPy's guide on
[broadcasting](https://numpy.org/doc/stable/user/basics.broadcasting.html) draws it as blocks
with the word *stretch* on an arrow. Jake VanderPlas's
[Python Data Science Handbook](https://github.com/jakevdp/PythonDataScienceHandbook/blob/master/notebooks/02.05-Computation-on-arrays-broadcasting.ipynb)
(2016) draws three cases as cubes, the repeated ones in grey, with code he says is adapted from
astroML's documentation. NumPy's text is careful to add that "the stretching analogy is only
conceptual": nothing is copied.

The hardest of VanderPlas's three cases, a column plus a row, drawn here:
"""

nbCode:
  let column = arange(3).reshape(@[3, 1])
    .broadcastTo(@[3, 3])
  let row = arange(3).broadcastTo(@[3, 3])
  # the toy has no arithmetic:
  # the sum is made by hand, item by item
  var sum = arange(9).reshape(@[3, 3])
  for i in 0 ..< 3:
    for j in 0 ..< 3:
      let k = i * 3 + j
      sum.put(@[i, j], column.values[k] + row.values[k])
  echo "column: strides ", column.strides
  echo "row:    strides ", row.strides

nbSvg drawSum(column, row, sum), "`np.arange(3).reshape(3, 1) + np.arange(3)`. A cell in dashes is a ghost: it is not in memory."

nbText: """
The ghosts are the conceptual part. What is real is in the strides that the code printed: a
**stride of 0**, which the 2011 paper says in a footnote and Virtanen's chapter in a line. A step along that axis goes nowhere, so the same item is read again.
"""

nbSvg drawArray(row), "The row, broadcast to three rows: three items in memory, and the jump of axis 0 is a loop."

nbText: """
### An array you can look at

Alex Rogozhnikov's [einops tutorial](https://github.com/arogozhnikov/einops/blob/main/docs/1-einops-basics.ipynb)
(2018) does not draw arrays at all. It loads six small photographs as one array and shows every
result as an image, so that swapping two axes, or merging two of them, is something you see.
Sasha Rush's [Tensor Puzzles](https://github.com/srush/Tensor-Puzzles) (2022) draws every
example as a grid of coloured squares, more opaque where the value is larger.

A photograph is a lot for a toy. A mosaic is not, and this site is made of tiles already.
[Further down](#a-mosaic-reshaped) a fish of 192 tiles is reshaped.
"""

nbNote("""
Two web searches for an interactive drawing of strides (a page where you press an operation
and see the memory) found tutorials and one teaching app that runs on a server, and no
explorable page. That is two searches, not a proof that there is none.
""", nkWarning, "What was not found")

nbText: """
## The toy array

nimarray's first real array is still in review, and a side quest adds nothing to the library.
So this post has a toy of its own, beside the post and outside `src/`. All of it is here.

An array is four things:
"""

nbText: code("toy.nim", "type", "proc position")

nbText: """
`position` is the formula of NumPy's reference. Everything else follows from it. A new array
gets the plain strides, where the last axis steps by one item and each axis before it steps
over all that comes after:
"""

nbText: code("toy.nim", "proc rowStrides", "proc arange")

nbCode:
  let a = arange(12)
  let m = a.reshape(@[3, 4])
  echo "strides ", m.strides
  echo "m[2, 1] is at ", m.position(@[2, 1])

nbSvg drawArray(m, sel = 2 * 4 + 1), "`m = np.arange(12).reshape(3, 4)`. A step along axis 0 jumps four tiles, a step along axis 1 jumps one. The marked cell is `m[2, 1]`: 0 + 2·4 + 1·1 = 9."

nbText: """
### Operations that move nothing

A transpose reverses the shape and the strides. A slice moves the start, multiplies a stride
and shortens an axis. Neither touches the buffer:
"""

nbText: code("toy.nim", "proc transpose")

nbFold "The slice, with Python's rules for what is left out and for negative numbers":
  nbText: code("toy.nim", "proc slice")

nbCode:
  let t = m.transpose
  echo "m.T: shape ", t.shape, " strides ", t.strides
  echo "contiguous: ", t.isContiguous

nbSvg drawArray(t), "`m.T`: the same memory, and the two jumps have swapped. Reading a row of this array now jumps four tiles at a time."

nbCode:
  let backwards = a.slice(0, step = -1)
  echo "a[::-1] starts at ", backwards.offset
  echo "strides ", backwards.strides

nbSvg drawArray(backwards), "`a[::-1]`: the start is the last tile and the jump goes left."

nbText: """
### The one that sometimes copies

A reshape keeps the reading order. When some strides can read the memory in the new shape, it
is a view. When none can, the items are written again in reading order. The transposed array
is the classic case, and it is Virtanen's example: "there is no way to represent the array
given one stride and the block of memory", so "the reshape operation needs to make a copy".
"""

nbCode:
  let flat = t.reshape(@[12])
  echo "reads m's memory: ", flat.sharesMemory(m)
  echo flat.values

nbSvg drawArray(flat), "`m.T.reshape(12)`: new memory. The shades are shuffled because the items were written in the order `m.T` reads them."

nbText: """
The rule that decides is NumPy's, and it is not the simple one (a view only when the array is
contiguous). NumPy pairs runs of old axes with runs of new axes that hold the same number of
items, and asks only that each run of old axes be one even walk. So a slice with a step can
still be reshaped without a copy:
"""

nbCode:
  let halves = a.slice(0, step = 2).reshape(@[2, 3])
  echo "reads a's memory: ", halves.sharesMemory(a)
  echo "strides ", halves.strides

nbSvg drawArray(halves), "`a[::2].reshape(2, 3)`: still a view, with jumps of six and two."

nbText: code("toy.nim", "proc reshape")

nbFold "The rule, ported from NumPy's `_attempt_nocopy_reshape` (C order only)":
  nbText: "```nim\n" & readFile(here / "reshape_rule.nim").strip & "\n```\n"

nbText: """
### Two more with nothing but strides

Broadcasting is the stride of 0 seen above. And when both axes take the same stride, each row
starts one item after the one before: every window of three neighbours, with no item copied.
NumPy calls it `sliding_window_view`.
"""

nbText: code("toy.nim", "proc broadcastTo", "proc windows")

nbCode:
  let w = arange(6).windows(3)
  echo "shape ", w.shape, " strides ", w.strides

nbSvg drawArray(w), "`sliding_window_view(np.arange(6), 3)`: twelve cells read from six tiles. The two jumps are the same: both axes step one tile."

nbText: """
Since views share memory, writing through one shows in the others. That is what decision 0014
chose for nimarray's reference implementation, and the toy does the same:
"""

nbCode:
  m.put(@[0, 0], 7)
  echo "a[0] is now ", a.values[0]
  echo "m.T[0, 0] is ", t.values[0]
  echo "the copy still has ", flat.values[0]
  m.put(@[0, 0], 0)

nbText: """
## A mosaic, reshaped

The einops idea, with tiles. The fish is an array of shape (12, 16): each item is the number
of a colour. The buttons change how the same 192 items are read. A reshape to rows of another
length tears the picture, because the rows no longer end where the fish's rows end. A
transpose or a reversed axis moves nothing in memory and still turns the fish around.
"""

nbInteractive("mosaic", drawMosaic(fish()), "A fish of 192 tiles. Try `.reshape(8, 24)`, then `.reshape(12, 16)` to mend it, then `.T` and `[::-1]`.")

nbText: "For a page without JavaScript, three of its states:"

nbSvg drawMosaic(fish().reshape(@[8, 24])), "`fish.reshape(8, 24)`: the same items, in rows that are too long."
nbSvg drawMosaic(fish().transpose), "`fish.T`"
nbSvg drawMosaic(fish().slice(1, step = -1).slice(0, step = 2)), "`fish[::2, ::-1]`: every other row, read from the right."

nbHowMade """
The fish is twelve lines of text. Each letter is a colour, and `fish` turns the letters into 192 numbers in a row, read as 12 rows of 16:
""" & codeOf("mosaic.nim", "rows", "fish") & """

`drawMosaic` walks through the array in its own reading order and gives each item a tile, coloured by its number. It knows nothing about fish, which is why a reshape tears it:
""" & codeOf("draw.nim", "drawMosaic") & """

**References**

- Looking at an array instead of its numbers: Alex Rogozhnikov, [*Einops basics*](https://github.com/arogozhnikov/einops/blob/main/docs/1-einops-basics.ipynb).
- The fish was drawn for this post.
"""

nbText: """
## A picture through a pasta cutter

[Kensuke Koike](https://www.kensukekoike.com/) is a Japanese artist who lives in Venice and makes
collages by hand, many of them from one photograph, with nothing added and nothing removed. In
March 2018 he showed one made with a hand-cranked pasta machine
([the video](https://www.dailymotion.com/video/x6gk2zm);
[Lori Dorn's account of it](https://laughingsquid.com/a-clever-collage-shredding-trick/) on
Laughing Squid). A photograph of a dog goes through the cutter and comes out as thin strips. He
deals the strips into two piles, one strip here, the next there, and each pile is the dog
again, narrower. He puts the two side by side, turns them, and cuts across: four dogs, each a
quarter of the size, each a little less sharp.

It is the best picture of a **slice with a step** that this post has met, and no array is in
sight. A pile is every other strip: `dog[:, 0::2]` and `dog[:, 1::2]`. Cutting across is the
same along the other axis. His photograph is his; here is a dog of our own, in tiles, and a
cutter made of slices.
"""

nbInteractive("cutter", drawCut(dog(), @[]), "A dog of 1024 tiles. Cut it twice, then tap one of the four dogs to see which tiles of the first it reads.")

nbText: "The cutter is short, because `slice` already does the work:\n\n" & code("cut.nim", "type Piece", "proc cut")

nbText: """
Each pile is a view: an offset and two strides over the memory of the one dog. The first pile
starts at tile 0 and jumps two columns at a time, the second starts one tile later. After the
second cut the jump between rows is two rows, 64 tiles.
"""

nbCode:
  let whole = dog()
  let four = cut(whole, 2)
  for piece in four:
    echo piece.text, ": shape ", shapeText(piece.view.shape), ", strides ", shapeText(piece.view.strides),
      ", starts at ", piece.view.offset, ", shares memory: ", piece.view.sharesMemory(whole)

nbText: """
Nothing added, nothing removed, in the array's own terms: every tile of the dog is read by
exactly one of the four.
"""

nbCode:
  var readBy = newSeq[int](whole.size)
  for piece in four:
    for p in piece.view.positions: inc readBy[p]
  echo "tiles: ", whole.size, ", read once: ", readBy.count(1), ", by four views of ", four[0].view.size, " tiles each"

nbText: "For a page without JavaScript, the two cuts, each with one pile chosen:"

block:
  var two, quarters: seq[Toy]
  for piece in cut(dog(), 1): two.add piece.view
  for piece in cut(dog(), 2): quarters.add piece.view
  nbSvg drawCut(dog(), two, 1), "`dog[:, 1::2]`, the second pile: the columns it reads stay lit in the dog above."
  nbSvg drawCut(dog(), quarters, 2), "`dog[1::2, 0::2]`: every other column of every other row, from the second row."

  nbHowMade """
The dog is drawn coarse, 16 by 16, and every tile is doubled both ways. Then eleven single tiles are changed, so that neighbours are alike and not always equal:
""" & codeOf("dog.nim", "coarse", "details", "dog") & """

`cut` is above. The drawing puts the whole dog on top and the piles under it. When a pile is chosen, `positions` says which places in memory it reads, and the other tiles of the dog are dimmed:
""" & codeOf("draw.nim", "drawCut") & """

**References**

- The cut: [Kensuke Koike](https://www.kensukekoike.com/)'s collage of a dog, 2018, in [the video](https://www.dailymotion.com/video/x6gk2zm) and in [Lori Dorn's account](https://laughingsquid.com/a-clever-collage-shredding-trick/). No image of his is used.
"""

nbText: """
Why are the four still dogs? Because in a picture a tile mostly looks like its neighbour, so
taking every other one loses detail and keeps the dog. The mosaic was drawn that way: coarse,
each tile doubled, and then a few single tiles changed, such as the light in each eye. Those
single tiles are where the four differ, since each of them lands in one pile only:
"""

nbCode:
  for i in 1 .. 3:
    var differ = 0
    for k in 0 ..< four[0].view.size:
      if four[i].view.values[k] != four[0].view.values[k]: inc differ
    echo four[i].text, " differs from ", four[0].text, " in ", differ, " tiles of ", four[0].view.size

nbText: """
A reshape could not do this. It keeps the reading order and only moves where the rows end,
which is what tore the fish. A step changes which tiles are read at all, and still copies
nothing.

## Is the toy right?

A toy that draws wrong pictures teaches wrong things, so it is checked the way nimarray is:
against NumPy. A small script (`numpy_cases.py`, run with uv) starts from `np.arange(12)`,
applies every chain of up to three of the explorer's operations, and writes what NumPy says:
the shape, the strides, the start, the items, and whether the result still shares memory with
the start. The page runs the toy on the same chains when it is built:
"""

nbCode:
  let cases = readFile(here / "numpy_cases.txt")
  let outcome = compareWithNumpy(cases)
  echo outcome.agree, " of ", outcome.chains, " chains agree"
  echo outcome.copies, " end in memory of their own"

nbText: &"""
And the toy's own check (`toy_check.nim`) runs on the three targets (`targets.sh`):

```text
{readFile(here / "targets.txt").strip}
```

The explorer is the same `toy.nim` and `draw.nim`, compiled with `nim js` when this page is
built and inlined in it: {lineCount("explorer.nim")} lines of Nim for the buttons, no JavaScript written by hand.
"""

nbNote("""
The comparison is with NumPy 2.5.5, on integers, in C order, on chains of up to three
operations from one starting array. Empty arrays, Fortran order and arrays of more than three
axes were not tried. The explorer was pressed in a headless Chromium at a phone's width, in
both modes; it was not tried in other browsers.
""", nkWarning, "What was checked, and what was not")

nbText: &"""
## What this taught nimarray

1. **Strides in items or in bytes is a choice.** NumPy counts bytes, because its buffer is
   bytes. The toy counts items, and on JavaScript a typed array is indexed by item, so bytes
   would have to be divided back. The step `cpu-backend` on the [roadmap](../../roadmap/) now
   says to choose, and to say it in the docs, since `strides` is a word Python users know with
   one meaning.
2. **When a reshape copies is NumPy's rule, not the standard's.** The standard only says that
   `reshape` may reuse memory. Following NumPy here (decision 0004) means porting the rule,
   which is {lineCount("reshape_rule.nim")} lines, and it now exists with its header, a `NOTICE` for NumPy's licence, and
   {numpy.chains} cases. The roadmap step `cpu-backend` points at them.
3. **Nimony wants proof that a variable was given a value.** `var xs: seq[int]` followed by
   `xs.add` compiles on Nim 2 and is an error on Nimony ("cannot prove that xs has been
   initialized"), and so is a `result` that is only added to. The page
   [Nim 2 and Nimony](../../two-compilers/) has a new row.
4. **A page can now hold a program.** The blocks `nbInteractive` and `nbAppScript` compile a
   Nim file with `nim js` at build time and inline it. A build post can use them to let a
   reader press on the real array.
5. **A side quest may come early if it brings its own toy.** The guidelines said that before
   the first array only history makes sense. This quest was asked for before that, and it
   worked because the toy lives in the post's data folder and nothing went into `src/`. The
   page [Side quests](../../side-quests/) and `AGENTS.md` say so now.

Three side quests this one proposes, added to the list as planned:

- **The same pictures, of the real array**: once the CPU backend has views, a block that
  draws any nimarray array with its memory, for the posts and for finding bugs.
- **Are smaller strides faster?** Virtanen's chapter draws a cache line and asks the question.
  Measure it, on C and on JavaScript, walking the same array by rows and by columns.
- **Broadcasting, as a game**: two shapes are dealt, the reader says what shape comes out or
  that it fails, and the ghosts show why.

## Sources

- NumPy, [The N-dimensional array](https://numpy.org/doc/stable/reference/arrays.ndarray.html)
  (the figure and the formula of strided indexing), [Broadcasting](https://numpy.org/doc/stable/user/basics.broadcasting.html),
  [the absolute basics for beginners](https://numpy.org/doc/stable/user/absolute_beginners.html),
  and the reshape rule in
  [`shape.c`](https://github.com/numpy/numpy/blob/65f89ed83667761ae728c513d40aa5642a868583/numpy/_core/src/multiarray/shape.c).
  Read in the repository at that commit. BSD-3-Clause.
- Nicolas P. Rougier, [From Python to NumPy](https://www.labri.fr/perso/nrougier/from-python-to-numpy/)
  (2017), chapter 3, also in [its repository](https://github.com/rougier/from-python-to-numpy/blob/master/03-anatomy.rst).
  CC BY-NC-SA 4.0: the idea is reproduced, not the drawing.
- Pauli Virtanen, [Advanced NumPy](https://github.com/scipy-lectures/scientific-python-lectures/blob/main/advanced/advanced_numpy/index.md),
  in the Scientific Python Lectures. CC BY 4.0. The quotations are from it.
- Jake VanderPlas, [Python Data Science Handbook](https://github.com/jakevdp/PythonDataScienceHandbook/blob/master/notebooks/02.05-Computation-on-arrays-broadcasting.ipynb)
  (2016), the chapter on broadcasting and the figure's code in its appendix.
- Jay Alammar, [A Visual Intro to NumPy and Data Representation](https://jalammar.github.io/visual-numpy/)
  (26 June 2019), also in [its repository](https://github.com/jalammar/jalammar.github.io/blob/master/_posts/2019-06-26-visual-numpy.md).
- Alex Rogozhnikov, [einops](https://github.com/arogozhnikov/einops), the tutorial *Einops basics*.
- Sasha Rush, with Marcos Treviso, [Tensor Puzzles](https://github.com/srush/Tensor-Puzzles).
- Charles R. Harris and others, [Array programming with NumPy](https://www.nature.com/articles/s41586-020-2649-2),
  Nature 585 (16 September 2020), CC BY 4.0. Also on [arXiv](https://arxiv.org/abs/2006.10256).
- Stéfan van der Walt, S. Chris Colbert and Gaël Varoquaux,
  [The NumPy array: a structure for efficient numerical computation](https://arxiv.org/abs/1102.1523),
  Computing in Science and Engineering 13 (2011).
- Kensuke Koike, the collage of a dog cut with a pasta machine (March 2018):
  [the video](https://www.dailymotion.com/video/x6gk2zm), credited to him, and Lori Dorn,
  [A Clever Collage Shredding Trick](https://laughingsquid.com/a-clever-collage-shredding-trick/),
  Laughing Squid (16 March 2018). [His site](https://www.kensukekoike.com/), and
  [Wikipedia](https://en.wikipedia.org/wiki/Kensuke_Koike) for the facts of his life. The idea
  is retold with a drawing of our own: no image of his is used.
- Not read: Lev Maximov's *NumPy Illustrated*, on Medium.
- The code of this post: [`docs/devlog/data/pictures_of_an_array/`](https://github.com/pietroppeter/nimarray/tree/main/docs/devlog/data/pictures_of_an_array).
"""

nbAppScript "data/pictures_of_an_array/explorer.nim"

nbSave
