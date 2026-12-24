---
title: One array type over a closed set of backends; the concepts check the backends
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

Decision 0002 said the interface is a set of concepts and the functions are generic over them.
Decision 0011 made the element type a value (the dtype), decision 0015 made the backend a value
too, chosen when the program runs, from a closed set, reached directly, in one module; and it
left open "what becomes of the concepts (a way to check a backend inside the library, or
nothing)" for the step *The concepts*. This record is that step's answer. It is the shape of the
public interface, so it waited for Pietro.

He read the code in the post and was not convinced at first (24 December 2026): "The concept
gave you also an interface of all the operations allowed to be used, how does this work with
the type? We have a list of ops too?" The answer is the post's section *Where is the list of
operations?*: the procedures exported on `Array` (the Reference), the two enums of `ops.nim`
with `supports`, and the concepts for the backends; and the other design, every function as a
requirement of a concept, with its cost. He then asked why the design moved from concepts to a
type (a concept exists only when compiling, so concepts as the interface put the backend in
the type, which decision 0015 turned down), and answered: "Ah right it depends on the backend
at runtime dependency. I think I am ok with the decision".

The step built it with two small backends and ran it on Nim 2 (C and JavaScript) and on Nimony;
the post [One array, two backends](../devlog/one-array-two-backends/) tells how.

## Decision

- **One type, `Array`.** A program's arrays have one type. It is an object with a variant part:
  a field says which backend holds the numbers, and the branch of that backend holds the
  backend's own array. `dtype(a)` and `backend(a)` are values read when the program runs.
- **The concepts stay, inside the library.** A backend's own array type satisfies concepts,
  one per capability, each with all its requirements spelled out:
  `Stored` (a dtype, a shape, numbers in and out), `Elementwise` (an operation on every
  element, a conversion of dtype), `Indexed` (one element read or written in place). A backend
  satisfies the ones it can. The module that reaches the backends calls each through a
  procedure generic over a concept, so a backend that lacks a requirement does not compile, on
  both compilers. A user's program never names a concept.
- **A capability a backend lacks is asked for with `has(backend, capability)`**, and using it
  anyway fails (decision 0019) with a message that names the backend.
- **An operation is a value.** The elementwise functions are two enums (`UnaryOp`, `BinaryOp`):
  a backend writes one procedure for each enum, not one per function, and a function of the
  standard is one line (`add(x1, x2)` is `apply(bAdd, x1, x2)`).
- **The functions promote, the backend computes.** A function of the standard converts its
  arguments to their common dtype (decision 0012) and gives the backend two arrays of one
  dtype. Promotion is written once, not once per backend.
- **Numbers enter and leave a backend as `Values`**: a dtype, a shape and the elements in a
  flat seq. It is how tests, the referee and pages fill and read any backend the same way.
- **Two arrays on two backends in one call fail**; `to(a, backend)` moves one, by name.
- **There are always at least two backends that differ.** Beside the one that computes there
  is `tape`, which records operations and runs them when the numbers are read, and is not
  `Indexed`. It keeps the library honest about what a function may assume.

## Consequences

- The line of decision 0002 that decision 0015 replaced is settled: the concepts are a check
  on backends, made when the library is compiled, and the conformance test
  (`tools/conformance.nim`) is the check on values, made on every backend.
- Adding a backend inside the library is a module, a name in the enum `Backend`, a field in
  `Array`, and a branch in each `case` of `src/nimarray/backend.nim`: the compiler lists the
  branches that are missing.
- On JavaScript, Nim copies an object that is returned through another object. An array whose
  numbers sit directly in the variant part is copied at every operation (the post measured
  it). The reference backend holds its numbers behind a `ref`, which sharing (decision 0014)
  needs anyway.
- The toy backend that computes is a stand-in: the step *The reference CPU backend* replaces
  it.
- The names (`Array`, `Values`, `Backend`, `bkToy`, `apply`, `has`, `to`) are part of this
  proposal and can change before a release.
