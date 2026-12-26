---
title: The matrix product may be as wide as the processor
domain: The design of the library
status: accepted
date: 2026-12-26
---

## Context

Decision 0088 says our own backends need no package and stay small, and that "a faster way that needs much more code, a processor's own
instructions or another library belongs to another backend". The matrix product of two tables is where that rule costs most. Every
decomposition stands on it, and so does the Python package. Our loop took two `float64` at a time, which is what every processor of Intel's
and AMD's with 64 bits has, and was four to five times slower than NumPy on one thread.

The side quest *A matrix product that fits the cache* measured the ways out. Blocks and copies in plain Nim: about 15% faster. The same
blocks around a kernel that names the C compiler's vector types, with registers of four numbers (AVX2) or eight (AVX-512): two to three
times faster, with the same bits. It needs no package and no assembly, and under 200 lines.

Pietro was asked on 26 December 2026, with three options: allow it in our backend, chosen when the program runs; allow it behind a switch,
off by default; or keep ours plain and leave fast products to the Arraymancer backend. He chose the first.

## Decision

- **The product of two tables of `float64` or `float32` may use the processor's wide registers in our own CPU backend**
  (`src/nimarray/backends/cpu/wide.nim`). The program asks the processor it runs on, once, and takes the widest kernel it has.
- **It is an exception to 0088, and a narrow one.** It is for this one request. No instruction is named and nothing is written in
  assembly: the kernels use the vector types of gcc and clang. No package is needed.
- **The plain loops stay, and are the product everywhere else**: JavaScript, Nimony, another C compiler, a processor that is not Intel's
  or AMD's, a small or thin product. A program built with `-d:nimarrayPlainProduct` has only them.
- **Not one bit of an answer may differ between the two.** Each item takes its products from the first to the last, each one rounded, so
  the answer does not depend on the processor. A product and its sum in one rounding stays out.

## Consequences

- The same program gives the same numbers on every machine, at a speed that depends on the machine.
- `tests/test_wide.nim` compares the bits at every width the processor of the test has. A processor without AVX-512 does not test that kernel.
- Another loop that wants wide registers needs its own decision: 0088 still holds for the rest.
- On Nimony and on a Mac the product is as it was. Whether they can have the same is a later step's question.
