## devlog: 24 Dec 2026 V build.8 | The same random numbers | NumPy's old generator, ported: the same seed gives the numbers scikit-learn's tests were written with, to the bit where arithmetic is exact, and within a few last bits where a logarithm is in the way.
## kind: build
import std/[strutils, strformat, json, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray
import ../../tools/difftest
import ../../tools/referee
import ../../reference/values/index

nbInit
nb.usePost()
nb.builtWith("src/nimarray/random.nim", "The generator, whole, as it is today (the post quotes it as it was on 24 December 2026).")
nb.builtWith("tools/reference.py", "Asks NumPy for the reference values: this step added `build_random`, the cases of nine draws.")
nb.builtWith("tools/conformance.nim", "Computes every case of the referee on every backend: `randoms` reads the cases of this step.")
nb.builtWith("tests/test_random.nim", "What the values do not say: sharing, shapes, dtypes, backends, what fails.")

let here = docsDir / "devlog" / "data" / "the_same_random_numbers"
let source = readFile(here / "random_24_dec.nim")
let draws = parseFile(here / "sklearn_draws.json")
let measured = parseFile(here / "normals.json")

proc piece(name: string): string =
  ## A procedure of the generator, copied from the source as it was that day: from its
  ## `proc` line to the blank line before the next declaration.
  let lines = source.splitLines
  var k = 0
  while k < lines.len and not lines[k].startsWith("proc " & name & "("): inc k
  doAssert k < lines.len, "the source has no proc " & name
  var last = k + 1
  while last < lines.len and not (lines[last].startsWith("proc ") or lines[last].startsWith("# ----") or
                                  lines[last].startsWith("type") or lines[last].startsWith("const")):
    inc last
  result = "```nim\n" & lines[k ..< last].join("\n").strip & "\n```\n"

# what scikit-learn draws
const here11 = ["randn", "rand", "randint", "uniform", "random_sample", "normal", "choice",
                "permutation", "standard_normal", "shuffle", "exponential"]
var allCalls, hereCalls = 0
for r in draws["rows"]:
  let n = r["library"].getInt + r["tests"].getInt
  allCalls += n
  if r["method"].getStr in here11: hereCalls += n
let hereShare = (100 * hereCalls) div allCalls

# the referee, run when the page is built: every case, on the two backends
let cpuTally = conformance(bkCpu, true)
let tapeTally = conformance(bkTape, true)
doAssert cpuTally.errors == 0 and tapeTally.errors == 0
var randomCases, randomValues, randomFiles = 0
for item in referenceValues():
  if item[0].startsWith("random"):
    inc randomFiles
    for c in parseReference(item[1]).cases:
      inc randomCases
      randomValues += len(c.expected)

proc measuredRow(target, draw: string): JsonNode =
  for r in measured["rows"]:
    if r["target"].getStr == target and r["draw"].getStr == draw: return r
  doAssert false, "no measurement of " & draw & " on " & target
let perDraw = measured["rows"][0]["n"].getInt
doAssert measuredRow("c", "standard_normal")["same_bits"].getInt == perDraw
for target in ["c", "js", "nimony"]:
  for draw in ["random_sample", "uniform"]:
    doAssert measuredRow(target, draw)["same_bits"].getInt == perDraw
let jsNormal = measuredRow("js", "standard_normal")
let jsOff = perDraw - jsNormal["same_bits"].getInt
let farthest = max(jsNormal["farthest"].getInt, measuredRow("nimony", "standard_normal")["farthest"].getInt)

proc thousands(n: int): string =
  let s = $n
  for k, ch in s:
    if k > 0 and (s.len - k) mod 3 == 0: result.add ','
    result.add ch

nbText: &"""
## What was found

nimarray now draws random numbers, and they are NumPy's: `randomState(42)` gives a generator
that draws what `np.random.RandomState(42)` draws in Python. It is the last step phase 1
needed.
"""

nbNote(&"""
- **The same seed, the same numbers, on the three targets.** The referee holds
  {thousands(randomCases)} calls of NumPy's generator ({thousands(randomValues)} numbers);
  nimarray gives the same answers on Nim, on Nimony and in JavaScript, on both backends.
- **To the last bit for most draws.** Whole numbers, shuffles, permutations, choices and the
  floats of `rand` and `uniform` are made with arithmetic that every machine does the same
  way: they are NumPy's bits everywhere.
- **Within a few last bits for the bell curve.** `randn` and `normal` go through a
  logarithm, and no two maths libraries agree on a logarithm's last bit. Compiled to C on
  Linux, {thousands(perDraw)} normal draws out of {thousands(perDraw)} are NumPy's bits. In a
  browser {thousands(jsOff)} of them are not, the farthest {farthest} units in the last
  place away. The roadmap promised "bit for bit": that is true of the stream, and of
  everything but these.
- **Eleven draws, {hereShare} in 100 of scikit-learn's.** scikit-learn 1.10 writes a call
  of the generator {thousands(allCalls)} times. The eleven methods built here are
  {thousands(hereCalls)} of them.
- **No backend learned anything.** The numbers are made in plain Nim and handed to the
  backend whole, so the step that opened the set of backends and this one did not meet.
- **It ran on the three targets the first time.** The 32-bit arithmetic of the generator
  wraps around the same way in C, in Nimony and in JavaScript. What took care was elsewhere:
  an `int` has 32 bits in JavaScript, and one normal draw in 100,000 was further from NumPy
  than the referee allowed.
""", nkDone, "In short")

nbText: &"""
## Why the same numbers

A program that learns from data uses chance all the time: it shuffles the data, splits it
in a part to learn from and a part to test on, starts from random weights. scikit-learn's
functions take a `random_state` for that, and its tests are written with a seed and the
numbers that seed gives: "with `random_state=0`, the score is 0.93".

The next phases port pieces of scikit-learn. To check a port against the original, number
by number, both must draw the same data. Random numbers "as good as" NumPy's would not do:
they have to be the same ones.

NumPy has two generators. The old one, `np.random.RandomState`, is the one scikit-learn
uses; NumPy [promises](https://numpy.org/neps/nep-0019-rng-policy.html) never to change
what it draws. The new one, `np.random.default_rng()`, is faster and may change between
versions. This step ports the old one.

What does scikit-learn ask of it? The script `count_draws.py` reads the source of
scikit-learn 1.10.0 and counts every call of a method of the generator, in the library and
in its tests.
"""

block:
  type Row = object
    draw: string
    library, tests: int
    here: string
  var rows: seq[Row]
  for r in draws["rows"]:
    let m = r["method"].getStr
    rows.add Row(draw: m, library: r["library"].getInt, tests: r["tests"].getInt,
                 here: (if m in here11 or m == "seed": "yes" else: "not yet"))
  let t = tabella(rows, rownameCol = "draw"):
    tabHeader "What scikit-learn 1.10 draws", "calls written of each method of RandomState"
    colsLabel:
      library: "in the library"
      tests: "in its tests"
      here: "in nimarray"
    optCssTheme()
  nbTable t

nbText: &"""
The first eleven rows that say *yes* are {hereShare} in 100 of the calls. The rest are rarer
distributions; [what is not here](#what-is-not-here) says what becomes of them.

## A generator, from scratch

A computer cannot toss a coin. A generator of random numbers is a small machine that keeps
some numbers, its **state**, and has one rule: make the next number from the state, and
change the state. The numbers that come out look random, and are completely decided by
where the state started: the **seed**.

Here is one of the oldest and smallest, written on this page. Its state is one number. The
rule multiplies it, adds to it, and keeps what is left after dividing by 2 to the 31.
"""

nbCode:
  var state = 42                       # the seed
  proc next(): int =
    state = (state * 1103515245 + 12345) mod 2147483648
    result = state
  echo next(), " ", next(), " ", next()
  state = 42                           # the same seed again
  echo next(), " ", next(), " ", next()

nbText: """
The second line is the first again: the same seed, the same numbers. That is all
"reproducible" means, and it is why a test can say which score a seed gives.

Everything else in this post is two questions. Which machine does NumPy use? And how does
it turn what the machine gives, which is whole numbers of 32 bits, into a float between 0
and 1, a number from 1 to 6, a shuffled list, a point on the bell curve? To draw NumPy's
numbers, every answer has to be NumPy's, step for step.
"""

nbMermaid """
flowchart TD
  S[the seed: one whole number] --> K[the state: 624 words of 32 bits]
  K --> W[a word: 32 random bits]
  W --> F[a float in 0 to 1: two words]
  W --> I[a whole number in a range: words, cut and thrown away until one fits]
  F --> U[uniform: stretch the float]
  F --> N[normal: two floats, a logarithm, a square root]
  I --> P[shuffle, permutation, choice: a place for each swap]
""", "From a seed to every draw. The step that needs care for the last bit is the logarithm, on the way to a normal number."

nbText: &"""
## The Mersenne Twister

NumPy's old generator is the Mersenne Twister, made by Makoto Matsumoto and Takuji
Nishimura in 1997. Its state is 624 words of 32 bits, and it hands them out one at a time.
When all 624 are used, it remakes the whole state: each word from itself, the word after
it and the word 397 places on. Then it starts handing out again.

The seed fills the state: the first word is the seed, and each next word is made from the
one before by a multiplication that is left to overflow.

{piece("seedWord")}

`remake` is the twist that gives the generator its name, and `next32` hands out a word,
after stirring its bits a last time (the four lines with `shr` and `shl` are called
tempering).

{piece("twist")}
{piece("remake")}
{piece("next32")}

Every operation here is on a `uint32`: a whole number of 32 bits that wraps around when a
result does not fit. C does that by itself. JavaScript has one kind of number, a 64-bit
float, and Nim's JavaScript backend has to make the wrap-around happen; the same is true of
Nimony's own code. This is the first place the port could have gone wrong, and it did not:
the words below are the first four of seed 0, on the page, and the referee checks
thousands on each target.
"""

nbCode:
  let words = values(randomState(0).randint(0, 4294967296, 4, dtUint32)).u
  echo words

nbText: &"""
A range of exactly 2 to the 32 numbers is the one case where NumPy hands the words out as
they are, which is how the page could ask for them.

## From words to floats

A float64 has 53 bits of precision. One word has 32. So NumPy takes two words, keeps the
top 27 bits of the first and the top 26 of the second, and puts them side by side: 53
random bits, read as a number from 0 up to 1.

{piece("nextFloat")}

The two constants are 2 to the 26 and 2 to the 53. Nothing here rounds: the product, the
sum and the division are exact in a float64, so every machine gets the same float.
"""

nbCode:
  let a = words[0] shr 5
  let b = words[1] shr 6
  echo (float(a) * 67108864.0 + float(b)) / 9007199254740992.0
  echo randomState(0).randomSample()

nbText: &"""
The second number is nimarray's; the first is made by hand from the two words above.
`0.5488135039273248` is what every NumPy user has seen after `np.random.seed(0)`.

`uniform(low, high)` stretches that float: `low + (high - low) * x`. One multiplication and
one addition, each rounded the way every machine rounds: the same bits again.

## Whole numbers: a mask, and throwing away

How do you get a number from 0 to 9 out of 32 random bits? Dividing and keeping the rest
would favour the small numbers a little. NumPy's old way is slower and fair: keep only as
many bits as the range needs (0 to 9 needs four bits, which can say 0 to 15), and if the
number is above 9, throw it away and take the next word.

{piece("below32")}

The six lines with `shr` build the **mask**: a number whose bits are all 1 up to the highest
bit of `span`. `and mask` keeps those bits of a word.

The page can show the throwing away. A range of 16 needs four bits too and never throws
any away, so drawing from 0 to 15 with the same seed shows the numbers before the
rejection:
"""

nbCode:
  let sixteen = toInts(randomState(0).randint(0, 16, 12))
  let ten = toInts(randomState(0).randint(0, 10, 8))
  echo sixteen
  echo ten
  var kept: seq[int]
  for x in sixteen:
    if x < 10: kept.add x
  echo kept

nbText: &"""
The second line is the first without the numbers above 9, which is the third line as far
as it goes. So how many words a draw uses depends on luck, and a port that threw away one
word more or less would be out of step with NumPy for ever after. NumPy's new generator
uses a faster method; the old one keeps this one, because its numbers are frozen.

## Small dtypes: a word in pieces

For an array of `uint8`, NumPy does not spend a word of 32 bits on each number of 8: it
cuts a word in four pieces and uses one at a time. For 16 bits, in two; for a bool, in 32.

{piece("piece")}

So the same seed and the same range give other numbers when the dtype changes, in NumPy
and here:
"""

nbCode:
  echo randomState(0).randint(0, 10, 6)
  echo randomState(0).randint(0, 10, 6, dtUint8)

nbText: &"""
And a range that needs more than 32 bits takes two words for each try. The referee has
cases for every one of these paths, for every integer dtype and bool.

## The bell curve: two numbers at a time

A normal number (a point on the bell curve) is made from two floats. NumPy's old way is
the polar method: draw a point in a square; if it falls outside the circle inside the
square, draw another; from a point inside the circle, a formula gives **two** normal
numbers at once.

{piece("nextGauss")}

One is handed out and the other is kept in the generator for the next call. The page can
see it: two calls for one number are one call for two.
"""

nbCode:
  let one = randomState(0)
  echo one.randn(), " ", one.randn()
  echo randomState(0).randn(2)

nbText: &"""
The kept number waits, whatever is drawn in between: after `randn()`, `rand()`, `randn()`
the second normal number is the partner of the first, made before the `rand`. A port has
to keep it too, or every draw after the first odd one is another number. The referee has
cases that draw normal numbers, then floats, integers and a shuffle, then normal numbers
again.

## The logarithm in the way

The formula has a logarithm in it, `ln(r2)`. Addition, multiplication, division and the
square root have one right answer in a float64, and every machine gives it. The logarithm
does not: its true value has endless digits, and a maths library returns a float close to
it, not always the closest. Two libraries can differ in the last bit. A difference of one
step between neighbouring floats is called one **unit in the last place**: for a number
near 1, about 0.0000000000000002.

nimarray uses the maths library of each target: C's on Nim, Nimony's own, the browser's in
JavaScript. NumPy uses C's. So what happens to the bell curve? `bits.nim` draws
{thousands(perDraw)} numbers of each kind from seed 0 on each target, and `measure.py`
compares them with NumPy's.
"""

block:
  type Row = object
    where, draw: string
    same, one, two, more: int
  var rows: seq[Row]
  for r in measured["rows"]:
    let draw = r["draw"].getStr
    if draw in ["standard_normal", "normal", "exponential"]:
      let target = r["target"].getStr
      rows.add Row(where: (if target == "c": "Nim, to C" elif target == "js": "JavaScript" else: "Nimony"),
                   draw: draw, same: r["same_bits"].getInt, one: r["one_ulp"].getInt,
                   two: r["two_ulp"].getInt, more: r["more"].getInt)
  let t = tabella(rows, groupnameCol = "where", rownameCol = "draw"):
    tabHeader &"How far from NumPy's, on {thousands(perDraw)} draws", "how many are the same, or 1, 2, 3 last places off"
    colsLabel:
      same: "same"
      one: "1"
      two: "2"
      more: "3"
    optCssTheme()
  nbTable t

nbText: &"""
Compiled to C on this machine ({measured["machine"].getStr}, the one NumPy's values were
stored on), every draw is NumPy's bits: it is the same logarithm. On the other two targets
about 3 normal draws in 100 differ, nearly all by one unit, and one in {thousands(perDraw)}
by three. `normal(10.0, 0.5)` differs less, because adding 10 rounds most of the difference
away. The floats of `randomSample` and `uniform`, measured the same way, are the same bits
on the three targets, all {thousands(perDraw)}.

What matters most is what cannot happen: the numbers can be a hair apart, and never out of
step. Which points are kept and which thrown away depends on `r2`, which is exact, and not
on the logarithm. So the same words are used for the same draws everywhere.

[Decision 0009](../../decisions/#0009-the-same-value-means-the-same-bits-except-where-numpy-itself-moves) already lets `exp`, `log`, `sin` and `cos` be 2 units
away, for this reason. The referee's cases passed with 2; the measurement on more draws
found the one that is 3 away. So the normal draws are allowed 4, and the measurement is
kept beside this post (`normals.json`).
"""

nbNote("""
NumPy's own normal numbers are not the same on every machine either: it calls the C
library's logarithm, and a Mac's is not Linux's. scikit-learn's tests compare floats within
a tolerance for this reason. The stream of whole numbers under it is what NumPy froze.
""", nkReference, "NumPy moves too")

nbText: &"""
## Shuffles and choices

A shuffle walks the list from the last place down to the second. At each place it draws a
place at or before it, with the mask and the throwing away of the whole numbers, and swaps
the two.

{piece("order")}

`permutation(n)` is that list. `shuffle(x)` and `permutation(x)` move the rows of an array
by it: the backend is asked for a `take` with the shuffled places, and for `shuffle` a
`write` of the result over the array. Both requests were already there.
"""

nbCode:
  let rng = randomState(0)
  echo rng.permutation(8)
  let rows = reshape(arange(8), @[4, 2])
  rng.shuffle(rows)
  echo rows

nbText: &"""
`choice` is four procedures in NumPy, by two questions: may an item be drawn twice
(`replace`), and are some items more likely (`p`)?

| | every item as likely | with `p` |
|---|---|---|
| **may repeat** | `randint`, one for each | a float for each, looked up in the running total of `p` |
| **no repeats** | the head of a permutation | floats again; the repeats are dropped, the items found get a `p` of 0, and it draws again for what is missing |

The last one is the oddest, and it is ported as it is:

{piece("chosen")}
"""

nbCode:
  let pick = randomState(0)
  echo pick.choice(10, 5)
  echo pick.choice(10, 5, replace = false)
  echo pick.choice(3, 8, p = asarray(@[0.8, 0.1, 0.1]))
  echo pick.choice(asarray(@[1.5, 2.5, 3.5]), 4)

nbText: """
## How it is spelled

A generator is made with a seed, and every draw is a call on it. The names are NumPy's old
ones, in camelCase where NumPy has an underscore. A draw without a size is one number.

| NumPy | nimarray |
|---|---|
| `rng = np.random.RandomState(42)` | `let rng = randomState(42)` |
| `rng.randn(2, 3)` | `rng.randn(2, 3)` |
| `rng.random_sample((2, 3))` | `rng.randomSample(@[2, 3])` |
| `rng.randint(0, 10, size=5)` | `rng.randint(0, 10, 5)` |
| `rng.choice(10, 3, replace=False)` | `rng.choice(10, 3, replace = false)` |
| `rng.shuffle(x)` | `rng.shuffle(x)` |
| `np.random.seed(0); np.random.rand(3)` | no hidden generator: `randomState(0).rand(3)` |

Other libraries spell a draw in other ways. Julia writes `randn(rng, 2, 3)`. PyTorch has
`torch.randn(2, 3, generator=g)`, and a hidden generator when `g` is left out. JAX hides
nothing: `jax.random.normal(key, (2, 3))`, with a key passed every time. NumPy's new
generator renamed its methods: `rng.standard_normal((2, 3))`, `rng.integers(0, 10, 5)`.
Arraymancer has `randomNormalTensor(2, 3)`, on Nim's own generator.

Two things here are choices, and both are in [decision 0041](../../decisions/#0041-random-numbers-are-numpy-s-legacy-ones-drawn-from-a-generator-the-program-makes), which
Pietro accepted. There is no generator hidden in the library: NumPy's `np.random.rand` draws
from one that every part of a program shares, and that is how two tests come to depend on
the order they run in. And the generator is a reference, as an array is: a procedure that
is given one draws from it, and the caller's generator has moved on.
"""

nbNote("""
The draws are part of `import nimarray`, under NumPy's old names. Two other ways were
weighed: the same names behind a second line, `import nimarray/random`, as drawing has its
own import; or the names of NumPy's new generator (`standardNormal`, `integers`, `random`)
on the old stream. The old names in the entry point are what this step built, because a
line of scikit-learn that draws then keeps its words. Pietro was asked on a card, with the
three as options, and handed the choice over on 24 December 2026 ("take decision yourself. I
will review tomorrow"). So the agents chose, and kept the old names in the entry point.

**Pietro's answer**, 25 December 2026: yes to the old names now, and NumPy's newer generator beside them in
[a later step](../../roadmap/).
""", nkQuestion, "Which names, and which import?")

nbText: &"""
## How it is checked

Cases came before code. `tools/reference.py` asks NumPy {thousands(randomCases)} questions
about its generator and writes the answers in {randomFiles} files of `reference/values/`.
A case is a seed, what is drawn before, one call, and what NumPy returned:

```text
case 0/int64/0..10/9
tol 0
in seed uint32 - : 0
in low int64 - : 0
in high int64 - : 10
arg size ints 9
arg dtype str int64
out int64 9 : 5 0 3 3 7 9 3 5 2
```

The seeds include 0, the largest (4294967295), and lists of several numbers, one longer
than the state. The draws include one number and thousands (1,500 floats remake the state
four times), every integer dtype with ranges at its edges, shuffles of arrays with one, two
and three axes, the four kinds of choice, and normal numbers after other draws.

The referee ran when this page was built, on Nim: {thousands(cpuTally.casesCompared)} cases
on the CPU backend and {thousands(tapeTally.casesCompared)} on the tape, the random ones
among them, {cpuTally.errors + tapeTally.errors} errors. The tape cannot be written to, so
it sits out the cases of `shuffle`. On the other two targets it was run by hand, and CI
runs it on every push:
"""

nbFold "What the referee printed on Nim, in JavaScript and on Nimony":
  nbText "```text\n" & readFile(here / "referee.txt").strip & "\n```\n"

nbText: &"""
In JavaScript 45 cases say *not yet*: they ask for whole numbers from a range that does not
fit an `int`, which has 32 bits there. The generator itself counts in 64 bits inside on
every target; it is the argument `high` that cannot be written. `randomState` takes a
`uint32` as well as an `int` for the same reason, so that the largest seeds can be given in
a browser.

`tests/test_random.nim` checks what the values do not say: that a copy of the variable is
the same generator, that each draw has the dtype, the shape and the backend asked for, that
`shuffle` is seen by every view of the array, and what fails (a seed below 0, a range with
nothing in it, probabilities that do not sum to 1).

The [user guide](../../guide/#random-numbers) has a new section, with examples that run on
the three targets, and the [Reference](../../api/) has every draw with an example.

## What is not here

- **The rarer distributions**: binomial, Poisson, gamma, multinomial, and a normal of
  several dimensions, which needs linear algebra (phase 4). Each is a port of NumPy's old
  code for it, with its cases first; a step that uses scikit-learn adds the one it needs.
- **NumPy's new generator**, `default_rng`. scikit-learn does not use it yet.
- **A generator without a seed.** NumPy seeds one from the operating system when none is
  given. Here a generator always has a seed.
- **`random`**, a second name NumPy has for `random_sample`.

## What this changes for nimarray

- Phase 1 has what its milestone asks for: the functions of a logistic regression with
  NumPy's values, and NumPy's random numbers. The milestone says "bit for bit": the post
  for the milestone should say what this one found, that it holds for everything but the
  draws through a logarithm.
- A new rule in [the rules for agents](../../agents/): a new draw is a port of NumPy's old
  code for it, never a formula from a textbook. The same distribution drawn another way is
  other numbers.
- The referee can now check something that has a state: a case says what was drawn before.
  The same shape will serve for anything else that remembers.
- Decision 0041: the agents chose the names and the import, and Pietro accepted them.
- A tolerance of 2 units passed {thousands(randomCases)} cases and was still too tight:
  only measuring on {thousands(perDraw)} draws showed it. For a function with a tolerance,
  measure on more than the cases.

## Sources

- NumPy 2.5.5, the code that was ported, read from the source archive on pypi.org:
  [mt19937.c](https://github.com/numpy/numpy/blob/main/numpy/random/src/mt19937/mt19937.c),
  [distributions.c](https://github.com/numpy/numpy/blob/main/numpy/random/src/distributions/distributions.c),
  [legacy-distributions.c](https://github.com/numpy/numpy/blob/main/numpy/random/src/legacy/legacy-distributions.c)
  and [mtrand.pyx](https://github.com/numpy/numpy/blob/main/numpy/random/mtrand.pyx).
  NumPy is BSD-3-Clause; the notices are in `NOTICE`.
- [NEP 19, Random number generator policy](https://numpy.org/neps/nep-0019-rng-policy.html):
  why the old stream is frozen and the new one is not.
- [Legacy random generation](https://numpy.org/doc/stable/reference/random/legacy.html), NumPy's
  page on `RandomState`.
- Makoto Matsumoto and Takuji Nishimura, *Mersenne Twister: a 623-dimensionally
  equidistributed uniform pseudo-random number generator*, ACM Transactions on Modeling and
  Computer Simulation, 1998; and [their page on it](http://www.math.sci.hiroshima-u.ac.jp/m-mat/MT/emt.html).
  The paper was not read for this step: the port follows NumPy's code.
- scikit-learn 1.10.0, the source archive from pypi.org, counted by `count_draws.py`; its
  [`check_random_state`](https://scikit-learn.org/stable/modules/generated/sklearn.utils.check_random_state.html).
- How others spell a draw, from memory of their documentation and not read again today:
  [Julia's Random](https://docs.julialang.org/en/v1/stdlib/Random/),
  [torch.randn](https://pytorch.org/docs/stable/generated/torch.randn.html),
  [jax.random](https://docs.jax.dev/en/latest/jax.random.html),
  [NumPy's Generator](https://numpy.org/doc/stable/reference/random/generator.html).
"""

nbSave
