---
title: A formula that skips a missing number is written where it is used
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what stays inside
look: nimarray gets no `nansum` or `nanmean`, and no module beside it has them yet. The other way: a small module of them now, as NumPy has.
---

## Context

Decision 0057, proposed, says that an array has no missing values and that a NaN stands for one. It left open where
the formulas that skip a NaN live, until scikit-learn and SciPy were tried. The post
[Which piece of SciPy](../devlog/which-piece-of-scipy/) looked:

- In SciPy the choice `nan_policy` belongs to the statistics: one wrapper goes around 67 functions of
  `scipy.stats`. The root finder and the solver for differential equations do not have it. A NaN there is a problem that failed.
- scikit-learn calls NumPy's functions that skip NaN 20 times, each where an estimator allows a missing value.
- Neither piece of this phase, a logistic regression and a root finder, needs one.

## Decision

- A formula that skips a missing number is **written beside the estimator or the statistic that skips**, with `isnan`
  and `where`, or with a mask between the brackets.
- **There is no module for them, and none in nimarray.** When a third program needs the same formula, it moves to a module outside `src/`.

## Consequences

- Nothing changes in the library.
- Someone who comes from NumPy and looks for `nanmean` writes `mean(x[not isnan(x)])`.
- If statistics are ported one day, they bring a `nan_policy` of their own, as SciPy's do.
