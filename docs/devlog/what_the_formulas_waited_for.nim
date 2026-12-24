## devlog: 24 Dec 2026 Y | What the formulas waited for | Variance, standard deviation, argmax, argmin, and ranges that leave an end open: small things, one of which showed that NumPy's answers remember how their arguments lay in memory.
## kind: build
import std/[strutils, strformat, sequtils]
import nimib
import ../blocks
import nimarray, nimarray/draw

nbInit
nb.usePost()
nb.builtWith("src/nimarray/functions.nim", "The functions of the standard, whole, as they are today.")
nb.builtWith("src/nimarray/brackets.nim", "What the brackets mean, as it is today.")
nb.builtWith("src/nimarray/compat/syntax.nim", "The macro that reads an index before its type is known, on Nim 2.")
nb.builtWith("src/nimarray/compat/plugins/index.nim", "The same on Nimony, as a plugin.")
nb.builtWith("tools/orders.py", "Asks NumPy in which order 500 answers lie in memory, and writes reference/orders.nim.")
nb.builtWith("tests/test_orders.nim", "Compares nimarray's answers with those, on the three targets.")

# the timings, as timings.nim and timings.py printed them (timings.txt)
let timings = readFile(docsDir / "devlog" / "data" / "what_the_formulas_waited_for" / "timings.txt")
proc part(name: string): seq[string] =
  ## The lines of one part of timings.txt: they start after its title and end at an empty line.
  var inside = false
  for line in timings.splitLines:
    if line.startsWith(name): inside = true
    elif line.len == 0: inside = false
    elif inside: result.add line
proc number(name, line, before: string): string =
  ## The number after the word `before`, in the line of a part that starts with `line`.
  for l in part(name):
    if l.startsWith(line): return l.split(before & " ")[1].split({',', ' '})[0]
  raiseAssert "no line " & line & " in " & name
const (was, now, theirs) = ("nimarray, before", "nimarray, after", "NumPy")
let handLoop = number(now, "argmax 100000x10", "by hand")
let argmaxOurs = number(now, "argmax 100000x10", ": argmax")
let argmaxTheirs = number(theirs, "argmax 100000x10", ": argmax")

nbText: &"""
[How array formulas are written](../how-array-formulas-are-written/) typed 34 real formulas from
scikit-learn, SciPy and textbooks with nimarray, and kept a list of what got in the way. This
step takes the small things off that list.

## The findings, first

- **Two more formulas run, and one lost its detour.** The class a model predicts is
  `argmax(P, axis = 1)`, the first half of a k-means step ends in an `argmin`, and
  standardising columns is now `(X - mean(X, axis = 0)) / std(X, axis = 0)`, as in
  scikit-learn. 31 of the 34 are written, with NumPy's values.
- **`a[1 .. _]` is NumPy's `a[1:]`.** An `_` at either end of a range leaves it open, as in
  Arraymancer.
- **`var` cannot be called `var`.** It is a word of Nim's. It is `variance` here, the first name
  of the standard that nimarray changes ([decision 0045](../../decisions/), proposed).
- **The variance found something the sums had not.** On a transposed array its last bits were
  not NumPy's. The formula was right: NumPy's intermediate arrays lie in memory in the order of
  their arguments, and nimarray's always lay in rows. Now they do as NumPy's, and as a gift
  adding two transposed arrays of 1024 by 1024 went from {number(was, "add side 1024", "a.T + a.T")} to
  {number(now, "add side 1024", "a.T + a.T")} ns an item.
- **`argmax` is right and slow.** Written from the requests a backend already answers, it takes
  {argmaxOurs} ns an item where one loop by hand takes {handLoop} and NumPy {argmaxTheirs}. It is
  filed under the step *Faster loops*.

## A variance, and a name

The variance says how spread out numbers are: take the mean away from each, square what is
left, and take the mean of the squares. The standard deviation is its square root, which brings
it back to the units of the data.
"""

nbCode:
  let heights = asarray(@[2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0])
  let d = heights - mean(heights)
  echo d
  echo mean(d * d), " ", variance(heights), " ", std(heights)

nbText: """
There is a choice inside "the mean of the squares". When the numbers are a sample, a few people
measured out of many, dividing by `n - 1` instead of `n` gives a better estimate for everybody.
Libraries disagree on which one is the default, without a word in the answer:

| | divides by | the other one |
|---|---|---|
| NumPy, the standard, nimarray | `n` | `correction = 1` (NumPy also says `ddof=1`) |
| Arraymancer | `n - 1` | none |
| Nim's `std/stats` | `n` | `varianceS`, for a sample |

"""

nbCode:
  echo variance(heights), " ", variance(heights, correction = 1)

nbText: """
This is the whole of it in the library. `meanOf` was there for `mean`; the axes are kept with
length 1, so that the mean broadcasts against the array it came from.

```nim
proc varianceOf(x: Array; axes: seq[int]; correction: float; keepdims: bool): Array {.canFail.} =
  var y = x
  if kind(dtype(x)) != dkFloat: y = astype(x, dtFloat64, copy = false)
  let d = subtract(y, meanOf(y, axes, true))
  let total = reduce(rSum, multiply(d, d), axes, keepdims)
  var count = float(countAlong(x, axes)) - correction
  if count < 0.0: count = 0.0
  result = divide(total, filled(dtype(y), @[], scalar(count), backend(x)))
```

A correction as large as the count divides by zero, and gives an infinity or a NaN: NumPy does
the same, with a warning.
"""

nbNote("""
`var` starts a declaration in Nim, so `var(x)` is a syntax error. A library can still export the
name between backquotes, and then every user has to type them. `variance` is what Nim's own
`std/stats` and Arraymancer say. The coverage map shows both names. The choice was the thread's:
Pietro had left the evening's decisions to the agents, and reviews them.
""", nkNim, "Why not var")

nbText: """
## Where the largest is

`max` says how large, `argmax` says where. It is the last step of most classifiers: a row of
probabilities for each point, and the class is the place of the largest.
"""

nbCode:
  let P = asarray(@[@[0.1, 0.7, 0.2], @[0.5, 0.0, 0.5], @[0.2, 0.2, 0.6]])
  echo argmax(P, axis = 1)

nbText: """
The second row has two equal largest numbers: NumPy answers with the first, and so must
nimarray.

A backend has no request for this. The rule of
[The first thirty functions](../the-first-thirty-functions/) is to try the requests there are
before adding one, since each new one is work for every backend. `argsort` looks like a way, and
fails on a NaN: sorting puts it last, and NumPy's `argmax` answers with its place. What works is
four steps, here on the same table.
"""

nbCode:
  let largest = max(P, axis = 1, keepdims = true)     # 1. how large, one per row
  let found = P == largest                            # 2. where it is met
  echo found
  let places = where(found, arange(3), asarray(3))    # 3. its place there, 3 (past the end) elsewhere
  echo places
  echo min(places, axis = 1)                          # 4. the first place

nbText: """
When a row holds a NaN its largest is NaN, which is equal to nothing, so step 2 also marks the
NaNs, and the first of them wins. `argmin` is the same with `min` in step 1. Because it is made of
requests, it ran on both backends, and on a backend from outside the library, the day it was
written.
"""

nbNote(&"""
Four passes and four arrays to answer what one loop can: {argmaxOurs} ns an item for 100,000 rows of
10, against {handLoop} for a loop by hand in Nim and {argmaxTheirs} for NumPy. The step *Faster loops*
now has it on its list, as a request of its own. The answer will not change, only the time.
""", nkWarning, "The price")

nbText: """
## A range with an open end

NumPy's `a[1:]` was `a[1 .. ^1]` here, and `a[:-1]` was `a[0 .. ^2]`. Both are plain Nim and still
work. Now the end that Python leaves out can be an `_`.
"""

nbCode:
  let a = arange(8)
  echo a[2 .. _], " ", a[_ .. 2], " ", a[_ ..< 2]
  echo a[1 .. _ | 3], " ", a[_ .. ^3]
  echo a[2 .. _ | -1], " ", a[_ .. 5 | -1]

nbText: """
The last line walks backwards, and there `_` means the other end: from 2 down to the first, from
the last down to 5. It is where the walk starts or stops, whichever way it goes, as in Python's
`a[2::-1]`.

`_` is not a name a Nim program can use, so the brackets look at the text of each index before its
type is known: a macro on Nim 2, a plugin on Nimony, which must say the same.

| written | becomes |
|---|---|
| `_`, `_ .. _` | `wholeAxis` |
| `2 .. _` | `startingAt(2)` |
| `_ .. 2` | `upTo(2)` |
| `_ ..< 2` | `upTo(before(2))` |
| `0 ..< _` | does not compile: `before` of nothing |

The two new names are ordinary procedures that give an `Index`, and `index` finds the open end
when it knows the length of the axis and the sign of the step:

```nim
if i.firstOpen: first = (if i.step > 0: 0 else: n - 1)
if i.lastOpen: last = (if i.step > 0: n - 1 else: 0)
```

The moving average is the formula that gains most. In NumPy, then in nimarray before and after:

```python
c[n:] = c[n:] - c[:-n]
```

```nim
c[n .. ^1] = c[n .. ^1] - c[0 .. ^(n + 1)]
c[n .. _] = c[n .. _] - c[_ ..< ^n]
```

## The answer remembers the memory

The cases for `variance` include views, and the first version failed on one kind: an array of three
axes, transposed. 40 numbers of the variances and 13 of the standard deviations were one or two
units off in their last place. The difference has nothing to do with statistics.

Adding floats in another order changes the last bits, and nimarray already adds in NumPy's
order, which follows the memory. But a variance sums `d * d`, a new array. In which order does a
*new* array lie in memory? nimarray wrote every answer in rows. NumPy keeps the order its
arguments have:
"""

nbFigure "`t + t`, where `t` is a table of two rows and three columns, transposed. The memory on top is in the order of `t`, not of the rows of the answer: the strides are 1 and 3.":
  let t = reshape(arange(6), @[2, 3]).T
  draw(t + t, memory = true)

nbText: """
NumPy's documentation of a ufunc's `order` argument calls this `'K'`: "match the element
ordering of the inputs as closely as possible". It is the default. The rule, for two axes one outside the
other: the outer one goes inside when its stride is smaller; an array that is stretched along an
axis says nothing; and when two arrays disagree, rows win. In the CPU backend:

```nim
proc swaps(outer, inner: int; strides: openArray[seq[int]]): int =
  result = 0
  var a = 0
  while a < strides.len:
    let so = abs(strides[a][outer])
    let si = abs(strides[a][inner])
    if so != 0 and si != 0:
      if si <= so: result = -1            # stays, whatever the others say
      elif result == 0: result = 1        # goes inside, unless another array objects
    a = a + 1
```

`memoryOrder` sorts the axes with it, the loop walks its arguments in that order, and the answer
gets the strides to match. The usual case, everything in rows, is seen at once and changes
nothing. Comparisons, conversions, `where` and the reductions follow the same rule: the mean that
is taken away is itself an answer, and with its axes in rows some of the variances were still
wrong.

The effect can be seen on this page. `copy` lays an array out in rows, and the variance of the
copy adds the same numbers in another order:
"""

nbCode:
  let cube = reshape(arange(540) * 7919 % 1009 / 1000.0, @[3, 9, 20])
  let turned = permuteDims(cube, @[2, 1, 0])
  let fromView = variance(turned, axis = 0)
  let fromCopy = variance(copy(turned), axis = 0)
  echo countNonzero(fromView != fromCopy), " of ", size(fromView), " differ"
  echo max(abs(fromView - fromCopy))

nbText: &"""
Both are right to fifteen digits, and one of them is NumPy's.

There was a second reason to do this. [Are smaller strides
faster?](../are-smaller-strides-faster/) had measured that adding two transposed arrays reads both
against the grain of the memory. An answer in the order of its arguments is read and written
straight through:

| `a.T + a.T`, ns an item | before | after | `a + a`, after | NumPy |
|---|---:|---:|---:|---:|
| side 1000 | {number(was, "add side 1000", "a.T + a.T")} | {number(now, "add side 1000", "a.T + a.T")} | {number(now, "add side 1000", "a + a")} | {number(theirs, "add side 1000", "a.T + a.T")} |
| side 1024 | {number(was, "add side 1024", "a.T + a.T")} | {number(now, "add side 1024", "a.T + a.T")} | {number(now, "add side 1024", "a + a")} | {number(theirs, "add side 1024", "a.T + a.T")} |
| side 2000 | {number(was, "add side 2000", "a.T + a.T")} | {number(now, "add side 2000", "a.T + a.T")} | {number(now, "add side 2000", "a + a")} | {number(theirs, "add side 2000", "a.T + a.T")} |

One machine, a C build with `-d:release`, the best of nine runs. How to run it again is in the
files below.
"""

nbNote("""
The referee has 1,347 new cases: 1,272 for the four functions and 75 for open ranges, read and
written. All are NumPy's bits, with no tolerance, on Nim 2, Nimony and JavaScript, on both
backends (the tape is not written to). The order in memory is checked apart: 500 random operations
on views, stretched, reversed and permuted, with NumPy's strides and the bits of a sum over each
answer. The formulas run against NumPy's values on the same three targets.

Not checked: how long an operation on two small arrays takes now that it looks at the order first.
""", nkDone, "What was checked")

nbText: """
## What this changes for nimarray

- Four functions of the standard are done: `var` (as `variance`), `std`, `argmax`, `argmin`.
- `standardize`, `predict-class` and `nearest-centre` are written without a detour for what was
  on this step's list. Three formulas still wait: for a write through a mask, a linear solve, and
  a median. Three more take a detour for want of a power, which is the step *The rest of the
  elementwise functions*.
- A new array lies in memory in the order of its arguments. A backend that wants NumPy's last
  bits has to do the same, and `tests/test_orders.nim` holds the CPU backend to it.
- *Faster loops* loses one item, the transposed sum, and gains one, a request for `argmax`.
- The user guide shows the open ranges, the variance and `argmax`, and says why `var` has
  another name.

## Sources

- The formulas and the list this step works from: [How array formulas are
  written](../how-array-formulas-are-written/).
- The Array API standard, [2025.12](https://data-apis.org/array-api/2025.12/), sections
  *Statistical functions* and *Searching functions*.
- NumPy 2.5.5, asked for every value here; the `order` argument in [its documentation of
  ufuncs](https://numpy.org/doc/stable/reference/ufuncs.html). The rule for arguments that
  disagree is not on that page: it was written here and checked against NumPy's strides.
- [Arraymancer](https://github.com/mratsim/Arraymancer/blob/544515d/src/arraymancer/tensor/aggregate.nim)
  at commit 544515d, for `variance`, `std` and `argmax`; decision 0027 read its brackets.
- Nim 2.4's `std/stats`, for `variance` and `varianceS`.
"""

nbSave
