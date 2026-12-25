---
title: One check for a whole walk, and a mask where positions go
domain: The design of the library
status: accepted
date: 2026-12-25
---

## Context

Decision 0054 (proposed) turned the index checks off inside the loops of the cheap operations and put
one check at each run in their place. The step *Faster loops* wrote every other loop of the CPU backend the
same way, and met four things that 0054 leaves open. The post
[Every loop over plain rows](../devlog/every-loop-over-plain-rows/) has the measurements.

- A check at each run is too much when a run has five items.
- New memory was filled with zeros, and then with the answer.
- `a[mask]` turned the mask into positions by reading it out of its backend: six times the time of NumPy.
- `argmax` was four passes over the array, for want of a request.

## Decision

Proposed by the thread that built the step, while Pietro was away.

**Pietro's answer**, 25 December 2026, asked whether `pick` and `takeWhere` should be public, since `a[1]` and `a[mask]` do the
same: "they do seem nice to make public to be honest". They stay public: they help where the axis is a variable, which the brackets
cannot say. Then, on the record as a whole: yes.

1. **One check for a walk.** Before a loop starts, the first and the last position it will reach in
   each of its rows are compared with the lengths of the rows, in every build. Inside, nothing is checked.
2. **New memory is not zeros.** On C and on Nimony a new buffer holds whatever was there, and in a browser
   holes. A loop writes every item. Whoever needs zeros asks for them.
3. **`take` and `scatter` accept a mask.** The indices are integers of any shape, or an array of bools with one axis, as
   long as the axis they pick from. In a program the request has its own name, `takeWhere(x, mask, axis)`: `take`
   with bools still fails there, as the standard has it.
4. **`argmax` and `argmin` are reductions**, two more names in `ReduceOp`.
5. **`pick(a, axis, at)`** gives one item along an axis, which goes. `a[1]` was a slice and then a reshape.

## Consequences

- The two names can still change before the first release. After it they have to keep working.
- A backend from outside must have `pick`, and its `take` and `scatter` must accept a mask. A backend made of the CPU backend's
  arrays, as the example `tally` is, passes them on.
- A mistake in the strides of a view is found by the check of the walk. A loop that forgets to write an item is
  not found by any check: the referee is what finds it, since the numbers are then not NumPy's.
- `unique*`, `nonzero` and `isin` are written with requests alone, so they run on any backend with the capabilities.
