---
title: The smaller answers of complex numbers
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: `uniqueValues` and `isin` fail on complex numbers, though the standard gives them to complex numbers too. The other way: answer, in an order that means nothing.
---

## Context

[Decision 0052](#0052-a-complex-array-is-pairs-of-floats-and-its-parts-are-views) says how complex numbers are stored
and that they have no order. Building them met four smaller questions it does not answer. None is
hard to change later: each is in one place in the source.

- The unique values of an array, and whether an item is in a set (`isin`), are found by sorting. The
  standard gives them to complex numbers too. NumPy answers in its own order.
- The functions of a `complex64` (`exp`, `sqrt`, `asin`) move in NumPy by a few epsilons with the machine.
- A real array has no imaginary part to give a view of.
- The mean of a `complex64` array: NumPy divides the sum in `complex128` and rounds.

## Decision

Proposed by the thread that built the step, and open to Pietro's review.

- **The `unique` functions, `isin` and `searchsorted` fail on complex numbers**, as `sort` does. What they
  answer would show an order that nimarray says there is not.
- **The functions of a `complex64` are computed once, with 64 bits**, and rounded at the end. The arithmetic is
  not: it rounds at each operation, as C does with `float`, because there NumPy's bits are the same
  on every machine.
- **`imag` of a real array is zeros that cannot be written**, as in NumPy, and `real` of it is the array itself.
- **The mean divides as NumPy does.**

## Consequences

- The coverage map says so on the rows of the `unique` functions. To give them to complex numbers later,
  equality is enough: count by comparing, or sort by the parts and say that the order means nothing.
- A `complex64` function costs what a `complex128` one does.
- The refusals are written once, in `refusal` and `castRefusal` (`src/nimarray/ops.nim`), and decided once,
  in `supports`. If Pietro chooses NumPy's order after all, `supports` says yes and the kernels
  need a comparison.
