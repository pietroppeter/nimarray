---
title: A fit is compared twice, with the original's walk and with the lowest point
domain: The reference
status: accepted
date: 2026-12-25
---

## Context

A fit is the answer of an optimiser, which stops when it is near enough. scikit-learn's logistic regression,
at its default tolerance, stops between 0.0002 and 0.2 from the lowest point of its own loss (the post
[How an optimiser stops](../devlog/how-an-optimiser-stops/)). So "close to scikit-learn" can mean two things: close to where it
stopped, or close to where it was going. Decision 0009, on the tolerance of one function, does not say.

The post measured that the first is much stricter than it looks. An L-BFGS in the textbook's form that copies
SciPy's choices takes SciPy's steps: with nimarray, on three targets, it ends within 3e-12 of scikit-learn's coefficients.

## Decision

- **The optimiser is L-BFGS in the textbook's form**, two loops over the last ten steps, with no matrix and no Cholesky
  decomposition. Bounds are left out. Everything else is SciPy's: the first step, the search along a direction (MINPACK-2's, with
  the constants of L-BFGS-B), what is remembered and forgotten, and the two rules that stop it.
- **A fit that converged within scikit-learn's hundred steps is compared with scikit-learn's own answer**: the same number of steps, give or take one, and
  coefficients within 1e-6 of the largest.
- **Every fit that stopped because its slope was small is also compared with the lowest point**: no further from it than twice the largest slope times
  the *reach* of the fit. The reach is the largest row sum of the inverse of the second derivatives at the lowest point, and the files of
  answers keep it. This check needs nobody's walk, and holds for any optimiser.
- **A fit that ran out of steps is compared by neither.** The test asks that both ran out.
- The loss and its gradient at a given point are compared before any fit, since a mistake there shows best without a walk.

**Pietro's answer**, 25 December 2026, asked whether within 1e-6 of scikit-learn's coefficients is the right line for "the same fit": "yes to same fit".
The form of the optimiser and the check against the lowest point were chosen by the agents.

## Consequences

- A test that fails says which half is wrong: the walk (the first check alone), or the loss (both).
- When SciPy changes its walk, the first check breaks and the second does not. The answers are then written again, with the new pin.
- The first check does not hold for long walks. On a fit of 300 steps, scikit-learn on two machines differs by more than 1e-6 itself.
- The search is a port of SciPy's code (BSD-3-Clause), and is named in `NOTICE`.
