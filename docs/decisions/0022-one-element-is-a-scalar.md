---
title: One element is a Scalar; Values stays wide; an index is a list in brackets
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0018 made `Values` the way numbers enter and leave a backend: a dtype, a shape and
every element held wide (64 bits) in a seq. The step *The concepts* also used it for one
element: `item(a, index)` answered a `Values` with one number, and the post
[One array, two backends](../devlog/one-array-two-backends/) noted two weaknesses for this
step: reading one element builds a whole `Values`, and `Values` holds an `int8` in eight bytes,
where Burn's `TensorData` packs numbers at their real width.

Measured in this step (the post *The reference CPU backend*): reading 10,000 elements one by
one through a `Values` each cost several times a read that makes no seq.

## Decision

- **One element is a `Scalar`**: a dtype and one number, an object with no seq. `item` answers
  one and `setItem` takes one. `scalar(1.5)`, `scalar(3)`, `scalar(true)` make one from a Nim
  number; `toFloat`, `toInt`, `toBool` go back.
- **A scalar written into an array takes the array's dtype**, the standard's rule for a Python
  number beside an array. Nothing is lost silently: a float into an integer array fails, and
  so does an integer the dtype cannot hold, as in NumPy 2.
- **An index is any list of integers**: `item(a, [1, 2])`. Brackets make no seq; a seq works
  too. A negative index counts from the end, as in Python.
- **`Values` stays wide.** It is the exchange format of tests, the referee and pages, read and
  written by hand, and is used when a whole array enters or leaves a backend. The buffer of the
  CPU backend holds numbers at their real width, so the wide copy lives only for the length of
  that exchange.

## Consequences

- Reading elements in a loop allocates nothing on C. On JavaScript an object is copied each
  time it is returned, so a `Scalar` is still dear there (measured in the post).
- A program that loads a large `int8` array through `Values` pays eight bytes per number for
  the moment of the load. Packing `Values`, or a way in that skips it, is for the step that
  reads arrays from files.
- A slice is a function for now, `slice(a, axis, start, stop, step)`: writing it with brackets
  (`a[1..3, _]`) is a choice of its own, asked in the post.
- Proposed by the step and accepted by Pietro on 24 December 2026, on a card that asked about 0021, 0022 and 0023 together: "Accept all three".
