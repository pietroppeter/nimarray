## devlog: 26 Dec 2026 05:30 side.21 | A planet lost, and found with least squares | In 1801 a new planet was followed for six weeks and lost behind the sun. The nineteen sightings of that winter, the orbit that fits them best, and where it says to look in December. Drag a sighting, and the orbit follows.
## kind: side
import std/[strutils, strformat, os, math]
import nimib
import ../blocks
import nimarray
import data/a_planet_lost_and_found/[sightings, orbit, study, pictures, check, app]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "a_planet_lost_and_found"
for line in readFile(here / "targets.txt").strip.splitLines: doAssert "orbit: ok" in line, line
let checked = checkOrbit()
doAssert "orbit: ok" in checked

proc part(first: string): string =
  ## The procedure of orbit.nim that starts with `first`, as a fence.
  let lines = readFile(here / "orbit.nim").splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(first): inc i
  doAssert i < lines.len, "orbit.nim has no line starting with " & first
  var j = i + 1
  while j < lines.len and lines[j].startsWith(" "): inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc f(x: float; digits = 1): string = formatFloat(x, ffDecimal, digits)
proc root(m: Array): float = toFloat(sqrt(mean(m * m)))

# ---- the numbers the text speaks of
let sky = piazzi()
let first = guess(sky)
let best = bestOrbit(sky, first)
let round1 = bestOrbit(sky, first, circle = true)
let gauss = gaussFourth()
let e = elements(best)
let m = missesOf(best, sky)
let (off, offCircle, offGauss) = (offBy(best), offBy(round1), offBy(gauss))
let noise = toFloat(sqrt(sum(m * m) / float(2 * days - 6)))
let (most, circleMost) = (toFloat(max(abs(m))), toFloat(max(abs(missesOf(round1, sky)))))
let modern = withModernSun()
let offModern = offBy(bestOrbit(modern, best))
let doubt = unsure(best, sky, noise)
let flat = unsure(leaning(best, 0.1 - e.lean), sky, noise)
let there = zach()
let (foundLong, foundLat) = (toFloat(there.long[0] % 360.0), toFloat(there.lat[0]))
doAssert abs(off.along) < 1.0 and abs(offCircle.along) > 10.0 and flat > 2.0 * doubt

nbText: """
On the first evening of 1801 Giuseppe Piazzi, in Palermo, saw a small star that was in no catalogue. The next evening it had moved. He followed it
for six weeks, fell ill, and by the time the astronomers of Europe had his numbers it was in the sun's glare. It would come out on the other
side months later, somewhere. Where?

Here are his sightings, and an orbit that nimarray fits to them in your browser:
"""

nbInteractive("planet", firstPanel(), """
**Drag a dot up or down.** The first picture shows how far north or south of the best orbit each sighting is, in seconds of arc: 60″ is a thirtieth of
the full moon. The other two show where the orbit sends you in December, and what it looks like (thick: the six weeks Piazzi saw). Then try *a wild one*, and change *least squares* to *least sizes*.
""")

nbNote(&"""
- **Six weeks were enough.** The best ellipse passes {f(root(m))}″ from Piazzi's numbers on average, and ten months later it is {f(abs(off.along))}° from the place where the planet was
  found: less than two full moons. The best circle is {f(abs(offCircle.along))}° off.
- **Gauss's own ellipse did better.** The one printed in December 1801, put in the same code, is {f(abs(offGauss.along))}° off, and gives the seven places he printed, to about a minute of arc.
- **A small error grows.** Move one dot by 60″ and December can move by degrees. That is what a square does: it listens most to who shouts loudest.
- **What Gauss used in 1801 is not in the sources we read** as least squares. They show ellipses through three sightings, then corrected against the rest.
""", nkDone, "What was found")

nbText: """
## The story

A comet, or a planet? It had no haze, and it moved slowly and evenly. If it was a planet, it was the one people had been waiting for: the distances of
the planets from the sun seemed to follow a rule, Bode's, with an empty place at 2.8 times the distance of the earth. Piazzi named his Ceres Ferdinandea.

In September 1801 Franz Xaver von Zach printed all the sightings in his journal, the *Monatliche Correspondenz*. In
autumn everyone looked. The journal gave places to look at, from circles and from an ellipse of Burckhardt's, and nothing was there.

In December it printed the numbers of "Dr. Gauss in Braunschweig", who was 24. They sent the astronomers 6 to 7 degrees farther east than all the others. Not everybody was persuaded. On 1 January
1802 old Lalande still wrote to Zach that a small arc fits any curve, and that the least error is enough to bend the orbit one way or another. A fair objection, and we can test it below.

Zach had by then seen it. On 7 December (an astronomer's day began at noon, so by our clocks it was almost seven in the morning of the 8th) he had noted a faint star he did not know, near the place Gauss gave. Then clouds, for weeks.
Only on the last night of the year was the sky clear enough to be certain: the star was gone from its place. The next night, a year to the day after Piazzi, Wilhelm Olbers found it on his own in Bremen. He wrote that without Gauss's work "I at least would not have looked for it so far
to the east".

## What a sighting says, and what it does not

A telescope gives two angles, and no distance. Each of the nineteen nights is a line from the earth into the sky, with Ceres somewhere on it. Here is
the first night as it was printed: the hour, two angles, the place of the sun, and the logarithm of its distance.
"""

nbCode:
  echo printed()[0, _]

nbFold "The whole table, and where it comes from":
  nbText "It is the table of the *Monatliche Correspondenz*, September 1801, page 280, read from a scan. The machine's reading of the old type is full of wrong digits. Each " &
    "number was settled with the others beside it, as the first lines of the file say. Piazzi found five more nights without a declination, and they are left out.\n\n" &
    codeOf("sightings.nim", "printed")

nbText: &"""
What we want is an **orbit**, and an orbit is six numbers: where the body is at one moment (three numbers) and how fast it goes (three). The sun does the rest. Thirty-eight angles, six
unknowns: more than enough, if the angles were perfect.

Going from an orbit to what is seen is the easy direction. Three hundred years of astronomy fit in one procedure, for many orbits and many days at once:

{part("proc along*")}
The line in the loop is Kepler's equation. A planet hurries near the sun and dawdles far from it, and no formula gives its place at a given time. So the
equation is solved by trying: guess, see how far off it is, correct. Eight times is plenty, for all orbits and days together.

`seenFrom` then takes the earth's place away, and turns the arrow that is left into two angles. It asks for the place where Ceres was when the light left it, some twenty minutes before.

## The orbit that misses least

The way back, from what is seen to the orbit, has no formula either. So: start from some orbit, compare what it says with what Piazzi saw, and change it to miss less. **Miss less**
needs a meaning, for thirty-eight misses at once. Here is Legendre's, from 1805: make the sum of their squares as small as it can be.
"""

nbMath(r"\min_{\text{orbit}} \; \sum_{i=1}^{38} \left(\text{seen}_i - \text{computed}_i\right)^2", "The seen and computed angles are the two of each night.")

nbText: &"""
If the misses changed along straight lines when the orbit changes, one step would do. They nearly do, when the step is small. So each step has three parts. Compute
the misses. Nudge each of the six numbers a little and see how every miss answers, which gives a table of 38 rows and 6 columns. Find the change of the six numbers that removes as much of the
misses as it can. That last part is `pinv`, the pseudoinverse, made of a singular value decomposition that nimarray has had [since yesterday](../qr-eigenvalues-and-singular-values/).

{part("proc slopes*")}
{part("proc bestOrbit*")}
To begin, a circle at Bode's 2.8 through the first sighting and the last. The misses shrink fast:
"""

block:
  var rows = "| steps | a typical miss | off in December |\n|---:|---:|---:|\n"
  for turns in 0 .. 5:
    let o = if turns == 0: first else: bestOrbit(sky, first, turns = turns)
    let r = root(missesOf(o, sky))
    rows.add &"| {turns} | {f(r)}″ | {f(offBy(o).along)}° |\n"
  nbText rows

nbText: &"""
At rest, half the length of the ellipse is {f(e.size, 3)} times the earth's distance, almost Bode's number. SciPy, given the same table and other formulas, finds the same orbit to six decimals.

A circle is an orbit of the same kind with two conditions more. Fitted the same way, it cannot follow the sightings:
"""

block:
  let day = toFloats(sky.day)
  let bent = toFloats(3600.0 * (sightOf(round1, sky).long - sightOf(best, sky).long) * cos(sky.lat * (PI / 180.0)))
  nbSvg(strip(curve(day, bent, "his") & dots(day, toFloats(m)[0 ..< days]), "Sightings on a level line, and the best circle that bends away from them"),
    &"**The circle bends away.** How far east or west of the best ellipse the sightings are (dots), and the best circle (purple), in seconds of arc. The circle misses by up to {wholeNumber(circleMost)}″. The dots by {wholeNumber(most)}″ at most.")

nbHowMade """
**1.** The best ellipse and the best circle, from `bestOrbit`, with `circle = true` for the second: two more misses that nobody saw, which say that the speed is that of a circle.

**2.** For each night, the longitude the circle gives less the one the ellipse gives, and the longitude seen less the ellipse's, both made smaller by the cosine of the latitude, so that they are lengths on the sky.

**3.** The drawing:
""" & codeOf("pictures.nim", "curve", "dots", "strip") & """

**References**

- The sightings: *Monatliche Correspondenz*, September 1801, page 280.
"""

nbText: """
## Where to look in December

Now let ten months go by. This is the sky when Zach looked, east to the left:
"""

let journal = (long: 165.0 + 22.0 / 60.0, lat: 10.0 + 23.0 / 60.0)
doAssert foundLong - journal.long > 8.0
let circleSight = sightOf(round1, there)
let ourSight = sightOf(best, there)
let gaussSight = sightOf(gauss, there)
nbSvg(skyMap([Mark(long: toFloat(circleSight.long[0] % 360.0), lat: toFloat(circleSight.lat[0]), class: "fill-round", name: "our circle", under: false),
    Mark(long: journal.long, lat: journal.lat, class: "fill-seen", name: "the journal's", under: true),
    Mark(long: foundLong, lat: foundLat, class: "fill-found", name: "found here", under: true),
    Mark(long: toFloat(ourSight.long[0] % 360.0), lat: toFloat(ourSight.lat[0]), class: "fill-ours", name: "our ellipse")], "A map of the sky with four places"),
  &"**Circles send you to the wrong place.** The black disc is where the journal's November issue said to look on 7 December, {f(foundLong - journal.long)}° from where Ceres was. The lines are the longitude along the sun's path, and the latitude.")

let cloud = shaken(sky, best, 60)
let spread = toFloat(std(asarray(cloud.long)))
var marks: seq[Mark]
for i in 0 ..< cloud.long.len: marks.add Mark(long: cloud.long[i], lat: cloud.lat[i], class: "fill-round", small: true)
marks.add Mark(long: foundLong, lat: foundLat, class: "fill-found", name: "found here", under: true)
marks.add Mark(long: toFloat(gaussSight.long[0] % 360.0), lat: toFloat(gaussSight.lat[0]), class: "fill-his", name: "Gauss")
marks.add Mark(long: toFloat(ourSight.long[0] % 360.0), lat: toFloat(ourSight.lat[0]), class: "fill-ours", name: "ours")

nbText: &"""
Is {f(off.along)}° much? The sightings have errors of about {f(noise)}″. Had they fallen another way, the orbit would be another. So make sixty other winters: the best orbit, plus errors of
that size from nimarray's random numbers, fitted again each time.
"""
nbSvg(skyMap(marks, "A closer map: sixty small dots in a row, with the place found, Gauss's and ours", nearPart),
  &"**Sixty other winters.** A closer look at the same sky. Each small dot is where we would have looked, had Piazzi's errors fallen another way. They lie along a line: the sightings know the latitude well, and the longitude to about {f(spread, 2)}°.")

nbHowMade """
**1.** The misses of the best orbit give the size of one error. `standardNormal` draws thirty-eight errors of that size for each winter:
""" & codeOf("study.nim", "shaken") & """

**2.** The map, in longitude and latitude, and its discs:
""" & codeOf("pictures.nim", "skyMarks", "skyFrame", "skyMap") & """

**References**

- The place where it was found: Zach's sighting of 7 December, *Monatliche Correspondenz*, February 1802. He measured the longitude's angle and only estimated the other.
- The black disc of the map before this one: the same journal, November 1801, page 581.
- Making new data from a fit and fitting it again is the [parametric bootstrap](https://en.wikipedia.org/wiki/Bootstrapping_(statistics)).
"""

nbText: &"""
The place found is {f(abs(off.along) / doubt)} times the usual spread away from ours, so Piazzi's errors alone are a poor excuse. The sun has a part in it. Every sighting is read from the earth, and the earth's place is the sun's, turned around.
With the sun from a modern formula, in place of the tables of 1801, the same fit is {f(abs(offModern.along), 2)}° off. We also leave out the nodding of the earth's axis, the few thousand kilometres between
Palermo and the middle of the earth, and the pull of the other planets.

Gauss was good, and a bit lucky. He made a fifth ellipse from better numbers, and that one was farther off, on the other side.

## Was Lalande right?

He had said that the least error would bend the orbit. The dots above say how much: a few seconds of arc in winter, a third of a degree in December. Gauss had an answer ready, in a letter Zach printed. What saves us, he
said, is that the orbit **leans**. If it lay in the plane of the earth's, everything would be seen on one line, half of the thirty-eight angles would say nothing, and the uncertainty could be enormous.

We can lean it. Take the best orbit, turn it about the line where it crosses the earth's, and ask how unsure December is with the same nights and the same errors:
"""

block:
  var rows = "| the orbit leans by | December is unsure by |\n|---:|---:|\n"
  for lean in [0.1, 2.0, 5.0, e.lean, 20.0, 30.0]:
    rows.add &"| {f(lean)}°" & (if lean == e.lean: " (Ceres)" else: "") & &" | {f(unsure(leaning(best, lean - e.lean), sky, noise), 2)}° |\n"
  nbText rows

nbText: &"""
He was right about the direction: without the lean, we would be {f(flat / doubt)} times as unsure. With all nineteen nights it is no disaster. Gauss was speaking of an orbit through three.

## One wild sighting

Suppose the last night had gone wrong: a cloud, a tired eye, a 3 read as a 5. Press *a wild one* above, or look at this:
"""

const wilds = [0.0, 10.0, 20.0, 40.0, 60.0, 120.0, 200.0, 300.0, 400.0, 500.0, 600.0]
var bySquares, bySizes: seq[float]
for w in wilds:
  bySquares.add abs(offBy(bestOrbit(withWild(sky, w), best, turns = 30)).along)
  bySizes.add abs(offBy(bestOrbit(withWild(sky, w), best, sizes)).along)
doAssert abs(bySizes[^1] - bySizes[4]) < 0.01 and bySquares[^1] > 15.0
nbSvg(wildChart(@wilds, bySquares, bySizes, "Two lines: least squares goes up with the error, least sizes stays low"),
  &"**What a square does to an error.** Across, how far wrong the last latitude is. Up, how far off December is. At 120″ least squares is {f(bySquares[5])}° off. Least sizes is {f(bySizes[5])}° off, there and ever after.")

nbHowMade """
**1.** The last latitude is moved north by so many seconds, and both rules start from the best orbit of the true sightings:
""" & codeOf("study.nim", "withWild", "offBy") & """

**2.** Least sizes is computed by least squares again and again. A square divided by its own root is a size, so each miss is weighted by one over the root of its size in the round before. The code is in `bestOrbit`, above.

**3.** The drawing:
""" & codeOf("pictures.nim", "wildChart") & """

**References**

- Gauss, *Theoria motus* (1809), section 186, on both rules.
- [Iteratively reweighted least squares](https://en.wikipedia.org/wiki/Iteratively_reweighted_least_squares).
"""

let plain = bestOrbit(sky, best, sizes)
let met = toInt(sum(asarray(abs(missesOf(plain, sky)) < 0.05, dtInt64)))
doAssert met == 6
nbText: &"""
A miss of 100″ counts a hundred times as much as a miss of 10″, not ten times. So the orbit bends towards the wild sighting, and leaves the good ones a bit worse off, all of them.

*Least sizes* adds up the misses as they are, without squares. That rule is older: Boscovich's, which Laplace used too. Gauss knew exactly what it does. Such a solution, he wrote, meets as many of the angles perfectly
as there are unknowns, and the others only help to choose which. Six unknowns. Of our thirty-eight angles, the rule meets {met} to within a twentieth of a second, and misses the rest. That is why it stays calm: once a sighting is on the wrong
side, how far wrong no longer matters.

Why square, then? Gauss's reason in 1809 was partly that any other power leads "into the most complicated calculations". He was right about that: here one least squares fit takes a handful of steps, and least sizes takes dozens. And when the errors are ordinary ones, it is the better judge.

## What did Gauss really do?

The story is often told as the first triumph of least squares. This is what the pages say.

- The *Monatliche Correspondenz* of December 1801 tells how he worked. He took three nights, 2 and 22 January and 11 February, and put an ellipse through them "by a method of his own". Then he compared it with all the others, saw that the misses had a pattern, and corrected. The fourth ellipse is the one above. Squares are not mentioned.
- In 1805 Adrien-Marie Legendre printed the rule, with its name, for the orbits of comets. It puts among the errors, he says, "a sort of equilibrium" that keeps the extremes from having their way.
- In 1809 Gauss published his book, and wrote that he had used "our principle" since 1795. In the preface he adds that hardly a trace of resemblance remains between the way he first computed Ceres and the one in the book.

So a quarrel about who was first followed, and historians still discuss it. We can only say that these pages neither show least squares in the work of 1801 nor exclude it.

{part("proc fromElements*")}
That is how we can put his printed ellipse into our code: size, eccentricity, three angles and a date in, six numbers out. For seven nights of that winter it gives the places he printed, all within 1.5 minutes of arc. The build of this page checks it.

## What this taught nimarray

- **Many orbits at once did away with a derivative.** Twelve nudged orbits are one array with a row each, and one call gives all the slopes. The price is in the shapes: {readFile(here / "orbit.nim").count("expandDims(")} calls of `expandDims` in `orbit.nim`, to say which axis is the orbits, which the nights and which the three directions.
- **A number is welcome in some functions and not in others.** `x % 360.0`, `maximum(x, 0.01)` and `atan2(x, 1.0)` compile. `remainder(x, 360.0)` does not, though it is the same function as `%`. Filed on the [roadmap](../../roadmap/) as a small step, *A number in every function of two arrays*.
- **`pinv` stands in for `lstsq`.** `pinv(A) ∙ b` reads well and was right every time here. A `lstsq` is planned already, in the step on what lies beyond the standard, and this page is a test for it: the same orbit must come out.
- **One text, three targets.** The orbit is the same from Nim, Nimony and JavaScript, and a backend that records gives the same misses to the last bit. Nimony refused two procedures that filled `result` inside a loop, a known difference.

What could come next, in the same spirit:

- **The pull of Jupiter.** Our ellipse is alone with the sun. Let nine bodies pull each other, step by step, and see how fast Ceres leaves its ellipse.
- **How wrong is a satellite?** The same least squares in your pocket: a receiver hears a few satellites and works out where it is, and the time as well.
- **A line that forgives.** One wild point, and rules between the square and the size (Huber's and others): drag the point and watch when each rule lets go.

## Sources

- Franz Xaver von Zach, editor, *[Monatliche Correspondenz](https://archive.org/details/bub_gb_MZwAAAAAMAAJ)*, volume IV, 1801: the sightings (September, page 280), the places to look at (November, page 581), Gauss's ellipses (December, pages 638 to 649).
- The same, *[volume V](https://archive.org/details/bub_gb_x3EEAAAAQAAJ)*, 1802: how Ceres was found again, with the letters of Lalande, Gauss and Olbers (February, from page 170).
- Giuseppe Piazzi, *Della scoperta del nuovo pianeta Cerere Ferdinandea*, Palermo, 1802: his own account.
- Carl Friedrich Gauss, *[Theory of the Motion of the Heavenly Bodies](https://archive.org/details/motionofheavenly00gausrich)*, translated by Charles Henry Davis, 1857: the preface, and sections 175 to 186.
- Adrien-Marie Legendre, *[Nouvelles méthodes pour la détermination des orbites des comètes](https://archive.org/details/nouvellesmthode00legegoog)*, 1805, pages 72 and 73.
- The German, Italian and French were read in machine-made text of the scans, and the translations are ours. What historians wrote since was not read.
"""

nbAppScript "data/a_planet_lost_and_found/app.nim"
nbSave
