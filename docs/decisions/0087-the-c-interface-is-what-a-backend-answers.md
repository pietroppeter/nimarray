---
title: The C interface is what a backend answers, and says what it promises
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: A program still compiles the CPU backend from source unless it is told where the library is, while decision 0003 has the library as the default. The other way is to make the library the default as soon as a release has ready-made ones to download.
---

## Context

Decision 0003 (accepted) puts a backend behind a C interface: a static library by default, compiled from source as an option. This is the step
that builds it for the CPU backend. Four things were left to choose: where the line between the two sides is, what is promised about change, how
memory that already exists comes in, and what happens when several threads call. The post *What a first build costs* has the measurements.

## Decision

- **The functions of C are the requests a backend answers** (`concepts.nim`), one for one, on handles. The functions of the standard stay in Nim,
  on the program's side. A program is built with `-d:nimarrayLibrary=<the file>`, and `backends/linked.nim` takes the place of `backends/cpu.nim`: same
  names, same array type, same tests.
- **From source is what happens without the switch**, until there is a library to download. A default that first asks for a file that nobody has given you would
  be a worse start than a build of fifteen seconds.
- **The interface has a number**, `nimarrayAbi`, which is `NIMARRAY_ABI` in `nimarray.h`. It rises when something that is there changes or goes. New functions, and new codes at the
  end of an enum, come without a new number. A program checks it when it starts. At version 0 any release may raise it.
- **Memory that already exists is borrowed**, not copied: an address, a dtype, a shape, strides in items, and a function to call when nobody reads it any more.
  For this the numbers of a buffer are no longer a `seq` on C (`compat/numbers.nim`): a `seq` keeps a header before its first number, so it cannot stand on memory of others.
- **One call at a time**, behind a lock. The library takes its memory from C's `malloc`, so that an array made by one thread can be given back by another.
- **No failure crosses the line as an exception.** A function gives back nothing, or -1, and the message is kept for the thread that asked.

## Consequences

- The enums of `dtypes.nim`, `ops.nim`, `CopyMode` and `Place` only grow at their end. `tools/library.nim` stops when `nimarray.h` has other codes or other functions than the library.
- A new request to a backend is written in three more places: `capi.nim`, `nimarray.h` and `backends/linked.nim`. The suite, linked to the library, says when one is missing.
- With the library, `oneLoop()` (decision 0062) does nothing: the one loop would use another mathematical library than the functions it stands for, and change last bits.
- A Python package can stand on this, or on functions of the standard added beside these. That is the step *The Python package*, and decision 0073 is still open.
- In a browser there is no library: JavaScript always builds from source (decision 0008).
