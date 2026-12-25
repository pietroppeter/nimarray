---
title: A diagonal is a view, and is written through
domain: The design of the library
status: accepted
date: 2026-12-25
---

## Context

The standard's `linalg.diagonal` returns the diagonal of a table, and leaves open whether it is a
view or a copy. In memory a diagonal is already there: one step along it is one row down and one
column to the right, so it is the same numbers read with one stride, the sum of the two.

NumPy gives that view, and marks it read-only. The reason is history: until NumPy 1.7 `diagonal`
returned a copy, and programs wrote into it without harm. When it became a view, in 1.9, it was
made read-only so that those programs would fail and not change their tables. NumPy's documentation
of `diagonal` says that in some future release it will be a view that can be written. nimarray has no such programs to protect.

Every other view here is written through: `a[1, _]`, `a.T`, `real(z)` (decisions 0014, 0029, 0053).
What a diagonal is written for is common: `diagonal(K) += alpha` is `K + alpha * I` without a second
table. scikit-learn does it with `K.flat[:: n + 1] += alpha` (kernel PCA, factor analysis and others; the post
*Products, diagonals and norms* counts the lines), since NumPy's `diagonal` refuses.

## Decision

**Pietro's answer**, 25 December 2026, asked "Should writing to diagonal(A) change A itself?" with the
two options below: "Yes, write through" (the option recommended).

- **`diagonal(x, offset = 0)` is a view wherever the backend has views**, of an array or of a view of one,
  and it can be written: `diagonal(a) += 1`, `diagonal(a)[_] = 0`, `diagonal(a)[mask] = 0` change `a`.
- It is read-only only when its array is (`a.writeable = false`, a broadcast one).
- It is a request to a backend (`diagonal`, in the concept `Shaped`), because no other request reaches a stride
  that is the sum of two. A backend without views answers with the numbers: the tape records a slice.
- The other way was NumPy's: read-only, and `a = a + alpha * eye(n)` or a function like `fill_diagonal` to write.

## Consequences

- A program ported from NumPy that relied on the failure changes its table instead. The guide and
  `llms.txt` say so.
- `diagonal` is in the lists of functions that give a view (`compat/leftside.nim`, `compat/plugins/leftside.nim`), so
  a write into the diagonal of a copy fails as it should: `diagonal(a[mask])[0] = 1`.
- There is no `fillDiagonal`: `diagonal(a)[_] = x` is it.
- The C interface has one more function, `nimarray_diagonal`, with no new number (decision 0087).
- `trace` is the sum of that view, so it copies nothing.
