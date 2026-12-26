## devlog: 26 Dec 2026 05:30 side.22 | Roots that fly | Twenty roots in a row, and one number changed by less than a billionth of itself: ten of them leave the line. Move the slider and watch. Then keep the same twenty numbers in a table, where nothing moves.
## kind: side
import std/[strutils, strformat, math]
import nimib, tabelline, tabelline/nimib
import ../blocks
import nimarray
import data/roots_that_fly/[roots, starts, expected, plane, check, judged, app]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "roots_that_fly"
for line in readFile(here / "targets.txt").strip.splitLines: doAssert "roots: ok" in line, line

let ones20 = arange(1, 21) * 1.0
let c = coefficients(ones20)
let theChange = pow(2.0, -23)
let flying = flown(oneToTwenty, -theChange)
var left = 0
for i in 0 ..< 20:
  if abs(flying[2 * i + 1]) > 0.1: inc left
doAssert left == 10
let lostAnswer = values(eigvals(companion(c))).f
doAssert abs(lostAnswer[0]) < 1.0 or abs(lostAnswer[0] - 105.0) < 1.0

proc short(x: float; digits = 2): string = formatFloat(x, ffDecimal, digits)
proc tenth(x: float): string =
  ## Two digits that say something, in millionths when the number is small.
  if x >= 0.01: short(x)
  elif x >= 1e-6: short(x * 1e6, (if x >= 1e-5: 0 else: 1)).strip(chars = {'.'}, leading = false) & " millionths"
  else: formatFloat(x * 1e6, ffDecimal, int(ceil(-log10(x * 1e6))) + 1) & " millionths"
proc farFor(start: Start): float = farthest(flown(start, -theChange), startingRoots(start))

nbText: """
A polynomial with the roots 1, 2, 3 and so on up to 20 looks like the easiest one in the world to solve. In front of x¹⁹ it has the number −210. Make that
−210.00000012, and half of the roots are no longer on the line. James Wilkinson, who found this on one of the first computers, called it "the most traumatic
experience in my career as a numerical analyst".
"""

nbInteractive("roots", firstPanel(), """
**Press fly, or move the slider.** Squares: where the twenty roots start. Discs: where they are after the change. Specks: where they passed for smaller changes. Then try the same roots *around zero*, twenty
roots *on a circle*, and the numbers 1 to 20 kept *in a table*.
""")

nbHowMade """
**1. The polynomial** is multiplied out from its roots, one factor at a time, and the change is added to its second coefficient:
""" & codeOf("roots.nim", "coefficients", "nudged") & """

**2. The roots** are the eigenvalues of a small table, explained below:
""" & codeOf("roots.nim", "companion", "balanced", "rootsOf") & """

**3. For each of the 65 places of the slider** this is done once, in your browser, and kept. The specks are the places before the slider's; the change doubles every second place:
""" & codeOf("app.nim", "change", "look", "picture") & """

**4. The marks** are SVG, written as text:
""" & codeOf("plane.nim", "ground", "marks") & """

**References**: Wikipedia, [*Wilkinson's polynomial*](https://en.wikipedia.org/wiki/Wilkinson%27s_polynomial), for the change he made and where the roots go, which the roots here agree with.
"""

let around = farFor(centred)
nbNote(&"""
- **The roots of a polynomial can hang by a thread though they stand far apart.** The first two meet after a change of {meetsUp.by * 1e10:.1f} ten-billionths in a coefficient of 210.
- **It is not the spacing.** The same twenty steps moved to lie around zero hold still: Wilkinson's change moves the farthest by {tenth(around)}, not {short(farFor(oneToTwenty), 1)}.
- **It is not the numbers 1 to 20 either.** Kept in a symmetric table, a change moves none of them by more than itself.
- **nimarray's `eigvals` fails here, silently.** Given the polynomial's table as it is, it answers 105 twice and eighteen zeros. A step that NumPy takes first, *balancing*, is missing. It is now a step of the
  [roadmap](../../roadmap/).
""", nkDone, "What was found")

nbText: """
## Two ways to say the same polynomial

A root of a polynomial is a number that makes it zero. You can write one by its roots, or multiply everything out and keep the coefficients:
"""

nbMath("(x-1)(x-2)(x-3) \\;=\\; x^3 - 6x^2 + 11x - 6", "The same polynomial twice. On the left you can read the roots. On the right you can add it, differentiate it, and usually that is how it comes to you.")

nbText: """
Multiplying out takes three lines. Each factor makes a copy shifted by one place and takes it away, scaled by the root:

""" & codeOf("roots.nim", "coefficients")

nbCode:
  echo coefficients(asarray([1.0, 2.0, 3.0]))
  echo coefficients(arange(1, 21) * 1.0)

nbText: """
The second line is Wilkinson's polynomial. The last coefficient is 20!, every root multiplied together, and one before it is over 13 billion billions.

Going back, from coefficients to roots, is the hard direction. For degree five and more there is no formula, so one has to search.

## Roots are eigenvalues

There is a table that knows the roots. Put the coefficients, with their signs turned, in the first row, and ones just under the diagonal:

""" & codeOf("roots.nim", "companion")

nbCode:
  let small = companion(asarray([1.0, -6.0, 11.0, -6.0]))
  echo small
  let atThree = asarray([9.0, 3.0, 1.0])       # x², x and 1, for x = 3
  echo small ∙ atThree
  echo round(sort(real(eigvals(small))) * 1000.0) / 1000.0

nbText: """
Look at the second answer. The table took (9, 3, 1) and gave (27, 9, 3): three times as much, in the same direction. The ones in the table only move x² and x down a place, and the first row works out x³ from the
polynomial, which is right just when x is a root. So a root is an *eigenvalue*: a number by which the table stretches some arrow without turning it. It is called the *companion* table of the polynomial.

[`eigvals`](../the-eigenvalues-of-any-table/) finds eigenvalues, so it finds roots. Alan Edelman and H. Murakami note that this turns the usual definition around: textbooks define eigenvalues as the roots of a polynomial.
MATLAB's `roots` works this way, and so does NumPy's.

## The change

Wilkinson worked with Alan Turing on the Pilot ACE at the National Physical Laboratory near London. As Lloyd Trefethen tells it, he found in 1950 that trying to compute the roots failed dramatically, even for some polynomials
of low degree. This one, by Robert Corless and Leili Rafiee Sevyeri's account, was meant as a simple test for his program.

The machine kept 30 binary digits of a number. For a number near 210 the first digit it has to drop is worth 2⁻²³, about 0.00000012. His change is that digit, −210 becoming −210 − 2⁻²³: to his machine the two were the same number. To the roots they are not:
"""

nbCode:
  let after = rootsOf(nudged(coefficients(arange(1, 21) * 1.0), 1, -(2.0 ^ asarray(-23.0)).toFloat))
  let shown = after[argsort(real(after))]
  for k in 0 ..< 20:
    let (across, up) = (toFloat(real(shown)[k]), toFloat(imag(shown)[k]))
    if up >= -0.01:                                  # of each pair, the one above the line
      echo formatFloat(across, ffDecimal, 2), (if up > 0.01: "  and " & formatFloat(up, ffDecimal, 2) & " above and below the line" else: "")

nbText: &"""
Up to 7 nothing much. Then five pairs have left the line: ten of the twenty. The equation no longer has twenty real solutions.

They leave in pairs because they have to. The coefficients are real numbers, so a root above the line needs its mirror image below. Two neighbours first run into each other on the line, and only from there can they step off, one up
and one down. Computed with 60 digits, the first pair to meet does so at {meetsDown.at:.2f} when the change is only {meetsDown.by * 1e10:.1f} ten-billionths, and, for a change the other way, at {meetsUp.at:.2f} after {meetsUp.by * 1e10:.1f}.

And the computer you are reading this on? Its numbers have 53 binary digits, which is much better and not enough to forget the matter. Five of the coefficients do not even fit: writing them down changes the worst one by 512. The slider's far left, where nothing should
have moved yet, already shows roots up to {short(max(worst(oneToTwenty), 0.0), 1)} away from where 60 digits put them.

## Why these, and not those

How fast does a root start to move? There is a formula, and it needs only the roots:
"""

nbMath("\\frac{dr}{dc} \\;=\\; -\\,\\frac{r^{19}}{\\prod_{s \\neq r} (r - s)}", "How far the root *r* moves for a small change *c* in front of x¹⁹. Below: the distances from *r* to every other root *s*, multiplied.")

nbText: """
The change adds c·x¹⁹ to the polynomial, which at the root 16 is c times 16¹⁹: a huge push. The steeper the curve is where it crosses zero, the less a push moves the crossing, and the steepness is the product of the distances to all the
other roots. In nimarray all twenty at once are two lines, with every root minus every root in one table:

""" & codeOf("roots.nim", "speeds")

let fast = speeds(ones20, 19)
let calm = speeds(ones20 - 10.5, 19)
let fastest = toFloat(max(abs(fast)))
let which = toInt(argmax(abs(fast))) + 1
nbSvg(speedPicture(toFloats(fast), toFloats(calm)),
  &"**The same distances, and another place.** How far each root moves per unit of change, while the change is small. Each line is a million times the one below. In the row from 1 to 20 the fastest is {which}, at {fastest / 1e9:.1f} billion. The same row around zero never gets past {wholeNumber(toFloat(max(abs(calm))))}.")

nbHowMade """
The numbers are `speeds`, shown above, for the roots 1 to 20 and for the same roots with 10.5 taken away. The drawing is SVG, written as text, on a scale of powers of ten:
""" & codeOf("plane.nim", "speedPicture") & """

**Reference**: the formula is the slope of a root, as in Wikipedia's [*Wilkinson's polynomial*](https://en.wikipedia.org/wiki/Wilkinson%27s_polynomial).
"""

nbText: &"""
The root 1 is safe: 1¹⁹ is 1. The root 20 is pushed by 20¹⁹. Both have the same distances to the others, 1, 2, 3 up to 19.

That suggests a remedy. The push grows with the distance from *zero*, and where zero lies is up to us. Take 10.5 away from every root, and the same row goes from −9.5 to 9.5. The largest push is now 9.5¹⁹, over a million times smaller, and
the distances have not changed. The buttons in the figure try it, and here is Wilkinson's change on five sets of twenty roots:
"""

type Row = object
  what, moved, line: string
let halves = 2.0 ^ (-ones20)
let halvesAfter = values(rootsOf(nudged(coefficients(halves), 1, -theChange))).f
let halvesBefore = toFloats(stack([halves, zeros([20])], axis = 1))
let rows = @[
  Row(what: "1, 2, 3 … 20", moved: tenth(farFor(oneToTwenty)), line: "ten leave it"),
  Row(what: "the same, around zero", moved: tenth(farFor(centred)), line: "all stay"),
  Row(what: "½, ¼, ⅛ … down to a millionth", moved: tenth(farthest(halvesAfter, halvesBefore)), line: "all stay"),
  Row(what: "evenly on a circle around zero", moved: tenth(farFor(circle)), line: "not on a line"),
  Row(what: "1 to 20 in a symmetric table", moved: tenth(farFor(evenly)), line: "all stay")]
let changed = tabella(rows):
  tabHeader("The same change of 0.00000012", "how far the farthest root is from any starting place")
  colsLabel:
    what: "Twenty roots"
    moved: "Farthest"
    line: "The line"
  optCssTheme()
nbTable changed

nbText: """
The third row is Wilkinson's own second example. Its roots crowd together near zero, down to a millionth apart, and he expected trouble. His program had none.

So neither far apart nor close together decides it. Trefethen's rule of thumb: roots near a circle of radius one around zero are safe with powers of x, and roots along a line are not. He goes further, and lists "polynomial root-finding is dangerous" among
six myths. The danger is in the powers of x, which all look alike along a line. Write the polynomial in terms made for a line, such as Chebyshev's, and the trouble is gone.

## The same numbers in a table

Now hold the numbers 1 to 20 another way: as the eigenvalues of a symmetric table. A diagonal with these numbers would do, but it would be the list again. So the diagonal is seen in a mirror, which mixes
everything with everything and keeps the eigenvalues:

""" & codeOf("roots.nim", "evenTable")

nbCode:
  let even = evenTable(arange(1, 21) * 1.0)
  echo round(even[0 .. 3, 0 .. 3] * 100.0) / 100.0          # a corner of it
  for by in [0.00000012, 0.001, 0.5]:
    let moved = eigvalsh(nudgedTable(even, by)) - arange(1, 21)
    echo by, " moves them by at most ", round(max(abs(moved)) / by * 100.0) / 100.0, " times that"

block:
  let vectors = svdvals(eig(balanced(companion(c))).eigenvectors)
  let ratio = toFloat(vectors[0] / vectors[^1])
  doAssert ratio > 1e13
  nbText: &"""
However large the change, no eigenvalue moves farther than it. That holds for every symmetric table: it is a theorem of Hermann Weyl's, and
[our own checks of decompositions](../when-two-decompositions-are-the-same/) lean on it.

Why is the companion table so different, with the very same eigenvalues? Look at the arrows it does not turn. For 19 it is (19¹⁹, 19¹⁸ … 19, 1), for 20 it is (20¹⁹, 20¹⁸ … 20, 1), and those two point almost the same way. All twenty do, more or less: taken as a table, they
stretch one direction {wholeNumber(ratio / 1e12)} million million times more than another. A tiny change can turn one arrow into its neighbour. In a symmetric table the arrows stand at right angles, and there is nothing to mistake.

**The moral people draw from it**: if you have a table and want its eigenvalues, never go through the polynomial. It is how eigenvalues are taught, and the detour takes a calm question and makes a wild one out of it.

## What `eigvals` said first

All of the above came second. The first answer was this:
"""

nbCode:
  let direct = eigvals(companion(coefficients(arange(1, 21) * 1.0)))
  echo round(sort(real(direct)))

block:
  let verdict = judgedUnbalanced()
  doAssert verdict.ok
  nbText: &"""
Twenty roots, and eighteen of them zero. No error, no `nan`. The smallest numbers of the table are ones, the largest is over 13 billion billions, and next to that a one is less than a rounding. The solver is careful *for the size of the table*, so the ones were lost, and without them the
table forgets everything but −210. Our own judge, asked while this page was built, lets it pass: table times vectors is {short(verdict.back, 1)} roundings from vectors times values, counted beside the size of the table, and 30 are allowed.

NumPy gets the roots, because LAPACK does something first. Edelman and Murakami write it with two exclamation marks: "balancing (very important for accuracy!!)". Multiply a column by some number and divide the row of the same place by it. The eigenvalues stay
where they are, and the table's numbers can be brought to about one size:

""" & codeOf("roots.nim", "balanced") & """

The factors are powers of two, so not one digit is lost. The idea is Osborne's, of 1960, and Parlett and Reinsch gave it this form in 1969. Toh and Trefethen measured what it is worth on this very polynomial: without balancing, the eigenvalues
are 10³¹ times more sensitive than with it. With it they are 14 times more sensitive than the polynomial itself.
"""

nbCode:
  let tame = balanced(companion(coefficients(arange(1, 21) * 1.0)))
  echo max(abs(companion(coefficients(arange(1, 21) * 1.0)))), " becomes ", max(abs(tame))
  echo round(sort(real(eigvals(tame))) * 100.0) / 100.0

nbText: &"""
The roots are back, to within a few hundredths. That is as good as it gets: the rest is the polynomial's own doing.

## What was checked, and what was not
"""

nbCode:
  echo checkRoots()

nbText: &"""
- The roots of the three polynomials were computed with 60 digits (`oracle.py`), after ten changes each, and nimarray's compared with them. On the circle the farthest is within {formatFloat(worst(circle), ffScientific, 1)}, around zero {formatFloat(worst(centred), ffScientific, 1)}. For 1 to 20 it is
  {short(worst(oneToTwenty))}, just where pairs meet, and {tenth(farthest(flying, expected()[2].roots))} at Wilkinson's change.
- The change to the symmetric table never moved an eigenvalue farther than itself, for three sizes.
- The same check passes on Nim, with `nim js` and on Nimony.
- Wilkinson's article of 1984 and his book of 1963 were not read. His sentence is quoted from Wikipedia, and his story is told from Trefethen, and from Corless and Rafiee Sevyeri.
- The toy `balanced` was tried on these tables only.

## What this taught nimarray

1. **`eig` and `eigvals` need balancing.** This is the finding of the quest: a wrong answer without a word, where NumPy has the right one. It is a new step of the [roadmap](../../roadmap/), *Balance a table before its eigenvalues*, with what the
   sources say about doing it well.
2. **The judge has a blind spot.** It measures an answer beside the largest number of the table, and an answer can be good by that measure and useless. The same step asks for hard tables judged by their eigenvalues.
3. **The formulas read well.** `coefficients`, `speeds` and `companion` are the mathematics, nearly word for word. `eye(n, k = -1)`, `expandDims`, `argsort` and a list of indices were right the first time they were typed.
4. **A figure with a slider** has its style now (`.app-slide` in `docs/theme.nim`), for the quests that ask for one.

Two side quests are proposed:

- **A map of where the roots could be.** Here one coefficient changed. For each point of the plane, how small a change of any kind would put a root there? The answer is a map with contour lines, and it takes thousands of small singular value decompositions in one call.
- **Every place where a curve crosses zero.** Draw a wiggly curve, and find all its zeros at once as the eigenvalues of a table, the way that is not dangerous.

## Sources

- Kim-Chuan Toh and Lloyd N. Trefethen, [*Pseudozeros of polynomials and pseudospectra of companion matrices*](https://people.maths.ox.ac.uk/trefethen/publication/PDF/1994_61.pdf), Numerische Mathematik 68, 1994: what balancing is worth, in its Table 1.
- Alan Edelman and H. Murakami, [*Polynomial roots from companion matrix eigenvalues*](https://math.mit.edu/~edelman/publications/polynomial_roots.pdf), Mathematics of Computation 64, 1995.
- Lloyd N. Trefethen, [*Six myths of polynomial interpolation and quadrature*](https://people.maths.ox.ac.uk/trefethen/mythspaper.pdf), Mathematics Today, 2011: myth 6, with Wilkinson and the Pilot ACE.
- Robert M. Corless and Leili Rafiee Sevyeri, [*The Runge example for interpolation and Wilkinson's examples for rootfinding*](https://arxiv.org/abs/1804.08561), 2018: both of Wilkinson's examples, and why the place of zero matters.
- Rodney James, Julien Langou and Bradley R. Lowery, [*On matrix balancing and eigenvector computation*](https://arxiv.org/abs/1401.5766), 2014: the history of balancing, and when it does harm.
- Wikipedia, [*Wilkinson's polynomial*](https://en.wikipedia.org/wiki/Wilkinson%27s_polynomial): the change, the 30 digits of the Pilot ACE, and the sentence of 1984.
- Not read: J. H. Wilkinson, *Rounding errors in algebraic processes* (1963), and *The perfidious polynomial*, in *Studies in Numerical Analysis* (1984), where the story is told by the one it happened to.
- This repository: [What linear algebra and Fourier transforms are for](../what-linear-algebra-is-for/), which proposed this quest, and [The eigenvalues of any table](../the-eigenvalues-of-any-table/).
"""

nbAppScript "data/roots_that_fly/app.nim"

nbSave
