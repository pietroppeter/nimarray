---
title: Names for axes, labels and chunked storage are layers on top of Array, not parts of it
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Pietro asked, on 24 December 2026, "whether it make sense to put some of the functionalities
of xarray and zarr in nimarray". xarray gives the axes of an array names and its positions
labels; Zarr stores an array in compressed chunks. The post
[Labels and chunks](../devlog/labels-and-chunks/) took both apart and read what other
ecosystems did with the pieces:

- xarray is four layers over an array (names, labels, datasets, trees). Only the first is
  small, and xarray's own roadmap wants it as a separate package.
- PyTorch put names inside its tensor. The feature stayed a prototype from version 1.3 to
  2.12, never covered indexing or the modules of neural networks, and its documentation has no
  page for it after that. Julia's NamedDims.jl and DimensionalData.jl, which live, are
  wrappers around any array.
- Zarr is, in Python, Julia and Rust, a library beside the array library, split in a core,
  codecs (C libraries) and stores. It returns an ordinary array.
- The Array API standard has no names for axes, and lists I/O and missing data as out of its
  scope.
- A names layer needs from an array only functions the standard already has (reductions
  along an axis, `permute_dims`, `expand_dims`, `take`, broadcasting). A Zarr reader needs one
  thing: an array made from existing bytes, a type and a shape, without a copy.

The post gave four options: keep both out and try each as a side quest (A), names inside
`Array` (B), a names module in nimarray now (C), a small xarray and a Zarr package as projects
of their own (D).

## Decision

Option A. Pietro chose it on 24 December 2026, on a card that listed the four options: "A. Keep
out, try as side quests".

- **`Array` holds no names for its axes, no labels and no storage.** Its interface stays the
  standard's: an axis is a number.
- **Names for axes are a wrapper**: a type that holds an `Array` and a name for each axis, as
  values read when the program runs, and calls the standard's functions. It is tried first as
  the side quest *Axes with names*, on the real `Array`, outside `src/`.
- **Labels, alignment, groups and datasets are a library of their own**, not planned.
- **Zarr is a package beside nimarray**, with its own dependencies for the codecs. It is tried
  first as the side quest *A real weather store*, outside `src/`.
- **What nimarray owes them is in the array's memory**: an array from existing bytes without a
  copy, decided in the step *The backend behind a C ABI*.

## Consequences

- Nothing changes in `src/` or in the public interface.
- A user who wants `mean("time")` waits for the wrapper, and until then writes the number of
  the axis.
- The names layer becomes a test of the library: a container built on the standard's
  functions alone. What it misses is a finding for the roadmap.
- Whether the wrapper becomes a module of nimarray, a package, or stays a quest is decided
  after the quest, with its code to judge from. The same for a Zarr package.
- Options B, C and D stay open: a later record can take one of them up, with the quests' code
  to judge from.
