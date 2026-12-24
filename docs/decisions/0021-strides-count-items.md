---
title: Strides count items, not bytes
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

An array of the CPU backend is a way to read a buffer: a shape, an offset, and for each axis a
stride, how far one step along it goes in the buffer. NumPy counts strides in bytes, because
its buffer is a block of bytes that a dtype gives meaning to. The side quest
[Pictures of an array](../devlog/pictures-of-an-array/) left the choice to the step *The
reference CPU backend*: bytes, as NumPy, or items.

The CPU backend's buffer is not a block of bytes. It is a `seq` of the dtype's own type
(`seq[int8]`, `seq[float64]`), because the reference implementation uses no pointer and no
`cast`, so that it also runs on Nim's JavaScript backend (decision 0008), where a number has no
address. Such a buffer is indexed by item.

## Decision

- **A stride is a number of items.** A fresh array of shape `(2, 3)` has strides `(3, 1)`
  whatever its dtype; NumPy's are `(24, 8)` for `float64` and `(3, 1)` for `int8`.
- **The offset is a number of items too**: the position in the buffer of the first item.
- `strides(a)` and `offset(a)` say so in their documentation, with how to compare with NumPy
  (divide NumPy's strides by its `itemsize`).

## Consequences

- The arithmetic of views is the same on every dtype and has no division.
- What NumPy's byte strides allow and these do not: reading a field of a record array, or one
  half of a complex number, as a view. Complex dtypes are not built yet; when they are, the
  real and imaginary parts as views need their own answer.
- The step *The backend behind a C ABI* hands a buffer to C as a pointer with strides. There it
  multiplies by the item size, in one place.
- The tests compare shape, strides and offset with NumPy's, divided by the item size, on 1096
  chains of views (`reference/chains.nim`).
- Proposed by the step and accepted by Pietro on 24 December 2026, on a card that asked about 0021, 0022 and 0023 together: "Accept all three".
