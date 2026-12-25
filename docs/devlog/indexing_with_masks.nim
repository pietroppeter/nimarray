## devlog: 25 Dec 2026 B research.8 | An array between the brackets | How libraries and languages index with a mask, with a list of positions and with an ellipsis; what scikit-learn and SciPy really write, counted; nineteen formulas typed in a try-out; and what a backend that only records can do when a shape depends on the numbers.
## kind: research
import std/[strutils, strformat, json, os, math]
import nimib
import ../blocks
import nimarray except `[]`, `[]=`, toIndex, `…`, ellipsis
import data/indexing_with_masks/picks

nbInit
nb.usePost()
nb.builtWith("docs/decisions/0048-an-array-between-the-brackets.md", "The record this post proposes.")

# ------------------------------------------------------------------------------------- the data
# usage.json        what scikit-learn and SciPy write (usage.py)
# surface.json      how each library spells it, typed by hand from sources
# formulas.json     the formulas in NumPy (formulas.py); formulas_try.nim has them in nimarray
# formulas_try.txt  what formulas_try.nim printed, on the three targets
# rules.txt         NumPy's answers where its rules surprise (rules.py)
let here = docsDir / "devlog" / "data" / "indexing_with_masks"
let usage = parseFile(here / "usage.json")
let surface = parseFile(here / "surface.json")
let about = parseFile(here / "formulas.json")
let typed = readFile(here / "formulas_try.nim")

const sk = "scikit-learn"
const sp = "SciPy"
func thousands(n: int): string = ($n).insertSep(',')
func pct(part, whole: int): string = $int(round(100 * part / whole)) & "%"
proc count(lib, group, key: string): int =
  result = usage[lib][group]{key}.getInt
proc both(group, key: string): int =
  result = count(sk, group, key) + count(sp, group, key)
  doAssert result > 0, group & ": " & key

let maskReads = both("mask", "read, `a[m]`")
let maskWrites = both("mask", "written, `a[m] = x`")
let maskUpdates = both("mask", "updated, `a[m] += x`")
let maskUses = maskReads + maskWrites + maskUpdates
let changes = maskWrites + maskUpdates
let oneNumber = both("mask_write", "a number, `a[m] = 0`") + both("mask_update", "a number, `a[m] = 0`")
let sameMask = both("mask_write", "something read through the same mask, `a[m] = f(b[m])`") +
               both("mask_update", "something read through the same mask, `a[m] = f(b[m])`")
let otherValue = both("mask_write", "anything else") + both("mask_update", "anything else")
doAssert oneNumber + sameMask + otherValue == changes
let kept = both("mask_read", "kept, as a shorter array")
let back = both("mask_read", "written back through the same mask")
let folded = both("mask_read", "folded to a number at once, `sum(a[m])`")
doAssert kept + back + folded == maskReads
let intReads = both("ints", "read")
let intWrites = both("ints", "written")
let pairs = both("two_arrays", "arrays of integers") + both("two_arrays", "arrays of integers, and a slice")
let blocks2 = both("functions", "ix_(...)")
let dotsFirst = both("ellipsis", "first, `a[..., 0]`")
let dotsLast = both("ellipsis", "last, `a[0, ...]`")

# the formulas: NumPy's text, nimarray's text, and what the try-out answered
type Formula = object
  name, title, source, link, numpy, nim: string
  asked: int       # how many times the numbers were needed before the answer
  onTape: bool     # it also ran on the backend that records

proc nimText(name: string): string =
  var inside = false
  var body: seq[string]
  for line in typed.splitLines:
    if line == "# formula: " & name: inside = true
    elif inside and line.strip.len == 0: break
    elif inside and not line.startsWith("proc "): body.add line
  result = body.join("\n").dedent.strip

var all: seq[Formula]
for f in about["formulas"]:
  all.add Formula(name: f["name"].getStr, title: f["title"].getStr, source: f["source"].getStr,
                  link: f["link"].getStr, numpy: f["numpy"].getStr, nim: nimText(f["name"].getStr))
  doAssert all[^1].nim.len > 0, all[^1].name
var runs = 0
for line in lines(here / "formulas_try.txt"):
  if line.startsWith("#") or line.startsWith("update"): continue
  let parts = line.split('\t')
  doAssert parts[2] == "same", line
  inc runs
  for f in all.mitems:
    if f.name == parts[0]:
      f.asked = parseInt(parts[3])
      if parts[1] == "tape": f.onTape = true

proc pair(name: string): string =
  for f in all:
    if f.name == name:
      let origin = if f.link.len > 0: &"[{f.source}]({f.link})" else: f.source
      return &"**{f.title}** ({origin})\n\n```python\n{f.numpy}\n```\n\n```nim\n{f.nim}\n```\n"
  raiseAssert "no formula " & name

func code(text: string): string =
  if text.len == 0: "—" else: "`" & text.replace("|", "\\|").replace(" ", "\u00A0") & "`"

nbText: &"""
## What we found

`a[a < 0] = 0` is one of the first things a NumPy user types, and nimarray cannot run it yet.
The step that builds it has to choose a spelling, and has to say what happens on a backend
that only records what it is asked. This post reads how others chose, counts what real code
writes, and ends with a recommendation.

- **Everyone spells a mask the same way**: the array of bools goes between the brackets. NumPy,
  the standard, Arraymancer, Julia, R and MLX agree, so nimarray has nothing to invent.
- **Reading and writing through a mask are two different problems.** `a[m] = 0` changes some
  numbers and no shape: it can be recorded, as `where(m, 0, a)`. `a[m]` alone gives an array
  whose length is the number of trues, which nobody knows before computing. MLX supports the
  first and not the second.
- **Real code does both, about equally.** Of {thousands(maskUses)} uses of a mask found in scikit-learn and
  SciPy, {pct(changes, maskUses)} change an array and {pct(maskReads, maskUses)} read one. And most reads
  ({pct(kept, maskReads)}) keep the shorter array for later, so "write it with `where`" does not
  cover them.
- **Positions never have the problem.** `a[order]` has as many rows as `order`, whatever the
  numbers are, so it can always be recorded.
- **Two arrays at once are where languages disagree**, and where NumPy surprises its own
  users. They are rare: {pairs} uses in pairs, and {blocks2} calls of `ix_`, the function that asks for a block.
- **A trap of our own.** With the simple implementation, `a[m] += 1` compiles, runs and changes
  nothing. Real code writes it {maskUpdates} times.
- **The ellipsis can be the real one.** `...` is not an expression in Nim, but `…`, the single
  character, is a valid name on Nim, Nimony and JavaScript.
"""

nbNote(&"""
Checked: each library's own source or documents, at the commits in the sources; the counts, by
a script over both libraries, with a sample of each group read by eye; {all.len} formulas in the try-out,
which gave NumPy {about["numpy"].getStr}'s numbers to the last bit on Nim, on Nimony and in JavaScript. Not
checked: speed, and MATLAB's documents beyond one page (what is said of it comes from NumPy's
proposal 21 and from the standard).
""", nkDone, "What was checked")

nbText: """
## Three things that can stand between the brackets

So far nimarray's brackets take a number, a range, `_` for a whole axis and `newaxis`. All of
them describe a regular pattern, so the answer can be a **view**: another way to walk the same
numbers in memory. An array between the brackets has no regular pattern, so its answer is a
**copy**. The examples on this page run on a try-out of about two hundred lines, written over
the library's public functions and kept in this post's data folder.
"""

nbCode:
  let a = asarray(@[4.0, -1.0, 7.0, -3.0])
  # a mask: one bool per item, and the trues are kept
  echo a < 0.0
  echo a[a < 0.0]
  # positions: any number of them, in any order, with repeats
  echo a[@[2, 0, 0]]
  # the ellipsis: all the axes not named
  let cube = reshape(arange(24), @[2, 3, 4])
  echo shape(cube[…, 0]), " ", shape(cube[_, _, 0])

nbText: """
What tells a mask from a list of positions is the dtype of the array between the brackets:
bools are a mask, integers are positions. nimarray reads the dtype when the program runs
(decision 0011), so one spelling serves both, as in NumPy.

## How others write it

### A mask
"""

block:
  var table = "| library | read | negatives to zero |\n|---|---|---|\n"
  for r in surface["mask"]:
    table.add &"| {r[0].getStr} | {code(r[1].getStr)} | {code(r[2].getStr)} |\n"
  nbText: table

nbText: """
NumPy, Arraymancer, Julia and R also take a mask of one axis beside other indices, as in
`X[:, m]`, the columns where `m` is true. The standard wants the mask alone, and lets a library
leave it out. MLX has only the write, for a reason this post comes back to.

Two libraries stand apart. xarray's `where` keeps the shape and puts holes where the mask is
false, since a rectangle of named coordinates with some cells missing is still a rectangle.
Rust's ndarray leaves masks out and walks the items with a closure.

### Two arrays of positions

Take a table `c` of 3 by 3, and ask for rows 0 and 2 and columns 0 and 2. There are two
reasonable answers. **In pairs**: the items at (0, 0) and (2, 2), two numbers. **As a block**:
every chosen row crossed with every chosen column, a table of 2 by 2.
"""

block:
  var table = "| library | `c[rows, cols]` | how the block is written |\n|---|---|---|\n"
  for r in surface["two"]:
    let how = r[2].getStr
    let shown = if how.len == 0 or how.startsWith("c["): code(how) else: how
    table.add &"| {r[0].getStr} | {r[1].getStr} | {shown} |\n"
  nbText: table

nbText: &"""
Languages made for matrices (MATLAB, Julia, R) give the block, because there each index speaks
of its own axis. NumPy gives pairs, because pairs can express everything, blocks included.
In 2015 two of NumPy's developers, Sebastian Berg and Stephan Hoyer, wrote a proposal to separate the
two ([NEP 21](https://github.com/numpy/numpy/blob/65f89ed/doc/neps/nep-0021-advanced-indexing.rst)).
It calls the difference "a frequent stumbling block", and the block "easier to understand". It
is still marked *Deferred*.

The proposal's worst example is a mix of a number, a slice and an array. This is NumPy's answer today:

```text
{readFile(here / "rules.txt").strip}
```

`x[0, :, [0, 1]]` has shape (2, 3), and taking `x[0]` first gives (3, 2). In NumPy a number counts as an
array when another array is there; the two are separated by a slice, so NumPy cannot tell where the new axis
belongs, and puts it first. The last line is a second surprise: position 1 is named three
times and gets 1 added once.

### The ellipsis

`a[..., 0]` means "the first item along the last axis, however many axes come before". NumPy,
the standard and MLX have it. Arraymancer has it too, but in Nim it must be written between
backticks, `` a[`...`, 0] ``, because three dots alone are an operator with nothing on either side, and
the compiler stops there.
"""

# --------------------------------------------------------------------------------------- counts
proc usageTable(group, head: string; keys: openArray[(string, string)]): string =
  result = &"| {head} | {sk} | {sp} |\n|---|---:|---:|\n"
  for (k, label) in keys:
    discard both(group, k)
    result.add &"| {label} | {thousands(count(sk, group, k))} | {thousands(count(sp, group, k))} |\n"

nbText: &"""
## What real code writes

A script read scikit-learn and SciPy, {usage[sk]["files"].getInt} and {usage[sp]["files"].getInt} files outside the tests. Python code
does not say what is a mask, so the script follows names inside each function: a name whose
every value there comes from a comparison, `~` or `isnan` is a mask, one that comes from
`argsort` or `nonzero` is an array of positions. What arrives as an argument is missed, unless
its name says "mask", so **these counts are too low**; the proportions are what to read.

### Masks
"""

nbText: usageTable("mask", "a mask is", {
  "read, `a[m]`": "read, `a[m]`",
  "written, `a[m] = x`": "written, `a[m] = x`",
  "updated, `a[m] += x`": "updated, `a[m] += x`"})

nbText: &"""
What is written through a mask decides whether a backend can record it:

- **One number, `a[m] = 0`**: {oneNumber} of {changes}. The same numbers as `where(m, 0, a)`.
- **Something read through the same mask, `a[m] = f(b[m])`**: {sameMask}. The same as
  `where(m, f(b), a)` when `f` works item by item, which most do.
- **Something else**: {otherValue}. Often a number in a variable, sometimes a shorter array made earlier.

And what becomes of the items read:

- **Written back through the same mask**: {back} of {maskReads}, the other half of the pattern above.
- **Folded at once, `sum(a[m])`**: {folded}. The same as `sum(where(m, a, 0))`.
- **Kept, as a shorter array**: {kept}. Drop the samples without a label, the bins never used,
  the eigenvalues that are zero. The program goes on with a smaller array, and that is the point.

The mask is alone between the brackets {thousands(both("mask", "alone, `a[m]`"))} times out of {thousands(maskUses)}. Beside a whole axis or
a number it is rare, but these are lines people need: `X[:, valid]` keeps some columns.

SciPy also shows where such code goes when it must run on several libraries. It has moved many functions to
the Array API standard, and there it writes `xpx.at(a)[m].set(0)`, {count(sp, "mask", "... of which written as `xpx.at(a)[m]`")} times in these counts, a helper that
becomes a plain write on NumPy and a `where` on JAX and Dask. It also calls `where` with three arguments
{count(sp, "functions", "where(...) with 3 arguments")} times.

### Positions, and the ellipsis

Arrays of positions are read {intReads} times and written through {intWrites} times. In {pairs} places
two of them stand together, in the lines we read always meant as pairs: `resp[np.arange(n), label] = 1` sets one item in each row.
A block, through `ix_`, is asked for {blocks2} times.

The ellipsis is first {thousands(dotsFirst)} times, {thousands(count(sp, "ellipsis", "first, `a[..., 0]`"))} of them in SciPy, whose functions work along the last axis of an
array of any number of axes. It is last {dotsLast} times, where it can be left out: `a[0, ...]` is `a[0]`.

## When the shape depends on the numbers

A backend can compute at once, as NumPy does, or write down what it is asked and compute
later. The second kind is how a program is sent to a GPU, or made into one fast loop.
nimarray has a toy of that kind, `bkTape`: each operation adds a line to a tape, with the
dtype and **the shape** of its answer, and nothing runs until the numbers are read.

`a[m]` breaks that: the shape is a count of trues, and the trues are not computed yet. What
the libraries of that kind do:
"""

block:
  var table = "| library | reads `a[m]` | writes `a[m] = 0` |\n|---|---|---|\n"
  for r in surface["recording"]:
    table.add &"| {r[0].getStr} | {r[1].getStr} | {r[2].getStr} |\n"
  nbText: table

nbText: """
So there are three ways out: **refuse**, **go on without knowing**, or **stop and compute**.

- *Refuse* is JAX's, and right for JAX: inside `jit` there are no numbers to look at. The price is
  that code written for NumPy does not run.
- *Go on without knowing* is Dask's: the shape becomes `nan`, and many later operations fail
  because they need it. Every function that checks a shape would have to learn about it.
- *Stop and compute* means running the tape for the mask alone, counting the trues, and
  recording the rest with a shape that is now known. Code runs unchanged; the tape is run more than once.

The standard allows the first. It says a library that records "may choose to omit boolean array
indexing", and has a question a program can ask, `capabilities()`, with one entry for
masks and one for the other functions of this kind.

**nimarray already does the third.** `nonzero`, `uniqueValues` and `repeat` have the same
problem, and they read the numbers out of the backend, count, and put the answer back. So the
try-out does the same for a mask, and counts how often it had to:
"""

nbCode:
  proc meanOfFinite(x: Array): Array =
    result = mean(x[isfinite(x)])
  proc meanOfFiniteRecorded(x: Array): Array =
    let ok = isfinite(x)
    result = sum(where(ok, x, zerosLike(x))) / countNonzero(ok)

  let gaps = asarray(@[1.0, NaN, 3.0, Inf, 5.5], backend = bkTape)
  asked = 0
  echo meanOfFinite(gaps), " after asking for numbers ", asked, " time"
  asked = 0
  echo meanOfFiniteRecorded(gaps), " after asking ", asked, " times"

nbText: """
Both work on the tape. The first stops in the middle; the second is one recording from start to end, and is
what to write when that matters.

## The formulas
"""

block:
  var stops, straight = 0
  for f in all:
    if f.onTape:
      if f.asked > 0: inc stops else: inc straight
  nbText: &"""
Spellings are judged in use, so here are {all.len} formulas, most of them lines of scikit-learn and SciPy, in NumPy and in the try-out.
All of them give NumPy's numbers, to the last bit, on the three targets. {stops + straight} do not write in place, so they also ran on the tape: {straight} without stopping, {stops} stopping to count a mask.
"""

nbText: "### With a mask"
for name in ["floor-small", "two-branches", "bins-in-use", "drop-null-space"]:
  nbText: pair(name)

nbText: "The second one without a mask between the brackets, which a backend can record whole:"
nbText: pair("two-branches-recorded")
nbNote("""
With `where`, both branches are computed for every item,
and the wrong one is thrown away. When the wrong branch is a division by zero, it makes an
infinity nobody sees; when it is expensive, it costs. That is why `where` is something to
offer, and not a reason to leave masks out.
""", nkInfo, "The two are not the same work")

nbText: "### With positions"
for name in ["sort-eigenvectors", "decode-labels", "cross-entropy", "marginal-covariance"]:
  nbText: pair(name)
nbText: """
The last one is the block. `C[dims][_, dims]` takes rows, then columns, and reads as what
it does. It copies twice, where `ix_` copies once.

### With an ellipsis
"""
for name in ["last-axis-steps", "analytic-signal"]:
  nbText: pair(name)

nbFold "The other formulas":
  for f in all:
    if f.name notin ["floor-small", "two-branches", "bins-in-use", "drop-null-space", "two-branches-recorded",
                     "sort-eigenvectors", "decode-labels", "cross-entropy", "marginal-covariance",
                     "last-axis-steps", "analytic-signal"]:
      nbText: pair(f.name)

nbText: """
## The trap: an update that is lost

This is the try-out, doing the simplest thing:
"""

nbCode:
  let gains = asarray(@[1.0, -2.0, 3.0])
  gains[gains < 0.0] += 10.0
  echo gains
  # written out, it works
  gains[gains < 0.0] = gains[gains < 0.0] + 10.0
  echo gains

nbText: """
The first line changed nothing and said nothing. In Python, `a[m] += x` is a read, an addition
**and a write back through the brackets**: the language does it. In Nim, `+=` is a procedure
that gets whatever the brackets gave. For `a[1, _]` that is a view, so the numbers of `a`
change. For a mask it is a copy, which is changed and thrown away.

`+=` has to know that its left side was written with brackets. It can: on Nim 2 a macro sees
the call the brackets became, and on Nimony a plugin sees them as a kind of expression of
their own. Two small programs in the data folder (`update_nim.nim`, `update_nimony.nim`) show
each of them telling `a += 1` from `a[2] += 1`. They show that it can be seen, not that the whole rewrite works.
"""

nbNote("""
Python's meaning, for the masks: `a[m] += x` is `a[m] = a[m] + x`. If the step that builds it finds a
case it cannot rewrite, that case must fail with a message, by marking what a mask reads as read-only for
example. It must never be lost in silence.
""", nkWarning, "What the build has to guarantee")

nbText: """
## A recommendation

This is what decision 0048 proposes, with the reason for each point.

1. **An array between the brackets, told apart by its dtype.** Bools are a mask, integers are
   positions, floats fail. `a[@[2, 0]]` takes a plain list. It is what everyone writes.
2. **It speaks of its own axis, and the answer's axis stays there.** `X[_, valid]` keeps columns.
   A mask of several axes covers as many. The answer is always a copy.
3. **Arrays of integers side by side go in pairs**, as in NumPy and the standard: `P[rows, y]`.
   A block is `C[dims][_, dims]`. With an axis between them, or a mask beside another array, it fails, and
   the message says to take them one after the other. So no line gives NumPy's surprising shape, or a
   different answer from NumPy's.
4. **Writing**: one value for every true, or one value per true in order. `a[m] += x` changes `a`,
   and a position named twice is updated once, as in NumPy.
5. **On a backend that records**: one value through a mask is recorded as `where`; positions are recorded;
   reading through a mask stops and computes, as `nonzero` does. A backend that cannot do that
   refuses, and `capabilities` says so. The user guide shows the `where` form next to the mask.
6. **The ellipsis is `…`**, and `ellipsis` in letters on a plain keyboard, as `∙` has `matmul`.

Point 3 in the try-out, on NumPy's surprising line:
"""

nbCode:
  let x = reshape(arange(24), @[2, 3, 4])
  try: echo shape(x[0, _, @[0, 1]])
  except ArrayError as e: echo e.msg
  echo shape(x[0][_, @[0, 1]])

nbText: """
The strongest argument against point 3 is that the block is easier to understand, and that Nim users
may come from Julia or MATLAB. The counts decide it: real code writes pairs more
often, and a line copied from NumPy that quietly returned a block would be worse than either choice.
"""

nbNote("""
Decision 0048 is **proposed**. Three points are a matter of taste as much as of fact, and are the
ones to look at: `…` with `ellipsis` as its spelling in letters; pairs, and not a block, for
two arrays; and a recording backend that stops and computes when a mask is read, instead of
refusing.

**Pietro's answer**, 25 December 2026: neither. He expected a block and was puzzled that the standard picked pairs, so two lists between the brackets are
refused, and each meaning has a name, `pointsAt` and `blockAt`: "where there was little clarity we go with more clarity. We can always allow the bracket notation later."
He said nothing against the other two. [Decision 0048](../../decisions/) is accepted so, and the [User guide](../../guide/) shows the two names.
""", nkQuestion, "For Pietro: decision 0048")

nbText: &"""
## What this changes for nimarray

- **The step *An array between the brackets* has its plan**: the six points above, the formulas
  of this post to move into `formulas/`, and the update to get right first.
- **It needs one new request to a backend at most.** Reading is a `take`, and one value per mask is a `where`:
  requests that are there. Only the write through positions, item by item in the try-out, wants a request of its own.
- **`capabilities`, which the step *Casts and dtype limits* builds, needs two honest answers per
  backend**: masks, and shapes that depend on the numbers.
- **The user guide gains a pair of examples**: the mask, and the same with `where`.

## Sources

- NumPy: the user guide on [indexing]({surface["libraries"][0]["link"].getStr}), and
  [NEP 21](https://github.com/numpy/numpy/blob/65f89ed/doc/neps/nep-0021-advanced-indexing.rst), *Simplified and
  explicit advanced indexing*, by Sebastian Berg and Stephan Hoyer.
- The Array API standard 2025.12: [indexing](https://data-apis.org/array-api/2025.12/API_specification/indexing.html),
  and [shapes that depend on the data](https://data-apis.org/array-api/2025.12/design_topics/data_dependent_output_shapes.html).
- Arraymancer, by Mamy Ratsimbazafy and contributors: how it
  [chooses among the kinds of index](https://github.com/mratsim/Arraymancer/blob/544515d/src/arraymancer/tensor/private/p_accessors_macros_read.nim),
  and its [tutorial](https://github.com/mratsim/Arraymancer/blob/544515d/docs/tuto.slicing.rst).
- [Julia's manual](https://github.com/JuliaLang/julia/blob/fde6b21/doc/src/manual/arrays.md) and the
  [R language definition](https://github.com/wch/r-source/blob/3510557/doc/manual/R-lang.texi), on indexing.
- ndarray's [guide for NumPy users](https://github.com/rust-ndarray/ndarray/blob/53df84a/src/doc/ndarray_for_numpy_users/mod.rs);
  xarray's [guide to indexing](https://github.com/pydata/xarray/blob/b4210c3/doc/user-guide/indexing.md).
- The ones that record: JAX's [error for a mask inside `jit`](https://github.com/jax-ml/jax/blob/8721cc6/jax/_src/errors.py);
  Dask on [unknown chunks](https://github.com/dask/dask/blob/b1e4004/docs/source/array-chunks.rst) and
  [assignment](https://github.com/dask/dask/blob/b1e4004/docs/source/array-assignment.rst);
  MLX on [indexing](https://github.com/ml-explore/mlx/blob/62eeb3b/docs/src/usage/indexing.rst);
  TensorFlow's [`boolean_mask`](https://github.com/tensorflow/tensorflow/blob/a58d9cf/tensorflow/python/ops/array_ops.py).
- PyTorch on [views and copies](https://github.com/pytorch/pytorch/blob/2804563/docs/source/tensor_view.md): basic indexing gives a view, indexing with arrays a copy.
- array-api-extra's [`at`](https://github.com/data-apis/array-api-extra/blob/ec1d959/src/array_api_extra/_at.py).
- [scikit-learn](https://github.com/scikit-learn/scikit-learn/tree/{usage[sk]["commit"].getStr}) and
  [SciPy](https://github.com/scipy/scipy/tree/{usage[sp]["commit"].getStr}), at the commits counted.
"""

nbSave
