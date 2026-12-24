---
title: A failure raises ArrayError on both compilers; a switch makes it stop the program instead
domain: The design of the library
status: accepted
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
([Nimony's manual, *Error handling*](https://github.com/nim-lang/nimony/blob/master/doc/language.md)).
Since `a + b` can fail on two shapes, raising marks every function of the library that
computes, and every procedure of a Nimony program that calls one.

The step *The concepts* first built the other way (raise on Nim 2, stop the program on Nimony)
and asked Pietro, with three choices. His answer, on 24 December 2026: "On the error decision
I am tempted to go with raise in both as I think I am doing with yammy. Can we make this a
decision that is easy to revert or adapt (or better the user can pick?). The idea in general
with nimarray is do something familiar to Python users".

[yammy](https://github.com/pietroppeter/yammy) does raise on both: on Nimony its parser is
marked in one line (`{.push raises.}`) and raises an error code, with the message kept aside.

## Decision

- **A failure raises `ArrayError`, with a message, on Nim 2 (C and JavaScript) and on
  Nimony.** `try` and `except ArrayError as e` read the same on both, and `e.msg` says what
  did not fit: what a Python user expects.
- **The user can pick.** A program built with `-d:nimarrayStop` gets the other behaviour: a
  failure stops the program with its message, nothing raises, and on Nimony nothing has to be
  marked.
- Every failure of the library goes through one procedure, `fail(message)`, in one
  compatibility module (`src/nimarray/compat/failing.nim`, decision 0006). A procedure of the
  library that can fail carries the pragma `{.canFail.}` (`src/nimarray/compat/canfail.nim`,
  included): it is `raises: ArrayError` on Nimony and nothing on Nim 2 or with the switch.
- Every check has a twin that answers instead of failing, for code that wants to ask first:
  `promote(a, b, ok)` beside `resultType(a, b)`, `has(backend, capability)`, `sameShape`,
  `supports(op, dtype)`.
- Printing an array never fails: `$` catches and prints the message.

## Consequences

- On Nimony, a user's procedure that computes with arrays is marked
  `{.raises: ArrayError.}`, or catches, or the program is built with `-d:nimarrayStop`. An
  unmarked one does not compile: *cannot call a routine marked as `.raises` outside of a
  `try`..`except` block*. On Nim 2 and JavaScript nothing changes for the user.
- The library's own tests are written that way: the body of a test is a procedure marked
  `canFail`, called once inside a `try`. They run on Nimony both ways (CI runs the second
  with the switch).
- It is easy to revert, as asked: the policy is `fail` and the pragma. Making the switch the
  default, or removing it, changes those two files.
- `ArrayError` is an object that inherits from `CatchableError` on Nim 2 and a `ref object of
  Exception` on Nimony, which has no `CatchableError`. Code that only catches it does not see
  the difference.
