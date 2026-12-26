---
title: On a GPU a formula is one kernel, with the bits of its steps
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what stays inside
look: "A formula that two answers use may be computed twice: the first time on the way to the first answer, and the second time to stay. The other way is to write every step of a formula into memory, which costs every formula something and saves only the ones that are used again."
---

## Context

Decision 0121 writes each operation on WebGPU's list as a kernel of its own, so `tanh(a * b) + 0.01 * a` walks through memory four times. A kernel is text, and the four operations can be one text. For that the backend has to wait
until it knows what comes after an operation, which WebGPU's list does not do. The post *One kernel for a whole formula* has the code and the measurements.

## Decision

- **An operation that goes item by item is written down, and computed when somebody needs its numbers**: a reading, a write, a matrix product, a view of it, a broadcast. A sum (or the largest, and so on) is written down too, and takes the formula it adds into its first round.
- **One kernel joins up to 16 operations**, on up to six arrays: WebGPU promises eight to a kernel, and the answer and what it is told are two. A longer formula is cut at its longest argument. `gpuTogether(n)` changes the 16, and `gpuTogether(1)` gives each operation its kernel.
- **The bits are those of a kernel for each operation.** Inside one kernel a driver's compiler would rewrite the formula (a product and a sum in one rounding, `0 - x` as `-x`), so a float goes from one step to the next through a function that changes nothing and that the compiler cannot see through.
- **Numbers and shapes are told to the kernel, never written in its text**, so a formula is compiled once in a program.
- **A step that several answers use is computed at most once on the way**, and after that once for all the others.
- **A write does not disturb a formula that waits.** The formula keeps the old numbers, and the array that is written gets a copy.

## Consequences

- This replaces the second point of decision 0121 (a kernel for every operation, and no recording of our own). That only reading waits is still true.
- Up to 16 formulas wait, and the arrays they read stay in memory until then. After that the oldest is computed.
- A kernel for a new formula is compiled when it is first computed. A program that makes new formulas all the time pays that each time.
- `tests/gpu/test_gpu.nim` compares the bits, joined and not, of every formula of `formulas/` and of 40 random programs.
