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
- What is decided is the reference implementation, the first backend to follow the rule.

**Open: does the rule bind every backend?** Pietro asked whether this is only about the
reference implementation, and has not settled it in his own words. There are two readings.
One: whether `a[0]` changes after `b = a; b[0] = 9` is visible to the user's program, so every
backend must share, or the same program gives different numbers on different backends. The
other: the standard leaves it to each library, a tracer has no writes and a GPU backend may
copy, so the concepts promise nothing and portable code never writes through a second name
(what decision 0012 says of slices). Until he chooses, the concepts promise nothing, and the
step *The concepts* brings him the choice with what each reading costs a backend.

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
