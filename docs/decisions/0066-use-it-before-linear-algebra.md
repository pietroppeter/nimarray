---
title: The library is used on scikit-learn and SciPy before linear algebra is built
domain: How we work
status: accepted
date: 2026-12-25
---

## Context

Two phases could follow phase 2, and neither needed the other: linear algebra and Fourier
transforms, next on the roadmap until now, or using the library on a piece of scikit-learn and a
piece of SciPy. The post [Two ways from here](../devlog/two-ways-from-here/) set out both orders, what each
delays, and a recommendation: use it first.

## Decision

Asked "What comes next: linear algebra, or first using the library on scikit-learn and SciPy?",
Pietro answered on 25 December 2026: "using".

The usage phase is phase 3 and ends with milestone M4. Linear algebra is phase 4 and ends with M5.

**The numbers follow the order.** The agents had left the phases their old numbers, because posts and records already named them. Pietro,
reviewing the post of milestone M3 on the same day: "No, change number of phases and milestones so that it follows the order. Fix where
appropriate". So the numbers were changed everywhere, in the older posts and records too.

**Ours, open to Pietro's review.** The steps of the phase and their order, which are in the same post.

## Consequences

- Linear algebra is planned again when the usage phase ends, from what it called and where a fit spent its time.
- What to borrow, the library's first dependency, is decided then, and not now.
- What needs a decomposition waits: PCA, least squares, Gaussian processes. So does what needs a Fourier transform, `scipy.signal`
  among it.
