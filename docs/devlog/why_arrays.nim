## devlog: 24 Dec 2026 D side.2 | Why arrays? | What a sequence already does, what it cannot, who explained it best, and an array built from nothing on three days of temperatures.
## kind: side
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import data/why_arrays/[grid, memory, draw]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "why_arrays"
let measured = parseJson(readFile(here / "measured.json"))
let py = measured["python"]
let onC = measured["nim"][0]
let onJs = measured["nim"][1]

proc ms(node: JsonNode; key: string): string = formatFloat(node[key].getFloat, ffDecimal, 1)
proc times(node: JsonNode; slow, fast: string): string =
  ## How many times `slow` takes what `fast` takes, in words a table can hold.
  let r = node[slow].getFloat / node[fast].getFloat
  if r >= 10: $int(round(r)) else: formatFloat(r, ffDecimal, 1)
proc bytesOf(node: JsonNode; key: string): string = insertSep($node[key].getInt, ',')
proc megabytes(node: JsonNode; key: string): string = formatFloat(node[key].getFloat / 1e6, ffDecimal, 1)

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line that is
  ## followed by a line without indentation: the code as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len:
    if lines[j].len == 0 and (j + 1 >= lines.len or not lines[j + 1].startsWith(" ")): break
    inc j
  lines[i ..< j].join("\n")

proc code(file: string, starts: varargs[string]): string =
  ## A Nim fence with those declarations of `file`.
  var parts: seq[string]
  for s in starts: parts.add part(file, s)
  "```nim\n" & parts.join("\n\n") & "\n```\n"

let pyHeap = build(loPyList, 3, 4, readings)
let seqHeap = build(loSeqSeq, 3, 4, readings)
let oneHeap = build(loBlock, 3, 4, readings)

nbNote(&"""
- The reason everybody gives is **speed and memory**, and in Python it is true: a million
  numbers in a list take {megabytes(py, "list_bytes")} MB, in an array {megabytes(py, "numpy_bytes")} MB,
  and multiplying two of them is {times(py, "multiply_list_ms", "multiply_numpy_ms")} times slower in a list.
- **In Nim that reason mostly goes away.** A `seq[float]` already is one block of plain numbers,
  and its loop is compiled. Summing four million numbers row by row takes
  {ms(onC, "nested_rows")} ms in a seq of seqs and {ms(onC, "flat_rows")} ms in one block. Only
  walking by columns shows a difference, {times(onC, "nested_columns", "flat_columns")} times.
- So in Nim an array is for **four other things**: a shape that is always a rectangle, saying
  an operation once for the whole array, taking a part without copying it, and handing the
  numbers to code somebody else wrote. Each is built below from nothing, on three days of
  temperatures, in {readFile(here / "grid.nim").strip.splitLines.len} lines of Nim that run on this page.
- The people who explained it best gave these reasons one each: Jake VanderPlas the memory,
  NumPy's guide the loop, Stéfan van der Walt and colleagues the views, Kenneth Iverson the
  notation, and the NumPy team of 2020 the common currency.
""", nkDone, "What was found")

nbText: """
## A notebook, kept three ways

Someone reads a thermometer four times a day, in the morning, at noon, in the evening and at
night, and writes the degrees in a notebook: a row for each day. After three days there are
twelve numbers. They are the whole example of this post: nothing stands for anything else,
the numbers are the temperatures.

A program has to keep them in memory, and memory is one long line of cells, with no rows in
it. So the program has to choose how to lay the notebook down. Three ways, the same twelve
numbers:

- **Python: a list of lists.** The list holds no numbers. It holds three *pointers*: a
  pointer is the address of something that is elsewhere in memory. Each leads to a day, which
  is a list again, of four pointers. Each of those leads to a reading, which in Python is a
  small object of its own.
- **Nim: a seq of seqs.** The outer seq holds three pointers, one to each day. A day holds
  its four readings themselves, side by side.
- **An array: one block.** The twelve readings side by side, day after day, and in front a
  small note that says *three rows of four*.

The figure draws the three, and answers a question in each: one reading, a day, every
evening, everything. Press a question and follow, in each drawing, what the program has to
read. The twelve temperatures are all different, so a number is easy to find again.
"""

nbInteractive("memories", panels(quItem), """
The same notebook in three layouts of memory. Under each drawing, the walk that answers the
question, step by step, and what it cost: how many pointers were followed, and how many
separate blocks of memory were visited.""")

nbHowMade """
**1. A small model of memory.** `memory.nim` builds the notebook three times, as blocks of cells: a header, a pointer or a number in each. The blocks of the nested layouts are put in a shuffled order, always the same, because a real program does not choose where they go.

**2. Asking is walking.** To answer a question the program really follows the pointers of the model. Every cell read is written down, so the counts under each drawing are counted and not typed:
""" & codeOf("memory.nim", "read", "rowOf", "inRow", "ask") & """

**3. The drawing** shows the cells. Those on the list of the walk are framed, the others fade, and an arc goes from each pointer followed to the block it leads to:
""" & codeOf("draw.nim", "drawHeap") & """

A press of a button asks another question, in the browser, with the same two files.

**References**

- A list and an array side by side: Jake VanderPlas, [Python Data Science Handbook](https://github.com/jakevdp/PythonDataScienceHandbook/blob/master/notebooks/02.01-Understanding-Data-Types.ipynb), and [Why Python is Slow](https://jakevdp.github.io/blog/2014/05/09/why-python-is-slow/).
- What a Python list holds: [How are lists implemented in CPython?](https://github.com/python/cpython/blob/main/Doc/faq/design.rst)
- The sizes of real objects were measured by `python_sizes.py`.
"""

nbText: &"""
Three things to see:

1. Start with **one reading**, day 1 in the evening. Python follows two pointers to find
   one number, Nim one, the array one. Nobody is slow yet.
2. Ask for **everything**. Python follows {pyHeap.ask(quAll).hops} pointers into
   {pyHeap.ask(quAll).blocksVisited} blocks. The array follows one, then reads straight on.
3. Ask for **every evening**, a column. In the two nested layouts a column does not exist:
   it is fetched, one number from each day. In the array it is every fourth cell of the same block.

The Python list needs {pyHeap.cellCount} cells for {pyHeap.numberCount} numbers, the seq of
seqs {seqHeap.cellCount}, the array {oneHeap.cellCount}.
"""

nbFold "What the model leaves out":
  nbText: """
The drawing is a model (`memory.nim`), simple on purpose. A real CPython list keeps its
pointers in a second block, so every question has one more pointer to follow than drawn.
CPython also keeps one shared object for each small whole number, so twelve whole degrees
would not be twelve objects; with tenths of a degree, which are floats, they would. A Nim seq
has a length and a pointer where the drawing has one header and one pointer. And the model
counts pointers and blocks, not time: what a pointer costs depends on whether the block it
leads to is already in the processor's cache.
"""

nbText: """
## Who explained it best

The question is old, and the answers are good. Five of them, each with the reason it gives.

### The loop, written three times

NumPy's own guide opens with it, in [What is NumPy?](https://numpy.org/doc/stable/user/whatisnumpy.html).
Multiply two sequences item by item. In Python it is a loop that is slow. In C it is a loop
that is fast, and that has to be written again, one level deeper, for every dimension. Then:

> NumPy gives us the best of both worlds: element-by-element operations are the "default
> mode" when an ndarray is involved, but the element-by-element operation is speedily
> executed by pre-compiled C code.

```python
c = a * b
```

The reason given: the loop moves from the slow language to the fast one.

### A list is more than a list

Jake VanderPlas, in the [Python Data Science Handbook](https://github.com/jakevdp/PythonDataScienceHandbook/blob/master/notebooks/02.01-Understanding-Data-Types.ipynb)
and in the post [Why Python is Slow](https://jakevdp.github.io/blog/2014/05/09/why-python-is-slow/),
goes under the hood. A Python integer is a C structure with four fields, of which the number
is one. A list of them is this:

> At the implementation level, the array essentially contains a single pointer to one
> contiguous block of data. The Python list, on the other hand, contains a pointer to a block
> of pointers, each of which in turn points to a full Python object.

His drawing of the two is the one the figure above redraws. It is the clearest explanation
that was found, because it shows the cause and not only the timing. The reason given: where
the numbers are.

### A view on memory

Stéfan van der Walt, Chris Colbert and Gaël Varoquaux wrote
[The NumPy array: a structure for efficient numerical computation](https://arxiv.org/abs/1102.1523)
in 2011. Their sentence is the shortest definition there is:

> Underneath the hood, a NumPy array is really just a convenient way of describing one or more
> blocks of computer memory, so that the numbers represented may be easily manipulated.

They name three techniques: "vectorizing calculations, avoiding copying data in memory, and
minimizing operation counts". The second is the new reason: a part of an array, every other
row, a column, is a new description of the same memory. The post
[Pictures of an array](../pictures-of-an-array/) draws how.

### Notation as a tool of thought

Kenneth Iverson made APL, the first language where the array is the thing you talk about. His
Turing lecture of 1979, [Notation as a Tool of Thought](https://www.jsoftware.com/papers/tot.htm),
says nothing about speed. It says that programming languages are "decidedly inferior to
mathematical notation" as tools to think with, and that a good notation has, among other
things, the "ability to subordinate detail". His first example adds the numbers from one
to five to themselves reversed, and gets five sixes: the trick the young Gauss is said to
have used, as one line.

```
      (⍳5)+(⌽⍳5)
6 6 6 6 6
```

The reason given: you say what you mean for the whole array, and the loop, a detail, is gone.
Nicolas Rougier's book [From Python to NumPy](https://www.labri.fr/perso/nrougier/from-python-to-numpy/)
is about the same change, "you'll need to change your way of thinking", and is honest about
its price: taken too far, "this comes at the price of readability".

### The common currency

The [NumPy paper of 2020](https://arxiv.org/abs/2006.10256), by Charles Harris and many
others, adds the last reason. Because every library takes and gives the same array, the array
"is the de facto exchange format for array data in Python", and NumPy "increasingly plays the
role of an interoperability layer". This is the reason the
[Array API standard](../the-array-api-standard/) exists.

### A witness for the other side

Julia compiles its loops, as Nim does. Its
[manual](https://github.com/JuliaLang/julia/blob/master/doc/src/manual/arrays.md) says so:

> Julia does not expect programs to be written in a vectorized style for performance.

And still Julia has arrays of any number of dimensions at its core. So did Fortran, whose
loops were the fastest there were when, in 1991, Fortran 90 added the
[ability to operate on arrays as a whole](https://en.wikipedia.org/wiki/Fortran#Fortran_90).
Languages with fast loops want arrays too. So speed cannot be the whole answer.
"""

nbText: &"""
### The five reasons, and Nim

| who | the reason | in Python | in Nim |
|---|---|---|---|
| VanderPlas | the numbers sit in one block, not in objects of their own | yes: {times(py, "list_bytes", "numpy_bytes")} times the memory | a `seq[float]` already is one block |
| NumPy's guide | the loop runs in a compiled language | yes: {times(py, "multiply_list_ms", "multiply_numpy_ms")} times faster | the loop is compiled already |
| van der Walt and others | a part is a view, not a copy | yes | yes |
| Iverson, Rougier | one line for the whole array | yes | yes |
| Harris and others | every library speaks it | yes | yes |

The first two rows are what a Python programmer hears first. For Nim they are the two that
do not hold. The rest of this post builds the other three, and one more that hides in the
first row: more than one dimension.

## From first principles

### A row of numbers: the seq is enough

One day of readings is a sequence, and in Nim nothing is missing.
"""

nbCode:
  let day = @[4, 9, 7, 2]
  var warmest = day[0]
  for t in day:
    if t > warmest: warmest = t
  echo "warmest: ", warmest, " degrees, found in ", day.len * sizeof(int), " bytes of numbers"

nbText: &"""
The numbers are side by side, eight bytes each, and the loop is machine code. In Python the
same list is a different thing, and this is where NumPy earns its place. Asked on this
machine, with a million numbers:

| a million floats in | bytes | |
|---|---|---|
| a Python list | {bytesOf(py, "list_bytes")} | {py["one_float_bytes"].getInt} bytes for each number's object, and 8 for the pointer to it |
| `array.array('d')`, in Python's standard library | {bytesOf(py, "array_module_bytes")} | one block |
| a NumPy array | {bytesOf(py, "numpy_bytes")} | one block, and {py["numpy_header_bytes"].getInt} bytes of header |

Multiplying two such lists item by item took {ms(py, "multiply_list_ms")} ms, and two NumPy arrays
{ms(py, "multiply_numpy_ms")} ms. Python has had a one-block array of its own for decades,
`array.array`: what NumPy added to it is the operations, and the dimensions.

### A second dimension: where it starts to hurt

Three days are rows. The first idea is a sequence of sequences, and it works, until someone
asks for a column, or writes a reading where there is no room.
"""

nbCode:
  var nested: Nested = @[@[4, 9, 7, 2], @[6, 12, 10, 5], @[3, 8, 11, 1]]
  echo nested.column(2)      # every evening
  nested[1].add 13           # a fifth reading on day 1
  echo nested

nbText: """
Two things went wrong, and neither is about speed.

- **A column is not there.** It is built, by a loop that visits every row:
"""

nbText: code("grid.nim", "proc column*")

nbText: """
- **Nothing says it is a rectangle.** Day 1 now has five readings and the program is
  still happy. Every function that takes such a table has to check all the rows, or trust.

The other idea: keep the twelve numbers in one row, as they were, and remember how to read
them.
"""

nbText: code("grid.nim", "type Grid*", "proc grid*", "proc `[]`*")

nbCode:
  let readings = @[4, 9, 7, 2, 6, 12, 10, 5, 3, 8, 11, 1]
  let t = grid(3, 4, readings)
  echo t
  echo "day 1, evening: ", t[1, 2]
  try:
    discard grid(3, 5, readings)
  except AssertionDefect as e:
    echo "refused: ", e.msg.split("` ")[^1]

nbText: &"""
That is an array: **one block and a shape**. Finding a reading is a multiplication and an
addition, not a pointer to follow, and twelve numbers cannot be read as three rows of five.

What it buys in time, measured on four million numbers ({onC["n"].getInt} rows of {onC["n"].getInt}), in
milliseconds:

| the sum of everything | seq of seqs | one block |
|---|---|---|
| row by row, C | {ms(onC, "nested_rows")} | {ms(onC, "flat_rows")} |
| column by column, C | {ms(onC, "nested_columns")} | {ms(onC, "flat_columns")} |
| row by row, JavaScript | {ms(onJs, "nested_rows")} | {ms(onJs, "flat_rows")} |
| column by column, JavaScript | {ms(onJs, "nested_columns")} | {ms(onJs, "flat_columns")} |

Row by row there is nothing to gain: a row of a seq of seqs is a block too. Column by column
the one block is {times(onC, "nested_columns", "flat_columns")} times faster on C, because
the next number is a fixed jump ahead in the same block and not in another row somewhere
else. On JavaScript the one block is not even faster row by row: Nim's JavaScript backend
keeps a `seq[float]` as an ordinary JavaScript array, not as a typed one. The same list of
lists in Python took {ms(py, "columns_list_ms")} ms by columns, and NumPy {ms(py, "columns_numpy_ms")} ms.
"""

nbFold "How it was measured":
  nbText: &"""
`measure.sh` in the post's folder runs `measure.nim` on C (`-d:release`) and on Node, and
`python_sizes.py` with uv, and writes `measured.json`, which this page reads. Each time is
the fastest of several runs. Machine: {measured["machine"].getStr}. Python {py["python"].getStr},
NumPy {py["numpy"].getStr}. The numbers move from machine to machine: read the ratios. The
page does not time anything when it is built.
"""

nbText: """
### Say it once

A second notebook, kept on the hilltop on the same days: how much warmer is the valley? One
notebook minus the other. With sequences of sequences, the two loops are written out,
here and in every other function, for two dimensions only:
"""

nbText: code("grid.nim", "proc `-`*(a, b: Nested)")

nbText: "With one block there is one loop, and it does not know how many dimensions there are:\n"

nbText: code("grid.nim", "proc `-`*(a, b: Grid)")

nbCode:
  let valley = t
  let hilltop = grid(3, 4, @[1, 5, 4, 0, 2, 8, 6, 1, 0, 4, 7, 0])
  echo valley - hilltop

nbText: """
The loop is written once, inside the library, by someone who can take the time to make it
right. The program says `valley - hilltop`. This is Iverson's reason, and his example runs
here too, with the same loop adding:
"""

nbCode:
  let upTo5 = grid(1, 5, @[1, 2, 3, 4, 5])
  let reversed = grid(1, 5, @[5, 4, 3, 2, 1])
  echo upTo5 + reversed
  echo (upTo5 + reversed).sum div 2, " is 1 + 2 + 3 + 4 + 5"

nbText: """
There is a second gain, which matters later. A program that says `a + b` has not said how to
do it. The library may run it on four cores, on a graphics card, or record it and compile it
with what comes next. A program that wrote the loop has decided all of that already.

### A part, without a copy

The evenings again. In one block, column 2 is the places 2, 6 and 10: start at 2, jump 4,
three times. So a column can be three small numbers that describe it, and no reading moves.
"""

nbText: code("grid.nim", "type Strip*", "proc row*", "proc col*", "proc max*(t: Grid; s: Strip)")

nbCode:
  let evenings = t.col(2)
  echo evenings
  echo "the warmest evening: ", t.max(evenings)
  echo "day 1 is ", t.row(1)

nbText: """
A row and a column are the same kind of thing: a start, a jump and a count. This is the view
of van der Walt and colleagues, and the jump has a name, the stride. With a shape and a
stride for every axis it also gives every other row, a table read backwards, a table turned on
its side. [Pictures of an array](../pictures-of-an-array/) has those to press.

### Somebody else's code

The last reason is the least visible. Fifty years of numerical code, in C and in Fortran,
takes its numbers the same way: the address of the first one, and how many there are. One
block can be handed over as it is. Here the readings are sorted, coldest first, by `qsort`, a function of C's
standard library that knows nothing about Nim:
"""

nbCode:
  proc qsort(base: pointer; count, size: csize_t;
             compare: proc (a, b: pointer): cint {.cdecl.}) {.importc, header: "<stdlib.h>".}
  proc byDegrees(a, b: pointer): cint {.cdecl.} =
    cint(cmp(cast[ptr int](a)[], cast[ptr int](b)[]))

  var sorted = t
  qsort(addr sorted.items[0], csize_t(sorted.items.len), csize_t(sizeof(int)), byDegrees)
  echo sorted

nbText: """
A seq of seqs cannot be handed over: its rows are in three places, and C would have to be
told about each. The same holds for a file on disk, a graphics card, a Python program, or
another Nim library: a block, a shape and the type of the numbers are the three things all
of them agree on. An array library is first of all that agreement.
"""

nbText: &"""
### What was checked

The toy and the memory model have a check of their own (`check.nim`), run on the three
targets by `targets.sh`:

```text
{readFile(here / "targets.txt").strip}
```

The figure is the same `memory.nim` and `draw.nim`, compiled with `nim js` when this page is
built. It was pressed in a headless Chromium at a phone's width, in both modes, and not in
other browsers. The toy holds whole numbers in two dimensions and nothing else: it is here
to be read, and it is not the library.
"""

nbText: """
## When a seq is enough

Often. A list of things that are not numbers, a row of numbers that grows as you read a
file, one dimension and a loop: a `seq` does all of this in Nim, at full speed, and an array
would add nothing. The moment to reach for an array is when one of these appears:

- a second dimension, and questions that go across the rows;
- the same arithmetic on every number, written again and again as a loop;
- parts of the data handed around, and copies that start to cost;
- numbers that must go to, or come from, code that is not yours.

## What this taught nimarray

1. **Speed over a seq is not nimarray's reason to exist, and its pages should not say it is.**
   In Nim, a seq of seqs summed row by row is as fast as one block. What nimarray gives is a
   shape, whole-array operations, views and a common currency. The step `explainer` on the
   [roadmap](../../roadmap/) now says that the explainer leads with these four.
2. **Coming in from a seq has to be one call, and it has to refuse a ragged one.** A Nim
   programmer arrives with a `seq[float]` or a `seq[seq[float]]`. The step `cpu-backend` now
   says: an array is made from either in one call, a row of another length is an error, and
   going back to a seq is one call too.
3. **On JavaScript, where the numbers are kept is still open.** One block in a `seq[float]`
   was not faster there than a seq of seqs, because it is not a typed array. The step
   `cpu-backend` now says to measure a typed array before choosing the buffer for the browser.
4. **Nimony has no `add` of a seq to a seq.** `xs.add ys` with two seqs compiles on Nim 2 and
   is a type mismatch on Nimony at the pin; `xs & ys` works on both. The page
   [Nim 2 and Nimony](../../two-compilers/) has a new row.
5. **A timing belongs in a file.** The page reads `measured.json`, written by a script with
   the machine it ran on, and does not time anything when it is built. The page
   [Side quests](../../side-quests/) says so now.

Two side quests this one proposes, added to the list as planned:

- **What does `a + b * c` cost?** Saying it once has a price: every operation makes a whole
  new array before the next one starts. Measure it against the one loop, and see what
  recording the operations would save.
- **What an array cannot hold**: rows of different lengths, text, a value that is missing.
  How Awkward Array, Arrow and masked arrays answered, and what nimarray says to someone who
  arrives with such data.

The quest [Are smaller strides faster?](../../side-quests/) already on the list now has a
first number to start from: the column walk above.

## Sources

- NumPy, [What is NumPy?](https://numpy.org/doc/stable/user/whatisnumpy.html) and
  [the absolute basics for beginners](https://numpy.org/doc/stable/user/absolute_beginners.html).
- Jake VanderPlas, [Python Data Science Handbook](https://github.com/jakevdp/PythonDataScienceHandbook/blob/master/notebooks/02.01-Understanding-Data-Types.ipynb),
  second edition, the chapter *Understanding Data Types in Python*, and
  [Why Python is Slow: Looking Under the Hood](https://jakevdp.github.io/blog/2014/05/09/why-python-is-slow/)
  (9 May 2014), read as [its notebook](https://github.com/jakevdp/jakevdp.github.io-source/blob/master/content/downloads/notebooks/WhyPythonIsSlow.ipynb).
  The figure of a list and an array is his idea, redrawn here by code.
- Stéfan van der Walt, S. Chris Colbert and Gaël Varoquaux,
  [The NumPy array: a structure for efficient numerical computation](https://arxiv.org/abs/1102.1523)
  (Computing in Science and Engineering, 2011).
- Kenneth E. Iverson, [Notation as a Tool of Thought](https://www.jsoftware.com/papers/tot.htm),
  the Turing Award lecture of 1979 (Communications of the ACM, August 1980). The introduction
  and section 1 were read.
- Nicolas P. Rougier, [From Python to NumPy](https://www.labri.fr/perso/nrougier/from-python-to-numpy/)
  (2017), the introduction, read in [its repository](https://github.com/rougier/from-python-to-numpy/blob/master/02-introduction.rst).
- Charles R. Harris and others, [Array programming with NumPy](https://arxiv.org/abs/2006.10256)
  (Nature, 2020), read as its preprint.
- The Julia manual, [Single- and multi-dimensional Arrays](https://github.com/JuliaLang/julia/blob/master/doc/src/manual/arrays.md).
- Python's documentation: [How are lists implemented in CPython?](https://github.com/python/cpython/blob/main/Doc/faq/design.rst)
  and the module [`array`](https://github.com/python/cpython/blob/main/Doc/library/array.rst).
- Wikipedia, [Fortran](https://en.wikipedia.org/wiki/Fortran#Fortran_90), for what Fortran 90
  added; the standard itself was not read.
- Not read: Jim Hugunin's paper of 1995 on Numeric, the first array for Python.
- The code of this post: [`docs/devlog/data/why_arrays/`](https://github.com/pietroppeter/nimarray/tree/main/docs/devlog/data/why_arrays).
"""

nbAppScript "data/why_arrays/app.nim"

nbSave
