---
title: In the reference implementation assignment shares; a copy is asked for, and an array can be marked read-only
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

In Nim, `b = a` copies a `seq`. An array library chooses whether `b = a` copies an array or
gives a second name to the same numbers. The post
[Tensors and arrays in Nim](../devlog/tensors-and-arrays-in-nim/) found the history: Arraymancer
started with copies in 2017 ("it avoids a lot of beginners gotchas") and moved to sharing eight
months later, in v0.3.0, because copies of large tensors were too dear and code from NumPy was
hard to port. NumPy shares. The Array API standard leaves it to each library and tells portable
code not to change an array that may be shared.

Pietro decided it on 24 December 2026, in a quiz of three rounds. Two facts were put to him.
A slice is a view in the reference implementation (decision 0012), so if `b = a` copied, an
array and a slice of it would follow opposite rules: "Yes this push to share (which honestly I
am already convinced is the way to go)". And against sharing: `let a`, then `var b = a`, then
`b[0] = 9` compiles and changes `a`, so `let` no longer protects the numbers. Offered an
explicit copy, a read-only mark, or only a page that explains it, he chose the first two:
"Both copy and a way to mark an array read only looks nice".

## Decision

- In the reference implementation, `b = a` shares: both names see the same numbers, as a slice
  does, and as in NumPy.
- A copy is asked for by name. The standard's `copy` argument (`asarray(a, copy = true)`,
  `reshape`, `astype`) and a plain `a.copy()` give an array that shares nothing.
- An array can be marked read-only. A write through any name of a read-only array fails, as
  with NumPy's `flags.writeable = False`.
- This is about the reference implementation only. Pietro, asked which of two readings he
  meant (a rule for every backend, or the reference implementation with the concepts promising
  nothing): "Back to sharing: reference only". Another backend may copy, or have no writes at
  all, so code written against the concepts does not rely on two names sharing.
- nimarray's own functions never change their inputs, unless the name of the function says so.
  Pietro accepted this rule the same day. With it, sharing cannot surprise a caller of the
  library: only the user's own writes go through a second name.

## Consequences

- The tests pin it: a write through one name is seen through the other; a copy is not touched;
  a write to a read-only array fails. The referee's cases for views say the same of slices.
- `let a` protects the name, not the numbers. The page that introduces arrays says so early,
  with the example of the quiz, and shows the read-only mark as the answer.
- How the read-only mark is spelled, whether a view of a read-only array is read-only (in NumPy
  it is), and whether the failure can be found when compiling on Nimony, are for the step
  *The reference CPU backend* to work out and test.
- The bridge to Arraymancer has the same rule on both sides: sharing, and `clone` there is
  `copy` here.
