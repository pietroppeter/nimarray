## devlog: 25 Dec 2026 M side.9 | Iverson's examples, run again | Kenneth Iverson closed his Turing lecture of 1979 hoping that others would try his examples in other languages. Twenty-four of them in nimarray, checked against the answers he printed, with a matrix inverse from 1967.
## kind: side
import std/[strutils, strformat, os, json, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray, nimarray/draw
import data/iversons_examples_run_again/[iverson, examples, check, pictures]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "iversons_examples_run_again"
let source = readFile(here / "iverson.nim").splitLines
let counts = parseJson(readFile(here / "counts.json"))
let targets = readFile(here / "targets.txt").strip.splitLines
let everyExample = examples()

proc program(name: string): string =
  ## The procedure of iverson.nim with that name, as it is in the repository.
  var i = 0
  while i < source.len and not source[i].startsWith("proc " & name & "*("): inc i
  doAssert i < source.len, "iverson.nim has no " & name
  var j = i + 1
  while j < source.len and (source[j].startsWith(" ") or source[j].len == 0): inc j
  source[i ..< j].join("\n").strip

proc body(name: string): seq[string] =
  ## The lines of its body.
  for line in program(name).splitLines[1 .. ^1]: result.add line.strip

proc code(names: varargs[string]): string =
  var parts: seq[string]
  for n in names: parts.add program(n)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

proc example(name: string): Example =
  for e in everyExample:
    if e.program == name: return e
  doAssert false, "no example " & name

proc cell(s: string): string = "`" & s.replace("|", "\\|") & "`"

proc lines(verdicts: set[Verdict]; leave: seq[string] = @[]) =
  ## The table of the examples with one of those verdicts: APL above, nimarray under it.
  type Row = object
    line: string
  var rows: seq[Row]
  for e in everyExample:
    if e.verdict in verdicts and e.program notin leave:
      let nim = body(e.program)
      doAssert nim.len == 1, e.program & " is not one line"
      let answer = e.printed.split(" / ").mapIt("`" & it.replace(" ", "\u00A0") & "`")
      rows.add Row(line: "`" & e.apl & "`<br>`" & nim[0] & "`<br>" & e.given & ":" &
        (if answer.len > 1: "<br>" else: " ") & answer.join("<br>"))
  let t = tabella(rows):
    colsLabel {"line": "in APL, in nimarray, and what both answer"}
    fmtMarkdown "line"
    optCssTheme()
  nbTable t

proc count(v: Verdict): int =
  for e in everyExample:
    if e.verdict == v: inc result

let agreeing = block:
  var n = 0
  for e in everyExample:
    if agrees(e): inc n
  n
doAssert agreeing == everyExample.len
let checked = checkIverson()

let guesses = block:
  var all: seq[seq[float]]
  for z in roots(asarray(coefficients(ints(@[2, 3, 5, 7])), dtFloat64), arange(0.0, 4.0), 1e-8): all.add toFloats(z)
  all

nbText: &"""
In 1979 Kenneth Iverson received the Turing Award for APL, the language where a program works on
whole arrays. His lecture, [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm),
is a chain of one-line programs, each with its answer printed under it. Near the end he writes:

> In particular, I would hope that others would treat the same question using other programming
> languages and conventional mathematical notation. If these treatments addressed a common set of
> topics, such as those addressed here, some objective comparisons of languages could be made.

So here is a common set of topics, in nimarray. Beside the lecture we took the paper that presented the
running system in 1967, [*The APL\360 Terminal System*](https://www.jsoftware.com/papers/APL360TerminalSystem.htm),
by Adin Falkoff and Iverson.

## What we found

- **All {everyExample.len} answers agree.** The lecture is its own test: it prints what each line must answer.
- **{count(sameLine)} are the same line in other signs, and {count(everyPair)} need one more idea**: APL has a sign for "a table of
  every pair" and nimarray writes `newaxis`.
- **{count(otherRoad)} take another road.** APL lets you put *any* function in a sum, a running sum or a matrix
  product. nimarray, like the standard, has a fixed list of them.
- **Counting from zero makes lines shorter.** {counts["from_zero"].getInt} of the {counts["lists"].getInt} lists of integers in the lecture
  begin with `¯1+`, to start from 0.
- **An inverse from 1967 works.** nimarray has no matrix inverse yet, so we translated the one in the paper,
  and it inverts.
- **Running the lines found three slips** in the copies of the papers on the web. Two of them are not in the
  printed lecture.

## How to read APL, in one minute

Four rules are enough for this page.

1. **A line is read from the right.** Every sign takes all that is on its right: `2×3+4` is 14.
2. **`⍳5` is the list 1 2 3 4 5**, and `⍴` gives a shape or makes one: `5⍴1` is 1 1 1 1 1.
3. **`f/` puts a function between the items.** `+/` is a sum, `×/` a product, `⌈/` the largest.
   With the other bar, `+\`, every step of the way is kept: a running sum.
4. **`*` is a power, `×` is times**, `⌽` turns a list around, `¯2` is minus two and `←` gives a name.

## A pile of oranges

The lecture starts from a crystal, whose atoms are stacked as oranges are: a triangle with rows of 1, 2, 3,
4 and 5. How many are there? `+/⍳5`. And in a pyramid of such triangles? `+/+\⍳5`.
"""

nbCode:
  import nimarray
  let rows = arange(1, 6)              # ⍳5
  echo sum(rows)                       # +/⍳5
  echo cumulativeSum(rows)             # +\⍳5
  echo sum(cumulativeSum(rows))        # +/+\⍳5

nbText: """
Then he pushes the triangle against a copy of itself turned around, `(⍳5)+(⌽⍳5)`, and the two make a rectangle.
So the sum is half of 5 times 6, for any number of rows, and nobody has to add.
"""

nbFigure "The lecture's second figure. The dark tiles are the triangle, with rows of 1 to 5; the light ones are its copy, turned around, with rows of 5 to 1. Together: 5 rows of 6 tiles, 30, so one triangle has 15.":
  draw(astype(arange(6) < rows[_, newaxis], dtInt64), numbers = false, header = false)

nbText: &"""
## The same line, other signs

These are {count(sameLine)} of the {everyExample.len}; the last waits for the next section. In each row the first line is Iverson's, the second is nimarray's, and
under them is what they are given and what both answer.
"""
lines({sameLine}, @["sumsOfSubsets"])

nbText: """
The line about `p` and `q` appears three times on purpose. If `p` holds prices and `q` quantities, `p+.×q` is
the bill. If `p` holds the primes 2, 3, 5 and `q` how many times each is used, `p×.*q` is the number they
build. If they are the two halves of each road, `p⌊.+q` is the shortest road. In APL it is one idea, an *inner
product*, with two functions to choose. In nimarray they are `sum(p * q)`, `prod(p ^ q)` and `min(p + q)`: for lists,
nothing is lost.

The paper of 1967 has a few more, without an answer printed. The first asks whether an operation, given
as its table `t`, is associative, for every three items at once.
"""

const of1967 = [("^/^/^/t[t;]=t[;t]", "isAssociative", "is `t` the table of an associative operation?"),
                ("(0=4|u)/u", "multiplesOfFour", "the multiples of four"),
                ("(m[;1]=⌈/m[;1])/[1]m", "largestFirst", "the rows that start with the largest number"),
                ("+/c×x*¯1+⍳⍴c", "polynomial", "a polynomial with coefficients `c`")]
nbText: "| in APL, and in nimarray | what it does |\n|---|---|\n" &
  of1967.mapIt("| " & cell(it[0]) & "<br>" & cell(body(it[1])[0]) & " | " & it[2] & " |").join("\n")

nbCode:
  let clock = (arange(5)[_, newaxis] + arange(5)) % 5      # adding hours on a clock of five
  let back = (arange(5)[_, newaxis] - arange(5)) % 5       # taking them away
  echo all(clock[clock, _] == clock[_, clock]), " ", all(back[back, _] == back[_, back])

nbNote("""
`t[t, _]` puts a table between the brackets of a table, and answers an array of 5 by 5 by 5. nimarray learned to do it
[this week](../a-write-that-is-not-lost/), and this line is 59 years old.
""", nkReference, "An array between the brackets")

nbText: &"""
## One more idea: a table of every pair

`∘.×` is what the lecture calls an *outer product*: every item of one list with every item of the other. Any function
can take the place of `×`. In nimarray a list becomes a column with `[_, newaxis]`, and
[broadcasting](../../guide/) fills the table. Four of the {count(everyPair)} programs of this kind:
"""
lines({everyPair}, @["coefficients", "polynomials", "productsOfSubsets"])

nbText: """
The third line deserves a picture. It writes 0 to 7 in binary, one number a column, and so it lists *every
way to choose* among three things.
"""

nbFigure "Every subset of three things: `subsets(3)`. A column is a subset, a row is one of the three things, and a 1 means it is taken. The first column takes nothing, the last takes everything.":
  draw(subsets(3), header = false)

nbText: """
Put 2, 3 and 5 beside the rows and the table becomes a machine. A matrix product adds, in each column, the
numbers that are taken. A product of powers multiplies them, since a number to the power 0 is 1.
"""

nbCode:
  let three = asarray(@[2, 3, 5])
  echo three ∙ subsets(3)                            # p+.×T 3
  echo prod(three[_, newaxis] ^ subsets(3), 0)       # p×.*T 3

nbText: """
### The best line of the lecture

If a polynomial is zero at 2, 3 and 5, what are its coefficients? By hand one multiplies out
(x − 2)(x − 3)(x − 5): from each bracket take either `x` or the number, in all eight ways, and add the
results that have as many `x`. "In all eight ways" is the table above. Iverson's line:

```text
((0,⍳⍴r)∘.=+⌿~m)+.×(-r)×.*m←T ⍴r
```

And in nimarray, with the two halves on lines of their own:
""" & code("coefficients") & """
"""

nbCode:
  let r = asarray(@[2, 3, 5])
  let m = subsets(3)
  echo sum(1 - m, 0)                                 # how many x each way takes
  echo prod((-r)[_, newaxis] ^ m, 0)                 # what it multiplies them by
  echo coefficients(r)                               # -30 + 31x - 10x² + x³
  echo polynomials(coefficients(r), arange(1, 9))    # it is zero at 2, 3 and 5

nbText: &"""
The lecture prints `¯30 31 ¯10 1` and `¯8 0 0 ¯2 0 12 40 90`: the same.

## Another road

Here the library lacks the idea, or has it under another form.
"""

const roads = [("<\\b", "only the first 1 of `b`", "a running *anything*: it has the running sum and product", "firstOne", ""),
               ("-/v", "the sum with alternating signs", "a reduction by *anything*", "alternatingSum", ""),
               ("a⌊.+b", "between matrices, the shortest roads through every town", "a matrix product with *any* two functions", "shortestPaths", ""),
               ("(1-⍳⍴b)⌽m", "each row turned by its own amount", "a `roll` with a shift for each row", "", "`takeAlongAxis`, with the positions computed"),
               ("j∘.!j", "Pascal's triangle", "factorials and binomials", "", "build it column by column"),
               ("(∨⌿<\\a∘.=a)/a", "the different items", "the items in the order they came: `uniqueValues` sorts them", "nub", ""),
               ("3 3⍴1 0 0 0", "a list repeated until it fills the shape", "a `reshape` that repeats", "", "`eye(3)` here, `tile` in general")]
nbText: "| in APL | in nimarray |\n|---|---|\n" & roads.mapIt("| " & cell(it[0]) & "<br>" & it[1] & " | It lacks " & it[2] &
  ". Our road:<br>" & (if it[3].len > 0: cell(body(it[3])[0]) else: it[4]) & " |").join("\n")

nbText: """
The first three are one difference. In APL `/`, `\` and `.` are *operators*: they take a function and give a new
one, so with twenty functions there are hundreds of inner products. The Array API standard, and nimarray with
it, names the few that people use. The road through broadcasting always exists, and it has a price: the
shortest roads between 100 towns first build a table of 100 by 100 by 100, a million numbers, to keep ten
thousand.

Two of the detours in full, with their answers from the lecture: the coefficients of a product of two polynomials (`""" &
  example("polynomialProduct").printed & """`), and a row of Pascal's triangle from the one before (`""" & example("nextRow").printed & """`).
""" & code("rotateRows", "polynomialProduct", "nextRow")

nbText: &"""
## Are the lines longer?

Iverson's first virtue for a notation is that it is brief. Counting characters would be unfair to a language that spells
its words, so this chart counts words: a name, a number or an operator is one each, and brackets are free.
"""

let pairs = block:
  var all: seq[Pair]
  for e in everyExample:
    if e.verdict != otherRoad: all.add Pair(name: e.program, apl: words(e.apl, apl = true), nim: words(body(e.program).join("\n")))
  all
let (aplWords, nimWords) = block:
  var a, n = 0
  for p in pairs:
    a += p.apl
    n += p.nim
  (a, n)

nbSvg(lengthChart(pairs), &"The {pairs.len} programs that keep Iverson's idea. Read a row as: this many words in APL (square), this many in nimarray (disc). When the two are close, only the signs changed. All together: {aplWords} words against {nimWords}.")

nbHowMade """
**1. Counting.** Both programs of a pair are kept as text: Iverson's line as the lecture prints it, ours as it is in the file that runs. `words` walks through the characters and adds one when a name, a number or an operator begins:
""" & codeOf("pictures.nim", "words") & """

""" & codeOf("", "pairs") & """

**2. Drawing.** One scale for all the rows, a square at one length, a disc at the other, and a line between them:
""" & codeOf("pictures.nim", "lengthChart") & """

**References**

- The programs in APL: Kenneth E. Iverson, [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm).
- The programs in Nim: `iverson.nim`, checked against the answers the lecture prints.
"""

nbText: """
A program that calls another (`subsets`, which the lecture calls `T`) counts it as one word, in both languages. Our
`coefficients` calls `productsOfSubsets` where Iverson writes it out, and is still the longest.

Two rules of APL are not Nim's. APL has **no precedence**: `×` does not
come before `+`, and everything goes from the right. Iverson notes that Horner's way to compute a polynomial then
needs no brackets; in Nim it needs them:

```text
3+x×4+x×2+x×5
```
"""

nbCode:
  let x = arange(4)
  echo 3 + x * (4 + x * (2 + x * 5))
  echo polynomials(asarray(@[3, 4, 2, 5]), x)

nbText: &"""
And APL's lists **start from 1**. The powers of a polynomial start from 0, so the lecture writes `¯1+⍳⍴c` again and
again: {counts["from_zero"].getInt} times, of the {counts["lists"].getInt} times it writes `⍳` at all. In nimarray that is `arange(c.size)`. The
oranges pay for it: `⍳5` is `arange(1, 6)`.

## An inverse from 1967

nimarray cannot invert a matrix yet: linear algebra is [the next phase](../../roadmap/). But the paper of 1967 ends
with a program that does, by Gauss and Jordan's elimination, and it needs nothing but arrays. We translated it line
by line.
"""

nbText: code("inverse")

nbFold "The program of 1967, in APL":
  nbText: "```text\n" & readFile(here / "rec.apl") & "```\n\nFalkoff and Iverson, *The APL\\360 Terminal System*, figure 4."

nbText: """
The two lines that swap rows are almost letter for letter: `a[1,i;⍳s]←a[i,1;⍳s]` is
`a[@[0, i], 0 .. s - 1] = a[@[i, 0], 0 .. s - 1]`. It works because an array between the brackets gives a copy, so
the right side is read before the left is written.

To try it, a matrix from the same paper, `÷¯1+n∘.+n`, which is known to be hard to invert, and whose inverse is made of whole
numbers:
"""

nbCode:
  let h = hilbert(4)
  echo round(inverse(h))
  echo max(abs(h ∙ inverse(h) - eye(4))) < 1e-10     # the matrix times its inverse, against the identity

nbText: """
The authors say that a matrix of 15 by 15 took "about 10 seconds of compute time".

## The way back: from the coefficients to the roots

Going from roots to coefficients took one line. Going back is harder, and the lecture does it by guessing: start from four
different numbers, and correct all four at once, again and again. This is its "elegant method of Kerner":

```text
step:((⍺∘.*¯1+⍳⍴⍵)+.×⍵)÷×/0 1↓(¯1+⍳⍴⍺)⌽⍺∘.-⍺
```

Above the line, the polynomial at each guess `z`. Below it, each guess minus every *other* guess, multiplied. APL turns
each row and drops its first item to leave out "itself minus itself", which is zero. We add the identity matrix, so
that this one zero is a 1 and does no harm:
""" & code("step")

nbSvg(rootsChart(guesses), &"""Finding the roots of {coefficients(ints(@[2, 3, 5, 7]))}: each line is one of four guesses, and each dot a turn. They start from 0, 1, 2 and 3. Two of them already sit on roots, 2 and 3, and never move. The other two jump to {guesses[1][0].int} and {guesses[1][1].int}, then come down on 7 and 5 after {guesses.len - 1} turns.""")

nbHowMade """
`roots` repeats `step`, the line above, and hands back the guesses after every turn. The page asks for the roots of 2, 3, 5 and 7's own polynomial, from 0, 1, 2 and 3:
""" & codeOf("iverson.nim", "roots") & """

""" & codeOf("", "guesses") & """

The chart is a line for each guess. The highest and the lowest number of all turns give the scale:
""" & codeOf("pictures.nim", "rootsChart") & """

**References**

- The method, as the lecture gives it, crediting Kerner: [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm).
- Its other names: [Durand–Kerner method](https://en.wikipedia.org/wiki/Durand%E2%80%93Kerner_method).
"""

nbText: """
The lecture prints `7 5 2 3`. We expected to sort our answer before comparing, since the order of the roots means nothing. There was
no need: the same guesses walk the same way, and nimarray ends with 7, 5, 2, 3 too.

## Three places that do not add up

Iverson argues that a notation one can *run* is better than one on paper, since "a computer can therefore be used to identify
errors". We read both papers in the web copies at jsoftware.com, and running their lines found three errors. For the lecture we then
looked at [a scan of the printed pages](https://www.eecg.utoronto.ca/~jzhu/csc326/readings/iverson.pdf).

**A digit.** To show how primes give common divisors, the lecture takes three numbers, as the exponents of
2, 3, 5 and 7, a column each. On the web the table's last row is `1 3 4`, and the numbers beside it are
18900, 7350 and 3087. They need `1 2 3`, and `1 2 3` is what the printed page has:
"""

nbCode:
  let primes = asarray(@[2, 3, 5, 7])
  let onTheWeb = asarray(@[@[2, 1, 0], @[3, 1, 2], @[2, 2, 0], @[1, 3, 4]])
  let inPrint = asarray(@[@[2, 1, 0], @[3, 1, 2], @[2, 2, 0], @[1, 2, 3]])
  echo prod(primes[_, newaxis] ^ onTheWeb, 0)
  echo prod(primes[_, newaxis] ^ inPrint, 0)

nbText: """
**A number.** On the web a polynomial is evaluated at six points, `1 3 3 1 P 0 1 2 3 4 5`, with five answers: 1, 8, 27, 64, 125.
Six points give six:
"""

nbCode:
  echo polynomials(asarray(@[1, 3, 3, 1]), arange(6))

nbText: """
In print the points are five, `0 1 2 3 4`. The 5 is only in the copy.

**A sign.** The web copy of the paper of 1967 gives the series for *e* to the power `x` as `+/(x*n-1)×!n-1`. Each power should be *divided* by the
factorial, as the same paper does on other pages. With `x` = 2 and ten terms:
"""

nbCode:
  let powers = 2.0 ^ arange(10)
  let factorial = cumulativeProd(arange(1, 10), includeInitial = true)      # 1, 1, 2, 6, 24, ...
  echo sum(powers * factorial)
  echo sum(powers / factorial), ", and exp(2) is ", exp(asarray(2.0))

nbText: """
So the lecture was right both times, and the two slips came with the copy. For the sign we cannot say: we have not seen
the report of 1967 in print.

## What was checked, and what was not
""" & &"""
- The {everyExample.len} answers and the four roots, against what the lecture prints, and nine more programs against loops
  or known answers, on the three targets. The answers come from the web copy, and were looked up in the scan too: all
  {everyExample.len} are the same there.

"""  & "```text\n" & targets.join("\n") & "\n```\n" & """

- The APL lines were not run: we had the printed answers, and did not install an APL. In the tables a line has a
  name where the lecture writes out a number.
- Not translated: the sections on permutations and on graphs, and the formal proofs of section 4.
- Everything ran on the reference backend, not on the tape that records.
- The words in the chart are our own measure, and a rough one.

## What this taught nimarray

Nothing changes in `src/`. The lessons are carried out or filed:

1. **A table of every pair is the idiom to teach.** It is the one idea most of these programs needed. The
   [user guide](../../guide/) now shows it beside `newaxis`.
2. **Factorials and binomials** are missing, and are not in the standard: SciPy has them, in `scipy.special`. Filed in
   the [roadmap](../../roadmap/), among the questions of the phase that uses the library.
3. **The inverse of 1967 is a first test for the real one.** The step *Solving a linear system* now points to it: its own must
   agree with this one, and be faster.
4. **No operators that take functions.** A `reduce` or an inner product with any Nim function would follow APL, but it
   would not be in the standard, and a backend could not run a function it does not know. We leave it out.
5. **A text that prints its answers is a referee.** The [guidelines of side quests](../../side-quests/) say so now.

Two side quests are proposed:

- **Proofs that run.** Section 4 of the lecture proves identities step by step, and every step can be run. Check them all on
  random arrays: a new kind of test for nimarray, which needs no answers from NumPy. It takes the free place of the short list.
- **Graphs in a matrix.** The lecture stores a graph as a table of zeros and ones, and finds what is reachable, and a tree that spans
  it, in a line or three. With nimarray, and drawn.

## Sources

- Kenneth E. Iverson, [*Notation as a Tool of Thought*](https://www.jsoftware.com/papers/tot.htm), the Turing Award lecture of 1979,
  *Communications of the ACM* 23 (8), August 1980, read at jsoftware.com, and in
  [a scan of a printed edition](https://www.eecg.utoronto.ca/~jzhu/csc326/readings/iverson.pdf), where it starts on page 339. The lecture credits the method for the roots to Kerner.
- A. D. Falkoff and K. E. Iverson, [*The APL\\360 Terminal System*](https://www.jsoftware.com/papers/APL360TerminalSystem.htm), IBM Research
  Report RC-1922, 16 October 1967, read at jsoftware.com.
- The Array API standard, [2025.12](https://data-apis.org/array-api/latest/), for what it names and what it leaves out.
- This repository: [The first arrays](../the-first-arrays/), which tells who Iverson was to arrays and proposed this quest, and
  [A write that is not lost](../a-write-that-is-not-lost/), for arrays between the brackets.
"""

nbSave
