## User guide, docs/guide/index.html: where someone who wants to use narry starts. Kept up
## to date: a pull request that changes the public interface changes this page and the
## examples in `guide/` (AGENTS.md, The user guide). The examples are not run here:
## `nim r tools/guide.nim` runs each on Nim, on JavaScript and on Nimony and compares what it
## prints with `guide/*.txt`, which is the text this page shows; the page also carries them
## compiled for a browser, with a button that runs them where the reader is.
import std/[json, os, strformat, strutils, tables]
import nimib
import blocks
import narry
import narry/draw
import ../tools/guide

let files = guideFiles()
let examples = guideExamples()
var sharedOf: Table[string, string]
for f in files:
  # the first example shown of a file starts with what its examples share: the imports a
  # reader has not seen yet (every program starts with `import narry`; the first says so)
  var lines: seq[string]
  for line in f.imports:
    if line != "import narry" or f.name == "start": lines.add line
  if f.shared.len > 0:
    if lines.len > 0: lines.add ""
    lines.add f.shared
  sharedOf[f.name] = lines.join("\n")
var shown: seq[string]
var opened: seq[string]
var twin = ""   # the same guide in Markdown, for agents: guide/index.md (decision 0031)

template say(text: string) =
  ## Markdown, on the page and in its twin.
  let said = text
  nbText said
  twin.add said.strip & "\n\n"

template figure(caption: string, body: untyped) =
  ## A drawing with its code under it; the twin has the code and the caption.
  nbFigure(caption, body)
  twin.add "```nim\nimport narry/draw\n" & getCode(body).strip & "\n```\n\nThe call above returns SVG text. " & caption & "\n\n"

template example(id: string) =
  ## An example of `guide/`, by its name: its code and what it prints. The first example
  ## shown of a file starts with the lines the file's examples share.
  doAssert id in examples, "the guide has no example " & id
  let e = examples[id]
  var code = e.code
  if e.file notin opened:
    opened.add e.file
    if sharedOf[e.file].len > 0: code = sharedOf[e.file] & "\n\n" & code
  shown.add id
  nbShown(code, e.printed)
  twin.add "```nim\n" & code.strip & "\n```\n\n```text\n" & e.printed.strip(leading = false) & "\n```\n\n"

let words = parseFile(docsDir / "devlog" / "data" / "the_first_arrays" / "words.json")["words"]
let nExamples = examples.len
# the formulas of the collection: those written with narry and those that wait for something
let nFormulas = parseFile(docsDir.parentDir / "formulas" / "formulas.json")["formulas"].len

nbInit
nb.doc.filename = docsDir / "guide" / "index.html"
nb.usePage(section = "User guide", cadence = "kept up to date", title = "User guide · narry", homeHref = "../", markdown = "index.md",
           description = "How to use narry: make an array, read and change it with brackets, compute with operators and functions, and why the syntax is what it is.")

nbTitle "User guide · kept up to date", "From import narry to a formula", &"""
How to make an array, read it, change it and compute with it, in about fifteen minutes.
Every example on this page ({nExamples} of them) is run on Nim 2, on JavaScript and on Nimony
each time the library changes, and what you see under each is what it printed.
"""

nbToc

twin.add &"""# narry: user guide

How to make an array, read it, change it and compute with it. Every example here ({nExamples}
of them) is run on Nim 2, on JavaScript and on Nimony each time the library changes, and the
text under each is what it printed. Part of the site of narry: [llms.txt](../llms.txt),
[the Reference](../api/index.md). `import narry` starts every example, unless it shows its own imports.

narry {narryVersion} is early work: names and syntax can still change before 1.0.

"""

nbNote(&"""
narry {narryVersion} is young: names and syntax can still change before 1.0, and this page changes with
them. What it cannot do yet is listed [near the end](#not-here-yet). The
[Reference](../api/) has every name with a small example; this page is the way in.
""", nkWarning, "Early work")

say """
## Why an array

Nim already has `seq`, and a loop over a `seq` is fast. An array is for four other things.

- **Its shape is always a rectangle.** A `seq` of `seq`s can have rows of different lengths;
  an array of shape 3 by 4 cannot, so a function that takes it need not check.
- **An operation is said once for the whole array.** `prices * bought` multiplies every
  pair, and reads like the formula it comes from.
- **A part is taken without copying it.** A row, a column or every second item is a *view*:
  the same numbers, read another way.
- **It is what other code takes.** One array type means a function written by somebody else
  accepts your numbers as they are.

The post [Why arrays?](../devlog/why-arrays/) builds each of the four from nothing.

## A first program
"""

example "start/hello"

say """
`asarray` makes an array from a list. `*` multiplied item by item, and the whole numbers
became floats on the way, because the other array holds floats. `sum` added everything up:
its answer is an array too, one with no axes, which prints as a single number.

To run it, install the library with nimble, which comes with Nim:

```sh
nimble install narry
nim r hello.nim
```

The first build takes a while, because it compiles narry's loops; the next ones take a second or two. They can also be
[compiled once, as a library](../backends/#the-cpu-backend-as-a-library).

An array knows three things about itself besides its numbers.
"""

example "start/facts"

say """
- Its **shape**: the length of each axis. One axis of length 3 here.
- Its **dtype**: what every item is. `dtFloat64` is Nim's `float`.
  [More below](#what-an-array-holds-dtypes).
- Its **backend**: where the numbers live and who computes. There is one for real work so
  far, `bkCpu`: plain memory, plain loops. A program can bring its own when it is built: the
  page [Backends](../backends/) says how. A backend may have fewer dtypes, as a GPU does. There, what you make without
  naming a dtype is `float32` or `int32` in place of `float64` or `int64`, so the same program can print other last digits.

`ndim` is how many axes there are, `size` how many items.

## Making an array

From numbers you already have: a list for one axis, a list of rows for two, and so on. A list
is what Nim writes in brackets, or a `seq` from another part of your program. After it you can
ask for a dtype.
"""

example "making/from-seq"

say """
Filled with one value. A shape is a list of lengths, `[2, 3]`; for one axis a plain number
will do. `zeros` and `ones` make floats unless told otherwise.
"""

example "making/filled"

say """
Counting. `arange` leaves its end out, as in Python (it is a function of the standard, and
keeps the standard's meaning); `linspace` includes both ends and takes how many points.
"""

example "making/ranges"

say """
Tables with a pattern. `eye` has ones on its diagonal, `tril` keeps what is on the diagonal and
below it, `triu` what is above. `meshgrid` takes the marks of two axes and gives two tables: at
each point of the grid, the first says the column's mark and the second the row's.
"""

example "making/tables"

say """
To put beside another array. A procedure of yours is given an `x`, and needs a new array to
compute with it. `like = x` makes it with the dtype of `x`, on the backend of `x`: without it, `zeros` is
`float64`, and turns a `float32` program into a `float64` one. When only the place matters, as for
positions, which are whole numbers whatever `x` holds, give the backend: `arange(n, backend(x))`.
"""

example "making/like"

say """
And `reshape` reads the same numbers in another shape. Most examples below start from this
table of three rows and four columns.
"""

example "making/reshape"

figure "The table as its shape says: axis 0 runs down the rows, axis 1 along the columns. The line above the tiles is what `shape`, `dtype` and `backend` answer.":
  let table = reshape(arange(12), [3, 4])
  draw(table)

say """
To get Nim's own values back: `toInts`, `toFloats` and `toBools` give a flat `seq`, `toRows`
a `seq` of rows, and `toInt`, `toFloat`, `toBool` one number from an array that holds one.
"""

example "making/back"

say """
## Reading with brackets

The brackets are Nim's: they mean on an array what they mean on a `seq`.

A whole number takes one item along an axis, and that axis goes. `^1` is the last, `^2` the
one before.
"""

example "brackets/one"

say """
A range takes a part. **`..` includes its end**, as everywhere in Nim: `0 .. 1` is two rows.
`..<` leaves the end out.
"""

example "brackets/ranges"

figure "What `table[1 .. ^1, 1 .. 2]` reads, marked on the table: rows 1 to the last, columns 1 and 2, both ends included.":
  let table = reshape(arange(12), [3, 4])
  draw(table, mark = itemsReadBy(table, table[1 .. ^1, 1 .. 2]))

say """
An end left open is an `_`: from here to the last, or from the first up to there. It is
Python's `a[1:]` and `a[:2]`.
"""

example "brackets/open"

say """
Alone, `_` is a whole axis, so `table[_, 0]` is the first column. A step goes after a bar, and a
range can run backwards.
"""

example "brackets/whole"

say """
`newaxis` adds an axis of length 1: it turns a list of three items into a column of three
rows, which is what [broadcasting](#shapes-that-differ-broadcasting) often needs.
"""

example "brackets/newaxis"

say """
A column beside a list gives a table of every pair: each item of one with each item of the
other. Any function of two arrays fills it.
"""

example "brackets/pairs"

say """
An index outside the axis fails, as on a `seq`, and so does a negative one. `fails` answers
whether an expression would fail, without stopping the program.
"""

example "brackets/outside"

say """
The ellipsis, `…`, stands for every axis that is not named, however many there are. It is one
character, not three dots. `ellipsis` is the same in letters.
"""

example "brackets/ellipsis"

say """
### A mask, or a list of positions

An array can stand between the brackets too, and its dtype says what it means. An array of
bools is a **mask**: it keeps the items where it is true.
"""

example "brackets/mask"

say """
An array of integers is a list of **positions**, in any order and as often as you like. A plain
`[2, 0]` works as well.
"""

example "brackets/positions"

say """
**Two lists** of positions could mean two things, so each has a name. `pointsAt` takes them in pairs:
the first line below reads the items at (0, 3), (1, 0) and (2, 1). `blockAt` takes every row with
every column: the rows 2 and 0 of the columns 3 and 0. Two lists between plain brackets fail, and
the message names both.
"""

example "brackets/two-lists"

say """
## Writing through brackets

An assignment writes where the brackets read: an array of a shape that fits, or one number
that fills the part. `+=` and its siblings work on a part too.
"""

example "brackets/write"

say """
Through a mask you write one value for every true, or as many values as there are trues.
`where` is the same choice without a write: it makes a new array, and leaves the old one as it is.
"""

example "brackets/write-mask"

say """
Two lists are written with `setPointsAt` and `setBlockAt`: the lists, then the value. `+=` works on
what `pointsAt` and `blockAt` read.
"""

example "brackets/write-two-lists"

say """
Which one? The mask reads well when an array is yours to change. `where` never has to count the
trues, so it is the one for a backend that records (`bkTape`), where reading `a[mask]` runs what was
recorded so far. But `where` computes both of its sides for every item: `where(x > 0, log(x), 0)`
takes the logarithm of the negative numbers too, and `x[x > 0]` does not.

`+=` through a mask or positions changes the array. A position named twice is changed once.
"""

example "brackets/update-mask"

say """
## Views: who shares the numbers

What the brackets give, with numbers and ranges between them, is a **view**: not new numbers, the same ones read another way. Writing
into a view writes into the array it came from.
"""

example "views/row"

figure "A view is a way to read the same memory. The row on top is the memory of `table`, twelve items; the view reads the six that are marked, jumping as the strides say.":
  let table = reshape(arange(12), [3, 4])
  draw(table[_, 1 .. 2], memory = true)

say """
`let same = table` shares too: an array is a reference, as in Python.
"""

example "views/assign"

say """
`copy` gives numbers of your own.
"""

example "views/copy"

say """
Reshaping and transposing are views, so they cost nothing however large the array. Arithmetic
makes new numbers. `sharesMemory` tells.
"""

example "views/cheap"

say """
An array can be locked: after `writeable = false`, nothing writes into its numbers, through
this array or through any view of it, for good. Reading and computing go on as before.
"""

example "views/locked"

say """
One element is a view as well. Here narry differs from NumPy on purpose: `first` below
follows the table. `toInt`, `toFloat` and `toBool` take the number out.
"""

example "views/element"

say """
The post [The reference CPU backend](../devlog/the-reference-cpu-backend/) shows how a view
is made of a shape, strides and a start.

## Computing with operators

An operator works item by item. A number on either side goes with every item. Under each operator
there is a function of the standard, which takes the same things: `a % 360` is `remainder(a, 360)`.
"""

example "computing/arithmetic"

say """
A power is `^`, Nim's operator, where Python writes `**`. It goes before the operators
between two values, as in Python, but after a minus in front, which is not as in Python:
`-a ^ 2` is `(-a) ^ 2`. Where the minus is for the answer, write `-(a ^ 2)`.
"""

example "computing/power"

say """
### Shapes that differ: broadcasting

Two arrays need not have the same shape. Their shapes are lined up at the last axis, and an
axis of length 1, or a missing one, is repeated to match the other.
"""

example "computing/broadcast"

figure "A column of three and a row of three make a table of three by three. The pale tiles are the repeats: no memory is spent on them.":
  let column = reshape(asarray([0, 10, 20]), [3, 1])
  let line = asarray([1, 2, 3])
  let both = @[3, 3]
  drawBeside(@[strided(broadcastTo(column, both)),
               strided(broadcastTo(line, both)),
               strided(column + line)], @["+", "="], drawOptions())

say """
### Comparisons

A comparison answers with an array of bools, which `and`, `or`, `not` combine and `where`
uses to choose between two arrays, item by item.
"""

example "computing/compare"

say """
So `a == c` is an array, not a `bool`, and `if a == c:` does not compile. Ask what you mean:
`all` or `any`, then `toBool`.
"""

example "computing/equal"

say """
### In place

`+=`, `-=`, `*=`, `/=` write the answer over the array on their left, and every array that
shares its numbers sees it. Nothing else in the library changes what it is given. They are also the
cheapest way to add: when the two arrays have one dtype, no new array is made. A formula takes care of itself:
in `a + b * c`, the sum is written over the product, which nobody can see.
"""

example "computing/in-place"

say """
### Division that rounds

`//` divides and rounds down, `%` is what is left: Python's meaning, also for negative
numbers. Nim's own `div` and `mod` round towards zero, and are not defined on arrays.
"""

example "computing/floor"

say """
### Bits

On whole numbers `and`, `or`, `xor` and `not` work bit by bit, and `shl` and `shr` move the
bits left and right: they are Nim's own words. A comparison goes before `and`, so the test of
a flag needs its parentheses. Without them a bool would meet a whole number, and that fails.
"""

example "computing/bits"

say """
## Functions

The functions are those of the [Array API standard](https://data-apis.org/array-api/latest/),
which NumPy and its relatives share, with their names in camelCase: `unique_values` is
`uniqueValues`.

A function such as `sum` takes the whole array, or works along an axis, which then goes.
`axis = 0` adds down the rows and leaves one number for each column.
"""

example "functions/reduce"

say """
`keepdims = true` keeps the axis with length 1, so the answer broadcasts against the array it
came from. Here each row has its smallest item taken away.
"""

example "functions/keepdims"

say """
`variance` is the mean of the squared distances from the mean, and `std` its square root, in
the units of the data. For the estimate from a sample, `correction = 1` divides by one less.
"""

example "functions/spread"

say """
`argmax` and `argmin` say where the largest and the smallest item are, not what they are: the
index along an axis, or the place in the whole array read as one row. With a row of
probabilities per point, `argmax(p, axis = 1)` is the class each point is given. Among equals
it is the first.
"""

example "functions/where-is"

say """
Any function can be written after its first argument, with a dot. This is Nim, not something
the library adds: `table.sum(axis = 0)` is `sum(table, axis = 0)`, and `table.shape` is
`shape(table)`.
"""

example "functions/methods"

say """
Item by item:
"""

example "functions/elementwise"

say """
Joining: `concat` along an axis there is, `stack` along a new one.
"""

example "functions/join"

say """
Arranging and choosing:
"""

example "functions/arrange"

say """
`where` chooses item by item between two arrays, or between an array and a number. `argmax`
with `keepdims` gives one place for each row, and `takeAlongAxis` reads each row at its own
place (`take` reads the same places in every row).
"""

example "functions/choose"

say """
Which values there are, and how often: `uniqueCounts` gives both, sorted by value. The answer
is a tuple whose parts have names, so it can be taken apart as here or read as
`uniqueCounts(votes).counts`. `isin` asks of each item whether it is in a second array.
"""

example "functions/sets"

say """
`roll` moves the items round, to the right when the number is positive (Fortran's `CSHIFT` goes to
the left), and those that fall off one end come back at the other. `tile`
repeats the whole array. `diff` takes the steps between neighbours, and with a number put in
front there are as many steps as items.
"""

example "functions/move"

say """
The [Reference](../api/) lists every function with an example, and the
[Coverage map](../coverage/) says which functions of the standard are there.

## The matrix product

`*` multiplies item by item. The matrix product is `∙`: rows times columns, summed. It is
as strong as `*`, so it goes before `+`, and the transpose is `.T`.
"""

example "matrix/product"

say """
`∙` is the character U+2219, the bullet operator. If you cannot type it, `matmul` is the
same thing in ASCII, as a function or after a dot.
"""

example "matrix/ascii"

say """
`*` on the same two arrays broadcasts and multiplies item by item: another answer, of
another shape.
"""

example "matrix/star"

say """
The diagonal of a table is `diagonal`, and its sum is `trace`. The diagonal is a view: writing
into it changes the table. NumPy's is read-only, so a program that comes from there may be
surprised. Adding a little to a diagonal is how a ridge regression starts:
"""

example "matrix/diagonal"

say """
How long a vector is, is `vectorNorm`: the square root of the sum of the squares, unless `ord`
says otherwise (1 adds the absolute values, `inf` takes the largest). Along an axis it gives one
length for each row. `matrixNorm` measures a table: all its squares by default, or with
`ord = 1` its largest column, with `ord = 2` its largest singular value.
"""

example "matrix/norms"

say """
`outer` multiplies every item of one row with every item of another, `cross` is the cross
product of vectors of three numbers, and `matrixPower` multiplies a square table with itself:
"""

example "matrix/products"

say """
## Decompositions

A decomposition writes a table as a product of simpler ones. The singular value decomposition, `svd`, writes any table as a
turn, a stretch along the axes and another turn; the stretches, `S`, are its singular values, the largest first. The names of the
parts are the standard's, capitals included.
"""

example "decompositions/svd"

say """
`eigh` is for a symmetric table: its eigenvalues, the smallest first, and its eigenvectors, one in each column. The table
times a column is that column times its value, so the second line is all zeros.
"""

example "decompositions/eigh"

say """
**A vector may point either way.** A column of `eigenvectors` times -1 is as right as the column, and NumPy, another
processor or the next version of narry may give the other one. What does not change is what the decomposition says: the
parts give the table back. So a program compares that, or the vectors without their signs:
"""

example "decompositions/signs"

say """
A symmetric table whose eigenvalues are all above zero, such as a table of covariances, has a square root of a kind: `cholesky` gives the
triangle that times itself on its side is the table. It fails for any other table, and is the quickest way to ask.
"""

example "decompositions/cholesky"

say """
`qr` writes a table as `Q`, whose columns have length one and stand at right angles, times `R`, a triangle. Here too a column
of `Q` and its row of `R` may change sign together.
"""

example "decompositions/qr"

say """
Two functions stand on the singular values: `matrixRank`, how many of them are not nothing, and `pinv`, the nearest thing
to an inverse that a table of any shape has. `eigvalsh` and `svdvals` give the values alone, which is faster.
"""

example "decompositions/rank"

say """
A table that is not symmetric can turn as well as stretch, and a turn has no direction that it only stretches, unless numbers may be complex. So
`eig`, for any square table, always answers in complex numbers, in no order. A quarter turn has the eigenvalues `i` and `-i`:
"""

example "decompositions/eig"

say """
## Systems of equations

Two coffees and a cake cost 7, a coffee and three cakes cost 11: how much is each? `solve(A, b)` gives the `x` for which `A ∙ x` is `b`, one
equation in each row:
"""

example "systems/solve"

say """
With a table on the right, each column is a question of its own:
"""

example "systems/many"

say """
The line that passes nearest to some points is a system too, which textbooks call the normal equations: where it starts and how steep it is.
"""

example "systems/fit"

say """
`inv` is the inverse, and `det` the determinant. To solve a system, `solve` is faster than `inv(A) ∙ b`, and loses fewer digits. The determinant of a large
table is soon too small or too large for a float, and `slogdet` gives its sign and its logarithm:
"""

example "systems/det"

say """
When one table meets many right sides, one after the other, most of the work of `solve` can be done once. For a symmetric positive table, keep its `cholesky` and
hand it to `choSolve`. Here the first two bills could not wait for the third:
"""

example "systems/factor"

say """
`choSolve` solves two triangles, and `solveTriangular(L, b)` solves one. Both read the lower half of the table, as `cholesky` gives it, or the upper one with
`upper = true`. The Array API standard has neither: the names are SciPy's, whose `solve_triangular` reads the *upper* half when nothing is said.
"""

say """
**A table without an inverse** makes `solve` and `inv` fail. But a rounding on the way can leave a very small number where a zero should be, and then
they answer, with numbers that mean nothing. NumPy does the same. When a table may be of that kind, ask first: `matrixRank(A)` is smaller than its side, or
`matrixNorm(A, ord = 2) / matrixNorm(A, ord = -2)`, how many times larger an error may become, is near 1e16.

These are plain Nim, the same on every backend and in a browser. The [Benchmark](../benchmark/#decompositions) has how long they take beside NumPy.

## Fourier transforms

A signal is a sum of waves, and `rfft` says how much of each. Here is a second of sound, two hundred numbers long: a wave that goes around 5 times, and one a third as strong
that goes around 12 times. The size of an answer says how strong its wave is, and `rfftfreq` gives the pitch of each, in turns per second:
"""

example "fourier/two waves"

say """
`irfft` is the way back, and it needs the length of the signal when that is odd. Between the two, a program can change the waves: this takes away
the fast one.
"""

example "fourier/back"

say """
The names are the standard's: `rfft` and `irfft` are for real signals, `fft` and `ifft` for complex ones (`fft` also takes a real one, and gives
the mirrored half too). The signals are along the last axis, or `axis`; every other axis is many signals, transformed in one call:
"""

example "fourier/many"

say """
`fftn` and its siblings transform along several axes, such as the two of a picture, and `fftshift` puts pitch zero in the middle, the way such pictures are drawn. Any length is fast, a
prime one too, though a product of 2, 3 and 5 is fastest: `n` fills a signal with zeros up to one. The last digits are not NumPy's; the distance is a few roundings of the largest number.

## What an array holds: dtypes

Every item of an array has the same type, its dtype, and arithmetic happens in that type. A
pixel is three bytes: red, green, blue. Add them to get its brightness:
"""

example "dtypes/pixel"

say """
The first line is not 290. A byte holds 0 to 255, so the addition wrapped around: 290 - 256
is 34. NumPy answers the same, and so does C. `sum` answered 290 because it adds into a wider
type, and `mean` computes in floats. When the numbers may outgrow their type, widen them
first with `astype`:
"""

example "dtypes/wider"

say """
When two dtypes meet, the answer has the smallest one that holds both. A plain number beside
an array takes the array's dtype when it can: `small + 1` stays `int8`.
"""

example "dtypes/meet"

say """
What cannot be held fails and does not wrap silently: 300 is not an `int8`. And `uint64` with
a signed integer fails, because no integer type holds both (NumPy answers with a float
there). `promote` asks the same question without failing.
"""

example "dtypes/refuse"

say """
Whole numbers divided by whole numbers with `/` give floats, `float64` whatever their size, as
in NumPy. `//` stays in whole numbers. The functions that need a float, such as `sqrt` and
`exp`, refuse whole numbers: convert them first with `astype`.
narry's `sqrt` and `exp` take arrays. For a plain number, `sqrt(2.0)`, write
`import std/math` beside `import narry`: the two live together.
"""

example "dtypes/division"

say """
`astype` converts anyway, also when something is lost. A float loses its fraction, so `round`
it first for the nearest whole number. An integer too large for a smaller one wraps around, as
above. A float that the integer cannot hold becomes the nearest one it can, and a NaN becomes
0: in a byte, 300.0 is 255 and -1.9 is 0. **Coming from Python**: there NumPy warns, and what it
answers depends on the machine.
"""

example "dtypes/cast"

say """
`iinfo` and `finfo` give the limits of a dtype, `canCast` says whether a conversion is safe, and
`resultType` which dtype holds several, or an array and a plain number:
"""

example "dtypes/limits"

say """
`sum` and `prod` take the dtype to add in. The numbers are cast to it first:
"""

example "dtypes/into"

say """
The dtypes are the standard's: `bool`, signed and unsigned integers of 8, 16, 32 and 64 bits,
floats of 32 and 64, and complex numbers made of two of either float. In Nim each is a value named `dt` and its name.
"""

example "dtypes/names"

say """
Every backend of the library has all of them. For one that does not, `arrayNamespaceInfo()` says which it has, and which it uses when you name none:
"""

example "dtypes/backend"

say """
## Complex numbers

A complex number is a pair of floats, and signals, waves and circles are written with it. The
imaginary unit is `1'j`, where Python has `1j`:
"""

example "complex/make"

say """
`abs` is the distance from zero, a real number. The dtype is `complex128`, two `float64`; with
`dtComplex64` an array keeps two `float32`. `exp` of an imaginary number turns round a circle.
Here are the four points a quarter of a turn apart:
"""

example "complex/wave"

say """
`real(z)` and `imag(z)`, or `z.real` and `z.imag`, are views: a write goes into `z`. `conj` changes
the sign of the imaginary part, and `complex` makes an array from its two parts:
"""

example "complex/parts"

say """
A number read out of the array is a `Complex[float]`, the type of Nim's `std/complex`, with the
fields `re` and `im`:
"""

example "complex/number"

say """
Complex numbers have no order, so what needs one fails, and so does a cast to a real dtype, which
would drop half of every number. Say which real number is meant, `real(z)` or `abs(z)`:
"""

example "complex/refuse"

say """
## When something fails

Two shapes that do not fit, a dtype a function is not defined for, an index outside an axis:
each raises `ArrayError`, with a message that says what did not fit.
"""

example "failing/catch"

say """
`fails(expression)` answers instead of raising, for a test or a check.
"""

example "failing/ask"

say """
## Random numbers

A program that learns from data shuffles it, splits it, starts from random weights. narry
draws its random numbers the way NumPy's `np.random.RandomState` does: the same seed gives
the same numbers as in Python, so a result can be compared with scikit-learn's, number by
number. A generator is made with a seed, and every draw is a call on it. Each call moves it
on; a new generator with the same seed starts over.
"""

example "random/seed"

say """
`rand` and `randn` take the lengths one after the other: floats spread evenly from 0 up to
1, and numbers from the bell curve. `normal` has a mean and a deviation, `uniform` two ends.
A draw without a size is one number, a float or an int.
"""

example "random/floats"

say """
`permutation` gives the numbers from 0 up to `n` in a random order, or a copy of an array
with its rows in one; `shuffle` does it to an array in place; `choice` draws some, with or
without drawing one twice (`replace = false`), and with `p` when some are more likely.
"""

example "random/order"

say """
A split of six points into four to learn from and two to test on, the way scikit-learn's
`train_test_split` starts: one permutation, read in two parts.
"""

example "random/split"

say """
There is no generator hidden in the library: the one a program draws from is the one it
made. The whole numbers, the permutations, the choices and the floats of `rand` and
`uniform` are NumPy's to the last bit, everywhere. `randn`, `normal` and `exponential` go
through a logarithm: they are NumPy's bits in a program compiled to C on Linux, and within a
few units in the last place in a browser and on Nimony, where the logarithm is another one
([The same random numbers](../devlog/the-same-random-numbers/) has the measurement).
"""

say """
## A formula, end to end

A logistic regression learns to tell two groups of points apart. Six points with two
numbers each, and for each point the group it belongs to:
"""

example "formula/data"

say """
Training repeats three lines. `p` is the model's guess for each point, a number between 0
and 1; the next two lines move the weights `w` and the offset `b` against the error. Each
line is its formula from a textbook, typed almost as it is printed there.
"""

example "formula/train"

say """
The number after each step is the loss, how wrong the guesses are: it falls. After 200 steps
the guesses are on the right side for every point.
"""

example "formula/predict"

say &"""
The repository keeps [{nFormulas} real formulas](https://github.com/pietroppeter/narry/blob/main/formulas/formulas.nim)
from scikit-learn, SciPy and textbooks, each checked against NumPy's value; the post
[How array formulas are written](../devlog/how-array-formulas-are-written/) shows them
beside NumPy's.

## Looking at an array

`echo` prints the numbers. The module `narry/draw`, imported apart, shows more: `drawText`
writes an array with its shape, dtype and backend, for a terminal.
"""

example "drawing/text"

say """
With `memory = true` it also shows which items of the memory a view reads.
"""

example "drawing/memory"

say """
`draw` makes the same as a picture: it returns SVG text, to put in a web page or save in a
file. The figures of this page are made with it, and the code under each is all it takes.
The post [A standard way to draw an array](../devlog/a-standard-way-to-draw-an-array/) has
the options.

## The syntax, and why

narry follows two rules. Do what a Python user knows, because the formulas, the books and
the answers online are written for NumPy. But where Nim already has a way to write something
and a meaning for it, use Nim's, because an array should behave like the rest of the
language it lives in. Each choice below is one of the two, with its reason.

### Brackets are Nim's

`a[0 .. 1]` includes the 1, the last item is `a[^1]`, and a negative index fails.

Python's `a[0:2]` cannot be written in Nim: a colon between brackets is not an expression. So
the brackets needed a spelling, and Nim has one, used on every `seq` and string. Giving `..`
Python's meaning on arrays alone would make one line of a program mean two things. The
decision, in Pietro's words: "Brackets should be done as in nim both syntax and semantics
1 .. 2 preferred over 1 ..< 3 (same meaning) but both supported. ^1 instead of -1"
([decision 0026](../decisions/#0026-indexing-with-brackets-is-nim-s-in-syntax-and-in-meaning)).

This is the one place where a habit from Python gives a wrong answer without an error:
`a[0 .. 2]` is three items, not two.

### A whole axis is an underscore

Python writes a lone `:`. Plain Nim can say it, `a[0 .. ^1, 0]`, which always works and is
long for the slice people write most. `_` is what
[Arraymancer](https://github.com/mratsim/Arraymancer), the array library Nim users know,
already writes, so `a[_, 0]` is a column
([decision 0027](../decisions/#0027-a-whole-axis-is-written-with-an-underscore)).

`_` is also the end of a range that Python leaves out: `a[1 .. _]` is `a[1:]`, again as
Arraymancer writes it. `a[1 .. ^1]` says the same and stays. After `..<` an `_` does not
compile: there is no item to leave out.

### The matrix product is a dot

Python writes `x @ w`. In Nim `@` already means something, it makes a `seq` (`@[1, 2, 3]`),
and Nim gives an operator its strength by its first character: `@` is the weakest there is,
so `x @ w + b` would be read as `x @ (w + b)` and compute something else without a word.

`*` could have been the matrix product, as in MATLAB, Julia and Arraymancer. But then a line
copied from NumPy would change its meaning silently, and the standard says `*` is item by
item.

Nim has operators outside ASCII, and `∙` is one of those as strong as `*`: `x ∙ w + b` is
read as the formula is. It is the dot of the mathematics, on no keyboard. The reason it was
chosen all the same, in Pietro's words: "picked dot symbol since now with AI the cost of
Unicode operator is zero and it helps readability". An assistant writes it, an editor
completes it, or you paste it; and `matmul(x, w)` or `x.matmul(w)` is always there in ASCII
([decision 0029](../decisions/#0029-the-matrix-product-is-and-are-python-s-and-one-element-is-a-view)).

Three characters look like it and are not operators: `·`, `⋅` and `•` do not compile. That
is the safe way to be wrong: an error, not another answer.

### Whole division is Python's

Nim's words for whole division are `div` and `mod`, and they round towards zero: `-7 div 2`
is -3. NumPy's `//` rounds down: -4. Nim lets a library define `//` and `%`, both as strong
as `*`, so arrays have Python's spelling with Python's meaning, and `div` and `mod` keep
Nim's meaning for Nim's numbers and are not defined on arrays. Each spelling means one thing.

### A power is Nim's `^`

Python's `**` could be defined, but Nim gives an operator its strength by how it is spelled,
and `**` would be only as strong as `*`: `2 * x ** 2` would square the 2 as well. `^` is what
Nim uses for its own numbers, it is stronger than `*`, and a chain is read from the right, as
it should be. (In Python `^` is the exclusive or, which here is `xor`.)

It has one trap. Nim gives the minus to the number next to it, before any operator between
two values, so `-x ^ 2` is `(-x) ^ 2`, on arrays and on Nim's own numbers alike. A bell curve
copied from Python, `exp(-x ** 2)`, becomes `exp(-(x ^ 2))`
([decision 0046](../decisions/#0046-a-power-is-and-bits-are-nim-s-words); Pietro
finds that reading, and the parentheses, normal).

### Bits are Nim's words

Nim writes the logic of bools and the bits of integers with the same words, `not`, `and`, `or`
and `xor`, and shifts with `shl` and `shr`. Arrays do the same. Python's `~`, `&`, `|`, `<<` and
`>>` are not defined. Their order is Nim's too: `and` comes after a comparison, so
`a > 1 and a < 4` needs no parentheses and `(flags and 4) == 4` does.

NumPy lets a bool meet an integer there, counting true as 1. The operators refuse it, because
it is almost always that pair of parentheses forgotten; `bitwiseAnd` allows it, as NumPy does.

### An imaginary number is `2'j`

Python's `2j` is not a number in Nim. Nim lets a library add an ending to a number after a quote,
as in `2'u8`, so `1 + 2'j` is the nearest there is to Python's `1 + 2j`. The letter is Python's `j`
and not `i`, which is what a loop counts with. `complex(re, im)` makes one from two floats, and an
array from two arrays.

NumPy sorts complex numbers by their real parts, then by their imaginary ones. The standard leaves
the order undefined, and a comparison that looks sensible and is not is hard to find, so `z < w`,
`max(z)` and `sort(z)` fail. The unique values of a complex array fail too, for they are found by sorting
([decision 0052](../decisions/#0052-a-complex-array-is-pairs-of-floats-and-its-parts-are-views)).

### One element is a view

`a[1, 2]` gives an array with no axes that shares the numbers, where NumPy hands back a
number of its own. It is what the standard asks for, and it keeps one rule for every number and
range between the brackets: what they give can be written to.

### A diagonal is written through

`diagonal(A)` is a view, like a row or a transpose: in memory a diagonal is already there, one
step down and one to the right each time. So `diagonal(A) += 0.1` changes `A`, and
`diagonal(A)[_] = 0` empties its diagonal. NumPy's `diagonal` is read-only, for the sake of programs written
when it was a copy, and its own documentation says that a future release will let it be written. narry has no such programs,
and a view that refuses to be written would be the only one
([decision 0095](../decisions/#0095-a-diagonal-is-a-view-and-is-written-through)).

### An array between the brackets

What a mask or a list of positions picks can lie anywhere in memory, so it cannot be a view: it
is a copy, as in NumPy. Python still makes `a[mask] += 1` change `a`, because the language
turns that line into a read, an addition and a write. Nim does not, so narry's `+=` looks at
its left side when the program is compiled, and writes the part back. What cannot be written
back fails: `a[mask][0] = 1`, which NumPy accepts and forgets, is an error here.

`P[rows, cols]` with two lists means pairs in NumPy and in the Array API standard, and a block in
Julia, R and MATLAB. Pietro expected the block. Whoever is wrong gets other numbers and no error, so
narry gives neither: the two meanings are `P.pointsAt(rows, cols)` and `P.blockAt(rows, cols)`, and
the brackets refuse two lists. In his words: "where there was little clarity we go with more clarity.
We can always allow the bracket notation later." It is a departure from the standard, on purpose.

Nim has no way to write `P.pointsAt(rows, cols) = x`, so the write is a call with the value at the end,
`P.setPointsAt(rows, cols, x)`, as `setItem` is beside `item`
([decision 0076](../decisions/#0076-two-lists-are-written-with-a-call)).

`…` is one character because three dots alone are not an expression in Nim. All of this is
[decision 0048](../decisions/#0048-an-array-between-the-brackets-is-a-mask-or-a-list-of-positions).

### A list is written in plain brackets

`[1.0, 2.0]` is an array of fixed length in Nim, and `@[1.0, 2.0]` a `seq`. Wherever narry takes a
list (numbers, a shape, several axes) it takes both. A list whose rows are of different lengths can only be written with
`@`, and fails when the program runs.

The first number says what a list holds, as everywhere in Nim: `[1.0, 2]` is floats, and `[1, 2.5]` does not compile.

### `like` is the dtype and the backend of another array

NumPy's `like=` picks the library that makes the array, and leaves the dtype alone. Here it is
both, as in `zeros_like`, and as in PyTorch's `x.new_zeros(3)`: whoever makes an array to use with `x` nearly always wants both.

A number is not turned into an array by itself when a procedure of yours wants one. Nim could be told
to do it, but the number would become a `float64` with nobody looking at what stands beside it. Write
`asarray(0.5, like = x)` ([decision 0094](../decisions/#0094-the-first-lines-a-user-types)).

### Names are the standard's, in camelCase, and one is not

`cumulative_sum` is `cumulativeSum`, because Nim writes names so. Arguments keep their names
and their meaning: `axis = -1` is the last axis in a function, as in Python, although a
negative number is not an index between brackets.

The exception is the variance. The standard and NumPy call it `var`, and `var` is a word of
Nim's: `var(x)` does not compile. It is `variance`, as in Nim's own `std/stats` and in
Arraymancer. What it computes is the standard's: the squares are divided by how many items
there are, where Arraymancer divides by one less. Write `correction = 1` for that
([decision 0045](../decisions/#0045-the-standard-s-var-is-called-variance-and-a-range-may-leave-an-end-open)).

## Coming from NumPy

| NumPy | narry |
|---|---|
| `a[0:2]` | `a[0 .. 1]` or `a[0 ..< 2]` |
| `a[-1]` | `a[^1]` |
| `a[:, 0]` | `a[_, 0]` |
| `a[1:]`, `a[:-1]` | `a[1 .. _]`, `a[_ .. ^2]` |
| `a[::2]` | `a[_ \| 2]` |
| `a[::-1]` | `a[_ \| -1]` |
| `a[:, None]` | `a[_, newaxis]` |
| `a[..., 0]` | `a[…, 0]` or `a[ellipsis, 0]` |
| `z[z < 0] = 0`, `a[mask] += 1` | the same |
| `a[[2, 0]]` | the same |
| `P[rows, cols]` | `P.pointsAt(rows, cols)`; `P[rows, cols]` fails |
| `P[rows, cols] = x`, `P[rows, cols] += x` | `P.setPointsAt(rows, cols, x)`, `P.pointsAt(rows, cols) += x` |
| `C[np.ix_(rows, cols)]` | `C.blockAt(rows, cols)` |
| `x[rows, :, cols]` | fails: `x.blockAt(rows, _, cols)` is every row with every column |
| `a[2:99]` stops at the end | fails: write `a[2 .. _]` |
| `x @ w` | `x ∙ w` or `x.matmul(w)` |
| `np.fill_diagonal(A, 0)`, `A.flat[::n + 1] += 0.1` | `diagonal(A)[_] = 0`, `diagonal(A) += 0.1`: the diagonal is written through |
| `np.linalg.norm(v)`, `np.linalg.norm(A, 1)` | `vectorNorm(v)`, `matrixNorm(A, ord = 1)` |
| `np.linalg.matrix_power(A, 3)` | `matrixPower(A, 3)` |
| `np.fft.fft(x)`, `np.fft.rfft(x, n=512)` | `fft(x)`, `rfft(x, n = 512)` |
| `np.fft.fftn(x, s=(8, 8), axes=(0, 1))` | `fftn(x, axes = [0, 1], s = [8, 8])` |
| `np.linalg.solve(A, b)`, `np.linalg.inv(A)` | `solve(A, b)`, `inv(A)` |
| `scipy.linalg.solve_triangular(L, b, lower=True)` | `solveTriangular(L, b)` |
| `scipy.linalg.cho_solve((L, True), b)` | `choSolve(L, b)` |
| `x ** 2` | `x ^ 2` |
| `-x ** 2` is `-(x ** 2)` | `-x ^ 2` is `(-x) ^ 2`: write `-(x ^ 2)` |
| `(a > 1) & (a < 4)` | `a > 1 and a < 4` |
| `~mask` | `not mask` |
| `flags & 4`, `n << 2` | `flags and 4`, `n shl 2` |
| `np.asarray([[1, 2], [3, 4]])` | `asarray([[1, 2], [3, 4]])` |
| `np.zeros((2, 3))` | `zeros([2, 3])` |
| `np.zeros(3, dtype=x.dtype)`, for an array to use with `x` | `zeros(3, like = x)` |
| `a.shape` is `(3, 4)` | `a.shape` is `@[3, 4]` |
| `a.sum(axis=0)` | `a.sum(axis = 0)` or `sum(a, axis = 0)` |
| `np.var(a)`, `np.std(a, ddof=1)` | `variance(a)`, `std(a, correction = 1)` |
| `rng = np.random.RandomState(0)` | `let rng = randomState(0)` |
| `rng.randn(2, 3)`, `rng.randint(0, 10, 5)` | the same |
| `rng.random_sample((2, 3))` | `rng.randomSample([2, 3])` |
| `np.random.rand(3)`, a hidden generator | make one: `randomState(seed).rand(3)` |
| `np.uint8` | `dtUint8` |
| `1 + 2j`, `np.exp(-2j * np.pi * t)` | `1 + 2'j`, `exp(-2'j * pi * t)` |
| `z.real`, `z.imag += 1`, `z.conj()` | the same (`conj(z)` too) |
| `re + 1j * im` | `complex(re, im)`, which keeps infinities and signed zeros |
| `z.astype(float)` warns and drops a part | fails: write `real(z)` |
| `np.sort(z)`, `z.max()`, `z < w` | fail: sort `abs(z)` or `real(z)` |
| `x = a[1, 2]` is a number | a view: `toFloat(a[1, 2])` is the number |
| `if (a == b).all():` | `if toBool(all(a == b)):` |
| `uint64` with `int64` gives a float | fails: convert one of them |

The values are NumPy's: the same call gives the same bits, checked on thousands of cases
([The referee](../devlog/the-referee/)).

### Not here yet
"""

say """
- A median.
- NumPy's new generator (`np.random.default_rng`) and the rarer distributions (binomial,
  Poisson, gamma, a normal of several dimensions): the draws here are the eleven that make
  95 in 100 of scikit-learn's.

The [Coverage map](../coverage/) is the full account, and the [Roadmap](../roadmap/) says
what comes next.
"""

say """
## On Nim 2, on Nimony, in a browser

One source compiles three ways.

**Nim 2.4 or later.** The examples of this page, as they are: `nim r hello.nim`.

**For speed**, build with `-d:release`: without it the library's loops are several times slower. `-d:lto` beside it lets the C
compiler look at the whole program at once, which takes a little off every operation on a small array.

Leave `--infChecks` and `--nanChecks` off, as Nim has them: they stop a program at an infinity or a NaN, and arrays compute with both. And never
add `--passC:-ffast-math`: it tells the C compiler that there are no NaNs, and then `isnan` finds none, with no error
([what changes](../devlog/not-a-number-a-biography/#a-compiler-that-was-told-so)).

**In a browser.** `nim js hello.nim` writes `hello.js` for a web page;
`echo` goes to the browser's console. [The examples of this page run that way](#run-the-examples-here).

**Nimony**, the new implementation of Nim, asks for two more things, and the program below
has both. `echo` lives in `std/syncio`. And a procedure that can fail must say so, up to the
one that catches: code that computes with arrays goes in a procedure marked
`{.raises: ArrayError.}`, called inside a `try`. The same file compiles on Nim 2 and for a
browser as it is.
"""

example "nimony/program"

say """
Nimony does not look where nimble installs, so it needs a copy of the repository
(`git clone https://github.com/pietroppeter/narry`) and its path: `nimony c -r --path:narry/src hello.nim`. A program that would rather stop
at the first failure than mark its procedures is built with `-d:narryStop`. The page
[Nim 2 and Nimony](../two-compilers/) keeps every difference found between the two.

### One loop for a formula, on Nimony

**This is experimental.** `a + b * c` walks through memory twice: all the products, then all the sums. On Nimony a module can ask for one
walk per formula, with one line after its imports. The formulas do not change:
"""

example "oneloop/program"

say """
**The answers are the same, to the last bit.** A formula of twelve operations is about eight times faster on a million numbers and six times on
ten. One of two operations gains little. On Nim 2 and in a browser the line does nothing, so the program stays one source.

A formula joins when it has two operations or more among `+ - * /`, `x ^ 2`, a minus in front and functions such as `exp`, `log`
and `sqrt`, and its arrays hold `float64`, have one shape and lie in one block of memory; single numbers may stand beside them. Every other formula
runs as it is written.

Nimony is young, and two of its faults show in a module that asks. If one stops your program, change that line, or take `oneLoop()` away:

- a procedure whose body turns out empty, with only a `when` that is false, stops the compiler: give the `when` an `else: discard`;
- a template that says `let v = e`, with `e` untyped, is refused: write the type, `let v: int = e`.

How it works is in the post [A plugin that knows arrays](../devlog/a-plugin-that-knows-arrays/).

## The words, and their older names

If you come from Fortran or APL you know these things under other names. Each word
is given with the oldest place where the post [The first arrays](../devlog/the-first-arrays/)
found it with today's meaning.
"""

block:
  # a list and not a table: four columns of sentences do not fit a phone
  var text = ""
  for w in words:
    text.add "- **" & w["word"].getStr & "**: " & w["today"].getStr & "."
    if w["before"].getStr.len > 0: text.add " Before, or elsewhere: " & w["before"].getStr & "."
    text.add " First found in " & $w["year"].getInt & " (" & w["where"].getStr & ").\n"
  say text

say &"""
## Run the examples here

The examples of this page were run when the page was built. The button runs them again, in
your browser: the library and the {nExamples - 1} examples that are not whole programs,
compiled to JavaScript from the same source. It then says, for each, whether it printed here
what the page shows.
"""

nbInteractive("guide", "", "Nothing is sent anywhere: the numbers are computed on this device.")
nbAppScriptJs browserJs()

say """
## Where to go next

- [Reference](../api/): every name, with its signature and a small example.
- [Coverage map](../coverage/): every function of the standard, and where narry stands on it.
- [Devlog](../devlog/): how each piece was built, and why.
- [Decisions](../decisions/): every choice a later session could make another way.
"""

for id in examples.keys:
  doAssert id in shown, "the guide does not show its example " & id

createDir(docsDir / "guide")
writeFile(docsDir / "guide" / "index.md", twin.strip & "\n")

nbSave
