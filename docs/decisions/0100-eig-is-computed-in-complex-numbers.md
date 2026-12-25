---
title: eig is computed in complex numbers, and sweeps the dust of a real table
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: For a real table, an imaginary part of an eigenvalue that is within a few roundings of zero is set to zero, and the vector's largest number is made real. The other way is a second solver for real tables, as LAPACK has, which never makes the dust.
---

## Context

The standard's `eig` and `eigvals` take any square table and always answer in complex numbers. LAPACK has two solvers: one for real tables, which walks with two
shifts at a time and stays in real numbers, and one for complex tables. The real one gives exactly real eigenvalues and exactly conjugate pairs. It is also
the longer of the two, and the second code to keep right.

## Decision

- **One solver, in complex numbers** (`src/nimarray/schur.nim`): mirrors to an almost triangular table, the QR walk with Wilkinson's shift, the vectors of the
  triangle. A real table goes through it as a complex one.
- **The dust of a real table is swept.** An eigenvalue of a real table whose imaginary part is at most 4 roundings of the table's size (times its side) is real: the
  imaginary part is set to zero, and so are the imaginary parts of its vector. The judge allows 30 roundings; this uses at most 4 of them.
- **A vector has length one, and its largest number is real and above zero.** A complex vector can be turned by any angle and stay right, so one angle is chosen, as
  LAPACK chooses. Decision 0092 stays: for equal values the choice of vectors is free, and nothing is promised about NumPy's digits.
- **The eigenvalues come in no order**, as the standard says. A pair of conjugates of a real table is a pair within rounding, not to the bit.
- `eigvals` is the same walk without the turns of the vectors, and gives the same bits as `eig`.
- A NaN or an infinity fails, as NumPy does. The table is not balanced first, where LAPACK balances.

## Consequences

- One code for real and complex tables, about 350 lines.
- A real table costs what a complex one costs: about twice the arithmetic of a real solver.
- A real eigenvalue of a real table prints as `2.0+0.0j`, not with `1e-17j` after it, in every case of the reference. It is not a promise for every table: a table
  whose eigenvalues are nearly equal can leave more than the dust that is swept, as any solver would.
- If the two-shift solver is wanted later, it comes in behind the same two names.
