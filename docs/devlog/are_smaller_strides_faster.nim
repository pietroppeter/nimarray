## devlog: 24 Dec 2026 P perf.1 | Are smaller strides faster? | The same array summed by rows and by columns, on C and in a browser, with a count of what the processor fetches: yes once the array is big, no while it is small, and 1024 is much worse than 1000.
## kind: performance
import std/[strutils, strformat, os, json, math]
import nimib
import ../blocks
import data/are_smaller_strides_faster/[cache, picture, chart]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "are_smaller_strides_faster"
let measured = parseJson(readFile(here / "measured.json"))
let misses = parseJson(readFile(here / "misses.json"))
let onC = measured["walks"][0]
let nodeTyped = measured["walks"][1]
let nodeArray = measured["walks"][2]
let browserTyped = measured["walks"][3]
let browserArray = measured["walks"][4]
let libC = measured["library"][0]
let libBrowser = measured["library"][1]
let numpy = measured["library"][2]
doAssert onC["target"].getStr == "C" and browserTyped["target"].getStr == "JavaScript, browser, Float64Array"
doAssert libBrowser["target"].getStr == "JavaScript, browser" and numpy["target"].getStr.startsWith("NumPy")

proc ns(x: float): string =
  ## Nanoseconds for a reader: one decimal under ten, none above.
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc times(slow, fast: float): string =
  ## How many times `slow` is `fast`.
  let r = slow / fast
  if r >= 9.95: $int(round(r)) else: formatFloat(r, ffDecimal, 1)
proc square(target: JsonNode; n: int): JsonNode =
  ## The row of a target's square walks with this side.
  for row in target["square"]:
    if row["n"].getInt == n: return row
  doAssert false, "no side " & $n
proc rowsNs(target: JsonNode; n: int): float = square(target, n)["rows_ns"].getFloat
proc colsNs(target: JsonNode; n: int): float = square(target, n)["columns_ns"].getFloat
proc strideRow(target: JsonNode; experiment: string; stride: int): JsonNode =
  for row in target[experiment]:
    if row["stride"].getInt == stride: return row
  doAssert false, "no stride " & $stride
proc sameCount(target: JsonNode; stride: int): float = strideRow(target, "same_count", stride)["ns"].getFloat
proc sameBlockMs(stride: int): float = strideRow(onC, "same_block", stride)["ms"].getFloat
proc lib(target: JsonNode; n: int; what: string): float = square(target, n)[what].getFloat
proc thousands(n: int): string = insertSep($n, ' ')
proc size(cacheText: JsonNode): string =
  ## "48K in 64 sets of 12" as "48 KB", "2048K in ..." as "2 MB".
  let kb = parseInt(cacheText.getStr.split("K")[0])
  if kb >= 1024 and kb mod 1024 == 0: $(kb div 1024) & " MB" else: $kb & " KB"
proc between(file, first, last: string): string =
  ## The lines of `file` from the one that holds `first` to the one that holds `last`,
  ## without their common indentation.
  var kept: seq[string]
  var on = false
  for line in readFile(here / file).splitLines:
    if first in line: on = true
    if on: kept.add line
    if on and last in line: break
  doAssert kept.len > 1, file & " has no lines from " & first & " to " & last
  kept.join("\n").dedent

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

const
  roundSides = [125, 250, 500, 1000, 2000, 4000]
  twoSides = [128, 256, 512, 1024, 2048, 4096]

nbNote(&"""
- **Yes, once the array is big.** Four thousand rows of four thousand float64, summed by
  columns instead of by rows, take {times(colsNs(onC, 4000), rowsNs(onC, 4000))} times as long on C
  ({ns(colsNs(onC, 4000))} against {ns(rowsNs(onC, 4000))} nanoseconds an item) and
  {times(colsNs(browserTyped, 4000), rowsNs(browserTyped, 4000))} times in a browser.
- **No, while it is small.** Up to 250 by 250 the two walks cost the same: the whole array
  sits in the processor's nearest cache, and no stride is long there.
- **The stride is not the whole story.** By columns, a side of 1024 costs
  {times(colsNs(onC, 1024), colsNs(onC, 1000))} times a side of 1000
  ({ns(colsNs(onC, 1024))} against {ns(colsNs(onC, 1000))} ns an item), with a stride that is
  24 items longer. A cache has shelves, and a stride that is a power of two puts everything
  on the same few.
- **A line is fetched whole.** In a block of 128 MB, reading every eighth item takes
  nearly as long as reading every second one ({ns(sameBlockMs(8))} and {ns(sameBlockMs(2))} ms):
  both fetch every line of memory.
- **nimarray already walks a sum the short way**, as NumPy does: the sum of a transposed
  array costs what the sum of the array costs. **It does not for `+`**: adding two
  transposed arrays takes {times(lib(libC, 4000, "add_transposed"), lib(libC, 4000, "add"))} times
  what adding the two arrays takes, where NumPy takes the same. That is now on the roadmap.
""", nkDone, "What was found")

nbText: """
## The question

The title is Pauli Virtanen's. His chapter
[Advanced NumPy](https://github.com/scipy-lectures/scientific-python-lectures/blob/main/advanced/advanced_numpy/index.md)
builds two arrays with the same twenty thousand zeros in them. In the first the zeros are
neighbours in memory. In the second they are 67 items apart, taken from a block 67 times as
large:

```python
x = np.zeros((20000,))
y = np.zeros((20000*67,))[::67]

x.strides, y.strides    # ((8,), (536,))
```

A **stride** is how far apart in memory two neighbours of the array are: 8 bytes for `x`, one
float64, and 536 bytes for `y`. The chapter times `np.median` on both, then asks "Are smaller
strides faster", draws a line of the processor's cache, and answers in three lines: the
"CPU pulls data from main memory to its cache in blocks"; if the items worked on one after
the other "fit in a single block (small stride)", fewer transfers are needed; so it is
faster.

[Pictures of an array](../pictures-of-an-array/) proposed to measure it, and
[Why arrays?](../why-arrays/) had a first number: four million floats summed by columns took
about three times what they took by rows. This post measures it properly: on C and in a
browser, for many sizes, with a count of what the processor fetches. The walk by rows and
the walk by columns are Virtanen's question in two dimensions. In an array kept row after
row, the next item of a row is 1 item away, and the next item of a column is a whole row
away.

## What the processor reads

Memory is far from the processor: by the usual rule of thumb, a number can take a hundred
times longer to arrive from memory than an addition takes. So the processor keeps a small copy of what it read lately,
close by: a **cache**. And it never fetches one number. It fetches a **line**: 64 bytes,
which is 8 float64 that are neighbours in memory. The seven other numbers come for free.

That is the whole reason a small stride could be faster: if the next item wanted is in a
line already fetched, it is there at once.

To see it, here is a toy. The array has 4 rows of 8 items, kept row after row. A line of
memory holds 4 items, so a row is two lines, and the array is eight lines, named A to H. The
toy's cache has room for only 2 lines: when a third arrives, the one read longest ago leaves.
"""

nbCode:
  # 4 rows of 8 items, 4 items in a line,
  # a cache of 1 shelf that holds 2 lines
  let byRows = drawWalk(wRows, 4, 8,
    lineItems = 4, sets = 1, ways = 2)
  let byColumns = drawWalk(wColumns, 4, 8,
    lineItems = 4, sets = 1, ways = 2)
  echo "by rows:    ", byRows.fetches,
    " fetches for ", byRows.reads, " reads"
  echo "by columns: ", byColumns.fetches,
    " fetches for ", byColumns.reads, " reads"

nbSvg(byRows.svg, &"**By rows.** The number in a tile says when it is read, the small letter which line of memory it is in. A dark tile had to wait for its line. {byRows.fetches} fetches for {byRows.reads} reads: one read in four waits, the three after it find their line there.")

nbSvg(byColumns.svg, &"**By columns.** The same array, the same cache. Going down a column, every item is in another line, and by the time the walk comes back up for the next column, its line has left the cache. {byColumns.fetches} fetches for {byColumns.reads} reads: every read waits.")

nbHowMade """
**1. The walk.** By rows, step 5 reads item 5. By columns it goes down first, and `place` says which item that is.

**2. The cache.** Every item read is asked of the toy cache, which answers whether its line had to be fetched. It starts empty. (`read`, the part with the idea in it, is shown a little further down.)
""" & codeOf("cache.nim", "place", "newCache") & """

**3. The picture.** The number of the step and the answer of the cache are kept for each item. Then each item becomes a tile: the shade is the answer, the number the step, the letter its place divided by the items in a line.
""" & codeOf("picture.nim", "drawWalk") & """

The other pictures of walks on this page are the same call with other numbers.

**References**

- The question, and the cache line: Pauli Virtanen, [Advanced NumPy](https://github.com/scipy-lectures/scientific-python-lectures/blob/main/advanced/advanced_numpy/index.md), section *CPU cache effects*.
- Shelves, and which line leaves: [Cache placement policies](https://en.wikipedia.org/wiki/Cache_placement_policies) and [least recently used](https://en.wikipedia.org/wiki/Cache_replacement_policies).
- The toy's counts are checked against [Valgrind](https://valgrind.org/)'s cachegrind, further down.
"""

nbText: """
Now give the cache room for 4 lines instead of 2, and walk by columns again:
"""

nbCode:
  let roomy = drawWalk(wColumns, 4, 8,
    lineItems = 4, sets = 1, ways = 4)
  echo "by columns, 4 lines: ", roomy.fetches,
    " fetches for ", roomy.reads, " reads"

nbSvg(roomy.svg, &"**By columns, with a cache of 4 lines.** The four lines of a column are still there for the next three columns. {roomy.fetches} fetches, as few as by rows.")

nbText: """
So the toy says two things to expect from a real processor. When the walk by columns touches
more lines than the cache holds, **every read waits**. When the lines it needs stay in the
cache, **the stride does not matter**. The toy's cache is a few dozen lines of Nim
(`cache.nim`). This is the read, the only part with an idea in it:
"""

nbText: code("cache.nim", "proc read*")

nbText: &"""
## Measured: by rows and by columns

The real thing is a square array of float64, in one block, summed by two plain loops. No
library: what is timed is the reading.
"""

nbText: code("walks.nim", "proc byRows", "proc byColumns")

nbSvg(lineChart(@["125", "250", "500", "1000", "2000", "4000"],
  @[Series(name: "by rows: the next item is 1 item away", values: (block:
      var v: seq[float]
      for n in roundSides: v.add rowsNs(onC, n)
      v)),
    Series(name: "by columns: the next item is a whole row away", values: (block:
      var v: seq[float]
      for n in roundSides: v.add colsNs(onC, n)
      v))],
  "nanoseconds for one item", "side of the square array, in items",
  "Time to read one item by rows and by columns, on C, for sides from 125 to 4000"),
  &"**On C.** Lower is faster. By rows an item costs between {ns(rowsNs(onC, 250))} and {ns(rowsNs(onC, 2000))} ns at every size. By columns it costs the same as by rows up to a side of 500, then climbs to {ns(colsNs(onC, 4000))} ns at 4000.")

nbText: &"""
The array with a side of 250 is half a megabyte and the two walks cost the same,
{ns(rowsNs(onC, 250))} and {ns(colsNs(onC, 250))} ns an item. At 1000 (8 MB) the walk by
columns takes {times(colsNs(onC, 1000), rowsNs(onC, 1000))} times the walk by rows, at 2000
(32 MB) {times(colsNs(onC, 2000), rowsNs(onC, 2000))} times, at 4000 (128 MB)
{times(colsNs(onC, 4000), rowsNs(onC, 4000))} times. It is the toy's story with real sizes.
This machine's processor has three caches, each larger and slower than the one before:
{size(measured["caches"]["l1"])}, {size(measured["caches"]["l2"])}
and a very large third one. A column of 250 items touches 250 lines, which stay in the first
cache. A column of 4000 items touches 4000 lines, 256 KB of them, and it is 32 KB from one
item to the next.

A read that waits costs about ten nanoseconds here, not the hundred additions of the rule
of thumb. Two reasons, known of processors in general and not measured here: these lines
come from the third cache, not from memory itself; and the processor does not wait idle,
since it knows where the next items of the column are and asks for several lines at once.
"""

nbFold "How it was measured":
  nbText: &"""
`measure.sh` in the post's folder compiles `walks.nim` and `library.nim` with `-d:danger`
(no bounds checks) and runs them on C, on Node and in a headless Chromium (`browser.cjs`),
runs `numpy_walks.py` with uv, and writes `measured.json`, which this page reads. The page
times nothing when it is built. A walk is repeated for at least 20 ms and the time divided;
that is one round, and the number kept is the fastest of eleven rounds. Because a walk is
repeated, a block that fits in a cache is read from that cache: these are warm numbers.

Machine: {measured["machine"].getStr}. {measured["tools"].getStr}. Caches of one core: lines
of {measured["caches"]["line_bytes"].getInt} bytes; {measured["caches"]["l1"].getStr};
{measured["caches"]["l2"].getStr}; {measured["caches"]["l3"].getStr}, shared.

It is a shared virtual machine, and it is not quiet: a number can move by a few tenths of a
nanosecond from one run to the next on C, and by a nanosecond or two in JavaScript. The
differences this post talks about are much larger than that. The third cache is larger than
every array here, so no walk of this post reads from main memory itself.
"""

nbText: &"""
## 1000 is not 1024

The sides in that chart are round numbers on purpose. Here are the same walks by columns
next to their neighbours that are powers of two: 128 beside 125, 1024 beside 1000.
"""

nbSvg(lineChart(@["125|128", "250|256", "500|512", "1000|1024", "2000|2048", "4000|4096"],
  @[Series(name: "by columns, side 125, 250, 500, 1000, 2000, 4000", values: (block:
      var v: seq[float]
      for n in roundSides: v.add colsNs(onC, n)
      v)),
    Series(name: "by columns, side 128, 256, 512, 1024, 2048, 4096", values: (block:
      var v: seq[float]
      for n in twoSides: v.add colsNs(onC, n)
      v)),
    Series(name: "by rows, side 128, 256, 512, 1024, 2048, 4096", values: (block:
      var v: seq[float]
      for n in twoSides: v.add rowsNs(onC, n)
      v))],
  "nanoseconds for one item", "side of the square array: a round one | a power of two",
  "Time to read one item by columns for round sides and for sides that are powers of two, on C"),
  &"**On C.** By columns, a side of 1024 costs {ns(colsNs(onC, 1024))} ns an item and a side of 1000 costs {ns(colsNs(onC, 1000))}. By rows a power of two changes nothing.")

nbText: &"""
With a side of 1024 the walk by columns is already as slow as it will ever get, and it is
{times(colsNs(onC, 1024), colsNs(onC, 1000))} times slower than with a side of 1000. The
stride went from 1000 items to 1024. So "smaller strides are faster" is not the whole rule.

What the toy left out is that a cache is not one room where any line can go. It has
**shelves**, and a line can only go on the shelf its place in memory says: line 0 on shelf 0,
line 1 on shelf 1, and after the last shelf it starts again from shelf 0. A shelf holds a
few lines. (Processor people say *sets* and *ways*: this machine's first cache has
{measured["caches"]["l1"].getStr.split(" in ")[1]}, its second {measured["caches"]["l2"].getStr.split(" in ")[1]}.)
When the stride is a multiple of the number of shelves, every item of a column lands on the
same shelf, and the lines push each other out while the other shelves stay empty.

The toy can show it. The same cache of 4 lines as before, now as 2 shelves of 2 lines:
lines A, C, E, G go on the first shelf, B, D, F, H on the second. An array with rows of 8
items, and one with rows of 6:
"""

nbCode:
  let rowsOfEight = drawWalk(wColumns, 4, 8,
    lineItems = 4, sets = 2, ways = 2)
  let rowsOfSix = drawWalk(wColumns, 4, 6,
    lineItems = 4, sets = 2, ways = 2)
  echo "rows of 8: ", rowsOfEight.fetches,
    " fetches for ", rowsOfEight.reads, " reads"
  echo "rows of 6: ", rowsOfSix.fetches,
    " fetches for ", rowsOfSix.reads, " reads"

nbSvg(rowsOfEight.svg, &"**By columns, rows of 8 items, 2 shelves of 2 lines.** A column touches lines A, C, E, G: all on the first shelf, which holds two. {rowsOfEight.fetches} fetches for {rowsOfEight.reads} reads, though the cache has room for four lines.")

nbSvg(rowsOfSix.svg, &"**By columns, rows of 6 items, the same cache.** A row is no longer a whole number of lines, so a column touches lines on both shelves. {rowsOfSix.fetches} fetches for {rowsOfSix.reads} reads.")

nbText: """
On the real machine, with rows of 1024 float64, how many shelves of the second cache does
one column use? And with rows of 1000?
"""

nbCode:
  proc shelvesOfAColumn(side: int): int =
    ## How many of the 2048 shelves the
    ## lines of the first column land on.
    var used = newSeq[bool](2048)
    for r in 0 ..< side:
      # 8 float64 in a line
      let line = (r * side) div 8
      used[line mod 2048] = true
    for u in used:
      if u: inc result
  echo "side 1000: ", shelvesOfAColumn(1000),
    " shelves for the 1000 lines of a column"
  echo "side 1024: ", shelvesOfAColumn(1024),
    " shelves for the 1024 lines of a column"

nbText: """
Sixteen shelves of sixteen lines hold 256 lines, and the column has 1024. With a side of 1000
every line of the column has a shelf of its own, and all of them stay.

### Counted, not guessed

That is an explanation, and an explanation of a timing should be checked. Valgrind's
cachegrind runs a program and simulates the caches: it does not time, it counts the reads
that had to fetch a line. It was given this machine's first two caches. The toy cache was
given the same two, and counted the same walks:
"""

block:
  proc machine(walk: Walk; n: int): Counts =
    var l1 = newCache(8, 64, 12)
    var l2 = newCache(8, 2048, 16)
    fillBlock(n * n, 7, l1, l2)
    walkSquare(walk, n, n, 7, l1, l2)
  proc of100(count, reads: int): string =
    ## How many reads of a hundred had to fetch.
    let tenths = int(float(count) * 1000 / float(reads) + 0.5)
    if tenths mod 10 == 0: $(tenths div 10) else: $(tenths div 10) & "." & $(tenths mod 10)
  var table = "| Side | Walk | Into the first cache: cachegrind, toy | Into the second: cachegrind, toy |\n|---|---|---|---|\n"
  for row in misses["square"]:
    let walk = if row["walk"].getStr == "rows": wRows else: wColumns
    let toy = machine(walk, row["n"].getInt)
    let reads = row["reads"].getInt
    table.add &"""| {row["n"].getInt} | {walk} | {of100(row["l1"].getInt, reads)}, {of100(toy.first, reads)} | {of100(row["l2"].getInt, reads)}, {of100(toy.second, reads)} |""" & "\n"
  nbText: "Reads of a hundred that had to fetch a line:\n\n" & table
  nbText: table

nbText: &"""
Read the last column. With a side of 1000, the walk by columns fetches into the first cache
at every read, but the second cache has the line nearly every time: it fetches no more
than the walk by rows does. That is why it costs only {ns(colsNs(onC, 1000))} ns an item.
With a side of 1024 every read goes past the second cache too. And with a side of 125 the
two walks fetch the same.

The toy and cachegrind agree to within a few reads of a million (the few are the rest of the
program; the counts themselves are in `misses.json`). `check.nim` runs the toy on Nim, on JavaScript and on Nimony, and the three print
the same counts (`targets.txt`, in the fold at the end of this page).

## One dimension: Virtanen's strides

Back to one dimension, and to the chapter's question as it was asked. First with a block
that never changes: {thousands(1 shl 24)} float64, 128 MB, read with a stride of 1 (every
item), 2 (every second one), 4, and so on. The longer the stride, the fewer items are read.
"""

nbText: code("walks.nim", "proc everyNth")

block:
  var places: seq[string]
  var ms: seq[float]
  for row in onC["same_block"]:
    places.add $row["stride"].getInt
    ms.add row["ms"].getFloat
  nbSvg(lineChart(places, @[Series(name: "the whole walk over the same 128 MB", values: ms)],
    "milliseconds for the walk", "stride, in items: 1 reads all, 16 reads one in sixteen",
    "Time of one walk over a block of 128 MB for strides from 1 to 1024, on C"),
    &"**On C.** Reading one item in 8 takes {ns(sameBlockMs(8))} ms, reading one in 2 takes {ns(sameBlockMs(2))} ms: four times fewer items, nearly the same time. From a stride of 128 on, half the items take half the time.")

nbText: &"""
Up to a stride of 8 every line of the block is still fetched, since a line is 8 items: fewer
additions, the same fetching, and the fetching is most of the time. At 16 and 32 the walk
skips lines and still takes nearly as long: each read waits longer there
({ns(strideRow(onC, "same_block", 32)["ns"].getFloat)} ns at 32), which was not looked into.
From 128 on each read is a fetch of its own, about
{ns(strideRow(onC, "same_block", 256)["ns"].getFloat)} ns each, and the time follows the
number of reads.

Then the chapter's own experiment: always 20 000 items, further and further apart, so the
block grows with the stride. Strides that are powers of two, and beside each the stride one
item longer:
"""

block:
  var places: seq[string]
  var even, odd: seq[float]
  for s in [2, 4, 8, 16, 32, 64, 128, 256, 512, 1024]:
    places.add $s
    even.add sameCount(onC, s)
    odd.add sameCount(onC, s + 1)
  nbSvg(lineChart(places, @[Series(name: "stride 2, 4, 8, 16 ... 1024", values: even),
                            Series(name: "one item more: 3, 5, 9, 17 ... 1025", values: odd)],
    "nanoseconds for one item", "stride, in items",
    "Time to read one of 20000 items for strides that are powers of two and for strides one item longer, on C"),
    &"**On C, 20 000 items.** A stride of 32 costs {ns(sameCount(onC, 32))} ns an item and a stride of 33 costs {ns(sameCount(onC, 33))}.")

block:
  proc second(stride: int): int =
    for row in misses["stride"]:
      if row["stride"].getInt == stride: return row["l2"].getInt
  nbText: &"""
It is the shelves again. Twenty thousand items that are 33 items apart are in twenty thousand
lines, spread over all the shelves of the second cache, and they all stay there between one
walk and the next. With a stride of 32 they are every fourth line, on a quarter of the
shelves, and they do not fit. Cachegrind counts {thousands(second(32))} reads of 20 000 that
go past the second cache with a stride of 32, and {second(33)} with a stride of 33.

And Virtanen's 67? It is not a power of two, so it is on the kind side:
{ns(sameCount(onC, 67))} ns an item against {ns(sameCount(onC, 1))} for a stride of 1, where
a stride of 64 costs {ns(sameCount(onC, 64))}. With NumPy itself, on this machine, the sum of
his `x` takes {ns(numpy["virtanen"]["stride1_ns"].getFloat)} ns an item and the sum of his `y`
{ns(numpy["virtanen"]["stride67_ns"].getFloat)}; `np.median`, which the chapter times,
{ns(numpy["virtanen"]["median_stride1_ns"].getFloat)} and {ns(numpy["virtanen"]["median_stride67_ns"].getFloat)}.
The smaller stride is faster there too.

Past a stride of about 500 items the odd strides get slow as well. An item every 4 KB is a
new *page* of memory at every read, and the processor's table of pages is probably what runs
out. That was not checked.
"""

block:
  proc cells(target: JsonNode; n: int): string =
    &"{ns(rowsNs(target, n))}, {ns(colsNs(target, n))}"
  var table = "| Where | Side 250: by rows, by columns | Side 4000: by rows, by columns | Side 4000: times |\n|---|---|---|---|\n"
  for (name, target) in [("C", onC), ("Browser, `Float64Array`", browserTyped), ("Browser, `Array`", browserArray),
                         ("Node, `Float64Array`", nodeTyped), ("Node, `Array`", nodeArray)]:
    table.add &"| {name} | {cells(target, 250)} | {cells(target, 4000)} | {times(colsNs(target, 4000), rowsNs(target, 4000))} |\n"
  nbText: &"""
## In a browser

nimarray's reference implementation also runs in a web page
([decision 0008](../../decisions/)), so the same
`walks.nim` was compiled with `nim js` and run in a headless Chromium. A `seq[float]`
compiled by `nim js` is an ordinary JavaScript `Array`; the walks were also run on a
`Float64Array`, one block of 8-byte floats as on C. Node is in the table because the tests
run there. Nanoseconds for one item:

{table}
The caches are the same caches, and the walk by columns pays the same ten nanoseconds or so
for a read that waits. The walk by rows is slower than on C, 2 to 4 ns an item instead of
{ns(rowsNs(onC, 4000))}, so the *ratio* is smaller. The power of two shows too: in the
browser, on a `Float64Array`, a side of 1024 by columns costs
{ns(colsNs(browserTyped, 1024))} ns an item and a side of 1000 costs {ns(colsNs(browserTyped, 1000))}.

An ordinary `Array` of floats is as fast as a `Float64Array` here. The engine, V8, is
known to keep an array that only ever held floats as one block of them; that was not
checked here. In the browser its walk by columns is slower
than by rows even on small arrays, which is not the cache; why was not looked into.
"""

block:
  var table = "| Side 4000 | nimarray on C | nimarray in a browser | NumPy |\n|---|---|---|---|\n"
  for (name, key) in [("`sum(a)`", "sum"), ("`sum(aT)`", "sum_transposed"), ("`sum(a, axis = 1)`: along the rows", "sum_axis1"),
                      ("`sum(a, axis = 0)`: down the columns", "sum_axis0"), ("`a + a`", "add"),
                      ("`aT + aT`", "add_transposed"), ("`a + aT`", "add_mixed")]:
    table.add &"| {name} | {ns(lib(libC, 4000, key))} | {ns(lib(libBrowser, 4000, key))} | {ns(lib(numpy, 4000, key))} |\n"
  nbText: &"""
## What nimarray does

So far plain loops. A user of nimarray does not write the loop: the library chooses how to
walk. Does it choose well? `aT` is the transpose of `a`: a view, the same block read with
the two strides swapped, so its rows are the columns of memory.
"""
  nbText: "```nim\n" & between("library.nim", "let a = reshape", "let aT = ") & "\n" &
    between("library.nim", "put \"sum\"", "put \"add_mixed\"") & "\n```\n"
  nbText: &"""
Nanoseconds for one item, with NumPy {numpy["target"].getStr.split(" ")[1]} asked the same on the same machine:

{table}
- **`sum` walks the short way whatever the view.** The sum of the transpose costs what the
  sum of the array costs. This comes from a rule made for another reason: to give NumPy's
  bits, [the reference CPU backend](../the-reference-cpu-backend/) adds floats in NumPy's
  order, and that order is, in the backend's own comment, "the axis with the smallest stride
  innermost".
- **`+` does not.** It walks its answer row by row, so with two transposes it reads both
  against the grain: {times(lib(libC, 4000, "add_transposed"), lib(libC, 4000, "add"))} times
  slower than `a + a` at a side of 4000, and {times(lib(libC, 1024, "add_transposed"), lib(libC, 1024, "add"))}
  times at 1024. NumPy takes the same time for both: when every operand is laid the same
  way, it walks them as they lie and lays the answer the same way (the answer of `a.T + a.T`
  is kept column after column; `numpy_walks.py` checks it).
- **`a + aT` is slow for everybody**, NumPy included ({ns(lib(numpy, 4000, "add_mixed"))} ns
  an item): one of the two has to be read against the grain. Only a copy of one of them in
  the other order helps, and only if it is used more than once.
- **The sum down the columns is {times(lib(libC, 4000, "sum_axis0"), lib(libC, 4000, "sum_axis1"))} times the sum along the rows** in nimarray on C, and
  NumPy does both in the same time. Not the cache this time, since the walk is the same one:
  why was not looked into here.
- In the browser `a + a` costs {ns(lib(libBrowser, 4000, "add"))} ns an item, far from the
  2 or 3 ns of a plain loop there. That is not about strides; it goes to the step *Faster
  loops* too.

## What was checked, and what was not

- Checked: every timing is in `measured.json` with the machine and the tools; the two walks
  of a square give the same sum (`walks.nim` asserts it); the counts of fetches come from
  cachegrind running the same loops, and the toy cache gives the same counts on Nim, on
  JavaScript and on Nimony.
- One machine, a virtual one, not quiet. Another processor has other caches and other
  numbers. The shape of the story (nothing while it fits, up to about ten times after, powers
  of two worst) is what to keep, not the nanoseconds.
- Cachegrind simulates: it counts what a cache of that shape would fetch, without the
  processor's guessing ahead. No counter of the real processor was read.
- No timing was taken on Nimony. Arrays too large for the third cache, and the cost of pages,
  were not measured. Only Chromium was tried, not Firefox or Safari.

## What this taught nimarray

- **An elementwise operation should walk its operands as they lie when they all lie the same
  way**, as NumPy does. The measurement is here (`aT + aT`); the work is added to the step
  [Faster loops, and what is left](../../roadmap/), together with the sum down the columns.
- **Time on sizes that are not powers of two, and on some that are.** A benchmark with a side
  of 1024 would have said that walking by columns costs
  {times(colsNs(onC, 1024), rowsNs(onC, 1024))} times; with 1000 it says {times(colsNs(onC, 1000), rowsNs(onC, 1000))}
  times. Both are true and neither is the answer. The [side quests' guidelines](../../side-quests/)
  now say so beside the rule on timings, and the step *Faster loops* too.
- **Nothing changes in the interface.** Strides stay something the user does not see. What a
  user should know is one sentence for the user guide: a transpose is free, reading across it
  is not.
- The toy cache stays in this post's folder. It is not a tool of the library.

Three side quests are proposed, added to the list of the [side quests](../../side-quests/):

- **Time it on your own machine.** This post as a page that measures: the same walks,
  compiled with `nim js`, run in the reader's browser, drawn as they finish. Every number of
  this post comes from one machine; a phone has other caches.
- **A matrix product that fits the cache.** The three loops of a matrix product read one of
  the two matrices by columns. Measure it, then multiply in tiles that fit the cache, and see
  how far three loops are from a tuned library.
- **Which way does the answer lie?** NumPy keeps the answer of `a.T + a.T` column after
  column. Follow one array through a chain of operations in NumPy and in nimarray and draw
  how each result lies in memory.

## Sources

- Pauli Virtanen, [Advanced NumPy](https://github.com/scipy-lectures/scientific-python-lectures/blob/main/advanced/advanced_numpy/index.md),
  in the Scientific Python Lectures: the section *CPU cache effects*, read in the repository's
  source. The example, the question and the three lines of the answer are quoted from it; the
  picture of the cache line it shows was not copied.
- [Valgrind](https://valgrind.org/)'s cachegrind, version {misses["tool"].getStr.split(",")[0].replace("valgrind-", "")}: used as a tool, with
  the two caches given on its command line (`misses.sh`).
- NumPy {numpy["target"].getStr.split(" ")[1]}, asked directly (`numpy_walks.py`).
- This repository: [Why arrays?](../why-arrays/) for the first number,
  [Pictures of an array](../pictures-of-an-array/) for strides and views,
  [The reference CPU backend](../the-reference-cpu-backend/) and
  [The first thirty functions](../the-first-thirty-functions/) for the order in which a sum is
  added.
"""

nbSave
