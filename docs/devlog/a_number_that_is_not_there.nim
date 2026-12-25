## devlog: 25 Dec 2026 K side.8 | A number that is not there | Three ways to say that a value is missing, a sentinel, NaN and a mask: a week of temperatures to tap, a masked array in under forty lines, and the ten months in which NumPy had missing values.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import nimarray
import data/a_number_that_is_not_there/[masked, week, check, luggage, milan]
import data/what_does_a_plus_b_times_c_cost/chart

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/what_does_a_plus_b_times_c_cost/chart.nim", "The bar chart, from the post What does a + b * c cost?")

let here = docsDir / "devlog" / "data" / "a_number_that_is_not_there"
let measured = parseJson(readFile(here / "measured.json"))
let answers = parseJson(readFile(here / "semantics.json"))
let history = parseJson(readFile(here / "history.json"))
let targets = readFile(here / "targets.txt").strip.splitLines

proc part(file, first, last: string): string =
  ## The lines of `file` from the one that starts with `first` up to the one before the next
  ## that starts with `last`, as a fence.
  var on = false
  for line in readFile(here / file).splitLines:
    if on and line.startsWith(last): break
    if line.startsWith(first): on = true
    if on: result.add line & "\n"
  doAssert result.len > 0, file & " has no line starting with " & first
  "```nim\n" & result.strip & "\n```\n"

proc nim(n: int; who, what: string): float =
  for r in measured["nim"]:
    if r["n"].getInt == n: return r[who][what].getFloat
  doAssert false
proc numpy(n: int; what: string): float =
  for r in measured["numpy"]:
    if r["n"].getInt == n: return r[what].getFloat
  doAssert false
proc ns(x: float): string =
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
const million = 1_000_000
let toyLines = block:
  var n = 0
  for line in readFile(here / "masked.nim").splitLines:
    if line.strip.len > 0 and not line.strip.startsWith("#"): inc n
  n

proc carried(target, what: string): string =
  ## What luggage.nim printed on a target for one of its questions.
  for line in targets:
    let f = line.split(" | ")
    if f[0] == target and f[1].startsWith("NA "):
      for piece in f[1].split(", "):
        if piece.startsWith(what & " ") and piece[what.len + 1 .. ^1].allCharsInSet(Digits): return piece[what.len + 1 .. ^1]
  doAssert false, target & ": " & what

nbText: """
A thermometer writes a number every day, and on Wednesday it breaks. An array is a box of
numbers with no empty places in it, so what goes in Wednesday's place? There are three old
answers. Tap a day to lose it, tap again to find it, and ask another question:
"""

nbInteractive("week", drawWeek(@[false, false, true, false, false, false, false]), """
**One week, stored three ways, with nimarray's answer under each.** Purple is a day that was lost.
With every day in place, all three agree: the mean is 22. The temperatures are invented.
""")

nbHowMade """
**1. One week, three arrays.** The temperatures and the list of lost days become a sentinel, a NaN or a mask with one `where` each. `ask` puts the question to nimarray, and the answer is judged beside the one of the mask. Then the tiles are written, purple where a day is lost:
""" & codeOf("week.nim", "ask", "drawWeek") & """

`drawWeek` uses two procedures called `ask`: this one, for plain arrays, and one for the masked array of the post, `masked.nim`.

**2. A tap.** The page draws the first week when it is built. In the browser the same `drawWeek`, compiled with `nim js`, runs again after every tap:
""" & codeOf("app.nim", "render", "for root") & """

**References**

- The masked array follows [`numpy.ma`](https://numpy.org/doc/stable/reference/maskedarray.generic.html).
- What NaN answers in a sum and in a comparison: W. Kahan, [Lecture Notes on the Status of IEEE Standard 754](https://people.eecs.berkeley.edu/~wkahan/ieee754status/IEEE754.PDF).
- The temperatures are invented.
"""

nbNote(&"""
- **A sentinel lies when somebody forgets.** One -9999 in a week turns a mean of 22 into about -1410.
- **NaN speaks up in arithmetic, and goes quiet in a comparison.** It costs nothing to store, and only floats have it.
- **A mask works for every dtype and keeps what it hides.** The price is a second array, which every operation has to carry.
- **Two questions hide in "missing".** Is it a number I do not *know*, or one I want to *skip*? A file from Milan, 1788, writes both as -9999. NumPy put missing
  values in its array in August 2011, and took them out ten months later without having agreed.
- **nimarray needs nothing new.** A masked array is a toy of {toyLines} lines on top of it, and agrees with `numpy.ma` on both
  backends and on the three targets. The proposal is to leave it on top.
""", nkDone, "What was found")

nbText: """
## A number that means "no number"

The oldest way needs no help from anybody: pick a value nobody would measure, and write in the
manual what it means. It is called a **sentinel**. -9999 is a common one for weather, -99 for the
answers to a survey.

The danger is that it is still a number. This is the example that Mark Wiebe and Nathaniel Smith
gave in 2012, three incomes with the second one missing:
"""

nbCode:
  let income = asarray(@[15000, -99, 30000])
  echo mean(income)                      # a reasonable income, and wrong
  echo mean(income[income != -99])       # the mean of the two we have

nbText: """
The first answer looks fine, which is the problem. The person who computes has to remember the
manual at every line.

A sentinel also takes a value away. Among whole numbers of 32 bits, R gives up the lowest one: its
missing integer *is* -2147483648, and every addition of integers in R looks for it, before and after. In
eight bits there are 256 values, a photograph uses them all, and none can be spared.

And some files give up on numbers altogether. NASA's table of the temperature of the Earth has a column for each month, and
for December 2026, which is not over, it says `***`. A person reads that at once. An array of numbers cannot hold three stars.

## Not a number

A float has room for this. Some patterns of its 64 bits are not numbers at all, and all of them
are called NaN, *not a number*. It is what 0 / 0 gives, and arithmetic hands it on:
"""

nbCode:
  let t = asarray(@[21.0, 23.0, NaN, 25.0])
  echo t + 1
  echo mean(t)
  echo t == t                            # not even equal to itself
  echo t > 22                            # false: but was that day cold, or lost?

nbText: """
The mean refuses to give a number, so nobody is fooled. But the last line is a trap. A
comparison has to say true or false, and with NaN it says false. Count the days over 22, and the lost
one is quietly counted as a cool one. (Ask the figure above.)

To skip the holes you say so. There are two ways, and the second keeps the shape:
"""

nbCode:
  echo mean(t[not isnan(t)])
  echo sum(where(isnan(t), 0, t)) / countNonzero(not isnan(t))

nbText: """
It was made this way on purpose. William Kahan, who shaped the standard for floats, tells that Konrad Zuse tried something
similar in the late 1930s, and that Seymour Cray built "Indefinites" into a computer of 1963. Nobody used them, "because they trap when
touched": the program stopped. A NaN lets the program go on, and be judged at the end. Its rules were settled in 1977, for a
chip of Intel's. Even `x == x` being false has a reason: it was the one simple way to find a NaN in a language that had no `isnan`.

### What a NaN carries

Not all NaNs are alike. Eleven of the bits mark it, and most of the others are free.
R uses them: its missing number, `NA`, is a NaN with **1954** written at the end. That is close to what the bits were for: Kahan wanted notes there on where a NaN was born, and
says that one kind of NaN was meant, among other things, for "data missing from statistical collections". The function that
makes it is short enough to quote, from R's `arithmetic.c`:

```c
static double R_ValueOfNA(void)
{
    volatile ieee_double x;
    x.word[hw] = 0x7ff00000;
    x.word[lw] = 1954;
    return x.value;
}
```

So R can tell "nobody measured it" from "0 / 0", and adding still costs one instruction of the
processor, which carries the bits along. We put a NaN with the same 1954 in a nimarray array
and read its last 32 bits after some sums:
"""

const (nimC, nimRelease, nodeJs, nimony) = ("Nim 2.4.4, C", "Nim 2.4.4, C, -d:release", "Nim 2.4.4, JavaScript on Node", "Nimony 26f2211")
nbText: &"""
| | C | C, optimised | Nimony | JavaScript |
|---|---:|---:|---:|---:|
| `NA` | {carried(nimC, "NA")} | {carried(nimRelease, "NA")} | {carried(nimony, "NA")} | {carried(nodeJs, "NA")} |
| `NA + 1` | {carried(nimC, "NA + 1")} | {carried(nimRelease, "NA + 1")} | {carried(nimony, "NA + 1")} | {carried(nodeJs, "NA + 1")} |
| `NA + NaN` | {carried(nimC, "NA + NaN")} | {carried(nimRelease, "NA + NaN")} | {carried(nimony, "NA + NaN")} | {carried(nodeJs, "NA + NaN")} |
| `NaN + NA` | {carried(nimC, "NaN + NA")} | {carried(nimRelease, "NaN + NA")} | {carried(nimony, "NaN + NA")} | {carried(nodeJs, "NaN + NA")} |

`NA + 1` is still 1954 on the three that make C. When both sides are NaN, one of the two notes survives, and **which one changes when
the compiler optimises**. In JavaScript the note is lost as soon as `NA` is
in an array, and turns up again in one sum. R's own manual
warns of this: which of the two comes out "may depend on the R platform". So the note is
good for a language that controls how it is compiled. nimarray, on three targets, cannot promise it.

## A mask beside the numbers

In September 1999 Paul Dubois, who looked after Numeric at the Lawrence Livermore laboratory, wrote to
Python's matrix list about "what I call Masked Arrays; that is, arrays that have an optional
mask that indicates missing values. This *is* part of my day job". The code was attached, and one idea
in it does all the work. Before an operation, **fill each hole with a number that does no harm**;
then compute as always; then put the holes back:

```python
def __call__ (self, a, b):
    d1 = filled(a, self.fill)
    d2 = filled(b, self.fill)
    m = mask_or(getmask(a), getmask(b))
    if m is None:
        return self.f(d1, d2)
    else:
        return MA(self.f(d1,d2), m)
```

For a sum the harmless number is 0. For a product it is 1. For the largest, it is minus infinity.

Here is the same idea as a toy with nimarray, outside the library. Two arrays:
"""

nbText: part("masked.nim", "type Masked", "proc masked")
nbText: "An operation on pairs: the answer is gone if either number was."
nbText: part("masked.nim", "proc `+`", "proc `-`")
nbText: "And many numbers into one, along any axes, with the holes filled first:"
nbText: part("masked.nim", "proc filled", "# ----") & part("masked.nim", "proc count", "proc text")

nbText: """
Two weeks, one of them hard on the thermometer. The question is asked along an axis, and broadcasting
and reductions work without a line about them in the toy:
"""

nbCode:
  let readings = asarray(@[@[21.0, 23, -9999, 25], @[18.0, -9999, -9999, 20]])
  let m = masked(readings, readings == -9999)
  echo text(mean(m, @[1]))               # a mean for each week
  echo text(min(m, @[0]))                # the coldest of each day; one day has none
  echo checkMasked()

nbText: """
The last line compares the toy with the answers of `numpy.ma` itself. It prints the same on JavaScript
and on Nimony, and it runs on the backend that only records, too.

## Unknown, or skipped?

What is the sum of 1, 2 and a hole? Dubois's arrays say 3. R says: I do not know, since the third
number exists, and nobody can tell me what it is. Both make sense, for different holes:

- **Unknown.** Somebody has an income and did not say. The total is unknown.
- **Skipped.** The corners of a square photograph of a round dish. There is nothing there to know.

"Unknown" is the stricter of the two, and leads to a rule that surprises at first: *unknown or true* is
**true**, whatever the unknown was. In the toy it is one line more than the wrong way:
"""

nbText: part("masked.nim", "proc `or`", "# ----")

block:
  var rows = "| | " & "numpy.ma | pandas | Polars | SQLite |\n|---|---|---|---|---|\n"
  for row in answers["rows"]:
    var cells: seq[string]
    for c in row: cells.add c.getStr
    rows.add "| " & cells[0] & " | " & cells[1 .. ^1].join(" | ") & " |\n"
  nbText: &"""
We asked four libraries that are in use today. The question mark is the hole:

{rows}
They agree more than their history suggests. Beside one number a hole wins; in a sum
it is skipped. Only `numpy.ma` misses that *unknown or true* is true. **R and Julia are stricter**: there a
sum with a hole in it is a hole, until you ask to skip (`na.rm = TRUE`, `skipmissing`). pandas has the
strict answer too, with `skipna=False`.
"""

nbText: """
## November 1788, in Milan

Here is a real file. Somebody in Milan wrote down the warmest and the coldest of every day, and an archive of the world's weather has
the numbers since 1763, in tenths of a degree. For a missing one it writes -9999. These are the warmest of November and December
1788, a cold winter. The first line printed has the last five places of each month, then come two ways to take the mean:
"""

nbCode:
  let tenths = asarray(numbers("TMAX"))                # two months, 31 days each
  echo tenths[_, 26 .. _]                              # the last five
  echo round(mean(tenths, axis = 1)) / 10              # who forgot the manual?

  let days = masked(tenths, tenths == -9999)
  echo round(mean(days, @[1]).data) / 10, "  from ", count(days, @[1]), " days"

nbText: """
December was not 160 degrees below zero: its mean was 1.4. Look closer, and the file has three different holes:

| the day | in the file | what it is |
|---|---:|---|
| 31 November | -9999 | There is no such day. Nothing to know: **skip** it. |
| 1 to 5 December | -9999 | The days were there, and the archive has the coldest of each but not the warmest. It is **unknown**. |
| 30 November | 0 | The warmest and the coldest are both exactly 0, and the archive marks them as doubtful. |

One sentinel stands for the first two, so a program cannot tell them apart. The third has a number, with a **flag** beside
it: a letter that says which check it failed. That is a mask, and nothing was thrown away. Whoever computes decides whether to
believe it, and can change their mind:
"""

nbCode:
  let doubted = asarray(doubts("TMAX"))
  let sure = masked(tenths, tenths == -9999 or doubted)
  echo round(mean(sure, @[1]).data) / 10, "  from ", count(sure, @[1]), " days"

nbText: "## The ten months of `np.NA`\n\nNumPy has had a masked array beside it from the start. For a while it also had missing values *inside*:"

block:
  var rows = "| | |\n|---|---|\n"
  for e in history["events"]:
    rows.add "| **" & e["date"].getStr & "** | " & e["what"].getStr & " [Source](" & e["link"].getStr & ") |\n"
  nbText: rows

nbText: """
What could not be settled is in NEP 26, which the two sides wrote together, each stating what he
thinks. Smith wanted R's way, a special value among the bits: no second array to store or to read, and a clear
case, statistics. Wiebe wanted the mask: it works for every dtype, and what it hides can
come back. They agreed that "unknown" was the better default, though Smith's impression was that many who used `numpy.ma` liked it
because it skips. The commit that removed the code says it in a sentence: "There's no consensus yet on
what should be done".

The branch left good things behind, and the same commit lists them. The `where=` argument of
NumPy's operations and reductions over several axes at once came in with the missing values,
and stayed.

**Since then the answer has moved outside the array.** Data frames took the mask: Arrow, the memory format
they share, keeps a bit for each number, 1 where there is one, and Polars does the same and
keeps `null` apart from NaN. pandas offers both ways. The Array API standard lists "masked arrays, and missing
data" as out of its scope. And Matt Haberland's [MArray](https://github.com/mdhaber/marray), which SciPy
supports in some of its functions, puts a mask around *any* array of the standard, from the outside, as our toy does.

## What it costs

**Memory**, for a million float64: 8 MB for the numbers. A sentinel and NaN add nothing, a mask of bools adds
1 MB, and a mask of bits 0.125 MB.

**Time.** A sum of a million numbers, one in ten missing. First as a plain loop, compiled for this one
job:
"""

nbSvg(barChart(@[
  Bar(name: "nothing missing", value: nim(million, "loop", "all"), colour: 1),
  Bar(name: "skip NaN", value: nim(million, "loop", "nan"), colour: 1),
  Bar(name: "skip a sentinel", value: nim(million, "loop", "sentinel"), colour: 1),
  Bar(name: "skip by a mask of bools", value: nim(million, "loop", "mask"), colour: 1),
  Bar(name: "skip by a mask of bits", value: nim(million, "loop", "bits"), colour: 1)],
  "nanoseconds an item, one plain loop on C",
  "Bar chart: a loop that sums a million numbers, skipping the missing ones in four ways"),
  "**In a loop, skipping what is in the number itself is almost free.** A mask is a second thing to read, and costs more here.")

nbText: "And the same sum with arrays, where each step is an operation of its own:"

nbSvg(barChart(@[
  Bar(name: "nimarray, nothing missing", value: nim(million, "nimarray", "all"), colour: 2),
  Bar(name: "nimarray, sum(where(isnan(x), 0, x))", value: nim(million, "nimarray", "nan"), colour: 2),
  Bar(name: "nimarray, the masked toy", value: nim(million, "nimarray", "mask"), colour: 2),
  Bar(name: "nimarray, sum(x[not isnan(x)])", value: nim(million, "nimarray", "nan_brackets"), colour: 2),
  Bar(name: "NumPy, nothing missing", value: numpy(million, "all"), colour: 0),
  Bar(name: "NumPy, nansum(x)", value: numpy(million, "nan"), colour: 0),
  Bar(name: "NumPy, numpy.ma", value: numpy(million, "mask"), colour: 0)],
  "nanoseconds an item, with arrays on C",
  "Bar chart: the same sum with nimarray and with NumPy"),
  "**With arrays, skipping costs about ten times the sum, in both libraries**, and far more when the good numbers are first taken out. The marker hardly matters: the time goes into the arrays made on the way.")

nbText: &"""
`where(isnan(x), 0, x)` makes an array of bools and then an array of a million floats, to add them up and throw
both away. That is {ns(nim(million, "nimarray", "nan"))} ns an item, where the loop takes {ns(nim(million, "loop", "nan"))}. Taking the
good ones out with the brackets is the slowest, {ns(nim(million, "nimarray", "nan_brackets"))} ns: the step *Faster loops* already knows about it.

An addition shows the other side. `x + x` takes {ns(nim(million, "nimarray", "add"))} ns an item in nimarray with or without NaNs
({ns(nim(million, "nimarray", "add_nan"))}), and {ns(nim(million, "nimarray", "add_mask"))} with a mask, which has to be joined to the other. In NumPy it is
{ns(numpy(million, "add"))} and {ns(numpy(million, "add_mask"))}. On ten numbers `numpy.ma` pays for being written in Python: {ns(numpy(10, "add_mask") * 10 / 1000)}
microseconds for one addition, against {ns(numpy(10, "add") * 10 / 1000)} for a plain array.

## What the libraries we want to serve do

nimarray is there to carry scikit-learn and SciPy one day, so what do they use? We looked
in their sources:

- **scikit-learn uses NaN.** Its glossary calls it "the preferred representation of missing values in
  float arrays". Where the numbers are integers it lets you name a sentinel.
- **SciPy uses NaN, and asks what to do with it**: an argument `nan_policy`, one of `propagate`, `omit` and `raise`,
  in its statistics. A part of them takes masked arrays from outside.

Neither asks the array itself to know. `isnan`, `where` and a reduction are enough, and the collection of
[real formulas](../how-array-formulas-are-written/) already has this mean, written in both of the ways above.
"""

nbNote("""
**Missing values stay out of `Array`** ([decision 0057](../../decisions/)), as names for axes do
([0024](../../decisions/)). In an array of floats, a missing number is a NaN, and the library treats it as
any other NaN: it spreads through sums, and is skipped only when the formula says so. nimarray gives no meaning
to the bits a NaN carries. A masked array is a type of its own that holds two arrays, in another package if
someone needs it.

The other ways: a masked array as a module of nimarray now, or functions such as `nansum` in the library. Both can
still come later without changing a line written before.

**Pietro's answer**, 25 December 2026: yes, missing values stay out of the array.
""", nkQuestion, "For Pietro: where missing values live")

nbText: &"""
## What was checked, and what was not

- The toy was compared with `numpy.ma` {answers["versions"]["numpy.ma"].getStr} on a table of 6 by 7 with two masks, one of its rows all holes: `+`, `-`, `*`, and
  the sum, mean, largest and smallest along both axes, on both backends and the three targets.
- The table of the four libraries comes from running them: pandas {answers["versions"]["pandas"].getStr}, Polars {answers["versions"]["Polars"].getStr},
  SQLite {answers["versions"]["SQLite"].getStr}. R and Julia were not run: what is said of them is from their documentation, R's source and NEP 26.
- The timings were taken once, on {measured["machine"].getStr}. The machine is shared: read the ratios. Why the loop with a mask is
  slower on a million numbers and not on a thousand was not looked into. JavaScript was not timed.

## What this taught nimarray

Nothing changes in `src/`. The lessons are filed:

1. **A boundary**: decision 0057, above.
2. **Faster loops** gets a number: a sum that skips costs {ns(nim(million, "nimarray", "nan") / nim(million, "nimarray", "all"))} times a plain one, and a loop shows it could cost about
   the same. A reduction that is handed a mask would do it in one walk, as NumPy's `where=` does. It is
   in the [roadmap](../../roadmap/), to be tried there.
3. **The interface holds.** The toy needed no function that was missing, and no backend's name. Bools joined with
   `and`, `or` and `not` read as the sentence one would say.
4. **For the phase that uses the library on real code**: SciPy's `omit` and scikit-learn's missing values are formulas with `isnan`
   and `where`, and it should say where those formulas live.

Three side quests are proposed:

- **Heal a picture.** Punch holes in one, and fill each with the mean of the neighbours that are there, again and
  again, until they close.
- **Not a number, a biography.** Where NaN comes from, who argued for it, and why it is not equal to itself.
- **The number that was too low to believe.** In 1983 a satellite saw very little ozone over Antarctica, and its software
  marked the values as doubtful. What the marks did, and did not do.

## Sources

- Paul F. Dubois, [Re: Numeric plans](https://mail.python.org/pipermail/matrix-sig/1999-September/003060.html), Matrix-SIG,
  21 September 1999, with the code, quoted; and `MA.py` in Numeric 24.2 and the chapter *Masked Arrays* of numarray 1.5.2's manual, from
  [SourceForge](https://sourceforge.net/projects/numpy/files/).
- NumPy: [NEP 12](https://numpy.org/neps/nep-0012-missing-data.html), [NEP 24](https://numpy.org/neps/nep-0024-missing-data-2.html),
  [NEP 25](https://numpy.org/neps/nep-0025-missing-data-3.html) and [NEP 26](https://numpy.org/neps/nep-0026-missing-data-summary.html); the
  [masked array](https://numpy.org/doc/stable/reference/maskedarray.generic.html) pages; and the repository's history, for the dates and the
  [commit](https://github.com/numpy/numpy/commit/b272bc605ce7784be5b3edb13ad7afe22b04e71f) that removed `NA`.
- Travis Oliphant, [Passing the torch of NumPy](https://technicaldiscovery.blogspot.com/2012/12/passing-torch-of-numpy-and-moving-on-to.html), December
  2012, met in [How NumPy started](../how-numpy-started/), which proposed this quest.
- W. Kahan, [Lecture Notes on the Status of IEEE Standard 754](https://people.eecs.berkeley.edu/~wkahan/ieee754status/IEEE754.PDF), 1 October
  1997, pages 7 and 8, for where NaN comes from and what its bits are for.
- NOAA's Global Historical Climatology Network, daily: [what the files hold](https://www.ncei.noaa.gov/pub/data/ghcn/daily/readme.txt), and
  [the station of Milan](https://www.ncei.noaa.gov/pub/data/ghcn/daily/all/ITE00100554.dly). NASA's
  [table of global temperatures](https://data.giss.nasa.gov/gistemp/tabledata_v4/GLB.Ts+dSST.csv).
- R: [`arithmetic.c`](https://github.com/wch/r-source/blob/trunk/src/main/arithmetic.c), quoted without its comment, and the help page
  [`NA`](https://github.com/wch/r-source/blob/trunk/src/library/base/man/NA.Rd).
- [Apache Arrow's columnar format](https://github.com/apache/arrow/blob/main/docs/source/format/Columnar.rst), on validity bitmaps; the pages on missing data of
  [Polars](https://docs.pola.rs/user-guide/expressions/missing-data/), [pandas](https://pandas.pydata.org/docs/user_guide/missing_data.html) and
  [Julia](https://docs.julialang.org/en/v1/manual/missing/).
- The Array API standard's [Purpose and scope](https://data-apis.org/array-api/latest/purpose_and_scope.html), and [MArray](https://github.com/mdhaber/marray).
- scikit-learn's [glossary](https://scikit-learn.org/stable/glossary.html), and SciPy's
  [`_util.py`](https://github.com/scipy/scipy/blob/main/scipy/_lib/_util.py), for `nan_policy`.
"""

nbAppScript "data/a_number_that_is_not_there/app.nim"

nbSave
