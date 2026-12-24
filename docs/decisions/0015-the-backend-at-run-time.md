---
title: The backend is chosen at run time, from a closed set, reached directly
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0002 says that the interface is a set of concepts and that "the functions are generic
over them". In Nim a generic function is compiled again for every type it is used with, so a
program written that way carries its backend in the type of every array and of every function
that takes one.

The post [How other languages do arrays](../devlog/how-other-languages-do-arrays/) found that
Burn, the Rust framework whose design was nearest to this plan, undid exactly that in release
0.22.0 (6 October 2026): `Tensor<B, D>` became `Tensor<D>`, and a `Device` picked at run time
selects the backend. Burn's reason was that the generic backend "tied application code to a
large dependency chain during compilation"; it reports rebuilds "up to 15× faster". What it
paid: some checks moved to run time, and "Out-of-tree backends are not supported in Burn 0.22".
The post asked Pietro what nimarray should do.

## Decision

Made with a decision quiz (decision 0013) in the project chat on 24 December 2026, in three
rounds. Pietro's answers, in his words:

- **The backend is chosen at run time, not by a type parameter.** After the fact about Burn's
  rebuild times: "I already feel like the answer should be at runtime."
- **The set of backends is closed for now.** Asked whether a third party should be able to ship
  a backend as its own package from the start, or whether backends live inside nimarray and
  opening is a later decision: "I would tend to say we could start with closed and open it up
  later. I usually see no need for generality before making things work in specific cases (we
  are not Julia ;)). Especially if the cost of opening up later is limited".
- **The built-in backends are reached directly.** The third round gave the fact against the
  second answer: opening later is cheap only if even the built-in backends are reached through
  a table of functions, at one indirect call per operation; reaching them directly is simpler
  and faster, and means a rewrite on the day the set is opened. "I feel like the interface
  should not add costs so this would mean closing the door on cheap to open. To be honest the
  fact that this is done with AI also means that rewrite are kind of cheap, so I would lean
  towards direct version".

So: a program's arrays have one type whatever backend holds their data; the backends are the
ones in this repository; an operation reaches its backend directly, without a table of function
pointers.

After the quiz the coordinator proposed three rules to keep this cheap. Pietro: "Ok on added
decisions except last one I am not sure I understand". The two he accepted:

- **The choice of backend happens in one module only**, never inside the array functions. A
  function of the standard is written once and does not name a backend. The day the set is
  opened, that module is what is rewritten.
- **Every backend passes the same conformance test**, against the referee's values
  (`reference/values/`). A backend is in the set when it passes, on the targets it supports.

The third (measure compile time and the cost of dispatch once) is decision 0016, which he
accepted once it was explained.

## Consequences

- This replaces one line of decision 0002: the functions a user calls are no longer generic
  over the backend. The rest of 0002 stands (one source, two compilers). What becomes of the
  concepts (a way to check a backend inside the library, or nothing) is for the step *The
  concepts* to work out, and is not decided here.
- Decision 0003 stands: a backend can still sit behind a C ABI, as a static library or compiled
  from source. A way for a third party to register a backend through that ABI is not designed
  now.
- Opening the set of backends later is a new decision and, by this one, a rewrite of how
  operations reach a backend. That cost is accepted.
- Mistakes that a type parameter would have caught when compiling (an operation a backend does
  not have, two arrays on different backends in one call) are found when the program runs.
  They need a clear error, and a test.
- Few places know which backend runs, as few places hold a compile switch (decision 0006).
- The conformance test is also the lesson of Julia's `AbstractArray`, an interface that nothing
  checks.
