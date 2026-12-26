## devlog: 25 Dec 2026 19:30 side.18 | How snow crystals grow | Four hundred years of asking why snow has six corners, and forty of growing it in a computer. The people, and four of their models, each written with nimarray and grown in this page.
## kind: side
import std/[json, os, strformat, strutils]
import nimib
import nimarray
import ../blocks
import data/how_snow_crystals_grow/[hexgrid, packard, sticking, reiter, gravner_griffeath, recipes, picture, nakaya, check, floors]

nbInit
nb.usePost()

const folder = "how_snow_crystals_grow"

const
  later = 9          ## the step at which the small floor is shown without and with noise
  noisy = 0.1        ## the noise of that picture

proc frozenAt(tiles: int): int =
  ## The first step at which a small floor without noise has that many tiles of ice.
  var r = after(0)
  while toInt(countNonzero(r.ice)) < tiles: r.grow()
  r.steps

let firstRing = frozenAt(7)

proc crystal(name: string): Stored =
  ## A crystal that grow.nim grew, read from its file.
  parse(name, readFile(docsDir / "devlog" / "data" / folder / "crystals" / name & ".txt"))

proc gallery(names: openArray[string]; columns: int; label: string; air = false): string =
  ## Stored crystals side by side, each with the words of its recipe under it.
  var windows: seq[(string, string)]
  for name in names: windows.add (storedDrawing(crystal(name), air), recipe(name).title)
  sheet(windows, columns, label)

proc fourModels(): string =
  ## One crystal from each of the four models of this post.
  sheet([(iceDrawing(packard.grown(rule([1]), 40)), "Packard, 1984"),
         (iceDrawing(sticking.grown(300, 60).ice, 50), "sticking particles, 1981"),
         (waterDrawing(reiter.grown(0.4, 0.0001, edge = 50).water, 0.4), "Reiter, 2005"),
         (storedDrawing(crystal("dendrite")), "Gravner and Griffeath, 2008")], 2, "A crystal from each of four models")

proc packardRules(): string =
  ## Six of Packard's sixty-four rules, each grown from one tile.
  var windows: seq[(string, string)]
  for counts in [@[1], @[1, 2], @[1, 3], @[1, 3, 5], @[1, 4], @[1, 2, 3, 4, 5, 6]]:
    let r = rule(counts)
    windows.add (iceDrawing(packard.grown(r, 40)), "with " & (if counts.len == 6: "any number" else: counts.join(", ")))
  sheet(windows, 3, "Six of Packard's rules")

proc reiterTable(): string =
  ## Reiter's model for three amounts of water in the air (rows) and three amounts added to the crystal's edge (columns).
  var windows: seq[(string, string)]
  for beta in [0.35, 0.5, 0.7]:
    for gamma in [0.0001, 0.01, 0.05]:
      windows.add (waterDrawing(reiter.grown(beta, gamma, edge = 50).water, beta), "γ = " & $gamma)
  sheet(windows, 3, "Nine crystals of Reiter's model", ["β = 0.35", "β = 0.5", "β = 0.7"])

proc twoFloors(): string =
  ## The same 25 tiles twice: as the array keeps them, and as the floor they stand for.
  let tiles = neighbourTiles(2, 0, 0)
  floorSvg([("The array: 5 rows and 5 columns", tiles), ("The same 25 tiles as a floor of hexagons", tiles)], 44, 2,
           "A square array of 25 tiles, and the same tiles as a floor of hexagons", leans = [0.0, 1.0])

proc firstSteps(): string =
  ## A small floor of Reiter's model at the start, after one step, and when the first six tiles have frozen.
  floorSvg([("At the start", waterTiles(after(0))), ("After 1 step", waterTiles(after(1))),
            (&"After {firstRing} steps", waterTiles(after(firstRing)))], 34, 4, "Three moments of a small floor of Reiter's model")

proc withNoise(): string =
  ## The same floor some steps later, without noise and with it.
  floorSvg([(&"After {later} steps, no noise", waterTiles(after(later))),
            (&"After {later} steps, with noise ({noisy})", waterTiles(after(later, noisy)))], 34, 4, "A small floor without noise and with noise")

proc noiseSheet(): string =
  ## Big crystals of Reiter's model with more and more noise, and one amount of noise with three tosses of the coins.
  var windows: seq[(string, string)]
  for sigma in [0.0, 0.02, 0.05]:
    windows.add (waterDrawing(reiter.grown(0.4, 0.0001, edge = 50, sigma = sigma).water, 0.4), (if sigma == 0: "no noise" else: "noise " & $sigma))
  for seed in [1, 2, 3]:
    windows.add (waterDrawing(reiter.grown(0.4, 0.0001, edge = 50, sigma = 0.1, seed = seed).water, 0.4), "noise 0.1, coins " & $seed)
  sheet(windows, 3, "Six crystals of Reiter's model with noise")

proc packardCheck(): string =
  ## The share of ice in Packard's crystals beside the limits that Gravner and Griffeath proved, as a Markdown table.
  result = "| Tiles from the middle | Rule 1 | Rule 1 or 3 |\n|---|---|---|\n"
  for radius in [32, 64, 128]:
    result.add &"| {radius} | {share(rule([1]), radius):.4f} | {share(rule([1, 3]), radius):.4f} |\n"
  result.add "| the proved limit | 0.6353 | 0.8333 (5/6) |\n"

proc crystalTable(): string =
  ## What grow.nim wrote about each stored crystal, as a Markdown table.
  result = "| Crystal | In the paper | Steps | Tiles across | Most a tile differs from its twin |\n|---|---|---|---|---|\n"
  for r in allRecipes:
    let s = crystal(r.name)
    result.add &"| {r.title} | {r.figure} | {s.steps} | {2 * s.reach + 1} | {s.lopsided:.1e} |\n"

let speed = parseFile(docsDir / "devlog" / "data" / folder / "speed.json")
proc micro(target, what: string): float = speed[target][what].getFloat
let fixed = parseFile(docsDir / "devlog" / "data" / folder / "speed_fixed.json")
let tiles = speed["c"]["tiles"].getInt
let targets = readFile(docsDir / "devlog" / "data" / folder / "targets.txt").strip
let checked = checkModels()

nbText: """
## The short version

- **Why six corners** was asked in writing by Johannes Kepler in 1611. The answer needed atoms, and waited three
  centuries. **Why branches**, and why no two alike, is newer: a crystal that grows fast eats the water vapour around
  it, a corner reaches a little further into fresh air than a flat side, so a corner grows faster, and gets further
  still.
- Models on a grid of hexagons have grown convincing crystals since the 1980s. This post writes four of them with
  nimarray, each in a screen of code: **Packard's rule** (a tile freezes if the right number of neighbours is ice),
  **sticking particles** (a wandering particle freezes where it touches), **Reiter's model** (2005: water moves
  through the air and piles up at the edge) and **Gravner and Griffeath's** (2008: vapour, a thin wet film and ice,
  with seven numbers to set).
- Every crystal in this page was grown by nimarray. Two figures answer when pressed: you can pick Packard's rule, and
  you can grow Gravner and Griffeath's crystals with more or less vapour in the air.
- None of these models explains a real snowflake yet. The people who wrote them say so, and the last sections say
  what is still missing.
- What it taught nimarray: one line of the library (`table[positions]`) is a whole cellular automaton; a model made
  of `roll` and `where` goes over the floor about a hundred times a step; and the timing found that plain loops on
  JavaScript had become six times slower a few hours before, without anybody noticing.

The code that draws the first picture:
""" & codeOf("", "fourModels")

nbSvg fourModels(), "One crystal from each model, in the order they are told below. Each window is a floor of hexagonal tiles seen from above: pale is ice, dark is air."

nbHowMade """
Each model grows its crystal when the page is built, except the last, which takes minutes: `grow.nim` grew it once and
kept a sixth of it in a text file, and the page turns that sixth five times around the middle. A crystal is drawn as
SVG, a dash for each run of icy tiles in a row, so a drawing of thousands of tiles is a few hundred dashes:
""" & codeOf("picture.nim", "runs", "iceDrawing", "sheet") & """

**References**: the four models are the ones of the sections below, with their sources. The dashes for runs of
tiles are the trick of [A snowflake with a crank](../a-snowflake-with-a-crank/).
"""

nbText: """
## Four hundred years of looking

People have written that snow has six corners for a very long time: Kenneth Libbrecht's history starts with the
Chinese scholar Han Ying, about 135 BC, and in Europe with a woodcut of Olaus Magnus of 1555 (whose snow crystals
look like hands and bells) and a note of Thomas Harriot of 1591. What follows leans on the first chapter of his
monograph *Snow Crystals*, which is free to read and worth an evening.

| When | Who | What they did |
|---|---|---|
| 1611 | Johannes Kepler | *On the Six-Cornered Snowflake*, a New Year's gift: why six? He thinks of stacked spheres, and says he does not know. |
| 1637 | René Descartes | Draws what he sees with the naked eye, columns with plates at their ends included. |
| 1665 | Robert Hooke | *Micrographia*: the first drawings through a microscope. |
| 1820 | William Scoresby | An Arctic whaler who sorts the shapes by kind, and notes that they change with the cold. |
| 1885 | Wilson Bentley | A farmer of Jericho, Vermont, takes the first photograph of a snow crystal at nineteen, and more than five thousand after it. |
| 1931 | Bentley and William Humphreys | The book *Snow Crystals*, with over two thousand of the photographs. Bentley died a few weeks after it came out. |
| 1936 | Ukichiro Nakaya | In Hokkaido, grows the first snow crystal in a laboratory, on a rabbit hair, on 12 March. |
| 1954 | Nakaya | The book *Snow Crystals: Natural and Artificial*, with the diagram that has his name. |

Kepler's question was answered when matter turned out to be made of atoms: X-rays showed in the 1920s that the
water molecules of ice sit in a lattice of hexagons. A tiny crystal is a hexagonal prism for the same reason a grain
of salt is a cube. Bentley's photographs are in the public domain, and
[snowflakebentley.com](https://snowflakebentley.com/) and
[Wikimedia Commons](https://commons.wikimedia.org/wiki/Category:Wilson_Bentley) show many; this page links them
and does not copy one, because Commons did not answer from where the page is built.

## What the weather decides

Nakaya grew crystals at chosen temperatures and with a chosen amount of water vapour, and drew a map of what came
out. It is the single most useful picture of the subject, and the strangest: the shape flips from flat to long and
back as the air gets colder.

The curve in the picture is computed with nimarray: how much more vapour there is in air that is saturated over
liquid water (a cloud of droplets) than ice can stand, at each temperature. The code:
""" & codeOf("nakaya.nim", "excessOverWater")

nbSvg nakayaDiagram(), "The Nakaya diagram, redrawn in outline. Across: colder to the right. Up: more water vapour than ice can stand. Thin plates near −2 °C, columns and needles near −5 °C, plates and branching stars near −15 °C, columns and plates again in deep cold. More vapour means more elaborate shapes."

nbHowMade """
The bands and the names follow the diagram as Libbrecht redraws it in *The physics of snow crystals* (2005, figure
2) and in *Snow Crystals* (2019): the borders are approximate, as they are there, and the little icons are ours. The
dashed curve is not copied: it is the difference between two textbook formulas for the pressure of saturated vapour,
over water and over ice (Magnus's form), in grams of water a cubic metre:
""" & codeOf("nakaya.nim", "excessOverWater", "nakayaDiagram") & """

**References**: U. Nakaya, *Snow Crystals: Natural and Artificial*, 1954 (not read: known through Libbrecht).
K. Libbrecht, *The physics of snow crystals*, Reports on Progress in Physics 68, 2005. For 206 photographs of
crystals grown at known points of the diagram: K. Libbrecht, *A Taxonomy of Snow Crystal Growth Behaviors: 2.
Quantifying the Nakaya Diagram*, 2023.
"""

nbNote("""
Nakaya called a snow crystal *a letter sent from the sky*: its shape says what weather it fell through. That is also
the usual answer to the two famous puzzles. The six arms of one crystal are alike because they are a fraction of a
millimetre apart and meet the same air at the same time; two crystals differ because no two take the same path
through a cloud. No model below proves it, but the last figure lets you change the air and watch the shape follow.
""", nkReference, "A letter from the sky")

nbText: """
## Why a crystal grows branches

A flat side of a crystal should stay flat: ice likes flat sides. What breaks it is the air. A growing crystal takes
vapour out of the air next to it, faster than new vapour arrives, so it sits in a bubble of air that it has dried.
A corner sticks out of that bubble a little more than the middle of a side, finds more vapour, and grows faster.
Now it sticks out more. The same thing then happens to the sides of the new arm, and gives side branches. For a
flat front of any growing solid this runaway was worked out by William Mullins and Robert Sekerka in the 1960s, and
has their names.

You can see the bubble. This is a crystal of the last model of the post, with the vapour left in the air drawn too:
""" & codeOf("", "gallery")

nbSvg frame(storedDrawing(crystal("dendrite"), air = true), "A crystal and the vapour around it"), "A branching crystal and its air. The air is darkest where the least vapour is left: between the arms, where the crystal has eaten it. The tips reach into lighter air, which is why they keep winning."

nbHowMade """
The crystal is `dendrite` of the recipes below, grown by `grow.nim`, which kept a sixth of its ice and of the vapour
around it. The vapour is cut into four levels between none and what the air started with, and each level is drawn
as dashes of its own shade:
""" & codeOf("picture.nim", "storedDrawing") & """

**References**: J. Gravner and D. Griffeath, *Modeling snow crystal growth II*, 2008, for the model. W. Mullins and
R. Sekerka, 1963 and 1964, for the instability (not read: told after Libbrecht's monograph).
"""

nbText: """
## A floor of hexagons in a square array

All four models live on a floor of hexagonal tiles, because ice has six directions. An array has rows and columns,
not hexagons. So the floor is kept in an ordinary square array, and the hexagons are only a way to look at it: draw
each row half a tile to the right of the one above, and let every tile take the shape of a hexagon. Nothing in the
array changes. Here are the same 25 tiles both ways, with the middle one dark and its six neighbours pale:
""" & codeOf("", "twoFloors")

nbSvg twoFloors(), "Above, the array. Each tile says its row and its column. Below, the same tiles with every row pushed half a tile further right than the one above. The dark tile touches six tiles on the floor. In the array those six are the two beside it, the one over it, the one under it, and two of the four at its corners: over it to the right, under it to the left."

nbText: """
In the array the six neighbours look lopsided: two corners count and two do not. On the floor they are a ring.
The next figure moves between the two, and lets you choose the tile:
"""

nbInteractive("floor", floorSvg([("", neighbourTiles(2, 0, 0))], 44, 2, "A floor of 25 tiles, the middle one chosen"), "Press a tile to see its six neighbours, and the button to slide the rows back into a square array, or out again into hexagons. **From here on, every picture of a floor in this page has that button**: a crystal seen as the array looks stretched along one diagonal, and it is the same crystal, tile for tile.")

nbHowMade """
Both drawings are made by `floors.nim`. A tile is drawn at a place that depends on one number, `lean`: at 0 the
tiles stand as rows and columns, at 1 every row is half a tile to the right of the one above and a little closer
to it. The shape of a tile has six corners in both: a square counts the middles of its top and bottom sides, and
they rise to a point as the floor leans.
""" & codeOf("floors.nim", "centre", "corners", "neighbourTiles") & """

The button moves `lean` from 1 to 0 in two thirds of a second, and every tile follows. A big crystal is not moved
tile by tile: its whole drawing is leaned at once, which gives the same places. The code is in `app.nim`, compiled
with `nim js`:
""" & codeOf("app.nim", "setLean") & """

**References**: the way to keep hexagons in a square array is usually called *axial coordinates*; Amit Patel's
[*Hexagonal grids*](https://www.redblobgames.com/grids/hexagons/) is the guide most people learn it from (not read
for this post: the six neighbours here were worked out from the drawing above).
"""

nbText: """
In code, the six neighbours are six moves of the whole array:
""" & codeOf("hexgrid.nim", "around", "neighbours", "tilesFromMiddle") & """

`roll` moves the whole floor one tile over, so six rolls and five additions give every tile the sum of its
neighbours at once. A tile at the edge gets neighbours from the other side, because `roll` goes around: the
crystals of this page stop growing before they come near the edge. Everything below is made of this one
procedure and `where`.

## Model one: Packard's rule

In 1984 Norman Packard, then at the Institute for Advanced Study, proposed the simplest thing that could grow a
snowflake. Ice never melts. A tile of air looks at how many of its six neighbours are ice, and a rule says for
which counts it freezes. Stephen Wolfram put the rule *freeze with exactly one icy neighbour* in *Scientific
American* that year and later in *A New Kind of Science*, which is how most people met it.

There are six counts, so a rule is six yes or no answers, and there are 64 rules. With nimarray a rule is an array
of seven bools, and a step is to look up every tile's count in it:
""" & codeOf("packard.nim", "Rule", "freezes", "grow") & """

`freezes(r)[neighbours(ice)]` is the whole model: an array of positions between the brackets picks from the table,
and the answer has the shape of the positions. Six rules, each from one tile:
""" & codeOf("", "packardRules")

nbSvg packardRules(), "Six of the 64 rules, each named by the counts of icy neighbours that make a tile freeze. *With 1* is the famous one. With 1 or 2 the crystal is a solid hexagon. Rules 1 or 3 and 1, 3 or 5 give the same crystal from one tile, which Gravner and Griffeath proved."

nbText: """
Pick a rule yourself. The six buttons are the six counts:
"""

nbInteractive("rule", frame(iceDrawing(packard.grown(rule([1]), 44)), "A crystal of Packard's rule"), "Press a number to make a tile freeze, or not, when it has that many icy neighbours, and the crystal starts again from one tile. The same nimarray code as above, compiled to JavaScript, runs in your browser.")

nbHowMade """
The figure is a small program, `app.nim`, compiled with `nim js` when the page is built. It calls `grow` of
`packard.nim`, the procedure shown above, every 90 milliseconds, and paints the tiles on a canvas:
""" & codeOf("app.nim", "paint") & """

**References**: N. Packard, *Lattice models for solidification and aggregation*, 1986 (preprint of 1984; not read:
known through Gravner and Griffeath's first paper and Reiter's). S. Wolfram, *A New Kind of Science*, 2002.
"""

nbText: &"""
### Checked against a theorem

Packard's crystals look like lace, and one may ask how much of the lace is ice. Janko Gravner and David Griffeath
answered in 2006 with proofs: as the crystal grows, the share of ice settles to a number, about 0.6353 for the rule
1 and exactly 5/6 for the rule 1 or 3. That is something to hold our six rolls against. The shares in ours, computed
as this page was built:

{packardCheck()}

After twice as many steps as the radius, each crystal also reaches exactly that many tiles from the middle, as the
paper says; the check fails the build otherwise.

## Model two: particles that stick

Packard's rule knows nothing about vapour. The opposite extreme is from 1981, when Thomas Witten and Leonard
Sander described *diffusion-limited aggregation*: let a particle wander at random until it touches the crystal,
freeze it there, send the next. A wandering particle is far more likely to hit a tip than to find its way down
between two arms, which is the runaway of the section before, with nothing else.

With an array there is no reason to send one particle at a time. Here {300} particles wander at once: their rows and
columns are two arrays, a step adds a random one of the six directions to each, and `pointsAt` asks the floor,
for all of them at once, whether they now stand beside ice:
""" & codeOf("sticking.nim", "wander")

nbSvg frame(iceDrawing(sticking.grown(300, 60).ice, 50), "An aggregate of sticking particles"), "A crystal of particles that stick where they touch. It has arms and side branches, but no six-fold order: nothing in the model tells the arms about each other, and nothing makes a side flat."

nbHowMade """
`grown(300, 60)` of `sticking.nim` keeps 300 particles walking until the crystal is 46 tiles from the middle; a
particle that sticks, or strays too far, starts again on a circle around the crystal. The random numbers are
nimarray's (`randomState`, NumPy's old generator), so the same crystal grows every time the page is built.

**References**: T. Witten and L. Sander, *Diffusion-limited aggregation, a kinetic critical phenomenon*, Physical
Review Letters 47, 1981 (not read: the model is told after
[Wikipedia](https://en.wikipedia.org/wiki/Diffusion-limited_aggregation) and Libbrecht's monograph).
"""

nbNote("""
The two models fail in opposite ways. Packard's rule has the six corners and no physics: its crystals come from the
grid. Sticking particles have the physics of the branches and no crystal: flat sides and symmetry are missing. The
next two models are the two ways people found to have both.
""", nkInfo, "Where this leaves us")

nbText: """
## Model three: Reiter's water

Clifford Reiter, a mathematician at Lafayette College, published *A local cellular model for snow crystal growth*
in 2005. It is the article behind the crystal of [A snowflake with a crank](../a-snowflake-with-a-crank/). A tile now holds an amount of water, a real number, and is ice once it holds 1 or more.

A tile is *receptive* if it is ice or touches ice. Each step has two halves. The water of the receptive tiles
stays where it is and gets a constant `gamma` on top: vapour arriving from above the floor. The water of all the
other tiles spreads: each tile moves towards the average of its neighbours. Far away, the air is kept at a level
`beta`. As formulas, with *s* the water of a tile, split in what stays (*v*) and what moves (*u*):
"""

nbMath(r"""
\begin{aligned}
v' &= v + \gamma \\
u' &= u + \frac{\alpha}{2}\,(\bar{u} - u) \\
s' &= u' + v'
\end{aligned}
""", "One step of Reiter's model. On a receptive tile *v* is *s* and *u* is 0; elsewhere the other way round, and nothing is added to *v*. *ū* is the mean of *u* on the six neighbours, and a dash marks the value after the step. A tile is ice when *s* is 1 or more.")

nbText: """
That is all. The three lines under `if r.sigma > 0` are noise, which is not Reiter's and has a section of its
own below:
""" & codeOf("reiter.nim", "grow") & """

Two numbers matter: `beta`, how much water the air holds, and `gamma`, how much is added at the edge. Reiter's
article has a table of crystals for a grid of both, and this is ours, grown as the page is built:
""" & codeOf("", "reiterTable")

nbSvg reiterTable(), "Nine crystals of Reiter's model. Down: more water in the air (β). Across: more water added at the crystal's edge each step (γ). With little added the crystal has to wait for water to arrive and grows thin branches; with a lot it fills in to sectors and plates, as in his article."

nbHowMade """
Each window is `grown(beta, gamma, edge = 50)` of `reiter.nim`: a floor of 101 by 101 tiles, grown until the
crystal is 44 tiles from the middle. Ice is pale, and the air is drawn in four shades, darker where less water is
left, with the drawing of the first picture and this addition:
""" & codeOf("picture.nim", "waterDrawing") & """

Reiter grew his on a floor of 400 by 400 for up to 10,000 steps; ours are smaller so that nine of them grow in a
few seconds, and show less detail than his.

**References**: C. Reiter, *A local cellular model for snow crystal growth*, Chaos, Solitons and Fractals 23, 2005,
figures 3 to 5.
"""

nbText: &"""
### A small floor, number by number

To see what a step does, take a floor small enough to print the water of every tile: nine tiles across, with
{after(0).beta} of water in the air, and one tile of ice in the middle. Three moments of it:
""" & codeOf("", "firstSteps")

nbSvg firstSteps(), "Every tile shows its water. Dark is ice: 1 or more. Pale are the tiles that touch ice: they keep their water, and take some from the free air beside them. White is free air, whose water spreads: next to the pale ring it has less than at the start, because the ring took it. The dashed squares that show in the array are its corners, which are not part of the six-sided floor."

nbText: &"""
At the first step the six tiles around the ice are receptive. Each keeps its water, gets a little from outside
the plane (γ), and receives a twelfth of the water of each neighbour in free air. So they fill, the same amount
each at every step, and at step {firstRing} all six pass 1 together and freeze. Then the twelve tiles around them
are receptive, and it starts again. Without anything else, the model is perfectly even: the six directions always
hold the same numbers, and the crystal has the same six sides for ever.

### What noise does

Real air is not that even. So add noise: at every step, each tile of free air tosses a coin, and its water goes
up by a share σ or down by the same share. This is the nudge of Gravner and Griffeath's model (the next one),
tried here on Reiter's because it has one number in each tile. We did not find it in what we read of Reiter's
model: here it is our addition. In the code of the step above it is the three lines under `if r.sigma > 0`.

The same small floor {later} steps after the start, without noise and with σ = {noisy}:
""" & codeOf("", "withNoise")

nbSvg withNoise(), "Above, without noise: the numbers are the same in the six directions, and the tiles of a ring freeze together. Below, with noise: every tile of air is a little luckier or unluckier than its twins, so some tiles of a ring freeze before the others. The crystal is no longer the same on its six sides."

nbText: """
A tile that freezes early is not a small difference that stays small. It makes its own neighbours receptive
early, they take water from the air around them, and the air beside its slower twins has less left. So a lucky
tile grows into a longer arm. Try it: a step at a time, with more or less noise, and with other coins.
"""

nbInteractive("small", floorSvg([("", waterTiles(after(0)))], 36, 4, "A small floor of Reiter's model at the start"), "One step, or five, of Reiter's model on the small floor, with the water of every tile. Choose the noise, and toss other coins to see another crystal with the same noise. The same nimarray code as above runs in your browser.")

nbText: """
On a big floor the same thing happens to whole arms. Six crystals with the numbers of the first picture of this
post: the first without noise, then with more and more of it, then one amount of noise with three tosses of the coins.
""" & codeOf("", "noiseSheet")

nbSvg noiseSheet(), "Top row: no noise, then a little more each time. The six arms stop being copies of each other, first in their side branches, then in their length. Bottom row: the same noise with other coins gives another crystal every time, as no two snow crystals are alike."

nbHowMade """
The small floors are `after(steps, sigma)` of `floors.nim`, Reiter's model on a floor of nine tiles a side, and
`waterTiles` turns its water into tiles to draw:
""" & codeOf("floors.nim", "amount", "waterTiles", "after") & """

The big crystals are `grown(0.4, 0.0001, edge = 50, sigma, seed)` of `reiter.nim`, drawn as the other crystals
of Reiter's model. The coins are nimarray's `randomSample`, NumPy's old generator, started from `seed`: so the
page shows the same noisy crystals every time it is built.

**References**: the noise is step (iv) of J. Gravner and D. Griffeath, *Modeling snow crystal growth II*, Physica D
237, 2008: the vapour of every site becomes (1 + σ) or (1 − σ) times what it was, each with probability one half.
"""

nbText: """
The model has the corners from the grid and the branches from the water, and it is the first here whose crystals
could be mistaken for photographs. What it lacks is honesty about water: `gamma` makes water from nothing, so
nothing is conserved, and the three numbers are not quantities anybody can measure in a cloud.

## Model four: Gravner and Griffeath's snowfakes

The two authors of the theorem above then wrote the model that set the standard, in 2008. They call its crystals
*snowfakes*. David Griffeath kept a website of cellular automata, the Primordial Soup Kitchen, where the snowfakes have a page.

A tile now holds three things: vapour in the air, a thin film of almost-liquid water on the crystal's surface, and
ice. Nothing is created: the total mass is the same after every step. A step has four parts, each a few `where`s:

1. **Diffusion.** Vapour spreads among the tiles of air, and bounces off the crystal.
2. **Freezing.** At a tile on the crystal's edge, a share `kappa` of the vapour turns straight to ice, and the
   rest joins the film.
3. **Attachment.** An edge tile becomes part of the crystal when its film is thick enough. How thick depends on
   how many neighbours are already crystal: a tile with four or more always joins, a tile in a hollow (three) needs
   a film of 1, or only `alpha` if the air nearby is drier than `theta`, and a tile at a tip or on a flat side (one
   or two) needs `beta`. Hollows fill first, and this is where flat sides come from.
4. **Melting.** A little film and ice turn back to vapour, in shares `mu` and `gamma`.

With `rho`, the vapour the air starts with, that makes seven numbers. Three of the four parts as formulas, for the
vapour *d*, the film *b* and the ice *c* of a tile (attachment is the list of cases above):
"""

nbMath(r"""
\begin{aligned}
d' &= \tfrac{1}{7}\Big(d + \sum_{n=1}^{6} d_n\Big) \\[6pt]
b' &= b + (1-\kappa)\,d \\
c' &= c + \kappa\,d \\
d' &= 0 \\[6pt]
b' &= (1-\mu)\,b \\
c' &= (1-\gamma)\,c \\
d' &= d + \mu\,b + \gamma\,c
\end{aligned}
""", "Top: diffusion, where a neighbour that is crystal counts as the tile's own *d*. Middle: freezing. Bottom: melting. The last two happen only on the crystal's edge. Each group moves mass between *d*, *b* and *c* and makes none: add its right-hand sides and the total is what it was.")

nbText: """
The whole step in nimarray:
""" & codeOf("gravner_griffeath.nim", "Numbers", "grow") & """

The paper's appendix gives the numbers of every crystal in its figures. `grow.nim` grew eleven of them on a floor
of 301 by 301 tiles and kept them; the page draws them. First, what attachment can do:
""" & codeOf("recipes.nim", "allRecipes")

nbSvg gallery(["dendrite", "star", "plate_ends", "dendrite_ends", "ribs", "primitive"], 2, "Six crystals of Gravner and Griffeath's model"), "Six recipes from the paper. Paler ice is thicker. Ridges along the arms, plates at the ends of branches, branches on the corners of a plate, ribs: the kinds of detail that Bentley photographed."

nbHowMade """
`grow.nim` grows each recipe until the crystal is two thirds of the way to the edge of the floor, checks after every
fifty steps that the mass has not changed, checks at the end that the crystal covers the same tiles after a sixth of
a turn, and keeps one sixth of it as digits in a text file (a tile's digit says how much ice it holds). The page
reads the file, draws the sixth as dashes in four shades, and uses it six times, turned:
""" & codeOf("stored.nim", "store") & codeOf("picture.nim", "storedDrawing") & """

**References**: J. Gravner and D. Griffeath, *Modeling snow crystal growth II: a mesoscopic lattice map with
plausible dynamics*, Physica D 237, 2008: the algorithm of section 2 and the numbers of the appendix. The paper's
crystals are 400 to 600 tiles across and ours 200, so ours stop earlier in the same story.
"""

nbText: """
Then the weather. Here only `rho` changes, the vapour in the air, and then only `mu`, the melting:
"""

nbSvg gallery(["vapour_40", "vapour_45", "vapour_50", "melting_04", "melting_09"], 3, "Crystals with more vapour, and with more melting"), "Top row: the same recipe with more and more vapour, from a plate with sectors to a star that branches. This is one walk up the Nakaya diagram. Bottom row: the same recipe with little and with much melting."

nbText: """
And one to play with. It is the same procedure `grow` as above, on a small floor so that a phone keeps up:
"""

nbInteractive("grow", frame(storedDrawing(crystal("dendrite"), air = true), "A crystal of Gravner and Griffeath's model"), "The arrows change the recipe, and − and + take vapour out of the air or put more in; the crystal starts again. Under it: the steps so far, the tiles of crystal, and whether all the mass is still there.")

nbHowMade """
The same `app.nim` as the first figure. It keeps a `Snowfake` on a floor of 97 by 97 tiles, calls `grow` a few
times for each frame, and paints the ice by how much there is and the air by how much vapour is left, with the
`paint` of the first figure:
""" & codeOf("app.nim", "GrowFigure", "growFigure") & """

**References**: the recipes are six of the eleven above, from the paper's appendix. On a floor this small a
crystal has room for its first branches only.
"""

nbText: &"""
What `grow.nim` wrote about the eleven:

{crystalTable()}

The last column deserves a word. The model is perfectly symmetric, and the *shape* of every crystal is: the same
tiles are crystal after a sixth of a turn, exactly. But the *masses* of a tile and its turned twin differ in their
last digits, because `around` adds the six neighbours in a fixed order, and a sum of floats depends on the order.
The twin sees the same six numbers in another order. A difference of a few parts in a million billion never grew
into a different shape in these runs, but nothing promises that. Real crystals are a little lopsided too, and the
paper has an optional random nudge of the vapour to imitate it; here rounding plays that part, far more quietly.
(The section *What noise does*, above, tries that nudge on Reiter's model.)

## What came after

The paper of 2008 ends with what it cannot do, and the list is still the map of the field.

| Model | Year | The floor | What is new | What it lacks |
|---|---|---|---|---|
| Packard's rule | 1984 | hexagons, ice or air | six corners from a rule of one line | any physics |
| Sticking particles (Witten and Sander) | 1981 | any | branches from wandering alone | flat sides, symmetry |
| Reiter | 2005 | hexagons, water | both at once, three numbers | water is not conserved |
| Gravner and Griffeath II | 2008 | hexagons, vapour, film, ice | mass is conserved, a surface that prefers notches | flat: no thickness; seven numbers with no units |
| Gravner and Griffeath III | 2009 | hexagonal prisms, three dimensions | plates and columns, ridges and hollows | slow; numbers still not measured |
| Kelly and Boyer | 2014 | three dimensions | rules derived from the physics of attachment | still fitted by eye |
| Barrett, Garcke and Nürnberg | 2012 | no grid: a moving surface | the equations of diffusion solved directly | very slow; flat sides are hard |
| Demange and others | 2017 | a phase field in three dimensions | smooth equations in place of tiles | the measured numbers of ice at each temperature |

Two threads run through it. One is honesty: each model replaces a rule that only looks right with one that follows
from physics. Gravner and Griffeath say of their own that six of its numbers are surely not independent, and that
it cannot yet explain the Nakaya diagram. The other is the surface. How fast water molecules attach to a flat side
of ice, and how that changes with temperature, is what decides between a plate and a column, and it is hard to
measure. Kenneth Libbrecht at Caltech has spent decades measuring it, growing crystals on the tips of ice needles,
and argues that the flips of the diagram come from how the top layers of the ice soften near melting. His own
cellular automaton takes those measurements in. That is where the question stands: the six corners are understood,
the branches are understood, and why −5 °C gives needles is argued about.

Libbrecht himself deserves a paragraph, because so much of this page passes through him. He did not start with
snow: born in Fargo, North Dakota, he studied at Caltech, wrote a thesis at Princeton on the shape of the Sun, and
has been a professor of physics at Caltech since 1984, with work on the oscillations of the Sun, on cold atoms and
on the detection of gravitational waves before he turned to ice. He photographs snow crystals through a
microscope. Four of his photographs were the United States' winter
stamps of 2006, about three billion of them, and Sweden printed others when he received the Lennart Nilsson Award
for scientific photography in 2010; his book *The Snowflake* won a National Outdoor Book Award, and he advised the
makers of the film *Frozen* on its snowflakes. In his laboratory he grows what he calls *designer snowflakes*, and
since he can keep the air the same in two places, [*identical-twin* snowflakes](https://www.snowcrystals.com/identicaltwins/identicaltwins.html):
two crystals that grow side by side, in a quarter of an hour, into nearly the same shape. "No two alike? Not any
more", his page says, and it is the section on noise of this post seen from the other side: give two crystals the
same weather, and they come out alike. His site, [snowcrystals.com](https://www.snowcrystals.com/), has the
photographs, films of crystals growing, a guide to the kinds of snowflakes and the science told for everybody.

The people of the models, since a field is its people:

| Who | Where | What |
|---|---|---|
| Norman Packard | Institute for Advanced Study, 1984 | the rule on a hexagonal grid |
| Thomas Witten, Leonard Sander | University of Michigan, 1981 | particles that stick |
| Clifford Reiter | Lafayette College, 2005 | water on tiles, receptive cells |
| Janko Gravner, David Griffeath | Davis and Madison, 2006 to 2009 | the theorems on Packard's rule, then the snowfakes in two and three dimensions |
| Kenneth Libbrecht | Caltech | the measurements, the photographs, the monograph this history leans on |
| John Barrett, Harald Garcke, Robert Nürnberg | London and Regensburg, 2012 | growth without a grid |
| Jessica Li, Laura Schaposnik | 2015 | Reiter's model with a rule for plates; Li was at high school |

## What was checked, and what was not

- The four models are run when the page is built by `checkModels`, which stops the build if Packard's shares leave
  the theorem's, if a step of Gravner and Griffeath's changes the mass, or if their crystal is not six-fold. It
  printed: *{checked}*.
- The same check on the three targets, by `targets.sh`:

```text
{targets}
```

- Packard's rule, Reiter's model and Gravner and Griffeath's also give the same numbers on the backend that
  records (`bkTape`), tried by hand for forty steps. The sticking particles write into the floor, which that
  backend does not do.
- **Not checked**: our crystals against the papers' pictures, tile by tile. Reiter's and Gravner and Griffeath's are
  bigger than ours and neither paper prints numbers to compare, so the likeness is by eye. Gravner and Griffeath's
  model has an optional random nudge of the vapour, which we left out of their model. Reiter's has it here, in
  the section on noise, as our own addition: no paper has those crystals to compare with.
- **Not read**: Packard's own paper, Witten and Sander's, Mullins and Sekerka's, Nakaya's book and Demange's
  article. What is said of them comes from the sources that were read, named beside each.
- The formulas are drawn by KaTeX from the site's own files, with a new block, `nbMath`. nimib's `useLatex` takes
  KaTeX from another site, and these pages load nothing from elsewhere.

## What this taught nimarray

**A table looked up with an array is a whole model.** `freezes(r)[neighbours(ice)]` was the pleasant surprise: the
brackets with an array of positions of two axes gave back an array of two axes, on the three targets and on the
recording backend. Nothing to change.

**A symmetric model is not symmetric to the last bit.** We first checked the crystal's six-fold symmetry on its
masses, and the check failed by one part in a million billion: sums of six floats in a fixed order. The check now
compares what the model decides (which tiles are crystal) and reports the difference of the masses beside it.
Carried out: a line in the guidelines of the [Side quests](../../side-quests/) page.

**A step of a model like this is about a hundred walks over the floor.** On C a step of Gravner and Griffeath's
model on {tiles} tiles takes {wholeNumber(micro("c", "step"))} microseconds: `around`, six rolls and five additions, takes
{wholeNumber(micro("c", "around"))}, one `roll` {micro("c", "roll"):.1f} and one addition {micro("c", "add"):.1f}. So a
step costs what {wholeNumber(micro("c", "step") / micro("c", "add"))} additions cost. Each is fast; a loop written by hand
would visit each tile once. `oneLoop()` cannot join them, because `roll` and `where` are not elementwise
arithmetic. Filed: the side quest *Neighbours in one walk*, below.

**JavaScript had become six times slower, and a side quest found it.** The same step took
{micro("js", "step") / 1000:.1f} milliseconds on Node, {wholeNumber(micro("js", "step") / micro("c", "step"))} times C, where
the [Benchmark](../../benchmark/) page led us to expect ten to fifteen. The benchmark's own program gave the reason:
`a + b` on a thousand items took 2.6 nanoseconds an item at the commit of the page's last run, and 17 two pull
requests later, when the CPU backend became a library too and its buffer changed. C did not change, the benchmark
does not run in CI, and nobody had looked. Carried out: the numbers went to the thread of that pull request, which
found the cause within minutes (on JavaScript every new array was copied once more, item by item) and fixed it the
same evening, with a test that counts copies
([pull request 225](https://github.com/pietroppeter/nimarray/pull/225)). Measured again with the fix, the step
takes {fixed["js"]["step"].getFloat / 1000:.1f} milliseconds on Node,
{wholeNumber(fixed["js"]["step"].getFloat / fixed["c"]["step"].getFloat)} times C that run, and the figures of this page are
built with it. The rule in [For agents](../../agents/) on timing a loop before and after a change now says what
counts as a change.

**The recording backend is a hundred times slower on this.** Forty steps on a small floor took 3 milliseconds on
the CPU backend and 320 when recorded and then run. It is a toy, and its answers are right; a model that feeds each step to the
next is its hard case. Nothing to change.

**Nimony asked for three small things**: a value for `result` on every path, which the page
[Nim 2 and Nimony](../../two-compilers/) already lists, every field when an object is built, and no procedure of the
standard library that can raise where the code says it only fails with `ArrayError`. The last two are the compiler
being strict about what we wrote. Nothing to add.

Next side quests, added to the roadmap as planned:

- **Snow in three dimensions.** Gravner and Griffeath's third paper adds thickness: plates, columns, hollow
  prisms. Three axes, a neighbour sum of eight, and the first real picture of an array with depth.
- **A crystal that falls.** Change the vapour and the melting while one crystal grows, as a path through a cloud
  would, and test Nakaya's sentence: do six arms stay alike, and do two paths give two crystals?
- **Neighbours in one walk.** The sum of the neighbours as six rolls, as slices of a padded array, and as one
  request: what each costs on the three targets, and whether a request for it would earn its place.

## Sources

Read for this post:

- Clifford A. Reiter, [*A local cellular model for snow crystal growth*](https://www.patarnott.com/pdf/SnowCrystalGrowth.pdf),
  Chaos, Solitons and Fractals 23 (2005), 1111 to 1119.
- Janko Gravner and David Griffeath, [*Modeling snow crystal growth I: rigorous results for Packard's digital snowflakes*](https://www.math.ucdavis.edu/~gravner/papers/hl.pdf),
  Experimental Mathematics 15 (2006), 421 to 444.
- Janko Gravner and David Griffeath, [*Modeling snow crystal growth II: a mesoscopic lattice map with plausible dynamics*](https://www.math.ucdavis.edu/~gravner/papers/h2l.pdf),
  Physica D 237 (2008), 385 to 404.
- Janko Gravner and David Griffeath, [*Modeling snow crystal growth III: three-dimensional snowfakes*](https://arxiv.org/abs/0711.4020), 2007
  (published in Physical Review E, 2009).
- Kenneth G. Libbrecht, [*Snow Crystals*](https://arxiv.org/abs/1910.06389), 2019: the history of chapter 1 and the
  chapter on computer models.
- Kenneth G. Libbrecht, [*The physics of snow crystals*](https://doi.org/10.1088/0034-4885/68/4/R03), Reports on
  Progress in Physics 68 (2005), 855 to 895.
- Kenneth G. Libbrecht, [*Toward a comprehensive model of snow crystal growth dynamics: 1*](https://arxiv.org/abs/1211.5555), 2012,
  and [*A taxonomy of snow crystal growth behaviors: 2. Quantifying the Nakaya diagram*](https://arxiv.org/abs/2306.13087), 2023.
- James G. Kelly and Everett C. Boyer, [*Physical improvements to a mesoscopic cellular automaton model for three-dimensional snow crystal growth*](https://arxiv.org/abs/1308.4910), 2013.
- John W. Barrett, Harald Garcke and Robert Nürnberg, [*Numerical computations of facetted pattern formation in snow crystal growth*](https://arxiv.org/abs/1202.1272), 2012.
- Jessica Li and Laura P. Schaposnik, [*Interface control and snow crystal growth*](https://arxiv.org/abs/1505.02042), 2015.

Named and not read: Norman Packard, *Lattice models for solidification and aggregation* (1986); T. Witten and
L. Sander, Physical Review Letters 47 (1981); W. Mullins and R. Sekerka, Journal of Applied Physics 34 (1963) and
35 (1964); U. Nakaya, *Snow Crystals: Natural and Artificial* (1954); G. Demange and others, npj Computational
Materials 3 (2017); W. Bentley and W. Humphreys, *Snow Crystals* (1931). Kenneth Libbrecht's site,
[snowcrystals.com](https://www.snowcrystals.com/), has the photographs that no model matches yet; its home page
and its page on identical-twin snowflakes were read for the paragraph about him, and what is said of his life is
from [Wikipedia](https://en.wikipedia.org/wiki/Kenneth_G._Libbrecht).
"""

nbAppScript "data/how_snow_crystals_grow/app.nim"
nbSave
