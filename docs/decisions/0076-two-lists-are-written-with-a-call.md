---
title: Two lists are written with a call
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: `P.setPointsAt(rows, cols, x)` and `P.setBlockAt(rows, cols, x)` write what NumPy writes as `P[rows, cols] = x`. The other way: allow only that write between the brackets, as pairs.
---

## Context

Decision 0048 refuses two lists of positions between the brackets, and reads them with `pointsAt`
and `blockAt`. Pietro's answer did not cover writing. `P[rows, cols] = x` has the same two
meanings, and picking the wrong one is worse than in a read: it changes other numbers. Nim has
no assignment to a call with arguments, so `P.pointsAt(rows, cols) = x` does not compile.

## Decision

Proposed by the thread that built 0048.

- **`P.setPointsAt(rows, cols, x)` and `P.setBlockAt(rows, cols, x)`**: the names of the reads with
  `set` in front and the value at the end, as `setItem` is beside `item`.
- **An operator in place works on the read**: `P.pointsAt(rows, cols) += 1` and
  `P.blockAt(rows, cols) *= 2` change `P`, as `a[mask] += 1` does (decision 0053).
- **`P[rows, cols] = x` and `P[rows, cols] += x` fail**, with a message that names the four methods.

## Consequences

- A write reads less like an assignment. It is the price of a name for each meaning.
- A point named twice keeps the last value, and in `+=` it is added once, as in NumPy.
- If the brackets take two lists one day, the calls stay valid.
