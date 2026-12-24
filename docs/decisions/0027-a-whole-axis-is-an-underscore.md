---
title: A whole axis is written with an underscore
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0026 made the brackets Nim's: `a[0 .. 1, 1 .. 2]`, `a[^1]`. It left one thing open:
how to say "all of this axis", Python's lone `:`. Plain Nim has a way, `a[0 .. ^1, 0]`, which
always works and is long for the slice people write most.

Pietro asked how Arraymancer does it. Read in its source (commit 544515d,
`src/arraymancer/tensor/accessors_macros_syntax.nim` and
`private/p_accessors_macros_desugar.nim`): the brackets are a macro, and before the types are
checked the macro replaces an `_` among the indices with a slice of the whole axis. That is
why `_` works there although a plain `_` cannot be declared and used as a name, on Nim 2.4 or
on Nimony. Arraymancer also takes `_` as one end of a range (`1 .. _`, `_ .. 3`).

Tried for this record (`docs/devlog/data/the_first_thirty_functions/underscore.nim`): the
same idea runs on Nim 2, on Nimony and on JavaScript. On Nimony at the pin the macro has to
live in a module of its own and take a fixed number of indices; `varargs[untyped]` is refused
there.

The options put to Pietro: the underscore, as Arraymancer; plain Nim only; a word (`whole`;
`all` is the name of a function of the standard).

## Decision

Pietro, 24 December 2026, on the card: **"Underscore, as Arraymancer"**.

- `a[_, 0]` is a column: `_` among the indices is the whole axis.
- `a[0 .. ^1, 0]` means the same and keeps working: it is plain Nim.
- The brackets of `Array` are a macro for that, in a module of its own, with one form per
  number of indices.

## Consequences

- A mistake inside the brackets is reported through a macro, so its message is less direct
  than a procedure's. The step that builds it checks the messages of the common mistakes.
- The number of indices the brackets take is fixed by how many forms are written, until
  Nimony takes `varargs[untyped]` in such a macro.
- `_` as one end of a range (`1 .. _`), and Arraymancer's `...` for "the axes left", are not
  decided here: `1 .. ^1` says the first, and the second waits for someone to need it.
- It is built in the roadmap step *Operators and brackets*.
