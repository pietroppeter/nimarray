---
title: A thread merges its own pull request when CI is green; releases wait for Pietro
domain: How we work
status: accepted
date: 2026-12-23
---

## Context

Several threads may work at once, and Pietro reviews from his phone, hours later. tabelline
lets nothing reach `main` without him; gleam-in-nim and nimaki let a thread merge its own pull
request. The setup proposal recommended the second.

## Decision

One branch and one pull request per step. A thread merges its own when CI is green on both
compilers and it has rebased on `main`. Tags, releases, a new pin and a decision record that
changes the public interface wait for Pietro.

Pietro accepted this record on 23 December 2026, in his review of the page Decisions:
"Proposed stuff is approved".

## Consequences

- Review happens on the deployed pages and in the pull requests, after the merge; a correction is
  a new pull request.
- The roadmap's `owner` field keeps two threads off the same step.
