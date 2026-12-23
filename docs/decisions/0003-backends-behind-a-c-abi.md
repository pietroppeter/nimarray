---
title: A backend sits behind a C ABI; a static library by default, compiled from source as an option
domain: The design of the library
status: accepted
date: 2026-12-23
---

## Context

A backend can be large (kernels, BLAS, later a GPU runtime) and can be written in something
else than Nim 2: Nimony, C, C++ behind a C API. Compiling it with every client is slow, and a
Nim 2 library cannot be imported from Nimony. In an experiment in the project Nim Go Wild,
Arraymancer's kernels were built once as a static library and linked from Nim 2 and from Nimony;
the client built about three times faster. Pietro decided that backends ship this way, even
from Nim to Nim.

Reviewing the home page on the same day, Pietro made it more precise: a static library is the
default, not the only way. It is useful while iterating; a finished app should probably
compile the backend from source, which lets the compiler optimise across the backend and the
program, and can make the app smaller.

## Decision

- A backend is reached through a C ABI. The generic layer, in Nim, calls it through that ABI.
- By default a backend is a static library, built once.
- A backend written in Nim can also be compiled from source with the program, chosen with an
  option when the program is built. The reference implementation always can (decision 0008).
- Two Nim runtimes in one program collide when linked. The static library is linked with
  `ld -r` and its symbols are hidden with `objcopy --keep-global-symbols`, so only the ABI is
  seen.

## Consequences

- The C ABI is part of the design from the first backend, and is tested from both compilers.
- Both ways are tested: the same referee runs against the library and against the build from
  source, and the step that builds them measures build time, speed and size for each.
- A C++ runtime, such as libtorch, stays behind the ABI: clients do not need `nim cpp`.
- A backend that traces instead of computing (XLA through PJRT) satisfies fewer concepts than an
  eager one: elementwise, and not indexed.
