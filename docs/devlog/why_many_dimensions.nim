## devlog: 24 Dec 2026 G side.3 | Why so many dimensions? | A grey picture has two axes. Colour adds a third, a clip a fourth, a batch of clips a fifth. Each axis arrives because a real thing needs it, and each can be pressed.
## kind: side
import std/[strutils, strformat, os]
import nimib
import ../blocks
import data/why_many_dimensions/[nd, scenes, draw, slicer, panels, compare]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/pictures_of_an_array/toy.nim", "The toy array of *Pictures of an array*, which this post builds on.")
nb.builtWith("docs/devlog/data/pictures_of_an_array/reshape_rule.nim", "The rule for a reshape, which that toy imports.")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/loudspeaker.nim", "The browser's loudspeaker, from the post A sound as a picture.")

let here = docsDir / "devlog" / "data" / "why_many_dimensions"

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

proc thousands(n: int): string = insertSep($n, ',')

proc answer(file, question: string): string =
  ## What a script wrote down for `question` (a line `question | answer` of `file`).
  for line in readFile(here / file).splitLines:
    let parts = line.split(" | ")
    if parts.len == 2 and parts[0] == question: return parts[1]
  doAssert false, file & " has no line for " & question

let colour = picture()
let film = clipScene()
let air = roomScene()
let sound = tune()
let photo = 3000 * 4000 * 3
let second = 30 * 1080 * 1920 * 3
let song = 180 * 44100 * 2
let everything = @[all, all, all, all]
var targetRows = ""
for line in readFile(here / "targets.txt").strip.splitLines:
  targetRows.add "| " & line & " |\n"
targetRows = targetRows.strip
let clipsAxis = Axis(name: "clips", one: "clip", labels: @[])
let withAlpha = Axis(name: "colours", one: "colour", labels: @["red", "green", "blue", "alpha"])

nbNote(&"""
- **An axis is a way in which the thing can vary.** A grey picture varies down and across:
  two axes. A colour picture also varies in which colour is measured: three. A clip also
  varies in time: four. A batch of clips also varies in which clip: five. Nobody chose five
  to be clever. The ladybird below needed them.
- **More of the same kind makes an axis longer, a new kind of step makes a new axis.**
  Transparency is a fourth number beside red, green and blue: the axis of the colours goes
  from 3 to 4, and the picture still has three axes.
- **Sound is two axes**, samples by channels, and **the air of a room is four here**:
  moments by slices by heights by places. The weather of the Earth is the same array, larger.
- **A page has two directions, so a drawing has to spend the other axes on something else**:
  grids side by side, lines of grids, colour, time, a loudspeaker. One rule of
  {part("../../../../src/nimarray/draw.nim", "proc drawGrid").splitLines.len} lines draws every figure of this post
  (since the step [A standard way to draw an array](../a-standard-way-to-draw-an-array/), it is the library's).
- **Choosing one step along an axis removes that axis**, and copies nothing. One frame of
  the clip is a picture. One row of the clip, kept through time, is a picture too, and a
  surprising one.
- The numbers grow fast: the picture here is {thousands(colour.size)} numbers, the clip
  {thousands(film.a.size)}, the batch {thousands(batch().size)}. A photograph from a phone
  is about {thousands(photo)}, and one second of film on a television {thousands(second)}.
""", nkDone, "What was found")

nbText: """
## Where the last two posts stopped

[Pictures of an array](../pictures-of-an-array/) drew arrays as rows and as tables.
[Why arrays?](../why-arrays/) kept a weather notebook: three days, four readings a day, a
table of twelve temperatures. Both stopped at two axes, and a table is easy to believe in.
But NumPy's array is called `ndarray`, for *N-dimensional*, and its
[guide for beginners](https://numpy.org/doc/stable/user/absolute_beginners.html) says a
three-dimensional array is "like a set of tables, perhaps stacked as though they were
printed on separate pages". Who needs a stack of tables, or a stack of stacks?

This post answers with four things that everybody knows: a picture, a short film, a sound
and the air of a heated room, which is the weather in small. In each, the numbers are the thing itself: how bright a point is, where
the cone of a loudspeaker is, how warm the air is at one point.

One word first. The same guide warns that *dimension* is used for two things: an array
that holds three points of a four-dimensional space "has only two axes". So this post says
**axis** for a direction in which an array can be stepped through, and counts axes.

## A grey picture: two axes

A camera that sees no colour measures one thing at each point: how much light arrived. It
writes a number from 0, black, to 255, white. The points are in rows and columns, so the
picture is a table: ten rows of twelve numbers here. Each tile below is one number, and it
is painted as bright as the number says.
"""

nbSvg drawNd(sheetPicture(shGrey, tap = false)), "A grey picture, shape (10, 12): 120 numbers, each the brightness of one point. Something sits in the middle. What is it? It is hard to tell, on purpose: the next section answers."

nbText: """
There is a bright dot near the top, a dark line near the bottom, and in the middle a patch
with a few dark dots. The patch is hard to make out: its numbers, 96, are close to the 80 to
86 around it. Two axes are all a grey picture needs, and they are not enough to see what
this is.

## Colour: the third axis

A colour camera measures three things at each point: how much red light arrived, how much
green, how much blue. A screen does the opposite: each of its points has three small lamps,
and the three numbers say how bright each lamp is. So every pixel is three numbers, and the
picture has a third axis, three steps long.
"""

nbSvg drawShape(colour.shape, pictureAxes()), "The shape of the colour picture, read aloud."

nbInteractive("picture", picturePanel(shColour, -1), """
The same leaf, in colour: a ladybird. Press **red**, **green** and **blue** to see each of
the three numbers alone, and **grey** to go back to the picture above. Tap a tile to read
its numbers.""")

nbHowMade """
**1. The ladybird** is five lines of text, a letter for each pixel. The leaf is a rule: green, a little uneven, with a darker vein and one drop of dew. `over`, further down, lays one on the other.
""" & codeOf("scenes.nim", "sprite", "leafAt", "ladybird", "picture") & """

**2. A button** chooses one step along the axis of the colours, or their mean for the grey:
""" & codeOf("panels.nim", "sheetPicture") & """

**3. One rule draws every array of this post.** The last two axes are a grid; an axis before them repeats the grid; one before that repeats the line of grids. When the last axis is the colours, it is not laid out: its three numbers are the colour of the tile. That is `draw` of the library, told the names of the axes:
""" & codeOf("draw.nim", "drawNd") & """

**References**

- The order of the axes of a picture: scikit-image, [A crash course on NumPy for images](https://scikit-image.org/docs/stable/user_guide/numpy_images.html).
- Laying a picture with alpha over another: [Alpha compositing](https://en.wikipedia.org/wiki/Alpha_compositing).
- The ladybird and the leaf were made for this post.
"""

nbText: &"""
Three things to see:

1. In **colour** the ladybird is plain. Tap its back: `[215, 40, 35]`, much red, little
   green and blue. Tap the leaf beside it: about `[56, 140, 58]`, mostly green.
2. In **red** the back is bright and the leaf dark. In **green** it is the other way
   round. Each of these is a table of 120 numbers, a grey picture of its own.
3. In **grey** the two nearly meet: the mean of 215, 40 and 35 is {grey(colour).at(@[5, 4])}, the mean of the
   leaf's three numbers is about 84. The difference between a ladybird and a leaf was in
   the third axis.

Seeing one colour alone is the first operation that only makes sense with three axes: one
step along the last axis, all of the other two. In Python it is `picture[:, :, 0]`. In the
toy of this post it is `pick`:

{code("nd.nim", "proc pick")}

Nothing is copied. The picture is {colour.size} numbers in memory, one row of them:
red, green, blue of the first pixel, then of the next. The red sheet reads every third.
"""

nbCode:
  let redSheet = colour.pick(2, 0)        # picture[:, :, 0]
  echo "picture: shape ", colour.shape, ", strides ", colour.strides
  echo "its red: shape ", redSheet.shape, ", strides ", redSheet.strides
  echo "shares memory: ", redSheet.sharesMemory(colour)
  echo "picture[5, 4] = ", colour.pick(0, 5).pick(0, 4).values

nbText: """
Here are the three sheets side by side. To draw them so, the axis of the colours was moved
to the front: the array is read as 3 sheets of 10 rows of 12, instead of 10 rows of 12
pixels of 3. Again nothing moves in memory.
"""

nbSvg drawNd(Picture(a: colour.moveAxis(2, 0), axes: @[pictureAxes()[2], pictureAxes()[0], pictureAxes()[1]],
                     look: lkGrey, tintByGrid: true, sel: -1)),
  "`np.moveaxis(picture, 2, 0)`, shape (3, 10, 12): each sheet says how much of one colour there is at each point."

nbText: &"""
{code("nd.nim", "proc moveAxis")}

Both orders are in use. [scikit-image](https://scikit-image.org/docs/stable/user_guide/numpy_images.html)
keeps a colour picture as `(row, col, ch)`, with the colours last, and says that "other
software may follow different conventions". [PyTorch](https://docs.pytorch.org/docs/stable/generated/torch.nn.Conv2d.html)
is one: its layers for pictures expect the colours before the rows. A library that can
move an axis without copying lets both live with the same numbers.

### Transparency: a longer axis, not a new one

The ladybird and the leaf were drawn apart. The ladybird is a small picture, five by five,
and a picture is a rectangle, while a ladybird is round. So each of its pixels carries a
fourth number, called *alpha*: 255 where there is ladybird, 0 where there is none.
"""

nbSvg drawNd(Picture(a: ladybird().moveAxis(2, 0), axes: @[withAlpha, pictureAxes()[0], pictureAxes()[1]],
                     look: lkGrey, tintByGrid: true, sel: -1)),
  "The ladybird alone, shape (5, 5, 4), as four sheets. The last one is alpha: white where the ladybird is, black where the leaf will show."

nbText: &"""
Laying it over the leaf mixes, for each pixel and each colour, the two pictures in the
proportion alpha says:

{code("scenes.nim", "proc over")}
"""

nbSvg drawNd(Picture(a: leaf(), axes: pictureAxes(), look: lkColour, sel: -1)), "`leaf()`, shape (10, 12, 3)."
nbSvg drawNd(Picture(a: ladybird().over(leaf(), 3, 3), axes: pictureAxes(), look: lkColour, sel: -1)), "`ladybird().over(leaf(), 3, 3)`: the corners of the ladybird's square let the leaf through."

nbText: """
Alpha did not add an axis. It is one more number of the same kind as red, green and blue,
a property of a pixel, so the axis of the colours grew from three steps to four. A new axis
appears when there is a new way to step: down, across, through the colours. The next one
is time.

## A clip: the fourth axis

The ladybird walks. A film is a picture, then another, then another: eight of them here,
one column further to the right in each. Eight pictures of one shape are one array with one
more axis in front.
"""

nbSvg drawShape(film.a.shape, film.axes), "The shape of the clip."

nbText: """
The figure below holds the whole clip, and a line of buttons for each of its four axes.
**all** keeps the axis whole. **+** and **−** choose one step along it, and then that axis
is gone from the result. Under the buttons: what is left, in words, and its drawing.
"""

nbInteractive("clip", slicerPanel(film, everything), """
The clip, shape (8, 10, 12, 3). Start by pressing **+** on *frames*, then **play the
frames**.""")

nbHowMade """
**1. The clip** is eight pictures stacked, the ladybird one column further in each:
""" & codeOf("scenes.nim", "clip") & """

**2. A choice** for each axis, all of it or one step. `part`, shown below, takes the steps that were chosen, and `picture` keeps the names of the axes that are left, which the drawing needs. If one colour was chosen, the tiles are shades of it:
""" & codeOf("slicer.nim", "picture") & """

**3. Playing** is pressing **+** on *frames* with a clock. The figure of the room, further down, is the same program with another array.

**References**: the names of the axes are those of [scikit-image's guide](https://scikit-image.org/docs/stable/user_guide/numpy_images.html); the drawing is the one of the ladybird above.
"""

nbText: """
Four things to try, each from *all* on every axis:

1. **One frame.** Press + on *frames*: `clip[3, :, :, :]` is a picture, three axes. This is
   what a film player does thirty times a second.
2. **One row, through time.** Put *frames* back to all and press + on *rows* until row 5.
   What is left has frames, columns and colours: it is a picture again, but its rows are
   moments. The ladybird's walk is a slanted band: one photograph of a whole movement.
3. **One pixel, through time.** Choose also column 6: eight pixels, the colour of one point
   of the leaf as the ladybird passes over it. Green twice, then its head and a spot, black,
   then its back, red, and green again.
4. **One colour, through time.** All frames, rows and columns, and *red* on the colours:
   eight grey pictures, the red sheet of every frame.

For a page without JavaScript, the second and the third:
"""

nbSvg drawNd(film.picture(@[all, 5, all, all])), "`clip[:, 5, :, :]`, shape (8, 12, 3): row 5 of every frame. Time goes down."
nbSvg drawNd(film.picture(@[all, 5, 6, all])), "`clip[:, 5, 6, :]`, shape (8, 3): one pixel in every frame."

nbText: &"""
Every one of these is `pick`, once for each axis with a step chosen:

{code("slicer.nim", "proc part")}

And every one is a view. The start moves to the first number wanted, and the strides that
are left say how far apart the next ones are:
"""

nbCode:
  let whole = film.a
  echo "clip: shape ", whole.shape, ", strides ", whole.strides
  for choice in [@[3, all, all, all], @[all, 5, all, all], @[all, 5, 6, all], @[all, all, all, 0]]:
    let p = film.part(choice)
    echo film.codeText(choice), ": shape ", p.shape
    echo "  strides ", p.strides, ", starts at ", p.offset, ", view: ", p.sharesMemory(whole)

nbText: """
The strides of the clip read like a clock: the next frame is 360 numbers on, the next row
36, the next pixel 3, the next colour 1.

## A batch: the fifth axis

One clip is one example. A program that learns from clips is shown many, and shows itself
several at once, because doing the same arithmetic to several clips in one go is what an
array is good at. Several clips of one shape are, once more, one array with one more axis
in front. Here are four: the ladybird on three different rows, and the first clip again,
played backwards.
"""

nbSvg drawShape(batch().shape, @[clipsAxis] & film.axes), "The shape of the batch: five axes."
nbSvg drawNd(Picture(a: batch(), axes: @[clipsAxis] & film.axes, look: lkColour, sel: -1)),
  "`batch()`, shape (4, 8, 10, 12, 3): a line for each clip, and in it a small picture for each frame, 0 to 7."

nbText: &"""
The fourth clip cost nothing to make: it is `clip[::-1]`, the first one read from its last
frame to its first, a view like the ones above.

{code("scenes.nim", "proc batch")}

This is how the people who work with pictures name their axes.
[scikit-image's guide](https://scikit-image.org/docs/stable/user_guide/numpy_images.html)
has the list, and it adds an axis this post has no example of: depth. A scan of a body is a
stack of grey pictures, one for each slice, which the guide calls planes.

| what it is | its axes, in scikit-image's words | axes |
|---|---|---|
| a grey picture | `(row, col)` | 2 |
| a colour picture | `(row, col, ch)` | 3 |
| a scan: a grey picture with depth | `(pln, row, col)` | 3 |
| a colour picture with depth | `(pln, row, col, ch)` | 4 |
| a colour film | `(t, row, col, ch)` | 4 |
| a colour film with depth | `(t, pln, row, col, ch)` | 5 |

A batch puts one more in front of any of these. PyTorch writes the input of its layers for
pictures as `(N, C, H, W)`: N pictures, C colours, a height and a width.

## A sound: samples by channels

A loudspeaker makes sound by pushing air with a cone that moves out and in. A recording is
the position of the cone, written down many times a second. Each writing is a *sample*:
a whole number, from -32768, pulled all the way in, to 32767, pushed all the way out. That
is one axis, time.

The second axis is for stereo: two loudspeakers, or two ears, each with its own cone. Two
*channels*. SciPy's [`wavfile.read`](https://docs.scipy.org/doc/scipy/reference/generated/scipy.io.wavfile.read.html)
gives exactly this: "1-D for 1-channel WAV, or 2-D of shape (Nsamples, Nchannels) otherwise".

The sound here is made by the page: two seconds, 8000 samples a second, as a telephone.
The left channel plays eight short notes, the right one two long ones.
"""

nbSvg drawShape(sound.shape, @[Axis(name: "samples", one: "sample"), Axis(name: "channels", one: "channel")]), "The shape of the sound."

nbInteractive("sound", soundPanel(sound, tkBoth), """
Press a button to hear that part of the array. The drawing shows its first 64 samples.
With headphones, `sound` has the short notes in the left ear and the long ones in the right.""")

nbText: &"""
Three things to hear:

1. `sound[:, 0]` and `sound[:, 1]` are one step along the axis of the channels, the same
   `pick` that took the red out of the picture. Each is a sound with one axis.
2. `sound[::2]` keeps every other sample. Played at the same pace it lasts half as long,
   and every note is an octave higher: the cone goes out and in twice as often.
3. `sound[::-1]` is the sound backwards. A note that began loud and faded now swells and
   stops.

None of the buttons copies a number before handing them to the loudspeaker. The notes are
triangle waves, made of whole numbers only, so that the same samples come out on every
compiler:

{code("scenes.nim", "proc triangle", "proc tune")}

A song is the same array, longer: three minutes on a compact disc, at 44100 samples a
second in two channels, are {thousands(song)} numbers.

## The weather in a room: four axes

The notebook of [Why arrays?](../why-arrays/) had the temperature of one place. But air is
not in one place, and it moves. The oldest picture of why is a room in winter, with a heater
by one wall and a cold window in the wall across. The air at the heater warms, and warm air
is lighter, so it rises. It runs along the ceiling, cools at the window, sinks, and comes
back along the floor to be warmed again. The air goes round: a *convection cell*.

In 1735 George Hadley saw the Earth as such a room: the equator is the heater, the poles are
the window, and the wind that comes back along the ground is the trade wind
([Hadley cell](https://en.wikipedia.org/wiki/Hadley_cell)). The real Earth turns, so its
cell ends a third of the way to the pole, but the idea is his.

To write down the air of the room, put a thermometer at every point of a grid: five heights,
from the ceiling to the floor, by eight places across, from the heater's wall to the
window's wall. That is a table, and it is the room seen from the side. The window does not
span the wall, so do it in three slices of the room: by the window, mid room, the far side.
A third axis. And read all of them again as the room warms: a fourth.
"""

nbSvg drawShape(air.a.shape, air.axes, "temperatures"), "The shape of the air of the room."

nbText: &"""
The numbers come from a rule of a few lines, run when the page is built. It is a toy, not
physics: the room starts at {coldRoom} degrees, the heater holds {heater}, the window {window}, and at each step
the air is carried round the loop and mixes a little with what is next to it.

{code("scenes.nim", "proc step")}
"""

nbInteractive("room", slicerPanel(air, everything), """
The air of a room after the heater is turned on, in degrees Celsius: the stronger the blue,
the warmer. Each grid is the room seen from the side: the heater is at the bottom left, the
window on the right wall. Choose a moment and a slice to read the numbers.""")

nbHowMade """
The rule that moves the air is above. `room` runs it for 64 steps, keeps the air at four moments, and rounds it to whole degrees. The heater and the window are put back after every step, because they do not change:
""" & codeOf("scenes.nim", "hold", "room") & """

The coldest and the warmest number of the whole array give the scale of the blues, so that the same shade is the same temperature in every drawing:
""" & codeOf("slicer.nim", "roomScene") & """

**References**

- The idea: George Hadley's cell, in [Hadley cell](https://en.wikipedia.org/wiki/Hadley_cell).
- Air that is carried and mixes: [Convection–diffusion equation](https://en.wikipedia.org/wiki/Convection%E2%80%93diffusion_equation). Ours is a toy, and was not compared with a real room.
"""

nbText: """
Four things to try:

1. **The cell.** Choose *after 16 steps* and *by the window*: `room[2, 0, :, :]`, a table
   with its numbers. Follow them round: warm up the left wall, cooling along the ceiling,
   coldest at the window, and cool along the floor back to the heater.
2. **The room warming.** Keep the slice and step through the moments with **+**.
3. **The floor, through time.** Put the moments back to all and choose the height *floor*.
   What is left is moments by places: at the start a cold floor with one hot corner, and
   then the cold of the window arriving along it.
4. **Away from the window.** All moments again, and step through the slices: on the far
   side there is no window, and no cold corner.

For a page without JavaScript, the first and the third:
"""

nbSvg drawNd(air.picture(@[2, 0, all, all])), "`room[2, 0, :, :]`, shape (5, 8): after 16 steps, by the window. The warm air has reached the window along the ceiling."
nbSvg drawNd(air.picture(@[all, 0, 4, all])), "`room[:, 0, 4, :]`, shape (4, 8): the air at the floor, by the window. Moments go down."

nbText: &"""
An axis can also be folded away instead of stepped along. The mean of the three slices is
the room as someone standing at the end of it would feel it: one table for each moment. It
is the same operation that made the grey picture out of the colour one, along another axis:

{code("nd.nim", "proc sumAxis")}
"""

nbCode:
  let acrossSlices = air.a.meanAxis(1)      # room.sum(axis=1) // 3
  echo "the room: shape ", air.a.shape
  echo "its mean: shape ", acrossSlices.shape
  echo "after 64 steps, at the ceiling, place 4: ", acrossSlices.at(@[3, 0, 4])

nbSvg drawNd(Picture(a: air.a.meanAxis(1).pick(0, 3), axes: air.axes[2 .. 3], look: lkShade, lo: air.lo, hi: air.hi, legend: air.legend, sel: -1)),
  "`(room.sum(axis=1) // 3)[3]`: the mean of the three slices after 64 steps. Warm above, cool below, coldest under the window."

nbText: """
Real weather data is this array, larger: the places are latitudes and longitudes, the
heights go up through the atmosphere, the moments are hours. Then it goes on in the same
way: more quantities than temperature, several forecasts that started a little differently.
With so many axes, remembering which number means which axis becomes the hard part.
[xarray](https://docs.xarray.dev/en/stable/getting-started-guide/why-xarray.html),
the library that people who study the climate use on top of NumPy, exists for that: it
gives the axes names, so that one writes `x.sum('time')`, and "you don't need to keep track
of the order of an array's dimensions". The figures of this post do the same: every axis
has a name and so does every step.

## How an array with many axes is drawn

A page has two directions, and so has a screen. Every figure above had to put three, four
or five axes somewhere. All of them were drawn by one rule:

- the **last two** axes are a grid: one goes down, the other across;
- the axis **before** them repeats the grid, side by side;
- the axis before that repeats the **line of grids**, one under the other;
- and under the drawing, in words, which axis went where.

It is the rule NumPy follows when it prints an array, and the "set of tables" of its guide.
The heart of it is where a tile goes:
"""

block:
  # the rule moved to the library with the step A standard way to draw an array
  let lines = readFile(docsDir.parentDir / "src" / "nimarray" / "draw.nim").splitLines
  var first = 0
  while not lines[first].contains("for jr in 0 ..< p.rs.len:"): inc first
  var last = first
  while not lines[last].contains("let y = gy + ys[jr]"): inc last
  nbText: "```nim\n" & lines[first .. last].join("\n").dedent & "\n```\n"

nbText: """
Four axes is where the rule runs out of page. The figures got further by spending an axis
on something that is not a place:

| the axis | where it went |
|---|---|
| colours | the **colour** of a tile: three numbers, one tile |
| frames | **time**: *play the frames* shows them one after the other |
| samples | **time** again, and a **loudspeaker** |
| channels | the two **ears** |

That is what a screen and a pair of headphones are: machines that take an array with
several axes and spend each axis on something the body can tell apart. A drawing of an
array with many axes is always a choice of which axes get the two directions of the page,
and the buttons above are a way to change that choice.

## In memory it is still one row

None of this changed what [Pictures of an array](../pictures-of-an-array/) drew. The clip
is one row of numbers, with a shape and one stride for each axis. Finding an item is the
same sum, with four terms instead of two:
"""

nbCode:
  let clipArray = film.a
  echo "clip[3, 5, 6, 0] is at 3·360 + 5·36 + 6·3 + 0·1"
  echo "  = ", clipArray.position(@[3, 5, 6, 0]), ", and holds ", clipArray.at(@[3, 5, 6, 0])

nbText: &"""
So an array with five axes costs the library nothing more than one with two: a longer
shape, a longer list of strides. The toy of that post already took any number of axes.
This post added to it {readFile(here / "nd.nim").strip.splitLines.len} lines, in `nd.nim`: a
step along an axis, moving an axis, a sum and a mean along an axis, and stacking.

## Is the toy right?

It is checked as the toy it builds on was: against NumPy. A script (`numpy_cases.py`, run
with uv) starts from an array with four axes, 36 numbers of which some are negative, applies
every chain of two of these operations, and writes what NumPy says. The page runs the toy
on the same chains when it is built:
"""

nbCode:
  let verdict = compareWithNumpy(readFile(here / "numpy_cases.txt"))
  echo verdict.agree, " of ", verdict.chains, " chains agree with NumPy"
  echo verdict.views, " of them are views of the start"
  doAssert verdict.agree == verdict.chains

nbText: &"""
The toy and the scenes also run on the three targets nimarray is written for
(`check.nim`, run by `targets.sh`):

| target | what it printed |
|---|---|
{targetRows}

What was not checked: the sound was heard through the browser's own audio on a desktop,
not on a phone, and the drawings were looked at in one browser.

## What this taught nimarray

1. **The drawing rule is ready for the library.** The step *A standard way to draw an
   array* on the [roadmap](../../roadmap/) was going to lift the drawings of *Pictures of an
   array*, which stop at three axes. It now says to take the rule of this post too: last
   two axes a grid, repeats before them, the sentence under the drawing, and a way to say
   that an axis is the colour of a tile.
2. **Three operations carried the whole post**: one step along an axis, which drops it;
   moving an axis; folding an axis with a sum or a mean. In the standard they are indexing
   with a whole number, `moveaxis` and `permute_dims`, and `sum` and `mean` with `axis`.
   The step `cpu-backend` now names them as the first things a user with more than two
   axes will ask for.
3. **A picture's numbers are bytes, and bytes wrap.** A real picture keeps each number in
   one byte, 0 to 255. Asked for the ladybird's red, NumPy answers
   `pixel[0] + pixel[1] + pixel[2]` with {answer("uint8_wrap.txt", "pixel[0] + pixel[1] + pixel[2]")}, not 290, because 290
   does not fit a byte, while `pixel.sum()` answers {answer("uint8_wrap.txt", "pixel.sum()")}, because `sum` moves to a
   wider type first (`uint8_wrap.py` asked). The grey picture of this post would be wrong
   with the first. nimarray follows NumPy here (decision 0012), so the page that explains
   dtypes should use this pixel as its example. Filed in the step `explainer`.
4. **Names for the axes are what people ask for next.** With four axes, `pick(1, 5)` is
   hard to read and easy to get wrong, and this post got them right only because every
   figure prints the names. The standard has no names. It becomes a side quest, below.
5. **Two more differences between Nim 2 and Nimony**, both found by `check.nim`: Nimony
   has no `insert` for a seq, and it refuses a `for` over a seq that is reached through a
   `ref`. The page [Nim 2 and Nimony](../../two-compilers/) has the two rows.
6. **A quest can stand on an earlier quest's toy.** This one imports `toy.nim` from
   *Pictures of an array* and adds to it in its own folder. The page
   [Side quests](../../side-quests/) says so now.

Three side quests this one proposes, added to the list as planned:

- **Axes with names**: how xarray and others name their axes, what it cost them, and what
  a thin layer of names over nimarray would look like.
- **A sound as a picture**: the tune of this post as a spectrogram, time by pitch, which
  needs the first piece of SciPy this project would port, a Fourier transform.
- **A real photograph**: once the CPU backend is there, read a photograph into a nimarray
  array of bytes, and blur it, turn it grey and find its edges with what the library has.

## Sources

- NumPy, [the absolute basics for beginners](https://numpy.org/doc/stable/user/absolute_beginners.html):
  the set of tables, and the warning about *dimension* and *axis*.
- scikit-image, [A crash course on NumPy for images](https://scikit-image.org/docs/stable/user_guide/numpy_images.html):
  the names and the order of the axes of pictures, scans and films. The table above is theirs,
  in other words.
- SciPy, [`scipy.io.wavfile.read`](https://docs.scipy.org/doc/scipy/reference/generated/scipy.io.wavfile.read.html):
  the shape of a sound.
- PyTorch, [`torch.nn.Conv2d`](https://docs.pytorch.org/docs/stable/generated/torch.nn.Conv2d.html):
  the shape `(N, C, H, W)`, read in [its source](https://github.com/pytorch/pytorch/blob/main/torch/nn/modules/conv.py).
- xarray, [Overview: Why xarray?](https://docs.xarray.dev/en/stable/getting-started-guide/why-xarray.html).
- Wikipedia, [Hadley cell](https://en.wikipedia.org/wiki/Hadley_cell), for George Hadley's
  idea of 1735 and where the real cell ends. His paper was not read.
- The ladybird, the leaf, the tune and the room were made for this post, by the code in
  [`docs/devlog/data/why_many_dimensions/`](https://github.com/pietroppeter/nimarray/tree/main/docs/devlog/data/why_many_dimensions).
  The room with a heater and a window, as a way into the weather, was Pietro's idea. Its
  numbers come from a toy rule and were not compared with a real room.
"""

nbAppScript "data/why_many_dimensions/app.nim"

nbSave
