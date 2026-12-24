---
title: The read-only mark is on the numbers, for good
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0014 says that in the reference implementation an array can be marked read-only, and
that "a write through any name of a read-only array fails, as with NumPy's
`flags.writeable = False`". It left three things to the step *The reference CPU backend*: how
the mark is spelled, whether a view of a read-only array is read-only, and whether the failure
can be found when compiling.

NumPy's mark belongs to one array object. In Python `b = a` is the same object, so the mark
holds through both names; a view made after the mark inherits it, and a view made before it
stays writable. In Nim `b = a` is not the same object in the way Python means it: what the two
names share is the buffer. A mark kept beside the shape would hold for one name and not for the
other, which decision 0014 rules out.

Pietro was asked on 24 December 2026, with three options: the mark on the numbers and for good;
the mark on the numbers and able to be undone ("any code that holds the array can unlock it");
NumPy's exact rule ("views made earlier stay writable, and `b = a` made before the mark stays
writable too"). He chose the first, as it was worded on the card: "On the numbers, for good:
`a.writeable = false` locks the numbers: every name and every view, made before or after,
fails on a write. It cannot be switched back; to write, take a copy."

## Decision

- **The spelling is NumPy's flag**: `a.writeable` reads it, `a.writeable = false` sets it.
- **The mark is on the buffer**, not on an array. Every array that reads the buffer is
  read-only from then on: another name, a view, made before the mark or after it.
- **It is for good.** `a.writeable = true` on a read-only array fails. To write, take a
  `copy`, which is a new buffer and is writable.
- **A broadcast view is read-only by itself**, as NumPy's `broadcast_to` is, because one item
  stands for many. That mark is on the view: its source stays writable.
- **The failure is found when the program runs** (decision 0019), on every target. Whether an
  array is read-only is a fact about its buffer at that moment, so neither compiler can know.
- A function still never changes its inputs (decision 0014), so reading and computing with a
  read-only array is as before.

## Consequences

- A caller that locks an array before handing it on can trust it: nothing the callee does can
  unlock it. NumPy's owner can switch the flag back; nimarray's cannot. This is a wanted
  difference from NumPy.
- A view made before the mark becomes read-only too, where NumPy's stays writable. Also wanted.
- A backend that is not indexed has no writes, and answers `false` to `a.writeable`.
- The tests pin all of it (`tests/test_views.nim`).
