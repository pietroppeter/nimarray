---
title: Nothing is borrowed for speed yet
domain: The design of the library
status: accepted
date: 2026-12-25
---

## Context

On large tables our plain linear algebra is slower than NumPy's, which borrows the work from OpenBLAS. The post *What to borrow for speed* measured the
gap and who meets it. On one thread, the eigenvectors of a symmetric table of 500 columns take 27 ms with OpenBLAS and 98 ms with our trial, 74 with the
processor's wider registers; a system of 2,000 equations takes 135 ms and 686. scikit-learn's 281 examples decompose 438,370 tables, and 179 of them have
more than 200 columns and rows, in 13 examples. The post laid out four ways to borrow: nothing, another backend, a switch in our backend, a copy inside.

The choice is costly to take back, so it was made with a decision quiz (decision 0013), on 25 December 2026. Each round gave Pietro one fact and three
options, each with what follows from it. He answered each with the number of an option.

1. *Fact: few programs decompose large tables, and when one does, that is what it waits for. Who pays for them?* The options were: as fast as NumPy with
   the user doing nothing; full speed for who asks, through another backend or an installed library; three to five times slower is fine for now. He chose
   **the third**: three to five times slower is fine for now. He was told afterwards that the count had grown from 21 large tables to 179, and kept his answer.
2. *Fact: NumPy carries its fast library inside, so it works for everybody; a library the user installs costs us nothing, and does not load for some.
   Where do we send someone who wants full speed?* The options were: to a backend on the library of their machine; to a backend that carries its own
   copy; nowhere yet. He chose **the third**: nowhere yet, the docs say large decompositions are slower, and we look again when someone asks.
3. *Fact: in a browser nothing can be installed. NumPy's plain copy of LAPACK as WebAssembly is 90 KB and 4 to 5 times faster than our JavaScript trial,
   which is the old order; it is 170,000 lines of C we would carry. What do we do there?* The options were: carry the copy as an optional piece; try our
   own new order in JavaScript first; nothing. He chose **the third**: nothing, the browser is as fast as plain Nim makes it.

## Decision

- **nimarray borrows nothing for speed for now**, on C and in a browser: no BLAS, no LAPACK, no copy of either inside, no switch in our backend that
  links one.
- **Large decompositions are plain Nim**, and three to five times slower than NumPy's is accepted. The documentation says so.
- **We point nobody to a faster library yet.** The Arraymancer backend stays what decision 0084 made it; reaching a LAPACK through it is not something
  the library offers or documents.
- **The question is opened again when someone asks**, and at the step `ready-made-libraries`, with this record and the post's measurements as the start.

## Consequences

- `src/` keeps having no package dependency (decision 0006), and our backends stay as decision 0088 says.
- The steps that build the decompositions write them plain, in blocks on our own matrix product, starting from the post's trials (`wider.nim`,
  `solve.nim`): that is where the speed we can have without borrowing is.
- Whether the processor's wider registers belong in our backend is not settled here: it is the question of the step `wide-product`.
- The benchmark will show large decompositions several times behind NumPy, and its page says why.
