---
title: The element type of an array is a value, its dtype, not a part of its type
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

An array library in a typed language chooses where the element type lives. In Arraymancer it is
in the type: `Tensor[float32]` and `Tensor[int]` are different types, and the compiler writes
fast code for each. In NumPy and in the Array API standard it is a value: an array has a `dtype`
attribute, and functions such as `astype`, `result_type` and `can_cast` work on dtypes when the
program runs.

The post [Tensors and arrays in Nim](../devlog/tensors-and-arrays-in-nim/) found that this
choice has a history in Nim. Arraymancer's author wrote in 2023 that he would remove the `T` of
`Tensor[T]`, and in 2026 his new library, Tensorcery, did: its design document names "the
datatype is part of the public static type" as the first lesson from Arraymancer, because a
file read when the program runs holds a type the compiler cannot see. The other side was put in
the same forum thread: a loop over floats must be written for floats somewhere, and a fixed
list of dtypes cannot hold a user's own element type, such as a number with a unit.

The post asked Pietro which one nimarray takes. On 24 December 2026 he answered: dtype.

## Decision

- An array of nimarray has one type whatever it holds. What it holds is its `dtype`, a value
  that can be read, compared and passed around when the program runs, as the standard says.
- The concepts ask a backend for a `dtype`, not for a generic parameter. Functions of the
  standard that take or return a dtype (`astype`, `result_type`, `can_cast`, `finfo`, `iinfo`,
  the `dtype` argument of the creation functions) are written with that value.
- The dtypes are those of the standard: `bool`, the eight integers, `float32`, `float64`,
  `complex64`, `complex128`.

## Consequences

- Reading a file, the bridge to Python and the C ABI of a backend (decision 0003) need no
  generic: the descriptor that crosses carries the dtype as a number.
- A mismatch of element types is found when the program runs, not when it compiles. The tests
  and the referee carry what the compiler no longer checks: the dtype of every result is
  compared with NumPy's (decision 0009).
- Inside a backend the loops are still written per element type: a backend chooses the loop from
  the dtype once per call, not once per element. How that is written so that Nim and Nimony both
  accept it, and what it costs, is the first thing the step *The concepts* measures.
- An element type outside the standard's list (a number with a unit, a string) has no place in
  this design. If it is wanted later, it is a new decision.
- The bridge to Arraymancer maps each `Tensor[T]` to the dtype of its `T`, and refuses a `T`
  that has none.
- Not decided here: whether assignment copies or shares. Pietro is deciding it apart.
