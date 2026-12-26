## devlog: 26 Dec 2026 18:20 side.25 | What is a shader? | A function that is told where one pixel is and answers with its colour. Type one, watch your GPU call it, and see narry draw the same picture.
## kind: side
import std/[strutils, strformat, os, math]
import nimib
import narry
import ../blocks
import data/what_is_a_shader/[waves, formulas, picture, order]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "what_is_a_shader"

proc wgsl(file: string; first = ""; after = ""): string =
  ## A file of WGSL as a fence, or a piece of it from one text to another.
  let source = readFile(here / file)
  let start = (if first == "": 0 else: source.find(first))
  let stop = (if after == "": source.len else: source.find(after, start))
  doAssert start >= 0 and stop > start, file & " has no such piece"
  "```wgsl\n" & source[start ..< stop].strip & "\n```\n"

proc took(target: string; column: int): string =
  ## Milliseconds from measured.txt: narry's in column 1, the plain loop's in column 2.
  for l in lines(here / "measured.txt"):
    let p = l.split(" | ")
    if p[0] == target: return formatFloat(parseFloat(p[column]), ffDecimal, 1)
  doAssert false, "measured.txt has no " & target

proc said(start: string; file = "browser.txt"): string =
  ## What the figure said in the test browser (browser.txt) or on a phone (iphone.txt): the text between `start` and the next full stop that ends a sentence.
  for l in lines(here / file):
    let i = l.find(start)
    if i >= 0: return l[i + start.len .. ^1].split({'\n'})[0].split(". ")[0].split(", on")[0].strip(chars = {'.', ' '})
  doAssert false, file & " has no " & start

proc onPhone(start: string): string = said(start, "iphone.txt")

proc milliseconds(text: string): float = parseFloat(text.split(' ')[0])

let timesFaster = milliseconds(onPhone("in JavaScript: ")) / milliseconds(onPhone("(apple): "))

const (rows, columns) = (60, 90)
let (x, y) = (across(rows, columns), up(rows, columns))

proc offeredSheet(): string =
  ## The six formulas of the first figure to press, drawn by narry at the time 0.
  var pictures: seq[(string, Array)]
  for f in offered: pictures.add (f.name, f.picture(x, y, 0.0, 5))
  sheet(pictures, rows, columns, 2, "Six pictures, each from one line")

proc addedWaves(): string =
  ## One wave, then two, three, five, seven and eleven.
  var pictures: seq[(string, Array)]
  for many in [1, 2, 3, 5, 7, 11]:
    pictures.add ((if many == 1: "1 wave" else: $many & " waves"), waves(20.0 * x, 20.0 * y, 0.0, many))
  sheet(pictures, rows, columns, 2, "Waves added in more and more directions")

proc threeMoments(): string =
  ## The five waves at three times.
  var pictures: seq[(string, Array)]
  for time in [0.0, 1.0, 2.0, 3.0]: pictures.add (&"time {time:.1f}", waves(20.0 * x, 20.0 * y, time, 5))
  sheet(pictures, rows, columns, 2, "Five waves at four moments")

nbText: """
## The short version

- **A shader is a small function that is told where one pixel is, and answers with its colour.** You write it for one
  pixel. The GPU calls it for all of them, many at the same time, every time the picture is drawn.
- You have written that function already, for arrays: `sin(9.0 * x)` draws stripes in narry and in a shader, letter for
  letter. In narry `x` is a whole row of places. In a shader it is one place.
- What changes is **who goes first**. An array finishes one operation for every pixel, then starts the next. A shader
  finishes one pixel.
- A **kernel**, the program that a GPU runs for arrays, is the same function again. It writes a number into an array
  where the shader hands a colour to the screen.

There are three figures to press. The first and the last run on the GPU of the device you are reading on.

## A picture is a function

Take a picture and forget how it was made. For every place in it there is a colour. That is all a picture is, and "for
every place, a colour" is what we call a function.

So a picture can be written instead of painted. Say how far right a place is, and call it `x`: 0 in the middle, larger
to the right, smaller to the left. Say how far up it is, and call it `y`. Then any formula with `x` and `y` in it is a
picture, once we agree how a number becomes a colour. In this post −1 is blue, 0 is white and 1 is purple.

With narry `x` is a row and `y` is a column, and broadcasting makes the table. Here is a picture of 3 by 6 pixels:
"""

nbCode:
  let right = across(3, 6)      # a row: how far right each column is
  let high = up(3, 6)           # a column: how far up each row is
  echo right
  echo high
  echo round(100.0 * sin(right * high)) / 100.0

nbText: """
The same formulas with more pixels:
"""

nbSvg offeredSheet(), "Six pictures, each from one line of code, drawn by narry. The lines are the ones of the figure below."

nbHowMade """
Each formula is written once, in `formulas.nim`, and narry computes it on a row of 90 numbers and a column of 60. The numbers become 13
shades, and neighbours of one shade in a row become one piece of an SVG path.
""" & codeOf("formulas.nim", "offered") & codeOf("picture.nim", "window")

nbText: """
Now the same with a shader. **The line in the box is the whole picture**: your GPU calls it for each pixel, about sixty
times a second. Press the names from left to right, then change something in the box: a 9 into a 30, an `x` into a `y`,
a `sin` into a `cos`.
"""

nbInteractive("line", sheet([("five waves", offered[5].picture(x, y, 0.0, 5))], rows, columns, 1, "Five waves"),
              "**One line, one picture, drawn by your GPU.** `time` is in seconds. A number needs its point, `9.0`, because the language of the GPU is strict about it.")

nbText: """
The line is compiled while you type, so half a formula gives you the compiler's complaint, and the last good picture
stays.

The page does not hold two versions of each line. Nim compiles `sin(9.0 * x)` for narry, and hands the *text* of the
same line to the GPU. The two languages read it the same way.

## The same work, in another order

If the line is the same, what is the difference? Look at what happens when a formula has several steps. The picture
called *five waves* adds up five waves. Here it is on 40 large pixels, and a dot in a pixel is a wave that has been added there.
"""

nbInteractive("orders", bothOrders(60),
              "**The same 200 additions, in two orders.** Move the slider. The frame is the pixel that was worked on last.")

nbText: &"""
- **The array** adds the first wave to all the pixels, then the second to all the pixels. No pixel is finished until the
  last round, and meanwhile the half-made picture has to be kept somewhere.
- **The shader** adds all five waves to one pixel and is done with it. It keeps one number in its hand.

The second order is what makes a GPU useful. A pixel that is worked out alone needs nothing from its neighbours, so it does not matter who
does it, or when. The figure has one worker. A GPU has thousands, and gives each one a pixel.

On one core of a processor neither order is better by nature. This is one picture of five waves, 360 by 240 pixels:

| | narry, a wave at a time | a plain loop, a pixel at a time |
|---|---|---|
| compiled with C | {took("C", 1)} ms | {took("C", 2)} ms |
| in JavaScript | {took("JavaScript", 1)} ms | {took("JavaScript", 2)} ms |

There is a middle way too. [The recording backend](../a-recording-that-remembers/) of narry takes 8,192 items through all the
steps, then the next 8,192.

## The five waves

One wave is a cosine that runs in some direction: `cos(x)` runs to the right, `cos(y)` runs up, and `cos(x * cos(a) + y * sin(a))`
runs at the angle `a`. Add a few that point in different directions, and patterns appear that nobody drew:
"""

nbSvg addedWaves(), "Waves of the same length, added. Two and three give a pattern that repeats like a tiled floor. Five, seven and eleven do not."

nbHowMade """
`waves` is called with 1, 2, 3, 5, 7 and 11 waves, on the same row and column. The idea is Keegan McAllister's (see the sources).
""" & codeOf("", "addedWaves")

nbText: """
Three waves give a floor of triangles and hexagons. With five the picture has a fivefold symmetry around its centre, and no floor
that repeats can have that. Patterns like it, ordered and never repeating, are called *quasicrystals*. The idea to
draw them by adding waves is from [Keegan McAllister](https://mainisusuallyafunction.blogspot.com/2011/10/quasicrystals-as-sums-of-waves-in-plane.html), who did it with arrays in Haskell.

In narry, `x` is a row, `y` a column, and `total` the whole picture:
""" & codeOf("waves.nim", "waves") & """

In WGSL, the language in which a web page talks to a GPU, all three are one number:

""" & wgsl("waves.wgsl", "fn waves") & """

Both have a loop over the waves. Neither has a loop over the pixels: in narry it is inside each `+`, and in the shader it is outside,
in the GPU.

Two costs hide here. The shader works out `cos(angle)` again for every pixel, though it is the same number for all of them; narry does
it once for each wave. And narry makes a new picture for every step of the formula; the shader makes none.

## What stands around the line

The line of a shader needs a frame around it, and this is all of it. `FORMULA` is where the page puts the line:

""" & wgsl("shader.wgsl") & """

There are two shaders in it, and the names say which is which:

| Mark | Called once for each | Answers |
|---|---|---|
| `@vertex` | corner of a triangle | where the corner is on the screen |
| `@fragment` | pixel inside the triangle | its colour |

A GPU was made to draw triangles, so it wants to know where one is, even when we only want to fill a rectangle. The trick is one triangle
so large that the whole picture is inside it. After that we can forget it. In a game the corners are the work of an artist, and the
vertex shader turns a model of a thousand triangles to face you.

One detail matters when two programs must agree. **The place of a pixel is its middle**: the first one is at 0.5, not at 0. That is why
narry's row starts from `arange(columns) + 0.5`. Without the half, the two pictures would be half a pixel apart.

## The same picture, twice

Here are the two programs on the same pixels. Switch between them while the picture moves, then press *compare the two*.
"""

nbInteractive("twice", sheet([("time 0", waves(20.0 * x, 20.0 * y, 0.0, 5))], rows, columns, 1, "Five waves"),
              "**The same waves by your GPU and by narry**, which runs here in JavaScript, on one core. *Compare* stops at one moment, takes the numbers of both and times them.")
nbAppScript "data/what_is_a_shader/app.nim"

nbHowMade """
The GPU is reached with a few calls of WebGPU, from Nim compiled to JavaScript. Every picture sends sixteen numbers to the GPU, and *compare* runs the
kernel described below, so that the answers can be read back as numbers:
""" & codeOf("app.nim", "frameOf", "byNarry") & codeOf("gpu.nim", "paintOn")

nbText: &"""
The two agree, and not to the last digit. On an iPhone the largest difference was {onPhone("Largest difference between two pixels: ")}, and
{onPhone("of 255: ")} pixels got another shade. The GPU made a picture in {onPhone("(apple): ")} and narry in {onPhone("in JavaScript: ")}, so the GPU was about
{wholeNumber(timesFaster)} times faster. The phone's screen shows only 60 pictures a second, and narry's time is short enough for that too.

Another GPU has another cosine. We also tried a browser on a machine that has none, where a program called SwiftShader stands in for one. There the largest
difference was {said("Largest difference between two pixels: ")}, and the painted pixels were {said("the painted pixels | ")}. The rules of WGSL let a cosine be wrong by almost
0.0005, and promise that only between −π and π. For a colour that is plenty. For an array it is not, which is
why [narry's own functions for the GPU](../a-right-answer-in-float32/) are written by us.

## When the picture moves

Nothing in a shader moves. To make a film, the page draws the picture again with another `time`, and the shader is called again for every
pixel. That has three consequences:

- **A shader remembers nothing.** It does not know what colour the pixel had a moment ago, or what its neighbour is doing now. It gets its place and the
  few numbers that are the same for everyone, and starts from zero. The picture at 100 seconds costs what the picture at 0 costs, and needs none of
  the ones between.
- **Very little travels.** For each picture the page sends sixteen numbers: the size, the time, the number of waves and three colours. The pixels are made where they are
  shown. When narry draws, all {insertSep($(360 * 240), ',')} numbers are made on the processor, and then sent.
- **A number that changes goes in as a number.** The time could be written into the text of the shader, `cos(x + 3.1)`. That would be another program each time, and it
  would have to be compiled again. On the iPhone, compiling took {onPhone("Compiling the shader: ")} and one picture {onPhone("(apple): ")}. *Compare* shows both for your
  device.
"""

nbSvg threeMoments(), "Five waves at four moments. Each picture is made from its time alone, so they can be drawn in any order."

nbText: """
## A kernel is the same thing

[A GPU for narry](../a-gpu-for-narry/) called the program that a GPU runs for arrays a **kernel**. Here is one that computes the same waves, with the same function `at` of the
shader above:

""" & wgsl("kernel.wgsl") & """

| | Shader for a picture | Kernel for an array |
|---|---|---|
| is called for each | pixel | item of the answer |
| is told | the pixel's place | the item's index |
| gives | a colour, to the screen | a number, into an array |
| can read | the numbers sent along, and pictures | the numbers sent along, and arrays |
| can write | its own pixel only | any place of the arrays it is given |

In WebGPU the kernel even has the family name: it is a *compute shader*. The last row is the real difference. Because a kernel may write anywhere, it can sort, add up a column or
multiply two tables, which a function of one pixel cannot.

*Compare* in the figure above runs this kernel, and what comes back is an array like any other.

## Where it comes from

The name is from *shading*: working out how light or dark a surface is where a lamp reaches it. In 1984 the formula for that was already called a **shader**, and it was one formula
for everything in the picture. That does not fit marble and velvet. Robert Cook's paper *Shade Trees*, of that year, let each kind of surface have its own. In 1990 Pat Hanrahan and Jim Lawson
described a whole language to write them in, with shaders for lamps and shaders for surfaces. All this was for pictures that could take their time.

On a graphics card the formulas stayed built in for longer. In March 2001 NVIDIA's GeForce 3 let programs bring their own, with one unit for corners and
four for pixels. A year later ATI's R300 series had more units, and could count with floats and repeat a loop.

Then people looked at the pixels and saw items of an array. In 2004 a group at Stanford presented Brook, a language to compute on graphics cards, with products of tables and Fourier
transforms among its examples. Ian Buck is its first author, and Pat Hanrahan, of the shaders of 1990, its last. The first version of CUDA came with the GeForce 8, where the
units for corners and for pixels had become one kind.

So the order of events is the one of this post: first a function for a pixel, then somebody noticed that a pixel is an item of an array.

## What this taught narry

- **A formula reads the same in both.** All six lines of the first figure are Nim and WGSL at once, so a user who can write narry can write the middle of a shader. Nothing to change.
- **When one kernel does a whole formula, a plain number in it must go in beside the arrays**, not in the kernel's text. With `time` in the text, each picture would
  compile a new kernel. This is now written in the step *One kernel for a whole formula* of the [roadmap](../../roadmap/).
- **A page can lose its GPU.** A browser may take it back at any time, and the figures here start again when it does. It is written in the step *The same kernels in a web page*.
- **What was checked, and where.** An iPhone ran the page and gave the numbers above. The browser we test with cannot show a canvas that a GPU paints, so there we read the
  shader's pixels back from the GPU's memory and compared those. No computer with a GPU of its own has run it yet.

## Sources

- [WebGPU Shading Language](https://www.w3.org/TR/WGSL/), W3C: what the vertex, fragment and compute stages do (13.1), that a pixel's place is its middle, and how
  wrong a cosine may be. [WebGPU](https://www.w3.org/TR/webgpu/), W3C, for the rest of the code.
- Robert L. Cook, [Shade trees](https://history.siggraph.org/learning/shade-trees-by-cook/), 1984, and Pat Hanrahan and Jim Lawson,
  [A language for shading and lighting calculations](https://history.siggraph.org/?p=122073), 1990: we read the abstracts, not the papers.
- Ian Buck and others, [Brook for GPUs](https://graphics.stanford.edu/papers/brookgpu/), 2004, the abstract.
- Keegan McAllister, [Quasicrystals as sums of waves in the plane](https://mainisusuallyafunction.blogspot.com/2011/10/quasicrystals-as-sums-of-waves-in-plane.html), 2011:
  the idea of the waves, there with seven of them and an array library for Haskell.
- R. Townsend, [Fast Calculation of the Lomb-Scargle Periodogram Using Graphics Processing Units](https://arxiv.org/abs/1007.1658), 2010: its introduction tells the way from the
  GeForce 3 to computing on GPUs.
- [The Nvidia GeForce3 launched 25 years ago](https://www.tomshardware.com/pc-components/gpus/the-geforce3-launched-25-years-ago-underappreciated-at-launch-its-impact-shaped-the-industry), Tom's Hardware, 2026: the GeForce 8 and CUDA.
- The timings are of `measure.nim`, on one core of a shared machine in a cloud. `browser.txt` is what the figures said in the test browser, and `iphone.txt` what figure 5 said on an iPhone.
"""

nbSave
