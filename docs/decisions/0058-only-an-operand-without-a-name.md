---
title: Only an operand the program cannot name is written over
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what stays inside
look: On Nim 2 only an operand written as a call, `b * c` in `a + b * c`, is written over. The other way, to reuse a named array at its last use too, gave wrong numbers there.
---

## Context

Decision 0054 (proposed) says that an operator takes its operands as `sink` and writes its answer
over one that nobody else holds. Built that way, it gave wrong numbers on Nim 2, and no error:

    let t = a * a
    maximum(t, t + a)

`maximum` is lent `t`. Then the compiler sees that `t` is not used after `t + a`, and hands it over to `+`,
with one owner. `+` writes the sum over it, and `maximum` compares the sum with itself. The
thirteen cases of the research did not have this one: in all of them `t` was used on another
line. It happens on Nim 2.4.4 with `--mm:orc` and `--mm:arc`. Nimony at the pin keeps `t`.

The post [An array nobody can name](../devlog/an-array-nobody-can-name/) has the case in ten lines.

## Decision

Proposed by the thread that built the step *No temporaries*, and open to Pietro's review. It
changes point 2 of decision 0054, and settles what its other points left open.

1. **On Nim 2 an operand is written over only when it is written as a call**: `b * c` in
   `a + b * c`, `sqrt(x)` in `sqrt(x) + 1`. Such an operand has no name, so no line of the program
   can read it later or at the same time. The compiler chooses this version of the operator from the
   way the operand is written (`Array{call}`). An operand with a name is never touched, not even
   where it is used for the last time.
2. **On Nimony an operand is handed over by `sink`**, as decision 0054 says, since there every case
   gives the right numbers. A last use of a name is reused too.
3. **On both, the owners are counted as well**, when the program runs: a call may answer with an
   array that somebody holds.
4. **A capability of its own, `Reused`**, says that a backend can write over an operand
   (`binaryOver`) and over the left side of `+=` (`update`). A backend that lacks it is asked for a new
   array, as before. The tape lacks it, and so does a backend from outside until it wants it.
5. **The tape keeps what it has computed.** Reading an array turns its step into numbers, so
   nothing is computed twice. A tape a thousand steps long is run without being asked, so
   that a loop that never reads its array does not grow for ever.

## Consequences

- What a program can see does not change, on any target. The tests hold the attempts to break it
  (`tests/test_reuse.nim`, `tests/test_tape.nim`), and run on the three.
- `let t = b * c` and then `t + a` makes a new array on Nim 2 and none on Nimony. `t += a` makes none
  on either.
- A `sink` parameter of type `Array` on a procedure that writes over it is a mistake on Nim 2.
  `AGENTS.md` says so.
- If a later Nim keeps a lent argument alive, the two compilers can have one way. The case
  to try is in the post's data folder (`toy.nim`).
