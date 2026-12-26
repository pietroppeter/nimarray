## devlog: 26 Dec 2026 05:30 side.23 | A picture in few numbers | Any picture is a sum of simple ones, each a column times a row. Move a slider and see how few are enough: for a drawing, for a mosaic, for a plaid, and for noise, which never gets simple.
## kind: side
import std/[strutils, strformat, json, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray, nimarray/draw
import data/a_picture_in_few_numbers/[pictures, parts, check, app]
import data/a_picture_in_few_numbers/draw as greysDrawing

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/heal_a_picture/scene.nim", "The bay, from the post Heal a picture.")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/timing.nim", "The clock of speed.nim, from the post What does a + b * c cost?")
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/browser.cjs", "How measure.sh runs a script in a headless Chromium, from the same post.")

let here = docsDir / "devlog" / "data" / "a_picture_in_few_numbers"
let measured = parseJson(readFile(here / "measured.json"))
for line in readFile(here / "targets.txt").strip.splitLines: doAssert "parts: ok" in line, line

func g(x: float): string = formatFloat(x, ffDecimal, 1)
func ms(x: float): string = (if x < 1.0: formatFloat(x, ffDecimal, 2) else: formatFloat(x, ffDecimal, 1))

# every picture of the post, taken apart once
let
  bayParts = takeApart(bay())
  mosaicParts = takeApart(mosaic())
  plaidParts = takeApart(plaid())
  noiseParts = takeApart(noise())
  noisyParts = takeApart(noisyBay())
  upright = takeApart(bar(0.0))
  turned = takeApart(bar(45.0))
let pixels = rows * columns
let side = rows + columns
proc fromBay(k: int): float = off(noisyParts.first(k), bay())     # how far k parts of the noisy bay are from the clean one
let noisyOff = off(noisyBay(), bay())
var bestK = 1
for k in 1 .. rows:
  if fromBay(k) < fromBay(bestK): bestK = k
let grainWeight = toFloat(max(svdvals(noisyBay() - bay())))

# what the text says of them
doAssert bayParts.enough(5.0) == 14 and mosaicParts.enough(0.05) == 9 and plaidParts.enough(0.05) == 2
doAssert upright.enough(0.05) == 1 and bestK == 5
doAssert toInt(matrixRank(mosaic())) == 9 and toInt(matrixRank(plaid())) == 2 and toInt(matrixRank(noise())) == rows

nbText: &"""
Take a column of {rows} numbers and a row of {columns}. Multiply every number of the one by every number of the other: this is their **outer product** (or tensor product), and it is a picture of
{rows} by {columns} pixels, made of {side} numbers instead of {pixels}. One such picture is very simple. But take five columns and five rows, make five
outer products, and add them up pixel by pixel. You get this:
"""

nbInteractive("sums", firstPanel(), &"""
**Move the slider**, and change the picture with the buttons. Under the sum, the last simple picture that was added, with its column on the left and its row on top, and what
is still missing. In those two, middle grey is zero. nimarray computes all of it in your browser.
""")

nbHowMade """
**1. The pictures** are drawn by nimarray. The bay comes from the post [Heal a picture](../heal-a-picture/). The others are a few lines each:
""" & codeOf("pictures.nim", "mosaic", "plaid", "noise", "noisyBay") & """

**2. Taking one apart** is a call of `svd`, and adding parts up is a matrix product:
""" & codeOf("parts.nim", "Parts", "takeApart", "part", "first", "off") & """

**3. The two small pictures** are the last part, made as strong as a grey can be, and the picture less the sum:
""" & codeOf("draw.nim", "framed", "missingGreys", "partGreys") & """

**4. The pixels** are painted on a canvas by the script, one by one, and as paths of an SVG in the page as it is built.

**References**

- The decomposition: [Singular value decomposition](https://en.wikipedia.org/wiki/Singular_value_decomposition), and nimarray's own, in the post [QR, eigenvalues and singular values](../qr-eigenvalues-and-singular-values/).
- The best known picture shown this way is a photograph of Gene Golub, in Cleve Moler's [*Professor SVD*](https://www.mathworks.com/company/technical-articles/professor-svd.html).
- The random numbers are NumPy's: [The same random numbers](../the-same-random-numbers/).
"""

nbNote(&"""
- **A drawing needs few parts.** Five of {rows} show the bay, and with {bayParts.enough(5.0)} it is within 5 greys of 256.
- **A mosaic ends.** After {mosaicParts.enough(0.05)} parts nothing is missing. A plaid takes {plaidParts.enough(0.05)}.
- **Noise never gets simple.** It takes {noiseParts.enough(5.0)} parts of {rows} to come as close as {bayParts.enough(5.0)} do for the bay.
- **Simple means alike along rows and columns, and not simple to the eye.** A white bar takes {upright.enough(10.0)} part when it is
  upright, and {turned.enough(10.0)} when it is turned by 45 degrees.
- **Fewer parts can be better than all of them.** Of a bay under noise, {bestK} parts are closer to the true bay than the noisy picture itself: {g(fromBay(bestK))} greys away, and not {g(noisyOff)}.
""", nkDone, "What was found")

nbText: """
## A column times a row

The simplest pictures are multiplication tables, which is what an outer product is. nimarray calls it `outer`, as NumPy does. Here is one, with a column of three numbers and a row of four:
"""

nbCode:
  let column = asarray([1, 2, 3])
  let row = asarray([1, 0, 2, 1])
  echo outer(column, row)

nbArray(outer(column, row), "**Every row is the same row**, 1 0 2 1, taken once, twice and three times. And every column is the same column. That is all such a table can do.")

nbText: """
So it cannot draw much. Add a second outer product to it, though, and rows no longer have to be alike:
"""

nbCode:
  let more = outer(asarray([1, 0, 1]), asarray([0, 3, 0, 1]))
  echo outer(column, row) + more
  echo matrixRank(outer(column, row) + more)

nbText: &"""
How many of them a table needs is its **rank**: here 2. No table needs more than its shorter side, because you
can always take its rows one at a time. For our pictures that is {rows}.

The surprise is not that a picture can be written like this. It is that there is a best way to do it, with the parts sorted by how much they matter. That is the
**singular value decomposition**:
"""

nbCode:
  let d = svd(bay(), fullMatrices = false)
  echo shape(d.U), " ", shape(d.S), " ", shape(d.Vh)
  echo round(d.S[0 ..< 8] * 100.0) / 100.0

nbText: &"""
`U` holds the columns, `Vh` the rows, and `S` a weight for each pair, the largest first. All columns and rows have length one, so the weight says how strong a part is. The first weighs
{g(toFloat(bayParts.weights[0]))} and the eighth {g(toFloat(bayParts.weights[7]))}. The slider keeps the first *k* parts:
{codeOf("parts.nim", "first")}

## How to find the first part yourself

What is "the best column times a row"? The one that comes closest to the picture, summing the squares of what is wrong. There is a way to find it that needs no
linear algebra. Start with any row, say all ones. Which column goes best with it? That is a question for each pixel row on its own, and the answer is a weighted mean. Now
keep that column and ask for the best row. And again:

{codeOf("parts.nim", "simplest")}
"""

let truthPart = bayParts.part(0)
proc roundsAway(rounds: int): string =
  let one = simplest(bay(), rounds)
  let x = off(outer(one.column, one.row), truthPart)
  if x < 1e-6: "less than a millionth" else: formatFloat(x, ffDecimal, 4)
nbText: &"""
How far that is from the first part that `svd` gives, in greys of 256: after one round {roundsAway(1)}, after two {roundsAway(2)}, after three {roundsAway(3)}, after
ten {roundsAway(10)}. The second part is the first part of what is then still missing, and so on. That is what the picture *Still missing* is for: each
move of the slider takes out of it the one simple picture that helps most.

You could fear that being greedy costs something: that the best three parts are not the best one, plus the next best, plus the next. They are. No sum of three columns times rows,
chosen in any way, comes closer than the first three of the decomposition. Erhard Schmidt proved it in 1907, and the check at the end of this page
tries to beat him 300 times.

## Four pictures, four speeds
"""

block:
  var list: seq[Panel]
  for (name, p) in [("the bay", bayParts), ("the mosaic", mosaicParts), ("noise", noiseParts)]:
    for k in [1, 5, 14]:
      list.add Panel(g: greys(p.first(k)), words: name & ", " & $k)
  nbSvg(panels(list, 3, "The bay, the mosaic and noise, each with 1, 5 and 14 parts"), &"""**One part, five, fourteen.** One part of the bay knows only that the sky is light and the hills
are dark. Five have the sun and the lighthouse. The mosaic is whole after {mosaicParts.enough(0.05)}. Fourteen parts of noise are a grey cloth.""")

nbHowMade """
Each picture is taken apart once when the page is built, and `first` adds up its first 1, 5 and 14 parts. `panels` puts them side by side:
""" & codeOf("draw.nim", "pixels", "panels") & """

**References**: those of the first figure.
"""

block:
  proc curve(p: Parts): seq[float] =
    for k in 1 .. rows: result.add p.offAfter(k)
  nbSvg(curves([
    Curve(name: "noise", colour: 0, off: curve(noiseParts), nameAt: (30.0, 41.0)),
    Curve(name: "the bay", colour: 1, off: curve(bayParts), nameAt: (8.5, 11.0)),
    Curve(name: "the mosaic", colour: 2, off: curve(mosaicParts), nameAt: (3.2, 31.0))],
    "Line chart: how far the sum is from the picture after 1 to 72 parts. The mosaic falls to nothing at 9, the bay is near nothing at 30, noise falls slowly to the end"),
    "**The mosaic ends, the bay fades, noise resists.** The plaid is not drawn: it would be at zero from its second part.")

type Line = object
  picture: string
  ten, five, one, all: int
proc lineOf(name: string; p: Parts; picture: Array): Line =
  Line(picture: name, ten: p.enough(10.0), five: p.enough(5.0), one: p.enough(1.0), all: toInt(matrixRank(picture)))
let lines = @[lineOf("a plaid", plaidParts, plaid()), lineOf("a mosaic", mosaicParts, mosaic()), lineOf("a drawing", bayParts, bay()),
              lineOf("a noisy drawing", noisyParts, noisyBay()), lineOf("noise", noiseParts, noise())]
let sizes = tabella(lines):
  colsLabel {"picture": "picture", "ten": "within 10 greys", "five": "within 5", "one": "within 1", "all": "nothing missing"}
  optCssTheme()
nbTable sizes

nbText: &"""
How many parts it takes to come that close, out of {rows}. "Greys" are the root of the mean of the squares of what is wrong, on a scale where white is 255.

**The plaid** is the purest case. A woven cloth *is* a column and a row: each pixel shows the thread that goes down and the one that goes across. Half of one plus half of the other
is two parts, whatever the pattern of the threads.

**The mosaic** has many tiles and few *different rows* of tiles. A row that comes back costs nothing the second time, only a number in the column that says how much of it.

**The bay** has no two rows alike, but neighbours are similar. The sky needs almost nothing. The late parts are spent on the edge of the sun and on the slopes of the hills.

**Noise** has no row that says anything about another. Each part it gives up is about as large as the next, so there is no good place to stop.

### What it saves

A part costs {side} numbers. The bay in {bayParts.enough(5.0)} parts is {bayParts.enough(5.0) * side} numbers for {pixels} pixels, a third. From {pixels div side + 1} parts on it costs more
than the pixels, and for noise that comes long before the picture does. It is also a poor deal in bytes: a pixel fits in one, and
a number of a column wants more. Cleve Moler, who wrote the first MATLAB, showed a photograph of Gene Golub, who found out how to compute all this, with 12, 50 and 120 parts of 598. He added that it is "not a particularly
effective image compression technique", and that his friends in image processing call it "image degradation".

What it is good for is the other thing it does: it says how much there is in a table.

## Turn it, and it is no longer simple

A white bar on black is as simple as a picture gets. Upright, it is one column times one row. Now turn it:
"""

nbInteractive("turn", firstTurn(), &"""
**The same bar, turned.** One degree changes nothing, because the pixels are too coarse to show it. At 10 degrees it takes {takeApart(bar(10.0)).enough(near)} parts, and
at 45 it takes {turned.enough(near)}. Then it gets easier again, and at 90 it is one part.
""")

nbHowMade """
The bar is a question asked of each pixel, how far it is from the middle along the bar and beside it, with the two directions turned by an angle:
""" & codeOf("pictures.nim", "bar") & """

Every move of the slider draws the bar, takes it apart with `svd`, counts the parts and adds up the first five:
""" & codeOf("parts.nim", "offAfter", "enough") & """

**References**: the turn is a [rotation matrix](https://en.wikipedia.org/wiki/Rotation_matrix); the rest is as in the first figure.
"""

let slanted = block:
  let y = expandDims(arange(rows), 1) + 0.0
  let x = arange(columns) + 0.0
  0.5 + 0.5 * sin((x + y) / 5.0)
let sharp = where(slanted > 0.5, 1.0, 0.0)
doAssert toInt(matrixRank(slanted)) == 3

nbText: &"""
A part can only say the same thing along a whole row and a whole column. An edge that runs across both has to be built like a staircase, from many upright pieces that cancel each other
where they are not wanted. You can see them in the bar's five parts, as ghosts that reach out to the sides.

It is not the slant alone. It is the slant and the sharp edge together:
"""

nbSvg(panels([Panel(g: greys(slanted), words: "smooth: " & $toInt(matrixRank(slanted)) & " parts"),
              Panel(g: greys(sharp), words: "sharp: " & $toInt(matrixRank(sharp)) & " parts"),
              Panel(g: greys(takeApart(sharp).first(3)), words: "sharp, in 3 parts")], 3,
             "Slanted waves, smooth and sharp, and the sharp ones in three parts"),
  &"""**The same slanted waves, smooth and sharp.** A smooth wave across the picture needs only three parts, because sin(*a* + *b*) is sin *a* cos *b* + cos *a* sin *b*: two products, and one
more for the grey they stand on. With sharp edges the same waves need {toInt(matrixRank(sharp))}, and {takeApart(sharp).enough(10.0)} to come within 10 greys.""")

nbHowMade """
Two lines of nimarray, and the sharp waves are a question asked of the smooth ones:
""" & "```nim\nlet slanted = 0.5 + 0.5 * sin((x + y) / 5.0)      # y is a column, x a row\nlet sharp = where(slanted > 0.5, 1.0, 0.0)\n```\n" & """

**References**: [the sine of a sum](https://en.wikipedia.org/wiki/List_of_trigonometric_identities#Angle_sum_and_difference_identities). The pictures are drawn as those above.
"""

nbText: &"""
That is why a photograph is stored another way: cut in small squares, and each square written with waves that are ready made. That is the side quest *A photograph, eight by eight*, still to come.

## Fewer is better, sometimes

Choose *a noisy drawing* in the first figure, and move the slider slowly. The picture gets better up to {bestK} parts, and then worse. "Off by" is measured there from the bay
*before* the noise was added, which `svd` never saw.
"""

nbSvg(panels([Panel(g: greys(noisyBay()), words: "all 72: off by " & g(noisyOff)), Panel(g: greys(noisyParts.first(bestK)), words: $bestK & " parts: off by " & g(fromBay(bestK))),
              Panel(g: greys(noisyParts.first(20)), words: "20 parts: off by " & g(fromBay(20)))], 3,
             "The noisy bay whole, in five parts and in twenty"),
  &"**Half of the error is gone**, and with it the finer things of the bay: {bestK} parts of the clean one are already off by {g(bayParts.offAfter(bestK))}.")

nbHowMade """
The noise is a number from a bell curve for each pixel, with a spread of 0.15 where white is 1. It is added to the bay, and pixels brighter than white or darker than black are shown as white and black:
""" & codeOf("pictures.nim", "noisyBay") & """

**References**: the way to draw, as in the first figure; the noise is NumPy's `standard_normal`.
"""

nbText: &"""
The reason is in the two speeds above. The bay puts most of itself in a few heavy parts. Noise has no favourites, and spreads evenly over all {rows}. So the first parts are mostly bay, and
the rest mostly noise. The weights show where one ends and the other begins:
"""

block:
  var weights: seq[float]
  for k in 1 ..< 20: weights.add toFloat(noisyParts.weights[k])
  nbSvg(weightsChart(weights, grainWeight, bestK, "Dot chart: the weights of parts 2 to 20 of the noisy bay. Parts 2 to 5 stand well above the most that noise alone weighs; the others lie on a slow slope at that line and under it"),
    &"""**Four parts stand out, and the rest lie on a slope.** The line is the weight of the heaviest part of the noise alone, {formatFloat(grainWeight, ffDecimal, 2)}. The first part of the picture weighs {g(toFloat(noisyParts.weights[0]))}
and is off the chart. The sixth, at {formatFloat(toFloat(noisyParts.weights[5]), ffDecimal, 2)}, is barely above the line, and does more harm than good.""")

nbText: &"""
Here we know the noise, because we made it. When you do not, its line can still be known: the heaviest part of a table of *m* by *n* random numbers with a spread σ weighs about σ(√*m* + √*n*), which for this
one is {formatFloat(grain * (sqrt(float(rows)) + sqrt(float(columns))), ffDecimal, 2)}. It comes from a law that Marchenko and Pastur published in 1967.

This is the same picture that people who work with data look at, with other things in the rows and columns: people and the films they liked, documents and their words, days and
prices. Few parts stand out, and they are what the table is about.

## Who found it

The dates below are from G. W. Stewart's *On the Early History of the Singular Value Decomposition*, of 1993, a fine story, dedicated to Gene Golub on his fifteenth birthday (he was born
on a 29th of February).

| Who, when | What |
| --- | --- |
| Eugenio Beltrami, 1873 | The first to publish it, in a journal for the students of Italian universities, to make them familiar with this kind of algebra. |
| Camille Jordan, 1874 | Found it on his own, and asked first for the largest value and its pair. |
| James Joseph Sylvester, 1889 | Found it again, in a footnote and two papers. He called the weights *canonical multipliers*. |
| Erhard Schmidt, 1907 | Found it for functions in place of tables, and **proved that the first *k* parts are the best**. Stewart calls that the crowning glory of his work. |
| Carl Eckart and Gale Young, 1936 | Found the same theorem again, for tables, and it is often called by their names; Stewart says incorrectly. |
| Gene Golub and William Kahan, 1965 | The first good way to compute it. Golub and Christian Reinsch published a variant in 1970; Moler calls it still the one we use today. |

Eckart and Young did not think of pictures. Their paper is in a journal of psychology. Their table has a row for each test and a column for each person who took it, and the idea
of the time was that a few abilities explain all the scores: a table close to one of low rank. They warn that the numerical work "may be prohibitive".

For pictures, Harry Andrews and Claude Patterson of the University of Southern California tried it in 1976, on two images, one of them a baboon. They sent the columns, the rows and the weights in place
of the pixels, and report 1 to 2.5 bits for each pixel.

## What was checked, and what was not

The check runs again when this page is built:
"""

nbCode:
  echo checkParts()

let (onC, inBrowser) = (measured["ways"][0], measured["ways"][1])
nbText: &"""
- For six pictures, the parts add up to the picture within 1e-12, and what is missing after some of them is what the weights left out say.
- The weights of the mosaic, of the noise and of the turned bar are NumPy's, within 1e-12. So is the sum of five parts of the noise.
- 300 other sums of three parts, some very close to the best and some far, all came out worse. That is a test and not a proof; the proof is Schmidt's.
- The check passes on Nim, with `nim js` and on Nimony.
- Taking the bay apart takes {ms(onC["apart"].getFloat)} ms on C and {ms(inBrowser["apart"].getFloat)} in a browser, and adding ten parts up {ms(onC["sum"].getFloat)} and {ms(inBrowser["sum"].getFloat)}: measured once, on {measured["machine"].getStr}. A phone is slower, and was not measured.
- All pictures are drawn, none is a photograph. The one of Golub is described from Moler's article. The best number of parts of the noisy bay was found by looking at the clean one, and holds for this noise and this bay.

## What this taught nimarray

Nothing changes in `src/`. This is the first post to use `svd` since the one that built it, and no line of it had to be written around something:

1. **`svd(x).U`, `.S`, `.Vh` read well in use.** They are the letters of the formula, and `d.U * d.S` weighs the columns by broadcasting. It is evidence for [decision 0097](../../decisions/), which waits for Pietro.
2. **The free sign does not show** ([decision 0092](../../decisions/)). A column and its row may both change sign, and then the two strips beside a part swap light and dark. The part itself, their product, does not.
3. **A decomposition is fast enough to follow a finger** at this size, in plain Nim compiled to JavaScript: the second figure computes one at each move of its slider.
4. **A slider** is now something a page can have: `app-slide` in the theme, with − and + beside it for a thumb.

Three side quests are proposed:

- **The street without the people.** Lay each frame of a film out as one row of a table. What stands still is alike in every row, so it is the first part; what is still missing is whoever walks by.
- **Every digit from a few strokes.** The handwritten digits that the logistic regression learnt from, 64 pixels each, as sums of a few shared pictures. Which ones they are, and how few still tell a 3 from an 8.
- **Guess the pixels that are missing.** The bay with half its pixels lost, filled by asking for few parts instead of smooth neighbours: the idea behind guessing which film you will like. Against the healing of [Heal a picture](../heal-a-picture/), on the same holes.

## Sources

- G. W. Stewart, [*On the Early History of the Singular Value Decomposition*](https://jontalle.web.engr.illinois.edu/Public/Steward-SVD-History.93.pdf), SIAM Review 35(4), 1993, pages 551 to 566. The papers of Beltrami, Jordan, Sylvester and Schmidt were
  not read: what is said of them is from here.
- Carl Eckart and Gale Young, [*The Approximation of One Matrix by Another of Lower Rank*](https://ccrma.stanford.edu/~dattorro/eckart&young.1936.pdf), Psychometrika 1(3), 1936, pages 211 to 218, quoted.
- Cleve Moler, [*Professor SVD*](https://www.mathworks.com/company/technical-articles/professor-svd.html), quoted, for the photograph of Gene Golub, and for Golub, Kahan and Reinsch.
- Harry C. Andrews and Claude L. Patterson, [*Singular Value Decomposition (SVD) Image Coding*](https://doi.org/10.1109/TCOM.1976.1093309), IEEE Transactions on Communications 24(4), 1976, pages 425 to 432. Only its abstract was read.
- Wikipedia, [*Marchenko–Pastur distribution*](https://en.wikipedia.org/wiki/Marchenko%E2%80%93Pastur_distribution), for the weight of noise.
- NumPy 2.5.5, asked for the weights of three pictures (`oracle.py`).
- This repository: [The plan for linear algebra](../the-plan-for-linear-algebra/), which proposed this quest, [QR, eigenvalues and singular values](../qr-eigenvalues-and-singular-values/), which built `svd`, and
  [When are two decompositions the same?](../when-two-decompositions-are-the-same/), for the signs.
"""

nbAppScript "data/a_picture_in_few_numbers/app.nim"

nbSave
