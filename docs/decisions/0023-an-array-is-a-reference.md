---
title: An Array is a reference
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0018 made `Array` "an object with a variant part". Decision 0014 says `b = a` shares
the numbers. The step *The concepts* found that Nim's JavaScript backend copies an object each
time it is returned through another, and left "hold the numbers behind a ref" to this step.

This step measured it. With `Array` a plain object holding a shape and strides, adding two
arrays of four numbers took 4.7 microseconds on Node: nearly all of it was copies of the
array's shape and strides, made at every return on the way out of the library. On C the same
copies were allocations.

## Decision

- **`Array` is a `ref object`**, still with a variant part, one branch per backend
  (decision 0018). Handing an array on, returning it, or writing `b = a` copies one reference.
- **The CPU backend's own array is a reference too, and is never changed once made.** A view is
  a new small object (a shape, strides, an offset) that points at the same buffer.
- What `b = a` means does not change: both names read the same numbers (decision 0014).

## Consequences

- Adding two arrays of four numbers on Node went from 4.7 to 1.6 microseconds (`docs/devlog/data/the_reference_cpu_backend/`).
- `var a: Array` with nothing assigned is `nil`, and using it stops the program, as an
  unassigned name does in Python.
- `a == b` on two arrays asks whether they are the same object. Comparing numbers is `equal`.
- `setItem` and `a.writeable = false` still take a `var`: a `let` array cannot be written
  through its own name, though it can through another (decision 0014).
- Proposed by the step and accepted by Pietro on 24 December 2026, on a card that asked about 0021, 0022 and 0023 together: "Accept all three".
