---
title: Several arrays go in as a list, several answers come back with names
domain: The design of the library
status: proposed
date: 2026-12-24
touches: what a user types
look: Several arrays are one list, `meshgrid([x, y])`, as in `concat`. The other way: `meshgrid(x, y)`, as in Python.
---

## Context

The step *The rest of creation, manipulation, sets and searching* adds functions whose shape in
Python has no exact twin in Nim: some take any number of arrays (`np.meshgrid(x, y)`), some give
several back in a named tuple (`np.unique_all(x).inverse_indices`), and some take either an array
or a number. `concat([a, b])` and `stack([a, b])` already take a list, in Python too, and
`nonzero` gives a seq.

Nim can take any number of arguments (`varargs`), but then an argument with a name after them
(`indexing = "ij"`) and an overload for a list are harder to tell apart, on two compilers.

## Decision

1. **Several arrays are one argument, a list**: `meshgrid([x, y])`, `broadcastArrays([a, b])`,
   `broadcastShapes([@[2, 1], @[3]])`, as `concat` and `stack`.
2. **Answers of one kind come back as a seq**: `meshgrid`, `broadcastArrays`, `unstack`.
3. **Answers of different kinds come back as a tuple with names**, the standard's in camelCase:
   `uniqueAll(x)` has `values`, `indices`, `inverseIndices` and `counts`. It can be taken apart,
   `let (values, counts) = uniqueCounts(x)`.
4. **`meshgrid` gives new arrays**, as NumPy does, that can be written to. `broadcastArrays` and
   `unstack` give views; the first are read-only, as every stretched array is.
5. **`asarray(a)` of an array is that array**, not a copy. `copy = true` copies, and
   `copy = false` fails when the dtype asked for needs a copy.
6. **`prepend` and `append` of `diff` are arrays**, given by name: `prepend = asarray(0)`. An
   array with no axis stands for a whole edge.
7. **The `unique` functions answer sorted**, all four. The standard leaves the order open.
   NumPy's `unique_values` answers in the order of a hash table, which nobody can rely on, and
   its other three are sorted.

**Chosen by the agents, not by Pietro.** On the evening of 24 December 2026 he left the open
choices to the threads until his review: "Keep working and take decision yourself. I will
review tomorrow". This record stays `proposed` until then.

The other ways:

1. `varargs`: `meshgrid(x, y)`, one pair of brackets less, beside a `concat` that needs them.
2. A tuple for two arrays, `let (gx, gy) = meshgrid(x, y)`: it reads well, and needs an overload
   for each number of arrays.
4. Views for `meshgrid` too: no memory, and a write to one fails.
6. A plain number for `prepend`, with an overload for each side and each kind of number.

## Consequences

- `let g = meshgrid([x, y])`, then `g[0]` and `g[1]`: a seq cannot be taken apart in one line.
- All of it is a few lines to change today.
