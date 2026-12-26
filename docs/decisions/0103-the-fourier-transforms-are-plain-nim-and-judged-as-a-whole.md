---
title: The Fourier transforms are plain Nim, and judged as a whole
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what a user types
look: "`fftn(x, axes = [0, 1], s = [8, 8])` has `axes` before `s`, where NumPy has `s` first. By name, as the standard asks, both orders work; by place, a line copied from NumPy fails in nearly every case. The other way is NumPy's order, which does not compile on Nimony today when `axes` is given alone."
---

## Context

The standard's `fft` extension has fourteen names. NumPy has them under a prefix, `np.fft`, and computes them with PocketFFT, in C++. Three things had to be settled: how they are typed, where they are
computed, and when an answer is right. NumPy's own last digits depend on how it splits a length into passes, which no other library has to copy.

## Decision

- **No prefix.** `import nimarray` gives `fft`, `rfft`, `fftn`, as it gives `svd` and `eigh`.
- **`n`, `axis` and `norm` are optional arguments**, with the standard's defaults. Along several axes there are three forms: `fftn(x)`, `fftn(x, axes)` and `fftn(x, axes, s)`. `s` comes with `axes`, as the standard asks,
  and after it: on Nimony the other order stops the compiler for `fftn(x, axes = [0, 1])`.
- **An axis named twice fails**, where NumPy transforms it twice.
- **Complex numbers into `rfft`, `rfftn` or `ihfft` fail**, as in NumPy.
- **Plain Nim outside the backends**, as the decompositions (decision 0097): one code for every backend and target, nothing borrowed (decision 0093). `float32` is computed with `float64` and rounded at the end.
- **An answer is measured as a whole.** Every number of a transform is a sum over the whole signal, so its error is as large as the largest number's, also where the number itself is nearly zero. The referee allows 8 epsilons of the largest
  number of the answer. Measured against sums in 80 bits, NumPy is up to 3.3 away and nimarray up to 3.4.
- **A signal has the same bits alone and in a stack**, on any axis.
- A zero of an answer is `0.0`, never `-0.0`.

## Consequences

- A test that compares a transform with NumPy's allows for the largest number, not digit by digit.
- The points of the circle are worked out again in every call. NumPy keeps those of the last lengths; here that would be a hidden global, for each thread.
- A backend with a transform of its own, such as one on a GPU, would need a request for it. There is none until such a backend asks.
