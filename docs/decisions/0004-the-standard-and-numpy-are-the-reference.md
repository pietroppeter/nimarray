---
title: The Array API standard says what exists, NumPy says the values; no OpenSpec for now
domain: The reference
status: accepted
date: 2026-12-23
---

## Context

Pietro's other libraries say what the code must do in two ways. nanuq and tabelline write every
behaviour as an OpenSpec requirement with an example that runs. gleam-in-nim and nimaki follow a
pinned reference, and a referee compares the Nim with it. nimarray designs its own interface,
but most of what its functions must do is already written: the Array API standard lists about
180 functions and their rules, and NumPy returns the values that SciPy and scikit-learn expect.
Asked on 23 December 2026, Pietro chose the second way, without OpenSpec.

## Decision

- The Array API standard, at the version of `reference/PIN`, says which functions exist, their
  names (in camelCase), arguments and rules. NumPy, at the version of the pin, says the values.
- When nimarray and NumPy disagree on a value, nimarray is wrong, unless a decision record says
  the difference is wanted.
- What the standard does not say (the concepts, the C ABI, how a backend is chosen) is decided in
  these records.

## Consequences

- A referee compares nimarray's values with NumPy's on both compilers (step `reference`), and a
  coverage map shows each function of the standard and where it stands.
- NumPy's values are written to files by a Python script and committed; CI does not run Python.
- OpenSpec and a backlog can come later, when behaviour that neither reference covers is agreed
  twice in words.
