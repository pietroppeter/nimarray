---
title: The Nimony pin is kept fresh
domain: How we work
status: accepted
date: 2026-12-25
---

## Context

nimarray is one source for Nim 2 and Nimony (decision 0002), and Nimony changes every day. The page
*Nim 2 and Nimony* held 74 differences, most of them checked once, by the step that met them.
Checking them again meant writing them again.

Pietro, on 25 December 2026: "We should also from time to time update our Nimony pin so that is
fresh (we could do it for the release and retag a 0.1.1)." And on why: "libraries developed in an
agentic way should target and have a compatibility layer that points out differences that can be
used to make Nim 2 and Nimony converge. How this is done is outside the library."

## Decision

The pin is refreshed from time to time, as a habit. How is this thread's reading of it:

- **When**: with every release, and when a phase opens.
- **A difference is a program.** `reference/differences/` has a few lines for each, with what the two
  compilers answered at the top. `tools/differences.nim` asks both again and prints what changed.
  They live outside `src/`: the library has the compatibility layer, not the list.
- **A difference that is gone takes its workaround with it**, in the pull request that moves the pin.
- **The newest commit that works** is taken, not the newest at any price.

## Consequences

- A pull request that meets a difference adds its program beside its row.
- The programs run by hand when the pin moves, not in CI: with both versions fixed, their answers
  cannot change.
- The list says what a compiler could change. nimarray reports nothing by itself: that stays
  Pietro's choice.
- A new pin still waits for Pietro (decision 0007).
