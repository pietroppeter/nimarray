---
title: Missing values are a layer on top of Array; in an array of floats, NaN stands for one
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: An array has no missing values: among floats a NaN stands for one. The other way: a mask inside every array, which NumPy tried and took out.
---

## Context

The side quest [A number that is not there](../devlog/a-number-that-is-not-there/) read how arrays
have said that a value is missing: a number that means "no number", NaN, or a mask beside the numbers. It
was taken while Pietro was away, and is open to his review. What it found:

- NumPy had missing values inside its array from August 2011 to June 2012, and took them out before a release: its
  developers had not agreed on whether a missing number is unknown or to be skipped, nor on how to store it.
- The Array API standard lists masked arrays and missing data as out of its scope. Data frames keep a mask of
  their own; MArray puts one around any array of the standard, from outside.
- scikit-learn and SciPy, which nimarray wants to serve, use NaN, and skip it when asked.
- A masked array was written in fewer than forty lines on nimarray's public functions. It gives the answers of
  `numpy.ma` on both backends and on the three targets, and needed nothing the library lacks.
- What a NaN carries in its bits (R writes 1954 there) changes with the compiler's options and is lost in JavaScript.

## Decision

- **`Array` has no missing values**: no mask inside, and no dtype with one. It is the same line as names for axes (0024).
- **In an array of floats a missing number is a NaN**, and the library treats it as any NaN: it spreads through
  arithmetic and reductions, a comparison with it is false, and it is skipped only when the formula says so
  (`x[not isnan(x)]`, `sum(where(isnan(x), 0, x))`).
- **nimarray gives no meaning to the bits a NaN carries**, and promises nothing about them.
- **A masked array is a type of its own**, holding two arrays, in a package beside nimarray if someone needs it.

## Consequences

- Nothing changes in `src/` or in the public interface.
- Integers and bools have no missing value: a user keeps a mask, or converts to floats.
- A sum that skips costs about twelve times a plain one today. A reduction that takes a mask would be useful for this and
  for more; the step *Faster loops* tries it.
- Functions such as `nansum`, or a masked array as a module of nimarray, can come later in a record of their own without breaking a
  program. When scikit-learn and SciPy are tried on nimarray, that step says where the formulas that skip NaN live.
