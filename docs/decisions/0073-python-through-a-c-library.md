---
title: The Python package is a C library called with ctypes, and one package
domain: The design of the library
status: accepted
date: 2026-12-25
touches: what stays inside
look: Which door a Python package goes through. The other way is nimpy, whose calls are a little quicker and which is tied to how Python is built.
---

## Context

Pietro, 25 December 2026: nimarray is to be released as a Nim package and as a Python library, with `uv add nimlang` and with what
nimaki uses, and maybe parts of it earlier. The post [nimarray for Python](../devlog/nimarray-for-python/) tried both
ways and gave the result to scikit-learn.

- A C library called with `ctypes` ran on every Python tried, and loaded on the free-threaded one. The module made with nimpy crashed there, and its
  errors are not caught by `except ValueError`. A call through nimpy takes a few microseconds less.
- nimlang can build the C library for Linux, macOS and Windows from one machine.
- The drawing and the random numbers can be imported alone. As packages they would need a third package under them.

Pietro, 25 December 2026: "On the c api I am a bit bummed that Nimpy does not work not sure why. We could go with [ctypes] for now. I would like
to understand better the different tradeoffs". nimpy does work on the ordinary Python; what stops it is above. The step *The ways to offer a library to Python*
looks at the tradeoffs, and may bring a new record.

## Decision

- **The door is a C ABI**, called with `ctypes`, as in nimaki. One function calls the others by name, since dtype and backend are values (decisions 0011 and 0015).
- **nimlang builds the wheels** once it can bring Nim 2.4 and take Nim's flags. Until then `cibuildwheel` does, as in nimaki. Every wheel is checked on the system it is for.
- **The names of the standard are written in Python**, `__array_namespace__` among them (decision 0063). They are a layer over the library, with no arithmetic of its own.
- **One package**, for Nim and for Python. A part is a module to import, not a package.
- What the package lends from NumPy while nimarray lacks it, linear algebra, is said in its documentation and goes away with phase 4.

## Consequences

- The step *The backend behind a C ABI* comes before the package: it lends the address of an array, so that numbers are not copied, and lets one call in at a time.
- The module calls itself `nim_array` inside: SciPy takes any module with `marray` in its name for another library's.
- The Nim package comes first: Pietro asked for a 0.1 on the same day. When to release for Python is Pietro's to say.
