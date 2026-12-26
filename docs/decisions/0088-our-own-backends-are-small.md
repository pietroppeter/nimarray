---
title: Our own backends need nothing and stay small
domain: The design of the library
status: accepted
date: 2026-12-25
---

## Context

nimarray has a backend in plain Nim, one that records, and one that hands the work to Arraymancer for a program that asks (decision 0084). A
question comes back with each new idea: does it belong in our backends, or behind the interface? Pietro said it on 25 December 2026, asking whether to
keep embedded in mind: "I like to think the backends we give here are zero deps and “minimal” but still fast enough and the interface gives you access to
more powerful ones". The same day he said yes to recording it.

## Decision

- **The backends written here need no package**: Nim's standard library, and the C compiler that is there already.
- **They are minimal.** They have what the standard asks for, in as little code as gives NumPy's answers. A faster way that needs much more code, a
  processor's own instructions or another library belongs to another backend.
- **They are still fast enough**: a loop that is slow for no good reason is mended, as in *The slow loops, one reason each*. "Enough" is judged beside NumPy
  on the page *Benchmark*.
- **The interface is the way to more power.** A program that needs more asks for another backend, and its formulas stay as they are.
- **Small devices are kept in mind, not promised.** The reference backend must keep compiling for a 32-bit processor without an operating system, as it does
  today (*How small can nimarray get?*). Nothing is said about size or speed there.

## Consequences

- A proposal to borrow something for speed says first why it is not a backend of its own.
- Decision 0006 (plain Nim by default, what is borrowed behind a switch) stays. This one says how large the plain part should grow.
- A change that makes the plain backend much larger says by how much, and what it buys.

## One more reason, added on 26 December 2026

The decision is as it was. Pietro gave another reason for it: "one additional reason I do not want to push too much performance in this library is because that
kind of work requires real expertise to steer AI correctly and I lack it. AI can steer itself with benchmark but those easily lie and the one that it runs the easiest
on Claude VM are not that much representative." The page *Benchmark* says so at its top.
