---
title: A float that an integer cannot hold becomes the nearest integer it can
domain: The reference
status: proposed
date: 2026-12-24
touches: what a user types
look: 300.0 as an `int8` becomes 127 and a NaN becomes 0, with no error. The other way: fail, so that nothing wrong gets through; a backend that records would then fail later and elsewhere, and a GPU cannot.
---

## Context

`astype` turns an array of floats into integers by cutting the fraction off: 1.9 becomes 1.
Some floats have no such answer: 300.0 for an `int8`, minus one for an unsigned integer, an
infinity, a NaN. The Array API standard says that the cast of a NaN or an infinity is
implementation-dependent, C leaves every one of them undefined, and NumPy passes C's answer on,
with a warning. Decision 0004 says NumPy says the values; here it says two. NumPy 2.5.5, on one
machine, casts -3e9 from `float32` to `uint32` as 1294967296 when the number is alone in its
array and as 2147483648 when it is in a longer one
(`docs/devlog/data/casts_and_limits/numpy_casts.json`). nimarray has no warnings.

Three ways were weighed:

1. **Fail**, with `ArrayError`. Nothing wrong gets through. But no function of nimarray fails on
   the numbers of an array one by one today (an integer divided by zero is 0, a large one wraps
   around), a backend that records would fail later and elsewhere, and a GPU cannot do it.
2. **What NumPy gives on an x86 machine.** It is the reference on the machine that wrote the
   reference values, and noise on another.
3. **The nearest integer the dtype has, and 0 for a NaN.** One rule, the same on the three
   targets, and the one Rust chose for `as` when it stopped leaving this undefined.

Pietro had handed the choices of the night to the agents ("Keep working and take decision
yourself. I will review tomorrow", 24 December 2026). This one was made by the thread that built
the step, and is open to his review.

## Decision

- The fraction is cut off, towards zero, as NumPy and the standard say.
- A float above the integer's range becomes its largest integer, one below it its smallest: 300.0 as
  `int8` is 127, -1.9 as `uint8` is 0. An infinity follows the same rule. A NaN becomes 0.
- It holds for every backend and target. The referee has no case outside the range;
  `tests/test_casting.nim` has them.
- An integer cast to a smaller integer still wraps around: there NumPy has one answer, and this
  record does not touch it.

## Consequences

- A wanted difference from NumPy, only where NumPy's own answer is not defined. Code that
  counted on -1.0 becoming 255 in a `uint8`, as it does on x86, has to cast to an `int64` first and
  then to `uint8`.
- A mistake in a scale (a picture multiplied by 256 instead of 255) gives white where NumPy
  gives black, and no error. Whoever wants the error asks before casting:
  `toBool(all(isfinite(x)))`, and `iinfo` for the limits.
- Changing the answer later is a change to two small procedures (`floatToSigned` and
  `floatToUnsigned` in `kernels.nim`) and one test.
