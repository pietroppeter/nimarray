---
title: A thread merges its own pull request when CI is green; releases wait for Pietro
domain: How we work
status: proposed
date: 2026-12-23
---

## Context

Several threads may work at once, and Pietro reviews from his phone, hours later. tabelline
lets nothing reach `main` without him; gleam-in-nim and nimaki let a thread merge its own pull
request. The setup proposal recommended the second, and Pietro has not yet said yes or no.

## Decision

Proposed: one branch and one pull request per step. A thread merges its own when CI is green
on both compilers and it has rebased on `main`. Tags, releases, a new pin and a decision record
that changes the public interface wait for Pietro.

Until Pietro accepts this record, nothing is merged without him.

## Consequences

- Review happens on the deployed pages and in the pull requests, after the merge; a correction is
  a new pull request.
- The roadmap's `owner` field keeps two threads off the same step.
