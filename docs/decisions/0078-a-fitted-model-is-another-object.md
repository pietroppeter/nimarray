---
title: A fitted model is another object
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: "`fit` gives back what was learnt, and `predict` belongs to that. The other way is scikit-learn's own: one object that `fit` changes, and an error when it is asked before it has learnt."
---

## Context

In scikit-learn a model is one object. It is made with its settings, `fit` writes what it learns into it, and gives the same object back. What was learnt has an underscore at the end,
`coef_`, to tell it from a setting. Asked to `predict` before `fit`, it raises `NotFittedError` when the program runs.

The logistic regression in `examples/scikit_learn/` is the first of these written with nimarray. Whoever writes the next one will copy its shape. Nim does not allow a name that ends with
an underscore, and has types that are checked before the program runs.

## Decision

1. **The settings and the fitted model are two types.** `logisticRegression(alpha = 0.1)` makes the settings. `fit(X, y)` leaves them as they are and gives back a fitted model, which has
   `predict` and what was learnt. The line `logisticRegression().fit(X, y).predict(new)` is the same as in Python.
2. **Names are scikit-learn's in camelCase**, without the last underscore: `coef_` is `coef`, `n_iter_` is `nIter`, `predict_proba` is `predictProba`.
3. **A warning becomes a question.** Where scikit-learn warns that a fit ran out of steps, the fitted model answers `converged` and says why it stopped, in `why`.
4. **The answers are scikit-learn's, except where it has lost all the digits.** `predictLogProba` is computed from the scores and stays finite where scikit-learn takes the logarithm of 0.

## Consequences

- Asking a model that has not learnt does not compile. The settings can be fitted many times, on different rows, and no fit changes another.
- `model.fit(X, y)` on a line of its own, as many Python programs have it, does not compile either: Nim asks for the result to be used. It is `let fitted = model.fit(X, y)`.
- A warm start, which begins from the last fit, would be an argument of `fit`. It is not written.
- These are rules for examples. The library itself has no models.
