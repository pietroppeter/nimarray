---
title: Indexing with brackets is Nim's, in syntax and in meaning
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

An array is read today with functions: `item(a, [1, 2])` for one element (decision 0022),
`slice(a, axis, start, stop, step)` for a view along one axis, `take(a, indices, axis)` for
chosen items. They are complete, and they are not what a Python user types. `a[1, 0:2]` is the
most used piece of NumPy there is: `__getitem__` is the first thing the side quest *Why so
many dimensions?* reached for, and a logistic regression takes a batch of rows on every step.

Python's `a[1:5, :]` cannot be written in Nim: a colon inside brackets is not an expression.
So the brackets need a spelling, and the spelling is part of the public interface. The step
*The first thirty functions* tried one on the three targets
(`docs/devlog/data/the_first_thirty_functions/brackets.nim`): it is some forty lines over
`slice` and `squeeze`, and compiles and runs on Nim 2, on Nimony and on JavaScript.

Two facts weigh on the choice.

- **Nim's `1 .. 3` includes the 3; Python's `1:3` does not.** A Python user who types
  `a[1 .. 3]` expecting two items gets three. Nim has a spelling for Python's meaning,
  `1 ..< 3`. Arraymancer, the array library Nim users know, takes both, each with Nim's
  meaning.
- **A name for "the whole axis" is needed**, Python's lone `:`. Arraymancer writes `_`; a
  plain `_` cannot be declared on Nim 2.4 or on Nimony (it takes a macro on the brackets).
  A word (`whole`) needs no macro.

## Decision

Pietro, 24 December 2026, on the three options this record proposed (Nim's ranges with
Python's meaning for the rest; Python's text in a string; no brackets): "Brackets should be
done as in nim both syntax and semantics 1 .. 2 preferred over 1 ..< 3 (same meaning) but
both supported. ^1 instead of -1".

- **The brackets are Nim's.** `a[1]` is a row and the axis goes; `a[1, 2]` is one element, as
  an array with no axes; `a[0 .. 1, 1 .. 2]` is a block.
- **`..` includes its end**, as everywhere in Nim, and is the spelling the documentation
  uses. `..<` leaves the end out and is supported: `1 .. 2` and `1 ..< 3` are the same.
- **From the end is `^`**: `a[^1]` is the last row, `a[1 .. ^1]` everything but the first. A
  negative number is not an index: it fails, as it does on a seq. (The functions keep
  Python's convention where the standard gives it: `axis = -1`, and the indices of `take`.)
- A range is a view, as `slice` is (decision 0012). `a[i, j] = x` writes. `item`, `slice`
  and `take` stay.
- A step is written after a bar, as in Arraymancer: `a[0 .. 9 | 2]`.
- **Open: how a whole axis is written**, Python's lone `:`. `a[0 .. ^1, 0]` is plain Nim and
  always works. Whether there is a shorter spelling beside it (Arraymancer's `_`, which takes
  a macro on the brackets, or a word) is asked separately and recorded in the record that
  follows this one.

## Consequences

- The brackets are a thin layer over `slice`, `squeeze` and `item`, written once; no backend
  changes. The try-out (`docs/devlog/data/the_first_thirty_functions/brackets.nim`) runs on
  Nim 2, on Nimony and on JavaScript with this meaning.
- A Python user meets one difference at the brackets and it is Nim's: the end is included.
  The doc comment of the brackets says so, with an example.
- Indexing by an array of integers or of bools (`a[mask]`) is not part of this record: it is
  `take` and `where` today.
- The page *Nim 2 and Nimony* gains a row: two indices of different kinds are a template, not
  a generic, because Nimony checks a generic when it is declared.
- It is built in the roadmap step *Operators and brackets*.
