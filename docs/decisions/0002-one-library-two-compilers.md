---
title: One library for Nim 2.4 and Nimony, generic over concepts
domain: The design of the library
status: accepted
date: 2026-12-23
---

## Context

Nim has two compilers today: Nim 2, which is here to stay, and Nimony, the new implementation.
Scientific Nim needs an array that the users of both can share. An experiment in the project Nim Go
Wild (23 December 2026) found that one source compiles on Nim 2.4.2 and on Nimony at `26f2211`,
and that Nim 2.2.4 does not compile it. Pietro decided to build one library for both.

## Decision

- One source, compiled by Nim 2.4 or later and by the Nimony pinned in `reference/PIN`. There are
  no two copies of a module, one per compiler.
- The interface is a set of concepts that a backend satisfies; the functions are generic over them.
- Every test runs on both compilers in CI. Code that only one of them compiles is not merged.

## Consequences

- What differs between the two compilers is kept on the page
  [Nim 2 and Nimony](../two-compilers/), which grows as more is found. The first findings:
  every requirement of a concept is spelled out (Nim 2.4.4 accepts `concept of` and then
  ignores the parent's requirements), a generic that needs a default value asks for it, and a
  name bound late is a `mixin` in Nim 2.
- Only Nimony checks the body of a generic before it is used, so Nimony finds errors first:
  an advantage of writing for both, beside reaching the users of each.
- The pin of Nimony moves on purpose, in a pull request of its own, with the tests green.
- It starts as an experiment under Pietro's account, and moves to SciNim if it works.
