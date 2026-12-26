## devlog: 26 Dec 2026 09:39 perf.16 | Whole numbers in a browser | Three words to a JavaScript engine, and the eigenvectors of a table take a bit more than half the time. On C, what we tried did not pay, and this says how we know.
## kind: performance
import std/[strformat, strutils, tables]
import nimib
import ../blocks

nbInit
nb.usePost()
nb.builtWith("src/narry/compat/rows.nim", "where asPlace is, beside what else a row of numbers is on each target")

const here = docsDir / "devlog" / "data" / "whole_numbers_in_a_browser"
var best: Table[string, float]
proc read(name: string) =
  ## Every file is lines of words and a time at the end: the best of the runs is kept.
  for l in readFile(here / name).splitLines:
    let at = l.rfind('|')
    if at > 0:
      let key = name & "|" & l[0 ..< at]
      best[key] = min(best.getOrDefault(key, Inf), parseFloat(l[at + 1 .. ^1]))
for name in ["timings.txt", "mirrors.txt", "turns.txt"]: read(name)
proc ms(x: float): string = (if x >= 10: wholeNumber(x) else: formatFloat(x, ffDecimal, 1))
proc took(target, way, f: string): float = best["timings.txt|" & target & "|" & way & "|" & f & "|200"]
proc gone(f: string): string = wholeNumber(100 * (1 - took("js", "after", f) / took("js", "before", f)))
proc row(f, what: string): string =
  "| `" & f & "` | " & what & " | " & ms(took("js", "before", f)) & " | " & ms(took("js", "after", f)) & " | " & ms(took("c", "after", f)) & " |\n"
proc mirror(way, what: string): float = best["mirrors.txt|" & way & "|" & what]
proc mirrorRow(what: string): string =
  let (b, a) = (mirror("before", what), mirror("after", what))
  "| `" & what & "` | " & ms(b / 1000) & " | " & ms(a / 1000) & " | " & formatFloat(b / a, ffDecimal, 2) & " |\n"
proc turning(who, way: string): string = formatFloat(best["turns.txt|" & who & "|200|" & way], ffDecimal, 2)
var stages: Table[string, seq[string]]
for l in readFile(here / "stages.txt").splitLines:
  let p = l.split('|')
  if p.len == 6: stages[p[0] & p[1] & p[2]] = p[3 .. 5]
proc stage(which: string; k: int): string = ms(parseFloat(stages[which][k]))

nbNote(&"""
- **In a browser, `eigh` of 200 rows takes {ms(took("js", "after", "eigh"))} ms where it took {ms(took("js", "before", "eigh"))}, and `svd` {ms(took("js", "after", "svd"))} where it took {ms(took("js", "before", "svd"))}.** `eig` and the functions that give only the values take about a fifth less.
- **The engine had taken the places in a table for numbers with a fraction**, and turned each back into a place, for every number of every loop. Now it is told once, before a loop starts, that they are whole.
- **On C we tried the two classic ways to go faster and kept neither.** The first helps `qr` alone, from about 200 rows; the second is faster with one compiler and slower with the other.
- **Every bit of every answer is as before.**
""", nkDone, "What we found")

nbText: &"""
This is the last step on speed of the phase about linear algebra. Its first plan was to borrow fast code from others. Since then we decided to borrow nothing for speed ([decision 0093](../../decisions/#0093-nothing-is-borrowed-for-speed-yet)): an answer three to five times
slower than NumPy's, from a library that needs nothing else installed, is what we want, and someone who needs more can use a stronger backend. So this step asked only what our own code still wastes.

Times are milliseconds, the best of many calls, on one thread.

## The words, first

Three functions come back in this post. Each takes a table apart into simpler ones.

- **`qr`** writes a table as a product of a rotation (`Q`) and a table with nothing below its diagonal (`R`). It is how a line is fitted to points.
- **`eigh`** finds the *eigenvectors* of a symmetric table: the directions that the table only stretches, and does not turn. How much it stretches each is its *eigenvalue*.
- **`svd`** does something like it for any table: the directions that matter most in it, in order. A PCA is an `svd`.

They are built from two moves. A **mirror** reflects the whole table so that a column gets zeros where we want them. A **turn** rotates two rows by an angle, and makes one number zero. `qr` is all mirrors. `eigh` and `svd` use mirrors
until the table has numbers only on its diagonal and beside it, and then thousands of small turns make those beside it vanish.

## Where the time went, in a browser

We put a clock on the three pieces of `eigh`, for a table of 200 rows, in JavaScript:

| Piece | Before | Now |
|---|---:|---:|
| Mirrors, on the table | {stage("beforeeigh200", 0)} | {stage("aftereigh200", 0)} |
| The same mirrors, on the eigenvectors | {stage("beforeeigh200", 1)} | {stage("aftereigh200", 1)} |
| Turns | {stage("beforeeigh200", 2)} | {stage("aftereigh200", 2)} |

The turns were the slow part, and a turn is a very small loop. This is all of it, as it is now. `a` is a row of floats that holds a whole table, `xo` and `yo` are the places where the two rows start, and `n` is how long they are:

```nim
proc turn(a: Row[float]; xo, yo, n: int; c, s: float) {{.inline.}} =
  ## Turns two rows towards each other: x = c x + s y, y = c y - s x.
  let xo = asPlace(xo)
  let yo = asPlace(yo)
  let n = asPlace(n)
  var k = 0
  while k < n:
    let x = a[xo + k]
    let y = a[yo + k]
    a[xo + k] = c * x + s * y
    a[yo + k] = c * y - s * x
    k = k + 1
```

The three lines with `asPlace` are what is new.

## One kind of number, and an engine that guesses

JavaScript has one kind of number, a float of 64 bits. `200` and `2.5` are the same kind of thing. But `a[2.5]` makes no sense, and a processor finds a place in memory with a whole number, not with a float. So an engine (V8 here, the one in
Chrome and in Node) looks at the numbers that pass by, and when they have all been small whole numbers it writes machine code for whole numbers. V8 calls them *Smi*, for *small integer*.

If a float then arrives where only whole numbers had been, that code is thrown away and written again, more carefully. V8 can print each time it happens:

```sh
$ node --trace-deopt bench.js eigh 200
[bailout (kind: deopt-eager, reason: not a Smi): begin. deoptimizing <JSFunction turn ...
```

The float was `200.0`: a whole number that the engine happened to keep in the form of a float. V8's engineers tell [how that comes about](https://v8.dev/blog/react-cliff): once a field of an object has held a number that is not a small whole one, V8 may keep
that field as a float in every object of the kind. The value is right, so the answer is right. But from then on the loop has `xo + k` as a
float, and for each number it reads it must turn that float into a whole number and check that nothing was lost. The loop does four small operations on each number, so the conversions cost more than the work.

`x | 0` is JavaScript for "these bits, as a whole number of 32 bits". People have long used it to cut a number down to a whole one. In Nim it is one line, and on C it is nothing at all:

```nim
when defined(js):
  proc asPlace*(x: int): int {{.importjs: "(#|0)".}}
else:
  template asPlace*(x: int): int = x
```

It goes in two places. A table (`Grid`) says it of its rows and columns when it is made, so that everything computed from them starts whole. And the three loops that do most of the work say it again as they start.
"""

nbNote("""A place above 2,147,483,647 would come out wrong from `x | 0`. No array in a browser is that long: 2³¹ floats are 16 gigabytes, and V8 stops far below that. On C, places are 64 bits and nothing is done to them.""", nkInfo, "Is it safe?")

nbText: &"""
## What it gives

Tables of 200 rows and 200 columns, each function in a program of its own:

| Function | What it gives | Browser, before | Browser, now | C |
|---|---|---:|---:|---:|
{row("eigh", "eigenvalues and eigenvectors, symmetric")}{row("svd", "singular values and both sets of directions")}{row("eigvalsh", "only the eigenvalues, symmetric")}{row("svdvals", "only the singular values")}{row("eig", "eigenvalues and eigenvectors, any table")}{row("eigvals", "only the eigenvalues, any table")}{row("qr", "a rotation and a triangle")}

How much a program gains depends on what it did before. In our benchmark `qr` runs first, the engine meets only whole numbers for longer, and `eigh` gained about a tenth there, because it was not as slow to begin with. That is also why this went unseen: the benchmark
showed a function that was slow, not one that was slower than it had to be.

We looked at the other loops too. The matrix product, `solve`, `cholesky` and the Fourier transforms never make V8 say so. We also put `asPlace` into the walk that all elementwise loops share, timed a hundred cases, found nothing outside the noise, and took it out again.

## On C: mirrors in blocks

The other half of the step was C. There is a famous way to make mirrors faster, the one LAPACK uses (LAPACK is the library under NumPy's linear algebra). A mirror goes over the whole table. Thirty-two mirrors go over it thirty-two times, and a large table does not
fit in the memory close to the processor, so it is fetched each time. But thirty-two mirrors in a row can be written as one formula, and then all the work is two matrix products. Ours goes in blocks as wide as the processor's registers, so
it is much faster at the same arithmetic.

We wrote it, checked it on the hard tables, and timed it:

| Milliseconds on C | One at a time | In blocks of 32 | Times as fast |
|---|---:|---:|---:|
{mirrorRow("qr 64x64")}{mirrorRow("qr 200x200")}{mirrorRow("qr 400x400")}{mirrorRow("qr 800x800")}{mirrorRow("qr 1000x20")}{mirrorRow("eigh 200x200")}{mirrorRow("eigh 800x800")}{mirrorRow("svd 200x200")}{mirrorRow("svd 800x800")}

`qr` of a large table gains. `eigh` and `svd`, which people call more, hardly move: half of their mirrors cannot wait for the others, and most of the rest of the time is turns. A tall thin table, the shape of a fit, gets slower. And in
JavaScript, where the product is no faster than the loop, `qr`, `eigh` and `svd` all did.

That is about 110 lines of hard code for one function on large tables. We left it out. It is in this post's folder as a patch, for the day someone needs it.

## On C: turns, two at a time

The turns are over half of `eigh` and `svd` on C as well. Each row is turned with the one before and then with the one after, so it is read and written twice. Two turns at once read it once. We also tried narrow strips of columns, so that all the turns of a
strip stay close to the processor, and strips kept in registers from one turn to the next:

| Nanoseconds for each number turned, 200 rows | gcc | clang | JavaScript |
|---|---:|---:|---:|
| One turn at a time (what we have) | {turning("gcc", "whole")} | {turning("clang", "whole")} | {turning("js", "whole")} |
| Two at once | {turning("gcc", "pairs whole")} | {turning("clang", "pairs whole")} | {turning("js", "pairs whole")} |
| Strips of 32 columns | {turning("gcc", "strips 32")} | {turning("clang", "strips 32")} | {turning("js", "strips 32")} |
| Strips of 8, kept in registers | {turning("gcc", "carried 8")} | {turning("clang", "carried 8")} | not tried |

What one compiler likes, the other does not. A choice by compiler, for a quarter of the time of a piece, is not a trade we want in a library that should stay small ([decision 0088](../../decisions/#0088-our-own-backends-need-nothing-and-stay-small)). NumPy gets its speed here in another way: LAPACK's `eigh` cuts the problem in two, solves the halves, and joins
them, with far fewer turns. That is a method, not a loop, and it would be a step of its own.
"""

nbNote("""The 41 test files pass on Nim, on JavaScript and on Nimony, with the referee's cases on every table that is hard to take apart. No tolerance was changed.""", nkDone, "Checked")
nbNote("""Firefox and Safari have engines of their own, which guess in their own ways. We timed V8 only. `x | 0` is cheap everywhere, so it should do no harm there.""", nkQuestion, "Not checked")

nbText: """
## What this changes for narry

- `asPlace` is in `src/narry/compat/rows.nim`, and [AGENTS.md](../../agents/) says when a new loop needs it, and how to ask V8.
- The step of the roadmap is no longer called *The fast versions, borrowed*. Nothing was borrowed.
- Two ideas that waited in it are dropped, with a reason: a Fourier pass that cuts in eight, and keeping the points of the circle between calls. They would be worth it for many short complex signals only, and those are within three times NumPy's time, which is
  what we accept.
- A cheaper method for `eigh` (halves, joined) is written down in the post and has no step. It would start from someone who needs large tables, and that someone may be better served by a backend.

## Sources

- [The story of a V8 performance cliff in React](https://v8.dev/blog/react-cliff), Benedikt Meurer and Mathias Bynens (2019): small whole numbers, floats, and what happens to a field that has held both.
- MDN, [Bitwise OR](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Operators/Bitwise_OR), for what `x | 0` does, and its warning about numbers above 32 bits.
- LAPACK's [dlarft](https://github.com/Reference-LAPACK/lapack/blob/master/SRC/dlarft.f), which says how many mirrors become one formula, and [dsyevd](https://github.com/Reference-LAPACK/lapack/blob/master/SRC/dsyevd.f), the `eigh` that divides and conquers.
"""

nbSave
