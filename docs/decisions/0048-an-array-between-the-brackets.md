---
title: An array between the brackets is a mask or a list of positions
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: `P[rows, cols]` picks pairs, as in NumPy, and not a block, which is `C[rows][_, cols]`. The other way: a block, as in MATLAB, R and Julia.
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

Proposed by the thread that did the research, and open to Pietro's review.

- **The dtype says what an array between the brackets is**: bools are a mask, integers are
  positions, anything else fails. A `seq` of integers is taken too: `a[@[2, 0]]`. Inside an array
  of positions a negative number counts from the end, as in `take`: there it is data, and a
  backend that records cannot check it.
- **It indexes its own axis, and the new axis stays in its place**: `X[_, valid]`. A mask of
  several axes covers as many. A mask has exactly the lengths of the axes it covers. The answer
  is a copy, always.
- **Arrays of integers side by side go in pairs** (they broadcast together, and a number beside
  them takes part): `P[rows, y]`. A block is written one axis after the other,
  `C[rows][_, cols]`. Arrays, or an array and a number, with an axis kept between them are refused, and so is
  a mask beside another array; the message says how to write it.
- **A write through a mask** takes one value for every true, or one value per true in order. A write
  through positions named twice keeps the last. `a[m] += x` is `a[m] = a[m] + x`; a form the
  library cannot rewrite so must fail, never be lost.
- **On a backend that records**, one value written through a mask is a `where`, and positions are
  recorded. Reading through a mask runs what is recorded, counts, and goes on, as `nonzero` does. A
  backend that cannot is allowed to refuse. `capabilities` says which, under the standard's names.
- **The ellipsis is `…`** (U+2026, one character), and `ellipsis` in letters. At most one between the
  brackets.

## Consequences

- A line copied from NumPy gives NumPy's answer or fails; none gives another answer.
- `+=` and the other operators in place have to look at how their left side is written: a macro
  on Nim 2, a plugin on Nimony. Seeing it was tried on both; the rewrite was not.
- A mask read on the tape runs the tape more than once. The user guide shows the form with
  `where` beside the mask, and says that `where` computes both sides.
- `C[rows][_, cols]` copies twice. A function for the block can come later, if it is needed.
- `…` is not on most keyboards, and `...` does not compile in its place, since it is not an
  expression in Nim. The error is the compiler's, not ours.
