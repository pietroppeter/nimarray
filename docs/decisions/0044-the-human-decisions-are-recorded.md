---
title: The human decisions are recorded, apart from these records
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

These records say what was chosen and why. The agents write most of them, and Pietro accepts
many with an ok. On 24 December 2026 he asked for something else: to track the decisions he
takes himself, "in a very short way", with a little context and a class, to understand where
he is pushing towards. Picking the recommended option, he added, is "not a real decision by
me": a light ok.

The post *The human decisions* collected the decisions of phases 0 and 1 and tried classes on
them.

## Decision

Asked for by Pietro: a short record of his decisions, in YAML, separate from these records,
with clarifications kept in the context and a lighter weight for an ok.

Chosen by Pietro on 24 December 2026, on a card that recommended it: an entry has a kind
(start, steer, design, rule, review, grant) and a weight (own, chose, ok, handed).

Proposed by the thread, and accepted by Pietro on 25 December 2026 ("each records tracks what it
hears"):

- The record is a folder, `docs/data/human_decisions/`: a file per step that records something,
  and `classes.yaml`, which says what each class means. It is read with yammy.
- The thread that hears a decision records it in its next pull request. A decision taken in the
  project's chat is recorded by the thread it affects, or else by the one that keeps the roadmap.
- A choice that the agents make because he handed it to them is an entry of weight handed, never
  own or chose.
- An entry is a summary, not his words, and holds nothing personal.

Added by Pietro in the same message:

- "At the end of every phase in the planning post that has the retro we have a short section to
  review and list human decisions".
- "Make enums of what can be enum": the kind, the weight, the direction and the subject of an
  entry are Nim enums, and a word that is not one of them stops the reading of the file.

## Consequences

- The page *Human decisions* shows every entry, and CI checks that each is well made.
- yammy is a dependency of the pages, pinned in `deps.lock`; the library still has none.
- The post that ends a phase shows its decisions with the block `nbHumanDecisions`, read from the
  record, and says in a few words what they show together.
- Every pull request that follows a decision of his carries a few more lines.
