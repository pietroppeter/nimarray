---
title: Decisions are recorded, short and dated
domain: How we work
status: accepted
date: 2026-12-23
---

## Context

nimarray is built by threads that do not share a memory. A choice made in one conversation is
lost to the next, which then makes it again, sometimes the other way.

## Decision

Every choice a later session could reasonably make another way gets a record here:
`docs/decisions/NNNN-slug.md`, with a front matter (title, domain, status, date) and three sections:
Context, Decision, Consequences. Records are grouped by domain on the page. A record is `accepted` when Pietro decided it in
his own words, and `proposed` until then. Once on `main`, a record is not rewritten: a new one
supersedes it and says so.

Pietro accepted this record on 23 December 2026, in his review of the page Decisions:
"Proposed stuff is approved".

## Consequences

- A thread reads the records before choosing, and adds one in the pull request that chooses.
- The reasoning at length goes in the devlog post of the step; the record is what must stay true.
