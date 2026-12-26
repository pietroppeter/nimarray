---
title: Solving with a triangle joins the library
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what a user types
look: solveTriangular and choSolve would be two names of nimarray that the standard does not have. The other way is to leave them in the examples, where they give the same answers and take tens of times longer.
---

## Context

The library follows the Array API standard, which has `cholesky` and nothing to solve with what it gives. scikit-learn calls SciPy's `solve_triangular` and `cho_solve` in its Gaussian processes and
in three linear models. Written as an example, with what a program can call (`examples/scipy/linalg.nim`), they are right to the last digits, and slow: a triangle is solved one unknown at a time, and each unknown
costs a few small arrays. With 200 equations, solving from the factor takes longer than `solve` from the start, so there is no reason to keep the factor (the post *A triangle, and the answer that misses least*).

The library has the fast code already, in `src/nimarray/systems.nim`, where `solve` and `cholesky` use it. A program cannot reach it.

## Decision

- **`solveTriangular` and `choSolve` become functions of nimarray**, over the solver that is there, with stacks as `solve` has them.
- **They follow the library's `cholesky`**: a triangle is the lower one unless `upper = true` is said. SciPy's default is the upper one. `solveTriangular(a, b; upper = false; trans = 0; unitDiagonal = false)`, and `choSolve(L, b; upper = false)` with the
  factor as an argument, not a pair.
- **`lstsq` stays an example.** It is one call of `svd` and two products, and loses nothing by being outside.
- The coverage map stays the standard's. The two are listed in the user guide beside `solve`.

## Consequences

- A factor is worth keeping: each new right side costs a small part of a `solve`.
- Two more names that are ours to keep, as `pointsAt` and `blockAt` are. If the standard takes a triangular solver one day, its spelling wins.
- The example stays, as the plain version the fast one is tested against.
