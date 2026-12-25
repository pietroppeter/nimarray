---
title: A write through the brackets changes the array or fails
domain: The design of the library
status: proposed
date: 2026-12-25
touches: what a user types
look: One hole is left: `f(a[mask]) += 1`, with a function of the user's own, is lost and nothing says so. The other way: copy NumPy, where more such lines are lost.
---

## Context

Decision 0048 says what an array between the brackets means. Building it asked four more
questions, which this record answers. Like 0048 it was taken while Pietro was away, and is open to
his review.

- What a mask reads is a copy, so some lines that look like a write would change only the copy.
- A backend that records has no place in memory to write to, and 0048 wants `a[mask] = 0` there.
- On the CPU backend a part of an array is a view, and sees a write into the array. On a
  backend that records, a part was recorded before the write, and would show the old numbers.
- No backend had a request for a write at chosen places.

## Decision

- **An operator in place looks at its left side when the program is compiled.** `a[mask] += x` is
  `a[mask] = a[mask] + x`: the part is read once, computed, and written back. It is a macro on
  Nim 2 and a plugin on Nimony.
- **A write into what an array picked fails**, on every backend: `a[mask][0] = 1`,
  `a[rows].T += 1`. NumPy runs the first, changes nothing and says nothing.
- **Two requests.** `writeWhere(a, mask, b)` writes where a mask is true. `scatter(a, places, b)` writes at a list
  of positions, along one axis or several made one. The first has a concept of its own,
  `Masked`, and a capability, `capMasked`, because a backend that records can answer it. The second is
  part of `Indexed`.
- **On the tape a masked write turns the array into a recorded `where`**, and every name of that
  array sees it. A part read before the write fails when it is used, with a message that
  says to read it again. Writing into a part is refused. Positions are not written on the tape.
- A plain list works as positions: `a[@[2, 0]]`, `a[[2, 0]]`.

## Consequences

- A line either does what it does in NumPy, or stops. The exception is an array handed out by a
  procedure of the user's own: if `f` returns its argument, `f(a[mask]) += 1` changes a copy, and nothing
  says so. The library knows its own functions that return a view, and no others.
- A new function of the library that can return a view is added to the list the macro reads
  and to the list the plugin reads.
- Statements in front of the brackets, `(echo 1; a[mask]) += 1`, do not compile: they would run
  twice.
- A backend from outside needs `scatter` to keep saying it is `Indexed`.
- On the tape an array read in parts and written in between has to be read again. A tape that
  knew every part of an array could do better, and no program asks for it yet.
