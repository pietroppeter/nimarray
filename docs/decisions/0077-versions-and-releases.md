---
title: Versions and releases
domain: How we work
status: proposed
date: 2026-12-25
touches: how we work
look: While the version is 0.x, a change to what a user types moves the middle number, and nothing else is promised. The other way: promise that a 0.1 program keeps compiling for some time.
---

## Context

Pietro asked for a first release, 0.1, on 25 December 2026. A user needs to know what a number
means, and a later session needs to know how a release is made. nimaki has a record for this, and
the same rules fit here.

## Decision

Proposed by the thread that prepared 0.1.

- **`MAJOR.MINOR.PATCH`, starting at 0.1.0.** While it is 0.x, a minor release may change what a user
  types, and its changelog says what to change. A patch release only fixes. 1.0.0 is for when the
  interface is meant to stay, which is Pietro's call.
- **One version, four places**: `nimarray.nimble`, `src/nimarray/version.nim`, a section of
  `CHANGELOG.md`, and the tag. `tools/installcheck.nim` fails when the first three do not agree.
- **Before a tag**, `nim r tools/installcheck.nim` installs the package with nimble in a folder of
  its own and compares the installed copy with NumPy's values on the three targets.
- **The tag** is `v` and the version, on a commit of `main` where CI is green. Tags, releases and the
  list of nimble's packages wait for Pietro.
- **A release has a post** of kind `release`: what a user can do now, and what is still missing.

## Consequences

- Who depends on nimarray should name a version (`requires "nimarray == 0.1.0"`) or a commit.
- The check takes about 40 seconds and does not run in CI. It is a step of the release.
