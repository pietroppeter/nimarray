---
title: A failure raises ArrayError on Nim 2 and stops the program on Nimony
domain: The design of the library
status: proposed
date: 2026-12-24
---

## Context

With the dtype and the backend known only when the program runs (decisions 0011 and 0015),
some mistakes are found then: two shapes that do not fit, a function used on a dtype it is not
defined for, `uint64` with a signed integer (decision 0012), two arrays on two backends.
Decision 0015 asks that they "need a clear error, and a test".

The two compilers do not handle errors the same way. On Nim 2 any procedure may raise an
exception and a caller may catch it. On Nimony a routine that can raise must be marked
(`{.raises.}`), and so must every routine that calls it, up to the one that catches
([Nimony's manual, *Error handling*](https://github.com/nim-lang/nimony/blob/master/doc/language.md));
there is no `CatchableError`. Since `a + b` can fail on two shapes, an exception would mark
every function of the library and every function of a user's program that touches an array,
or put each call in a `try`. Nimony itself does not do that for an index out of range or a
failed assertion: it stops the program.

The step *The concepts* had to choose something to compile on both, and chose the following.
It changes what a user's program can do, so it is proposed until Pietro decides.

## Decision

- Every failure of the library goes through one procedure, `fail(message)`, in one
  compatibility module (`src/nimarray/compat/failing.nim`, decision 0006).
- **On Nim 2 (C and JavaScript) it raises `ArrayError`**, which a program can catch.
- **On Nimony it stops the program with the message**, as an index out of range does. No
  function of the library carries `{.raises.}`.
- **Every check has a twin that answers instead of failing**, for code that wants to ask
  first: `promote(a, b, ok)` beside `resultType(a, b)`, `has(backend, capability)`,
  `sameShape`, `supports(op, dtype)`.
- A test asserts a failure with `fails(expression)`. On Nimony it cannot be caught, so `fails`
  answers true without running the expression: the failures are tested on Nim 2 and on
  JavaScript, the twins on the three.

## Consequences

- The same wrong program behaves differently on the two compilers: it can recover on Nim 2,
  and it stops on Nimony. Code that must run on both asks the twin first.
- The policy is one procedure. Changing it (an exception on Nimony too, or stopping
  everywhere) changes that module and nothing else.
- An estimator that must tell a user "this data has 3 columns and the model wants 4" cannot
  rely on catching `ArrayError` on Nimony: it checks before it computes. That is for the steps
  that port scikit-learn to settle.
- The other choices, for the record: an exception on both (every array function and every
  caller marked on Nimony), or stopping the program on both (nothing to catch on Nim 2
  either, and the two compilers the same).
