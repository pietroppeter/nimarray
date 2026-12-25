## devlog: 25 Dec 2026 C side.7 | A Mandelbrot set, broadcast | The most famous picture in mathematics from a row, a column and two lines of nimarray, without a loop over points. An explorer to tap, what it costs beside plain loops and NumPy, and what the library lacked.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray, nimarray/draw
import data/a_mandelbrot_set_broadcast/[mandelbrot, picture, check]
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/chart.nim", "The bar chart, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "a_mandelbrot_set_broadcast"
let measured = parseJson(readFile(here / "measured.json"))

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
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

proc way(target: string): JsonNode =
  for t in measured["ways"]:
    if t["target"].getStr.startsWith(target): return t
  doAssert false, "no target " & target

proc at(target: string; rows: int; what: string): float =
  ## Nanoseconds a point for one picture with that many rows.
  for p in way(target)["pictures"]:
    if p["rows"].getInt == rows: return p[what].getFloat
  doAssert false, "no " & what & " for " & target & " at " & $rows

proc more(limit: int; what: string): float =
  for m in way("C")["more_turns"]:
    if m["limit"].getInt == limit: return m[what].getFloat
  doAssert false

proc ns(x: float): string =
  ## Nanoseconds for a reader: one decimal under ten, none above, a comma in the thousands.
  if x >= 9.95: insertSep($int(round(x)), ',') else: formatFloat(x, ffDecimal, 1)
proc times(slow, fast: float): string =
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)

const
  browser = "JavaScript"
  middle = 300        # rows of the picture the text speaks of: 300 by 400 points
  operations = 12     # in one turn: 6 products, 4 sums and differences, a comparison, a count
let
  libraryC = at("C", middle, "nimarray")
  loopsC = at("C", middle, "loops")
  loopsAllC = at("C", middle, "loops_all")
  libraryJs = at(browser, middle, "nimarray")
  loopsJs = at(browser, middle, "loops")
  numpyReals = at("NumPy", middle, "two_reals")
  numpyComplex = at("NumPy", middle, "one_complex")
  numpyLiving = at("NumPy", middle, "living")
  numpyName = way("NumPy")["target"].getStr
  needed = at("C", middle, "turns_needed")
  op = way("C")["operations"]
  opJs = way(browser)["operations"]
  targets = readFile(here / "targets.txt").strip.splitLines
  tapeRuns = readFile(here / "tape.txt").strip.splitLines
  lastTape = tapeRuns[^1].splitWhitespace
  areas = measured["area"]["areas"]

proc perOperation(rows: int): string =
  formatFloat(at("C", rows, "nimarray") / float(50 * operations), ffDecimal, 1)
proc opNs(node: JsonNode; what: string): string = formatFloat(node[what].getFloat, ffDecimal, 1)

let targetsTable = block:
  var rows: seq[string]
  for line in targets:
    doAssert "mandelbrot: ok" in line, line
    let f = line.split(" | ")
    rows.add "| " & f[0] & " | " & f[1] & " |"
  rows.join("\n")
let areaTable = block:
  var rows: seq[string]
  for a in areas: rows.add "| " & $a["limit"].getInt & " | " & formatFloat(a["area"].getFloat, ffDecimal, 3) & " |"
  rows.join("\n")

nbText: """
The roadmap asks for the Mandelbrot set "computed without a loop over pixels, as NumPy
tutorials do it, and what it costs". It is a good test for a young library, because it is
made of broadcasting, and because it wants two things nimarray does not have yet: complex
numbers, and a mask between the brackets.
"""

nbNote(&"""
- **The set is two lines of array code**, repeated. A row of numbers and a column of numbers
  become a picture by broadcasting. The same file runs on Nim, with `nim js` and on Nimony.
- **It needs no mask.** A point that leaves runs off to infinity, and the comparison is
  false for it from then on, also when it has become "not a number".
- **It costs {times(libraryC, loopsC)} times plain loops on C**, {ns(libraryC)} ns a point
  against {ns(loopsC)}. A factor of {times(loopsAllC, loopsC)} is work that a loop skips, because it stops
  when a point has left; the other {times(libraryC, loopsAllC)} is the price of doing it array by array.
  **In a browser it is {times(libraryJs, loopsJs)} times.**
- **NumPy, doing the same operations, takes {ns(numpyReals)} ns**, and {ns(numpyComplex)} with complex
  numbers: a complex dtype makes it {times(numpyReals, numpyComplex)} times faster there, besides being easier to read.
""", nkDone, "What was found")

nbText: """
## Tap it

Each frame of this picture is one turn of the computation, done by nimarray in your browser
on an array of 105 by 140 points. Purple points have not left yet. The others are grey,
darker the longer they stayed.
"""

block:
  let whole = turns(window(105, 140), 60)
  nbInteractive("mandelbrot", picture(whole, 60, "The Mandelbrot set after 60 turns"), """
**The Mandelbrot set, a turn at a time.** Tap the picture to look closer at that place, three
times larger. *60 more turns* continues where it stopped; *again* starts over, to watch
it appear.
""")

  nbHowMade """
**1. The piece of the plane.** A tap gives a centre and a width. `across` makes the row of its columns, `down` the column of its rows; both are shown further down, in *A row and a column*.

**2. A turn, 25 times a second.** The browser keeps five arrays and calls `turn`, the same procedure the post explains, until the limit is reached. After each turn the picture is drawn again:
""" & codeOf("app.nim", "look", "main") & """

**3. From counts to shades.** A point that is still here takes the page's main colour. The others get one of eleven greys, by how many turns they stayed after the first point of the picture left. Equal neighbours in a row become one rectangle, and each shade is one
path, which is what keeps 14,700 points quick to draw:
""" & codeOf("picture.nim", "shade", "squares", "picture") & """

The six small pictures further down are made by the same `squares`, from `turns` with six limits.

**References**

- Computing every point at once, turn by turn: Nicolas Rougier's [*From Python to NumPy*](https://www.labri.fr/perso/nrougier/from-python-to-numpy/), section *Temporal vectorization*. He uses a mask, and we do not.
- Colouring a point by how long it stayed is the *escape time* algorithm: [*Plotting algorithms for the Mandelbrot set*](https://en.wikipedia.org/wiki/Plotting_algorithms_for_the_Mandelbrot_set).
- The squares: [paths in SVG](https://www.w3.org/TR/SVG2/paths.html).
"""

nbText: """
## One rule

Take a number `c`. Start from `z = 0`, and repeat: multiply `z` by itself and add `c`. Does
`z` stay near zero, or does it run away? Here are four numbers at once, in an array:
"""

nbCode:
  let c = asarray(@[1.0, 0.25, -1.0, -2.0])
  var z = zerosLike(c)
  for k in 1 .. 5:
    z = z * z + c
    echo "turn ", k, ": ", z

nbText: """
With `c = 1`, `z` runs away. With 0.25 it creeps up and never passes one half. With -1 it
goes back and forth between -1 and 0 for ever, and with -2 it jumps to 2 and sits there.
The numbers that stay are the **Mandelbrot set**: 0.25, -1 and -2 are in it, 1 is not.

On a line this is not much to look at. The picture comes from letting `c` be a *complex*
number, which is a point on a plane: one number says how far across, `cr`, and one how far
up, `ci`. Adding two points adds the two parts. Multiplying a point by itself is

- across: `zr * zr - zi * zi`
- up: `2 * zr * zi`

and that is all we need to know. One fact makes it computable: once `z` is farther than 2
from the origin, it never comes back. So for each point we count the turns it stays within
2, up to a limit. A point that stays for all of them is taken to be in the set.

## A row and a column

nimarray has no complex dtype, so `z` is two arrays, `zr` and `zi`, and `c` is two arrays
too. But not two pictures. The part across is the same in every row, so it is **one row**.
The part up is the same in every column, so it is **one column**:
"""

nbText: code("mandelbrot.nim", "proc across*", "proc down*")

nbText: """
Distance from the origin, squared, is `cr * cr + ci * ci`. Broadcasting repeats the row
downwards and the column across, without copying either, and the sum is a picture:
"""

nbFigure "**A row and a column make a plane.** Left: the row, squared; the tiles in dashes are its one row read again. Middle: the column, squared, read again to the right. Right: their sum, the distance from the middle, squared. Points at 4 or less are within 2 of the origin.":
  let w = window(5, 5, x = 0.0, width = 4.0)
  let (cr, ci) = (across(w), down(w))
  drawBeside(@[strided(broadcastTo(cr * cr, @[5, 5])), strided(broadcastTo(ci * ci, @[5, 5])),
               strided(cr * cr + ci * ci)], @["+", "="], drawOptions(header = false))

nbText: &"""
## One turn for everybody

{code("mandelbrot.nim", "proc turn*", "proc turns*(cr")}

The first line of `turn` is the rule, the second counts: a comparison gives an array of
bools, and adding it to an array of integers adds one where it is true. The loop left is
over the turns, not over the points.

`turns` does not say how large the picture is. It starts from three arrays with no axes, a
single 0 each, and broadcasting finds the shape in two turns:
"""

nbCode:
  let view = window(rows = 90, columns = 120)
  var zr = asarray(0.0)
  var zi = asarray(0.0)
  var stayed = asarray(0)
  for k in 0 .. 2:
    if k > 0: turn(zr, zi, stayed, across(view), down(view))
    echo "after ", k, " turns: zr ", zr.shape, "  zi ", zi.shape, "  stayed ", stayed.shape

nbText: """
After one turn `z` is `c`, a row and a column, and only the count is a picture. From the
second turn on, everything is.

And this is the picture after 1, 2, 4, 8, 16 and 50 turns:
"""

block:
  let w = window(84, 112)
  let limits = [1, 2, 4, 8, 16, 50]
  var all: seq[Array]
  for limit in limits: all.add turns(w, limit)
  nbSvg(pictures(all, limits, "The Mandelbrot set after 1, 2, 4, 8, 16 and 50 turns"),
    "**The set appears by losing points.** Purple: the points still within 2 after that many turns. After one turn they are a disc wider than the picture, because `z` is `c` itself; each turn cuts a finer edge. Grey: the points that left, darker the longer they stayed.")

nbText: """
The first published picture of the set was made of characters. It is the last page of a paper on
groups by Robert Brooks and Peter Matelski, from a conference of 1978: 31 rows of asterisks, with the
caption "The set of C's such that f(z) = z² + C has a stable periodic orbit". Those are the points whose
turns settle into a cycle, and at the size of a character they make nearly the same shape as the points that
stay. Benoit Mandelbrot's finer pictures, at IBM, are of 1980.

Ours has a star where a point stayed 50 turns. A character is twice
as tall as it is wide, so the brackets take every second row, `0 .. ^1|2`:
"""

nbCode:
  let stars = turns(window(37, 44, x = -0.75, width = 2.7), 50)[0 .. ^1|2, _] == 50
  let flags = toBools(stars)
  for r in 0 ..< stars.shape[0]:
    var line = ""
    for k in 0 ..< stars.shape[1]:
      line.add(if flags[r * stars.shape[1] + k]: '*' else: ' ')
    echo line.strip(leading = false)

nbText: """
## Why it needs no mask

NumPy's own quickstart draws this set as its example of a boolean mask. Its loop finds the
points that have left, writes the turn into `divtime[div_now]`, and then writes 2 over their
`z`, with the comment `# avoid diverging too much`.

`turn` does nothing of the kind, and lets them diverge. Here is one point, `c = 1 + i`, for
twelve turns:
"""

nbCode:
  var (pr, pi, count) = (asarray(0.0), asarray(0.0), asarray(0))
  for k in 1 .. 12:
    turn(pr, pi, count, asarray(1.0), asarray(1.0))
    if k in [1, 2, 3, 9, 10, 11, 12]:
      echo k, ": within 2: ", pr * pr + pi * pi <= 4.0, "  stayed ", count, "  zr = ", pr

nbText: """
The number grows past what a float64 can hold and becomes infinite; then infinity minus
infinity is `nan`, "not a number", and it is `nan` for ever. A comparison with `nan` is
false, always. So a point that has left is never counted again, whatever its `z` has
become. The rule of floating point that surprises everybody once does the work of the mask.

What it does not do is save work: the array goes on multiplying `nan` by `nan` until the
last turn. We come back to that.
"""

nbText: &"""
## Is it right?

`check.nim` compares every count with plain loops, on four windows of 61 by 80 points: the
whole set, two close views, and a place where every point leaves. It runs again when this
page is built:
"""

nbCode:
  echo checkMandelbrot()

nbText: &"""
The same program on the three targets:

| target | what it printed |
|---|---|
{targetsTable}

One more test, from outside. How large is the set? With arrays that is a count of the
points that stayed, times the area of one point. On a window of
{measured["area"]["rows"].getInt} by {measured["area"]["columns"].getInt} points:

| turns | area |
|---:|---:|
{areaTable}

Each limit gives a little too much, because some points leave later. Nobody has an exact
formula for the area; the estimates that count points with far more care than this say
[1.506592](https://oeis.org/A098403), to six decimals.

## What it costs

The whole set, 50 turns, 300 by 400 points. Nanoseconds a point, for the whole picture:
"""

nbSvg(barChart(@[
  Bar(name: "loops that stop when a point leaves", value: loopsC, colour: 1),
  Bar(name: "loops that do all 50 turns", value: loopsAllC, colour: 1),
  Bar(name: "NumPy, one complex array", value: numpyComplex, colour: 0),
  Bar(name: "NumPy, two real arrays", value: numpyReals, colour: 0),
  Bar(name: "nimarray, two real arrays", value: libraryC, colour: 2)],
  "nanoseconds a point, 50 turns, on C",
  "Bar chart: the Mandelbrot set by loops, by NumPy and by nimarray, in nanoseconds a point"),
  &"**The same picture, five ways.** The two in the middle are {numpyName}. nimarray and *NumPy, two real arrays* do the same {operations} operations a turn.")

nbText: &"""
The distance from the first bar to the last has two parts.

**Work that did not need doing: {times(loopsAllC, loopsC)} times.** Most points leave early. A point needs
{int(round(needed))} turns on average, and the arrays do 50 for each. A loop can say `return`; an
array operation has no way to skip an item.

**One operation at a time: {times(libraryC, loopsAllC)} times.** A turn is {operations} operations,
each a walk over all the points that makes a new array. (Ten would do: the two squares are
computed again in the second line, so that each line can be read alone.) The post
[What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) found this price on two
operations. Here the size of the picture shows where it comes from:

| points | loops that stop | nimarray | for each operation |
|---:|---:|---:|---:|
| 9 × 12 | {ns(at("C", 9, "loops"))} | {ns(at("C", 9, "nimarray"))} | {perOperation(9)} |
| 90 × 120 | {ns(at("C", 90, "loops"))} | {ns(at("C", 90, "nimarray"))} | {perOperation(90)} |
| 300 × 400 | {ns(at("C", 300, "loops"))} | {ns(at("C", 300, "nimarray"))} | {perOperation(300)} |
| 384 × 512 | {ns(at("C", 384, "loops"))} | {ns(at("C", 384, "nimarray"))} | {perOperation(384)} |
| 750 × 1000 | {ns(at("C", 750, "loops"))} | {ns(at("C", 750, "nimarray"))} | {perOperation(750)} |

The loops cost about the same at every size. An operation of nimarray costs {perOperation(90)} ns an item on
ten thousand points and {perOperation(750)} on 750 thousand, though the arithmetic is the same.
Ten thousand float64 are 86 KB, and a few such arrays fit in the processor's own memory;
750 thousand are 6 MB each. That is a reading of the numbers and not a profile, and it
agrees with the other post, where doing the work 1024 items at a time won the time back.

Alone, on 300 by 400 numbers, a product takes {opNs(op, "multiply")} ns an item, and adding a row or
a column by broadcasting takes the same as adding a whole array ({opNs(op, "add_row")} and
{opNs(op, "add_column")} against {opNs(op, "add")}): **broadcasting is free**. The slowest is the
count, bools added to integers, at {opNs(op, "count")}: the bools are first turned into an array of int64.

**In a browser** the loops are as fast as on C, and nimarray takes {times(libraryJs, loopsJs)} times as
long: {ns(libraryJs)} ns a point against {ns(loopsJs)}. One product takes {opNs(opJs, "multiply")} ns an item and the count {opNs(opJs, "count")}. The explorer above has few points for this reason.

## Letting the points go

The first of the two parts can be won back without a loop over points. Dan Goodman's idea,
told in Nicolas Rougier's book, is to keep in the arrays only the points that have not left.
In NumPy it is a mask between the brackets: `z = z[near]`. nimarray has no such thing yet,
but it has `nonzero`, which says where an array is true, and `take`, which picks items by
their places:
"""

nbFold "`turnsOfTheLiving`, whole":
  nbText: code("mandelbrot.nim", "proc turnsOfTheLiving*")

nbText: &"""
Writing the counts back into the picture was the puzzle. NumPy says
`count[place[gone]] = turn`, a write at a list of places, and that is missing too. The way
around: keep the places of the points in the order in which they left, and at the end
**`argsort` of those places** says, for each point of the picture, where its count is. One
`take` puts everything back. It is correct, and nobody should have to think of it.

It wins only when there is much to skip. On 90 by 120 points, on C:

| turns | all the points | only the living | loops that stop |
|---:|---:|---:|---:|
| 50 | {ns(more(50, "nimarray"))} | {ns(more(50, "living"))} | {ns(more(50, "loops"))} |
| 200 | {ns(more(200, "nimarray"))} | {ns(more(200, "living"))} | {ns(more(200, "loops"))} |
| 800 | {ns(more(800, "nimarray"))} | {ns(more(800, "living"))} | {ns(more(800, "loops"))} |

With 50 turns the bookkeeping costs more than it saves. NumPy gains from the same idea at
once: {ns(numpyLiving)} ns against {ns(numpyComplex)}, on 300 by 400 points, where nimarray goes from
{ns(libraryC)} to {ns(at("C", middle, "living"))}. One reason is in the measurements: `nonzero` takes {opNs(op, "nonzero")} ns an
item, as much as eight products, because it reads the whole array out of its backend,
and each turn calls it twice.

## What was missing

**Complex numbers.** The rule is `z * z + c`, and we wrote
`zr * zr - zi * zi + cr, 2.0 * zr * zi + ci`. It is {operations} operations a turn where complex
arrays need five, and it is the line where a mistake would hide.

**A mask between the brackets.** The plain version is shorter without one. The version that
lets points go needs it twice, to read and to write.

**A write at a list of places.** The `argsort` above stands for it.

**A tape that survives a loop.** On the tape backend, which records and runs later,
{lastTape[0]} turns of a picture of 5 by 7 points take {ns(lastTape[2].parseFloat / 1000.0)} seconds when they are read once at
the end. It is the growth that [Game of Life](../game-of-life-on-an-array/) found: `z` is used
several times in a turn, and each use copies everything recorded so far.

What held: broadcasting, from no axes to two, never needed a word of explanation to the
library; a bool added to an integer counted; and infinities and `nan` behaved, on the three
targets, as NumPy's do.

## What was checked, and what was not

- Checked: every count against the loops on the three targets, and NumPy's four versions
  against each other. Timings once, on {measured["machine"].getStr}, by `measure.sh`.
- The pictures of different sizes have the same proportions on purpose. A first run had one
  of 256 by 512 points, which looked slow: a wider window shows more of the set, so its
  points need more turns. It was the picture, not the power of two.
- Not checked: that memory is the reason an operation costs more on large pictures; how
  much of the time in a browser is new arrays. nimarray was not timed on Nimony.

## What this taught nimarray

Nothing changes in `src/`: a side quest uses the library as it is. What it found is filed in
the [roadmap](../../roadmap/).

1. **Complex numbers** has a program waiting for it, and a number to beat: the same picture
   with `z * z + c` should take about half the time of the two real arrays, as it does in NumPy.
2. **An array between the brackets** should bring the write at a list of places with the
   mask: `turnsOfTheLiving` is the formula to type both ways, and its `argsort` is the detour
   to remove.
3. **Faster loops** gets `nonzero`, at {opNs(op, "nonzero")} ns an item, and the bools counted into integers,
   at {opNs(op, "count")}.
4. **No temporaries** gets its best example yet: {operations} operations in a chain, {perOperation(90)} ns each when
   the arrays are small and {perOperation(750)} when they are large.
5. **For the side quests**: when the work depends on the numbers, a timing at several sizes
   must keep the same picture. The [guidelines](../../side-quests/) say so now.

Three side quests are proposed:

- **The paths of the points that leave.** Mark every place `z` passes through on its way
  out, and the marks make another picture, known as the Buddhabrot. It counts many visits to one
  place, which a write at a list of places does not do.
- **Newton's fractal.** Which root of an equation does each point of the plane fall into? A few
  lines once there are complex numbers, and a first use of them.
- **How deep can a picture go?** Zoom until two neighbouring points are the same float64, and
  see the picture break; then the same with float32, which breaks far sooner.

## Sources

- OEIS, [A098403](https://oeis.org/A098403), for the area of the set.
- NumPy, [*NumPy quickstart*](https://numpy.org/doc/stable/user/quickstart.html), the section on
  indexing with boolean arrays: the function `mandelbrot`, quoted.
- Nicolas P. Rougier, [*From Python to NumPy*](https://www.labri.fr/perso/nrougier/from-python-to-numpy/)
  (2017), the section *Temporal vectorization*: the mask, and Dan Goodman's version that keeps
  only the points that have not left.
- Robert Brooks and J. Peter Matelski, [*The Dynamics of 2-Generator Subgroups of PSL(2, C)*](https://abel.math.harvard.edu/archive/118r_spring_05/docs/brooksmatelski.pdf),
  in *Riemann Surfaces and Related Topics: Proceedings of the 1978 Stony Brook Conference*, Princeton
  University Press, 1981, pages 65 to 71: the picture of asterisks is figure 2.
- Robert Munafo, [*Brooks and Matelski*](https://mrob.com/pub/muency/brooksandmatelski.html), in his
  encyclopedia of the Mandelbrot set, for that picture being the first published.
- Wikipedia, [*Mandelbrot set*](https://en.wikipedia.org/wiki/Mandelbrot_set), for Benoit Mandelbrot's
  work at IBM in 1980.
- The Array API standard, [*Indexing*](https://data-apis.org/array-api/latest/API_specification/indexing.html),
  for what a boolean array between the brackets must do.
- {numpyName} was asked directly for its counts and timings (`numpy_mandelbrot.py`).
- This repository: [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) for the clock,
  the chart and the price of a temporary; [Game of Life on an array](../game-of-life-on-an-array/) for
  the tape.
"""

nbAppScript "data/a_mandelbrot_set_broadcast/app.nim"

nbSave
