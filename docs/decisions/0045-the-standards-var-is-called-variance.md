---
title: The standard's var is called variance, and a range may leave an end open
domain: The design of the library
status: proposed
date: 2026-12-24
touches: what a user types
look: `variance`, because `var` is a word of Nim's, and `a[1 .. _]` for "to the end". The other way for the first: the standard's name, which a program would have to type between backquotes.
---

## Context

The roadmap step *What the formulas wait for* adds a variance, a standard deviation and ranges
that end with `_`. Two spellings had to be chosen.

**The variance.** The standard and NumPy call it `var`. Nim has `var` as a keyword: `var(x)` and
`x.var` do not compile, and a library that exports the name anyway makes its users type it
between backquotes. Decision 0004 says names are the standard's in camelCase, so another name is
an exception. Nim's `std/stats` and Arraymancer (read at 544515d,
`src/arraymancer/tensor/aggregate.nim`) both say `variance`. Arraymancer's divides by `n - 1`;
the standard's divides by `n` unless a `correction` is given.

**The open end.** Decision 0027 made `_` a whole axis and left `1 .. _` for later. The formulas
of `formulas/formulas.nim` write NumPy's `a[1:]` and `a[:-1]` often, as `a[1 .. ^1]` and
`a[0 .. ^2]`. Arraymancer takes `_` at either end of a range.

## Decision

Pietro left the evening's choices to the agents until his review, so these were taken by the
thread and are open to him.

- `var` is `variance`. Its values and its default (`correction = 0`) are the standard's, not
  Arraymancer's. `std` keeps its name.
- `a[1 .. _]` goes to the end and `a[_ .. 2]` starts at the beginning, its end included; with a
  negative step, `_` is where the walk down starts or stops. `a[0 ..< _]` does not compile: there
  is no item to leave out. `1 .. ^1` keeps working.

## Consequences

- The coverage map gives both names, and `tools/coverage.py` holds the one renaming there is.
- A Nim user who comes from Arraymancer gets another number from the same name, unless they
  write `correction = 1`. The Reference and the user guide say so.
- To change either is cheap before a release: a name, or one branch of the macro and the plugin.
