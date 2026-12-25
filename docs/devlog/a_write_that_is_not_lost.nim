## devlog: 25 Dec 2026 G build.13 | A write that is not lost | Masks, lists of positions and the ellipsis are between nimarray's brackets; and `a[mask] += 1`, which plain Nim would throw away without a word, changes the array.
## kind: build
import std/[strutils, strformat, tables, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks
import nimarray, nimarray/draw

nbInit
nb.usePost()
nb.builtWith("src/nimarray/brackets.nim", "The brackets, whole: what an index is, how it is read and how it is written.")
nb.builtWith("src/nimarray/compat/inplace.nim", "The operators in place, for the two compilers.")
nb.builtWith("src/nimarray/compat/leftside.nim", "How the macro reads the left side of a write, on Nim 2.")
nb.builtWith("src/nimarray/compat/plugins", "The plugins that do the same on Nimony (and the one of the brackets).")
nb.builtWith("tests/test_indexing.nim", "What the referee cannot check: copies, refusals, and that no write is lost.")

let root = docsDir.parentDir
let dataDir = docsDir / "devlog" / "data" / "a_write_that_is_not_lost"

proc source(path, first, last: string): string =
  ## The lines of a source file from the one that starts with `first` up to the one before the
  ## next that starts with `last`, as a fence.
  var on = false
  for line in readFile(root / path).splitLines:
    if on and line.startsWith(last): break
    if line.startsWith(first): on = true
    if on: result.add line & "\n"
  doAssert result.len > 0, "nothing in " & path & " starts with " & first
  result = "```nim\n" & result.strip(leading = false).dedent & "\n```\n"

# the timings: the best of the two runs, in nanoseconds
var best: Table[string, float]
for line in readFile(dataDir / "timings.tsv").splitLines:
  let f = line.split('\t')
  if f.len == 4:
    let key = f[0] & " " & f[2]
    best[key] = min(best.getOrDefault(key, 1e18), parseFloat(f[3]))
proc item1e6(who, what: string): string = formatFloat(best[who & " " & what] / 1e6, ffDecimal, 1)
proc small(who, what: string): string = $int(best[who & " " & what])

# the referee, that day
var cases, tapeCases, casesBefore = ""
for line in readFile(dataDir / "referee.txt").splitLines:
  if line.startsWith("# Before the step"): casesBefore = line.split(' ')[^2]
  if line.startsWith("conformance cpu:"): cases = line.split(", ")[1].split(' ')[0]
  if line.startsWith("conformance tape:"): tapeCases = line.split(", ")[1].split(' ')[0]
let newCases = parseInt(cases) - parseInt(casesBefore)
let slower = int(best["after big[k]"] / best["numpy big[k]"] + 0.5)

nbText: &"""
An array can now stand between the brackets of another: a mask of bools, or a list of positions.
The research post [An array between the brackets](../indexing-with-masks/) said what each should
mean, and this step builds it. It also builds the ellipsis, `…`.

## The findings, first

- **`a[mask] += 1` changes `a`**, on Nim 2, on Nimony and on JavaScript. What a mask reads is a copy, so
  in plain Nim the 1 would be added to the copy and lost. `+=` now looks at how its left side is
  written, and writes the part back.
- **What cannot be written back is an error.** `a[mask][0] = 1` runs in NumPy and changes nothing. Here
  it fails, with a message.
- **A backend that only records takes masks too.** `a[a < 0] = 0` becomes a choice for every item, and the
  recording goes on. That needed one new rule: a part read before the write cannot be used after it.
- The referee has {newCases} new cases, {cases} in all. The CPU backend gives NumPy's values on every one, and the
  tape on the {tapeCases} it can answer: it takes no write at a place, but for one value through a mask.
- **It is not fast yet.** Reading a million numbers through a mask takes {slower} times what NumPy takes.

## What you can type now
"""

nbCode:
  let z = asarray(@[1.5, -2.0, 3.0, -0.5])
  echo z[z > 0]             # a mask: the items where it is true
  echo z[@[3, 0]]           # positions, in any order
  z[z < 0] = 0              # one value for every true
  echo z
  z[@[0, 2]] += 100         # an update through positions
  echo z

nbText: """
In a table each array speaks of its own axis. Two lists can go **in pairs**, the first of
one with the first of the other, or make a **block**, every row with every column. Each has its name.
"""

nbCode:
  let t = reshape(arange(12), @[3, 4])
  let rows = asarray(@[0, 1, 2])
  let cols = asarray(@[3, 0, 1])
  echo t.pointsAt(rows, cols)     # the items (0, 3), (1, 0) and (2, 1)
  echo t.blockAt(@[2, 0], @[3, 0])  # rows 2 and 0, then their columns 3 and 0
  echo t[…, 0]                    # every axis not named, then the first item

var picked: seq[int]
for k in 0 ..< 3: picked.add toInt(t.pointsAt(rows, cols)[k])   # in `arange` the items are their own places
nbFigure "The three items that `t.pointsAt(rows, cols)` reads are marked: one in each row, not a block.":
  draw(t, mark = picked)

nbText: """
Twenty formulas of scikit-learn and SciPy that waited for this are now in `formulas/`, with NumPy's
values. This one adapts the size of each step of a descent, in scikit-learn's `t-SNE`:
""" & source("formulas/formulas.nim", "proc stepGains", "# formula:")

nbText: """
## The trap, and the way out

In Python `a[m] += 1` is three things: read `a[m]`, add 1, write it back through the brackets. The
language does that. In Nim `+=` is a procedure like any other. It is handed whatever the
brackets gave, and does not know where it came from.

For `a[1, _]` that is enough. The brackets give a **view**, which shares the numbers of `a`, so a
change to it is a change to `a`. What a mask picks lies anywhere in memory, and no view can
describe it, so it is a **copy**. The procedure would change the copy, and then nobody would hold it.

The way out is to look at the program's text while it is compiled. `+=` has to see that its
left side is a pair of brackets, and which array and indices are in it:
"""

nbMermaid("""flowchart TD
  A["left += x"] --> B{"is left written with brackets?"}
  B -- "no" --> C["change left"]
  B -- "yes: a[i]" --> D{"is there an array in i?"}
  D -- "no" --> E["change the view a[i]"]
  D -- "yes" --> F["read a[i], add x, write it back"]
""", "The first question is answered when the program is compiled, the second when it runs.")

nbText: """
On Nim 2 that is a macro. It gets the left side after the compiler has given it types, when
`a[m]` has become the call `index(a, [toIndex(m)])`:
""" & source("src/nimarray/compat/inplace.nim", "  macro updating", "  template `+=`")

nbText: """
Every operator is a template of one line that calls it: `updating(x1, x2, bAdd)`. Its
arguments are `typed`, so it runs once the compiler knows what everything is: before that, `a[m]` could be
an item of a `seq`.

What it calls is a plain procedure. It answers the second question, and does what
Python does. The mask is worked out once, and the part is read once and written once:
""" & source("src/nimarray/operators.nim", "  if not picksItems(indices): inPlace(op, index(a, indices), x2)", "proc updatePart")

nbText: """
The middle line is for a backend that records, and comes below.

### The same on Nimony

At our pin a macro on Nimony is not safe in a library (the page [Nim 2 and Nimony](../../two-compilers/)
says why), so there it is a **plugin**: a small program that the compiler runs, which gets a
piece of the program and gives back another. The research had only seen that a plugin can tell the
brackets. That it could rewrite them was the open question, so it was tried first. It can:
""" & source("src/nimarray/compat/plugins/update.nim", "proc transform", "saveTree")

nbText: """
Two things had to be found out. A plugin called from inside a template runs too early,
before there is a left side to look at, so the plugin has to be the operator itself. And a plugin is
not told the name it was called by, so `+=` and `-=` look alike to it. A parameter that nobody
writes tells them apart:

```nim
template `+=`*(x1: Array; x2: Array; op: BinaryOp = bAdd): untyped {.plugin: "plugins/update".}
template `-=`*(x1: Array; x2: Array; op: BinaryOp = bSubtract): untyped {.plugin: "plugins/update".}
```

## The writes that cannot be saved

`a[m][0] = 1` has two pairs of brackets. The second writes into what the first gave, a copy. NumPy
runs it, and nothing happens. It is a well known surprise there. Here every array on the way to a write
goes through a check, put there by the same macro:
""" & source("src/nimarray/brackets.nim", "  if picksItems(indices):", "# ---- Writing")

nbCode:
  let a = arange(6)
  echo refuses((a[a > 3][0] = 1))        # a write into a copy
  echo refuses(reshape(a[@[0, 1]], @[2, 1]) += 1)
  a[0 .. 3][@[0, 1]] = 9                 # a view first, then positions: a's own numbers
  a[a > 8] += 1
  echo a

nbText: """
The macro looks through the library's functions that give a view, such as `reshape` and `.T`. It
cannot look inside a procedure of your own:
"""

nbCode:
  proc same(x: Array): Array = x
  same(a[a > 9]) += 1                    # a copy, handed on by a procedure: lost
  echo a

nbNote("""
This is the hole that is left. Python does not have it, since it allows no call on the left of `+=`. A name
is another matter: after `let few = a[a > 9]`, `few += 1` changes `few` alone, as in NumPy, because `few` is an
array of its own.
""", nkWarning, "What is not caught")

nbText: """
## Where the items are

Reading is `take`, which the library had: the items at a list of positions, along one axis. So every
array between the brackets is turned into one list of positions:
""" & source("src/nimarray/brackets.nim", "proc places", "proc read")

nbText: """
- **A mask** becomes the places where it is true. Counting them needs the numbers.
- **One list** is already what `take` wants.
- **Lists in pairs** pick from several axes. Those axes are read as one, long axis, and each pair
  becomes one position on it: row times the number of columns, plus column. The `take` from `arange(n)` looks odd.
  It turns -1 into the last position, and refuses a position out of its own axis, which the
  sum alone would let through as a wrong item of another row.

Writing at positions had no request, so there is a new one, `scatter`, the opposite of `take`. One
value through a mask needs no list at all. It has a request of its own, `writeWhere`, and the
reason is the next section.

## On a backend that records

The tape writes down each operation and computes later. It has no memory to write into. But
`a[mask] = 0` can be said without a write: from now on, `a` is `where(mask, 0, a)`. The shape does
not depend on the numbers, so nothing has to run:
"""

nbCode:
  let r = asarray(@[1.0, -2.0, 3.0], backend = bkTape)
  let sameArray = r
  r[r < 0] = 0
  r[r > 0] *= 2
  echo sameArray                         # every name of the array sees it
  echo refuses((r[@[0]] = 1.0))          # positions are not written on the tape

nbText: """
`r[r > 0] *= 2` is the middle line of `updatePart`: double everything, then choose.

One thing went wrong while building it. On the CPU backend a part of an array is a view, so it sees a later
write. On the tape a part was recorded before the write, and showed the old numbers: one program, two
answers. The tape now counts the writes, and an array remembers how many there were when it was read:
""" & source("src/nimarray/backends/tape.nim", "proc refuseStale", "proc leafStep")

nbCode:
  let first = r[0 .. 1]
  r[r > 5] = 0
  echo fails(first + 1), " ", r[0 .. 1]  # the old part fails; read again, it is right

nbText: &"""
Reading through a mask, `r[r > 0]`, does need the numbers: its length is how many are true. The tape
runs what it has, counts, and goes on recording, as `nonzero` already did.

## How long it takes

A million `float64` on C, in milliseconds, the best of two runs of seven rounds each:

| | nimarray | NumPy |
|---|---:|---:|
| `big < 0`, the mask alone | {item1e6("after", "mask, 1e6")} | {item1e6("numpy", "mask, 1e6")} |
| `big[k]` | {item1e6("after", "big[k]")} | {item1e6("numpy", "big[k]")} |
| `where(k, 0, big)` | {item1e6("after", "where(k, 0, big)")} | {item1e6("numpy", "where(k, 0, big)")} |
| `w[k] = 0` | {item1e6("after", "w[k] = 0")} | {item1e6("numpy", "w[k] = 0")} |
| `w[k] += 1` | {item1e6("after", "w[k] += 1")} | {item1e6("numpy", "w[k] += 1")} |
| `big[p]`, a million positions in random order | {item1e6("after", "big[p]")} | {item1e6("numpy", "big[p]")} |
| `w[p] = big` | {item1e6("after", "w[p] = big")} | {item1e6("numpy", "w[p] = big")} |

One value through a mask comes closest to NumPy, because `writeWhere` is one walk. What has to count is
slow: the mask is read out of its backend, made into positions, and only then used. `w[k] += 1` does that
twice. The numbers are in the step *Faster loops*, on the [Roadmap](../../roadmap/).

The brackets that were there before cost about the same: `m[1, 2]` takes {small("after", "m[1, 2]")} ns, {small("before", "m[1, 2]")} before
this step, and `m[1, _] = 3` takes {small("after", "m[1, _] = 3")}, {small("before", "m[1, _] = 3")} before. The machine is shared, and one run differed
from the next by more than half on some lines.
"""

nbNote("""
These were settled while you were away, as the research proposed. Each is in one or two procedures of
`brackets.nim`, so a different answer is a small change.

1. **Two lists of positions go in pairs**, as in NumPy: `t[rows, cols]`. The other way is a block, as in
   Julia and R. It would live in `places` and `read`. A line copied from NumPy would then give another answer.
2. **Reading through a mask on the tape computes, and goes on.** The other way is to refuse, as JAX does
   under `jit`. It is one line in `places`.
3. **The ellipsis is `…`**, one character, or `ellipsis` in letters. Only the two names would change.

And the rule of this step: **a write changes the array or fails**
([decision 0053](../../decisions/)). The other way is NumPy's silence on `a[mask][0] = 1`.

**Pietro's answer**, 25 December 2026: yes to the rule. On the first choice, neither: he expected a block, and was puzzled that the standard picked
pairs. Two lists between the brackets now fail, and each meaning has a name, `t.pointsAt(rows, cols)` and `t.blockAt(rows, cols)`: "where there was little
clarity we go with more clarity. We can always allow the bracket notation later." Nothing against the other two. It is [decision 0048](../../decisions/), and the code
of this page is written the new way.
""", nkQuestion, "For Pietro: three choices and a rule")

nbText: """
## What was checked, and what was not

- The referee compares reading and writing with NumPy's values, on both backends and on the three targets:
  masks of one axis and of several, positions with repeats and negative ones, pairs, blocks and
  empty ones.
- A test of its own holds the rest: that no write is lost with the array in a field, in a view, in
  parentheses, behind a template or in a generic; that the mask is worked out once; that a
  refused write leaves the array as it was. It runs also with a backend that lives outside the library.
- What NumPy allows and nimarray refuses is on purpose: `x[rows, _, cols]`, where NumPy puts the new axis
  first, and a mask beside another array.
- The timings are from C. JavaScript was not timed.

## What this changes for nimarray

- `a[mask]`, `a[positions]` and `…` are in the [User guide](../../guide/#a-mask-or-a-list-of-positions), with the
  reasons in its section on the syntax. The rows for the brackets are *done* on the [Coverage map](../../coverage/).
- `capabilities` now says that boolean indexing is there.
- A backend has two more requests, `writeWhere` and `scatter`, and one more capability ([Backends](../../backends/)).
- A new function that can return a view goes on two lists, one for each compiler: a rule in
  [AGENTS.md](../../agents/).
- The side quest on missing values can start.

## Sources

- [An array between the brackets](../indexing-with-masks/), the research, with what thirteen libraries do.
- NumPy's user guide on [indexing](https://numpy.org/doc/stable/user/basics.indexing.html), which says that what an array
  picks is a copy, and shows that a position named twice is updated once.
- The Array API standard on [indexing](https://data-apis.org/array-api/latest/API_specification/indexing.html).
- [NEP 21](https://numpy.org/neps/nep-0021-advanced-indexing.html), on the shapes that surprise.
- The formula above is from scikit-learn's [`_t_sne.py`](https://github.com/scikit-learn/scikit-learn/blob/main/sklearn/manifold/_t_sne.py).
- NumPy's values and times are from NumPy itself; the scripts are in the footer.
"""

nbSave
