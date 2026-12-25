---
title: The programs written with nimarray live in examples/, and see only what a user sees
domain: How we work
status: proposed
date: 2026-12-25
touches: how we work
look: The regression and the piece of SciPy are programs in this repository, in examples/, not a part of the library. The other way: a repository of their own from the first day.
---

## Context

The usage phase (decision 0066) writes two things with nimarray: a logistic regression in scikit-learn's
style, with its optimiser, and a piece of SciPy. Its goal says that neither ends up in the library. Its
step [Answers of scikit-learn and SciPy to compare with](../devlog/two-answers-for-every-fit/) had to say where
they go. Four places were weighed:

- **In `src/nimarray/`**, as modules the entry point leaves out. They would be shipped, documented and kept
  working like the library, and could use what the library keeps to itself, which hides the gaps we look for.
- **In the data folder of the post that builds them**, as the side quests do. A dated post is not rewritten, and
  the regression needs the optimiser that another post builds.
- **In a repository of their own.** It is where a real port of scikit-learn would live. Today every gap found
  would need two pull requests, in two places, with the library pinned between them.
- **In a folder of this repository**, beside `src/`.

## Decision

1. **They live in `examples/`**, a folder for each library they follow, a module for each piece:
   `examples/scikit_learn/logistic_regression.nim`, `examples/scipy/optimize.nim`. The answers they are compared
   with have the same path under `reference/`.
2. **An example imports `nimarray`, the modules a user may import (`nimarray/draw`), Nim's standard library and other examples.**
   Nothing marked *Internal*, and no backend's module. When it needs something more, that is a gap: it is written
   down, and not worked around by reaching inside.
3. **`src/` never imports an example**, and an example is not in the Reference, nor in what the package installs.
4. **An example has a test**, `tests/test_<piece>.nim`, which compares it with the kept answers on Nim, on Nimony and in
   JavaScript.
5. **`formulas/` stays as it is**: one expression each, compared with NumPy's values. A program that fits, stops or has options
   is an example.

An example ported from scikit-learn or SciPy, and not written from the formula, names the file it comes from and has its
notice in `NOTICE`, like any other ported file.

Chosen by the agents, and open to Pietro's review. Where the formulas that skip a missing number go is not decided
here: the step *Which piece of SciPy* says it (decision 0057).

## Consequences

- One pull request can add a function to the library, and use it in the example that asked for it.
- CI compiles the examples on both compilers at every change of the library, so a change that breaks a user's program is seen.
- If they grow into a library, the folder moves to a repository of its own as it is: it already sees nothing but the public interface.
