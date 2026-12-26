## devlog: 26 Dec 2026 18:10 side.26 | Not a number, a biography | NaN is the only number that is not equal to itself. Where it comes from, why it was made that way, how a dozen languages got on with it, and what happens when it meets a sort, a compiler and a GPU.
## kind: side
import std/[json, os, strformat, strutils]
import nimib
import ../blocks
import narry
import data/not_a_number_a_biography/[tiny, wall, hurts, customs]

nbInit
nb.usePost()
nb.builtWith("docs/devlog/data/a_right_answer_in_float32/browser.nim", "How a page talks to the GPU, from the post A right answer in float32.")
nb.builtWith("tests/test_nan.nim", "The new test: one NaN in every place where a loop could lose it.")

const folder = "not_a_number_a_biography"
let here = docsDir / "devlog" / "data" / folder
let school = parseJson(readFile(here / "at_school.json"))["rows"]
let numpySays = readFile(here / "hurts.txt").strip
let targets = readFile(here / "targets.txt").strip.splitLines

# what the text says is counted here
proc said(target: string): string =
  for line in targets:
    if line.startsWith(target & " | "): return line.split(" | ")[1]
  doAssert false, target
for backend in Backend: doAssert asText(backend) == numpySays
for t in ["C", "JavaScript", "Nimony"]:
  doAssert said(t & ", tiny") == "tiny: ok" and said(t & ", wall") == "wall: ok" and said(t & ", hurts") == numpySays
var broken: array[7, int]
for row in numpySays.split(' '):
  for k, c in row: broken[k] += ord(c == 'n')
let told = said("C with -ffast-math, hurts")
var changed = 0
for k, c in told:
  changed += ord(c != numpySays[k])
  doAssert c == numpySays[k] or c == 'y'
var equal, unsorted, handsOn: seq[string]
var one, two, three = 0
for r in school:
  let who = r["who"].getStr
  if r["equal"].getBool: equal.add who
  var numbers = ""
  for x in r["sorted"]:
    if x.getStr != "NaN": numbers.add x.getStr
  if numbers != "123" or r["sorted"][1].getStr == "NaN": unsorted.add who
  if r["largest"].getStr == "NaN": handsOn.add who
  case r["kinds"].getInt
  of 2: inc two
  of 3: inc three
  else: inc one
doAssert equal == @["Polars", "DuckDB", "PostgreSQL"]
doAssert unsorted == @["Python", "JavaScript", "Nim"]
doAssert school.len == 12 and one == 1

nbText: """
Zero divided by zero has no answer. A computer has to put something in the box all the same, and since 1985 nearly all of them
have put the same thing: **NaN**, *not a number*. It is a strange creature. It lives among the numbers, it is handed on by sums,
and it is the only one of them that is not equal to itself:
"""

nbCode:
  let x = asarray([0.0]) / 0
  echo x, " ", x == x, " ", x != x

nbNote(&"""
- **NaN is not the first of its kind.** A computer of 1964 already added with one, by the same table as today. What was new in 1977 was a rule that programs could count on.
- **It differs from itself so that it could be found**, in languages that had no word for it. William Kahan, its main author, says so, and calls it an abomination.
- **{equal.len} of the {school.len} languages and libraries we asked say that it does equal itself**, and several of the others have a second, quiet kind of equality
  for it. A sort and a set cannot work without.
- **Three of the twelve sort a list wrongly when it holds one NaN**: Python, JavaScript and Nim.
- **A compiler or a GPU may be told that NaN does not exist.** Then the questions that would find it answer that all is well.
- narry gave NumPy's answers everywhere. It got a new test and a new warning out of this, and no new code.
""", nkDone, "What was found")

nbText: """
How NaN stands for a number that is *missing*, and what R writes inside one, is told in [A number that is not
there](../a-number-that-is-not-there/). This is about the creature itself.

## Where it lives

A float is a row of bits in three parts: a **sign**, an **exponent**, which says how large the number is, and a **fraction**, which has its digits.
A `float64` has 64 of them. With 8 we can lay out every float there is, 256 tiles, and visit them. Tap a bit to flip it, or tap a tile:
"""

nbInteractive("tiny", "<div class=\"app-drawing\">" & drawTiny(0b0_1111_100) & "</div>", """
**Every float of 8 bits.** Each row of tiles shares its first four bits. The top half is positive, the bottom half negative.
""")

nbHowMade """
**1. From bits to a number.** The exponent moves the point of the fraction, in powers of two. All ones is the exception:
""" & codeOf("tiny.nim", "kindOf", "valueOf") & """

**2. The drawing.** One tile for each of the 256 bytes, coloured by its kind and shaded by its exponent; a tap flips a bit or chooses a byte, and the
page draws again with the same procedure, compiled with `nim js`:
""" & codeOf("tiny.nim", "drawTiny") & """

**Reference**: the layout is the one of IEEE 754, shrunk; it is described in W. Kahan's [Lecture Notes on the Status of IEEE Standard
754](https://people.eecs.berkeley.edu/~wkahan/ieee754status/IEEE754.PDF). The 8-bit size is a toy of ours.
"""

nbText: """
When the exponent is all ones it stops being an exponent. With an empty fraction, the float is infinity. **With anything else in the fraction, it is NaN.** So NaN
is not one value: it is 14 of our 256 tiles, and 9,007,199,254,740,990 of the patterns of a `float64`. They are all called by the same name.

## Its ancestors

The idea is older than the name, and it was had at least three times.

**A lamp, 1941.** Konrad Zuse, a civil engineer in Berlin, built computers out of telephone relays, with floating-point numbers much like ours. His Z3 had a pattern for infinity, and
∞ + 5 was ∞. For 0/0, ∞ − ∞ and ∞/∞ it had no number to give. It [lit a special lamp and stopped](https://psc.informatik.uni-jena.de/publ/2012-Zuse-fp-numbers-CACM-jfhw.pdf).

**The indefinite, 1964.** Seymour Cray's CDC 6600, the fastest computer of its day, had a pattern for it: an exponent of 1777, in base eight, was an *indefinite*. James Thornton, who designed the machine with him, prints
[the tables](https://archive.computerhistory.org/resources/text/CDC/cdc.6600.thornton.design_of_a_computer_the_control_data_6600.1970.102630394.pdf) in his book. This is its addition, where W is any ordinary number:

| Xj + Xk | W | +∞ | −∞ | IND |
|---|---|---|---|---|
| **W** | W | +∞ | −∞ | IND |
| **+∞** | +∞ | +∞ | IND | IND |
| **−∞** | −∞ | IND | −∞ | IND |
| **IND** | IND | IND | IND | IND |

Write NaN for IND, and it is the addition of the computer you are reading this on. There was even an instruction that asked "is it indefinite?".

**The reserved operand, 1970s.** DEC's PDP-11 and VAX had a pattern that stopped the program when it was touched.

So why did NaN have to be invented again? William Kahan, who did it, was asked in [a long interview of 2005](https://history.siam.org/pdfs2/Kahan_final.pdf). The 6600 was inclined to stop at an indefinite, too. One could tell
it not to, but Fortran had no word for such a thing, and its compiler had no idea that "an indefinite was indefinite". What came out depended on the circumstances. These values, he says, were
"not so much undefined as inscrutable". The pattern was there. What was missing was a rule that a program could count on.

And stopping is no answer either: "you can't stop a computer. Or at least if you do stop a computer you are sure going to regret it sooner or later." Think of a program that looks for the place where a formula is zero, by trying one number after
another. Sooner or later it tries one where the formula has a square root of something negative. It should shrug and try elsewhere. A machine that stops ends the search.

## Born in 1977, for a chip

In 1976 Intel began to design a chip for floating-point arithmetic, the 8087, and John Palmer, who led the effort, called in Kahan, a professor at Berkeley. Kahan
says he chose the best ideas he could find and invented "very, very little"; but he counts "the way NaNs should work" among the inventions. The
rules, he writes, were "deduced, not invented arbitrarily, in 1977 during the design of the Intel 8087".

Other companies heard of it, and a committee of the IEEE met to agree on one arithmetic for all microprocessors. Kahan, his student Jerome Coonen
and Harold Stone wrote a draft, known as K-C-S. The years of quarrel that followed were hardly about NaN. They were about [very small
numbers](https://people.eecs.berkeley.edu/~wkahan/ieee754status/754story.html), and whether they should fade to zero or fall to it. NaN came out of the committee with
a twin, though: the **signaling NaN**, which does stop the program. It was a compromise for members who found that the draft had too few special values, and
Kahan says that it exists "mainly for political reasons". The standard, IEEE 754, was approved in 1985.

What it was for, he explained in 1981, in a paper that asks [Why do we need a floating-point arithmetic
standard?](https://people.eecs.berkeley.edu/~wkahan/ieee754status/why-ieee.pdf). One of his examples is an arcsine in one line, with no test for the numbers that have none.
In narry it is still one line:
"""

nbCode:
  let z = asarray([0.5, 1.0, 2.0])
  echo atan(z / sqrt((1 - z) * (1 + z)))

nbText: """
A half and 1 have an arcsine. (For 1 the formula divides by zero, and infinity carries it to the right answer, π/2.) There is none for 2, and the program says so in the right place, and goes on
with the rest. This matters, he writes, for a program running far from any human, "possibly in an unmanned spacecraft surveying Mars".

He also hoped for something we never got. There is room in a NaN's fraction for a note on where it was born, and a "humane computing system" would read it out:

> this NaN is descended from √(negative number) attempted in subprogram "arcsin".

By 1997 he reported that "no software exists now to employ it".

## Why it is not equal to itself

Three reasons, and the first is not the one most people expect.

**To be found.** A program needs a way to ask whether a number is NaN, and in the languages of the time there was no word for the question. But if NaN is the only number that differs
from itself, every language can already ask. `x == x` and `x != x`, Kahan writes, "provide the only simple unexceptional distinction between NaNs and numbers in
languages that lack a word for NaN and a predicate IsNaN(x)". narry's `isnan` is still that, `a != a`.
He never pretended that it was pretty. In the interview it is "a certain kind of abomination": languages did not know NaN, and so it "had to be unequal to itself".

**To be on the safe side.** NaN is not smaller than 5, not larger than 5, and not equal to it. Any comparison that promises something about it answers *false*. Is 0 / 0 the same as the square
root of -1? Nobody knows, so "yes" would be a promise. (This is the usual way to explain it. It is ours here: we did not find it in what we read of Kahan's.)

**To protect old programs.** In a [note of 2002](https://people.eecs.berkeley.edu/~wkahan/ieee754status/Fclass.pdf) he says that `<` and the others, met by a NaN, had to raise
an alarm (a *flag*) for the sake of programs written before there were NaNs. `==` and `!=` were left silent on purpose, so that they could be used for looking.

There is a rule behind the rest, too, and it is a nice one: **if an answer is the same whatever number you put in, it is the same for NaN.** Anything to the power 0 is 1. A triangle with an infinite
side has an infinite longest side. So a NaN can also vanish:
"""

nbCode:
  echo asarray([NaN]) ^ 0
  echo hypot(asarray([inf]), asarray([NaN]))

nbText: """
## At school with the others

Now put it in a row with other numbers, and ask for the row in order. The sort one learns first moves each number to the left while it is smaller than its neighbour. NaN is smaller than nobody,
and nobody is smaller than NaN. Move it around:
"""

nbInteractive("wall", "<div class=\"app-drawing\">" & drawWall(3) & "</div>", """
**A NaN is a wall.** No number can pass it, so each side is sorted by itself. The search for the largest skips it, unless the NaN is first: then nothing is ever larger.
""")

nbHowMade """
**1. The simple sort, and the simple search.** Both only ask `<`:
""" & codeOf("wall.nim", "sortedByLess", "largestByLess") & """

**2. The drawing.** Eight numbers with a NaN in the place that was tapped, sorted by the procedure above and by narry's `sort`, both in the page:
""" & codeOf("wall.nim", "drawWall") & """

**Reference**: the first procedure is insertion sort, as in any book on algorithms.
"""

proc table(): string =
  result = "| | `NaN == NaN` | 2, NaN, 3, 1 in order | largest of 1, NaN, 3 | different values in NaN, NaN, 1 |\n|---|---|---|---|---:|\n"
  for r in school:
    var ordered: seq[string]
    for x in r["sorted"]: ordered.add x.getStr
    let who = r["who"].getStr
    let row = ordered.join(" ")
    result.add "| " & who & " | " & (if r["equal"].getBool: "**true**" else: "false") & " | " & (if who in unsorted: "**" & row & "** ✗" else: row) & " | " &
      r["largest"].getStr & " | " & (if r["kinds"].getInt == 0: "refuses" else: $r["kinds"].getInt) & " |\n"

nbText: &"""
This is not only a toy's problem. We asked twelve languages and libraries the same four questions:

{table()}
**In order.** Python, JavaScript and Nim hand back a list that is not sorted, with no error. Their sorts are cleverer than the toy's, and fall into the same hole. The others decide where NaN goes, and
nearly all say last. Go says first. Rust will not compile a sort of floats until you name the order you want (we gave it `total_cmp`), nor a set of them at all.

**The largest.** Is it NaN, or the largest of the rest? {handsOn.len} say NaN and {school.len - handsOn.len} skip it. It is an old quarrel. Kahan himself leaned towards skipping: there are "good reasons" for a largest of 5 between
NaN and 5, "though many would disagree". The revision of the standard in 2008 did as he liked, with `maxNum`. The next revision, of 2019, took it out again: the committee
"[believed the minNum and maxNum operations were seriously flawed](https://www.open-std.org/JTC1/SC22/wg14/www/docs/n2273.pdf)". Today's standard has both, under two names: `maximum` says NaN, and `maximumNumber` skips it.

**Different values.** If NaN differs from NaN, every NaN is a value of its own, and a list of the different values in a column with a million holes is a million NaNs long. {three} of the twelve count it so, {two} count one.

### The second equality

So almost everybody ended up with two kinds of equal: the one of the standard, and another for sorting, grouping and looking things up.

- **PostgreSQL** treats NaNs "as equal, and greater than all non-NaN values", in order to let numbers "be sorted and used in tree-based indexes". Its [manual](https://github.com/postgres/postgres/blob/master/doc/src/sgml/datatype.sgml) says that it
  departs from the standard. DuckDB and Polars do the same.
- **JavaScript** has three. `NaN === NaN` is false, `[NaN].includes(NaN)` is true, and `[NaN].indexOf(NaN)` cannot find it: the first and the last use one equality of the [language's specification](https://github.com/tc39/ecma262), the
  middle one uses another, called *SameValueZero*.
- **Julia** has `==` and [`isequal`](https://github.com/JuliaLang/julia/blob/master/base/operators.jl), which says yes to two NaNs.
- **NumPy** changed its mind in 2021: from [version 1.21](https://github.com/numpy/numpy/blob/main/doc/source/release/1.21.0-notes.rst) `unique` gives one NaN where it gave them all.
- **Python** had a trap for years. A dictionary finds things by a number made from each, its *hash*, and every NaN had the hash 0. As they were all different and all in the same drawer, filling a set
  with many of them took a time that grows with the square of how many. [Python 3.10](https://github.com/python/cpython/blob/main/Doc/whatsnew/3.10.rst) gives each NaN a hash of its own.

narry follows the Array API standard, where each NaN is a value of its own in `uniqueValues`, and puts NaN last in a sort. NumPy's `unique` differs from the standard here.

## Numbers that hurt

NaN is not alone in breaking things that one takes for granted. Here are fifteen of them, asked of seven numbers in narry. A cross means that it does not hold:
"""

nbSvg(drawHurts(asText()), "**What can you still believe?** The columns: 1, a zero with a minus, the smallest `float64` above 0, the largest one, infinity, NaN, and -128, the lowest number of an `int8`. The gaps are divisions, which make a float.")

nbHowMade """
**1. The answers** are computed by narry when the page is built, one procedure for the fifteen:
""" & codeOf("hurts.nim", "guest", "same", "holds") & """

**2. NumPy** was asked the same by `hurts.py`, and the page is not built when one of the 102 answers differs.
"""

nbText: &"""
Each has its own character:

- **Minus zero** ({broken[1]} crosses) equals zero, and one division tells them apart: `1 / -0.0` is minus infinity.
- **The smallest** ({broken[2]}) disappears beside a 1, and **the largest** ({broken[3]}) has no room above it: twice it is infinity, so the mean of two of them is larger than both. Its sum depends on where you start.
- **Infinity** ({broken[4]}) is a fair number, until it meets another one: ∞ − ∞ is where NaNs come from.
- **-128** ({broken[6]}) has no positive twin among whole numbers of 8 bits, so its size is negative.
- **NaN** ({broken[5]}) breaks more than anyone, but look at where it does *not*. "(x + x) − x is x" holds: NaN went in and NaN came out. What it breaks is every line that promises a number, or asks a question.

## Abroad: where NaN does not exist

### A compiler that was told so

C compilers have a switch, `-ffast-math`, that lets them rearrange arithmetic. Part of the deal is a promise that there are no NaNs. Then `x == x` needs no computing: it is *true*. So is "not NaN", of anything. We built the
table above again, with narry compiled that way. **{changed} of its answers change**, all of them from ✗ to ✓. According to that program NaN is equal to itself, `isnan` finds none, and 0 times infinity is 0.

It is a cure that removes the thermometer. Kahan complained of such compilers in 1997: "Over-optimizing compilers that substitute 1 for x == x violate IEEE 754".

### A GPU that may assume so

The language of kernels on the web, WGSL, has it [in its rules](https://www.w3.org/TR/WGSL/): "Implementations may assume that overflow, infinities, and NaNs are not present during shader execution." So each GPU does as it likes, and yours can say what it does. The page hands it
a NaN and asks seven questions:
"""

nbInteractive("customs", "<p class=\"app-note\">A button appears here when the page's script runs.</p>",
  "**Your own GPU, asked about a NaN.** Nothing leaves the page. The last line looks at the bits, which is the one way of asking that no GPU can answer from its assumptions.")

nbHowMade """
**The questions** are formulas in WGSL, all in one kernel:
""" & codeOf("customs.nim", "questions", "kernel") & """

**References**: the calls to the GPU are the ones of [A right answer in float32](../a-right-answer-in-float32/); the rules are those of the [WGSL specification](https://www.w3.org/TR/WGSL/), section *Differences from IEEE-754*.
"""

nbText: """
Two that we met in [The plan for a GPU](../the-plan-for-a-gpu/), the one that Chromium plays on the processor, and an iPhone, asked with the button above:

| a is NaN | the rules | iPhone | Apple's M1, through Metal | llvmpipe, on Linux | SwiftShader, in Chromium |
|---|---|---|---|---|---|
| `a == a` | false | **true** | **true** | false | false |
| `a < 1 or a ≥ 1` | false | **true** | not asked | not asked | false |
| `a * 0` | NaN | NaN | **0** | **0** | **0** |
| `max(a, 1)` | NaN or 1 | 1 | 1 | 1 | 1 |
| its bits | NaN | NaN | NaN | NaN | NaN |

The two from Apple agree on the worst one: there the oldest trick, `x != x`, finds nothing. The iPhone also says that NaN is either smaller than 1 or not smaller, as any decent number would be. And yet it multiplies it by 0 correctly,
which the other three do not. **No two kinds of GPU here break the same rules**, except the two that are played by a processor. Only the bits are right everywhere, and narry's kernels look at the bits.

## What was checked, and what was not

- The fifteen lines give NumPy 2.5.5's answers on both backends, and on C, JavaScript and Nimony. The answers of the twelve come from running them, once, in the versions listed in `at_school.json`; Julia was read and not run.
- narry was searched for a NaN that gets lost. In a row of 1 to 8,193 numbers, a NaN was put in each place where a loop could miss it, and then the largest, smallest, sum, sort, `argmax`, running sum and product were asked, in `float64` and `float32`. No answer was wrong.
- The table of GPUs has one machine of each kind, asked once. The iPhone's answers came through the browser inside an app, and we do not know which chip it has.
- The tables of the CDC 6600 were read in Thornton's book. For Zuse's Z3 we read a letter by a computer scientist, and for DEC's machines only what Kahan says of them.

## What this taught narry

1. **A new test**, `tests/test_nan.nim`: that search, on every backend and the three compilers. The random numbers of the other tests seldom hold a NaN, and a shortcut such as "skip the zeros" in a matrix product would pass them all. A GPU backend will have to pass it too.
2. **A warning in the [user guide](../../guide/#on-nim-2-on-nimony-in-a-browser)**: never build narry with `-ffast-math`. Nim lets one add it in a word, and nothing would fail.
3. **Leave Nim's own `sort` and `max` alone when a `seq` may hold a NaN**: narry's know what to do with one. Nothing is filed for Nim itself.

No new quest is proposed. The one that waits on the same shelf is *The number that was too low to believe*.

## Sources

- W. Kahan: [Why do we need a floating-point arithmetic standard?](https://people.eecs.berkeley.edu/~wkahan/ieee754status/why-ieee.pdf), 12 February 1981, for the arcsine, Mars and the humane system; [Lecture
  Notes on the Status of IEEE Standard 754](https://people.eecs.berkeley.edu/~wkahan/ieee754status/IEEE754.PDF), 1 October 1997, pages 7 to 9, for 1977, `x == x` and the largest;
  [Fclass](https://people.eecs.berkeley.edu/~wkahan/ieee754status/Fclass.pdf), 23 March 2002, for the silent `==`.
- [An interview with William M. Kahan](https://history.siam.org/pdfs2/Kahan_final.pdf), by Thomas Haigh for SIAM, 5 to 8 August 2005, for the indefinite, the reserved operand, what was invented and the abomination.
- J. E. Thornton, [Design of a Computer: The Control Data 6600](https://archive.computerhistory.org/resources/text/CDC/cdc.6600.thornton.design_of_a_computer_the_control_data_6600.1970.102630394.pdf), 1970, pages 77 to 80 and Table V.
- Jürgen F. H. Winkler, [Konrad Zuse and Floating-Point Numbers](https://psc.informatik.uni-jena.de/publ/2012-Zuse-fp-numbers-CACM-jfhw.pdf), a letter to the Communications of the ACM, 2012, for the lamp of the Z3.
- Charles Severance, [An Interview with the Old Man of Floating-Point](https://people.eecs.berkeley.edu/~wkahan/ieee754status/754story.html), 20 February 1998, for the committee and the signaling NaN.
- C FP group, [Min-max functions](https://www.open-std.org/JTC1/SC22/wg14/www/docs/n2273.pdf), WG14 N2273, 30 June 2018, for the two kinds of largest; and the documentation of [Rust's `f64`](https://github.com/rust-lang/rust/blob/master/library/core/src/num/f64.rs), which says which year's rule each function follows.
- The [WGSL specification](https://www.w3.org/TR/WGSL/), and the manuals and release notes linked above of PostgreSQL, ECMAScript, Julia, NumPy and Python.
- The [Array API standard](https://data-apis.org/array-api/latest/API_specification/generated/array_api.unique_values.html), on NaN in `unique_values`.
"""

nbAppScript "data/not_a_number_a_biography/app.nim"

nbSave
