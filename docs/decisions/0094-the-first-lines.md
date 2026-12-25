---
title: The first lines a user types
domain: The design of the library
status: accepted
date: 2026-12-25
touches: what a user types
look: "`like = x` gives a new array the dtype and the backend of `x`. NumPy's `like=` gives only the library, and leaves the dtype at float64. The other way is another word, or a `like` that means the backend alone."
---

## Context

The programs of the usage phase met six lines that are awkward to type, all in the first minutes of a program; the plan of the next phase added a seventh. They are cheap to change
while few programs exist. The post *The first lines a user types* shows each before and after, how other libraries write it, and what scikit-learn and SciPy ask for when they make an array.

## Decision

1. **A list is written in plain brackets, everywhere a function takes one**: `asarray([[1.0, 2.0], [3.0, 4.0]])`, `zeros([2, 3])`, `reshape(a, [2, -1])`, `sum(a, axis = [0, 1])`. A seq is taken
   as before. Lists of numbers go as deep as the array has axes.
2. **A backend may follow the data or the shape**, without a dtype before it: `asarray([1.0], bkTape)`, `arange(n, backend(x))`.
3. **`like = x` makes a new array to use with `x`**: with its dtype, on its backend. It is there wherever an array is made from nothing: `asarray`, `zeros`, `ones`, `empty`, `full`, `arange`, `linspace`, `eye`.
4. **A plain number is not turned into an array by itself.** A function that wants an array is given `asarray(0.5, like = x)`. A converter would make a `float64` of it, whatever stands beside it.
5. **An argument that may be left out has no value of ours.** One such argument is a second overload, as `diff` has. For several, Nim has `Option` (not for arrays on Nimony at the pin), or the program picks a value, as the example `elementwise.nim` does.
6. **A program for Nimony includes nothing of ours.** `{.raises: ArrayError.}` on a procedure is enough on both compilers, also with `-d:nimarrayStop`. The examples are written so.
7. **A list takes the dtype it is asked for, or fails.** `asarray([1, 2], dtFloat32)` works, and did not. `asarray([1, 300], dtInt8)` fails, as in NumPy 2 and as one number did; it wrapped around to 44.

Pietro accepted it as built on 25 December 2026, the option recommended to him, among `like` for the backend alone, another word, and brackets without `like`.

## Consequences

- Programs written for 0.1 compile as they are. Only the second half of point 7 changes an answer, into an error.
- `like` on whole numbers gives whole numbers: `zeros(3, like = labels)` counts, and `asarray(0.5, like = labels)` fails. Positions want `backend(x)`, not `like`.
- The requests to a backend (`reduce`, `filled`, `emptyValues`) keep taking a seq: a program seldom calls them.
- On Nimony, a list in brackets beside a named argument stops the compiler unless the last overload of a name has every argument: `src/nimarray/compat/lastnames.nim` adds one that nobody can call.
