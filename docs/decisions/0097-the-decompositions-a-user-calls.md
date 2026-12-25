---
title: The decompositions keep the standard's names, and are plain Nim on every backend
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: The parts of an answer keep the standard's capitals, `svd(x).U`, `.S`, `.Vh`, `qr(x).Q`, `.R`, where every other name of nimarray starts small. The other way is `u`, `s`, `vh`, `q`, `r`.
---

## Context

The standard's linalg extension has `qr`, `eigh`, `eigvalsh`, `svd`, `svdvals`, `pinv` and `matrix_rank`. 89 of the 136 tests of scikit-learn that nimarray
did not pass stop at one of them. Decision 0092 says how an answer is judged, and that the sign of a vector is left as it falls. This record is about what a user types
and where the work is done.

## Decision

- **The names are the standard's**, in camelCase: `matrixRank`, `fullMatrices`. The answers with several parts are tuples with the standard's names, capitals
  included: `eigh(x).eigenvalues`, `.eigenvectors`; `svd(x).U`, `.S`, `.Vh`; `qr(x).Q`, `.R`. A capital is a table in every textbook, and `x.T` is already one.
- **A word of the standard is a string**: `qr(x, mode = "complete")`. Another word fails with a message that names the two there are. It is how `matrixNorm` takes `"fro"`.
- **`rtol` is a float, or left out**: `pinv(x)`, `pinv(x, rtol = 1e-6)`. Left out, it is the standard's default, the epsilon of the dtype times the larger side of the table. An array of `rtol`, one for each table of a stack, is not there.
- **They are plain Nim, written once, for every backend and target** (`src/nimarray/factors.nim`, after LAPACK's unblocked routines): the numbers leave the backend with
  `values`, are decomposed, and go back. No backend has a request for a decomposition. A backend that has a faster one, or a library that is borrowed, comes in later
  behind the same functions (the step `borrowing`).
- **The work is done in `float64`**, also for `float32`, whose answer is rounded at the end, and for whole numbers, whose answer is `float64` as NumPy's.
- **A table is divided by a power of two before anything is squared**, so numbers near the ends of the range do not overflow, and no digit changes.
- **A NaN or an infinity is looked for first.** `qr`, `eigh` and `eigvalsh` then answer NaN, and `svd`, `svdvals`, `pinv` and `matrixRank` fail, each as NumPy does.
- **`eigh` reads the lower half of the table**, as NumPy does, and does not check that the table is symmetric.

## Consequences

- The decompositions run in a browser, and on a backend that only records.
- They take a few times NumPy's time (the post *QR, eigenvalues and singular values* has the numbers): LAPACK works in blocks that fit the cache and uses divide and conquer, and ours does neither.
- A `float32` table costs what a `float64` one costs, and its answer is at least as near.
- A function that needs a decomposition is written with these: the norms `2`, `-2` and `"nuc"` are sums of singular values.
- If Pietro prefers small letters for the parts, it is a change of five names, before a release has them.
