---
title: Where a function has no number, the optimiser turns back
domain: The reference
status: proposed
date: 2026-12-25
touches: what stays inside
look: A place where our optimiser does not do what SciPy's does. The other way is to copy SciPy there too, and stop with "success" at a place that is not the lowest.
---

## Context

Decision 0069 copies all of SciPy's choices, so that a difference from scikit-learn means a bug. The copy was then tried on
`x - log(x)`, which is lowest at 1 and has no value at 0 and below. When the function answers infinity there, as is usual, SciPy 1.18.1 starts at 10,
stops at 5 and reports a success. When it answers NaN, SciPy arrives from one start and gives up from another (the post
[An optimiser beside SciPy's](../devlog/an-optimiser-beside-scipys/)).

The search draws a curve through the values it has. With an infinity in it the curve has no lowest place, the next length comes out as NaN, and the C code turns that into 0. The
walk then stands where it was, and standing still counts as arriving.

## Decision

1. **A look that gives no finite value, or no finite slope along the way, was too far.** The next one is half as far, and no later look of the same
   search goes as far again.
2. **A start with no finite value or slope ends the walk at once**, with a reason of its own (`lost`), which is not a success.
3. **Everywhere else the optimiser does what SciPy does.** When every look gives a finite number, these rules are never used, and the
   comparisons of 0069 hold as they are.

## Consequences

- A loss that overflows far from its lowest place costs a few more looks, and not the answer.
- The kept answers have the case `barrier`, where the test asks that SciPy still stops at 5. If a later SciPy does better, the test says so when the pin moves, and this record is looked at again.
- A function that is wrong and answers NaN everywhere ends with `lost` or `stuck`, and never looks like a fit.
