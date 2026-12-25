## devlog: 25 Dec 2026 T | Heal a picture | Lose nine pixels in ten and get the picture back, or most of it: each missing pixel becomes the mean of its neighbours, again and again. A picture to damage and heal, why a wide hole takes so long, and what a mean cannot know.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray, nimarray/draw
import data/heal_a_picture/[heal, scene, picture, check, app]
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/chart.nim", "The bar chart, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/timing.nim", "The clock of bench.nim, from the same post.")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "heal_a_picture"
let measured = parseJson(readFile(here / "measured.json"))
let targets = readFile(here / "targets.txt").strip.splitLines
for line in targets: doAssert "heal: ok" in line, line

proc part(first: string): string =
  ## The declaration of heal.nim that starts with `first`, up to the next empty line that is
  ## followed by a line without indentation, as a fence.
  let lines = readFile(here / "heal.nim").splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(first): inc i
  doAssert i < lines.len, "heal.nim has no line starting with " & first
  var j = i + 1
  while j < lines.len and not (lines[j].len == 0 and (j + 1 >= lines.len or not lines[j + 1].startsWith(" "))): inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc cost(target: string; side: int; what: string): float =
  for way in measured["ways"]:
    if way["target"].getStr.startsWith(target):
      for row in way["rows"]:
        if row["side"].getInt == side: return row[what].getFloat
  doAssert false, "no " & what & " for " & target
proc ns(x: float): string =
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc width(side: int; what: string): float =
  for row in measured["widths"]:
    if row["side"].getInt == side: return row[what].getFloat
  doAssert false

# the damages of the post, each healed once
type Case = object
  name: string
  damaged: Array
  healed: Healed
  lost: int
  average, closed, settled: float     ## how far from the truth, in greys of 256
let truth = scene()
proc heals(name: string; mask: Array): Case =
  let d = lose(truth, mask)
  let h = heal(d)
  let flat = where(mask, mean(truth[not mask]), truth)
  Case(name: name, damaged: d, healed: h, lost: toInt(sum(mask)), average: offBy(flat, truth, mask),
       closed: offBy(h.closed, truth, mask), settled: offBy(h.settled, truth, mask))
let
  sky = heals("a hole in the sky", disc(12.0, 50.0, 7.0))
  sun = heals("a bite out of the sun", disc(23.0, 36.0, 6.0))
  tower = heals("a hole in the lighthouse", disc(30.0, 72.0, 7.0))
  scratches = heals("two scratches", scratch())
  half = heals("half the pixels", grains(0.5, 1))
  nine = heals("nine in ten", grains(0.9, 1))
  most = heals("49 in 50", grains(0.98, 1))
proc g(x: float): string = formatFloat(x, ffDecimal, 1)

doAssert sky.settled < sky.closed / 5.0          # what the text says of the table
for c in [sun, scratches, half, nine, most]: doAssert c.closed < c.settled and c.settled < c.average, c.name
doAssert tower.average < tower.settled and tower.settled < tower.closed

nbText: """
A photograph has a scratch across it. A camera has a few dead pixels. What was there is gone, but the
pixels around it are not, and a pixel is usually a lot like its neighbours. So give each missing
one the mean of the neighbours that are there, and do it again until none is missing.

Purple is missing. Press *heal*:
"""

nbInteractive("heal", firstPanel(), """
**A bay in the evening, 72 rows by 96 columns.** Tap the picture to make a hole of your own. *Lose 9 in 10* is the
one to try. Every turn is computed by nimarray in your browser, with the code of this post.
""")

nbHowMade """
**1. The bay** is not a photograph. It is painted by nimarray from a column of heights and a row of places, back to front: the sky, the hills, the water, the lighthouse. Each `where` paints one thing over what is there:
""" & codeOf("scene.nim", "scene") & """

**2. The holes.** A hole is a mask, and a lost pixel is a NaN. A tap makes a disc; *lose 9 in 10* asks a random number for each pixel.
""" & codeOf("scene.nim", "disc", "grains", "lose") & """

**3. The healing** is `close`, then `settle`, both explained in the post, a turn or a few at each frame:
""" & codeOf("app.nim", "turn") & """

**4. The picture** has a light ground, and over it a path for each of 24 shades of dark, with one more in purple for what is missing:
""" & codeOf("picture.nim", "shade", "pixels") & """

**References**

- The idea, and its name: [Inpainting](https://en.wikipedia.org/wiki/Inpainting), and Manuel M. Oliveira and others, [*Fast Digital Image Inpainting*](https://www3.cs.stonybrook.edu/~richard/docs/inpainting.pdf), 2001.
- Settling: the [Jacobi method](https://en.wikipedia.org/wiki/Jacobi_method).
- The random numbers are NumPy's: [The same random numbers](../the-same-random-numbers/).
- The pixels: [paths in SVG](https://www.w3.org/TR/SVG2/paths.html).
"""

nbNote(&"""
- **Most of a picture can go.** With nine pixels in ten lost, the sun, the hills and the lighthouse
  come back, blurred. A healed pixel is off by {g(nine.settled)} greys of 256 on average.
- **A mean knows smooth things and nothing else.** A hole in the sky heals to within {g(sky.settled)} of a grey. The stripes of the
  lighthouse do not come back at all.
- **A hole twice as wide takes four times the turns**, and it looks finished long before it is.
- **An array between the brackets fits this job.** The turn that repeats touches the hole and nothing
  else, in two lines, without a loop.
- **The minus of a bell curve caught us.** `exp(-x ^ 2)` made a flat sky, without an error, though
  the rule is written in our own guide.
""", nkDone, "What was found")

nbText: """
## The picture

It is drawn by nimarray, from a column of heights and a row of places, so we know the truth and can measure
how close a healing gets. An array of floats: 0 is black, 1 is white. A missing pixel is a NaN, as the post
[A number that is not there](../a-number-that-is-not-there/) suggests for floats. It has three kinds of place on purpose: a sky
that changes slowly, edges, and stripes.

## Closing the hole

Start small. A slope of numbers, 2 more at each step to the right and 10 more at each step down, with nine missing in the middle:
"""

let slope = reshape(arange(25), @[5, 5]) * 2.0
let gap = disc(2.0, 2.0, 1.5, @[5, 5])
let small = lose(slope, gap)
let first = close(small)
let second = close(first)
doAssert toInt(sum(isnan(first))) == 1 and toInt(sum(isnan(second))) == 0

proc turnsOf(names: seq[string]): DrawOptions =
  result = drawOptions(header = false)
  result.axes = @[Axis(name: "turns", one: "turn", labels: names), Axis(name: "rows", one: "row"), Axis(name: "columns", one: "column")]
nbArray(stack(@[small, first, second]), """**Two turns close it.** In the first, the eight missing numbers at the edge of the hole each get the mean of
the neighbours that are there: the 6 is the mean of the 2 above it and the 10 on its left. The one in the middle has no neighbour yet, and waits a turn.""",
  turnsOf(@["missing", "after 1 turn", "after 2 turns"]))

nbText: &"""
The mean of *those that are there* is a sum that skips, and a count. Both come from one procedure,
which adds the picture to itself four times, moved by one step each way:

{part("proc around*")}
No border is needed, because `+=` through the brackets writes into a part of the array, and nothing is added where a pixel has no
neighbour. A turn is then:

{part("proc close*")}
`around(there)` counts the neighbours that are there, since true adds as 1. `edge` is a mask, and
`total[edge] / count[edge]` divides only where there is something to divide by.

## Letting it settle

Look at the closed slope again. Its middle row reads 20, 20, 24, 28, 28, and it should be 20, 22, 24, 26, 28. The hole is closed, but the numbers inside
were made in a hurry, from whichever neighbours came first. In a picture this shows as creases.

So keep going. Every pixel that was missing has four neighbours now, and takes their mean, again and again. Those that were never lost
do not move:
"""

let rested = heal(small, still = 1e-9)
doAssert toFloat(max(abs(rested.settled - slope))) < 1e-6
nbArray(stack(@[second, round(rested.settled * 1e6) / 1e6]), &"**The slope finds itself.** On the left, closed. On the right, after {rested.settling} more turns: every number is the mean of its four neighbours, and they are the ones that were lost.",
  turnsOf(@["closed", "settled"]))

nbText: &"""
This is where lists of positions are at home. `nonzero` says at which rows and columns the hole is, and the neighbours are one away:

{part("type Places*")}
{part("proc places*")}
{part("proc settle*")}
`p[at.up, at.c]` is one number for each missing pixel: the first row with the first column, the second with the second. And because an
array between the brackets gives a *copy*, all of `next` is computed from the old picture before any of it is written.
With loops you need a second list for that, or a pixel reads a neighbour that has already moved.

### What it settles to

"Every missing pixel is the mean of its four neighbours" is an equation for each missing pixel, with as many
unknowns. They have one answer, and it does not depend on how the hole was filled
at first. Think of a wire bent along the edge of the hole, as high as the picture is bright, and a soap film
stretched over it. The film has no bumps of its own: its highest and lowest points are on the wire. Mathematicians call such a
surface *harmonic*, and the equation it solves is Laplace's. Turning until it rests is one of the oldest ways to solve it, named after Carl Jacobi.

## What comes back

Three holes, seen from close by. The first is easy, the second has an edge, the third has stripes:
"""

block:
  var list: seq[Panel]
  for (c, top, left) in [(sky, 1, 39), (sun, 12, 25), (tower, 19, 61)]:
    proc crop(p: Array): Array = p[top ..< top + 22, left ..< left + 22]
    list.add Panel(p: crop(c.damaged), words: "missing")
    list.add Panel(p: crop(c.healed.closed), words: "closed")
    list.add Panel(p: crop(c.healed.settled), words: "settled")
    list.add Panel(p: crop(truth), words: "the truth")
  nbSvg(panels(list, 4, "Three holes: in the sky, at the edge of the sun and in the lighthouse, each missing, closed, settled and as it was"),
    """**Three holes.** The sky comes back. The sun gets a soft edge where it had a sharp one, and is flat where it was round. The lighthouse loses its stripes: from outside
the hole, nothing says that they were there.""")

nbText: "Now lose pixels everywhere, at random:"

block:
  var list: seq[Panel]
  for c in [half, nine, most]:
    list.add Panel(p: c.damaged, words: c.name & " lost")
    list.add Panel(p: c.healed.closed, words: "closed")
    list.add Panel(p: c.healed.settled, words: "settled")
  nbSvg(panels(list, 3, "The bay with half, nine in ten and 49 in 50 of its pixels lost, closed and settled"),
    &"""**From half a picture to almost none.** In the last line {rows * columns - most.lost} pixels of {rows * columns} are left, and you can still tell where the sun is. Closed looks like
torn paper: each pixel that is left spreads until it meets the next. Settled looks like fog with a bright or dark point at each of them.""")

  nbHowMade """
These pictures and the three holes above come from the same runs. Each damage is healed once, when the page is built, and both halves of the healing are kept:
""" & codeOf("", "heals") & """

""" & codeOf("heal.nim", "heal") & """

For the three holes, a square of 22 by 22 pixels is cut out of each result with a slice. Then `panels` puts the pictures side by side, each under its words, with the `pixels` of the first figure:
""" & codeOf("picture.nim", "panels") & """

**References**: those of the first figure, and `check.nim`, which compares the settled holes with the answer NumPy gives to the same equations.
"""

proc left(side: int): int =
  ## The share of the error of a square hole, in %, that is left after 100 turns.
  int(round(100.0 * 16.0 / (PI * PI) * pow(cos(PI / float(side + 1)), 100.0)))

block:
  var table = "| | lost | average grey | closed | settled |\n|---|---:|---:|---:|---:|\n"
  for c in [sky, sun, tower, scratches, half, nine, most]:
    table.add &"| {c.name} | {c.lost} | {g(c.average)} | {g(c.closed)} | {g(c.settled)} |\n"
  nbText: &"""
How far from the truth a healed pixel is on average, in greys of 256. "Average grey" fills every hole with the mean of the rest
of the picture, for comparison:

{table}
We expected settling to win everywhere, and it does not. In the sky it is far better. Where there are edges, closing is a little
closer to the truth: it carries the nearest greys inwards and keeps them apart, and settling blends them. In the
lighthouse no way is any good, and a plain average grey is the least wrong.

So this fills a hole with something *plausible and smooth*, and not with what was there. A healed
picture should say which of its pixels were made up. Here that is easy: the mask says it.

## Why a wide hole takes so long

A mean passes news on by one pixel a turn. Closing a hole takes about as many turns as it is deep, but settling takes many more, since every
pixel has to hear from all sides, many times. Take a square hole in a white wall, fill it with black, and count the turns until its darkest pixel is within a hundredth of white:
"""

nbSvg(barChart(@[
  Bar(name: "a hole 5 pixels wide", value: width(5, "turns"), colour: 1),
  Bar(name: "10 wide", value: width(10, "turns"), colour: 1),
  Bar(name: "20 wide", value: width(20, "turns"), colour: 1),
  Bar(name: "40 wide", value: width(40, "turns"), colour: 1),
  Bar(name: "80 wide", value: width(80, "turns"), colour: 1)],
  "turns to come within a hundredth", "Bar chart: the turns a square hole takes to settle, for five widths"),
  "**Twice as wide, four times the turns.** And each of those turns has four times the pixels to do.")

for side in [5, 10, 20, 40, 80]: doAssert abs(width(side, "turns") - width(side, "theory")) <= 1.0
nbText: &"""
This can be known without counting. What fades slowest is one wide arch across the hole, and one turn multiplies an arch by
cos(π / (*n* + 1)), for a hole of *n* by *n*. For 40 pixels that is {formatFloat(cos(PI / 41.0), ffDecimal, 4)}: a turn takes away three
thousandths of what is wrong. The turns that follow from it are {int(width(5, "theory"))}, {int(width(10, "theory"))}, {int(width(20, "theory"))}, {int(width(40, "theory"))} and
{int(width(80, "theory"))}. The count agrees to within one turn.
"""

nbNote(&"""
It is tempting to stop when a turn changes nothing you can see. In the hole 20 wide, the first turn in which no pixel moves by more than half a
grey comes when the darkest one is still **{int(round(width(20, "greys_off_when_slow")))} greys** from where it is going. In the
hole 80 wide it is {int(round(width(80, "greys_off_when_slow")))}: its middle has not moved at all. Small steps do not mean near. Our first version stopped there, and
a healed hole in the water kept a square in its middle.
""", nkWarning, "Slow is not finished")

const (c, js, np) = ("nimarray, C", "nimarray, JavaScript", "NumPy")
nbText: &"""
## What a turn costs

Nanoseconds for each missing pixel, in a picture of 1000 by 1000 with a round hole of {int(cost(c, 1000, "missing"))} pixels. "The whole picture" is
the same turn written with `around` and `where`, which computes a million means and keeps those in the hole.

| | on C | in a browser | NumPy |
|---|---:|---:|---:|
| closing, one turn | {ns(cost(c, 1000, "close"))} | {ns(cost(js, 1000, "close"))} | {ns(cost(np, 1000, "close"))} |
| settling, the whole picture | {ns(cost(c, 1000, "whole"))} | {ns(cost(js, 1000, "whole"))} | {ns(cost(np, 1000, "whole"))} |
| settling, only the hole | {ns(cost(c, 1000, "settle"))} | {ns(cost(js, 1000, "settle"))} | {ns(cost(np, 1000, "settle"))} |
| settling, plain loops | {ns(cost(c, 1000, "loops"))} | {ns(cost(js, 1000, "loops"))} | |

**Touching only the hole pays** when it is a small part of the picture: here {ns(cost(c, 1000, "whole") / cost(c, 1000, "settle"))} times on C. nimarray is faster than
NumPy on the whole picture, and takes {ns(cost(c, 1000, "settle") / cost(np, 1000, "settle"))} times NumPy's time at lists of positions.

**Reading at pairs is what costs.** One read at a list of rows and a list of columns takes {ns(cost(c, 1000, "pairs"))} ns a pixel on C and {ns(cost(js, 1000, "pairs"))} in a browser. The same
read at one list, with the picture as one long row, takes {ns(cost(c, 1000, "take"))} and {ns(cost(js, 1000, "take"))}. A turn has five such reads and a write, so most of its time goes
there. And the loops are {ns(cost(c, 1000, "settle") / cost(c, 1000, "loops"))} times faster still, on C: for them, this is one short walk.

## The sky that was one flat grey

The first picture had no sun and no hills. The sky was the same grey everywhere, and it healed perfectly, which was
the first sign. The hills are made with bell curves, and one was typed the way Python writes it:
"""

nbCode:
  let x = asarray(@[0.0, 1.0, 3.0])
  echo exp(-x ^ 2)          # grows: Nim reads (-x) ^ 2
  echo exp(-(x ^ 2))        # the bell

nbText: """
In Nim a minus in front binds before `^`, for numbers and for arrays alike, so the bell became a wall
as high as the picture, and the hill covered the sky. [Decision 0046](../../decisions/) knows this trap, the [user guide](../../guide/)
warns of it with this very example, and whoever typed it had just read the rule. That it was written down did not
help. The picture did.
"""

nbNote("""
Decision 0046 is still proposed. It keeps Nim's meaning and refuses nothing; another way it names is to refuse `-x ^ 2`
when the program is compiled, and ask for the parentheses, as JavaScript does. This is one mistake, made by one writer
who knew the rule. We changed nothing: it is evidence for your review.

**Pietro's answer**, 25 December 2026: that reading, and the parentheses it asks for, are normal to him; "move on no refusal". It is written in
[decision 0046](../../decisions/), and nothing changes in the library.
""", nkQuestion, "For Pietro: should -x ^ 2 be refused?")

nbText: &"""
## How others heal pictures

Restorers of paintings call it *inpainting*, and in 2000 Marcelo Bertalmio, Guillermo Sapiro, Vicent Caselles and Coloma Ballester
gave a paper that name: *Image Inpainting*. Their way continues the lines that arrive at the edge of the hole into it, which is just what
a mean cannot do. It took minutes for a small area.

A year later Manuel Oliveira, Brian Bowen, Richard McKenna and Yu-Sung Chang asked how far the simple way goes, and **their *Fast Digital Image Inpainting* is
the settling of this post**: clear the hole, then give every pixel in it a weighted mean of its neighbours, again and again. They use all eight neighbours, and
never the pixel itself. A cracked portrait of Abraham Lincoln from 1865 took them 0.61 seconds. They say what we found, and why it is often enough: one can hope for "a plausible rather than an
exact reconstruction", the holes must be small, and the eye forgives some blur away from sharp edges.

- **For the edges they ask the user.** A line drawn across the hole, two pixels wide, stops the greys of one side from mixing with those of the other. They call it a *diffusion
  barrier*. One along the rim of our sun would keep it sharp.
- **They stop when no pixel changes by more than a threshold, or after a number of turns**, and used 100 for every picture in the paper. That is right for scratches. With our mean of four, a
  square hole 10 wide still has {left(10)}% of its error after 100 turns, and one 20 wide has {left(20)}%.

What people use today has better means:

- **OpenCV** has two ways. One, published by Alexandru Telea in 2004, is a close relative of `close`: it goes from the edge of the hole inwards, nearest pixels first, once.
  A pixel becomes a weighted mean of the known ones around it, up to some pixels away, and each of them also says how the grey is changing where it is, so a slope is carried on
  into the hole. The weights favour pixels that are near and that lie straight across the edge of the hole. Telea finds the simple way visibly more blurred in holes thicker than six pixels, and says that this one
  blurs too beyond 10 to 15. OpenCV's other way takes its equations from the flow of fluids.
- **scikit-image** has `inpaint_biharmonic`. It asks for more than our soap film: a thin plate that bends. The film meets the edge of the hole at any angle; a plate has to
  go through it smoothly.

Both work from what touches the hole. A pattern asks for another kind of healing, which copies a texture from elsewhere in the picture, and the
stripes of a lighthouse are best healed by something that knows what lighthouses look like.

## What was checked, and what was not

The check runs again when this page is built:
"""

nbCode:
  echo checkHeal()

nbText: &"""
- Every turn was compared with plain loops, bit for bit, on three damages, two of them reaching the edge of the picture.
- A small picture with 28 missing pixels, some in a corner, settles to what `numpy.linalg.solve` gives for the 28 equations, within 1e-10.
- The closing also runs on the backend that only records. It needs another spelling there, since `around` writes and that
  backend cannot be written to: rows of zeros joined at the edges (`closeJoined`). The settling was not tried there.
- The same check passes on Nim, with `nim js` and on Nimony.
- The timings were taken once, on {measured["machine"].getStr}. Read the ratios. Why a read at pairs costs three or four times
  a `take` was not looked into.
- One picture was healed, and a drawn one. A real photograph has grain, which the greys in the table would show.
- The paper of 2000 was not read: what is said of it is from the paper of 2001 and from Wikipedia. The ways of others were read, not run, and the barrier was not tried.

## What this taught nimarray

Nothing changes in `src/`. The lessons are filed:

1. **Lists of positions go in pairs, and this is a program that needs it.** [Decision 0048](../../decisions/), proposed, reads
   `p[rows, columns]` as one number for each pair. The other reading, a block, would make a turn of this healing impossible to write so.
2. **`exp(-x ^ 2)`** bites a user who knows the rule. The question above is for decision 0046.
3. **A read at pairs costs three times a `take` on C**, and nearly four in a browser. It is in the [roadmap](../../roadmap/), for the look back
   at phase 2.
4. **`+=` on a part of an array replaces the border** that the [Game of Life](../game-of-life-on-an-array/) had to build. A `pad` was not missed.
5. **Solving a linear system** gets a test with a picture: the equations of a hole, whose answer `heal` already knows.

Two side quests are proposed:

- **Paste without a seam.** Cut the lighthouse out and paste it in another picture. Keep the *differences* between
  its pixels and let its edge take the greys of the new place. The same turns, with one term more.
- **Settle faster.** The turns of a wide hole, four times as many each time it doubles, are an old problem with famous answers: step further than the mean says, or
  heal a small copy of the picture first. Race them on this page's holes.

## Sources

- Wikipedia, [*Inpainting*](https://en.wikipedia.org/wiki/Inpainting), for the restorers and the paper of 2000 (M. Bertalmio, G. Sapiro,
  V. Caselles, C. Ballester, *Image Inpainting*, SIGGRAPH 2000, pages 417 to 424); [*Harmonic function*](https://en.wikipedia.org/wiki/Harmonic_function), for the highest and lowest points;
  [*Jacobi method*](https://en.wikipedia.org/wiki/Jacobi_method) and [*Relaxation (iterative method)*](https://en.wikipedia.org/wiki/Relaxation_(iterative_method)).
- Manuel M. Oliveira, Brian Bowen, Richard McKenna and Yu-Sung Chang, [*Fast Digital Image Inpainting*](https://www3.cs.stonybrook.edu/~richard/docs/inpainting.pdf),
  VIIP 2001, quoted.
- Alexandru Telea, [*An Image Inpainting Technique Based on the Fast Marching Method*](https://webspace.science.uu.nl/~telea001/uploads/PAPERS/JGT04/paper.pdf), Journal of Graphics Tools 9(1), 2004.
- OpenCV, the tutorial [*Image Inpainting*](https://github.com/opencv/opencv/blob/4.x/doc/py_tutorials/py_photo/py_inpainting/py_inpainting.markdown), for the two ways it offers.
- scikit-image, the example [*Fill in defects with inpainting*](https://github.com/scikit-image/scikit-image/blob/main/doc/examples/filters/plot_inpaint.py), and
  the documentation of `inpaint_biharmonic`.
- NumPy 2.5.5, asked for the answer of the equations (`oracle.py`) and timed (`numpy_heal.py`).
- This repository: [A number that is not there](../a-number-that-is-not-there/), which proposed this quest, and
  [A write that is not lost](../a-write-that-is-not-lost/), for arrays between the brackets.
"""

nbAppScript "data/heal_a_picture/app.nim"

nbSave
