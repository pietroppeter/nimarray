---
title: The reference implementation also runs on Nim's JavaScript backend
domain: The design of the library
status: accepted
date: 2026-12-23
---

## Context

Nim compiles to JavaScript as well as to C (`nim js`). Pietro's pages are nimib notebooks, and
his other libraries (nimaki, tabelline) run in the reader's browser: an array that could not
would be left out of every interactive explainer. On 23 December 2026 Pietro asked that the
reference implementation run with the JavaScript backend too.

## Decision

- The generic interface and the reference CPU implementation compile and pass their tests with
  `nim js`, as well as with Nim's C backend and with Nimony. CI runs the tests the three ways.
- The reference implementation is therefore plain Nim that can be imported as a module. The
  static library with a C ABI (decision 0003) is the default way it ships to native programs;
  compiling it from source is the other, and the only one for JavaScript.

## Consequences

- The reference implementation uses nothing that only C has: no raw pointers into a buffer, no
  `cast` between number types, no `copyMem`, no C imports, unless a `when defined(js)` branch
  does the same another way. Aligned buffers are a native concern, behind such a branch.
- JavaScript has one number type, a 64-bit float. 64-bit integers, unsigned wrap-around and
  32-bit floats need care, and the referee compares the JavaScript build's values with NumPy's
  like the others.
- Nimony has a JavaScript backend of its own (`nimony j`). At the pinned commit it needs a tool,
  `jorogumo`, that the standard build did not produce here, so it was not tried. It is not
  required for now.
