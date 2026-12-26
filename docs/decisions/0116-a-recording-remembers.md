---
title: A backend that records remembers what it computed, and records every write
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what stays inside
look: "No word for *compute this now*. A program on a backend that records never says when to compute: what it still holds is kept when the tape runs. The other way is a function like MLX's `eval`, which a loop has to call, and which does nothing on the other backends."
---

## Context

The tape is the model of a backend on a GPU. Two things stopped programs there.

- **It forgot.** When a number is read, the tape runs all that leads to it. It kept only the array that was read (point 5 of decision 0058). A loop that carries arrays from one round to the next computed all its past in every
  round.
- **It refused writes** (decision 0053): `w -= step`, `a[0] = 1` and a write at positions failed, and a part of an array that was read before a write could not be used after it. 0053 said that a tape which knew every part of an array could do better, and
  that no program asked for it yet. The programs of the GPU phase do.

## Decision

This replaces point 5 of 0058, and what 0053 says about the tape. The rest of both stays.

1. **When the tape runs, the numbers of every array that the program still holds are kept.** Whether it does is asked by counting owners (`compat/owners.nim`). In a browser nobody counts, and everything computed is kept until JavaScript throws the
   array away.
2. **A write is a new step that makes the whole array with the write in it**, and every name of the array is that step from then on. A write that fills the whole array copies nothing.
3. **A part remembers how it is read from its whole**: a slice, then a transpose, and so on. A write into a part is a write into the whole. A part that is used after a write is read from the whole again.
4. **So the tape is `Indexed`.** It lacks strides (`Viewed`), and writing over an operand (`Reused`).
5. **Steps run together 8192 items at a time**, where 0054 said 1024, and only where owners are counted. A step in between that the program holds is written out too.

## Consequences

- A program written for the CPU backend runs on the tape unchanged, writes included.
- One thing can differ. `reshape` answers with a part when it can, and with a copy when it must, and that depends on the order of the numbers in memory, which the tape does not know. It takes every whole to be in reading order. The standard leaves this
  choice to the library; a program that needs a copy says `copy = true`.
- A write of one item costs a copy of the array when the array was already computed. Many small writes with reads between them are slow on such a backend, and will be slower on a GPU.
- After `a[_] = b` the numbers lie in `b`'s order, not `a`'s: a later sum can differ in its last digit from the CPU backend's.
- PyTorch calls the same idea *functionalization*, and JAX types it out: `x.at[0].set(1)` gives a new array.
