---
title: The step The concepts measures compile time and the cost of dispatch, once
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0015 chooses the backend at run time and reaches it directly. It rests on Burn's
numbers (rebuilds "up to 15× faster" without the backend as a type parameter), not on ours.
After the quiz the coordinator proposed to measure it here too. Pietro answered the other two
proposals with an ok and this one with "I am not sure I understand". It was explained to him
(the step times, once, the compile time with the backend in the type against run time, and the
cost of an operation on tiny arrays with a direct call against a table, and records both
numbers), and he answered: "Yes".

## Decision

The step *The concepts* measures two things, once, and puts the numbers in its post:

- **The time to compile a small program** that uses arrays, written the way decision 0015 says
  (one array type, the backend chosen at run time) and, for comparison, the way decision 0002
  first said (functions generic over the backend), on Nim and on Nimony.
- **The cost of one operation on a tiny array**, such as adding two arrays of four numbers,
  reaching the backend directly and, for comparison, through a table of functions. On a large
  array the arithmetic is nearly all the time; on a tiny one, finding the backend is the
  largest share, so that is where the way of reaching it would show.

## Consequences

- It answers the question the post *How other languages do arrays* first asked: should the
  step measure compile time. Yes.
- It is one measurement, not a benchmark kept up to date.
- If the numbers contradict decision 0015, that is a new record, not a quiet change.
