---
title: The human decisions are recorded, apart from these records
domain: How we work
status: proposed
date: 2026-12-24
touches: how we work
look: Each thread writes down the decisions it hears, in its next pull request. The other way: one thread keeps the whole record.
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

Proposed by the thread. On the same evening Pietro left the open decisions to the agents until
his review, so these points are in use, and stay proposed until he has looked at them:

- The record is a folder, `docs/data/human_decisions/`: a file per step that records something,
  and `classes.yaml`, which says what each class means. It is read with yammy.
- The thread that hears a decision records it in its next pull request. A decision taken in the
  project's chat is recorded by the thread it affects, or else by the one that keeps the roadmap.
- A choice that the agents make because he handed it to them is an entry of weight handed, never
  own or chose.
- An entry is a summary, not his words, and holds nothing personal.

## Consequences

- The page *Human decisions* shows every entry, and CI checks that each is well made.
- yammy is a dependency of the pages, pinned in `deps.lock`; the library still has none.
- The post that ends a phase reads the record, for its look back.
- Every pull request that follows a decision of his carries a few more lines.
