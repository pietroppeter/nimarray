---
title: The API reference is made from the source, and its examples run
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

nimaki and gleam-in-nim have no API reference: each has one entry point, and Pele and Gleam
document the rest. nimarray is a library with a few hundred names that people call. Pietro
(24 December 2026): "probably here we should have them and keep them up to date? (One way to
do them would be like in tabelline)", and "I like docs with small examples".

A reference written by hand falls behind the code. tabelline's is made from the source
(`tools/apidoc.nim`: the compiler lists the exported names, the doc comments are read as
written), and its examples are run.

## Decision

- The page *Reference* is made from the source when the site is built, by `tools/apidoc.nim`
  (adapted from tabelline's). Nothing in it is written by hand.
- Every exported name has a doc comment. Every exported proc, func, template, macro and
  iterator has a small example in it: a `nim` fence and a `text` fence with what it prints.
- A check in CI (`nim r tools/apidoc.nim --check`) runs every example in one program and fails
  when a name has no doc comment, a function has no example, an example does not print what it
  says, or the coverage map calls a function `done` that no module exports.
- The coverage map follows the standard (what should exist); the reference follows the code
  (what exists). A name of the standard links from the reference to the coverage map.

## Consequences

- A pull request that adds a function adds its doc comment and its example, or CI fails.
- The examples run on Nim 2 only. They show how a name is used; the values are proved against
  NumPy by the referee, on the three targets.
- The check compiles one more program on every run (about five seconds today; it grows with
  the number of examples, all in one compilation).
- Pietro, 24 December 2026, on every function needing an example or CI failing: "I guess it
  might be too strict but we might have to live and see. We can try to adopt it now and see if
  we need to allow for exceptions later". So the rule is adopted as a trial: a thread that
  finds it in the way says so, and an exception is a new record.
