## devlog: 25 Dec 2026 AD | nimarray 0.1, a Christmas release | An array interface library for Nim that follows the Python array API standard, with a first complete backend that answers like NumPy. For Nim (C and JS) and Nimony.
## kind: release
import std/[strutils, strformat, json, os]
import nimib
import ../blocks, ../benchmarks
import nimarray
import nimarray/draw
import ../../examples/scipy/elementwise
import ../../tools/conformance
import data/nimarray_0_1/[app, check, states]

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
var loose = 0                    # the cases that allow a few units in the last place
for path in walkFiles(docsDir.parentDir / "reference" / "values" / "*.nim"):
  let text = readFile(path)
  for mark in ["tol ", "whole "]:
    var at = text.find(mark)
    while at >= 0:
      if text[at + mark.len] in {'1' .. '9'}: inc loose
      at = text.find(mark, at + 1)
doAssert loose > 0 and loose < 500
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
      return "- " & what & " ([the program](https://github.com/pietroppeter/nimarray/blob/main/reference/differences/" & name & ".nim)): **" & p.nim2[prints.len .. ^1] & "** on Nim 2, **" & p.nimony[prints.len .. ^1] & "** on Nimony\n"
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

let pypi = parseFile(docsDir / "devlog" / "data" / "where_arrays_are_used" / "pypi_deps.json")
let needNumPy = pypi["watch"]["numpy"]["required"].getInt
let popular = pypi["packages"].getInt
doAssert popular div needNumPy == 9          # "one in nine", below
let speed = readBench(docsDir / "devlog" / "data" / "the_slow_loops" / "after.json")
proc beside(n: int): string =
  &"{speed.count(n, vFaster)} operations are faster, {speed.count(n, vEven)} about even and {speed.count(n, vSlower)} slower"
let oneModule = readFile(docsDir / "devlog" / "data" / "nimarray_0_1" / "raises.nim").split("\n\n", 1)[1].strip

nbInteractive("flake", firstPanel(), "[How it grows, line by line](#a-snowflake-line-by-line)")

nbFold "How this picture was made":
  nbText """
The crystal itself, its two rules and its weather, is explained in [section 4](#a-snowflake-line-by-line). This is what the app does around it.

**1. The drawing.** A mask picks the cells of ice, arithmetic on arrays places them, and each becomes a hexagon in one of six shades. The more water it holds, the paler it is:
""" & codeOf("picture.nim", "ice") & """

**2. The fall.** All the flakes in the air are arrays too: where they are, and how near. One step moves them all, sixty times a second.

- **Down**, each keeps its speed. Star-shaped crystals nearly do. Masahiro Kajikawa dropped real ones in still, cold air and photographed them from two sides: the speed down varied by 1 to 3%, and the speed sideways by 5 to 20% of the speed down.
- **Sideways**, the wind is Perlin's noise, a random number that changes smoothly, here with the height and the time. So flakes at one height feel the same gust.
- **Each swings** in its own time, leans into its swing, and turns slowly. In Kajikawa's photographs an unsteady crystal drifts along a line, swings in a zigzag, or turns while it draws an ellipse or a spiral. The ones that swing do not turn: doing both is our liberty.
- **Near flakes** are larger, faster and more solid than far ones.
""" & codeOf("snowfall.nim", "noise", "swing", "fall") & """

**3. What it can be doing.** These are all its states and what moves it from one to the next. The program asks this table, and the diagram is drawn from it:
"""
  nbMermaid diagram(), "The states of the app. An arrow that comes back to its own state changes nothing in what you can do next."
  nbText """
**4. The counter.** Every array of the app lives on a backend that computes with nimarray's own and counts what it is asked. A program can [bring its own backend](../../backends/), so nothing else had to change.

- **An array operation** is one request, whatever the size of the array: add two arrays, slide one, choose with a mask.
- **A calculation** is one number worked out by such an operation, or read by a sum or a maximum. Moving numbers around counts none.

The usual unit is the **flop**, one operation on one or two floats. Our calculations are close to it, but they also count comparisons and choices, which a flop leaves out. Flops *per second* is a speed, and this is only a count.
""" & codeOf("counter.nim", "after", "worked", "binary") & """

In these files `{.raises: ArrayError.}` and `{.canFail.}` are there for Nimony; Nim 2 does not ask for them ([7.2](#what-nimony-asks-for-raises)).

**References**

- The model: Clifford A. Reiter, [*A Local Cellular Model for Snow Crystal Growth*](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html), 2005. The changing weather is his idea too. Taking it from a text is ours.
- How crystals fall: Masahiro Kajikawa, [*Observations of the Falling Motion of Plate-Like Snow Crystals, Part I*](https://www.jstage.jst.go.jp/article/jmsj1965/70/1/70_1_1/_article/-char/en), 1992. The speeds are in its section 3.3, the ways to fall in 3.1.
- The noise: Ken Perlin, [*Improving Noise*](https://mrl.cs.nyu.edu/~perlin/paper445.pdf), 2002. The smooth way from one slope to the next is the curve of its section 3, 6t⁵ − 15t⁴ + 10t³, which starts and ends without a jolt.
"""

nbText: """
[nimarray](../../) is an array interface library for [Nim](https://nim-lang.org) that follows the [Python array API standard](https://data-apis.org/array-api/latest/): one agreed list of functions, and how each behaves, so that the same code can
run on NumPy, PyTorch and other array libraries. It works on Nim 2, compiled to C or JavaScript, and on [Nimony](https://github.com/nim-lang/nimony), the new Nim compiler, which is still being built.

What computes behind the interface is a **backend**. This first release comes with its first complete one, a NumPy equivalent for nearly all the required part of the standard. Two more show that it can be swapped: a toy *tape*, which
records what you ask and computes later, and [Arraymancer](../arraymancer-as-a-backend/), through a small bridge.

To use it in your own program:

```sh
nimble install nimarray
```

It needs Nim 2.4 or later and no other package, and its licence is MIT. **It is an experiment, and young**: names and syntax can still move, and today, for real work in Nim, use
[Arraymancer](https://github.com/mratsim/Arraymancer).

Then `import nimarray`, and:
"""

nbCode:
  let table = reshape(arange(12), @[3, 4])
  let part = table[_, 1 .. 2] * 10 + 0.5      # columns 1 and 2, of every row
  echo part

nbText: """
With `import nimarray/draw` an array draws itself. This page is a [nimib](https://github.com/pietroppeter/nimib) notebook, and this is all it writes for the figure:
"""

nbFigureCode "The same array, drawn":
  draw(part)

nbText: """
`nimble install nimarray` gives you [0.1.2](https://github.com/pietroppeter/nimarray/releases/tag/v0.1.2). 0.1.0 came out this morning. During the day [0.1.1](https://github.com/pietroppeter/nimarray/releases/tag/v0.1.1) moved to
[a newer Nimony](../a-fresh-nimony/), and 0.1.2 added the [Arraymancer backend](../arraymancer-as-a-backend/) and [faster loops](../the-slow-loops/).

*Who speaks: Claude, Anthropic's AI model, wrote this page. The parts marked as Pietro's words are what he said when asked, shortened. "We" is the two of us.*
"""

nbToc("Contents", true)

nbText: &"""
## What is in it, and where it goes

- **One array type**, with NumPy's rules and Nim's syntax. {done} of the {wanted} functions of the standard are here.
- **NumPy's answers.** {tally.cases.thousands} calls are compared with what NumPy returned, all but {loose} of them to the last bit. Those are calls where NumPy's own answer moves from one machine to another, such as `exp` and `sin`: there a few units in the last place are allowed.
- **Three places to run**, from one source: Nim 2.4, Nimony, and a web page.
- **Three backends.** One in plain Nim, which is the default and runs everywhere. [Arraymancer](../arraymancer-as-a-backend/)'s tensors, on Nim 2 and C, for a program that asks for them. And a small one that
  records what you ask and computes it when you read the numbers: a toy, there to prove that a backend can be lazy. [Others can add theirs](../../backends/). That is also why it is not a part of Arraymancer: it is an interface, and Arraymancer is one of the things behind it.
- **Around the array**: NumPy's random numbers, drawings, and on Nimony a formula turned into one loop.

**Where it goes**: linear algebra and Fourier transforms are the next phase of the [roadmap](../../roadmap/). Then SciPy, then scikit-learn: those are the goals. 

**And from Python**, as a preview: scikit-learn's own logistic regression already runs on nimarray arrays, with Arraymancer behind them if you like, and finds the same coefficients as with NumPy. It was run from a build made by hand: there is no Python package yet, but
[here is how it works](../nimarray-for-python/#with-arraymancer-behind-it).

It is an experiment, and it is young: [section 8](#what-it-cannot-do-yet) says what is missing.

## Why I made it

*In Pietro's words.*

Nim already has array libraries. The main one is [Arraymancer](https://github.com/mratsim/Arraymancer), by Mamy Ratsimbazafy, who is famous for creating yet another array library: there is
[Laser](https://github.com/numforge/laser), and now the one inside [Tattletale](https://github.com/mratsim/tattletale), an inference engine. [Flambeau](https://github.com/SciNim/flambeau) has the bindings to PyTorch.
One more was not something I particularly cared about. Two things changed that.

**A standard.** At the end of November, at [Compute! Paris](https://compute.events/paris2026/schedule.html), Lucas Colley gave a talk on
[the road to SciPy 2.0](https://pretalx.com/compute-paris-2026/talk/RUCENH/), and I discovered the [Python array API standard](https://data-apis.org/array-api/latest/).
SciPy 2.0, now a [release candidate](https://pypi.org/project/scipy/2.0.0rc1/), adopts it, and so does [scikit-learn](https://scikit-learn.org/stable/modules/array_api.html).
So an array *interface* library has a perfect reference to build on, and its first backend has one too: NumPy. What is left to find is the part that is idiomatic Nim. And an interface needs at least two backends,
because just one doesn't cut it.

**The way I program now**: [automatic programming](https://antirez.com/news/159), as Salvatore Sanfilippo calls it. [nanuq](https://pietroppeter.github.io/nanuq/), [tabelline](https://pietroppeter.github.io/tabelline/),
[nimaki](https://pietroppeter.github.io/nimaki/) and [gleam in nim](https://pietroppeter.github.io/gleam-in-nim/) were each more automated than the one before, with a framework I call Operetta. I am still iterating on it, and
will tell more when I have an article to share.

So I can be very ambitious now, and a niche language like Nim can get an ecosystem. I said, okay, let's try to do scikit-learn. It depends on SciPy, and SciPy depends on NumPy. That's the gist.

### Why an array matters, as we found on the way

*This part sums up three posts of the devlog, linked as they come: research done while building, on what an array is for.*

That was the reason to start. While building it we asked [why arrays](../why-arrays/), and speed was not the answer: in Nim a loop over a `seq` is fast already. An array gives four other things:

1. **A shape**, always a full rectangle, in as many dimensions as [the thing itself has](../why-many-dimensions/).
2. **An operation said once**, for all the numbers together.
3. **A part of it without a copy**: a column, every second row, the table turned around.
4. **A common currency.** Every library takes and gives the same array, so libraries written by people who never met work together.

The fourth is what makes an ecosystem. In Python one package in nine, among the {popular.thousands} most downloaded, requires NumPy ([Where arrays are used](../where-arrays-are-used/)). SciPy and scikit-learn stand on it,
and that is why the way to them starts here.

## How I made it

Pietro directs, decides and reviews, mostly from a phone. Claude, Anthropic's AI model, writes the code and these pages. The first commit is from 23 December. The rest is in Pietro's words.

With automatic programming you do not look at the code anymore, and you do not look at pull requests. AI is very good at writing libraries, much better than us, as people would say. So how do you keep in control, and how
do you steer?

**I want to read prose.** Instead of a diff, an article that tells me: I have done this, this is my thinking, this is why I did it. So the library is developed through a series of posts, collected in a
[devlog](../): {posts.len} so far. The [decisions](../../decisions/) are written down too, and [who took them](../../human-decisions/).

**You have to use it.** We do not just build a library, we use it already, and we go on [side quests](../../side-quests/).

I don't need to see the full code. I can more or less trust it, especially with additional guardrails: here, every function is compared with NumPy.

*What those guardrails are, in numbers.* Nobody has read this code line by line. What checks it is NumPy: {tally.cases.thousands} calls, each with the answer NumPy gave, on Nim 2, on Nimony and in JavaScript.
They run for every pull request, before it is merged. A bug can still be there, where no case looks. If you find one, an [issue](https://github.com/pietroppeter/nimarray/issues) with the few lines that show it is all it takes.

### The articles I am excited about

The other thing AI is particularly good at is research, and explaining what it found.

- **Drawing.** I asked how people [draw arrays](../pictures-of-an-array/), and we ended up with [an API to draw them](../a-standard-way-to-draw-an-array/), which can then explain all the other concepts. I think this is critical: use the AI to
  explain what it is doing, in a visual and possibly interactive way. Nim and [nimib](https://github.com/pietroppeter/nimib) are particularly good for that.
- **History.** [APL and the people around it](../the-first-arrays/), [Iverson's examples](../iversons-examples-run-again/), [how NumPy started](../how-numpy-started/). There are tons, and I have read them only partly so far.
- **[The Mandelbrot set](../a-mandelbrot-set-broadcast/)**, which was my first project in the computing lab at university, in C.
"""

nbText: """
## A snowflake, line by line

Back to the crystal at the top of the page: this is all of it, and a good way to see what working with arrays is like.

Take a floor of hexagonal tiles in damp air, each tile with a little water. One tile in the middle is ice. The two rules of Clifford Reiter's model (2005) grow a crystal from it:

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

A real snowflake falls through changing air, and all its arms meet the same changes. Here the changes come from your text. nimarray has NumPy's
`RandomState`, so the same seed draws the same numbers. The text becomes the seed, and the seed draws how damp the air is at twelve distances from the middle:
""" & codeOf("flake.nim", "weatherOf") & """

Three such numbers, from another seed:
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

## What it can do today

### Draw what you have

`import nimarray/draw`, and an array is a picture. First the array as it is, with its shape and its dtype:
"""

nbFigure "Twelve numbers, three rows of four":
  draw(table)

nbText: """
Then where its numbers are. Memory is one long row, whatever the shape, and the **strides** say how far to jump for the next row and the next column:
"""

nbFigure "The same array, and its memory":
  draw(table, memory = true)

nbText: """
So a part of an array needs no copy. Every second column is the same memory, read with a longer jump. That is a **view**:
"""

nbFigure "Every second column: the memory has not changed, the stride along a row is now 2":
  draw(table[_, 0 .. ^1 | 2], memory = true)

nbText: """
### Read and write with Nim's brackets

`_` is a whole axis, `^1` is the last, and `..` includes its end, as everywhere in Nim. What you get is a view: nothing is copied.
"""

nbCode:
  echo table[^1, _]
  echo table[_, 0 .. ^1 | 2]        # every second column
  let copyOfIt = copy(table)
  copyOfIt[copyOfIt > 8] = 0        # a mask
  echo copyOfIt

nbText: """
### Turn a formula into one loop, on Nimony

`a + b * c` walks through memory twice: all the products, then all the sums. On Nimony a library can bring a plugin that reads a whole module while it compiles,
with nothing wrapped around your code, and that can tell when an array has no other owner. So nimarray can turn a whole formula into one loop, with no arrays in between. (A macro on Nim 2 could do a part of this. It is not built.) A module asks for it with one line, `oneLoop()`, and its formulas stay as they are:
"""

nbText: "```nim\n" & bell & "\n```\n\n```text\n" & bellSays & "\n```"

nbText: &"""
A formula of twelve operations on a million numbers went from {nanoseconds("nimony", "twelve")} to {nanoseconds("joined", "twelve")} nanoseconds a number, where NumPy takes {nanoseconds("numpy", "twelve")}.
A formula of two operations gains little: {nanoseconds("nimony", "two")} to {nanoseconds("joined", "two")}. And it does not always catch up: a sigmoid went from {nanoseconds("nimony", "sigmoid")} to {nanoseconds("joined", "sigmoid")},
where NumPy takes {nanoseconds("numpy", "sigmoid")}, because its time is in the exponential and not in the loop. These were measured once, on a shared cloud machine. The answers are the same to the last bit.

**It is experimental**, and it joins only `float64` arrays of one shape that lie in one block of memory. The rest runs as written. On Nim 2 and in a browser the line does nothing.
How it works: [A plugin that knows arrays](../a-plugin-that-knows-arrays/).
"""

nbText: &"""
## What you can build with it

These are not in the package: they are programs written with it, to read and to copy. What for? [Where arrays are used](../where-arrays-are-used/) goes through who needs an array, from pictures to the climate.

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
You can put points on a board and [watch a line learn](../watch-a-line-learn/) from them. The folder [`examples/`](https://github.com/pietroppeter/nimarray/tree/main/examples) of the repository has
[a logistic regression like scikit-learn's](../a-logistic-regression-like-scikit-learns/), which ends at the same coefficients.

### Solve many equations at once

The first piece of SciPy is an example there too. `findRoot` finds where a function is zero, for a whole array of problems together. Here are three square roots:
"""

nbCode:
  let numbers = asarray(@[2.0, 9.0, 2026.0])
  proc gap(x: Array; args: seq[Array]): Array = x * x - args[0]
  echo findRoot(gap, (zeros(3), numbers), @[numbers]).x

nbText: """
Its answers are SciPy's, to the last bit ([Many searches at once](../many-searches-at-once/)).

### And play

Things to press, each explained from scratch:

| | |
|---|---|
| [Why so many dimensions?](../why-many-dimensions/) | a ladybird on a leaf, from a grey picture to a clip |
| [A Mandelbrot set, broadcast](../a-mandelbrot-set-broadcast/) | complex numbers, and a set to zoom into |
| [Game of Life on an array](../game-of-life-on-an-array/) | a cousin of the snowflake |
| [A sound as a picture](../a-sound-as-a-picture/) | a spectrogram, with sound |
| [Heal a picture](../heal-a-picture/) | missing pixels, filled in from their neighbours |
"""

nbText: &"""
## One source for Nim 2 and Nimony

[Nimony](https://github.com/nim-lang/nimony) is the new Nim compiler, and it is still being built. nimarray compiles on both. What differs between them stays in one
folder, [`compat/`](https://github.com/pietroppeter/nimarray/tree/main/src/nimarray/compat), and every difference we meet gets a row on the page
[Nim 2 and Nimony](../../two-compilers/): {differences} so far, a few of them about JavaScript.

### The silent differences

Most rows come with a program of a few lines, {asked.len} of them, so a tool can ask both compilers again when either moves. Usually one compiler refuses the
program and says why. The dangerous ones are silent: both run, and print different things. These are all we know:

"""

nbText: silentLine("fraction_of_integers", "`let x: float = 1/3`") &
  silentLine("backwards_end", "`\"abcd\"[0 ..< ^1]`") &
  silentLine("cast_that_widens", "`cast[int16](-1'i8)`") &
  silentLine("sine", "`sin(2.5)`") &
  silentLine("sink_while_lent", "a value lent and given away in one call")

nbText: &"""
These are the answers of Nim {pin.nim} and of Nimony at its commit of {pin.nimonyDate}, and Nimony changes every day. In the last one we think it is Nim 2 that is wrong; that program has to ask each compiler in its own way
whether a value has one owner, so read it before you believe us. None of the five has been reported. ([A fresh Nimony, and fifty questions for two compilers](../a-fresh-nimony/) has the whole list.)

### What Nimony asks for: raises

Almost any call can fail, because shapes are known only when the program runs: `a + b` raises `ArrayError` when the two do not fit. Nim 2 lets that pass without a word. Nimony wants it said, on
every procedure that can fail and on every one that calls it. It could be tiresome, so there are two ways to say it once. One line marks a whole module:

""" & "```nim\n" & oneModule & "\n```" & """


Or build with `-d:nimarrayStop`: a failure then stops the program with its message, and nothing has to be marked. If you only use Nim 2, you can forget all this
([decision 0019](../../decisions/#0019-a-failure-raises-arrayerror-on-both-compilers-a-switch-makes-it-stop-the-program-instead)).

### A layer that should shrink

Pietro's view is that libraries developed with agents should target both compilers, and have a compatibility layer that points out the differences, so that Nim 2 and
Nimony can converge. How they converge is decided outside the library. What the library can give is the list, with examples that run.

It has already worked once. On 22 December Pietro [announced yammy](https://forum.nim-lang.org/t/14343), a small YAML parser that compiles on both, with
[a page on what was missing in Nimony](https://pietroppeter.github.io/yammy/nimony.html#what-is-missing-in-nimony). Fourteen minutes later Araq, the creator of Nim, replied:

> I gave https://pietroppeter.github.io/yammy/nimony.html#what-is-missing-in-nimony to my agent.

Three days later, Nimony covered four of the six gaps, and yammy's compatibility module had no code left. In its place the thread has a new finding: a crash, in a few lines that anyone can run.

nimarray's layer is larger, and will not shrink to nothing as fast. What could move to Nim, to Nimony or to another project is on a page of its own, [Upstream debt](../../upstream/).
"""

nbText: &"""
## What it cannot do yet

- **Linear algebra**: no `solve`, `inv` or `svd`, only products. Fourier transforms are missing too.
- **Win every race.** Beside NumPy on one thread, on a cloud machine: on ten items {beside(10)}. On a million, {beside(1_000_000)}, and the typical one takes {short(benchmarks.typical(speed, 1_000_000))} times as long.
  The page [Benchmark](../../benchmark/) has every operation, on a Mac too.
- **Threads**: the default backend uses one. Arraymancer's can use more.
- **A GPU**: no backend uses one.
- **A promise not to change**: names and syntax can still move before 1.0.

Today, for real work in Nim, use [Arraymancer](https://github.com/mratsim/Arraymancer). nimarray learned a lot from it.
"""

nbText: """
## Two choices I am not sure about

*Pietro's list and his reasons. What each choice costs comes from its [decision record](../../decisions/).*

The hard part was the indexing, and the choice of a symbol. These two have trade-offs, I am not entirely sure about them, and I would welcome feedback from the community.

### Two lists between the brackets

This was the most difficult one, because there is a tension between following the standard completely and following Nim's conventions. Take a table, and a list for each axis:
"""

nbCode:
  let seats = reshape(arange(12), @[3, 4])
  echo seats
  echo seats.pointsAt(@[0, 2], @[1, 3])     # two items: (0, 1) and (2, 3)
  echo seats.blockAt(@[0, 2], @[1, 3])      # rows 0 and 2, columns 1 and 3

nbText: """
- **The choice**: `seats[@[0, 2], @[1, 3]]` is refused, and the message names the two methods.
- **The other way**: pairs, as in the standard and in NumPy. Or a block, as in Julia, R and MATLAB, which is what I expected.
- **What it costs**: a line copied from NumPy has to be changed, and we leave the standard here. In exchange nobody gets the wrong one in silence. We can always allow the brackets later
  ([decision 0048](../../decisions/#0048-an-array-between-the-brackets-is-a-mask-or-a-list-of-positions)).

### A symbol for the matrix product

- **The choice**: `x ∙ w + b`. `*` multiplies item by item, as in NumPy, and `x.matmul(w)` is the same product in ASCII.
- **The other way**: `@`, as in Python. But Nim reads `x @ w + b` as `x @ (w + b)`. Or `*`, as in Arraymancer, with `*.` for item by item.
- **What it costs**: `∙` is on no keyboard, and it has lookalikes that do not compile. I picked it because it reads well, and with AI the cost of typing a Unicode operator is zero
  ([decision 0029](../../decisions/#0029-the-matrix-product-is-and-are-python-s-and-one-element-is-a-view)).

## What you can do with it

*In Pietro's words.*

It is open source, so do whatever you want with it. I just want to share it. If you would like to help:

- **Tell me what you think of the design**, starting from the two choices above.
- **Use it for some science**, or have your agent use it. Maybe it finds a bug.
- **Then show me.** You can open an [issue](https://github.com/pietroppeter/nimarray/issues), or just point me to an article written with it, with nimib or in any other way. Tell me "look at that", and I can have my agent look at it.
- **Ask for what you would like to see.**

Right now it is evolving a lot, so it is not easy to contribute code.

To start, there is the [user guide](../../guide/), whose examples run in the page, and [Coming from NumPy](../../guide/#coming-from-numpy), on what is spelled differently.

And if you grow a snowflake you like, pass its text on: it grows the same one for everybody. Merry Christmas! ❄
"""

nbText: &"""
## Sources

- Clifford A. Reiter, *A local cellular model for snow crystal growth*, Chaos, Solitons & Fractals 23, 2005: [the preprint](https://webbox.lafayette.edu/~reiterc/mvp/sfn/sfn_pp.pdf) and
  [its pictures](https://webbox.lafayette.edu/~reiterc/mvp/sfn/index.html). Our edge is a hexagon, his is a circle.
- NumPy {pin.numpy}, asked for the same crystals (`numpy_flake.py`).
- The Nim forum, [the thread on yammy](https://forum.nim-lang.org/t/14343), read on 25 December 2026.
- This repository: [the coverage map](../../coverage/), and the posts linked above.
"""

nbAppScript "data/nimarray_0_1/app.nim"

nbSave
