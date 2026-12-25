---
title: Three names of the standard that have another name here, or none
domain: The reference
status: accepted
date: 2026-12-25
---
## Context

Milestone M3 asks for every row of the coverage map outside the two extensions, except the three
of DLPack. When the other steps of phase 2 were merged, seven rows were not done. Four are attributes
(`dtype`, `shape`, `ndim`, `size`): they are there since phase 1, and only lacked a test of their
own. The other three are what this record is about:

- `device`, and `to_device(device, stream=None)`. Decision 0015 already says that a device is a
  backend here.
- `__array_namespace__`. In Python a function receives an array and does not know whose it is:
  `xp = x.__array_namespace__()` answers with the module, and the function then calls `xp.sum(x)`.

## Decision

1. **`device` is `backend(a)` and `to_device` is `to(a, backend)`**, and their rows are done. `stream` is
   left out: it names the queue of a GPU, and no backend has one. A backend that needs it brings it.
2. **`__array_namespace__` is left out.** In Nim the compiler finds the functions of an `Array` from its
   type, and a module is not a value that a program can hand around. What a program asks while it
   runs (the dtypes, the backends, what they can do) is in `arrayNamespaceInfo()`.

Chosen by the agents while Pietro was away ("Keep working and take decision yourself. I will review
tomorrow", 24 December 2026).

**Pietro's answer**, 25 December 2026, asked about this record and three others with the case for and against each: "Yes to all 4".

## Consequences

- The row has a status of its own on the coverage map, `left out`, and the text of M3 names it beside the
  three of DLPack. With it, milestone M3 is reached.
- A Python package made with nimarray may need the name. It would be written in its Python layer.
- A function for the arrays of several libraries, which Python writes with `__array_namespace__`, is
  written in Nim with a concept or a type parameter. Nobody has asked for one yet.
