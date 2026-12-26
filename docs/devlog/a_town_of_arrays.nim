## devlog: 26 Dec 2026 18:40 side.28 | A town of arrays | A small town in the snow, built in your browser from one number. Seven trades make it, and each is a few lines of narry that somebody, somewhere, does for a living.
## kind: side
import std/[json, os, strformat, strutils]
import nimib
import narry except round
import ../blocks
import data/a_town_of_arrays/[town, view, stages, svg, pal, check]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_town_of_arrays"
let speed = parseFile(here / "speed.json")
let t = buildTown(7)
let s = sceneOf(t)
let corners = shape(s.mesh.corners)[0]
let faces = shape(s.mesh.faces)[0]
let furthest = toFloat(max(take(t.walks.time.reshape([-1]), t.homes)))
let nearest = toFloat(min(take(t.walks.time.reshape([-1]), t.homes)))
proc took(target, what: string): string = formatFloat(speed[target][what].getFloat, ffDecimal, 1)
let targets = block:
  var decided: seq[string]
  var rows = ""
  for line in readFile(here / "targets.txt").strip.splitLines:
    let parts = line.split(" | ")
    decided.add parts[1].strip
    rows.add "| " & parts[0] & " | the same three towns |\n"
  doAssert decided.len == 3 and decided[0] == decided[1] and decided[1] == decided[2]
  rows

nbNote(&"""
- **One number is enough for a town.** Number 7 has {t.homes.size} houses, {t.trees.size.size} firs and a lake. Your browser builds it, and any other number, with narry.
- **Seven trades, seven kinds of array work**: waves, chance, a stack of matrix products, cheapest ways, a crowd that keeps together, light added up, and a comparison. Most have a
  counterpart in SciPy or scikit-learn, linked below.
- **To turn the town is one matrix product**, {corners} corners by a table of 3 by 3.
- **Two gaps of the Array API standard showed up again**: counting into bins, and a border around a table. Nothing changes in `src/`.
""", nkDone, "What was found")

nbText: """
## The town

**Drag it sideways to turn it.** Then slide the hour past sunset, and take the snow away.
"""

nbInteractive("town", framed(svgOf(seen(s, 0.3), lit(t, s, palette(), 17.3, 1.0), palette(), 17.3, "A small town with a church between a lake and mountains, at dusk")), """
**A town in the snow.** *Another town* builds the next number: other mountains, another lake, other people. The hour runs from noon to nine in the evening, on a short winter day.
""")

nbHowMade """
**1. The town** is built from a seed by `buildTown`, which calls the trades below in order:
""" & codeOf("town.nim", "buildTown") & """

**2. The colours** are worked out again when the hour or the snow changes. Every face has a paint, snow on top of it if it looks up, and light from three places: the sky, the sun or the moon, and the lamps.
""" & codeOf("view.nim", "lit") & """

**3. The drawing** is a list of polygons, painted from the farthest to the nearest. The browser's canvas fills them; where they are and in which order comes from narry (`seen`, in the section on the painter).

**References**: none for the town, which is made up. The colours are in the look of this site, and the houses are drawn from memory of the Alps.
"""

nbText: """
## One trade at a time

A town needs many hands. Here is the same one again, built step by step. You can turn this one too.
"""

nbInteractive("trades", inWords(), """
**Seven trades.** Where something is painted red on the land, it is what that trade was thinking of.
""")

nbText: """
Each trade gets a section below, with its code. The land is a square table of 73 by 73 heights, one for each post a surveyor would drive into the ground. It ends up round because the square is pushed into a circle first, with a formula
Philip Nowell published in 2005: every row and column bends a little, and the four edges become the rim.

### The surveyor: hills are waves

Take a table of random numbers. It looks like gravel. Now take it apart into waves, as a sound is taken apart into notes: long ones that cross the whole land, short ones that go up and down between two posts. In gravel all of them are equally strong.
Make each wave weaker the shorter it is, put them together again, and the gravel has become hills.
""" & codeOf("land.nim", "waves") & """

`rfftn` takes apart and `irfftn` puts together. The mountains, the lake (the lowest tenth of the land, which `sort` finds) and the places where firs grow all start here. How fast the waves weaken decides
how rough the land is, and that has a [side quest of its own](../../side-quests/) waiting, *Mountains from noise*.

### The council: a wish, and chance

Where do people build? Where it is flat, dry and near the middle. Each of these is a number for every post, and the wish is their product. Then families arrive one at a time. Each draws a plot by chance, a good one more often than a bad one,
and nobody may build on a neighbour's:
""" & codeOf("town.nim", "settle") & """

`choice` with weights is how statisticians draw a sample in which not everyone is equally likely. Here it is what keeps the town from looking planned.

### The builder: one house, many times

There are five patterns of a house, each drawn once around its own middle: a table of corners, three numbers each. To build one, make it larger or smaller, turn it, and carry it to its plot. Turning is a matrix product. Here is
a post at the east side of a house, turned a quarter to the left:
"""

nbCode:
  let quarter = asarray([[0.0, 1.0], [-1.0, 0.0]])
  echo asarray([1.0, 0.0]) ∙ quarter       # what was in the east is in the north
  echo asarray([[1.0, 0.0], [0.0, 1.0], [2.0, 3.0]]) ∙ quarter

nbText: """
Each row of the table says where one direction goes: east becomes north, north becomes west. Every other corner is a mixture of the two, so it follows. That is all a matrix product is here, and a whole house goes through it in one step.

So does a whole street. The turns of all the houses are a stack of small tables, one for each house, and narry multiplies stack by stack:
""" & codeOf("town.nim", "copies") & &"""

The {t.trees.size.size} firs and the {t.lamps.size.size} lamps go through the same procedure. Robots, satellites and characters in a game are turned this way too; SciPy keeps it in
[`Rotation`](https://docs.scipy.org/doc/scipy/reference/generated/scipy.spatial.transform.Rotation.html).

### The walkers: nobody plans the paths

On Sunday everyone goes to church, and takes the way that costs least: short, not steep, and not across the lake or through a neighbour's house. Where many people pass, the snow is worn. That is how the paths of this town are made. Nobody drew them.

The trick is to ask the question from the other end. The church is 0 minutes from the church. Everybody else asks their eight neighbours: how long is it from you, and how long from me to you? They keep the best answer, and ask again:
"""

nbCode:
  # five houses in a row, the church first, and the minutes between one and the next
  let far = 99.0
  let gap = asarray([4.0, 1.0, 5.0, 2.0])
  var time = asarray([0.0, far, far, far, far])
  for round in 1 .. 4:
    let throughLeft = concat([asarray([far]), time[0 .. ^2] + gap])
    time = minimum(time, throughLeft)
    echo time

nbText: &"""
The news travels one house further each round. On the land all {posts * posts} posts ask at once, and after {t.walks.rounds} rounds nobody finds anything better:
""" & codeOf("paths.nim", "walks") & &"""

Now everybody knows which neighbour to step to, and `take` moves all the walkers together, one step at a time. The house farthest away on foot takes {formatFloat(furthest / nearest, ffDecimal, 1)} times as long as the nearest one.
""" & codeOf("paths.nim", "tread") & """

Phones that show the way, and games whose characters walk around a wall, solve this problem. The method is Bellman and Ford's, which SciPy has as
[`bellman_ford`](https://docs.scipy.org/doc/scipy/reference/generated/scipy.sparse.csgraph.bellman_ford.html), and scikit-image finds the cheapest way [through a picture](https://scikit-image.org/docs/stable/api/skimage.graph.html).

Our walkers ignore each other. Real ones prefer to step where others have stepped, and in 1997 Dirk Helbing, Joachim Keltsch and Péter Molnár built a model on that habit, in which trails like those of real parks grow by themselves.

### The forester, and the digger

Firs like slopes, company, and distance from doorsteps. *Company* is a second table of waves: where it is high, the woods are dense. It is `choice` again, 190 places at once.

One trade is not in the figure. Before anything was built, a digger made the land flat under every house. For that each post must know which house it is nearest to, a table with a row for each house, and `argmin` down it:
""" & codeOf("town.nim", "levelled") & """

Every place assigned to its nearest centre is also a step of k-means, one of the best known ways to [find groups in a table](https://scikit-learn.org/stable/modules/clustering.html#k-means).

### The lamplighter: add everything up

There is a lamp at the busiest place on the paths, then at the next busiest that is not yet near a lamp. How bright is a tile? Every lamp gives it light, less the farther it is: twice as far, a quarter. So put every face beside every lamp, and add up:
""" & codeOf("view.nim", "glowing") & """

This is broadcasting: a column of places against a row of lamps gives a table of all pairs, and nobody writes a loop. The pull of stars on each other and the sound of many loudspeakers in a room are sums of the same shape. (The lamps have no shadows. That
would be a longer story.)

The sun does have shadows. Each post walks towards the sun, step by step, and looks for something that stands higher than the ray.

### The weather: what looks up turns white

Every face has a direction it looks in. Snow stays on a roof, slides off a wall, and does not stay long on a cliff. So the amount of snow is a comparison with how much the face looks up. Slide the snow in the first figure slowly, and it begins on the mountains, where it
is colder.

## The painter: turning is multiplying

One trade is left, the one that shows it to you. A finger on the picture gives an angle, and the angle gives a table: one turn around the town, one turn down towards it, multiplied into a single table of 3 by 3.
"""

nbCode:
  let table = eye(0.7, 0.52)
  echo narry.round(table * 100.0) / 100.0
  echo all(abs(table ∙ table.T - eye(3)) < 1e-12)

nbText: &"""
The last line says that the table times itself, flipped over its diagonal, is the table that changes nothing. That is what makes it a turn: no house gets longer or crooked on the way.

All {corners} corners go through this table at once. Dividing by how far away they are makes far things small, which is all there is to perspective. The faces that look away from you are dropped, and `argsort` puts the others in order, the far ones first, so that near
things are painted over them:
""" & codeOf("view.nim", "seen") & &"""

This runs again for every step of your finger. There is no 3D library here, only narry and the browser's plain canvas. A library such as three.js would hand the same table to the graphics card, which turns the corners and paints the faces far faster, and could give the lamps their shadows.

| | build a town | light it | turn it |
|---|---:|---:|---:|
| C | {took("c", "build")} ms | {took("c", "light")} ms | {took("c", "turn")} ms |
| JavaScript | {took("js", "build")} ms | {took("js", "light")} ms | {took("js", "turn")} ms |

Measured on {speed["machine"].getStr}, JavaScript in Node {speed["node"].getStr}, without the drawing itself. Filling {toInts(seen(s, 0.3).order).len} polygons on the canvas comes on top: a whole step of a turn took about 37 ms in a Chromium without a graphics card, so most of the time is paint.

## Is it right?

A town cannot be compared with NumPy's, but some things must hold in every town: no house in the lake, no two on one plot, everybody reaches the church, each step comes nearer to it, and turning changes no length. `check.nim` runs again when this page is built:
"""

nbCode:
  for number in 7 .. 9: echo checkTown(number)

nbText: &"""
The three compilers also agree on where the church stands, where the first people settled and which posts are in the lake:

| target | |
|---|---|
{targets}

**Not checked**: the figures were pressed in a desktop Chromium at the size of a phone, not on a phone.

## What this taught narry

Nothing changes in `src/`. The town used waves, random draws, stacks of matrices, brackets with arrays, sorting and reductions together, and nothing gave a wrong answer.

1. **Counting into bins is missing, again.** Two walkers on one post must count twice, and `passed[places] += 1` counts them once, as in NumPy. NumPy has `add.at` and `bincount` for this; the standard has neither. `uniqueCounts` is the way around, a sort for every
   step. Added to the item on the [Upstream debt](../../upstream/) page.
2. **A border around a table is missing, again.** The walkers and the shadows both look over the edge of the land, and both write the land into a larger table first. That item has its evidence now too.
3. **Size 0 is a good way to hide something.** A trade that has not come yet has all its things there, at size 0. No list changes its length, and the program needs no `if`.
4. **An object filled in step by step does not compile on Nimony**, where an array that is not there yet is an error. The first version of `buildTown` handed a half-empty town from trade to trade. Now each trade gives back what it made, and the program reads better.

### Whose hand builds the town?

Pietro looked at the first pictures and thought of [Townscaper](https://www.townscapergame.com/), Oskar Stålberg's toy, first released in 2020. It is a good comparison, because it turns this town around. Here a number decides everything, and the reader looks at it from all sides. There the player adds
or removes a block and picks its colour, and the program finds the roofs, gardens and stairs that fit it to its neighbours.

[Tommy Thompson's account](https://www.gamedeveloper.com/game-platforms/how-townscaper-works-a-story-four-games-in-the-making), with an interview of Stålberg, says how. Three ideas from his earlier work come together:

- **The ground is a grid that is not square.** A grid of hexagons is cut into shapes of four sides, those are cut again, and some of the points are moved. So the streets bend, as old streets do.
- **A rule says which pieces may stand beside each other.** The method is called wave function collapse. At first every place could hold any piece, and each piece that is placed rules out others around it, as a number does in a sudoku.
- **A piece is a corner of a building**, not a whole block, so it can be bent to fit a crooked place.

The second idea is array work too. For each place, a row of true and false says which pieces are still possible, and the news of a choice spreads from neighbour to neighbour, as the walk to church did above. Townscaper does it again at every press, so a large town takes
longer to finish its details. And when no piece fits, it leaves the gap and carries on: Stålberg points to steel supports that hang loose.

So the one side quest proposed here is **A town that grows under a finger**.

## Sources

- Chamberlain Fong, [*Analytical Methods for Squaring the Disc*](https://arxiv.org/abs/1509.06344), 2014: Philip Nowell's mapping of 2005, which makes the land round (section 6). Nowell's own post was not read.
- Dirk Helbing, Joachim Keltsch and Péter Molnár, [*Modelling the evolution of human trail systems*](https://arxiv.org/abs/cond-mat/9805158), Nature 388 (1997).
- Tommy Thompson, [*How Townscaper Works: A Story Four Games in the Making*](https://www.gamedeveloper.com/game-platforms/how-townscaper-works-a-story-four-games-in-the-making), Game Developer, 6 April 2022, with an interview of Oskar Stålberg.
- The documentation of [SciPy](https://docs.scipy.org/doc/scipy/), [scikit-learn](https://scikit-learn.org/stable/) and [scikit-image](https://scikit-image.org/), for the pages linked in the text.
- This repository: [Fourier transforms](../fourier-transforms/), [The same random numbers](../the-same-random-numbers/) and [A write that is not lost](../a-write-that-is-not-lost/), whose functions the trades use.
"""

nbAppScript "data/a_town_of_arrays/app.nim"

nbSave
