---
title: A phase opens with a step for its plan, whose article discusses what the phase will do
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

Phase 2 was planned on 24 December as a list of steps, nearly all of them to build something.
Its reasons were in a pull request, and part of them was going to be in the post that closes
phase 1 (decisions 0042 and 0043).

## Decision

Pietro, on the evening of 24 December 2026: "Make sure you plan the phase and you have a good
mix of research and side quest along with build steps". And a minute later: "Add a plan phase
in which you discuss in an article what you plan to do in that phase".

- The first step of a phase is its plan (`plan-2`, kind `plan`). It ships an article that
  discusses what the phase will do and why.
- A phase is planned as a mix: research, side quests and build steps.

**Ours, open to Pietro's review.** He left the details to the threads that night ("take
decision yourself. I will review tomorrow"). These are not in his words:

- The order of a phase is data (`order` in `docs/data/roadmap.json`), in stretches: the steps
  of a stretch can run at the same time, with side quests beside them.
- A build step that has to choose has a research step before it, named in its `needs`.
- The post that closes a phase keeps the milestone, the look back and the look at the split
  into phases. It no longer lists the steps of the next phase: it links the article that opens
  that phase. This amends decision 0043, where the closing post gave the next phase its steps.

## Consequences

- The detailed plan of a phase is in one place, written when the phase starts and as much as
  possible is known.
- When a phase closes, the next one has a goal, a milestone and a plan step; its other steps
  may still be missing.
- Linear algebra already has its steps, written before phase 2 was built. Its plan step (`plan-4`)
  asks of each whether it still holds.
