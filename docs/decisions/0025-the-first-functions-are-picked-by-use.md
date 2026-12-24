---
title: The first functions are picked by use
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

The roadmap had a step, *The first thirty functions*, whose list was a guess: what a logistic
regression needs. The post [Where arrays are used](../devlog/where-arrays-are-used/) then read
the source of 44 libraries that use arrays and ranked every NumPy name by how many of them
write it, with its name in the standard. 76 names are used by half of the libraries or more;
53 of those are in the standard under the same name and 15 under another.

The post asked Pietro whether the step should take its list from that ranking, and
recommended yes: it replaces a guess with a measure, and the step had not started.

## Decision

Pietro, 24 December 2026: "Ok with recommended approach".

The functions nimarray builds first are taken, in order, from the ranking in
`docs/devlog/data/where_arrays_are_used/survey.json`, in the standard's spelling. What a
logistic regression needs and the ranking puts lower (a matrix product, indexing) is added,
because milestone M2 depends on it.

## Consequences

- The step *The first thirty functions* on the roadmap says so, and starts with creation, the
  reductions, `where`, `concat`, `isnan` and the types.
- The ranking counts places in source, not calls, and cannot see methods on an array
  (`a.sum()`). It orders the work; it does not say that a function lower down is unimportant.
- When the survey is run again on newer versions, the order of what is not yet built may
  change. What is built stays.
