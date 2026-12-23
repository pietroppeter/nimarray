---
title: A core for both compilers; what is missing or borrowed lives here first, behind switches
domain: The design of the library
status: accepted
date: 2026-12-23
---

## Context

The first draft of this record said that `src/` imports only the standard library, and only the
modules both compilers have, because "Nimony has no package manager". Both halves were wrong,
and Pietro corrected them on 23 December 2026, before the record reached `main`.

- **Nimony has a package manager, pnak.** It is built with Nimony at the commit of
  `reference/PIN` (`bin/pnak`, version 0.1.0). It reads the `requires` lines of a `.nimble`
  file. Tried here with one requirement, a git URL: `pnak fetch` cloned it into `deps/` and
  wrote its path into `nimony.paths`, which `nimony` reads; `pnak pin` wrote the commit into a
  lockfile, `pnak.nif`.
- **The two standard libraries are not the same, and both move.**
  [yammy](https://github.com/pietroppeter/yammy), Pietro's YAML parser, compiles on Nim and on
  Nimony from one source: what Nimony's standard library lacks is in one module
  (`src/yammy/nimony.nim`), imported under `when defined(nimony)`. That module has its own
  `parseFloat`. At nimarray's pin Nimony's `strutils` has one too, and yammy stops compiling
  there: `ambiguous call: 'parseFloat'`. That is the idea working, not a fault: yammy's page
  lists what is missing in Nimony, and Andreas Rumpf wrote in
  [yammy's forum thread](https://forum.nim-lang.org/t/14343) that he gave that list to his
  agent. What was kept in yammy went upstream within days. It also shows the cost: a
  compatibility layer is tied to a pin.
- **Decision 0008 adds a third target.** Something fast, such as matrix multiplication, is
  borrowed one way from C and another way from JavaScript.
- `std/complex` is in both standard libraries at the pin, so complex numbers are not the first
  thing to add; the rule below holds for whatever one of the two lacks.

## Decision

In Pietro's words, from the chat of 23 December 2026:

- **Not only what both have.** "Not necessarily the two backends need to only limit to the
  stuff that they have both. They can write compatibility layer."
- **A core, and switches.** "What we can do is compile switches and have a core from which both
  Nimony and nim2 depend on."
- **What should go upstream is kept here for now.** When Nim or Nimony lacks something the
  library needs, it is written here: "in the future it could be added to the standard library,
  but for now we keep it here". The same for what improves Nimony.
- **What is borrowed is made here first.** "If we need to borrow stuff, we will need to maybe
  make it for the moment here and then make it elsewhere." For speed, with the JavaScript rule:
  "We need at least to have a way to borrow it on the C side and borrow it in another way from
  the JavaScript side."
- **A plain version is always there, and it is the default.** Every borrowed piece also has a
  plain version written in Nim (for matrix multiplication, three nested loops), which compiles
  on Nim 2, on Nimony and to JavaScript with nothing installed. With no switch set, that is
  the one you get; a switch swaps in the fast one. The fast one is tested by computing the same
  thing both ways and comparing. The coordinator proposed this and explained it with that
  example; Pietro: "Ok good for me".
- **It lives in nimarray.** "For the moment it lives in nimarray. We can take it out later."
- **Not every combination of switches.** "I don't think you need to have all the combination of
  switches. Some switches are orthogonal, but yeah, this is a consideration, and we should be
  careful."
- **Switches stay at the edges.** A switch (`when defined(...)`) appears only in the
  compatibility modules and in the backends, never in the array functions.
- **Upstream-bound pieces say where they go.** Each starts with a line such as
  `## upstream: Nim, std/...`.
- **A page lists the main switches**: [Switches](../switches/), kept up to date.

The two rules on the edges and on the `upstream` line were the coordinator's proposals; Pietro
accepted them in his review of the page Decisions the same day: "Proposed stuff is approved".

The pages still need nimib and tabelline: their commits are in `deps.lock`, `tools/setup.sh`
clones them into `deps/`, and Nim 2 builds the pages, as in nimaki (decision 0005).

## Consequences

- `src/` has no package dependency today, and `nimarray.nimble` requires only Nim. With pnak a
  dependency is now possible on both compilers; taking the first one is a new decision.
- A piece that is kept here for upstream is a debt with a date: when the pin moves, each one is
  checked against the new standard libraries, and removed when upstream has it. yammy's
  `parseFloat` shows what happens otherwise.
