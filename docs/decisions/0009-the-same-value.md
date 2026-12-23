---
title: The same value means the same bits, except where NumPy itself moves
domain: The reference
status: accepted
date: 2026-12-23
---

## Context

Decision 0004 says that NumPy says the values, and that nimarray is wrong when it disagrees.
The referee (step `reference`) had to say what "disagrees" means for a float, and found that
the answer is not one thing.

- The Array API standard asks for a correctly rounded result only of `+`, `-`, `*`, `/`, `%`,
  `reciprocal` and `sqrt` on real floats. For the others (`exp`, `log`, `sin`, `cos`, `pow`,
  `tanh` and more) it says the result is an implementation-dependent approximation.
- NumPy follows: asked the same question with and without the processor's AVX-512 and AVX2
  instructions, NumPy 2.5.5 returns the same bits for arithmetic, `sqrt`, rounding, comparisons,
  integers and `sum`, and values up to 2 units in the last place (ulp) apart for `exp`, `log`,
  `sin` and `cos`. There is no single NumPy value for those to be equal to.
- The three targets do not share a maths library either: Nim calls C's, Nimony has its own in
  Nim, JavaScript has the browser's. Each is within 2 ulp of the stored NumPy values, and none
  equals them everywhere.

The numbers are in the post *The referee* and in `docs/devlog/data/the_referee/`.

## Decision


- A case in `reference/values/` carries a tolerance, `tol`, in units in the last place. It is 0
  unless `tools/reference.py` says otherwise: the same bits, the sign of a zero included.
- A function may have a tolerance above 0 only when NumPy's own value for it moves between
  machines, shown by a measurement kept in the repository. Today: `exp`, `log`, `sin`, `cos`,
  with 2 ulp, the largest move measured.
- The dtype and the shape are never approximate. A NaN is a NaN: its sign and payload are not
  compared.
- The stored values are those of one machine, named in the post that stores them. They are
  not regenerated on another without saying so.

Pietro accepted this record on 23 December 2026: asked on a card what "the same value as NumPy"
means for `exp`, `log`, `sin` and `cos`, he chose "Tolerance where NumPy moves", over NumPy's
bits on one machine and over correct rounding.

## Consequences

- Everything IEEE 754 defines exactly is checked to the bit on the three targets, which is
  where a port goes wrong first: the dtype of a result, wrap-around, the order of a sum.
- For the approximate functions nimarray may use the maths library of each target, and results
  can differ in the last bits between Nim, Nimony and JavaScript, as they do between two
  machines running NumPy.
- The other ways were weighed. Porting NumPy's own loops would give NumPy's bits on one kind of
  machine, at the price of a large port per function. Correct rounding everywhere would make
  the three targets agree with each other, and none of them with NumPy.
- A function that needs more than 2 ulp is a new measurement and a line in this list, not a
  quiet change of a number.
