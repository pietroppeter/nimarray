## devlog: 25 Dec 2026 AF perf.7 | Where a fit spends its time | A stopwatch inside a logistic regression, from a hundred rows to a hundred thousand. Two things were slow for no good reason and are fixed. What is left says what outside code would be worth, and where it would be worth nothing.
## kind: performance
import std/[strutils, strformat, json, math, os]
import nimib
import ../blocks
import data/where_a_fit_spends_its_time/pictures

nbInit
nb.usePost()
nb.builtWith("examples/scipy/special.nim", "The functions between scores and probabilities, with the two new ones.")
nb.builtWith("src/nimarray/plain.nim", "The small operations the loops are made of, with the version a browser gets.")

let measured = parseFile(docsDir / "devlog" / "data" / "where_a_fit_spends_its_time" / "measured.json")
const digits = "10 64 1797"

proc ms(program, which: string): float = measured["fits"][program][which][0].getFloat * 1000.0
proc steps(program, which: string): int = measured["fits"][program][which][1].getInt
proc show(x: float): string =
  ## Milliseconds for a reader.
  if x >= 99.5: $int(round(x))
  elif x >= 9.95: formatFloat(x, ffDecimal, 0).strip(chars = {'.'})
  elif x >= 0.995: formatFloat(x, ffDecimal, 1)
  else: formatFloat(x, ffDecimal, 2)
proc times(slow, fast: float): string = formatFloat(slow / fast, ffDecimal, 1)
proc percent(x: float): string = $int(round(x * 100.0)) & "%"

proc asked(program, which: string; keep: proc(part, what: string): bool): float =
  ## The nanoseconds of some of the requests of a fit.
  for r in measured["profile"][program][which]["asked"]:
    if keep(r[0].getStr, r[1].getStr): result += r[3].getFloat
proc whole(program, which: string): float =
  max(measured["profile"][program][which]["whole"].getFloat, asked(program, which, proc(part, what: string): bool = true))
proc share(program, which, name: string): float =
  asked(program, which, proc(part, what: string): bool = what == name and part == "loss") / whole(program, which)
proc isProduct(part, what: string): bool = what.startsWith("product")
proc isCurve(part, what: string): bool = part == "loss" and what in ["uExp", "uLog", "uLog1p", "bLogaddexp"]
proc products(program, which: string): float = asked(program, which, isProduct) / whole(program, which)
proc curves(program, which: string): float = asked(program, which, isCurve) / whole(program, which)
proc setup(program, which: string): float =
  asked(program, which, proc(part, what: string): bool = part == "setup") / whole(program, which)
proc perProduct(program, which: string): float =
  ## Nanoseconds for one multiplication and its addition.
  var items = 0.0
  for r in measured["profile"][program][which]["asked"]:
    if isProduct(r[0].getStr, r[1].getStr): items += r[4].getFloat
  asked(program, which, isProduct) / items
proc ns(x: float): string = formatFloat(x, ffDecimal, (if x < 0.995: 2 else: 1))
proc sorting(program, which: string): float =
  asked(program, which, proc(part, what: string): bool = part == "setup" and what in ["argsort", "sort"]) / whole(program, which)

proc between(text, first, last: string): string =
  ## The lines of a file from the one that has `first` to the one before `last`, without their common indent.
  let a = text.find(first)
  let start = text.rfind('\n', last = a) + 1
  text[start ..< text.find(last, a)].strip(leading = false).dedent
let inBrowser = readFile(docsDir.parentDir / "src" / "nimarray" / "plain.nim").between("template plain*(op: static", "proc plain*(op: BinaryOp; a, b: float32)")

proc lent(program, which, way: string): JsonNode = measured["borrowed"][program][which][way]
proc lentMs(program, which, way: string): float = lent(program, which, way)[0].getFloat * 1000.0

const
  plainWay = "ownProduct ownExp"
  bothWay = "openblas libmvec"
  all = ["2 20 100", "2 20 1000", "2 20 10000", "2 20 100000", "10 64 100", "10 64 1000", digits, "10 64 10000", "10 64 100000"]

proc name(which: string): string =
  let f = which.split
  let rows = case f[2]
    of "10000": "10,000"
    of "100000": "100,000"
    of "1000": "1,000"
    else: f[2]
  if which == digits: "the 1,797 digits" else: rows & " rows"

# the same steps everywhere, or the times would not be of the same work
for which in all:
  for program in ["c_before", "c_after", "js_before", "js_after"]:
    if measured["fits"][program].hasKey(which): doAssert steps(program, which) == steps("sklearn", which), which
  for way, r in measured["borrowed"]["c"][which]: doAssert r[1].getInt == steps("sklearn", which), which & way

nbText: """
Reading 1797 handwritten digits and learning to tell them apart takes our [logistic regression](../a-logistic-regression-like-scikit-learns/) a twentieth of a second on C. Where does it go?
We already knew that `exp`, the matrix product and `uniqueValues` are slower than NumPy's, each measured alone. A real program may hardly notice. So we put a stopwatch inside one.
"""

nbNote(&"""
- **On C the fit is about as fast as scikit-learn's.** The digits take {show(ms("c_after", digits))} ms, scikit-learn {show(ms("sklearn", digits))} on one thread. With two classes it is even, or ahead on few rows. With ten classes and
  100,000 rows scikit-learn is {times(ms("c_after", "10 64 100000"), ms("sklearn", "10 64 100000"))} times faster.
- **In JavaScript it became {times(ms("js_before", digits), ms("js_after", digits))} times faster.** The matrix product was waiting for function calls. A few lines of Nim fixed it.
- **The exponentials were computed twice.** Now once: the fit gains {percent(1.0 - ms("c_after", "10 64 10000") / ms("c_before", "10 64 10000"))} on C.
- **What is left is the matrix product,** {percent(products("c_after", digits))} of the time on the digits, **then `exp`.** `uniqueValues` does not matter.
- **Borrowing would help on C and not in a browser.** NumPy's product and a faster `exp` make the digits {times(lentMs("c", digits, plainWay), lentMs("c", digits, bothWay))} times faster on C. In JavaScript a product in WebAssembly brought nothing.
""", nkDone, "What was found")

nbText: """
## Two kinds of fit, four sizes

The rows are random, made from a seed, with noise so that no line parts the classes. One set has 20 columns and two classes, the other 64 columns and ten classes: the shape of the digits, which are there too. nimarray draws
[the same random numbers as NumPy](../the-same-random-numbers/), so scikit-learn learns from the very same rows. It takes the same number of steps in every one of these fits, so the times are of the same work.
"""

block:
  var t = "| | steps | nimarray, C | scikit-learn | nimarray, JavaScript |\n|---|--:|--:|--:|--:|\n"
  for which in all:
    if which == all[0]: t.add "| **Two classes, 20 columns** | | | | |\n"
    if which == all[4]: t.add "| **Ten classes, 64 columns** | | | | |\n"
    let js = if measured["fits"]["js_before"].hasKey(which): show(ms("js_before", which)) & " → " else: ""
    t.add &"| {name(which)} | {steps(\"c_after\", which)} | {show(ms(\"c_before\", which))} → **{show(ms(\"c_after\", which))}** | {show(ms(\"sklearn\", which))} | {js}**{show(ms(\"js_after\", which))}** |\n"
  nbText: t

nbText: &"""
Milliseconds for a whole fit. Before the arrow is version 0.1.0, after it is this step.

On a hundred rows scikit-learn is the slower one: it checks its input with care, and that takes a millisecond whatever the size. From a thousand rows on, the loops decide.

scikit-learn ran on one thread here, as nimarray does. Left to choose, it uses all four cores, and on this machine that made it slower: {show(ms("sklearn_threads", "10 64 100000"))} ms for the last row, and {show(ms("sklearn_threads", digits))} for the digits. This is a virtual
machine that shares its cores, so do not read a rule in it.

## A backend with a stopwatch

A program can [bring a backend of its own](../../backends/) when it is built. The one we wrote for this computes nothing. It passes each request to the CPU backend, and notes how long the answer took:

```nim
proc unary*(op: UnaryOp; a: WatchArray): WatchArray =
  timed $op, items(result): result = after(unary(op, a.inner))
```

The regression does not change. Its rows are put on the backend `watch`, and at the end there is a list: this request, so many calls, so many nanoseconds. It works the same on C and in JavaScript, and it can time any program written with nimarray.
"""

proc fitOf(program, which: string): Fit =
  let (p, c) = (products(program, which), curves(program, which))
  let loss = asked(program, which, proc(part, what: string): bool = part == "loss") / whole(program, which)
  let classes = if which.startsWith("2"): "2 classes, " else: "10 classes, "
  Fit(name: (if which == digits: name(which) else: classes & name(which)), time: show(whole(program, which) / 1e6) & " ms",
      shares: [p, c, loss - p - c, 1.0 - loss])

nbSvg(sharesPicture(@[
  ("On C", @[fitOf("c_after", "2 20 100"), fitOf("c_after", "2 20 10000"), fitOf("c_after", "2 20 100000"),
             fitOf("c_after", "10 64 100"), fitOf("c_after", digits), fitOf("c_after", "10 64 100000")]),
  ("In JavaScript, version 0.1.0", @[fitOf("js_before", digits)]),
  ("In JavaScript, now", @[fitOf("js_after", digits)])]),
  "**Every bar is one whole fit; its colours are where the time went.** The more rows and classes, the more of it is the matrix product. On a hundred rows much of it is outside the loss, in the optimiser and between the loops.")

nbHowMade """
1. Each bar is the sum of the requests of one fit, in four groups, over the time of the whole fit. The time that no request accounts for is in the last group.
2. The whole is timed without the stopwatch, and the two take turns. The fastest run of each counts.

""" & codeOf("pictures.nim", "sharesPicture")

nbText: &"""
Each step of a fit has two matrix products. `X ∙ coef.T` gives a score for every row and class. `off.T ∙ X` carries the errors back to the coefficients. Between them come the exponentials that turn scores into probabilities.

**`uniqueValues` is not felt.** It sorts the classes once per fit, and all sorting is {percent(sorting("c_after", "2 20 100000"))} of the time in the worst case, two classes and 100,000 rows. With ten classes it does not reach one part in a hundred.

**Nor are the copied lists** that took [a fifth of the time](../many-searches-at-once/) of another program in JavaScript. A regression picks nothing with a mask while it learns.

## In a browser: eight calls in a loop

In JavaScript the product took {percent(products("js_before", digits))} of the fit, {ns(perProduct("js_before", digits))} ns for each multiplication. C needs {ns(perProduct("c_before", digits))}. A browser is slower, but not that much slower.

A loop of the library is written once for all dtypes, so `v + a * b` is written `plain(bAdd, v, plain(bMultiply, a, b))`. `plain` is a procedure of a few lines. A C compiler puts those lines in the loop, and the call disappears. A JavaScript
engine does it too, but it has a limit on how much it will put in one function. The inner loop of the product has eight of these calls, and they went over it.

We checked by raising that limit. The *old* program, on the thousand rows with ten classes, went from {show(whole("js_before", "10 64 1000") / 1e6)} ms to {show(whole("js_before_told", "10 64 1000") / 1e6)} with nothing else changed. But nobody can set an option in a reader's browser. So Nim now writes the
operation in the loop itself, for `float64`:

```nim
{inBrowser}
```

The operation is known when the program is built, so each `when` leaves one line. A multiplication now takes {ns(perProduct("js_after", digits))} ns, and the digits {show(ms("js_after", digits))} ms where they took {show(ms("js_before", digits))}. Sums gained too. Not one value changed.

## The same exponentials, twice

The loss needs `logsumexp` of the scores, and the slope needs `softmax`. Each is one clear line, and each begins with `exp(x - top)`: the same numbers, computed twice in a row. The version for two classes did the same with `logaddexp` and `expit`. Now there is a function for each pair:
{codeOf("examples/scipy/special.nim", "logsumexpAndSoftmax", "logaddexpAndExpit")}
scikit-learn also computes the two together, in one loop. The nine fits kept from it still take its steps, and the coefficients now agree a little better than before.

This one was in our example and not in the library. A backend that records, and sees both lines before it computes, could notice it by itself.

## What borrowing would bring

The next phase has to decide [what to borrow](../../roadmap/) for linear algebra: it would be the first outside code the library depends on. The answer is Pietro's. Here is what this program says.

The stopwatch can also send a request elsewhere. We tried these, without copying numbers on C:

- **OpenBLAS**, the product inside NumPy, from the same file NumPy uses.
- **Arraymancer's product**, written in Nim.
- **An `exp` that takes four numbers at a time**, from `libmvec`, which comes with the C library of Linux.
- **An `exp` of ours**, a short loop of plain Nim that the C compiler can turn into instructions for two or four numbers.

These fits were timed again, with the stopwatch on, so the first line differs a little from the table above.
"""

block:
  const ways = [("as it is", plainWay), ("OpenBLAS", "openblas ownExp"), ("Arraymancer's product", "arraymancer ownExp"), ("`exp` of ours", "ownProduct plainNimExp"),
                ("`exp` of libmvec", "ownProduct libmvec"), ("OpenBLAS and libmvec", bothWay)]
  const shown = ["2 20 100000", "10 64 100", digits, "10 64 100000"]
  var t = "| On C, ms | 2 classes, 100,000 | 10 classes, 100 | the digits | 10 classes, 100,000 |\n|---|--:|--:|--:|--:|\n"
  for (label, way) in ways:
    t.add "| " & label
    for which in shown: t.add " | " & show(lentMs("c", which, way))
    t.add " |\n"
  t.add "| *scikit-learn*"
  for which in shown: t.add " | " & show(ms("sklearn", which))
  nbText: t & " |\n"

let thin = lent("c", "10 64 10000", plainWay)[2].getFloat / lent("c", "10 64 10000", "openblas ownExp")[2].getFloat

nbText: &"""
**With ten classes, both together catch up with scikit-learn or pass it.** OpenBLAS alone gives {times(lentMs("c", digits, plainWay), lentMs("c", digits, "openblas ownExp"))} times on the digits and {times(lentMs("c", "10 64 100000", plainWay), lentMs("c", "10 64 100000", "openblas ownExp"))} on 100,000 rows.

**The product gains less than its reputation.** On two square tables with a side of 400 OpenBLAS is [15 times faster](../every-loop-over-plain-rows/) than our loops. Here one table is long and the other thin, 64 by 10, and it is {formatFloat(thin, ffDecimal, 1)} times faster. Many
models look like this one. A decomposition of a large square table does not, and this fit says nothing about it.

**With two classes there is nothing to gain.** The thin table is a single column. OpenBLAS was no faster at 100,000 rows, and Arraymancer's product took {times(lent("c", "2 20 100000", "arraymancer ownExp")[2].getFloat, lent("c", "2 20 100000", plainWay)[2].getFloat)} times longer. Both were asked for a product of two tables; BLAS has another
function for a table and a column, which we did not try. Whatever is borrowed, small and thin products should stay ours.

**`exp` is a smaller decision than BLAS.** `libmvec` gives {times(lentMs("c", digits, plainWay), lentMs("c", digits, "ownProduct libmvec"))} times on the digits, but only on Linux. Ours needs nothing. It made `exp` itself {times(lent("c", digits, plainWay)[3].getFloat, lent("c", digits, "ownProduct plainNimExp")[3].getFloat)} times faster, and
{times(lent("v3", digits, plainWay)[3].getFloat, lent("v3", digits, "ownProduct plainNimExp")[3].getFloat)} times when the C compiler may use the instructions of processors since 2013 (`-march=x86-64-v3`). That option alone, with no other change, did little for the fit: {show(lentMs("c", digits, plainWay))} ms became {show(lentMs("v3", digits, plainWay))}.

Neither gives the last digit of today's `exp` every time. On two million numbers ours was never more than {measured["ulps"]["ours"]["largest"]} unit in the last place away from the C library's, and `libmvec` up to {measured["ulps"]["libmvec"]["largest"]}. The referee allows `exp` two.

A borrowed product adds in another order, so its last digits differ too. Over the {steps("c_after", digits)} steps of the digits the coefficients moved by at most {lent("c", digits, "openblas ownExp")[4].getStr.replace("e-0", "e-")}, whatever we borrowed, and by far less in the other fits. The steps were the same in every one.

### In JavaScript

We compiled a product and an `exp` to WebAssembly, two numbers at a time, in a file of two kilobytes. An array of nimarray lives in JavaScript's memory and WebAssembly has its own, so the numbers are copied there and back, and the times include it.
"""

block:
  const ways = [("as it is, after the fix", plainWay), ("product in WebAssembly", "wasmProduct ownExp"), ("product and `exp` in WebAssembly", "wasmProduct wasmExp")]
  const shown = ["2 20 10000", "10 64 1000", digits, "10 64 10000"]
  var t = "| In JavaScript, ms | 2 classes, 10,000 | 10 classes, 1,000 | the digits | 10 classes, 10,000 |\n|---|--:|--:|--:|--:|\n"
  for (label, way) in ways:
    t.add "| " & label
    for which in shown: t.add " | " & show(lentMs("js", which, way))
    t.add " |\n"
  nbText: t

nbText: """
In a first try, before the fix, the product in WebAssembly made a fit on 1,000 rows more than three times faster, and we would have proposed it. After the fix plain Nim is as fast, and faster with two classes. `exp` is slower there, because copying costs more than it saves.

It could still pay if arrays lived in WebAssembly's memory from the start. That is a backend, not a borrowed function.
"""

nbNote(&"""
The step [What to borrow](../../roadmap/) opens with this list, and ends with a few questions for Pietro. In short:

1. **A matrix product on C** takes {percent(1.0 - lentMs("c", "10 64 100", "openblas ownExp") / lentMs("c", "10 64 100", plainWay))} to {percent(1.0 - lentMs("c", "10 64 100000", "openblas ownExp") / lentMs("c", "10 64 100000", plainWay))} off a fit with ten classes, and nothing off one with two.
2. **A faster `exp` on C** takes {percent(1.0 - lentMs("c", digits, "ownProduct libmvec") / lentMs("c", digits, plainWay))} to {percent(1.0 - lentMs("c", "10 64 100000", "ownProduct libmvec") / lentMs("c", "10 64 100000", plainWay))} off the two largest, and need not be borrowed: a loop in plain Nim gives about half of that, within a unit in the last place.
3. **In a browser, nothing**, for this program.
4. **Not measured here**: decompositions (SVD, eigenvalues), which other models of scikit-learn stand on. They may matter more than all of this.
""", nkQuestion, "For the decision on borrowing")

let shortMax = share("c_after", digits, "rMax")

nbText: &"""
## What else the stopwatch saw

- **The largest of a short row is slow on C.** `max(z, axis = 1)` over rows of ten is {percent(shortMax)} of the digits' fit, though it only compares numbers. It is ours to fix, and is now on the [roadmap](../../roadmap/).
- **On a hundred rows with two classes, the optimiser and the way to each loop are most of the fit.** Its arrays have 21 numbers. [The price of a small array](../the-price-of-a-small-array/) is what one pays there.
- **`float32` and whole numbers in JavaScript** still go through the calls. Their products were not measured here.

## What was checked, and what was not

- All the tests, on Nim, on Nimony and in JavaScript, after both changes, also with a backend from outside.
- Each time is the fastest of up to twenty runs in each of two passes, on one virtual machine. Times on another will differ; the ratios should move less.
- JavaScript is Node 22, the engine of Chrome. Firefox and Safari have other limits, and were not tried.
- Nimony was not timed.
- All the rows were `float64` and full. scikit-learn also takes sparse rows, where the product is another function.

## What this changes for nimarray

- `src/nimarray/plain.nim`: in JavaScript the operations on `float64` are written into the loops.
- `examples/scipy/special.nim` has `logsumexpAndSoftmax` and `logaddexpAndExpit`, and the regression uses them.
- The backend with a stopwatch, to time the next program: [`watch.nim`]({repoUrl}/blob/main/docs/devlog/data/where_a_fit_spends_its_time/watch.nim).
- The step *What to borrow* on the [roadmap](../../roadmap/) has the list.

## Sources

- scikit-learn 1.10.0, [`_logistic.py`](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/linear_model/_logistic.py) and its
  [losses](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/sklearn/_loss/_loss.pyx.tp), which compute loss and gradient in one loop.
- [OpenBLAS](https://github.com/OpenMathLib/OpenBLAS), as it comes inside NumPy 2.5.5, and [Arraymancer](https://github.com/mratsim/Arraymancer)'s matrix product.
- [libmvec](https://sourceware.org/glibc/wiki/libmvec), the vector functions of the GNU C library.
- V8's limit is the option [`max_inlined_bytecode_size_cumulative`](https://github.com/v8/v8/blob/main/src/flags/flag-definitions.h). `node --v8-options` lists it.
- The digits: E. Alpaydin and C. Kaynak, [*Optical Recognition of Handwritten Digits*](https://archive.ics.uci.edu/dataset/80/optical+recognition+of+handwritten+digits), 1998, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
"""

nbSave
