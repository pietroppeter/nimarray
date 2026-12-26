## devlog: 26 Dec 2026 05:45 side.20 | Two drums that sound the same | In 1966 Mark Kac asked whether one can hear the shape of a drum. Two shapes answered no in 1992: hit them here, see the proof run on a grid, and meet the membrane in MATLAB's logo.
## kind: side
import std/[json, os, strformat, strutils, math]
import nimib
import nimarray
import ../blocks
import data/two_drums_that_sound_the_same/[drums, pairs, carry, picture, panels, surface, membrane, listen, check]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/audio.nim", "The browser's loudspeaker for an array, from the post A sound as a picture.")
nb.builtWith("docs/devlog/data/a_sound_as_a_picture/loudspeaker.nim", "The loudspeaker itself, from the same post.")

let here = docsDir / "devlog" / "data" / "two_drums_that_sound_the_same"
let fine = parseFile(here / "fine.json")
let measured = parseFile(here / "measured.json")

func f(x: float; digits: int): string = formatFloat(x, ffDecimal, digits)
proc numbers(j: JsonNode): seq[float] =
  for x in j: result.add x.getFloat

let published = numbers(measured["computed"]["lowest"])
let finest = numbers(fine["finest"])

let foldTable = block:
  var t = "| Folded over | Drum A | Drum B |\n|---|---|---|\n"
  for side in 0 .. 2:
    t.add "| side " & "abc"[side]
    for which in 0 .. 1:
      t.add " | "
      for n, pair in sevenFolds[which][side]:
        t.add (if n > 0: ", " else: "") & &"{pair[0] + 1} and {pair[1] + 1}"
    t.add " |\n"
  t

let gridTable = block:
  var t = "| Points in each drum | 1st | 2nd | 3rd | Largest difference between the drums |\n|---:|---:|---:|---:|---:|\n"
  for g in fine["grids"]:
    let low = numbers(g["lowest"])
    let off = g["apart"].getFloat
    doAssert off < 1e-11
    t.add &"| {g[\"points\"].getInt} | {f(low[0], 4)} | {f(low[1], 4)} | {f(low[2], 4)} | " &
      (if g["points"].getInt == 3441: "not asked" else: formatFloat(off, ffScientific, 0).replace(".", "")) & " |\n"
  t & &"| *published, other methods* | {f(published[0], 4)} | {f(published[1], 4)} | {f(published[2], 4)} | |\n"

let measuredTable = block:
  let (m, s) = (measured["microwaves"], measured["films"])
  let (ma, mb, sa, sb) = (numbers(m["a"]), numbers(m["b"]), numbers(s["a"]), numbers(s["b"]))
  var t = "| Tone | On the grid | Microwaves, A | Microwaves, B | Films, A | Films, B |\n|---:|---:|---:|---:|---:|---:|\n"
  for n in [1, 2, 3, 4, 8]:
    t.add &"| {n + 1} | {f(finest[n] / finest[0], 3)} | {f(ma[n] / ma[0], 3)} | {f(mb[n] / mb[0], 3)} | {f(sa[n] / sa[0], 3)} | {f(sb[n] / sb[0], 3)} |\n"
  t

let gridOff = 100 * (finest[0] / published[0] - 1)

let hearing = block:
  let tones = asarray(finest)
  var t = "| From | Area | Edge |\n|---|---:|---:|\n"
  for n in [25, 50, 100]:
    let h = toFloats(heard(tones[0 ..< n]))
    t.add &"| the {n} lowest tones | {f(h[0], 1)} | {f(h[1], 1)} |\n"
  t & &"| *a ruler* | 14 | {f(12 + 6 * sqrt(2.0), 1)} |\n"

let (coarseL, fineL) = (ell(8), ell(16))
let (coarseLow, fineLow) = (toFloat(coarseL.tones[0]), toFloat(fineL.tones[0]))
let tunedL = tuneIt()
let lowestOfLogo = block:       # where the two waves are lowest, when the top is at 160, on MATLAB's floor of 201 by 201 points
  let side = (arange(201) - 100) / 100.0
  let (x, y) = (broadcastTo(side[_, newaxis], [201, 201]).reshape([-1]), broadcastTo(side[newaxis, _], [201, 201]).reshape([-1]))
  let h = where(x > 0 and y < 0, 0.0, heights(tunedL.eigenvalue, tunedL.mix, x, y, 2))
  toFloat(min(h) / max(h)) * 160
let waveTable = block:
  var t = "| Waves | Lowest eigenvalue | How far the edge is from still |\n|---:|---:|---:|\n"
  for n in [1, 2, 4, 6, 8, 10, 12]:
    let e = tuned(n)
    t.add &"| {n} | {f(e, 9)} | {formatFloat(toFloat(looseness(asarray([e]), n)[0]), ffScientific, 0).replace(\".\", \"\")} |\n"
  t
let twelve = tuned(12)

let targets = block:
  var rows: seq[string]
  for line in readFile(here / "targets.txt").strip.splitLines:
    doAssert "and the twins move alike" in line, line
    rows.add "| " & line.split(" | ")[0] & " | the same line |"
  rows.join("\n")

nbNote(&"""
- **No, one cannot hear the shape of a drum.** Two different shapes have all their tones in common. They are at the top of this page, and you can hit them.
- **A grid keeps the secret exactly.** Draw both drums on any grid that fits the triangles, however coarse, and their tones agree to the last digits. The smallest pair has six points each,
  and their tones can be found by hand.
- **The reason fits in a small table of 1 and −1**, and the page checks it in whole numbers.
- **The same tones are not the same sound.** Where you hit decides how loud each tone is. But there is a second pair with one spot on each drum
  where even that agrees: hit there, the two sounds are the same, sample by sample.
- **The area and the length of the edge can be heard.** From 100 tones we hear them within 5%.
- **The logo of MATLAB is a drum too**: an L, almost in its lowest tone. The same calculation draws it, and a better one, also by its author, gives the tone to eight digits from twelve waves.
""", nkDone, "What was found")

nbText: """
## Hit them

Two drums, each a flat skin held still along its edge. **Press one anywhere** to hit it there. The skin moves (purple is up, blue is down, sixty times slower than the sound), and the bars below show
which tones that hit made: those of A point up, those of B point down.
"""

nbInteractive("drums", hitPanel(pairOf("drums"), false), """
**The bars of the two drums always stand at the same places.** Only their heights change, with the drum and with the spot. The first press takes a moment: your browser is tuning the drums.
""")

nbHowMade """
**1. The drums** are tables of numbers, made and decomposed in your browser at the first press. The sections below build them line by line.

**2. The sound.** Each tone is a wave that dies away, a column of samples. The waves are the same for both drums, which is the theorem of this post. Only the strengths belong to the
drum and the spot, so a hit is one matrix product:
""" & codeOf("strike.nim", "waves", "strengths", "hit") & """

The 40 lowest tones are played. The lowest is tuned to 196 hertz, the G string of a violin, and high tones die sooner than low ones. Both are our choices: a drum of the
theory would ring for ever.

**3. The moving skin** is another matrix product, twenty times a second, and each tile takes its colour from its height:
""" & codeOf("strike.nim", "shapeAt") & """

**References**: the pair is the one of C. Gordon, D. Webb and S. Wolpert, *One cannot hear the shape of a drum*, 1992, with the folding rules listed by
O. Giraud and K. Thas, *Hearing shapes of drums*, 2010 (pair 7₃).
"""

nbText: """
## A question of 1966

A string has one lowest tone and its multiples, and you can hear how long it is: press a finger on a guitar string to shorten it, and the note goes up. That is what a note is, a length you can hear.

A skin is richer: it can move in many ways at once, and each way, called a **mode**, has its own pitch. Which pitches, depends on the shape. So a drum
gives a list of numbers, and Mark Kac asked in the *American Mathematical Monthly* whether the list gives back the drum: *Can one hear the shape of a drum?*

He credits others for it. He had heard the problem from Salomon Bochner some ten years before, and when he told it to Lipman Bers, Bers answered at once: "You mean, if you had
perfect pitch could you find the shape of a drum."

Kac did not know the answer. "Personally, I believe that one cannot *hear* the shape," he wrote, "but I may well be wrong and I am not prepared to bet large sums either way." What was known
is that two *sixteen*-dimensional shapes could share their list: John Milnor had shown it in 1964, on one page.

Two flat ones came in 1992. Carolyn Gordon, David Webb and Scott Wolpert found them, and called their announcement *One cannot hear the shape of a drum*.

## Seven triangles, folded

To compute with a drum, a program needs its shape as data. Both drums are made of seven copies of one triangle, half a square, and each copy is the mirror image of the one beside it, as if the paper had been folded there. So a shape
is a short table: for each side of the triangle, which copies are mirror images in it. Here is drum A, fold by fold:
"""

let (A, B) = (sevens(0, 16), sevens(1, 16))

nbSvg folding(A), "Triangle 1 has sides a, b and c. \"1 over c: 5\" means: fold triangle 1 over its side c, and the mirror image is triangle 5. The side it is folded over is thick and blue, and the new triangle is purple. A copy keeps the letters of its sides."

nbText: &"""
Written down, the folds are this table, and it is all the program is told. Drum B is the same triangle with another table:

{foldTable}

The same two drums, side by side:
"""

nbSvg triangles(A, B, ["Drum A", "Drum B"]), "The dashed lines are folds: two triangles that meet at one are mirror images in it. Both drums have the same area, seven triangles, and an edge of the same length. No turning or flipping makes one into the other."

nbHowMade """
The table above, as the program has it. It counts the triangles from 0, and side a comes first:
""" & codeOf("pairs.nim", "sevenFolds") & """

`unfold` starts with one triangle and mirrors its corners until all seven are there. Every place is a pair of whole numbers, so nothing is rounded:
""" & codeOf("drums.nim", "mirrored", "unfold") & """

The picture of the folds walks through the triangles in the same order:
""" & codeOf("picture.nim", "folding") & """

**References**: O. Giraud and K. Thas, *Hearing shapes of drums*, 2010, appendix A. P. Buser, J. Conway, P. Doyle and K.-D. Semmler, *Some planar isospectral domains*, 1994.
"""

nbText: """
## A drum as a table

To compute with a skin, keep only some of its points, on a grid, each joined to its neighbours. A point that is higher than its neighbours is pulled down by them, and the pull is

> 4 times its own height, minus the heights of its four neighbours.

A point on the edge does not move, so it counts as height 0. Write this for every point and you have a table: 4 on the diagonal, −1 for each pair of neighbours, and 0 everywhere else.

A mode is a shape that the table only makes larger or smaller: every point is pulled in proportion to its own height, so all of them swing together, at one pitch. Such a shape is an
**eigenvector** of the table and the factor is its **eigenvalue**. The pitch is the square root of the eigenvalue. (Kac used the eigenvalues themselves as the list, and so do the tables below.)

Finding the points inside the drum is work for masks, and the table is a comparison of every point with every other:
""" & codeOf("drums.nim", "inside", "table") & """

`cut` is for a grid that comes later; on this one it is always 0. Here is the coarsest grid on which the two drums have anything to move. Six points each:
"""

let (tinyA, tinyB) = (sevens(0, 2), sevens(1, 2))

nbSvg netting(tinyA, tinyB, ["Drum A", "Drum B"]), "The smallest pair. Blue points can move, and a thick line joins two that pull each other. In A one point has three neighbours and there is a pair beside it. In B five points stand in a line and one is alone."

nbCode:
  echo tinyA.table
  echo tinyB.table
  echo round(tinyA.tones * 1e6) / 1e6
  echo round(tinyB.tones * 1e6) / 1e6

nbText: """
Two different tables and one list: 4 − √3, 3, 4, 4, 5, 4 + √3. Nothing here is approximate. These six-point toys are already two different things that sound the same.

## How close does a grid get?

There are two questions in one. How close are the two drums to *each other*? And how close is the grid to a *real* skin?

""" & gridTable & &"""

**To each other: exactly, on every grid.** The last column is rounding, some units in the twelfth digit or beyond. T. Wu, D. Sprung and J. Martorell noticed the same in 1995 with a grid of their own, and the review by Giraud and Thas says why
it had to be so. We come to it in the next section.

**To a real skin: slowly.** With 3441 points the lowest eigenvalue is still {f(gridOff, 2)}% too high. The two drums have corners that point inwards, and near such a corner the skin is so steep
that a grid of equal squares cannot follow it. The published values come from Timo Betcke and Lloyd N. Trefethen (2005), who describe the skin around those corners with waves instead of points. We do the same for a simpler shape further
down.

People have measured the pair as well. In 1994 S. Sridhar and A. Kudrolli built it as two flat metal boxes and sent microwaves in, which obey the same equation. In 1999 C. Even and P. Pieranski stretched films a few
hundred nanometres thin over two holes of these shapes, and moved them with an electric field. The eigenvalues, counted in units of the lowest:

{measuredTable}
The boxes agree with each other within 0.2%, the films within about 1%.

## Why they agree

The proof can be done with paper and scissors. Take any mode of drum A and cut it along its folds, into seven pieces. Now build a movement for drum B: in each of its triangles, lay **three** of
the pieces on top of each other, some of them upside down, and add their heights.
"""

let recipe = signs(sevenFolds[0], sevenFolds[1], 7, 1)

nbSvg sums(B, "Drum B, made of pieces of drum A", recipe), "What goes where. The numbers are the triangles of drum A in the picture further up, and a minus is a piece upside down. Across every fold the three pieces go on smoothly into the next three. Along the edge they cancel to 0, as they must."

nbText: """
Follow one fold. In the triangle marked 2+3+5, the piece 2 goes on, across one of its sides, into whatever lay beside it in drum A. If that is another piece, this piece must be in the next triangle of B. If it was the edge of A, the piece
goes on as its own mirror image upside down, so the next triangle must have the same piece with a minus. Do this for every piece and every side. The remarkable thing is that it closes: nothing is missing and nothing is asked for twice with
different signs. The computer finds the signs by exactly this walk:
""" & codeOf("carry.nim", "signs") & """

What comes out moves at the same pitch, because each piece did, and it is still along the edge. So it is a mode of drum B. The same works backwards, so no mode is lost, and the two lists are one list. Peter Buser found this way of proving it, called **transplantation**, and
with John Conway, Peter Doyle and Klaus-Dieter Semmler made it a page long.

A grid that is its own mirror image in every fold does not disturb any of these steps. That is why the grid drums agree exactly, and it makes the proof something to run. `carry` writes the recipe for points instead
of triangles, a table of 0, 1 and −1. If it turns every movement of A into one of B, then carrying and then pulling is the same as pulling and then carrying:
"""

nbCode:
  let (a, b) = (sevens(0, 8), sevens(1, 8))
  let C = carry(a, b, signs(sevenFolds[0], sevenFolds[1], 7, 1))
  echo C.shape
  echo all(C ∙ a.table == b.table ∙ C)
  echo matrixRank(astype(C, dtFloat64))

nbText: """
Every number in the second line is whole, so `true` means equal and not nearly equal. The rank says that no movement is lost on the way. Together the three lines prove that these two drums of 189 points have the same tones.

Here are some modes of the finer drums. Under each other are two modes with one pitch:
"""

let (ma, mb) = (A.modes, B.modes)

nbSvg modeSheet(A, B, ma.shapes, mb.shapes, [0, 1, 2, 8], ["A: 1st", "2nd", "3rd", "9th", "B: 1st", "2nd", "3rd", "9th"]), "Purple is up and blue is down. The two lowest modes put the most movement where the drum is widest. The ninth is the odd one: in both drums each triangle moves by itself, up beside down, and all the folds are still."

nbHowMade """
Each picture is one column of the eigenvectors that `eigh` gives for the table of 825 points, a tile for each point and five shades for its height:
""" & codeOf("picture.nim", "moved") & """

**References**: Giraud and Thas show the first, ninth and fifteenth modes, and tell the ninth (a *triangular mode*, with eigenvalue 5π²/4 here).
"""

nbText: &"""
## What can be heard after all

Not the shape, then. But something. In 1910 the physicist Hendrik Lorentz asked in Göttingen for a proof that the number of high tones depends only on the size of a room, not on its shape. Kac passes on the story that David Hilbert predicted he would not live to see it. Hermann
Weyl, who was in the audience, had it in less than two years: **the area can be heard**. In 1954 Åke Pleijel showed that the length of the edge can be heard too.

Kac's way to listen is to let every tone cool like a hot spot, `exp(-eigenvalue * t)`, and add them all up. For a small time `t` the sum is nearly
"""

nbMath(r"\sum_n e^{-\lambda_n t} \;\approx\; \frac{\text{area}}{4\pi t} \;-\; \frac{\text{edge}}{8\sqrt{\pi t}} \;+\; \text{corners}", "The cooling sum of a drum with straight sides. *λ* is an eigenvalue. The last number depends only on the angles of the corners.")

nbText: """
So measure the sum at twenty times and ask which area and which edge fit best. That is a least squares problem, and `pinv` solves it:
""" & codeOf("listen.nim", "heard") & &"""

With the tones of the grid of 3441 points:

{hearing}
A perfect ear would do better with more tones; ours also inherits the grid's error. And the answer is the same for both drums, as it must be: they have equal areas and equal edges. Kac adds a consequence. Of all shapes with a given edge the circle has the
largest area, so a drum that sounds round **is** round: "By pitch alone one can thus determine whether a drum is circular or not!"

## Two drums that really sound the same

You may object that the drums at the top do *not* sound the same. They have the same pitches, but a hit makes some loud and some soft, and on drum B there may be no spot that answers your spot on drum A. Buser, Conway, Doyle and Semmler had the same thought. In 1994
they published a pair with a special spot on each drum, where six triangles meet. In every mode, the two spots swing equally far. They called the drums *homophonic*. These are made of 21 triangles, each half of a triangle with three equal sides:
"""

let (C21, D21) = (twins(0, 3), twins(1, 3))
nbSvg triangles(C21, D21, ["Drum C", "Drum D"], numbers = false), "Drums C and D, and their 21 triangles. Find the point inside each where six dashed lines meet and make a star."

nbInteractive("twins", hitPanel(pairOf("twins"), true), """
**Press *hit C*, then *hit D*.** The squares mark the special spots, and the bars are mirror images. Then press the drums elsewhere, and the sounds part.
""")

nbText: """
Here is the check on small drums, 57 points each. The rows are how far the special spot of each drum moves in its six lowest modes:
"""

nbCode:
  let (c, d) = (twins(0, 2), twins(1, 2))
  let (mc, md) = (c.modes, d.modes)
  echo round(abs(mc.shapes[c.pointAt(c.meeting), 0 .. 5]) * 1e6) / 1e6
  echo round(abs(md.shapes[d.pointAt(d.meeting), 0 .. 5]) * 1e6) / 1e6

nbText: &"""
### The mistake the drums caught

Our first draft of this pair was wrong, and the drums said so. These triangles need a grid with six neighbours for each point, where every other row is shifted by half a step. The two lists of tones came out *nearly* equal: 2.975 and 2.952 for the lowest. For almost any other
calculation one would call that the grid's error and move on. But these two lists must agree to the last digit or something is broken.

What was broken was the edge. On this grid some edges run half way *between* points, and the first draft let two points pull each other straight through them, across a gap where there is no drum. A point beside such an edge has its own mirror image as a neighbour, upside down: it is pulled
by itself. That is `cut` in the table above, one more on the diagonal and no pair.

## The drum in MATLAB's logo

Pietro, who reads these posts first, remembered that a vibration gives the logo of MATLAB. It does. Cleve Moler, who wrote the first MATLAB, tells it in *The MathWorks Logo is an Eigenfunction of the Wave Equation* (2003).

The drum is an L: three squares around a corner. Moler sees a beach towel in the wind, with a picnic basket on one quarter of it. It is one of the simplest shapes whose tones no formula gives, and its inner corner is the same trouble as before. He
says that with a grid of 119,201 points the tones are right to three or four digits. Our small ones agree with him about the trouble. {coarseL.points} points give {f(coarseLow, 3)} for the lowest and {fineL.points} points {f(fineLow, 3)}; the answer is {f(twelve, 3)}.

**The better way** starts at the corner. There are waves that are still along both of its sides by themselves, one for each of 2/3, 4/3, 6/3 ... half turns in the space around it. Each is an exact movement of a skin, but none is still along the *outer* edge. So mix them: choose the pitch and
the amounts until the outer edge is as still as possible. For a given pitch, the best mixture is a question for the singular values. Write how each wave moves each point of the edge as a table. Its smallest singular value says how still the edge can get, and the last row of `Vh` is the mixture.

The lowest mode is the same on both arms of the L, so only waves with that symmetry are needed. Then try 41 pitches, look closer around the best, and repeat. `svdvals` takes the 41 tables as one stack:
""" & codeOf("membrane.nim", "looseness", "tuned") & &"""

{waveTable}
Twelve waves and {2 * (2 * 12 + 4)} points on the edge, and the first eight digits have settled. The grid with {fineL.points} points has not settled the third.

**And the logo?** In Moler's words, "after being so careful to satisfy the boundary conditions, the logo uses only the first two terms in the sum. This artistic license gives the edge of the logo a more interesting, curved shape." Here is the sum, wave by wave, drawn as [MATLAB's own example](https://www.mathworks.com/help/matlab/visualize/creating-the-matlab-logo.html) draws the logo: from the same side and as high,
with the missing square lying flat on the left.
"""

nbInteractive("membrane", membranePanel(tunedL, 2), """
**The L as the logo shows it, in the colours of this site.** Two waves give the curved edge of the logo; each one after them pulls the edge down to rest.
""")

nbHowMade """
The tone and the mixture of eight waves are computed when a button is pressed, and the surface adds up the first few of them:
""" & codeOf("membrane.nim", "mixture", "heights") & """

Each tile of a 20 by 20 floor is drawn at its height, the far ones first so that the near ones cover them, and its colour says how high it is:
""" & codeOf("surface.nim", "surface") & &"""

The height, the side it is seen from and the shape of the box are the numbers of MATLAB's example, which stretches the top to 160 above a floor of 200 by 200 and starts its picture at −53.4. Two of our waves, with the top at 160, go down to
{f(lowestOfLogo, 1).replace("-", "−")}: it is the same surface.

"The first two terms" here are the first two that are the same on both arms. The waves between them have amount 0 in this mode.

**References**: C. Moler, *The MathWorks Logo is an Eigenfunction of the Wave Equation*, 2003. The logo itself belongs to MathWorks and is not shown here: it is in Moler's article, lit from the side. [*Creating the MATLAB Logo*](https://www.mathworks.com/help/matlab/visualize/creating-the-matlab-logo.html), in MATLAB's documentation.
"""

nbText: &"""
## Is it right?

`check.nim` runs again when this page is built:
"""

nbCode:
  echo checkDrums()

nbText: &"""
| target | |
|---|---|
{targets}

- The lowest tones of the pair of 1992 approach the published ones, as the table above shows. The tones of drums C and D have no published value we know of: what was checked is that they agree.
- The tones on several grids were also computed with NumPy and SciPy in a first draft, and are the same. That draft is not kept.
- **Not checked**: the figures were pressed in a desktop Chromium at the size of a phone, and nobody has listened to the drums yet. Their samples were compared, not their charm.

## What this taught nimarray

Nothing changes in `src/`. The decompositions had their first use by a program that is not their test, and they held on the three targets.

1. **A stack of tables in one call was a pleasure.** 41 pitches are 41 tables, and `svdvals` takes them as one array with three axes. So does broadcasting, all the way back to the Bessel functions.
2. **`sqrt(2.0)` does not compile** in a module that imports only nimarray: its `sqrt` is for arrays, and the one for a number is in `std/math`. We fell into it twice in one morning. The two live together without trouble, on both compilers. The
   [User guide](../../guide/) says so now.
3. **A table of a skin is nearly all zeros.** For 825 points it has 680,625 numbers, and at most five in a row are not 0. `eigh` works through all of them and finds all 825 tones, when we wanted a few. SciPy has `eigsh` for this, which only asks what the table does to a
   vector, and that needs no table at all: four slices and a subtraction. It is a good next piece of SciPy, and a side quest below.
4. **An equality is a better test than a tolerance.** The wrong edge gave tones within 1% of the right ones, and only two things that must be equal could show it. It is now in the guidelines of the [Side quests](../../side-quests/).

One side quest is proposed, **The lowest tones of a big drum**: Lanczos' walk finds a few modes without ever writing the table. How large a drum can a browser tune?

## Sources

- Mark Kac, [*Can one hear the shape of a drum?*](https://www.math.ucdavis.edu/~hunter/m207b/kac.pdf), American Mathematical Monthly 73 (1966): the question, Bochner and Bers, the story of Lorentz, Hilbert and Weyl, and the sum.
- Carolyn Gordon, David L. Webb and Scott Wolpert, [*One cannot hear the shape of a drum*](https://arxiv.org/abs/math/9207215), Bulletin of the American Mathematical Society 27 (1992).
- Peter Buser, John Conway, Peter Doyle and Klaus-Dieter Semmler, [*Some planar isospectral domains*](https://arxiv.org/abs/1005.1839), 1994: transplantation, the other pairs, and the homophonic one.
- Olivier Giraud and Koen Thas, [*Hearing shapes of drums: mathematical and physical aspects of isospectrality*](https://arxiv.org/abs/1101.1239), Reviews of Modern Physics 82 (2010): the folding rules, the experiments and the table of their results. What is said here
  of Wu, Sprung and Martorell, of Betcke and Trefethen, of Sridhar and Kudrolli and of Even and Pieranski is from this review; their papers were not read.
- Cleve Moler, [*The MathWorks Logo is an Eigenfunction of the Wave Equation*](https://www.mathworks.com/company/technical-articles/the-mathworks-logo-is-an-eigenfunction-of-the-wave-equation.html), 2003. The view of the drawing is from [*Creating the MATLAB Logo*](https://www.mathworks.com/help/matlab/visualize/creating-the-matlab-logo.html).
- John Milnor's page of 1964 and Åke Pleijel's proof are told after Kac. Not read either: Toby Driscoll, *Eigenmodes of isospectral drums*, SIAM Review 39 (1997), who computed 25 tones of the pair to twelve digits, as the review says.
- This repository: [QR, eigenvalues and singular values](../qr-eigenvalues-and-singular-values/), whose functions this post uses, and [What linear algebra and Fourier transforms are for](../what-linear-algebra-is-for/), which proposed it.
"""

nbAppScript "data/two_drums_that_sound_the_same/app.nim"

nbSave
