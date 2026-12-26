---
title: What a right answer in float32 is
domain: The reference
status: proposed
date: 2026-12-26
touches: what stays inside
look: "A GPU backend writes its own `sin`, `log` and thirty others, because the GPU's are often wrong. They can be slower, and a program cannot ask for the GPU's own. The other way is to use the GPU's functions and accept their answers, as fast as they come."
---

## Context

On the CPU backend a function in `float32` is computed in `float64` and rounded, so its answer is the nearest `float32` there is. A GPU backend computes with 32 bits. Nothing said yet how far
its answers may be.

NumPy computes in 32 bits too. On four million numbers its functions are at most 3.7 units in the last place from the exact answer (`numpy.txt` of the post *A right answer in float32*). WGSL, the language of
WebGPU, promises much less: an arctangent may be 4,096 units away, a sine counts only between -π and π, and a GPU may take it that infinities and NaNs never come.

## Decision

- **A function computed in 32 bits is at most 4 units in the last place from the exact answer**, wherever the argument is, for every number that is not tiny. That is NumPy's own distance, rounded up.
- **`+ - * /`, the square root, the remainder, the roundings and the comparisons have the nearest `float32`**, as on every processor. `floor_divide` may be one unit of its whole number away, as NumPy's is.
- **An infinity and a NaN come where they come in NumPy**, and nowhere else. A NaN is equal to nothing, and `maximum` hands it on. The sign of a zero that a function of one number gives is NumPy's.
- **Below the smallest normal number, 1.2e-38, an answer may be 0**, and an argument may be read as 0. Many GPUs have nothing there, and a program cannot turn it on.
- `logaddexp` is measured by the largest of its two arguments and its answer, since NumPy's own loses the digits that cancel.
- **`tools/judge32.nim` holds the limits and the judge**, and `tests/test_float32.nim` asks every backend. A backend that computes in 32 bits must pass before it is in the library.

## Consequences

- A GPU backend has functions of its own where the GPU's fail the judge. `careful.wgsl` of the post has all of them, and is where the backend starts.
- They are tested, not promised: WGSL lets a compiler rearrange additions. Every new GPU is asked again.
- The referee goes on comparing with NumPy's own answers for its cases; this says what is right where NumPy was not asked.
