---
title: A complex array is pairs of floats, and its parts are views
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: A complex number is written `1 + 2'j`, and to compare, sort or cast complex numbers to real ones fails. The other way for the second: compare the real parts first, as NumPy does.
---

## Context

The step *Complex numbers* adds the dtypes `complex64` and `complex128` on Nim 2, on Nimony and on
JavaScript. The post [Complex numbers, for two compilers and a browser](../devlog/complex-numbers/)
timed three ways to store them, asked the same hard cases of NumPy, C and the two `std/complex`,
measured how far NumPy moves from itself, and typed three formulas in a try-out that runs on the
three targets.

- **Pairs in one buffer of floats** are what NumPy, C, PyTorch, numpy-ts and stdlib-js have. Two
  buffers are faster where only one part is read or a small array is multiplied on C, slower on a
  large Fourier transform. A seq of objects costs the same on C and two to seven times as much in
  a browser for a sum or a product.
- **The arithmetic of `std/complex` is not NumPy's** on either compiler: a quotient of large numbers is
  zero, `sqrt` takes the wrong side of its cut.
- **NumPy's product is not one value.** It changes with the processor, by up to one epsilon of the
  modulus of the answer, while one part can be off by many units in the last place.
- **The standard defines no order** for complex numbers. NumPy compares real parts first.

## Decision

Proposed by the thread that did the research, and open to Pietro's review.

- **Storage.** The buffer of a complex array is the `seq[float32]` or `seq[float64]` that the
  library already has: real, imaginary, real, imaginary. Strides and offset still count items
  (decision 0021), so a loop over floats doubles them. No complex type is stored.
- **`real(z)` and `imag(z)` are views** on the CPU backend, with twice the stride, as in NumPy. For that, an
  array has its own dtype beside its buffer's.
- **The arithmetic is ours**, ported from NumPy: the textbook product, NumPy's quotient, and for the
  other functions its `npy_math_complex.c.src`, taken from FreeBSD. Each product is rounded by
  itself: on JavaScript for `complex64`, and on C by telling the compiler not to fuse.
- **The referee compares a complex number whole.** Its tolerance is in epsilons of the modulus,
  beside the one in units in the last place. Products are stored from NumPy running without the
  fused instruction and compared to the bit.
- **One number is `Complex[float]` of `std/complex`**, which has the same two fields on both
  compilers. It is typed `complex(1.0, 2.0)` or `1 + 2'j`. `complex(re, im)` takes two arrays too.
- **`<`, `maximum`, `sort`, `argmax` and the like fail on complex numbers**, and so does a cast to a real
  dtype: `real(z)` or `abs(z)` says which number is meant.

## Consequences

- Adding, subtracting, negating and copying are the loops of a float array with one more axis of
  length 2. Summing is not: NumPy adds a complex array with four running totals and not eight.
- Where NumPy answers with its order, nimarray fails: a wanted difference (decision 0004).
- `Complex64` in Nim's library is two 64-bit floats, NumPy's `complex128`. The library never
  exports the names `Complex32` and `Complex64`.
- A backend may store complex numbers otherwise: a backend is reached by its requests, not by its
  memory. One that crosses a C ABI (decision 0003) gets what C expects.
- To go to two buffers later would touch the CPU backend and nothing a user types, except that
  `real(z)` could stay a view and `z` could no longer be handed to C as it is.
