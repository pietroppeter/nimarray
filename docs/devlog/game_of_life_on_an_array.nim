## devlog: 24 Dec 2026 U side.6 | Game of Life on an array | Conway's Game of Life in a few lines of nimarray: eight views of one board, added. Drawn by the library, played in this page, checked against two plain loops, timed, and a list of what the game asked for and did not find.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray, nimarray/draw
import data/game_of_life_on_an_array/[life, check]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/timing.nim", "The clock of bench.nim, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "game_of_life_on_an_array"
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
  ## A Nim fence with those declarations of `file`.
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

proc at(target: string; side: int; what: string): float =
  ## Nanoseconds a cell for one generation: `what` on a board of `side` by `side`, on `target`.
  for t in measured["generation"]:
    if t["target"].getStr.startsWith(target):
      for row in t["sides"]:
        if row["side"].getInt == side: return row[what].getFloat
  doAssert false, "no " & what & " for " & target & " at " & $side

proc ns(x: float): string =
  ## Nanoseconds for a reader: one decimal under ten, none above.
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc times(slow, fast: float): string =
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)

const browser = "JavaScript"
let
  libraryC = at("C", 1000, "nimarray")
  loopsC = at("C", 1000, "loops")
  libraryJs = at(browser, 1000, "nimarray")
  loopsJs = at(browser, 1000, "loops")
  numpyC = at("NumPy", 1000, "numpy")
  numpyName = block:
    var name = ""
    for t in measured["generation"]:
      if t["target"].getStr.startsWith("NumPy"): name = t["target"].getStr
    name
  pentomino = measured["pentomino"]
  targets = readFile(here / "targets.txt").strip.splitLines
  tapeRuns = block:
    var runs: seq[tuple[k: int, ms: float]]
    for line in readFile(here / "tape.txt").strip.splitLines:
      let f = line.splitWhitespace
      runs.add (parseInt(f[0]), parseFloat(f[2]))
    runs
  linesOfTheGame = part("life.nim", "proc neighbours").splitLines.len + part("life.nim", "proc step*").splitLines.len

let targetsTable = block:
  var rows: seq[string]
  for line in targets:
    let f = line.split(" | ")
    rows.add "| " & f[0] & " | " & f[1] & " |"
  rows.join("\n")
let tapeTable = block:
  var rows: seq[string]
  for run in tapeRuns:
    rows.add "| " & $run.k & " | " & (if run.ms >= 9.95: $int(round(run.ms)) else: formatFloat(run.ms, ffDecimal, 1)) & " |"
  rows.join("\n")

doAssert pentomino["alive"].getInt == 116 and pentomino["on_the_edge"].getInt == 0
for line in targets: doAssert "life: ok" in line, line

nbText: &"""
The roadmap calls this side quest playful: Conway's Game of Life in a few lines of nimarray,
drawn on the page, on both compilers. A game is also a good stranger. It uses the library
for something no test thought of, and it says what is awkward.
"""

nbNote(&"""
- **The game is two procedures, {linesOfTheGame} lines with their comments, and no loop over cells.**
  The neighbours of every cell are counted by adding eight views of the same board. The
  same file runs on Nim, with `nim js` and on Nimony, and it is the code of the board that
  plays [further down](#play-it).
- **It is right.** It was compared with two plain loops for 40 generations of a random
  board, with edges and without, on the three targets. And the R-pentomino, five cells,
  has {pentomino["alive"].getInt} cells alive at generation {pentomino["generations"].getInt}, as the books say.
- **On C a generation costs {times(libraryC, loopsC)} times the two loops** ({ns(libraryC)} ns a
  cell against {ns(loopsC)}), and {times(libraryC, numpyC)} times NumPy ({ns(numpyC)}).
  **In a browser it costs {times(libraryJs, loopsJs)} times the loops**: bytes are slow there.
- **The game asked for five things the library does not have**: a number in `where`,
  `roll`, a mask between the brackets, a way to put a border around an array, and a tape
  that remembers it has seen an array before. On the tape backend four generations
  without reading take {formatFloat(tapeRuns[^1].ms / 1000.0, ffDecimal, 1)} seconds on a board of 8 by 8.
""", nkDone, "What was found")

nbText: """
## The game

John Conway, a mathematician at Cambridge, devised the game he called "life", and Martin
Gardner told the world about it in his column *Mathematical Games* of *Scientific American*,
in October 1970. It has no players. There is a board of square cells, and each cell is
alive or dead. Every cell has eight neighbours: the cells that
touch it, corners included. Time goes in generations, and the next generation is made from
the present one by one rule, applied to every cell at once:

- a dead cell with exactly **three** neighbours alive comes to life;
- a cell alive with **two or three** neighbours alive stays alive;
- every other cell is dead in the next generation.

Gardner's column has them as survivals, deaths and births, and adds that "all births and
deaths occur simultaneously". Conway played on a Go board with counters; for the patterns
that live long he had, Gardner writes, "a PDP-7 computer with a screen", with a program
by M. J. T. Guy and S. R. Bourne.

Here are three cells in a row, and the two generations after them. A tile is a
cell; the dark ones are alive.
"""

nbCode:
  proc picture(cells: Array; legend = ""): string =
    ## Cells as tiles without numbers. With three axes, the first one is the generations.
    var options = drawOptions(numbers = false, header = false, legend = legend)
    options.axes = @[Axis(name: "generations", one: "generation"), Axis(name: "rows", one: "row"),
                     Axis(name: "columns", one: "column")]
    if ndim(cells) == 2: options.axes.delete(0)
    options.minTile = 12   # grids go onto more lines before a tile gets smaller than this
    draw(cells, options)

nbFigure "**A blinker.** Three cells in a row become three cells in a column, and then a row again. The middle cell has two neighbours and stays; the two ends have one and die; the cells above and below the middle have three and are born.":
  let row = board(5, 5)
  place(row, blinker, 2, 1)
  let column = step(row)
  picture(stack(@[row, column, step(column)]))

nbText: """
`board`, `place` and `step` are the game of this post, and `stack` is nimarray's: three
boards of 7 by 7 become one array of shape (3, 7, 7), which the library draws as three
grids. The outer ring of each grid is a border of cells that are always dead: more on it
below.

## Play it

Before the code, the game itself. This board is a nimarray `Array` in your browser, and
each generation is one call of the `step` this post explains.
"""

block:
  let gun = board(40, 40)
  place(gun, gliderGun, 2, 2)
  nbInteractive("life", draw(gun[1 .. ^2, 1 .. ^2], drawOptions(numbers = false, style = false, header = false, arrows = false)), """
**A board of 40 by 40 cells, run by nimarray compiled with `nim js`.** Press *play*, or *one
generation* to go slowly. Tap a cell to change it. The buttons of the second row put a
pattern on the board. *edges* chooses what is past the edge of the board: dead cells, or the
opposite edge, as on a world that is round.
""")

  nbHowMade """
**1. The board** is an array of bytes, 42 by 42: the 40 by 40 cells you see and a border. A pattern is written into it from lines of text, and the picture is the library's `draw` of the inside, `board[1 .. ^2, 1 .. ^2]`, without numbers.
""" & codeOf("life.nim", "board", "place") & """

**2. A generation** is `step`, or `stepRound` for the round world; the rest of the post explains both. While it plays, a clock calls one of them every 120 milliseconds and the picture is drawn again:
""" & codeOf("app.nim", "advance", "main") & """

**3. A tap** finds the cell from the number of the tile and turns it: `g.board[r, c] = 1 - toInt(g.board[r, c])`.

**References**

- The rules, and the gun that was asked for: Martin Gardner, [*Mathematical Games*](https://www.ibiblio.org/lifepatterns/october1970.html), October 1970.
- The eight views and the border: Nicolas P. Rougier, [*From Python to NumPy*](https://www.labri.fr/perso/nrougier/from-python-to-numpy/#the-game-of-life).
- The drawing: [A standard way to draw an array](../a-standard-way-to-draw-an-array/).
"""

nbText: &"""
The pattern on the board has a story. Conway guessed that no pattern can grow without
limit, and in Gardner's column he "offered a prize of $50 to the first person who can
prove or disprove the conjecture before the end of the year". The column itself says how
to disprove it: find a "gun", a pattern "that repeatedly shoots out moving objects such as
the glider". A team at MIT led by Bill Gosper found this one in November 1970 and won the
prize. Every thirty generations it makes a *glider*, five cells that walk across the board. With a dead border the gliders crash into the
corner. On a round world they come back from the other side and hit the gun that made
them.

## Counting neighbours without a loop

The rule needs one number for each cell: how many of its eight neighbours are alive. A
program without an array library gets it with two loops, over the rows and over the
columns, and eight additions inside. This is the version this post checks itself against:

{code("plain.nim", "proc step*")}

With an array the question is asked of the whole board at once. The trick is old, and
NumPy's tutorials teach it: Nicolas Rougier's book *From Python to NumPy* has it in its
chapter on vectorization. Look at the board through a window that leaves out the border.
"""

nbFigure "**The inside.** The board is 5 by 7; the marked tiles are what `board[1 .. ^2, 1 .. ^2]` reads: every row and every column but the first and the last. It is a view: the same memory, read from another start.":
  let small = board(3, 5)
  place(small, blinker, 1, 1)
  let inside = small[1 .. ^2, 1 .. ^2]
  draw(small, mark = itemsReadBy(small, inside))

nbText: """
Now move the window one step up and one step to the left. It has the same shape, 3 by 5.
"""

nbFigure "**The same window, moved up and to the left.** `board[0 .. ^3, 0 .. ^3]`: where the inside has a cell, this view has the neighbour above it and to its left.":
  let small = board(3, 5)
  place(small, blinker, 1, 1)
  let upLeft = small[0 .. ^3, 0 .. ^3]
  draw(small, mark = itemsReadBy(small, upLeft))

nbText: &"""
The two views line up item by item: the first item of the moved window is the upper left
neighbour of the first cell of the inside, the second is the upper left neighbour of the
second, and so on. There are eight ways to move the window by one step, one for each
neighbour. Add the eight views, and each item of the sum is a count of neighbours:

{code("life.nim", "proc neighbours")}

The ranges are Nim's, and they include their end: `0 .. ^3` goes from the first step to
the third from the last, `1 .. ^2` from the second to the one before the last, `2 .. ^1`
from the third to the last. No view copies anything; the seven additions make the counts.
"""

nbFigure "**The counts.** For each cell of the inside, how many neighbours are alive. The three cells of the blinker are in the middle row; the cells above and below its middle count three.":
  let small = board(3, 5)
  place(small, blinker, 1, 1)
  draw(neighbours(small))

nbText: &"""
This is why the board has a border. A cell on the edge has no neighbour past the edge, and
a moved window would fall off the array. With a ring of dead cells around the cells that
count, every window fits, and the cells of the edge find dead neighbours there.

## One generation

With the counts, the rule is one line:

{code("life.nim", "proc step*")}

`around == 3` is an array of bools, true where a cell has three neighbours; `alive and
(around == 2)` is true where a cell alive has two. A cell alive with three neighbours is
already in the first. `or` joins the two, and the answer is written into the inside of a
new board of zeros: nimarray writes true as 1 and false as 0.
"""

nbFigure "**Three steps of one generation**, as an array of shape (3, 3, 5): the cells alive, the cells with three neighbours, and the cells alive with two. The next generation is the second or the third.":
  let small = board(3, 5)
  place(small, blinker, 1, 1)
  let around = neighbours(small)
  let alive = small[1 .. ^2, 1 .. ^2] == 1
  var options = drawOptions(numbers = false, header = false)
  options.axes = @[Axis(name: "steps", one: "step", labels: @["alive", "3 around", "alive, 2 around"]),
                   Axis(name: "rows", one: "row"), Axis(name: "columns", one: "column")]
  draw(stack(@[alive, around == 3, alive and (around == 2)]), options)

nbText: """
And here is the pattern that made the game famous, the glider, over four generations:
"""

nbFigure "**A glider.** After four generations it is itself again, one cell down and one cell to the right.":
  var world = board(6, 6)
  place(world, glider, 0, 0)
  var generations = @[world]
  for generation in 1 .. 4:
    world = step(world)
    generations.add world
  picture(stack(generations)[_, 1 .. ^2, 1 .. ^2])

nbText: &"""
The last line draws the inside only: `_` is the whole first axis, the generations.

## A world without edges

A glider that reaches the border stops there. The other classic world has no edges: past
the right edge is the left one, past the bottom the top. NumPy's users write it with
`roll`, which moves a whole array by one step and brings back on one side what falls off
the other. nimarray does not have `roll` yet.

The border gives another way. If the border holds a copy of the opposite edge, every
window finds the right neighbours, and `step` does not change at all:

{code("life.nim", "proc wrap", "proc stepRound")}

Four writes through brackets. The two rows go first; the two columns are written whole, so
they carry the corners with them.
"""

nbFigure "**A round world.** A glider on the last rows of a board of 6 by 6, after `wrap`. The marked tiles are the border: each is a copy of the cell at the opposite edge of the inside. The three cells alive in the top border are the glider's bottom row, seen from the other side.":
  let world = board(6, 6)
  place(world, glider, 3, 2)
  wrap(world)
  var border: seq[int] = @[]
  let inside = itemsReadBy(world, world[1 .. ^2, 1 .. ^2])
  for item in 0 ..< size(world):
    if item notin inside: border.add item
  draw(world, numbers = false, header = false, mark = border)

nbText: &"""
## Is it right?

The game is checked three ways, and the check runs again each time this page is built:
"""

nbCode:
  echo checkLife()

nbText: &"""
`check.nim` steps a random board of 30 by 41 cells with nimarray and with the two loops
above, and compares the whole board after each generation, with edges and on a round
world. Then it asks for what everybody knows of the game: that a blinker is itself after
two generations, a glider after four and one cell further, and that Gosper's gun has 36
cells and, thirty generations later, 36 and the five of a glider. The same program on the
three targets:

| target | what it printed |
|---|---|
{targetsTable}

One more, for the pleasure of it. The R-pentomino is five cells that do not settle for a
long time. In October 1970 Gardner wrote of it: "Its fate is not yet known. Conway has
tracked it for 460 moves." It is known now: it settles at generation 1103 with 116 cells,
six gliders among them, on their way out for ever. `pentomino.nim`
runs it on a board of {pentomino["side"].getInt} by {pentomino["side"].getInt} cells, wide
enough that no glider reaches the border, and counts:
**{pentomino["alive"].getInt} cells at generation {pentomino["generations"].getInt}**, in
{formatFloat(pentomino["seconds"].getFloat, ffDecimal, 1)} seconds on C.

## What the game asked for

Writing the game the way a NumPy user would, five things were not there.

**A number in `where`.** The first try at the rule was `where(next, 1, 0)`: one where the
condition holds, zero elsewhere. The standard lets `where` take a number on either side;
nimarray's takes arrays only. The game did not need it in the end, because a write turns
bools into 0 and 1.

**`roll`**, for the round world. The border did the job, with four writes.

**A mask between the brackets.** Rougier's version ends with
`Z[1:-1,1:-1][birth | survive] = 1`: write a one wherever the mask is true. In nimarray an
array between the brackets is not there yet (the step *An array between the brackets* of
the [roadmap](../../roadmap/) will build it). Writing the mask itself is shorter here, so nothing was lost.

**A border around an array.** `step` makes a board of zeros and writes the inside into it.
That needs a backend whose arrays can be written to, and the tape backend, which records
the operations and runs them later, cannot. NumPy has `pad` for it; the standard has
nothing. The game can be written without a write, by joining a border around the inside
with `concat`:

{code("life.nim", "proc stepJoined")}

It gives the same boards as `step` on both backends, and the check above runs it on the
tape.

**A tape that knows an array it has seen.** With `stepJoined` the tape can play, and it
showed something no test had. This is a glider on a board of 8 by 8, stepped a few times
on the tape and read once at the end:

| generations before reading | milliseconds |
|---:|---:|
{tapeTable}

Each generation costs about {times(tapeRuns[^1].ms, tapeRuns[^2].ms)} times the one before,
and the fifth does not fit in memory. The reason is in how the tape is kept. Every array of
the tape backend carries its own tape, and an operation on two arrays copies both tapes one
after the other. A generation uses the board before it more than ten times: eight views,
the cells themselves, the border. So the tape of a generation holds the tape of the one
before more than ten times over, and when it is run, the same generation is computed again
and again. The tape is a tree where the game is a graph. `a + b * c` never showed it,
because no array is used twice there.

The check reads the tape after every generation and starts a new one from the numbers,
which is what a careful user would do, and should not have to.

## What a generation costs

One generation on a random board, three cells in ten alive, in nanoseconds a cell. The
measurements were taken once by `measure.sh` on {measured["machine"].getStr}, and the page
reads the file.

| side of the board | 10 | 100 | 1000 | 1024 |
|---|---:|---:|---:|---:|
| two loops, on C | {ns(at("C", 10, "loops"))} | {ns(at("C", 100, "loops"))} | {ns(loopsC)} | {ns(at("C", 1024, "loops"))} |
| nimarray, on C | {ns(at("C", 10, "nimarray"))} | {ns(at("C", 100, "nimarray"))} | {ns(libraryC)} | {ns(at("C", 1024, "nimarray"))} |
| {numpyName} | {ns(at("NumPy", 10, "numpy"))} | {ns(at("NumPy", 100, "numpy"))} | {ns(numpyC)} | {ns(at("NumPy", 1024, "numpy"))} |
| two loops, in a browser | {ns(at(browser, 10, "loops"))} | {ns(at(browser, 100, "loops"))} | {ns(loopsJs)} | {ns(at(browser, 1024, "loops"))} |
| nimarray, in a browser | {ns(at(browser, 10, "nimarray"))} | {ns(at(browser, 100, "nimarray"))} | {ns(libraryJs)} | {ns(at(browser, 1024, "nimarray"))} |

Four things to read in it.

**On C, nimarray is {times(libraryC, loopsC)} times the two loops** on a million cells. A
generation is fourteen operations on the whole board (seven additions, three comparisons, an
`and`, an `or`, a board of zeros, a write), and each one walks the memory and makes a new
array. The post [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) measured
that price on two operations; here there are fourteen, and the loops do all of them in one
walk.

**NumPy is faster than the two loops**: {ns(numpyC)} ns a cell. The two loops of `plain.nim` are not the fastest loops there are:
they walk a seq of seqs of whole `int`s, eight bytes a cell, where NumPy adds bytes. Why
nimarray's additions of bytes take five times NumPy's was not looked into here.

**On ten by ten, the array is the cost.** {ns(at("C", 10, "nimarray"))} ns a cell on a hundred cells: about
{int(round(at("C", 10, "nimarray") * 100.0 / 14.0))} ns for each of the fourteen operations, whatever the board holds. NumPy pays more
there ({ns(at("NumPy", 10, "numpy"))} ns a cell).

**In a browser, nimarray is {times(libraryJs, loopsJs)} times the loops**, {ns(libraryJs)} ns a cell,
and {times(libraryJs, libraryC)} times what it takes on C. The board that plays above has 1600
cells, so nobody waits; a board of a million would take half a second a generation. The
same post found one operation on float64 in a browser at about 8 ns an item, so fourteen
would be near 110: the rest is bytes. JavaScript has one kind of number, and the kernels
for narrow integers go through 64 bits to wrap around as a byte does. The step *Faster
loops, and what is left* already has "integer kernels for narrow integers" on its list;
this is a program that feels it.

## What was checked, and what was not

- Checked: every board of the check on the three targets; the timings as described, once,
  on one machine; the count of the R-pentomino on C only.
- Not checked: where exactly the time goes in a browser. That bytes are the reason is a
  reading of two measurements (this one and the one of the other post), not a profile.
- Gardner's column was read in a transcription, not in the magazine. The cells of the
  glider gun were typed from memory of the pattern and not copied from a source: the check
  says they behave as the gun does (36 cells, and a glider more every thirty generations).

## What this taught nimarray

Nothing changes in the library in this pull request: a side quest adds nothing to `src/`,
and a thread is working in the backends. What the game found is filed.

1. **`where` takes a number**, as the standard says. Its row of the
   [coverage map](../../coverage/) now says that it does not yet, and the step *The rest
   of creation, manipulation, sets and searching* of the [roadmap](../../roadmap/) has it.
2. **The tape copies the tape of an operand each time it is used.** An array used twice is
   recorded twice, and a loop that feeds an array back into itself grows the tape by a
   factor at each turn. A tape that is one list, where an array is a position, would not.
   Filed in the step *No temporaries*, which already means to write to the tape, with the
   table above as its measurement. It matters past the
   toy: a backend that records is the shape of a tracer or a GPU backend, and every
   simulation is a loop of this kind.
3. **Bytes in a browser.** A number for an item that is already on the list of the step
   *Faster loops, and what is left*:
   {ns(libraryJs)} ns a cell for fourteen operations on `uint8`.
4. **`roll`** is planned with the rest of the standard, and the game can wait for it: the
   border is a fine answer. When it lands, the round world is a second way to write the
   game, and a test of it.
5. **A border around an array** is not in the standard. `concat` twice does it. Nothing to
   change; if the photograph quest wants a border too (a blur needs one), it is the moment
   to ask whether a `pad` belongs in the library.
6. **The brackets held.** Ranges that include their end, `^1` from the end and `_` for a
   whole axis wrote all of the game, and the only place to stop and count was `0 .. ^3`.
   Writing bools into a board of bytes did what was meant. No decision changes.

Two side quests are proposed, added to the list of the [side quests](../../side-quests/):

- **Life in one line of APL.** The most famous line of APL is a Game of Life, by John
  Scholes. Take it apart symbol by symbol, from its sources, and write each piece with
  nimarray: it rotates the board where this post moves a window, so it needs `roll`, and
  it says what an outer product of functions would be here.
- **Rule 110, a row at a time.** The game in one dimension: a row of cells, and a rule
  that looks at a cell and its two neighbours. Three views of the row make a number from 0
  to 7 for each cell, and `take` reads the next cell from a table of eight. All 256 rules
  from one line, each drawn as an array of generations by cells.

## Sources

- Nicolas P. Rougier, [*From Python to NumPy*](https://www.labri.fr/perso/nrougier/from-python-to-numpy/#the-game-of-life)
  (2017), the section *The Game of Life* of its chapter on code vectorization: the eight
  views and the border are from there, and its last line is quoted. It quotes the rules
  from Wikipedia's entry on the game.
- The Array API standard, [`where`](https://data-apis.org/array-api/latest/API_specification/generated/array_api.where.html)
  and [`roll`](https://data-apis.org/array-api/latest/API_specification/generated/array_api.roll.html);
  NumPy, [`pad`](https://numpy.org/doc/stable/reference/generated/numpy.pad.html).
  {numpyName} was asked directly for its timings (`numpy_life.py`).
- Martin Gardner, [*Mathematical Games: The fantastic combinations of John Conway's new
  solitaire game "life"*](https://www.ibiblio.org/lifepatterns/october1970.html),
  Scientific American 223 (October 1970), pages 120 to 123, read in the transcription kept
  at ibiblio.org and quoted: the rules, the prize, the gun that was asked for, the
  R-pentomino tracked for 460 moves, the PDP-7. The magazine's own
  [page for the column](https://www.scientificamerican.com/article/mathematical-games-1970-10/).
- Wikipedia, [*Conway's Game of Life*](https://en.wikipedia.org/wiki/Conway%27s_Game_of_Life),
  for who won the prize and when, and for the numbers 1103 and 116 of the R-pentomino,
  which it takes from Stephen Silver's *Life Lexicon*. The second number was then computed
  here.
- This repository: [Operators and brackets](../operators-and-brackets/) for the ranges and
  the writes; [A standard way to draw an array](../a-standard-way-to-draw-an-array/) for
  the drawings; [What does `a + b * c` cost?](../what-does-a-plus-b-times-c-cost/) for the
  clock and the price of a temporary; [One array, two backends](../one-array-two-backends/)
  for the tape.
"""

nbAppScript "data/game_of_life_on_an_array/app.nim"

nbSave
