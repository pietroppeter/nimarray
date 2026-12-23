---
title: Decisions are recorded, short and dated
status: accepted
date: 2026-12-23
---

## Context

nimarray is built by threads that do not share a memory. A choice made in one conversation is
lost to the next, which then makes it again, sometimes the other way.

## Decision

Every choice a later session could reasonably make another way gets a record here:
`docs/decisions/NNNN-slug.md`, with a front matter (title, status, date) and three sections:
Context, Decision, Consequences. A record is not rewritten: a new one supersedes it and says so.
A record that only proposes says `proposed` and what it waits for.

## Consequences

- A thread reads the records before choosing, and adds one in the pull request that chooses.
- The reasoning at length goes in the devlog post of the step; the record is what must stay true.
