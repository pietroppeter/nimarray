## devlog: 25 Dec 2026 Z side.15 | Proofs that run | In his Turing lecture of 1979 Kenneth Iverson wrote proofs whose every line is a program. We ran them all on random arrays, to see where floats leave the paper, and what such a test finds in a library.
## kind: side
import std/[strutils, strformat, os, json, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import data/proofs_that_run/[chains, check, slopes, pictures]
from data/proofs_that_run/proofs import nil

# The library has had an `outer` of its own since 25 December 2026, for two rows. This post means the one of
# proofs.nim, APL's, for arrays of any shape: a name declared here goes before both.
proc outer(a, b: Array): Array {.raises: ArrayError.} = proofs.outer(a, b)

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "proofs_that_run"
let source = readFile(here / "proofs.nim").splitLines
let targets = readFile(here / "targets.txt").strip.splitLines
let exact = parseFile(here / "exact.json")["slopes"].to(seq[seq[float]])
let planted = parseFile(here / "planted.json")["bugs"]
nb.builtWith("tests/test_identities.nim")

proc code(name: string): string =
  ## The procedure of proofs.nim with that name, as it is in the repository.
  var i = 0
  while i < source.len and not source[i].startsWith("proc " & name & "*("): inc i
  doAssert i < source.len, "proofs.nim has no " & name
  var j = i + 1
  while j < source.len and (source[j].startsWith(" ") or source[j].len == 0): inc j
  "```nim\n" & source[i ..< j].join("\n").strip & "\n```\n"

proc plain(why: string): string = why.multiReplace(("*", "\\*"), ("~", "\\~"))
  ## A reason, with the signs that Markdown would take for its own.

proc linesOf(chain: Chain): string =
  ## A proof as the lecture prints it, a line and its reason, with the lines numbered.
  result = "| | the line | the reason |\n|---|---|---|\n"
  for i, s in chain: result.add "| " & $(i + 1) & " | `" & s.apl & "` | " & plain(s.why) & " |\n"

const trials = 1000
let onFloats = run(real, trials)
let onWhole = checkProofs(200)              # fails the build when a step does not hold
let moved = onFloats.countIt(it.broken > 0)
let proofNames = onFloats.mapIt(it.proof).deduplicate

proc chainTable(name: string) =
  ## The steps of a proof, with how often each changed a bit on floats.
  type Row = object
    step, changed: string
  var rows: seq[Row]
  for t in onFloats:
    if t.proof == name:
      rows.add Row(step: "`" & t.apl & "`<br>" & plain(t.why), changed: (if t.broken == 0: "never" else: $((t.broken * 100 + trials div 2) div trials) & "%"))
  let t = tabella(rows):
    colsLabel {"step": "the line, and the lecture's reason", "changed": "changed"}
    fmtMarkdown "step"
    colsWidth {"changed": "5.5em"}
    optCssTheme()
  nbTable t

let errors = slopeErrors(exact)
proc percent(x: float): string = $int(x * 100 + 0.5) & "%"

nbText: &"""
Kenneth Iverson ended the part on proofs of [his Turing lecture](https://www.jsoftware.com/papers/tot.htm) with a remark that is easy
to miss:

> we will re-emphasize the fact that all of the statements in the foregoing proofs are executable, and
> that a computer can therefore be used to identify errors.

A proof in the lecture is a list of lines. Each line is a program, each gives the same answer as the one above, and
beside it stands the reason. In [the last quest](../iversons-examples-run-again/) we ran his examples. Here we run the proofs,
on arrays full of random numbers.

## What we found

- **Every step holds on whole numbers.** {onFloats.len} steps, from {proofNames.len} proofs and groups of identities, hundreds of times each, also with
  numbers so large that they overflow.
- **On floats, {moved} of the {onFloats.len} steps can change the answer's last digits.** They are the steps that add or multiply in another order.
  The others give the same numbers every time.
- **One proof repairs a formula.** The slope of a curve between two close points is a classic trap for floats. The first line of
  the proof is wrong by up to {percent(errors[0][^1])}, the last is right to the last digit, and we can point at the line where it is cured.
- **A run cannot see everything.** A line can be wrong and still give the right number. We found two such lines, and a broken matrix product that passes
  the test of associativity.
- **Such tests belong in the library.** We planted five bugs. Our tests missed two of them; a new test of this kind finds all five.

## A proof you can run

Take two polynomials, `b` and `c`. Their product at a point `x` can be computed from a table: every coefficient of one
times every coefficient of the other, each with its power of `x`. Here is the lecture's proof:
"""

nbText: linesOf(productOfPolynomials(asarray(@[1, 2]), asarray(@[3, 4]), asarray(5)))

nbText: """
You need little APL to follow. `P` evaluates a polynomial, `+/` is a sum, `*` is a power, `b∘.×c` is the table of every item of `b` times every
item of `c`, and `¯1+⍳⍴b` counts 0, 1, 2 along `b`. The notes 1 to 3 say that × distributes over +, that products can be taken in another
order, and that powers add up.

In nimarray every line becomes an array, kept beside its text:
""" & code("productOfPolynomials") & """
Now give it numbers. Any will do, so let a generator choose:
"""

nbCode:
  import nimarray
  let rng = randomState(1979)
  let b = rng.randint(-9, 10, 4)
  let c = rng.randint(-9, 10, 3)
  let x = rng.randint(-9, 10, @[])
  echo b, " ", c, " ", x
  for step in productOfPolynomials(b, c, x): echo step.value

nbText: """
Five programs, one answer. Nobody had to say what the answer is. That is the charm of this kind of test: the lines
check each other, so we need neither NumPy nor a printed result, and can ask again with other numbers, as often as we like.

Programmers know the idea as *property testing*, and the best known tool for it is Haskell's
[QuickCheck](https://hackage.haskell.org/package/QuickCheck), "a library for random testing of program properties". Iverson's lecture has the
properties, already in a chain.

## Which random numbers?

The choice matters more than we expected. We used four kinds.

**Small whole numbers**, from -9 to 9, are easy to read when something fails.

**Whole numbers of any size** are a better test. They overflow, and that is fine: an `int64` that grows
too large wraps around, like a clock that goes from 12 to 1. On a clock, sums and products still obey the same rules, so
both sides wrap to the same number. And every one of the 64 bits is tested.
"""

nbCode:
  let big = randomState(7)
  let m = draw(big, wide, @[2, 3])
  let n = draw(big, wide, @[3, 3])
  let p = draw(big, wide, @[3, 1])
  echo m[0, _]
  echo ((m ∙ n) ∙ p).T
  echo (m ∙ (n ∙ p)).T

nbText: """
Two things do not work on a clock: a division, and asking which number is larger. The proofs that need
them get small numbers.

**Complex numbers with whole parts** test the complex product, exactly. **Floats** have a section of their own, below.

The *lengths* are random too, and they can be zero. The lecture asks for it: a sum of nothing is 0 and a product of
nothing is 1, "and the identities therefore hold in the limiting cases". They do.

## The longest proof

Is `(m ∙ n) ∙ p` the same as `m ∙ (n ∙ p)`? Everyone who uses matrices relies on it. The lecture proves it by going down from each side to one
large table and meeting there. The table has every number of `m` times every number of `n` times every number of `p`: six axes.

Two tools are needed. The first is `m∘.×n`, the table of all products, which is `tensordot(m, n, axes = 0)`. The second
is APL's strangest transpose. `1 3 3 2⍉a` says where each axis of `a` goes: the first to place 1, the last to place 2, and the two in the middle
*both* to place 3. Two axes in one place are walked together, along the diagonal. nimarray has no such function, so here is a toy:
""" & code("transposeBy") & """
With it a matrix product is a table, a diagonal and a sum. This is the lecture's identity D.13:
"""

nbCode:
  let left = asarray(@[@[1, 2], @[3, 4]])
  let right = asarray(@[@[5, 6], @[7, 8]])
  let table = tensordot(left, right, axes = 0)            # every number times every number
  let kept = transposeBy(@[1, 3, 3, 2], table)            # only where the column of one is the row of the other
  echo table.shape, " ", kept.shape
  echo sum(kept, -1)
  echo left ∙ right

nbText: &"""
The rest is patience. In the table below, every line was run {trials} times on random matrices of floats, with sides from 0 to 5. The last
column says how often the answer changed, even by its last bit, from the line above.
"""
chainTable("Product of three")

nbFold "The same proof in nimarray":
  nbText: code("productOfThree")

nbText: """
The lecture goes down twice and leaves the reasons of the second descent "to the reader". We wrote it as one road, down
and up again, and the reasons of the second half are ours.

## Where floats leave the paper

On whole numbers that last column would say *never* everywhere. A float keeps about 16 digits and
rounds after every operation, so the order in which numbers are added shows:
"""

nbCode:
  echo (0.1 + 0.2) + 0.3, " ", 0.1 + (0.2 + 0.3)

nbText: &"""
So the reasons fall in two groups. Some only rename: a definition, a transpose, "~~x is x". They ask
the machine for the same additions, and got the same bits every time. Others regroup: "+ is associative", "× distributes over +".
On paper both are an equals sign. In floats, {moved} of the {onFloats.len} steps changed the answer at least once in {trials} runs, and the other {onFloats.len - moved} never did.

The dualities are a nice case of the first group. `a⌊.+b` finds the shortest road through a set of towns; the lecture says it is
`-(-a)⌈.+(-b)`, the longest road with all signs turned. Turning a sign never rounds, so it holds for floats too.

A changed bit is not an error: neither line is the true one. It is why our tests compare most float results
with NumPy's own order of adding, and why an identity is a poor test for floats.

## The step that repairs a formula

There is one proof where the difference is not in the last digit.

The slope of a curve between `x` and `x+y` is `(f(x+y) - f(x)) / y`. As `y` shrinks it becomes the derivative. In floats
it goes wrong: `f(x+y)` and `f(x)` become almost equal, their first digits cancel, and what is left is rounding. This is called
[loss of significance](https://en.wikipedia.org/wiki/Loss_of_significance).

The lecture takes a polynomial with coefficients `c`, starts from that formula, and in twelve lines arrives at one with no division:
"""

nbText: linesOf(secant(asarray(@[5, 2, 3, 1]), oneTo(3), asarray(5)))

nbText: """
You do not need to read it all. `m` is a small table made from `c`, and `y*j` is the list 1, y, y², y³. Line 5 computes two new
lists of coefficients and subtracts them. Line 6 subtracts first: `(y*j)-0*j`, which is 1, y, y², y³ minus 1, 0, 0, 0.

We asked each line for the slope at 100 points, for `y` from 1 down to 0.000000000000001, and compared with the true slopes, computed with
fractions.
"""

nbSvg(errorChart(errors[0], errors[4], errors[5]), &"""The worst error among 100 points; lower is better. To the right the two points come closer. Line 1 (squares, on top) loses a digit for every step, until it is wrong by {percent(errors[0][^1])}. Line 5 is better and has the same illness. Line 6 (discs, at the bottom) is right to the last digit everywhere, and so are the six lines after it.""")

nbHowMade """
**1. The errors.** For each distance `y`, from 1 down to 0.000000000000001, `secant` runs the twelve lines on 100 points, and the largest relative error of each line is kept. The points and the coefficients are NumPy's random numbers, with a fixed seed:
""" & codeOf("slopes.nim", "slopeErrors") & """

The true slopes cannot come from floats. `exact.py` computes them with Python's fractions, and they are read from `exact.json`.

**2. The chart.** Each step down is a tenth of the error, so the scale is a logarithm:
""" & codeOf("pictures.nim", "down", "errorChart") & """

**References**

- The proof: Kenneth E. Iverson, [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm), section 4.
- Why line 1 fails: [Loss of significance](https://en.wikipedia.org/wiki/Loss_of_significance).
- Exact numbers: Python's [`fractions`](https://github.com/python/cpython/blob/main/Doc/library/fractions.rst).
"""

nbText: """
Line 6 is where the formula is cured, and its reason is a plain one: "+.× distributes over -". The subtraction moved from two large sums
that were already rounded to `1 - 1`, which is exactly 0. On paper that step does nothing. In a computer it is the whole point.

Lines 10 to 12 have no division left, so there `y` can even be zero. Line 1 then divides zero by zero, and the last line gives the derivative:
"""

nbCode:
  let coefs = asarray(@[5.0, 7.0, 11.0, 13.0])           # 5 + 7x + 11x² + 13x³
  let at = asarray(@[1.0, 2.0])
  let lines = secant(coefs, at, asarray(0.0))
  echo lines[0].value, " ", lines[^1].value
  echo polynomials(asarray(@[7.0, 22.0, 39.0]), at)      # the derivative, 7 + 22x + 39x²

nbText: """
Iverson says so in the lecture: his last expression "can be evaluated for this case". He was thinking of the
mathematics, and the floats agree.

## What a run cannot see

We read the proofs twice, in the copy at jsoftware.com and in [a scan of the printed pages](https://www.eecg.utoronto.ca/~jzhu/csc326/readings/iverson.pdf). Running them
found one slip, and reading found three that running did not.

**Found by running.** On the web, the theorem of the longest proof says `m+.×(n+p) ←→ (m+.×n)+.×p`, with a sum where a product should be. Try it:
"""

nbCode:
  let (r, s, t) = (rng.randint(-9, 10, @[2, 2]), rng.randint(-9, 10, @[2, 2]), rng.randint(-9, 10, @[2, 2]))
  echo r ∙ (s + t) == (r ∙ s) ∙ t
  echo r ∙ (s ∙ t) == (r ∙ s) ∙ t

nbText: """
The printed page has the product.

**The right number from the wrong line.** In the proof about polynomials, the third line on the web is `+/+/(b×x*e)∘.×(+/c×x*f)`: a `+/` too
many. In print it is not there. But the sum of a sum is the same sum, so the line gives the right number and no test on the
answer can object. The tables under the two sums do differ, one column against three:
"""

nbCode:
  let (e, f) = (arange(b.size), arange(c.size))
  let inPrint = outer(b * x ^ e, c * x ^ f)
  let onTheWeb = outer(b * x ^ e, sum(c * x ^ f).reshape(@[1]))
  echo sum(inPrint), " ", sum(onTheWeb)
  echo inPrint.shape, " ", onTheWeb.shape

nbText: """
**A step that is skipped.** The first proof of the lecture adds up the numbers from 1 to `n`. It lays them beside themselves turned around, which gives
`n` copies of `n+1`. The next line is `(n+1)⍴n`, in print as well: `n+1` copies of `n`. The sum is the same, but the reason beside
it, "Lemma", covers two steps.

**A wrong reason.** In the longest proof three lines give D.12 as their reason. D.12 is about two transposes in a row, and what
those lines use is D.13. It is so in print too. The reasons are comments, and a computer does not read comments. (In our
table the names are corrected.)

These are small things in a great text. They show what each reader is good for: a machine checks that the
lines agree, a person checks that the reasons are reasons.

## Does it belong in our own tests?

nimarray's tests compare it with NumPy: tens of thousands of cases, each with NumPy's answer stored in a file. Are proofs worth
adding? We took five copies of the library, planted a bug in each, and asked who notices. We chose
bugs that show only in larger arrays, because long loops go through their numbers in blocks, and small cases never reach the second one.
"""

block:
  type Row = object
    bug, before, proofs, identities: string
  proc seen(j: JsonNode): string = (if j.getBool: "found" else: "**missed**")
  var rows: seq[Row]
  for b in planted:
    rows.add Row(bug: b["bug"].getStr & "<br>*" & b["from"].getStr & "*", before: seen(b["before"]), proofs: seen(b["proofs"]), identities: seen(b["identities"]))
  let t = tabella(rows):
    colsLabel {"bug": "the bug, and from what size", "before": "tests so far", "proofs": "the lecture", "identities": "new test"}
    fmtMarkdown everything()
    optCssTheme()
  nbTable t

nbText: """
Three lessons came out of it.

**The lecture's proofs found nothing**, because our arrays were small: a table with six axes cannot have long sides. The
*identities* are what is worth keeping, without the steps between, on arrays of any size. The stored answers cannot do that: a
file for a matrix product of 30 by 70 by 33 would be long, and these tests store nothing.

**A wrong product can be associative.** The first bug makes a product read the first 64 rows of the right matrix again in place of
the rows after them. `(m ∙ n) ∙ p` and `m ∙ (n ∙ p)` were then wrong in the same way, and equal. What gave it away was `(m ∙ n).T == n.T ∙ m.T`, where the
two sides cut different matrices in blocks. One identity is not enough: they have to pull in different directions.

**Random is not thorough.** The fourth bug makes `max` miss the last few numbers. A random list seldom has its largest there, and
our first version of the test found the bug or not depending on the seed. Now it also asks for the largest of a *sorted* list, which is always
at the end.

So there is a new test, `tests/test_identities.nim`: almost thirty identities on both backends, with whole numbers of every width, floats and complex numbers
that hold small whole numbers, and lists of up to 9,000 items. A few of them:

```nim
assert same(sum(v), sum(v[mask]) + sum(v[not mask]))
assert same(diff(cumulativeSum(v, includeInitial = true)), astype(v, running.dtype))
assert same(min(v), not max(not v))                # De Morgan's law, on numbers
assert same((m ∙ q).T, q.T ∙ m.T)
```

It found no bug in nimarray as it is today. It does not replace NumPy's answers, which say what a function *is*: a
`sin` that computes a `cos` is as smooth and as consistent as the right one.

## What was checked, and what was not
""" & &"""
- Every step on whole numbers, on the three targets, 200 rounds for each of three kinds of numbers:

"""  & "```text\n" & targets.join("\n") & "\n```\n" & &"""

- Two examples the lecture prints with its proofs: the ten slopes of section 4.9, from the first four lines of the proof, and the matrix of section 2.4.
- The floats in the tables are from this page's build, on C: {trials} rounds, numbers between -1 and 1. Another seed changes the percentages a little.
- The true slopes come from Python's fractions, on the same random numbers: nimarray's generator draws NumPy's.
- The APL was not run, only our translation. The proofs of D.12 and D.13 themselves go item by item, and we ran what they prove, not
  their lines.
- The proofs ran on the reference backend. The new test runs on both.

## What this taught nimarray

Nothing changes in `src/`. The lessons are carried out:

1. **Identities on random arrays are now part of the tests**, in `tests/test_identities.nim`, on the three targets. It takes about two
   seconds to run on C, and some more to compile.
2. **A rule for whoever adds a loop that works in blocks**, in [the page for agents](../../agents/): add an identity whose two sides cut the
   work differently, at a size past the block.
3. **Prefer the line that subtracts first.** The steps that will fit a model by its slope ([the usage phase](../../roadmap/)) can measure a derivative
   by two close points only as a rough check. The roadmap's step that builds the optimiser
   now says so.

Two side quests are proposed:

- **Sums that do not forget.** Adding a million floats loses digits, and there are old tricks to keep them: adding in pairs, as nimarray does, or carrying the
  error along, as Kahan did. Watch the lost digits on the page.
- **Numbers that hurt.** The random arrays here seldom held the number that hurts. Collect the ones that do (the largest, zero with a
  minus, NaN, a list already sorted) and see which identities survive them.

## Sources

- Kenneth E. Iverson, [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm), the Turing Award lecture of 1979, sections 1.5, 2.4 and 4, read at
  jsoftware.com and in [a scan of a printed edition](https://www.eecg.utoronto.ca/~jzhu/csc326/readings/iverson.pdf), pages 351 to 353 and 370 to 377.
- [QuickCheck](https://hackage.haskell.org/package/QuickCheck), the Haskell library, for its own description.
- [Loss of significance](https://en.wikipedia.org/wiki/Loss_of_significance), on Wikipedia.
- This repository: [Iverson's examples, run again](../iversons-examples-run-again/), and [The same random numbers](../the-same-random-numbers/).
"""

nbSave
