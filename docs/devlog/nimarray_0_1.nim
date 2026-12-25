## devlog: 25 Dec 2026 AD | nimarray 0.1, and a snowflake for you | An array interface library for Nim that follows the Python array API standard, with a first complete backend that answers like NumPy. Type your name, and it grows you a snow crystal.
## kind: release
import std/[strutils, strformat, json, os]
import nimib
import ../blocks
import nimarray
import nimarray/draw
import ../../examples/scipy/elementwise
import ../../tools/conformance
import data/nimarray_0_1/[app, check]

nbInit
nb.usePost(toc = false)     # the snowflake comes first, then the contents

let standard = parseFile(docsDir / "data" / "coverage.json")
var done, wanted = 0
proc count(node: JsonNode) =
  ## Every function of the standard in the coverage map, and the ones that are here.
  case node.kind
  of JObject:
    if node.hasKey("status"):
      inc wanted
      if node["status"].getStr == "done": inc done
    for _, v in node: count(v)
  of JArray:
    for v in node: count(v)
  else: discard
count(standard)
let tally = conformance(bkCpu, quiet = true)
doAssert tally.errors == 0
let posts = devlogPosts()
let differences = parseFile(docsDir / "data" / "two_compilers.json")["findings"].len
type Asked = tuple[name, nim2, nimony: string]
var asked: seq[Asked]            # each program of reference/differences starts with the two answers
for path in walkFiles(docsDir.parentDir / "reference" / "differences" / "*.nim"):
  let lines = readFile(path).splitLines
  asked.add (path.splitFile.name, lines[0].split(": ", 1)[1], lines[1].split(": ", 1)[1])
proc silentLine(name, what: string): string =
  ## A line for a program that both compilers run, and that prints two different things.
  const prints = "prints "
  for p in asked:
    if p.name == name:
      doAssert p.nim2.startsWith(prints) and p.nimony.startsWith(prints) and p.nim2 != p.nimony, name
      return "- " & what & ": **" & p.nim2[prints.len .. ^1] & "** on Nim 2, **" & p.nimony[prints.len .. ^1] & "** on Nimony\n"
  doAssert false, name
var silent = 0
for p in asked:
  if p.nim2.startsWith("prints ") and p.nimony.startsWith("prints ") and p.nim2 != p.nimony: inc silent
doAssert silent == 5             # the list below names them all
let loops = parseFile(docsDir / "devlog" / "data" / "a_plugin_that_knows_arrays" / "measured.json")
proc nanoseconds(who, formula: string): string =
  ## What the post on the plugin measured, on a million numbers.
  for row in loops[who]:
    if row["n"].getInt == 1_000_000: return formatFloat(row[formula].getFloat, ffDecimal, 1)
let bell = readFile(docsDir.parentDir / "guide" / "oneloop.nim").split("\n", 2)[2].strip
let bellSays = readFile(docsDir.parentDir / "guide" / "oneloop.txt").split("\n", 1)[1].strip
proc thousands(n: int): string = insertSep($n, ',')

nbInteractive("flake", firstPanel(), """
**Type your name and press grow.** The same name always grows the same crystal. *Copy its link* gives a link that grows it for someone else.
""")

nbHowMade """
**1. The weather.** The name becomes a seed, and NumPy's random numbers draw how damp the air is at twelve distances from the centre:
""" & codeOf("flake.nim", "weatherOf") & """

**2. The growth.** One step, repeated until an arm is near the edge. It is explained below:
""" & codeOf("flake.nim", "around", "grow") & """

**3. The drawing.** A mask picks the cells of ice, arithmetic on arrays places them, and each becomes a hexagon in one of six shades. The more water it holds, the paler it is:
""" & codeOf("picture.nim", "ice") & """

**References**

- The model: Clifford A. Reiter, [*A Local Cellular Model for Snow Crystal Growth*](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html), 2005. The changing weather is his idea too. Taking it from a name is ours.
"""

nbToc

nbText: &"""
[nimarray](../../) is an array interface library for [Nim](https://nim-lang.org) that follows the [Python array API standard](https://data-apis.org/array-api/latest/). It works on Nim 2, compiled
to C or JavaScript, and on [Nimony](https://github.com/nim-lang/nimony). This first release comes with its first complete backend, a NumPy equivalent for nearly all the required part of the standard.

The crystal above grew with it, in your browser. To use it in your own program:

```sh
nimble install https://github.com/pietroppeter/nimarray
```

```nim
import nimarray

let table = reshape(arange(12), @[3, 4])
echo table[_, 1 .. 2] * 10 + 0.5
```
"""

nbNote(&"""
- **One array type**, with NumPy's rules and Nim's syntax. {done} of the {wanted} names of the
  [Python Array API standard](https://data-apis.org/array-api/latest/) are here.
- **NumPy's answers.** {tally.cases.thousands} calls are compared with what NumPy returned, nearly all of them to the last bit.
- **Three places to run**, from one source: Nim 2.4, [Nimony](https://github.com/nim-lang/nimony), and a web page.
- **An experiment.** It is young, often slower than NumPy on large arrays, and has no linear algebra yet beyond the matrix product.
""", nkInfo, "nimarray 0.1 in four lines")

nbText: """
## Why I made it

*In Pietro's words, spoken on Christmas morning and tidied up.*

Nim already has array libraries. The main one is [Arraymancer](https://github.com/mratsim/Arraymancer), by Mamy Ratsimbazafy, who is famous for creating yet another array library:
there is [Laser](https://github.com/numforge/laser), and the most recent is the one behind [Tattletale](https://github.com/mratsim/tattletale), an inference engine. And
[Flambeau](https://github.com/SciNim/flambeau) has the bindings to PyTorch. An array library was not something I particularly cared about. I made this one for two reasons.

**The first is a standard.** At the end of November I was at [Compute! Paris](https://compute.events/paris2026/schedule.html), where Lucas Colley gave an interesting talk,
[The road(map) towards SciPy 2.0](https://pretalx.com/compute-paris-2026/talk/RUCENH/). That is how I discovered the [Python array API standard](https://data-apis.org/array-api/latest/).
SciPy 2.0 adopts it, and is now a [release candidate](https://pypi.org/project/scipy/2.0.0rc1/). [scikit-learn](https://scikit-learn.org/stable/modules/array_api.html) adopts it too.

So I realized that if I build an array *interface* library, I have a perfect reference on how to build it. I still have to build the part that is idiomatic Nim, but the reference is there. And NumPy
is the reference for the first backend. An interface needs at least two backends, because just one doesn't cut it. That is what we are doing here.

**The second is how I program now**: [automatic programming](https://antirez.com/news/159), as Salvatore Sanfilippo calls it, or agentic development. Starting with
[nanuq](https://pietroppeter.github.io/nanuq/), then [tabelline](https://pietroppeter.github.io/tabelline/), [nimaki](https://pietroppeter.github.io/nimaki/) and
[gleam in nim](https://pietroppeter.github.io/gleam-in-nim/), I did a number of things that were more and more automated, with a framework called
[Operetta](https://pietroppeter.github.io/claude-artifacts/a-month-with-claude/). I am still iterating on it, and I am almost ready to write it down.

So I can do very ambitious things now. For a niche language like Nim, you can build an ecosystem in an easy way. I said, okay, let's try to do scikit-learn. scikit-learn depends on SciPy, and SciPy
depends on NumPy. That's the gist.
"""

nbNote("""
**Still to come, in Pietro's words**: a moment from these days, and what he hopes readers will do with it.
""", nkQuestion, "Two more answers")

nbText: """
## A snowflake, line by line

Take a floor of hexagonal tiles in damp air, each tile with a little water. One tile in the middle is ice. In 2005 the mathematician Clifford
Reiter found that two rules are enough to grow a crystal from it:

1. **Ice, and every tile that touches ice, keeps its water**, and gets a little more from above and below.
2. **All other water spreads out**, each tile sharing with its six neighbours.

A tile with one unit of water or more is ice. The tips of the crystal reach into damp air and grow fast. The bays between them
have used up theirs. That is all it takes to get arms, and arms on the arms.

### The floor

How far is each tile from the middle? A column of rows and a row of columns, added together, make the whole floor. That is **broadcasting**:
"""

nbCode:
  let row = arange(7).reshape(@[7, 1]) - 3
  let col = arange(7).reshape(@[1, 7]) - 3
  let far = (abs(row) + abs(col) + abs(row + col)) / 2
  echo far[3, _]                    # the row through the middle

nbFigure "How many tiles away from the middle, on a floor of seven by seven":
  draw(astype(far, dtInt64))

nbText: """
The hexagons are stored in a square, each row pushed half a tile sideways. The six 1s around the 0 are the neighbours of the middle.

### The neighbours

To ask every tile about its neighbours, slide the whole floor by one and add. No loop, and no index to get wrong:

""" & codeOf("flake.nim", "around") & """

### The two rules

The questions are **masks**, arrays of true and false, and `where` chooses with them. This is the whole step:

""" & codeOf("flake.nim", "grow") & """

`touched` is the first rule, the average is the second. The line with `f.far` keeps the air damp at the edge.

### The weather

A real snowflake falls through changing air, and all its arms meet the same changes. Here the changes come from your name. nimarray has NumPy's
`RandomState`, so the same seed draws the same numbers:
"""

nbCode:
  let rng = randomState(2026)
  echo rng.uniform(0.36, 0.6, @[3])

nbText: """
### The same crystal in Python

NumPy grew five of these crystals with the same steps. The page compares them now, as it is built:
"""

nbCode:
  echo checkFlakes()

nbText: """
Hundreds of steps on 14,641 tiles, and the sum of all the water is the same to the last bit. It is also the same on Nimony and in JavaScript.

## What else it can do today

### Read and write with Nim's brackets

`_` is a whole axis, `^1` is the last, and `..` includes its end, as everywhere in Nim. What you get is a view: nothing is copied.
"""

nbCode:
  let table = reshape(arange(12), @[3, 4])
  echo table[^1, _]
  echo table[_, 0 .. ^1 | 2]        # every second column
  let copyOfIt = copy(table)
  copyOfIt[copyOfIt > 8] = 0        # a mask
  echo copyOfIt

nbText: """
### Draw what you have

`import nimarray/draw` shows an array, and where its numbers are in memory. Here is a view of every second column:
"""

nbFigure "Six numbers of twelve, read with a stride of 2 along a row":
  draw(table[_, 0 .. ^1 | 2], memory = true)

nbText: """
### Learn from data

A logistic regression, trained in three lines. `∙` is the matrix product (`matmul` if your keyboard disagrees):
"""

nbCode:
  let X = asarray(@[@[0.5, 1.0], @[1.0, 2.0], @[1.5, 0.5], @[3.0, 2.5], @[3.5, 3.0], @[4.0, 2.0]])
  let y = asarray(@[0.0, 0.0, 0.0, 1.0, 1.0, 1.0])
  let w = zeros(2)
  let b = zeros(1)
  for step in 1 .. 200:
    let p = 1 / (1 + exp(-(X ∙ w + b)))
    w -= 0.5 * (X.T ∙ (p - y)) / 6
    b -= 0.5 * mean(p - y)
  echo 1 / (1 + exp(-(X ∙ w + b))) > 0.5

nbText: """
You can put points on a board and [watch a line learn](../watch-a-line-learn/) from them. In the repository's `examples/` there is also
[a logistic regression like scikit-learn's](../a-logistic-regression-like-scikit-learns/), which ends at the same coefficients.

### Solve many equations at once

The first piece of SciPy is written with it, as a program in the repository's `examples/`. It finds where a function is zero, for a whole array of problems together. Here are three square roots:
"""

nbCode:
  let numbers = asarray(@[2.0, 9.0, 2026.0])
  proc gap(x: Array; args: seq[Array]): Array = x * x - args[0]
  echo findRoot(gap, (zeros(3), numbers), @[numbers]).x

nbText: """
Its answers are SciPy's, to the last bit ([Many searches at once](../many-searches-at-once/)).

### Turn a formula into one loop, on Nimony

`a + b * c` walks through memory twice: all the products, then all the sums. Nimony lets a library read your code while it compiles, and
rewrite it. So nimarray can turn a whole formula into one loop, with no arrays in between. A module asks for it with one line, `oneLoop()`, and its formulas stay as they are:
"""

nbText: "```nim\n" & bell & "\n```\n\n```text\n" & bellSays & "\n```"

nbText: &"""
A formula of twelve operations on a million numbers went from {nanoseconds("nimony", "twelve")} to {nanoseconds("joined", "twelve")} nanoseconds a number, where NumPy takes {nanoseconds("numpy", "twelve")}.
A formula of two operations gains little: {nanoseconds("nimony", "two")} to {nanoseconds("joined", "two")}. The answers are the same to the last bit.

**It is experimental**, and it joins only `float64` arrays of one shape that lie in one block of memory. The rest runs as written. On Nim 2 and in a browser the line does nothing.
How it works: [A plugin that knows arrays](../a-plugin-that-knows-arrays/).
"""

nbText: """
### And play

| | |
|---|---|
| [A Mandelbrot set, broadcast](../a-mandelbrot-set-broadcast/) | complex numbers, and a set to zoom into |
| [Game of Life on an array](../game-of-life-on-an-array/) | a cousin of the snowflake, to press |
| [A sound as a picture](../a-sound-as-a-picture/) | a spectrogram, with sound |
| [Heal a picture](../heal-a-picture/) | missing pixels, filled in from their neighbours |
"""

nbText: &"""
## One source for Nim 2 and Nimony

[Nimony](https://github.com/nim-lang/nimony) is the new Nim compiler, and it is still being built. nimarray compiles on both. What differs between them stays in one
folder, [`compat/`](https://github.com/pietroppeter/nimarray/tree/main/src/nimarray/compat), and every difference we meet gets a row on the page
[Nim 2 and Nimony](../../two-compilers/): {differences} so far, a few of them about JavaScript.

Most rows come with a program of a few lines, {asked.len} of them, so a tool can ask both compilers again when either moves. Usually one compiler refuses the
program and says why. The dangerous ones are silent: both run, and print different things. These are all we know:

"""

nbText: silentLine("fraction_of_integers", "`let x: float = 1/3`") &
  silentLine("backwards_end", "`\"abcd\"[0 ..< ^1]`") &
  silentLine("cast_that_widens", "`cast[int16](-1'i8)`") &
  silentLine("sine", "`sin(2.5)`") &
  silentLine("sink_while_lent", "a value lent and given away in one call")

nbText: """
In the last one it is Nim 2 that is wrong. ([A fresh Nimony, and fifty questions for two compilers](../a-fresh-nimony/) has the whole list.)

Pietro's view is that libraries developed with agents should target both compilers, and have a compatibility layer that points out the differences, so that Nim 2 and
Nimony can converge. How they converge is decided outside the library. What the library can give is the list, with examples that run.

It has already worked once. On 22 December Pietro [announced yammy](https://forum.nim-lang.org/t/14343), a small YAML parser that compiles on both, with
[a page on what was missing in Nimony](https://pietroppeter.github.io/yammy/nimony.html#what-is-missing-in-nimony). Fourteen minutes later Araq, the creator of Nim, replied:

> I gave https://pietroppeter.github.io/yammy/nimony.html#what-is-missing-in-nimony to my agent.

Three days later, Nimony covered four of the six gaps, and yammy's compatibility module had no code left. In its place the thread has a new finding: a crash, in a few lines that anyone can run.

nimarray's layer is larger, and will not shrink to nothing as fast. Three pieces of it are already marked with the place they should move to, on both sides:

| What nimarray adds | Where it could live |
|---|---|
| `expm1` and `log1p`, which Nimony has | Nim 2, `std/math` |
| `echo` for a type of your own, which Nim 2 has | Nimony, `std/syncio` |
| Asking whether a reference has one owner | Nimony, under a public name |
"""

nbText: """
## What it cannot do yet

- **Linear algebra**: no `solve`, `inv` or `svd`, only products. Fourier transforms are missing too.
- **Speed**: it is plain Nim on one thread. On large arrays about half of the operations we timed take as long as NumPy's ([Every loop over plain rows](../every-loop-over-plain-rows/)). A few are far slower: `exp`, `uniqueValues`, large matrix products.
- **A second real backend**: the design has room for other backends, but only the CPU one computes today.
- **A promise not to change**: names and syntax can still move before 1.0.

Today, for real work in Nim, use [Arraymancer](https://github.com/mratsim/Arraymancer). nimarray learned a lot from it.
"""

nbText: &"""
## How it was made

Pietro Peterlongo directs, decides and reviews, mostly from a phone. Claude, Anthropic's AI model, writes the code and these pages. The first commit is from 23 December.

Code written that fast needs a reason to be trusted, so everything is there to check: NumPy's answers for every function, {posts.len} posts that explain each step
([Devlog](../)), the [decisions](../../decisions/) with their reasons, and [who took them](../../human-decisions/).

## Try it

- [User guide](../../guide/): start here. Its examples run in the page.
- [Coming from NumPy](../../guide/#coming-from-numpy): what is spelled differently.
- [Roadmap](../../roadmap/): linear algebra comes next. A Python package is [being studied](../nimarray-for-python/).
- [Issues](https://github.com/pietroppeter/nimarray/issues): if something breaks or reads badly, please say so.

And if you like your snowflake, share its link. Merry Christmas! ❄

## Sources

- Clifford A. Reiter, *A local cellular model for snow crystal growth*, Chaos, Solitons & Fractals 23, 2005: [the preprint](https://webbox.lafayette.edu/~reiterc/mvp/sfn/sfn_pp.pdf) and
  [its pictures](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html). Our edge is a hexagon, his is a circle.
- NumPy {pin.numpy}, asked for the same crystals (`numpy_flake.py`).
- The Nim forum, [the thread on yammy](https://forum.nim-lang.org/t/14343), read on 25 December 2026.
- This repository: [the coverage map](../../coverage/), and the posts linked above.
"""

nbAppScript "data/nimarray_0_1/app.nim"

nbSave
