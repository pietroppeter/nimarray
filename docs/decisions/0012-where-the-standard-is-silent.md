---
title: Where the standard is silent, NumPy decides, except uint64 with a signed integer
domain: The reference
status: accepted
date: 2026-12-24
---

## Context

The Array API standard leaves some behaviour undefined on purpose, because the libraries it
standardises disagree (the post
[The Array API standard](../devlog/the-array-api-standard/#what-is-left-out-on-purpose) lists
them). NumPy defines all of it. Decision 0004 says NumPy decides the values; it did not say
whether NumPy also decides where the standard chose silence. Three gaps cannot stay open in
nimarray, because every expression needs a result type and every slice is one thing or the other:

1. an integer array with a floating-point array: NumPy gives `float64`;
2. `uint64` with a signed integer: NumPy gives `float64`, since no integer type holds both;
3. a slice: NumPy gives a view on the same memory, and the standard only warns against
   changing an array that may be shared.

The post asked Pietro, with a suggestion: follow NumPy for 1 and 3, refuse 2. On 24 December
2026 he answered "3 yes" to that suggestion, as item 3 of a list in the project chat. In the
same message he chose that an array's element type is a field read when the program runs
("dtype"), which is decision 0011.

## Decision

- **Integer with float follows NumPy.** The result type of mixing an integer array and a
  floating-point array is NumPy's, at the version of the pin. So is bool with a number.
- **A slice is a view**, as in NumPy, in the reference implementation.
- **`uint64` with a signed integer is refused.** nimarray does not turn two integers into a
  float silently: the operation is an error, and the conversion is written out by whoever wants
  it. The suggestion said "at compile time". With the element type known only when the program
  runs, the refusal is an error raised then; where a backend or a typed wrapper knows both
  types when compiling, it may refuse earlier (decision 0011). Asked whether an
  error at run time is what he wants, Pietro confirmed it the same day.
- For every other gap of the standard, NumPy decides, as decision 0004 says, until a record
  says otherwise for that gap.

## Consequences

- The promotion table of the step `concepts` is the standard's table, plus NumPy's answers for
  mixed kinds, minus `uint64` with `int8` to `int64`. The referee compares result types with
  NumPy's everywhere except there, where it expects the error. This is a wanted difference from
  NumPy.
- SciPy's and scikit-learn's code, which mixes integers and floats freely and relies on views,
  ports without a cast at every line.
- Code written against nimarray's concepts still must not rely on a slice being a view: a GPU
  or a tracer backend may copy. Only the reference implementation promises it.
- A Python or Nim number beside an array keeps the standard's rule: it takes the array's type.
