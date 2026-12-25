---
title: A loop runs over plain rows, and an operator writes over an operand nobody else holds
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what stays inside
look: The library's loops check the whole walk before it starts, and no index inside it, in any build. The other way: a check for each index in a debug build, and slower loops there.
---

## Context

Two steps of phase 2 are about speed, *No temporaries* and *Faster loops, and what is left*. The
post [How array loops get fast](../devlog/how-array-loops-get-fast/) read how eleven libraries
and languages do it, measured their ideas by hand on C, on Nimony and in a browser, and tried
the two best ones in a copy of the library, which passed the library's tests on Nim 2.

Three facts weigh on the choice.

- **The dtype and the backend are values** (decisions 0011 and 0015), so an expression's loop
  is not known when the program is compiled. Eigen and Julia join loops because their types
  say what is in an array.
- **What slows the loops is in how they are written.** They read each number through a
  reference and check each index, so gcc cannot do several items at a time.
- **Nim 2 on C and Nimony count references.** An operator that takes its operands as `sink` can
  ask whether anybody else holds one, as NumPy does. JavaScript has no count.

## Decision

Proposed by the thread that did the research, and open to Pietro's review.

1. **A loop of the CPU backend is a small procedure over plain rows** (`openArray`), called once
   per run, with its checks off. Its caller checks the two ends of the run, once. Integers that
   only wrap around are computed at their own width.
2. **An operator takes its operands as `sink`, and writes its answer over one that nobody else
   holds**: the array and its buffer have one owner, it is a whole array in order, not
   read-only, and it has the dtype and the shape of the answer. Anything else gets a new array,
   and so does every operation on JavaScript. What a program can see does not change.
3. **`a += b` writes into `a`** with the same loops, after a copy of `b` when the two overlap.
4. **A backend that records runs its operations 1024 items at a time.** It is for the tape, not
   for the CPU backend.
5. **Not now**: one loop written when the program is compiled, vector instructions written by
   hand or chosen when the program runs, typed arrays or WebAssembly in the reference
   implementation, threads.

*No temporaries* does the first four, in this order. *Faster loops* takes the first to the other
loops: comparisons, functions of one array, conversions, reductions.

## Consequences

- A program built with `-d:release` gains the most: today it pays for a check at every item.
- With the checks off, a mistake in the arithmetic of a view would read memory that is not the
  array's. The check of the two ends of a run is what stands in the way, so it stays on
  in every build, and has tests of its own.
- Asking for the owners of a reference is `isUniqueRef` on Nim 2, whose documentation warns that
  the answer may depend on the compiler. Nimony at the pin has no public name for it. The
  question goes in a compatibility module, and the thirteen cases of the post become tests on
  both compilers.
- A browser keeps its temporaries. Its loops are the first thing to make faster there.
- `exp` and its like stay several times slower than NumPy's on a recent processor. Something
  borrowed can close that gap later (decision 0006), with other last bits.
