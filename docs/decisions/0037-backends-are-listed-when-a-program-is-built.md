---
title: The set of backends is closed when a program is built, not when nimarray is written
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0015 chose three things: the backend of an array is a value, read when the program
runs; the backends are the ones in this repository; an operation reaches its backend directly,
with a `case`, and not through a table of functions. It also said what the second choice cost:
"Opening the set of backends later is a new decision and, by this one, a rewrite of how
operations reach a backend. That cost is accepted."

The same day, reading the post [One array, two backends](../devlog/one-array-two-backends/),
Pietro asked whether the set could be opened without paying for it at each call: a backend from
another package, reached as directly as the library's own, with the branches written by
metaprogramming. A prototype in that post's data folder showed it could, on Nim 2, on
JavaScript and on Nimony, and he chose "Later, as its own step". This record is that step's
(`open-backends`); the post [An open set of backends](../devlog/an-open-set-of-backends/) shows
the code.

When the step was built, Pietro asked whether it should move to the later phase about
backends, was told that it was done and would come to him as this record, and answered
(24 December 2026): "Ok let's have it". That kept the step where it was. With the post and this record
in front of him, he then chose "Accept as built, and merge" on the card that asked "Accept
decision 0037: a program lists its backends when it is built?" (24 December 2026).

## Decision

- **A program lists its backends when it is built.** `-d:nimarrayBackends=tally,other` adds the
  backends named to the library's own, `cpu` and `tape`. The program has on its path a module
  `nimarray_backends`, which imports and exports the module of each backend it names.
- **Everything follows from a backend's name.** For `tally`: its array type is `TallyArray`,
  `emptyTallyArray()` gives an array to load values into, the constant `tallyCapabilities` says
  which concepts it satisfies, and it becomes `bkTally` in the enum `Backend`. A backend
  that says it has a capability and lacks one of its requirements does not compile.
- **A macro writes what names the backends**, from the list, when the library is compiled:
  the enum `Backend`, the type `Array`, and for each request a procedure with a branch per
  backend. A backend from another package is reached exactly as the library's own: a `case`,
  no table of functions, no indirect call. The library's own backends go through the same
  macro: there is one way, not two.
- **The set is closed once the program is compiled.** A backend cannot be added while the
  program runs, nor by importing a package: nimarray is compiled before the modules that
  import it, so the list has to be known to the build.
- **A backend's own array goes in and out of an `Array`**: `own(a, TallyArray)` and
  `asarray(own)`. It is how who writes a backend reaches what only that backend has.
- **The conformance test is the same** (decision 0015): a backend is in when it passes, on the
  targets it supports. The tests of this repository run once more with a backend that lives
  outside `src/` (`tests/outside/tally.nim`), on Nim 2, JavaScript and Nimony.

## Consequences

- This replaces one line of decision 0015 ("the backends are the ones in this repository").
  The rest of 0015 stands: the backend is a value, chosen when the program runs, reached
  directly, and two modules only know the list (`backend.nim` and `dispatch.nim`, which holds
  what the macro writes).
- What a user types does not change. Two names are new, `own` and the `asarray` that takes a
  backend's own array, and one switch.
- The time of a call did not change: the post has the measurement.
- Two libraries that each bring a backend cannot add them on their own: the program that uses
  both names both in its build. A way to register a backend when a package is imported, or
  when the program runs (through the C ABI of decision 0003), is not designed, and would be a
  new decision.
- The names a macro writes are not in the source for a reader or a tool to find. The Reference
  documents them where they are exported (`backend.nim`), and `tools/apidoc.nim` learned to
  read that.
- On Nimony at the pin a macro is a program of its own: the macro's body is plain text
  handling, it declares the switch itself, and the library calls it from one module only.
  When Nimony's macros grow, the body can become ordinary Nim.
