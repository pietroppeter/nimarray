---
title: A backend ships as a static library with a C ABI
status: accepted
date: 2026-12-23
---

## Context

A backend can be large (kernels, BLAS, later a GPU runtime) and can be written in something
else than Nim 2: Nimony, C, C++ behind a C API. Compiling it with every client is slow, and a
Nim 2 library cannot be imported from Nimony. In the same experiment, Arraymancer's kernels were
built once as a static library and linked from Nim 2 and from Nimony; the client built about
three times faster. Pietro decided that backends ship this way, even from Nim to Nim.

## Decision

- A backend is a static library with a C ABI. The generic layer, in Nim, calls it through that ABI.
- Two Nim runtimes in one program collide when linked. The library is linked with `ld -r` and its
  symbols are hidden with `objcopy --keep-global-symbols`, so only the ABI is seen.

## Consequences

- The C ABI is part of the design from the first backend, and is tested from both compilers.
- A C++ runtime, such as libtorch, stays behind the ABI: clients do not need `nim cpp`.
- A backend that traces instead of computing (XLA through PJRT) satisfies fewer concepts than an
  eager one: elementwise, and not indexed.
