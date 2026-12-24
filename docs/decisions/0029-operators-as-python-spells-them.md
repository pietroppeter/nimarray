---
title: The operators are Python's, `@` asks for parentheses, and one element is a view
domain: The design of the library
status: proposed
date: 2026-12-24
---

## Context

The step *Operators and brackets* gives arrays their operators. Most of it needs no decision:
`a + b` is `add(a, b)`, a number beside an array takes the dtype NumPy gives it, and the
brackets were decided in records 0026 and 0027. Three things are choices about the public
interface that a later session could make differently, so they are written here and wait for
Pietro. Each is built as recommended, so that it can be tried.

**1. The matrix product.** Python writes `x @ w`. Nim lets a library define `@` between two
values, but gives an operator its strength by its first character, and `@` is the weakest
there is: weaker than `+`, than `==`, than `and`. So `x @ w + b`, the first line of a
logistic regression, is read by Nim as `x @ (w + b)`. With broadcasting that often has a
shape that works, and the program computes something else without a word. Arraymancer avoids
the question: its `*` is the matrix product and `*.` multiplies element by element, which is
the opposite of NumPy and of the standard.

**2. Floor division and remainder.** Nim's own words are `div` and `mod`, and they round
towards zero: `-7 div 2` is -3 and `-7 mod 3` is -1. NumPy's `//` and `%` round down: -4 and
2. Nim lets a library define `//` and `%`, and both are as strong as `*`, as in Python.

**3. One element.** `a[1, 2]` is "one element, as an array with no axes" (decision 0026), and
what the brackets give is a view (decision 0012). NumPy makes an exception: when every axis
has a whole number, it hands back a number of its own, a copy. The difference shows in two
programs. A swap, `let old = a[0]; a[0] = a[1]; a[1] = old`, works in NumPy on a list and
not with a view (`old` changes with `a[0]`; with rows, NumPy has the same trap). And
`a[1, 2] += 1` works with a view and could not work with a copy: Nim has no way to turn
`a[i] += x` into a read, an addition and a write, as Python does, so the addition would be
done on the copy and lost, silently.

## Decision

Proposed, built this way:

1. **`@` is the matrix product, and beside another operator it must be in parentheses.**
   `x @ w` and `(x @ w) + b` compile; `x @ w + b`, `a + x @ w`, `-x @ w` and `x @ w == y` do
   not, with a message that shows the parentheses. `@` looks at how it was written
   (`matrixProductOf` in `compat/syntax.nim`) and refuses a side that is an operator without
   parentheses. `matmul(x, w)` stays.
2. **`//` and `%` are floor division and remainder, with Python's spelling and meaning.**
   `div` and `mod` are not defined on arrays: the words keep Nim's meaning for Nim's numbers
   and never mean something else on an array.
3. **One element through the brackets is a view, like every other part.** `a[1, 2]` shares
   the numbers; `toFloat(a[1, 2])`, `toInt` and `toBool` give a Nim number, and
   `copy(a[1, 2])` an array of its own. This is where nimarray differs from NumPy on purpose
   (decision 0004 asks for a record): the values are the same, the sharing is not.

Also built, and following from records already accepted rather than new: `==` on two arrays
is an array of bools, as in NumPy (so `if a == b` does not compile; `toBool(all(a == b))`
does); the in-place operators take the array itself, not a `var` (decision 0014: the name
says it changes its argument); the logic of bools is Nim's `not`, `and`, `or`, `xor`.

The other ways, for each:

1. `@` with Nim's strength and a warning in the documentation (shorter to build, and wrong
   answers without a word); another spelling that is as strong as `*`, such as `*@` (safe,
   and nobody knows it); no operator, `matmul` only.
2. `div` and `mod` with NumPy's meaning (familiar words, another meaning than on Nim's own
   numbers); or both spellings.
3. A copy when every axis has a whole number, as NumPy (the swap works; `a[1, 2] += 1` must
   then be refused when compiled, which also refuses `a[0 .. 1] += 1`).

## Consequences

- A formula from a paper or from NumPy is typed almost as it is: the regression of the post
  *Operators and brackets* is its formula, on the three targets.
- A Python user has three things to watch, all at the brackets and at `@`, all said in the
  documentation of the brackets and of `@`: a range includes its end; the last item is `^1`;
  a matrix product beside another operator takes parentheses. The third cannot go wrong
  silently; the first can.
- `@` and the brackets look at a program's text, which on Nimony at the pin takes a plugin
  for each (the page *Nim 2 and Nimony*).
- A power (`**` in Python) is not built. Nim's `^` is the natural spelling, and is as strong
  as it should be; it waits for `pow`.
