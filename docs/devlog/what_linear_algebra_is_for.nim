## devlog: 26 Dec 2026 04:40 research.19 | What linear algebra and Fourier transforms are for | A lost planet, sand on a plate, the web, the tide, the X of a helix: who used them for what, and 27 side quests planned from it.
## kind: research
import std/[strutils, strformat, json, os, math, tables]
import nimib
import nimarray
import ../blocks, ../site
import data/what_linear_algebra_is_for/pictures

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "what_linear_algebra_is_for"
let plan = parseFile(here / "quests.json")
proc ids(key: string): seq[string] =
  for x in plan[key]: result.add x.getStr

# every side quest of the roadmap, by its id
var quest: Table[string, Step]
for s in loadAlong().steps: quest[s.id] = s
for gone in loadGoneQuests(): quest[gone.step.id] = gone.step      # planned here, merged or dropped later
var stepDone: Table[string, bool]
for phase in loadRoadmap():
  for s in phase.steps: stepDone[s.id] = s.status == stDone

let before = ids("before")
let beside = ids("beside")
let pool = ids("pool")
for id in before & beside & pool: doAssert id in quest, id & " is not on the roadmap"
let stillPlanned = block:
  var n = 0
  for id in before:
    if quest[id].status == stPlanned: inc n
  n
let now = stillPlanned + beside.len

proc canStart(id: string): bool =
  for n in quest[id].needs:
    if not stepDone[n]: return false
  true
var ready = 0
for id in beside & pool:
  if canStart(id): inc ready

proc times(x: float): string = (if x == round(x): wholeNumber(x) else: formatFloat(x, ffDecimal, 1))

nbText: &"""
Pietro read [the plan for linear algebra](../the-plan-for-linear-algebra/) and found it short of play: linear algebra and Fourier transforms are full of uses, and of people who did
surprising things with them. So this post looks at what they are for, and plans side quests from it.

- **{before.len} side quests were planned beside the phase. Now there are {now}**, {times(now / before.len)} times as many, and {pool.len} more wait in the pool: {beside.len + pool.len} new ones in all.
  Each has something to look at, and almost all something to move with a finger.
- **{ready} of the new ones can start today**, on the decompositions and `eig`, which are built. The others wait for `solve` or for the Fourier transforms.
- **Five ideas carry nearly all the uses**: the best fit, what vibrates, what settles, a table split in simple parts, and a sum of waves. Each is explained below with the people who found a use for it.
- **What was read is thin, and says so.** The stories below come from summaries found by a web search, and from papers on arXiv. The original papers were not opened. Each side quest
  reads its own sources before it tells their story: it is in its *done when*.

## The best fit

**The idea.** There are more measurements than unknowns, and they disagree a little. Take the answer that makes the sum of the squares of the disagreements smallest. In the library it is a
decomposition away: `pinv`, or `qr`.

| Who, when | What for | The side quest |
| --- | --- | --- |
| Gauss, 1801 | Piazzi followed the new planet Ceres for six weeks, then lost it behind the sun. Gauss said where it would come out, and it did. He published the method in 1809; Legendre had printed it in 1805, and the two quarrelled. | *{quest["side-lost-planet"].title}* |
| Schönemann, 1966; Kabsch, 1976 | The turn that lays one shape on another best is three lines with a singular value decomposition. Psychologists compared tests with it; chemists lay molecules on each other with it. | *{quest["side-snap-back"].title}* |
| Kaczmarz, 1937; Hounsfield, 1971 | A scanner sees sums along lines. Kaczmarz's way of solving many equations, a line at a time, was found again in 1970 for pictures, and a relative of it ran in the first scanner. | *{quest["side-shadows"].title}* (pool) |
| Kalman, 1960; Schmidt | The best guess of where something is, from a model and an instrument that are both a little wrong. Stanley Schmidt at NASA Ames made it the navigation of Apollo. | *{quest["side-follow-the-finger"].title}* (pool) |

## What vibrates

**The idea.** A thing that can shake has a few ways to shake in which every part moves in step. They are the eigenvectors of a table that says how each point pulls on its neighbours, and
the eigenvalues are the pitches. `eigh` finds them.

Here is a square skin, held at its edge, cut in 14 by 14 points. Each point is pulled back by four neighbours:
"""

nbCode:
  const side = 14
  var pull = newSeq[seq[float]](side * side)
  for i in 0 ..< side * side: pull[i] = newSeq[float](side * side)
  for r in 0 ..< side:
    for c in 0 ..< side:
      let i = r * side + c
      pull[i][i] = 4.0
      if r > 0: pull[i][i - side] = -1.0
      if r < side - 1: pull[i][i + side] = -1.0
      if c > 0: pull[i][i - 1] = -1.0
      if c < side - 1: pull[i][i + 1] = -1.0
  let skin = eigh(asarray(pull))
  # the pitch of each way to vibrate, beside the lowest
  let pitch = sqrt(skin.eigenvalues / skin.eigenvalues[0])
  echo round(pitch[0 .. 7] * 1000.0) / 1000.0

proc panelOf(k: int): tuple[label: string; up: seq[bool]] =
  let v = values(skin.eigenvectors[_, k]).f
  # a vector may point either way: turn it so that its largest number is positive
  var largest = 0.0
  for x in v:
    if abs(x) > abs(largest): largest = x
  for x in v: result.up.add x * largest > 0
  result.label = "pitch " & formatFloat(values(pitch[k]).f[0], ffDecimal, 2) & " times the lowest"
let shown = @[0, 3, 5, 11]
var panels: seq[tuple[label: string; up: seq[bool]]]
for k in shown: panels.add panelOf(k)

nbSvg skinPicture(panels, side), "**Four ways a square skin vibrates**, from the " & $(side * side) & " that `eigh` finds. Full tiles move up while the empty ones move down. Between them the skin stays still, and sand strewn on it would gather there."

nbHowMade """
The table and its decomposition are computed on this page, in the code above. Each panel is one column of `skin.eigenvectors`, read as a square, and a tile is full where the number is positive:
""" & codeOf("", "panelOf", "shown") & """

and the drawing is SVG, written as text:
""" & codeOf("pictures.nim", "skinPicture") & """

**References**: a skin held at its edge is the simplest case, and its figures are known in closed form (products of two sines). Chladni's plates are free at the edge and stiff, which takes another table; Gander and Kwok,
*Chladni figures and the Tacoma bridge: motivating PDE eigenvalue problems via vibrating plates* (SIAM Review, 2012) tell that story and compute them. It was found by search and not read.
"""

nbText: &"""
Pitches come in pairs here (the second and the third are the same), because a square can be turned a quarter. Any mix of the two is a way to vibrate too, so the figure of such a pitch is not one figure: it is a family.

| Who, when | What for | The side quest |
| --- | --- | --- |
| Chladni, 1787; Germain, 1816; Ritz, 1909 | Chladni bowed plates strewn with sand and drew the figures. Napoleon's academy offered a prize for the mathematics; Sophie Germain's third entry won it. Ritz computed the figures of a square plate, within a few percent of today's. | *{quest["side-sand-on-a-plate"].title}* |
| Kac, 1966; Gordon, Webb and Wolpert, 1992 | "Can one hear the shape of a drum?" No: two shapes of seven triangles each have all their pitches in common. The area and the length of the edge can be heard. | *{quest["side-two-drums"].title}* |
| Fiedler, 1973; Hall, 1970 | A network vibrates too. Its slowest way to shake says where it is weakest, and two of them draw it. | *{quest["side-cut-in-two"].title}* (pool) |
| Wigner, 1950s; Ginibre, 1965 | The levels of a heavy nucleus were out of reach, so Wigner asked what the eigenvalues of a random table look like. They look alike, whatever the dice. | *{quest["side-random-tables"].title}* (pool) |

## What settles

**The idea.** A table says where things go in one step: from this page to that, from a vowel to a consonant. Apply it again and again and the shares stop changing. Where they stop is an
eigenvector, the one whose eigenvalue is 1. `eig` finds it.

Markov did it by hand in 1913, on the first 20,000 letters of Pushkin's *Eugene Onegin*: how often does a vowel follow a vowel? Here it is on a text of ours, the rules of this
repository (`AGENTS.md`):
"""

let rules = readFile(docsDir / ".." / "AGENTS.md").toLowerAscii

nbCode:
  # how often a vowel (0) or a consonant (1) follows a vowel or a consonant
  var follows = @[@[0.0, 0.0], @[0.0, 0.0]]
  var vowels, letters = 0
  var last = -1
  for ch in rules:
    if ch notin {'a' .. 'z'}: continue
    let kind = if ch in {'a', 'e', 'i', 'o', 'u'}: 0 else: 1
    inc letters
    if kind == 0: inc vowels
    if last >= 0: follows[last][kind] += 1.0
    last = kind
  let counted = asarray(follows)
  let chain = counted / sum(counted, axis = 1, keepdims = true)
  echo round(chain * 1000.0) / 1000.0
  # where the chain settles: the eigenvector of the eigenvalue 1
  let e = eig(chain.T)
  let settled = real(e.eigenvectors[_, argmax(real(e.eigenvalues))])
  echo round(settled / sum(settled) * 1000.0) / 1000.0
  echo round(vowels / letters * 1000.0) / 1000.0, " of ", letters, " letters are vowels"

nbText: &"""
The first row says that after a vowel, a vowel is rare. The chain settles on the share of vowels the text has, which a count confirms: the last two lines agree. Markov's point was that probability can deal with things that depend on what came before, and letters were at hand.

| Who, when | What for | The side quest |
| --- | --- | --- |
| Markov, 1913 | The first chain, counted by hand in a novel in verse. | *{quest["side-onegin"].title}* |
| Brin and Page, 1998 | A walk that follows links at random spends more time on some pages. That share ranked the web. | *{quest["side-ranking-the-web"].title}* |
| Wilkinson, 1963 | Not everything settles. The roots of a polynomial are the eigenvalues of a small table, and one changed coefficient sends half of them off the line. | *{quest["side-roots-that-fly"].title}* |

## A table in simple parts

**The idea.** A singular value decomposition writes any table as a sum of simple ones, each a column times a row, the most important first. Keep the first few and most of the table is there.
The plan already had a quest on it, *{quest["side-few-numbers"].title}*.

| Who, when | What for | The side quest |
| --- | --- | --- |
| Deerwester, Dumais and others, 1990 | A table of words by documents, kept in about 100 parts, puts texts on the same subject near each other, also when they share few words. | *{quest["side-map-of-the-posts"].title}* (pool) |
| Anderson and Feil, 1998 | Not a decomposition, a system: the toy Lights Out is 25 equations where 1 + 1 is 0, and only one start in four has an answer. | *{quest["side-lights-out"].title}* |

## A sum of waves

**The idea.** Anything that repeats is a sum of plain waves, each with a size and a place to start. The Fourier transform finds them; the fast one finds them in little more time than it
takes to read the numbers. The library does not have it yet: it is the step [Fourier transforms](../../roadmap/#phase-4-linear-algebra-and-fourier-transforms) of this phase, and these quests wait for it.

| Who, when | What for | The side quest |
| --- | --- | --- |
| Ptolemy; Fourier, 1807 | Circles riding on circles drew the planets, and can draw anything. | *{quest["side-circles-that-draw"].title}* |
| Kelvin, 1870s; Doodson, 1944 | The tide of a harbour is a few waves with known periods. Machines of wheels and wire added them up, and gave the tables for the landing in Normandy. | *{quest["side-tides"].title}* |
| Gosling and Franklin, 1952 | An X-ray picture shows the sizes of a transform of what the rays crossed. Photo 51 shows an X, and an X means a helix. | *{quest["side-helix-x"].title}* |
| Ahmed, Natarajan and Rao, 1974 | A transform of cosines on squares of 8 by 8 is in every JPEG. | *{quest["side-eight-by-eight"].title}* |
| Oppenheim and Lim, 1981 | The sizes of one picture with the starting places of another give back the other. | *{quest["side-whose-picture"].title}* |
| Schönhage and Strassen, 1971; Harvey and van der Hoeven, 2019 | The digits of a product come out of a transform, so numbers of a million digits are multiplied fast. | *{quest["side-big-product"].title}* |
| Wang, 2003 | A telephone names a song from the peaks of a few seconds of its spectrogram. | *{quest["side-name-that-tune"].title}* |
| Stam, 2001 | A fluid on a square whose edges meet, solved in a page of code. | *{quest["side-stir-it"].title}* |
| Wilbraham, 1848; Gibbs, 1899 | Waves added up to a step always go too far beside it. | *{quest["side-overshoot"].title}* (pool) |
| Wiener, 1940s | A shaken photograph, made sharp again by a careful division. | *{quest["side-steady-hand"].title}* (pool) |
| Voss, 1985 | Noise whose waves get smaller with their pitch is a landscape. | *{quest["side-mountains"].title}* (pool) |
| Lauterbur, 1973, and after | A magnet scanner measures the transform of the picture, a point at a time. | *{quest["side-inside-a-scanner"].title}* (pool) |
| Gauss, about 1805; Cooley and Tukey, 1965 | The fast transform was found many times. Gauss used it to follow two asteroids and did not print it. | *{quest["side-gauss-and-the-fft"].title}* (pool) |

One more for the pool has no name to it: *{quest["side-stripes-away"].title}*, where the reader taps a regular pattern out of a picture.

## The numbers
"""

block:
  var t = "| | Side quests |\n| --- | --- |\n"
  t.add &"| Planned beside the phase by the plan | {before.len} |\n"
  t.add &"| Of those, done since | {before.len - stillPlanned} |\n"
  t.add &"| Added beside the phase by this post | {beside.len} |\n"
  t.add &"| **Planned beside the phase now** | **{now}** ({times(now / before.len)} times the plan's) |\n"
  t.add &"| Added to the pool | {pool.len} |\n"
  t.add &"| New in all | {beside.len + pool.len} |\n"
  t.add &"| Of the new ones, can start today | {ready} |\n"
  t.add &"| Side quests on the roadmap, done and planned | {quest.len} |\n"
  nbText: t

block:
  var t = "| The new side quest | Waits for | What the reader does |\n| --- | --- | --- |\n"
  let moves = {"side-lost-planet": "drags a sighting", "side-sand-on-a-plate": "slides the pitch", "side-two-drums": "plays two drums",
    "side-snap-back": "turns a drawing", "side-ranking-the-web": "adds and removes links", "side-onegin": "has the page write nonsense",
    "side-lights-out": "plays the game", "side-roots-that-fly": "slides one coefficient", "side-circles-that-draw": "draws a line",
    "side-tides": "turns the wheels", "side-helix-x": "draws what the rays cross", "side-eight-by-eight": "slides the quality",
    "side-whose-picture": "slides between two pictures", "side-big-product": "chooses the size", "side-name-that-tune": "adds noise",
    "side-stir-it": "stirs with a finger", "side-map-of-the-posts": "types a word", "side-random-tables": "presses for another table",
    "side-shadows": "chooses the angles", "side-cut-in-two": "changes the network", "side-follow-the-finger": "moves a finger, turns two dials",
    "side-overshoot": "slides the number of waves", "side-steady-hand": "slides noise and caution", "side-mountains": "slides the roughness",
    "side-inside-a-scanner": "chooses what is measured", "side-stripes-away": "taps the pattern away", "side-gauss-and-the-fft": "reads: it is a history"}.toTable
  for id in beside & pool:
    doAssert id in moves, id
    var waits: seq[string]
    for n in quest[id].needs:
      if not stepDone[n]: waits.add "`" & n & "`"
    let where = if id in pool: " (pool)" else: ""
    t.add "| **" & quest[id].title & "**" & where & " | " & (if waits.len == 0: "nothing: can start" else: waits.join(", ")) & " | " & moves[id] & " |\n"
  nbText: t

nbText: """
Each is described on the page [Side quests](../../side-quests/), and placed beside a stretch of the phase on the [roadmap](../../roadmap/#phase-4-linear-algebra-and-fourier-transforms).
A side quest still adds nothing to the library, and never holds up a step: what it needs and the library lacks is a toy in its own folder.

Left out, on purpose: faces as sums of eigenfaces (the well-known sets of faces have licences to read first, and faces are personal), ciphers with matrices, and the many uses that are
a model of scikit-learn, which the step *Two models that stand on a decomposition* covers.
"""

nbNote("""
The two examples run on this page, with the library as it is. Names, years and what each person did were checked against the summaries a web search gave, one search for each story; where two
summaries disagreed (the day Ceres was found again, how many stanzas Markov counted) the post says the less. **Not checked:** the original papers, none of which was opened, and Ritz's year,
Wigner's and Kalman's, which are from memory of the literature. No side quest was tried: that the browser can stir a fluid or follow a finger fast enough is a guess until one is built.
""", nkDone, "What was checked")

nbText: """
## What this changes for nimarray

- The roadmap has 27 more side quests, 16 of them beside the stretches of this phase and 11 in the pool, each with what it waits for.
- A side quest that tells a story reads its sources first: the new ones say so in their *done when*.
- Nothing changes in the library. Two of the quests ask for something it lacks and say it is a toy: elimination modulo two, and a transform of cosines.
- The plan's own table of stretches is as it was written; the roadmap is what is kept up to date.

## Sources

Found by search, and read as summaries only, unless marked.

- Least squares and Ceres: the notes of a course at Oxford and a post of Lancaster University on Gauss; J. Grcar, [How ordinary elimination became Gaussian elimination](https://arxiv.org/abs/0907.2397) (arXiv, its summary read).
- Kabsch, *A solution for the best rotation to relate two sets of vectors*, Acta Crystallographica A32 (1976); Schönemann's solution of 1966 is named in [a paper on arXiv](https://arxiv.org/abs/1804.03528).
- Kaczmarz and the scanners: [Projection methods: an annotated bibliography](https://arxiv.org/abs/1406.6143) (arXiv).
- Kalman's filter and Apollo: NASA Ames, *Math invented for Moon landing helps your flight arrive on time*.
- Chladni, Germain, Ritz: M. Gander and F. Kwok, *Chladni figures and the Tacoma bridge*, SIAM Review 54 (2012); on Germain's prize, [a paper on arXiv](https://arxiv.org/abs/2303.13615).
- The drums: C. Gordon, D. Webb and S. Wolpert, [One cannot hear the shape of a drum](https://arxiv.org/abs/math/9207215), Bulletin of the AMS 27 (1992); M. Kac, *Can one hear the shape of a drum?* (1966).
- Markov: B. Hayes, *First links in the Markov chain*, American Scientist (2013).
- S. Brin and L. Page, *The anatomy of a large-scale hypertextual web search engine* (1998).
- J. H. Wilkinson, *Rounding errors in algebraic processes* (1963), and *The perfidious polynomial* (1984), as told by C. Moler.
- S. Deerwester, S. Dumais, G. Furnas, T. Landauer and R. Harshman, *Indexing by latent semantic analysis*, JASIS 41 (1990).
- M. Anderson and T. Feil, *Turning Lights Out with linear algebra*, Mathematics Magazine 71 (1998).
- Tides: the report of the National Oceanography Centre on tide predicting machines, and accounts of Doodson's predictions of 1944.
- Photo 51: King's College London, *The story behind Photograph 51*; that a helix gives an X is in W. Cochran, F. Crick and V. Vand, Acta Crystallographica 5 (1952), which the search did not find.
- N. Ahmed, T. Natarajan and K. R. Rao, *Discrete cosine transform*, IEEE Transactions on Computers (1974).
- A. Oppenheim and J. Lim, *The importance of phase in signals*, Proceedings of the IEEE 69 (1981).
- D. Harvey and J. van der Hoeven, *Integer multiplication in time O(n log n)* (2019); A. Schönhage and V. Strassen (1971).
- A. Wang, *An industrial-strength audio search algorithm*, ISMIR (2003).
- J. Stam, *A simple fluid solver based on the FFT*, Journal of Graphics Tools 6 (2001).
- Gibbs and Wilbraham: accounts of the history of the Gibbs phenomenon.
- R. Voss, *Random fractal forgeries* (1985).
- M. Heideman, D. Johnson and C. S. Burrus, *Gauss and the history of the fast Fourier transform* (1984).
- Fiedler's and Hall's papers (1973, 1970), Wigner's and Ginibre's (1955, 1965), and the history of magnetic resonance imaging, by their summaries.
"""

nbSave
