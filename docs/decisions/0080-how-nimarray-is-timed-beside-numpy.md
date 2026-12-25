---
title: How nimarray is timed beside NumPy
domain: How we work
status: accepted
date: 2026-12-25
---

## Context

Pietro asked whether the backend that mirrors NumPy is as fast as NumPy, and for a benchmark designed before it is run. The timings there were
came from different days and commits, and did not say how many threads NumPy used, which for a matrix product
changes the answer several times over.

## Decision

- **Every function that computes** is timed at 10, 1,000 and a million items, and ten typical operations at 10, 1,000, 10,000, a million and
  10 million. Pietro chose the five sizes. Each size asks something: what a call costs, how good a loop is in the fastest cache, what
  happens just past it, past the second cache, and far past it.
- **nimarray is built as a user builds it**, `-d:release` and nothing else, with Nim 2, with Nimony and for JavaScript. NumPy is the
  package that pip installs, at the version of `reference/PIN`, called from Python, on **one thread**, since nimarray has one. The matrix product is
  also timed with all of NumPy's threads.
- **The two answers are compared** in the same run, on the same numbers, and the run stops when they differ.
- **The programs take turns**, and the fastest round counts. Two times within a factor of 1.25 are called even.
- NumPy is timed twice more with its newer vector instructions turned off, to say how much of a difference is owed to them.
- It is run by hand, not in CI, and kept in `docs/data/bench.json`.

## Consequences

- On ten items a comparison is between a call from Nim and a call from Python: it says what a user of each waits, not which library has the shorter code.
- A processor or a compiler other than the ones of the run can give other answers; the page names them.
- Another choice (more threads for nimarray, a build for one processor) is a new program in the run, beside these.
