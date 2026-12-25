## devlog: 24 Dec 2026 J build.4 | A standard way to draw an array | One call draws any nimarray array: its memory, its strides as jumps, and the array that reads it, as SVG or as text, on Nim, on Nimony and in the browser. The older posts now draw with it.
## kind: build
import std/[strutils, strformat, json, os]
import nimib
import ../blocks
import nimarray
import nimarray/draw

nbInit
nb.usePost()
nb.builtWith("src/nimarray/draw.nim", "The drawing module itself, whole, as it is today.")
nb.builtWith("tests/test_draw.nim", "Its tests, run on Nim, on Nimony and on JavaScript.")

let here = docsDir / "devlog" / "data" / "a_standard_way_to_draw_an_array"
let source = docsDir.parentDir / "src" / "nimarray"
let sizes = parseFile(here / "sizes.json")

proc part(file, start: string): string =
  ## The declaration of `file` (under src/nimarray) that starts with `start`, up to the next
  ## blank line that is followed by a line without indentation: the code as it is today.
  let lines = readFile(source / file).splitLines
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

proc between(file, first, last: string): string =
  ## A Nim fence with the lines of `file` from the one that holds `first` to the one that
  ## holds `last`.
  let lines = readFile(source / file).splitLines
  var i = 0
  while not lines[i].contains(first): inc i
  var j = i
  while not lines[j].contains(last): inc j
  "```nim\n" & lines[i .. j].join("\n").dedent & "\n```\n"

proc kb(n: int): string = $((n + 512) div 1024) & " KB"
let cGrowth = sizes["c"]["with"].getInt - sizes["c"]["without"].getInt
let jsGrowth = sizes["js"]["with"].getInt - sizes["js"]["without"].getInt
doAssert sizes["svg_length"]["c"].getInt == sizes["svg_length"]["js"].getInt and
         sizes["svg_length"]["c"].getInt == sizes["svg_length"]["nimony"].getInt
let drawLines = readFile(source / "draw.nim").splitLines.len

nbText: &"""
The side quest [Pictures of an array](../pictures-of-an-array/) drew a toy array as its
memory, its strides and its shape. Pietro asked whether that could be a standard way to
draw an array, in the library and kept up to date with it, and chose to wait for the real
array. The [reference CPU backend](../the-reference-cpu-backend/) brought it. This step
lifts the drawing out of the posts and into nimarray.

## What was found

- **One call draws any array**: `draw(a)` gives SVG text, `drawText(a)` plain text for a
  terminal. Both show the array as its shape says, under a line with its shape, its dtype
  and its backend.
- **The memory is a part you ask for.** `draw(a, memory = true)` adds the memory the array
  reads and its strides as jumps. The first version of this step drew it always, because
  the drawing came from a post about memory. Pietro's review asked what a drawing is for
  most of the time, and the answer is looking at what an array holds.
- **It runs where the library runs.** The same module draws on Nim 2, on Nimony and in the
  browser, and the three write the same drawing, character for character (the tests compare
  the text drawing letter by letter, and one SVG is {sizes["svg_length"]["c"].getInt}
  characters on all three). The figure you can press below is nimarray itself running in
  this page.
- **A large array is drawn as its head and its tail**, as NumPy prints one, and you can
  name slices to draw in between.
- **A program that draws nothing pays nothing.** The module is not part of `import
  nimarray`: you add `import nimarray/draw`. A small program grows by about {kb(cGrowth)}
  on C and {kb(jsGrowth)} of JavaScript when it draws.
- **The library needed one new function**: `memory(a)`, all the numbers an array reads
  from, also the ones a view steps over. Everything else a drawing needs was already public.
- **A drawing saved to a file stands alone**, with its own colours for light and dark. On a
  site that has its own colours, such as this one, it takes them.
- **The older posts draw with it.** *Pictures of an array*, *Why so many dimensions?* and
  *The reference CPU backend* now call the library, so their figures and the library's
  cannot drift apart.
- **One decision was Pietro's**: where the drawing lives (decision 0028, at the end).

## One call

```nim
import nimarray
import nimarray/draw
```
"""

nbCode:
  let a = reshape(asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), @[3, 4])
  let svg = draw(a)
  echo svg.len, " characters, and it is one svg element: ", svg.startsWith("<svg") and svg.endsWith("</svg>")

nbText: """
That text is a picture. Written to a file it opens in any browser; here it is in the page.
Under every drawing of this post is the code that drew it, as it is written in this page;
the names in it are the ones of the code above it.
"""

nbFigure "Twelve numbers, read as three rows of four.":
  draw(a)

nbText: """
How to read it, from the top:

1. **The header.** One line: the shape of the array, the type of its numbers (its dtype),
   and where they live (its backend).
2. **The arrows.** One for each of the two axes of the grid, with its name: axis 0 goes
   down, axis 1 goes across.
3. **The array.** A tile for each number, laid out as the shape says.

A tile is shaded by its number, from the lightest for 0 (or for the lowest, when there are
numbers under 0) to the strongest for the highest: in the dark mode of this site the
strongest is the lightest blue. The shades let you see the pattern of the numbers before
you read any of them.

## What a drawing is for

The first version of this step drew the memory on top of every array, because the drawing
was born in a post that explains memory. Thinking of who will call `draw`, that is the
rarest use. In order, from the most common:

1. **Looking at data**: what is in this array? The grid, the shape and the dtype, and a
   large array cut to what fits.
2. **Explaining an operation**: indexing, broadcasting, a sum along an axis. Small arrays,
   side by side, with some items marked.
3. **Showing a picture or a field**: an axis spent on colour, axes with names.
4. **Explaining memory and views**: the memory, the strides, the tiles a view steps over.

So `draw(a)` serves the first, and each other part is one word more. Other array libraries
point the same way. Few draw at all; where something was built, it is a summary line or a
picture of the array, never its memory:

| Library | What it shows |
|---|---|
| [Arraymancer](https://mratsim.github.io/Arraymancer/tuto.first_steps.html) | prints a first line with the type, the shape and the backend, then the numbers |
| [Dask](https://docs.dask.org/en/stable/10-minutes-to-dask.html) | in a notebook, a small table (shape, dtype, size) beside an SVG of the array as a grid of its chunks; [`to_svg`](https://docs.dask.org/en/stable/generated/dask.array.Array.to_svg.html) gives that drawing |
| [Lovely Tensors](https://pypi.org/project/lovely-tensors/) | an add-on for PyTorch: a one-line summary (shape, count, range, mean), and `.rgb`, `.chans` and `.plt` to see a tensor as an image, as channels, as a plot |

The header of a drawing follows Arraymancer: the backend is always in it.

## The parts you ask for

**The memory.** `memory = true` draws, over the array, what the array reads from.
"""

nbFigure "The same array with its memory.":
  draw(a, memory = true)

nbText: """
What it adds, from the top:

1. **The memory.** Every number the array reads from, in one row, in the order the
   computer keeps them. The small number under a tile is its place in the row.
2. **The jumps.** One arc for each axis, from the first tile: how far a step along that
   axis goes in memory. This is the **stride** of the axis. Here a step along axis 0, down a
   column, jumps 4 tiles, and a step along axis 1, along a row, jumps 1. An arc has the
   colour of its axis's arrow, so you can follow one from the memory to the array.
3. **The strides and the start, in words**, under the memory they speak of.

**The notes.** `notes = true` writes under the drawing which axis went where and, when
there are tiles in dashes, what they are. They are off by default because the arrows
already say it; a drawing that must be read without this page around it wants them.

**A mark.** `mark` takes the items to mark, counted in reading order. `itemsReadBy(a, v)`
lists the items of `a` that a view `v` of it reads, so a drawing can show which part of an
array a view is.
"""

nbCode:
  let column = slice(a, 1, 1, 2)    # along axis 1: column 1 alone
  echo column, "  ", itemsReadBy(a, column)

nbFigure "Column 1 of `a`, marked in `a`.":
  draw(a, mark = itemsReadBy(a, column))

nbText: """
Whatever `notes` says, two kinds of words are always written: what was left out of an
array too large to draw, and a `legend` of your own.

## What draw returns, and what the page adds

`draw(a)` returns one piece of text, an SVG element, and **everything inside the picture
is in it**: the tiles and also every word. Nothing in the picture is added afterwards by
this site.

| In the picture | Who writes it | Option |
|---|---|---|
| "shape (3, 4) of int64 on cpu" | `draw` | `header`, on |
| the arrows "axis 0" and "axis 1" | `draw` | `arrows`, on |
| the grid of tiles, and the number in each | `draw` | `numbers`, on; off leaves the shades |
| "memory: 12 items", the row of tiles, the small place numbers, the arcs | `draw` | `memory`, off |
| "strides (4, 1), starts at item 0" | `draw` | `memory`, off |
| "axis 0 goes down, axis 1 goes across" under the grid | `draw` | `notes`, off |
| the colours | `draw`, unless the page has them | `style`, on |

A page of this site shows a drawing with the block `nbFigure`. Its body is the code that
draws, and it adds three things **around** the picture, none inside it:

1. the frame;
2. the code under the picture, which is the body as it is written in the page;
3. the caption under that, which is a sentence written by hand for this post.

```nim
nbFigure "Twelve numbers, read as three rows of four.":
  draw(a)
```

It also swaps the colours: a drawing carries its own, and the page takes them away
(`withoutStyle`) because the site has them in its stylesheet. The section
[Colours](#colours) shows a drawing that keeps its own.
"""

block:
  # the defaults, read from the library so that this table cannot fall behind
  let o = drawOptions()
  nbText: &"""
### The defaults

These are the options and what they are when nothing is said, read from the library when
this page was built:

| Option | Default | What it does |
|---|---|---|
| `header` | {o.header} | writes the line with the shape, the dtype and the backend |
| `arrows` | {o.arrows} | draws an arrow with the name of each of the last two axes |
| `numbers` | {o.numbers} | writes a number in each tile wide enough for one |
| `memory` | {o.memory} | draws the memory, its jumps, and the line with strides and start |
| `notes` | {o.notes} | writes under the drawing which axis went where |
| `mark` | none | the items to mark, counted in reading order |
| `edge` | {o.edge} | steps drawn at each end of a long axis; 0 lets the drawing choose |
| `legend` | empty | a line of your own under the drawing |
| `style` | {o.style} | puts the colours, light and dark, inside the SVG |
| `jumps` | {o.jumps} | with the memory: an arc for each stride, when the memory fits one row |
| `ghosts` | {o.ghosts} | draws in dashes a tile read again through a stride of 0 |
| `sel` | {o.sel} | one more item to mark; -1 marks none |
| `tap` | {o.tap} | gives each tile its number, for a page that answers a press |
| `look` | shades | shades by number; or grey levels, or a colour from three numbers |
| `axes` | empty | names for the axes; empty says "axis 0", "axis 1" |
| `keep` | empty | the steps to draw of each axis; empty draws all that fit |
| `maxMemory` | {o.maxMemory} | a longer memory is drawn as its head and its tail |
| `maxTiles` | {o.maxTiles} | an array with more items is drawn as heads and tails |
| `minTile` | {o.minTile} | grids side by side fold onto more lines until a tile is at least this wide |

The first nine are arguments of `draw` itself: `draw(a, memory = true, edge = 3)`. All of
them are in `drawOptions`, whose first fourteen are its arguments and whose last five are
fields to set on what it returns; `draw(a, options)` takes the whole, as the examples with
named axes below do.
"""

nbText: """
## Views, drawn

An array of nimarray is a way to read some memory: a shape, strides, and where to start.
A view is another way to read the same memory, and a drawing with the memory shows what
changed.
"""

nbCode:
  let t = matrixTranspose(a)
  echo "shape ", shape(t), "  strides ", strides(t), "  shares a's memory: ", sharesMemory(t, a)

nbFigure "`matrixTranspose(a)`: the same memory, and the two jumps have swapped. The shades of the array now run down the columns.":
  draw(t, memory = true)

nbCode:
  let odd = slice(a, 1, 1, step = 2)   # along axis 1: from column 1, every second column
  echo odd

nbFigure "The array starts at item 1 and its step along a row jumps 2. The tiles in dashes are still in memory; this array steps over them.":
  draw(odd, memory = true, notes = true)

nbCode:
  let wide = broadcastTo(asarray(@[1, 2, 3]), @[3, 3])
  echo wide, "  strides ", strides(wide)

nbFigure "Three numbers in memory, nine in the array. The jump of axis 0 is a loop: a step down goes nowhere, so the rows in dashes are the first row, read again.":
  draw(wide, memory = true, notes = true)

nbText: """
A mark is drawn in the array and in the memory, to show where an index lands. The item at
`[2, 1]` is the tenth in reading order, number 9.
"""

nbFigure "`a[2, 1]` is at 0 + 2·4 + 1·1 = 9 in memory: the start, plus each index times its stride.":
  draw(a, memory = true, mark = @[2 * 4 + 1])

nbText: """
## Try it

This figure is not a recording. The script of this page is nimarray compiled to JavaScript
with `nim js`: each button calls a function of the library on a real array, and the picture
is drawn again by `draw`, with the memory and the notes.
"""

nbInteractive("library", draw(asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]), memory = true, notes = true, style = false), """
nimarray in this page. Press a button to call that function on `b`; tap a tile of the array
to find it in memory; watch for the reshape that has to copy (try `matrixTranspose`, then a
reshape).
""")

nbHowMade """
The figure is a list of real arrays, one for each button pressed; the last is shown. A button has the call it makes, as text and as a number:
""" & codeOf("app.nim", "offered", "apply") & """

After a press the new array goes at the end of the list, and `render` writes the figure again. The picture is one call, `draw(a, o)`, and the words *a view* or *a copy* are the answer of `sharesMemory`:
""" & codeOf("app.nim", "render") & """

A tapped tile has its place in the attribute `data-i`, which `draw` writes when it is asked with `tap = true`.

**References**

- The drawing itself, `src/nimarray/draw.nim`, is explained in this post. It was first made for [Pictures of an array](../pictures-of-an-array/), whose sources say where its ideas come from.
- When a reshape must copy: NumPy's rule, in [`shape.c`](https://github.com/numpy/numpy/blob/65f89ed83667761ae728c513d40aa5642a868583/numpy/_core/src/multiarray/shape.c).
"""

nbText: """
## In a terminal

A terminal has no pictures, so there is a text drawing with the same parts and the same
defaults: the header and the array; with `memory = true`, first the memory, with a `^`
under each item the array reads, and the strides and the start.
"""

nbCode:
  echo drawText(odd)

nbCode:
  echo drawText(odd, memory = true)

nbCode:
  echo drawText(asarray(@[0.5, 1.25, -3.0, 1000.75]))

nbText: """
`echo a` is unchanged: it still prints the nested brackets, as NumPy does.

## Any number of axes

A page has two directions and an array can have more. The rule is the one of
[Why so many dimensions?](../why-many-dimensions/), which is the rule NumPy follows when it
prints: the **last two** axes are a grid; the axis **before** them repeats the grid side by
side; the one before that repeats the **line of grids**. Each grid has over it the step it
is.
"""

nbCode:
  let three = reshape(a, @[2, 2, 3])

nbFigure "Three axes: a grid for each step of axis 0.":
  draw(three)

nbFigure "And with the memory, three jumps. A step along axis 0 jumps 6 tiles, to the next grid.":
  draw(three, memory = true)

nbText: """
Axes can have names, so that a drawing speaks of days and hours and not of axis 0 and
axis 2. Names are one of the rarer options, set on what `drawOptions` returns. The numbers
here are floats, written short enough for a tile.
"""

nbCode:
  let warm = reshape(asarray(@[11.5, 12.0, 14.25, 13.0, 9.0, 9.5, 12.75, 11.0,
                               10.5, 11.0, 15.5, 14.0, 8.5, 9.0, 13.25, 12.0]), @[2, 2, 4])
  var names = drawOptions()
  names.axes = @[Axis(name: "days", one: "day", labels: @["Monday", "Tuesday"]),
                 Axis(name: "places", one: "place", labels: @[]),
                 Axis(name: "hours", one: "hour", labels: @[])]
  names.legend = "a number is a temperature, in degrees: the stronger the blue, the warmer"

nbFigure "Temperatures of two days, in two places, at four hours.":
  draw(warm, names)

nbText: """
An axis can also be spent on **colour**. When the last axis holds the red, green and blue
of a pixel, `look = lkColour` paints one tile from three numbers, which is how a picture is
an array.
"""

nbCode:
  var pixels: seq[int] = @[]
  for row in 0 ..< 5:
    for column in 0 ..< 8:
      pixels.add 30 + 30 * column    # red grows to the right
      pixels.add 200 - 35 * row      # green fades going down
      pixels.add 60 + 45 * row       # blue grows going down
  let picture = reshape(asarray(pixels, dtUint8), @[5, 8, 3])
  var colour = drawOptions(look = lkColour, notes = true)
  colour.axes = @[Axis(name: "rows", one: "row", labels: @[]), Axis(name: "columns", one: "column", labels: @[]),
                  Axis(name: "colours", one: "colour", labels: @[])]

nbFigure "An array of shape (5, 8, 3) and dtype uint8: 120 numbers, 40 tiles.":
  draw(picture, colour)

nbText: """
With more than four axes to lay out, only the first step of the earliest ones is drawn, and
the drawing says so.

## Large arrays: the head, the tail, and slices in between

An array of sixty thousand numbers does not fit a page, and most of the time one does not
need all of it: one wants to see how it starts, how it ends, and perhaps a place in the
middle. NumPy prints a large array that way, with `...` where it skips. A drawing does the
same in three steps.

First, tiles get smaller, down to a size where a number no longer fits and only the shade
is left. When even those do not fit, each axis that is too long is drawn as its **head**
and its **tail**, with dots in the gap. The small numbers beside a gap say which steps
stand on each side of it, and the last lines say what is drawn of how much.
"""

nbCode:
  var rings: seq[int] = @[]
  for row in 0 ..< 300:
    for column in 0 ..< 200:
      rings.add (row * row + column * column) mod 97
  let large = reshape(asarray(rings), @[300, 200])

nbFigure "An array of 60,000 numbers: the first and the last 24 rows and columns, as shades.":
  draw(large)

nbText: """
To read the numbers, ask for fewer of them. `edge` is how many steps to draw at each end of
an axis (NumPy calls it `edgeitems`); an axis short enough to be drawn whole with that
many is drawn whole.
"""

nbFigure "Three steps at each end of each axis: the four corners of the array, with their numbers.":
  draw(large, edge = 3)

nbText: """
And for a place in the middle, `keep` names the steps to draw, axis by axis. `headAndTail`
writes the list: the first and the last so many, and the steps named in between. Any list
of steps in order will do, and an axis left out of `keep` is drawn as before.
"""

nbCode:
  var middle = drawOptions()
  middle.keep = @[headAndTail(300, 2, @[150, 151]),    # axis 0: two rows at each end, and rows 150 and 151
                  headAndTail(200, 3, @[100, 101])]   # axis 1: three columns at each end, and columns 100 and 101
  echo middle.keep[0]

nbFigure "Rows 150 and 151 and columns 100 and 101, between the head and the tail: nine pieces of one array.":
  draw(large, middle)

nbText: """
The rule is the same for every axis, so it also holds when there are grids side by side:
here the first two and the last two of ten grids, and of each grid its corners. The memory
is cut the same way.
"""

nbCode:
  let deep = reshape(asarray(rings), @[10, 30, 200])

nbFigure "Three axes, each drawn as its head and its tail, and the head and the tail of the memory.":
  draw(deep, edge = 2, memory = true)

nbText: """
The text drawing does it too, with `...`:
"""

nbCode:
  echo drawText(large)

nbText: &"""
## How it is built

The module is `src/nimarray/draw.nim`, {drawLines} lines with its documentation, and it
imports nothing but the library. Three pieces carry it.

### What a drawing knows of an array

A drawing does not reach into a backend. It works on one small record, which holds the
memory as a row and the three things that say how to read it:

{code("draw.nim", "  Strided* = object")}

`strided(a)` fills it from an array:

{code("draw.nim", "proc strided*")}

Why a record and not the array itself: the posts that came before have a toy array of their
own, with integers and the same four fields. They fill a `Strided` by hand and get the
library's drawing, so there is one drawing code for the toy and for the real thing. It also
means a backend with no views can still be drawn: the tape gives its numbers in reading
order, `viewed` is false, and the drawing shows the array alone and says why.

### The one function the library lacked

`shape`, `strides` and `offset` were public. The numbers an array *does not* read were not:
`values(a)` gives only what the array reads, in reading order. A drawing of a view needs the
whole row, with the tiles in dashes. So the backend gained one function, and the concept
that checks a backend with views gained one requirement:

{code("backend.nim", "proc memory*")}

On the CPU backend it reads the buffer as a plain row, through the code that already reads
any view:

{code("backends/cpu.nim", "proc memory*")}

It returns a copy, in the exchange format `Values`, so a drawing can never change an array.

### Where a tile goes

The heart of the layout is small. `plan` decides how many columns, rows, grids and lines of
grids are drawn and how wide a tile is; then four loops walk them, and each tile finds its
number in memory with the sum that is all of strided indexing, the start plus each index
times its stride:

{code("draw.nim", "proc position(")}

{between("draw.nim", "for jr in 0 ..< p.rs.len:", "let y = gy + ys[jr]")}

`p.cs`, `p.rs`, `p.gs` and `p.ls` are the steps that are drawn of the columns, the rows, the
grids and the lines: all of them, or the head and the tail, or the ones `keep` names. `xs`
and `ys` are where each of them starts on the page, a tile after the one before, or a tile
and a gap where steps were skipped:

{code("draw.nim", "proc headAndTail*", "proc chosen(", "proc places(")}

`ordinal` is the item's number in reading order: it is what `sel` marks and what a tile
carries as `data-i` when a page wants to answer a tap. A tile is a ghost when one of its
indices moved along an axis whose stride is 0: it reads an item that an earlier tile
already read.

### The same text on three targets

Nim on C, Nim on JavaScript and Nimony do not print a float the same way, and a drawing
must not depend on who compiled it. So the module writes its own digits, with whole-number
arithmetic only:

{code("draw.nim", "proc floatLabel")}

### Colours

A drawing names no colour for its tiles. A tile has a class (`t0` to `t11` for its shade,
`idle`, `ghost`, `sel`), and `drawCss()` has the rules, written on a dozen CSS variables
such as `--arr-shade` and `--arr-ax0`. Two ways to give them values:

- **Alone** (`style = true`, the default): the SVG carries the rules, a palette for light
  and for dark that follows the reader's system, and its own paper under the tiles. This is
  what `writeFile("a.svg", draw(a))` gives.
- **On a site** (`style = false`): the site puts `drawCss()` in its stylesheet once and
  sets the variables. This site maps them to the tokens of its look, so every drawing above
  is in the colours of Tessere and follows the switch in the header.
"""

nbSvg draw(odd, memory = true), "A drawing as `draw` returns it, with nothing taken away: it stands alone, in its own colours. If your system is in dark mode it is dark, whatever this page wears.", "draw(odd, memory = true)"

nbText: &"""
The limit is said in the module: the colours are CSS, read by a browser. A program that
reads SVG without CSS variables draws the tiles black. That was not tried beyond browsers.

## What it costs

`sizes.sh`, beside this post, compiles a small program twice, without and with one drawing:

| target | draws nothing | draws one array | the drawing adds |
|---|---|---|---|
| C, release, stripped | {kb(sizes["c"]["without"].getInt)} | {kb(sizes["c"]["with"].getInt)} | {kb(cGrowth)} |
| JavaScript, release, not minified | {kb(sizes["js"]["without"].getInt)} | {kb(sizes["js"]["with"].getInt)} | {kb(jsGrowth)} |

Most of what is added is not the drawing code: it is the part of the backend that hands out
the memory of any dtype, which the small program did not use before. A program that does not
write `import nimarray/draw` has none of it. How long a drawing takes was not measured: the
arrays one draws are small, and the largest in this post is drawn as about two thousand tiles.

## The older posts

Three posts drew arrays with code of their own. They are dated and their words stay, but
their figures are now made by the library:

| post | before | now |
|---|---|---|
| [Pictures of an array](../pictures-of-an-array/) | its `draw.nim` drew the toy: memory, jumps, grid, sum | `drawArray`, `drawGrid` and `drawSum` hand the toy to `draw` and `drawBeside`; the mosaic and the dog cut in piles stay its own |
| [Why so many dimensions?](../why-many-dimensions/) | its `draw.nim` had the rule for many axes, `drawNd` | `drawNd` hands the picture to `draw`; the shape read aloud, the pixel and the sound stay its own |
| [The reference CPU backend](../the-reference-cpu-backend/) | borrowed the toy's drawing and gave it the real strides by hand | calls `draw` on the real array |

Their figures gained the words under the drawing and lost nothing; the explorers of the
first two still redraw in the browser, now through the library. [Why arrays?](../why-arrays/)
is not moved: it draws something else, the memory of a list as cells and pointers, and keeps
its own code.

A page of this site now shows a drawing with the block `nbFigure`, with the code that drew
it under it; `nbArray(a, caption)` is the short form, without the code.

## What was checked, and what was not

- The tests (`tests/test_draw.nim`) run on Nim 2, on Nimony (both ways a failure can be
  handled) and on JavaScript: what a drawing knows of a view, the text drawing letter by
  letter for integers, floats, bools, three axes and the tape, and the SVG by what it holds
  (tiles, tiles in dashes, jumps, ghosts, marks, words, a pixel, an empty array, and for a
  large one the head, the tail and the steps kept in between).
- The Reference has every function of the module with an example that runs.
- The three older posts were rebuilt and their figures looked at, at the width of a phone.
- **Not checked**: complex dtypes (the library has no complex values yet, and a drawing of
  one fails with the library's message); SVG readers that are not browsers; a screen reader
  (a drawing has a label that says its shape, and nothing more).
"""

nbNote("""
**Where should the drawing live?** The step built option A, and
[decision 0028](../../decisions/) was proposed until Pietro said.

- **A. A module of nimarray that `import nimarray` leaves out** (recommended):
  `import nimarray/draw`. It is released, tested and documented with the library, so it
  cannot fall behind, and a program that draws nothing carries none of it.
- **B. Part of `import nimarray`**: `draw` is always there, like `$`. One import less; the
  entry point then promises a drawing API to everybody.
- **C. A package of its own**: the library stays smaller on paper; the drawing needs its
  own releases and can fall behind the array it draws.

The record also lists the smaller choices (the names, the default colours, when an array is
cut), each easy to change.

**Pietro's answer**, 24 December 2026: A, "A module beside the entry point". The drawing
stays in `src/nimarray/draw.nim`, reached with `import nimarray/draw`, and
[decision 0028](../../decisions/) is accepted.
""", nkQuestion, "For Pietro")

nbText: """
## What this changes for nimarray

1. **A new module, `nimarray/draw`**, with `draw`, `drawText`, `drawBeside`, `drawOptions`,
   `drawCss`, `strided` and the types `Strided`, `Axis`, `Look`, `DrawOptions`; and one new
   function in the core, `memory`.
2. **A backend with views must give its memory**: `memory` is a requirement of the concept
   `Viewed`. A new backend that has views writes it, or does not compile.
3. **Two new blocks for the pages**, `nbFigure` and `nbArray`, and the site's CSS for drawings is the
   library's `drawCss()`: `docs/theme.nim` only maps its variables to the tokens.
4. **The Reference check learned one thing**: an example may start with an `import` line
   for a module the entry point leaves out.
5. **Posts to come draw with the library.** A side quest keeps a drawing of its own only
   for what the library does not draw.
6. **Left for later**, on the roadmap as they come up: named axes are only words in a
   drawing (decision 0024 keeps names out of `Array`); a drawing of two arrays that share
   memory, side by side over one row; colours written in each tile, for readers without CSS.

## Sources

- [Pictures of an array](../pictures-of-an-array/), for the picture and where it comes
  from: Harris and others, *Array programming with NumPy* (Nature, 2020), figure 1a, draws
  a stride as a jump; Nicolas Rougier's *From Python to NumPy* draws the items a view skips.
- [Why so many dimensions?](../why-many-dimensions/), for the rule that lays out any number
  of axes, and NumPy's [guide for beginners](https://numpy.org/doc/stable/user/absolute_beginners.html),
  where a three-dimensional array is "like a set of tables".
- [The reference CPU backend](../the-reference-cpu-backend/), for what an array is in
  nimarray: a buffer, a shape, strides counted in items, an offset.
- MDN, [`color-mix()`](https://developer.mozilla.org/en-US/docs/Web/CSS/color_value/color-mix)
  and [`prefers-color-scheme`](https://developer.mozilla.org/en-US/docs/Web/CSS/@media/prefers-color-scheme),
  which the colours of a drawing rest on.
"""

nbAppScript "data/a_standard_way_to_draw_an_array/app.nim"

nbSave
