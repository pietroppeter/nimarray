---
title: A backend without 64 bits makes float32 when no dtype is asked for
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what a user types
look: "`zeros(3, bkGpu)` and `asarray([1.0, 2.0], bkGpu)` are float32, where on every other backend they are float64. The other way is that they fail until the program writes `dtFloat32`, so that nobody gets fewer digits without asking."
---

## Context

An array made without a dtype is `float64`, and whole numbers are `int64`, as in NumPy. Most GPUs that people own have no such numbers: Apple's has no
`float64`, and WebGPU, the way in that Pietro chose, has no number of 64 bits at all (the post *A GPU for narry*). So `zeros(3, bkGpu)` needs an answer.

The standard allows it. The default dtypes [may vary with the device](https://data-apis.org/array-api/latest/API_specification/data_types.html#default-data-types) when the devices of a library do not hold the
same ones, and the library must say so clearly. A program asks with `default_dtypes(device=...)`, which narry has since version 0.1 (`defaultDtypes`).

Others: MLX, for Apple's GPUs, makes `float32` and `int32` everywhere, and an array of `float64` on the GPU is an error. JAX makes 32 bits everywhere unless a switch is set. PyTorch's default is `float32` everywhere.

## Decision

- **Each backend has its default dtypes.** They are `float64`, `complex128`, `int64`, and `int64` for positions, wherever those exist: nothing changes on the backends there are.
  A backend without them has `float32`, `complex64`, `int32` and `int32`.
- **They are used wherever nobody named a dtype**: a new array, whole numbers divided into fractions, the sum of a small integer, the positions that `argsort` answers.
- **A dtype that is named is never changed.** `zeros(3, dtFloat64, bkGpu)` fails, and the message says what the backend has.
- `arrayNamespaceInfo().defaultDtypes(backend)` and `dtypes(backend)` say it to a program.
- An array that moves to such a backend is converted by the program, with `astype`, and not on the way.

## Consequences

- A program that names no dtype, or takes it from its data, runs on a GPU unchanged, with about 7 digits in place of 16.
- The examples must do that: today the logistic regression and the optimiser turn everything into `float64`.
- The same program can print different numbers on two backends. The user guide says so where backends are introduced.
- Whole numbers over two billion do not fit the default of such a backend: they fail when the array is made, as any number a dtype cannot hold.
