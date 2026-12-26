---
title: A GPU is a backend that a program asks for, and only reading waits
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what stays inside
look: "What has no kernel is answered by the processor, without a word: right, and slow. The other way is that such a request fails on a GPU, so that a program finds out at once. (The rule for the last digit of a long sum, the first thing to look at here, has Pietro's yes.)"
---

## Context

Pietro chose WebGPU as the way in, so that one program works on a Mac, on Linux and on Windows. What was left to choose is how the backend is made: when it computes, what it does with a request
it has no kernel for, where it lives, and how right its answers must be. The post *An array in a GPU's memory* has the backend and the measurements.

## Decision

- **`narry/backends/gpu` is part of narry, and nothing in narry imports it**, as the Arraymancer backend (decision 0084). `tools/gpu.sh` fetches wgpu-native, the C library of WebGPU, at one version, and gives the
  flags. Both compilers build it. `bkCpu` stays the default.
- **Every operation is a kernel written on a list, and only reading a number waits.** WebGPU has such a list already, so the backend keeps no recording of its own: an array is a piece of the GPU's memory, whose
  numbers will be there when somebody reads them. The list is handed over when a number is read, or after 256 kernels.
- **An array is a way to read a buffer**, as on the CPU backend. A slice, a transpose and a write through brackets work as they do there.
- **What has no kernel is answered by the CPU backend**, and the answer goes to the GPU. `gpuCounts()` says how often.
- **The answers are held to the referee's cases, with one tolerance for computing in 32 bits.** Additions, products, comparisons, casts and roundings have NumPy's bits, except below 1.2e-38, where a GPU may read and give 0. A function is within 4 units in the last place of the exact answer (decision 0117). **A sum is not
  added in NumPy's order**, which decision 0009 asks of a backend: a crowd of workers adds blocks of 128 numbers, then the sums of the blocks. Up to 128 numbers in a row are added in NumPy's order, though Apple's compiler may still move a few; beyond, a sum may be away by one unit in the last place *of the
  sum of the sizes*, which is what an order can change. What multiplies many numbers, or adds their squares (`prod`, `var`, the norms), may be 4 units away.

## Consequences

- The rule is code, `nearOnGpu` in `tools/conformance.nim`, and holds for this backend alone.
- A mistake that the GPU finds is told at the next reading, not at the line that made it.
- The same program can give another last digit on a GPU than on the processor. On two GPUs too: WGSL lets each compiler rearrange a little.
- Memory is given back when the last array that reads it goes, by Nim's destructors, and is used again for the next array of that size.
- Joining several operations into one kernel (the step `one-kernel`) needs a recording of our own in front of the list.
- **Pietro said yes to the rule for long sums** (26 December 2026). The rest of this record is still proposed, and [decision 0122](#0122-on-a-gpu-a-formula-is-one-kernel-with-the-bits-of-its-steps) replaces its second point.
