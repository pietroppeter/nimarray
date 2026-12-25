---
title: No plugin reads a program's formulas
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what stays inside
look: The library never rewrites a program's formulas. The other way: one loop for a whole formula, six times faster on a long one, and on one compiler only.
---

## Context

On Nimony a type or a module can carry a plugin, a program that rewrites whole expressions while they are compiled. The side quest
[A plugin that knows arrays](../devlog/a-plugin-that-knows-arrays/) wrote two for nimarray, while Pietro was away:

- One writes answers over temporaries. It saves the arrays that the operators already save since decision 0058, and misses an array
  that has a name and is used for the last time.
- One turns an expression into a single loop. Twelve operations on a million floats are about six times faster, two are a fifth
  faster or less. On the 55 formulas of the collection, 9 expressions of 24 could run that way; the longest has seven operations.

A plugin exists on Nimony only. On Nim 2 the same needs a macro, which the program would have to call.

## Decision

Proposed by the thread that did the side quest, and open to Pietro's review. It confirms point 5 of decision 0054 with numbers.

- **`Array` carries no plugin**, and importing nimarray never rewrites a program's expressions.
- **Reuse stays in the operators** (decision 0058).
- **One loop for a whole expression is not in the library.** If it comes, a module asks for it by name, it works on both compilers,
  the expression as written stays beside the loop for what does not fit, and no bit of an answer changes.

## Consequences

- Speed comes from faster operations, on every compiler, and not from what one compiler can see.
- Long formulas on large arrays of floats stay slower than they could be.
- Look again when the usage phase finds programs that spend their time in long expressions of one shape and one dtype, or when Nim 2 and
  Nimony share a way to rewrite an expression.
