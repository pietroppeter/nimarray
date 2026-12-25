---
title: On Nimony a module can ask for one loop per formula
domain: The design of the library
status: accepted
date: 2026-12-25
touches: what a user types
look: A line in a module, `oneLoop()`, turns each long formula into a single loop on Nimony, up to eight times faster, with the same bits. The other ways: for every program, unasked; or not at all.
---

## Context

On Nimony a type or a module can carry a plugin, a program that rewrites whole expressions while they are compiled. This record first
said, proposed by the side quest [A plugin that knows arrays](../devlog/a-plugin-that-knows-arrays/), that the library carries none.
On 25 December 2026 Pietro said he was open to the opposite: it is an advantage that Nimony already offers. So the
plugin was rewritten to work on the library's own operators, and tried in two ways: asked for by name, and on for every program. The post has the numbers.

- A formula of twelve operations is many times faster on arrays of any size; one of two operations gains little on large arrays and nothing on small ones.
- No bit of an answer changes: on the 55 formulas, on some hundred expressions made to break it, and in the library's own tests.
- The first compilation takes five to twelve seconds more; after a change there is no difference to see.
- On for every program, it works too. But every module that uses an array is then read by a plugin, and Nimony at the pin has two faults with a
  module that any plugin has read, even one that changes nothing: it stops on a procedure with an empty body, and it refuses a template that says
  `let v = e`.

## Decision

Pietro chose it on 25 December 2026, among asked for, on for every program, and not now. It is in the library, as experimental.

- **A module asks for it**: `oneLoop()`, on a line of its own, after `import nimarray/oneloop`. The formulas do not change.
- **On Nim 2 and in a browser the same line does nothing**, so a program stays one source. There the operators are the plain ones.
- **An expression joins when** it has two operations or more among `+ - * /`, `x ^ 2`, a minus in front and the common functions
  of one number; and, when the program runs, its arrays are `float64`, on the CPU backend, each in one block, of one shape or a single number.
- **Everything else runs as it is written**: the plain operators stay beside the loop. The same holds when a call in the expression could change an array.
- **No bit of an answer changes.** The tests that show it run with the plugin in CI: the formulas, the expressions of the post,
  and the library's whole suite with the plugin on for everybody.

## Consequences

- Speed that one compiler has and the other does not, for the first time. The answers are the same on both.
- About 500 lines to look after, on an interface of Nimony's that still changes: a new pin may break them, and CI says so.
- Broadcasting and `float32` stay step by step until a program needs them; the step *Profile a fit* will say.
- Whether it goes on for every program is asked again when Nimony no longer has the two faults.
