---
title: An array between the brackets is a mask or a list of positions
domain: The design of the library
status: accepted
date: 2026-12-25
---

## Context

Decisions 0026 and 0027 made the brackets Nim's, and left out indexing with an array and the
ellipsis. The step *An array between the brackets* builds them. The post
[An array between the brackets](../devlog/indexing-with-masks/) read how thirteen libraries and
languages write it, counted what scikit-learn and SciPy write, and typed nineteen formulas in a
try-out that runs on Nim 2, on Nimony and on JavaScript with NumPy's values.

Three facts weigh on the choice.

- **The length of `a[m]` is known only once the mask is computed.** A backend that records
  cannot give its shape. `a[m] = 0` has no such problem: it is `where(m, 0, a)`. The standard
  lets a library leave masks out. JAX refuses, Dask goes on with an unknown shape, MLX has the
  write and not the read. nimarray's `nonzero` and `uniqueValues` already read the numbers and
  go on.
- **Two arrays of positions mean pairs in NumPy and in the standard, and a block in Julia, R
  and MATLAB.** NumPy's own shape is surprising when a slice stands between them.
- **What a mask reads is a copy**, so `a[m] += 1`, with `+=` a plain procedure, changes the copy
  and is lost without a word.

## Decision

**Pietro's answer**, 25 December 2026. The record proposed pairs for two lists, as in NumPy. "Honestly I would
expect blocks", he said, and what puzzled him was that the standard picked pairs. The standard did it to
agree with NumPy, and its own text says pairs diverge from its rules for ranges; NumPy's proposal of 2015 to give
the two readings names of their own ([NEP 21](https://numpy.org/neps/nep-0021-advanced-indexing.html)) was deferred. Offered a method for each, with
the brackets refusing two lists: "Ok let's go with that, where there was little clarity we go with
more clarity. We can always allow the bracket notation later." He said nothing against the other points.

- **The dtype says what an array between the brackets is**: bools are a mask, integers are
  positions, anything else fails. A `seq` of integers is taken too: `a[@[2, 0]]`. Inside an array
  of positions a negative number counts from the end, as in `take`: there it is data, and a
  backend that records cannot check it.
- **It indexes its own axis, and the new axis stays in its place**: `X[_, valid]`. A mask of
  several axes covers as many. A mask has exactly the lengths of the axes it covers. The answer
  is a copy, always.
- **Two arrays or more between the brackets fail**, and the message names two methods.
  `P.pointsAt(rows, cols)` takes them in pairs: they broadcast together, and a number beside them takes
  part. `P.blockAt(rows, cols)` takes every row with every column: a mask of one axis may
  stand for a list, and an axis may be kept between the lists. In pairs, or with one array and a number, an axis kept
  between them is refused, and so is a mask in pairs with another array.
- **A write through a mask** takes one value for every true, or one value per true in order. A write
  through positions named twice keeps the last. `a[m] += x` is `a[m] = a[m] + x`; a form the
  library cannot rewrite so must fail, never be lost.
- **On a backend that records**, one value written through a mask is a `where`, and positions are
  recorded. Reading through a mask runs what is recorded, counts, and goes on, as `nonzero` does. A
  backend that cannot is allowed to refuse. `capabilities` says which, under the standard's names.
- **The ellipsis is `…`** (U+2026, one character), and `ellipsis` in letters. At most one between the
  brackets.

## Consequences

- A line copied from NumPy gives NumPy's answer or fails; none gives another answer. The same is now true of a line
  from Julia, R or MATLAB with two lists.
- It departs from the standard, which has `P[rows, cols]` as pairs. The coverage map says so.
- Allowing two lists between the brackets later breaks no program: today they fail.
- How two lists are written, `P[rows, cols] = x`, was not in the question: it is decision 0076, proposed.
- `+=` and the other operators in place have to look at how their left side is written: a macro
  on Nim 2, a plugin on Nimony. Seeing it was tried on both; the rewrite was not.
- A mask read on the tape runs the tape more than once. The user guide shows the form with
  `where` beside the mask, and says that `where` computes both sides.
- `C[rows][_, cols]` still works, and copies twice; `blockAt` copies once.
- `…` is not on most keyboards, and `...` does not compile in its place, since it is not an
  expression in Nim. The error is the compiler's, not ours.
