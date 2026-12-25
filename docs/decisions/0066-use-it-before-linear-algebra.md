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

So phase 4, the usage phase, comes before phase 3.

**Ours, open to Pietro's review.** The steps of the phase and their order, which are in the same post. And
the phases keep their numbers, though they are no longer in order: posts, records and milestones already name them.

## Consequences

- Linear algebra is planned again when the usage phase ends, from what it called and where a fit spent its time.
- What to borrow, the library's first dependency, is decided then, and not now.
- What needs a decomposition waits: PCA, least squares, Gaussian processes. So does what needs a Fourier transform, `scipy.signal`
  among it.
