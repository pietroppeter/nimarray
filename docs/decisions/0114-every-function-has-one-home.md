---
title: Every function has one home
domain: How we work
status: accepted
date: 2026-12-26
touches: what a user types
look: SciPy's clusters all go to our scikit-learn, and narry takes a few functions the standard does not have when they are slow outside. The other way is to follow SciPy's own borders, and to keep narry to the standard.
---

## Context

Two libraries are to follow narry: one after SciPy and one after scikit-learn. Their working names are algy and learny, not final. In Python the three overlap: NumPy and SciPy both have linear algebra and Fourier transforms, SciPy and
scikit-learn both have clusters, distances and a few statistics. Pietro, on 26 December 2026: for our own ones we should avoid duplication as much as possible, and think where to put things.

The post [Where each function lives](../devlog/where-each-function-lives/) lists every public name and compares the doubles. Nearly all are the same function twice. One pair, the distance between two points, gives two answers, and one of them can be far off.

## Decision

A function has **one home**, found by four questions in this order. The first *yes* decides.

1. **Does the array standard name it?** narry.
2. **Is it much slower written outside narry, and does somebody call it?** narry, with the caller, and measured (as decision 0111 did for `solveTriangular`). It is written outside in the best way, a plain loop on the numbers of `values` included. LU is the candidate known today: it stands on narry's matrix product. What loses little outside, such as `lstsq`, `cov`, `bincount`, a median or distances, stays out.
3. **Does it learn from a table of samples?** learny: models, and all the clusters, SciPy's tree of merges included.
4. **Does SciPy still want it?** algy. What SciPy calls legacy or is removing, and what is for masked arrays, is not ported.

**The direction**: learny may use algy and narry, algy may use narry, and nothing the other way. What two libraries need goes down, never into a copy.

**A name lives in one library, with all its forms** (Pietro, reading the post): SciPy's `eigh(a, b)`, with a second table, goes in narry beside `eigh(a)`, and algy adds no overload to a name of narry's. A function with another name, such as `solve_banded`, goes through the questions by itself.

**A home may have a second door.** A module of algy about a subject that narry has too (`linalg`, `fft`) exports narry's procedures as they are, so that they are found where SciPy has them. No wrapper, and no door for the whole library at once.

## Consequences

- Nothing moves now. The examples already follow the direction; when they grow into libraries, `examples/scipy/` is the start of algy and `examples/scikit_learn/` of learny.
- A reader who comes from Python will not find clusters in algy: each guide has a table, *Where is it?*, made from the post's data (`homes.json`).
- Nothing here asks a new request of the backends. One is added only for what each backend should do its own way, such as adding into bins on a GPU.
- narry keeps a few names the standard may one day spell differently; then the standard's spelling wins.
- On Nimony a module of algy called `linalg` clashes with narry's when it is named in a call (`linalg.solve`). Its name is chosen when algy is made.
