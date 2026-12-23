---
title: The setup is nimaki's, taken part by part
domain: How we work
status: accepted
date: 2026-12-23
---

## Context

Pietro wanted nimarray set up like nimaki, gleam-in-nim, tabelline and nanuq. What they share has
a name, Operetta: a list of parts a project picks from, sketched in
[A month of building with Claude](https://pietroppeter.github.io/claude-artifacts/a-month-with-claude/).
It is not a tool or a template, and has no repository yet. Asked on 23 December 2026 whether to
make that repository first, Pietro chose to copy the parts from nimaki, the newest of the four.

## Decision

nimarray takes from nimaki: `AGENTS.md` (also a page), `tools/setup.sh`, `deps.lock` and
`nim.cfg`, pages built by CI and never committed, the devlog with dated and lettered posts, the
roadmap with owners, decision records, the blocks, the link and drift checks, and the review
mode (tabelline's, copied unchanged). It adds a second compiler, and has a look of its own.

## Consequences

- The first post, *A stage for an array*, lists what was taken and what changed.
- A part improved here stays here until Operetta has a place of its own.
- Parts come in when their sign shows: benchmarks with the first backend, skills with the first
  user, a Python package when the standard's own test suite is wanted.
