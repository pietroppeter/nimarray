---
title: Indexing with brackets is written with Nim's ranges and means what Python means
domain: The design of the library
status: proposed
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

Proposed, for Pietro to choose among the options below. The recommendation is the first.

1. **Nim's ranges, Python's meaning for everything else.** `a[1]` is a row and the axis goes;
   `a[1, 2]` is one element, as an array with no axes; `a[0 ..< 2, 1 ..< 3]` is a block;
   `a[whole, 0]` is a column; `a[0 ..< 10 | 2]` takes every second item; a negative number
   counts from the end, as in Python. `..` keeps Nim's meaning (the end is included) and
   `..<` is Python's `:`. A range is a view, as `slice` is (decision 0012). `a[i, j] = x`
   writes. `item`, `slice` and `take` stay.
2. **Python's own text, in a string**: `a["1:5, :, 0"]`. Nothing to learn for a Python user,
   and a mistake in the text is found only when the program runs; a variable inside the text
   needs formatting.
3. **No brackets**: keep the functions only. Nothing to decide and nothing to learn twice;
   every Python example has to be translated by hand.

## Consequences

- With the first option, the brackets are a thin layer over `slice`, `squeeze` and `item`,
  written once in `functions.nim`; no backend changes. Indexing by an array of integers or of
  bools (`a[mask]`) is not part of this record: it is `take` and `where` today.
- The page *Nim 2 and Nimony* gains a row: two indices of different kinds are a template, not
  a generic, because Nimony checks a generic when it is declared.
- Whatever is chosen, the trap of the included end is named in the doc comment of the
  brackets, with an example.
