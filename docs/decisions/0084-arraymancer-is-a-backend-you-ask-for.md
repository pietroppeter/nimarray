---
title: Arraymancer is a backend that a program asks for
domain: The design of the library
status: accepted
date: 2026-12-25
touches: what a user types
look: The backend is in nimarray's package, and Arraymancer is not among what nimarray requires. The other way is a package of its own, nimarray_arraymancer, which requires both.
---

## Context

Pietro asked to try Arraymancer as a backend, and whether it fits in a 0.1. It works: the whole suite passes on arrays whose
numbers are Arraymancer's tensors (the post *Arraymancer as a backend*). What is left to choose is where it lives and what a program
does to get it. Decision 0006 says that the library has no package dependency, and that what is borrowed has a plain Nim default. Decision 0037 lets a
program add a backend when it is built.

## Decision

- **The module `nimarray/backends/arraymancer` is part of nimarray**, and nothing in nimarray imports it. A program that wants it has
  Arraymancer installed, lists the backend (decision 0037) and builds with the flags of `tools/arraymancer.sh`. `bkCpu` stays the default.
- **An array of this backend is a tensor.** `asTensor` and `fromTensor` go from one to the other on the same numbers.
- **The answers are NumPy's.** What is computed for each item is nimarray's; Arraymancer has the storage, the loops over floats and `int64`,
  the threads and the matrix product. Its own `sum` is not used, because it adds in another order.
- **It is held to the referee**, with the whole suite, against the commit of Arraymancer in `tools/arraymancer.sh`.
- **It ships in a 0.1.x**, since it changes nothing that a program types today. Decision 0077 (proposed) says that a patch only fixes; it may also add
  what a program has to ask for.

Pietro chose this on 25 December 2026, with 0.1.2 as its release, over a package of its own and over leaving it for later.

## Consequences

- `nimble install nimarray` brings what it brought before.
- Another version of Arraymancer can break the backend, and a user would see it before we do: the module uses some of its internal modules.
- The CPU backend keeps its own loops: they are what runs on Nimony, in a browser and without a package.
- A fast product without Arraymancer is still the step *What to borrow*.
