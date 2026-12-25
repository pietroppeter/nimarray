## devlog: 25 Dec 2026 S side.12 | Fortran 90, the array language in plain sight | In 1991 the oldest language for numbers learned to work on whole arrays. We ran the examples printed in its standard next to nimarray, read the committee's minutes, and found that one of its programs does the opposite of what it says.
## kind: side
import std/[strutils, strformat, os, json, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import data/fortran_90_in_plain_sight/[examples, answers, ising, check, pictures]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "fortran_90_in_plain_sight"
let targets = readFile(here / "targets.txt").strip.splitLines
let everyExample = examples()
let checked = checkFortran()

proc nimLines(file, name: string): seq[string] =
  ## A procedure of a file of the data folder, as it is in the repository.
  let source = readFile(here / file).splitLines
  var i = 0
  while i < source.len and not source[i].startsWith("proc " & name & "*("): inc i
  doAssert i < source.len, file & " has no " & name
  result.add source[i]
  for j in i + 1 ..< source.len:
    if source[j].len > 0 and not source[j].startsWith(" "): break
    result.add source[j]
  while result[^1].len == 0: discard result.pop

proc nimCode(file: string; names: varargs[string]): string =
  "```nim\n" & names.mapIt(nimLines(file, it).join("\n")).join("\n\n") & "\n```\n"

proc fortranOf(name: string): string =
  ## The line of examples.f90 under the mark with that name.
  let source = readFile(here / "examples.f90").splitLines
  for i, line in source:
    if line.strip == "! ---- " & name:
      result = source[i + 1].strip
      result.removeSuffix("&")
      return result.strip
  doAssert false, "examples.f90 has no " & name

proc shown(a: Array): string =
  ## An answer on one line; a long float is cut.
  proc number(x: float): string =
    if x == float(int(x)): $int(x) else: formatFloat(x, ffDecimal, 4).strip(leading = false, chars = {'0'})
  let numbers = toFloats(astype(a, dtFloat64))
  if a.dtype == dtBool and a.ndim == 0: return (if numbers[0] == 1.0: " `true`" else: " `false`")
  let perRow = if a.ndim == 2: a.shape[1] else: max(numbers.len, 1)
  var rows: seq[string]
  for i in countup(0, numbers.len - 1, perRow):
    rows.add "`" & numbers[i ..< i + perRow].mapIt(number(it)).join("\u00A0") & "`"
  (if rows.len > 1: "<br>" else: " ") & rows.join("<br>")

proc lines(verdict: Verdict; leave: seq[string] = @[]) =
  ## The table of the examples with that verdict: Fortran above, nimarray under it.
  type Row = object
    line: string
  var rows: seq[Row]
  for e in everyExample:
    if e.verdict == verdict and e.name notin leave:
      let nim = nimLines("notes.nim", e.name)[1 .. ^1].mapIt("`" & it.strip & "`").join("<br>")
      rows.add Row(line: e.asks & ":<br>`" & fortranOf(e.name) & "`<br>" & nim & "<br>both answer" & shown(e.got))
  let t = tabella(rows):
    colsLabel {"line": "in Fortran 90, then in nimarray"}
    fmtMarkdown "line"
    optCssTheme()
  nbTable t

proc count(v: Verdict): int = everyExample.countIt(it.verdict == v)

let functions = parseJson(readFile(here / "functions.json"))["functions"].getElems
proc howMany(v: string): int = functions.countIt(it["verdict"].getStr == v)
let events = parseJson(readFile(here / "committee.json"))["events"].getElems
let lineage = parseJson(readFile(here / "lineage.json"))["rows"].getElems

# ---- the two magnets, with the same random numbers
const side = 24
let chance = chances(0.125, 0.015625, 0.001953125)      # a chance of 1 in 8, 64 and 512
proc percent(cube: Array): int = (100 * alikePairs(cube) + 3 * cube.size div 2) div (3 * cube.size)
proc layer(cube: Array; title: string): pictures.Slice = sliceOf(cube, title, $percent(cube) & "% alike")

let printedRun = block:
  var random = lehmer()
  var cube = draw(random, side) < 0.5
  var got = @[layer(cube, "start")]
  for turn in 1 .. 21:
    cube = transition(cube, chance, draw(random, side))
    if turn in [20, 21]: got.add layer(cube, "turn " & $turn)
  got
let halvesRun = block:
  var random = lehmer()
  var cube = draw(random, side) < 0.5
  let white = chessboard(side)
  var got = @[layer(cube, "start")]
  for turn in 1 .. 20:
    cube = transitionInHalves(cube, chance, draw(random, side), white)
    if turn in [3, 20]: got.add layer(cube, "turn " & $turn)
  got

let printedTurns = block:
  var t: array[2, Turn]
  for x in isingAsPrinted:
    if x.turn == 0: t[0] = x
    if x.turn == 200: t[1] = x
  t
proc share(t: Turn): int = (100 * t.alike + 2592) div 5184

nbText: &"""
Say "a language for whole arrays" and people think of APL, MATLAB or NumPy. Fortran is remembered for its loops. Yet
in 1991, four years before Python had an array, its new standard, Fortran 90, let a program write `A = B + C` for
matrices, take every second column with `A (:, 1:N:2)`, and add only the positive numbers with
`SUM (H, MASK = H .GT. 0.0)`. An earlier post, [*The first arrays*](../the-first-arrays/), met it only in passing, and left open
where its committee took the ideas from.

This one opens the [final text of the standard](https://wg5-fortran.org/N001-N1100/N692.pdf). It has a long appendix of worked examples, and we
ran them: in Fortran, with a compiler of today, and in nimarray.

## What we found

- **All {everyExample.len} examples agree.** {count(sameLine)} are the same line under other names; {count(otherRoad)} take another road.
- **{howMany("lacks")} of the {functions.len} array functions of Fortran 90 have no counterpart in the Array API standard**, and {howMany("part")} more are there without
  an argument Fortran has. One word, `MASK`, explains most of it.
- **The array features grew up on parallel machines.** A member of the committee names one that shaped them, a British computer of 4096
  small processors called the DAP. The spelling is closest to the Fortran that Burroughs made for its own supercomputer.
- **The committee took things out as well.** One of them, a diagonal that is a view of its matrix, is something nimarray
  still has to build.
- **The program meant to show arrays off is wrong, and it took running it to see.** It should bring neighbours into agreement. It
  sets them against each other.

## How to read Fortran 90, in one minute

1. **Positions start from 1**, and a range includes its end: `B (9:1:-2)` is items 9, 7, 5, 3, 1. In nimarray that is `b[8 .. 0 | -2]`: it starts from 0, and includes its end too.
2. **A bare `:` is a whole axis**, `_` in nimarray.
3. **`DIM = 1` is axis 0.** Axes count from 1 as well.
4. **`.GT.` is `>`**, `(/ 1, 2 /)` is a list, and `**` is a power.
5. **A matrix is stored column by column.** It shows only when a list is poured into a matrix, or read out of one.

## The same line, other names

In each row, the first line is Fortran's and the second is nimarray's.
"""
lines(sameLine, @["sumOfProducts", "howManyAbove", "chosen", "timesMatrix"])

nbText: """
Look at the last one. `CSHIFT` by 2 turns a list to the *left*, and our `roll` by 2 turns it to the *right*, so one of them needs a
minus. Both are "a shift by two", and nothing warns a person who carries a formula from one to the other.

And look at the polynomials: a line written for one number works on a whole column. The standard explains why with a word:

> scalars are interpreted as being broadcast to a conforming array

*Broadcast* is the word NumPy uses, and it is older than this text too: we will meet it in 1980.

## Another road

Here the Array API standard, and nimarray with it, lacks the idea or has it under another form.
"""
lines(otherRoad, @["byColumns", "lowestAbove", "gatheredPadded"])

nbText: """
Three of these are worth a stop.

**A sum with a mask.** Fortran's `SUM`, `PRODUCT`, `MAXVAL` and their family take a `MASK`: add only these. In nimarray the mask goes
between the brackets and `sum` never hears of it. For one total that is as short. For *a total per row* it is not, because
the rows of a mask have different lengths, and there the way is `where`, with a zero in the empty places:
"""

nbCode:
  let scores = asarray(@[@[85, 76, 90, 60], @[71, 45, 50, 80], @[66, 45, 21, 55]])
  echo sum(scores[scores > 60])                      # SUM (T, MASK = T .GT. 60)
  echo sum(where(scores > 60, scores, 0), 1)         # SUM (T, DIM = 2, MASK = T .GT. 60)

nbText: """
**The largest of nothing.** `MAXVAL` of an empty array is, by the standard, the most negative number there is, so a maximum over no
items is harmless. In NumPy and in nimarray it is an error. Both are defensible; it is the same question as the sum of nothing, which everybody
agrees is 0.

**Rows and columns.** `Z (U, W)`, with two lists of positions, is a *block*: these rows, those columns. NumPy takes the two lists in pairs,
and nimarray has a name for each ([decision 0048](../../decisions/#0048-an-array-between-the-brackets-is-a-mask-or-a-list-of-positions)).
"""

nbCode:
  let z = arange(35).reshape(@[5, 7])
  let rows = asarray(@[0, 2, 1])
  let cols = asarray(@[1, 0, 2])
  echo z.blockAt(rows, cols)                         # Fortran's Z (U, W): a block
  echo z.pointsAt(rows, cols)                        # NumPy's: three items, in pairs

nbText: &"""
## All {functions.len}, against the standard of today

Of the array functions that Fortran 90 added, the Array API standard has {howMany("has")} outright. This is the rest.
"""

block:
  type Row = object
    names, missing: string
  var rows: seq[Row]
  for f in functions:
    if f["verdict"].getStr != "has":
      rows.add Row(names: "`" & f["fortran"].getStr & "`<br>" & (if f["standard"].getStr.len > 0: f["standard"].getStr else: "no counterpart"),
                   missing: f["missing"].getStr)
  let t = tabella(rows):
    colsLabel {"names": "Fortran 90, then the Array API", "missing": "what the second lacks"}
    fmtMarkdown ["names", "missing"]
    optCssTheme()
  nbTable t

nbText: "The " & $howMany("has") & " it has: " & functions.filterIt(it["verdict"].getStr == "has").mapIt("`" & it["fortran"].getStr & "`").join(", ") & """.

`PACK` with a `VECTOR` is the clever one. A mask gives a list whose length nobody knows until the program runs, which is why the
Array API standard lets a library leave masks out. Fortran's optional `VECTOR` fills the list up to a length known in advance.

## Where the committee found them

*The first arrays* asked whether they came from APL. The standard names no source, but a member of the committee does. John Reid, who
proposed several array features, [wrote in 1992](https://www.numerical.rl.ac.uk/media/reports/rRAL92017.pdf):

> Their design was much influenced by early experience [...] on the ICL DAP, a SIMD machine consisting of a 64x64 array of bit processors

**A computer of 4096 processors.** In the DAP one instruction went to 4096 small processors at once. In [its Fortran](https://archive.org/details/NASA_NTRS_Archive_19860009181) a table of true and false chooses
what an assignment changes, and there are a `MERGE` and shifts in a circle or off the edge. One link has a name. Alan Wilson worked for ICL, its maker, and sat in the committee's
array subgroup. In 1979 Wilson [told the British Fortran group](https://fortran.bcs.org/1979/min791105.html) how sorting and Fourier transforms can be done with shifts of a whole list, and that a proposal would follow.
Today they are `CSHIFT` and `EOSHIFT`.

**A Fortran for one supercomputer.** The Burroughs Scientific Processor was a supercomputer designed to work on many numbers at once. The document on
[its Fortran](https://archive.org/details/bitsavers_burroughsB_2429822) has no date; it speaks of the *proposed* new standard with `IF`, `THEN` and `ELSE`, so it was
written before Fortran 77 was adopted. Beside Fortran 90:
"""

block:
  type Row = object
    idea, both: string
  var rows: seq[Row]
  for r in lineage:
    let bsp = r["bsp"].getStr
    let f90 = r["f90"].getStr
    rows.add Row(idea: r["idea"].getStr, both: "`" & bsp & "`<br>" & (if f90.len == 0: "taken out" else: "`" & f90 & "`"))
  let t = tabella(rows):
    colsLabel {"idea": "the idea", "both": "Burroughs, then Fortran 90"}
    fmtMarkdown "both"
    optCssTheme()
  nbTable t

nbText: """
The draft that the committee had in [April 1981](https://fortran.bcs.org/1981/min810406.html) is closer still: it says `OTHERWISE`, and `-*` for an axis read backwards, both as Burroughs did. We found
nobody who says that one came from the other.

**A survey, in January 1980.** John R. Rice, for a working group on numerical software, [listed what languages for numbers
should offer](https://archive.org/details/DTIC_ADA083815). Parts of arrays are there, "included in several languages" and "proposed for the next revision of
Fortran". So is this:

> constants should be "broadcast" within array expression so that, for example, 3 can be used for the array with all elements = 3

That is fifteen years before the word reaches Python's mailing list, where *The first arrays* had found it; that post now says so.
Among Rice's sources is VECTRAN, a proposal from IBM by G. Paul and W. Wilson. A George Paul from the United States is the one who
presents the array extensions to the international experts in 1984.

**And APL?** It was in the room. "Can we get some ideas from APL?", somebody asks in Turin in 1979, and in 1982 Alan Clarke, explaining the plans to British users, writes that
"[research on languages such as Vectran and APL](https://fortran.bcs.org/1982/min820913.html) can be drawn upon".
"""

nbMermaid("""
flowchart TD
  DAP["ICL DAP Fortran<br>1979"] --> F["Fortran 90<br>1991"]
  BSP["Burroughs BSP Fortran<br>1970s"] -.-> F
  VEC["IBM VECTRAN<br>1970s"] -.-> F
  APL["APL<br>1967"] -.-> F
""", "Where the array features of Fortran 90 come from. The full arrow is in the words of a committee member: masks and shifts on a parallel machine. The dotted ones are likely, and nobody we read says that they were used: the spelling of sections and WHERE (Burroughs), a proposal by the person who later presented the features (VECTRAN), and an example everybody knew (APL).")

nbText: """
What the family shares is a kind of machine. APL wanted a better notation. These Fortrans wanted to keep many processors busy, and
a whole-array line says "all at once" where a loop says "one after the other". The standard gives both reasons: a "more
concise and higher level language", and "optimization of array operations on many computer architectures".

## Thirteen years of meetings

The text was written by an American committee, X3J3, and discussed about once a year by a group of international experts. The experts' minutes are online. So are those of the British
Computer Society's Fortran group (BCS in the table), to which Wilson and Reid reported from inside the committee. Arrays, from the first meeting to the last text:
"""

block:
  type Row = object
    what: string
  var rows: seq[Row]
  for e in events:
    rows.add Row(what: "**" & e["when"].getStr & ", " & e["where"].getStr & "** ([" & e["n"].getStr & "](" & e["url"].getStr &
      "))<br>" & e["what"].getStr)
  let t = tabella(rows):
    colsLabel {"what": "when, where, and what the minutes say"}
    fmtMarkdown "what"
    optCssTheme()
  nbTable t

nbNote("""
In Geneva somebody asks why there is no *operator* for the matrix product. George Paul answers that there is "a lack of available new, suitable symbols".
So `MATMUL` is a function. In 2026 a keyboard still has no better sign, but a source file can hold one: nimarray writes `a ∙ b`.
""", nkReference, "The missing symbol")

nbText: """
### What was taken out

`IDENTIFY` gave a name to any regular set of items, with no copy. Burroughs had it as `ARRAY DIAG (I = 1:100) = A (I, I)`: a diagonal that *is* the matrix, seen
differently. In Halifax somebody asks to keep it: "Need skewed sections". But Reid had [warned](https://fortran.bcs.org/1986/min860317.html) that it "may seriously inhibit optimization": when the same numbers have two names,
a compiler must be careful. It went, and pointers, which came in its place, cannot point at a diagonal.

An array with strides can. A diagonal steps one row and one column at a time, so its stride is the two strides added:
"""

nbCode:
  let square = arange(16).reshape(@[4, 4])
  let flat = reshape(square, @[16])                  # a view: the same 16 numbers in a row
  let diagonal = flat[0 .. ^1 | 5]          # every fifth of them
  echo diagonal
  square[2, 2] = 100
  echo diagonal                                      # it saw the change

nbText: &"""
This trick works because `square` lies in memory without gaps. A real `diagonal` that is a view would work on any array, and
nimarray has not built its own yet.

## The magnet that would not

The longest example is a whole program: the Ising model, a magnet made of a cube of tiny arrows, each up or down. The standard
says what it should do:

- every arrow looks at its six neighbours, and all arrows decide at the same moment;
- if three or fewer agree with it, it flips;
- if four, five or six agree, it flips only by a small chance.

"The rule seems to promote neighborhood alignments", says the text. Six neighbours for each arrow, and not one loop over them. In Fortran, the heart of it:

```text
COUNT = CSHIFT (ONES, -1, 1) + CSHIFT (ONES, 1, 1) &
      + CSHIFT (ONES, -1, 2) + CSHIFT (ONES, 1, 2) &
      + CSHIFT (ONES, -1, 3) + CSHIFT (ONES, 1, 3)
WHERE (.NOT. ISING) COUNT = 6 - COUNT
THRESHOLD = 1.0
WHERE (COUNT .EQ. 4) THRESHOLD = P (4)
WHERE (COUNT .EQ. 5) THRESHOLD = P (5)
WHERE (COUNT .EQ. 6) THRESHOLD = P (6)
FLIPS = RAND (N) .LE. THRESHOLD
WHERE (FLIPS) ISING = .NOT. ISING
```

In nimarray three of those lines become a look-up in a table: `chances[alike]`.
""" & nimCode("ising.nim", "flips", "transition") & &"""

The program compiles today exactly as printed in 1991. We gave it a cube of 12 by 12 by 12 and chances of 1 in 8, 64 and 512, and counted the pairs of neighbours that agree. At the start, at random, {share(printedTurns[0])}% do.
After 200 turns: **{share(printedTurns[1])}%**. The magnet has fallen apart into a chessboard, in Fortran as in nimarray.
"""

nbSvg(slicesPicture(@[("As printed: all arrows at once", printedRun), ("Repaired: one colour of a chessboard, then the other", halvesRun)]),
  &"One layer of a cube of {side} by {side} by {side}, in nimarray. A filled tile is an arrow up, an empty one is down. Under each: how many pairs of neighbours, in the whole cube, agree. Top row: from noise to a chessboard, and one turn later every tile has changed to its opposite. Bottom row: same start, same random numbers, and the arrows gather in regions.")

nbHowMade """
Three steps: make the cube, turn it, and draw one layer of it.

**1. The cube and its turns.** `draw` fills a cube with random numbers from 0 to 1, and an arrow is up where the number is below a half. Every turn takes
a new cube of random numbers and one step of the program. `Lehmer` starts from the same seed for both rows, so the start is the same and so is the luck. We keep the start and two later
turns of each.
""" & codeOf("", "chance", "printedRun", "halvesRun") & """

`transition` is above the picture, `transitionInHalves` a little below it. The random numbers come from a generator of one multiplication, small enough
to write in Fortran too, so that both languages get the same ones:
""" & codeOf("ising.nim", "Lehmer", "lehmer", "draw") & """

**2. The number under each layer.** `roll` moves the cube by one step along an axis, so each arrow lies on its neighbour, and `==` compares all the pairs at once. The cube has no edges: the last
arrow is a neighbour of the first.
""" & codeOf("ising.nim", "alikePairs") & codeOf("", "percent") & """

**3. The picture.** `cube[0, _, _]` is the first layer, 24 by 24 bools. The picture is SVG, written as text by the page when it is built: a filled tile is a small rectangle, and tiles that touch in a row
become one, to keep the text short.
""" & codeOf("pictures.nim", "sliceOf", "slicesPicture") & """

**References**

- The program: section C.13.2.3 of [the Fortran 90 standard](https://wg5-fortran.org/N001-N1100/N692.pdf).
- The repair, one colour of the chessboard and then the other: Norman Margolus, [*Crystalline Computation*](https://arxiv.org/abs/comp-gas/9811002).
- The random numbers, 16807 times the last one, modulo 2³¹ − 1: Stephen Park and Keith Miller, [*Random number generators: good ones are hard to find*](https://doi.org/10.1145/63039.63042), 1988.
- The shape of the tiles: [paths in SVG](https://www.w3.org/TR/SVG2/paths.html).
"""

nbText: """
Why? "All at the same moment" is the trap. Think of two neighbours that disagree, one up and one down, both at odds with most of the arrows around them. Each
decides to change, at the same moment as the other: they disagree again. A chessboard, where *everybody* disagrees with everybody, turns into its negative at every turn, for ever.

The cure is an old one for such models: colour the cube like a chessboard and let the white arrows decide first, then the black ones. No
two neighbours have the same colour, so nobody decides while a neighbour is deciding.
""" & nimCode("ising.nim", "chessboard", "transitionInHalves") & &"""

Now {halvesRun[^1].note.replace(" alike", "")} of the pairs agree after 20 turns. The standard's text was careful: the rule "*seems* to". And as an
example of arrays the program is as good as ever. But "all at once" is what whole arrays are best at, so an array program walks into this trap where a
plain loop, which changes one arrow at a time, does not.

## What was checked, and what was not

- The {everyExample.len} examples in gfortran 13.3 and in nimarray, on the three targets. Where the standard prints an answer, gfortran gives the same.
- The Ising cube with the same random numbers in both languages, for 200 turns: the same number of arrows up, and of pairs that agree, at the six turns we compared.

""" & "```text\n" & targets.join("\n") & "\n```\n" & """

- The program as printed uses the compiler's own random numbers, so the exact counts differ from a machine to another. We tried one size and one
  set of chances.
- Of the American committee we read what British members reported, from 1979 to 1988, and not its own minutes. "Proposed" means that they presented it: an idea may be older.
- The Burroughs document and the minutes of Halifax were read from the text of a scan. What the DAP's Fortran had, we know from a report about it.

## What this taught nimarray

Nothing changes in `src/`. The lessons are filed or carried out:

1. **A diagonal should be a view**, as Burroughs had it. The step *Products, norms and what needs no decomposition* of the [roadmap](../../roadmap/) now asks for it.
2. **No `MASK` argument.** The brackets say it for a total and `where` says it per row or per column. The [user guide](../../guide/) now shows the second, which is less obvious.
3. **`Z (U, W)` as a block has old company**: Burroughs, Fortran 90, and then Julia and R. It was one more fact against pairs in the review of decision 0048, which now gives the block a name, `blockAt`.
4. **A roll is not a `CSHIFT`.** The guide now says which way `roll` turns.
5. **Run the example, then look at the picture.** The numbers of the Ising program agreed between two languages at every turn, and both were wrong
   about magnets. The [guidelines of side quests](../../side-quests/) say so now.

Two side quests are proposed:

- **Where does a magnet melt?** The repaired Ising cube, warmed slowly until the regions dissolve: a known temperature to find, with nothing but arrays.
- **A diagonal, and other skewed views.** What `IDENTIFY` could name that brackets cannot: diagonals, sliding windows, the blocks of a matrix, all with strides alone, and drawn.

## Sources

- [Fortran 90](https://wg5-fortran.org/N001-N1100/N692.pdf), the final text of the international standard (WG5 N692, 1991). Array sections are in 6.2.2, the functions
  in 13.13, the examples and the Ising program in C.13.
- The minutes and resolutions of the Fortran experts, each linked in the table above, from [the archive of WG5](https://wg5-fortran.org/documents.html).
- [The minutes of the Fortran group of the British Computer Society](https://fortran.bcs.org/archive.php), 1979 to 1988, with the reports of Alan Wilson and John Reid on the American committee.
- John Reid, [*The advantages of Fortran 90*](https://www.numerical.rl.ac.uk/media/reports/rRAL92017.pdf), Rutherford Appleton Laboratory, 1992. The sentence on the DAP is in section 5.
- Burroughs Scientific Processor, [*Implementation of FORTRAN*](https://archive.org/details/bitsavers_burroughsB_2429822), undated.
- John R. Rice, [*Programming Language Facilities for Numerical Computation*](https://archive.org/details/DTIC_ADA083815), Mathematics Research Center, University of Wisconsin, January 1980.
- [A report for NASA on the ICL DAP](https://archive.org/details/NASA_NTRS_Archive_19860009181), December 1985.
- The Python array API standard, 2025.12: [indexing](https://data-apis.org/array-api/latest/API_specification/indexing.html).
- Norman Margolus, [*Crystalline Computation*](https://arxiv.org/abs/comp-gas/9811002), on updating a magnet as a chessboard.
"""

nbSave
