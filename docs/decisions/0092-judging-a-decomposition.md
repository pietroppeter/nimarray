---
title: A decomposition is judged by what it must satisfy
domain: The reference
status: accepted
date: 2026-12-25
touches: what a user types
look: Whether nimarray leaves the sign of an eigenvector as it falls, as NumPy does. The other way is to fix it inside, as scikit-learn's svd_flip does afterwards.
---

## Context

NumPy says the values (decision 0004), and the referee compares ours with them one by one. A decomposition has more than one right
answer: a vector may point either way, equal values leave the choice of a whole plane, and the last digits move with the processor. The same NumPy
gives other vectors with the instructions of another processor, all of them right. The post *When are two decompositions the same?* has the measurements, and how six other projects test theirs.

## Decision

- **An answer is judged by what it must satisfy**, not by NumPy's digits: the parts give the table back; the vectors have length one and stand at right angles;
  a triangle has exact zeros; the values are in NumPy's order. For `eig`, whose vectors need no right angles: the table times the vectors is the vectors times the values, each vector
  has length one, and the sums of the values and of their squares are the table's.
- **Eigenvalues of a symmetric table, and singular values, are also compared with NumPy's.**
- **Distances are counted in roundings**, as LAPACK's tests do: over the size of the table, its rows or columns, and the epsilon of its dtype. The limit is 30, for every table and dtype.
- **Shapes, dtypes and refusals are NumPy's.** A table that holds a NaN or an infinity must be refused or answered with NaN, never with plain numbers.
- The judge is `judge` in `tools/decompositions.nim`. The hard tables, with one right answer each, are in `reference/decompositions/`, written by `tools/decompositions.py`.
- **nimarray does not fix the sign of a vector.** The documentation of `eigh`, `svd` and `qr` says that the sign is free. A program that wants a rule applies it.

## Consequences

- A solver may change its method, and its signs with it, without a change to the reference.
- Two backends may give vectors with other signs, or other vectors in a plane of equal values. A program that needs the same numbers everywhere cannot get them from a sign rule alone: over
  four processors it mended few of the vectors that changed.
- Fixing the sign later is easy; taking the rule away would change the answers of programs.
