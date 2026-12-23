---
title: The library needs only the standard library; the pages' dependencies are pinned in deps.lock
domain: The design of the library
status: proposed
date: 2026-12-23
---

## Context

Nimony has no package manager yet: neither nimble nor atlas installs for it. A library for both
compilers that needed a package would need two ways to get it.

## Decision

- `src/` imports only the standard library, and only the modules both compilers have.
- The pages need nimib and tabelline. Their commits are in `deps.lock`; `tools/setup.sh` clones
  them into `deps/` and `nim.cfg` puts them on the path, as in nimaki. Pages are built by Nim 2.

## Consequences

- A backend that needs something else (BLAS, a GPU runtime) brings it behind its C ABI
  (decision 0003), not as a Nim package.
- `nimarray.nimble` exists so that Nim 2 users can install the library; it requires nothing.
