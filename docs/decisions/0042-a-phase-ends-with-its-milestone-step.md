---
title: A phase ends with a step for its milestone, whose post looks back and plans ahead
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

Phase 1 started with five steps and held nineteen before it ended. Steps were added while it
ran (drawing, operators, the formulas research, the docs for agents), a decision on syntax
was proposed before the research that settled it, and eight steps were moved to later phases
on its last day. A milestone was a row in a table: no step reached it, and no post showed it.
The phases after it were outlines with no steps.

Pietro, 24 December 2026: "The other phases need to be planned along with their milestones
correct? I guess we should plan a couple of phases and at the end of each phase revisit what
is planned. Maybe that is what planning articles are for, to review this kind of stuff. This
phase was a bit messy". Then: "Does the milestone gets its own step and a dedicated post? We
could also add a retro at the end of each phase and see what we can do better", and "Retro
could be in the planning article".

## Decision

Accepted by Pietro on 24 December 2026: of three options (one milestone post per phase; two
posts, the milestone and then the plan; no step, only updates of the roadmap) he chose "One
milestone post per phase".

- The last step of every phase is its milestone step, of kind `plan`, named after the
  milestone (`milestone-2`). It is claimed like any step.
- Its post is one article with three parts: the milestone shown (the proof of the roadmap,
  run on the page); the retrospective of the phase (what went well, what was messy, and the
  changes to AGENTS.md that follow, made in the same pull request); and the plan looked at
  again.
- Two phases are planned at a time: after the post, the phase that starts and the one after
  it have their steps and their milestones. The later phases stay outlines.
- While a phase runs, a new step is added to the phase it belongs to, not to the phase under
  way, unless the milestone needs it.
- The post is split in two only if it grows too long to read on a phone.

## Consequences

- A phase has an end that someone owns, and a page that says it was reached.
- The rule of 24 December 2026 that the roadmap is reevaluated from time to time stays: the
  milestone step is where the large review happens, the small ones go on as pull requests.
- One more post per phase, and a phase is not done until it is written.
- Phase 2 and the phase of linear algebra have their steps from this pull request on; the others stay outlines.
