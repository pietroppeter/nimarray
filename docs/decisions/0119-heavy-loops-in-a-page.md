---
title: In a page, the heavy loops come along in WebAssembly
domain: The design of the library
status: accepted
date: 2026-12-26
---

## Context

A browser runs narry compiled to JavaScript, whose loops have no vector instructions. The post *Our loops in WebAssembly* compiled the whole CPU backend to WebAssembly and measured three ways to use it: the arrays
live there; they stay in JavaScript and are copied in and out for one call; or the same copy, with a file that holds only two loops.

- Arrays that live there make almost everything faster, and nobody frees them in time: `nim js` runs no destructor behind a reference, and a browser says that an object is gone only when the program pauses.
- A copy costs more than an addition or a sum saves. It is nothing beside a matrix product or a sort, which do much work on each number.
- WebAssembly's C library has an `exp` and a `pow` of its own, whose last digit is not always that of JavaScript. A product and a sort have the same bits everywhere.

## Decision

- **No WebAssembly backend in the library.** The one of the post stays in its data folder, as a backend from outside.
- **The CPU backend, compiled with `nim js`, will hand the matrix product and the sort of floats to loops of ours in WebAssembly**, carried inside the program as text. The numbers are copied in and out, and nothing stays there after the call.
- **Only where the bits are the same**, and only from the size where it pays.
- **The plain loops stay**, and answer where a page's rules forbid WebAssembly or a browser is too old. A program asks for nothing and cannot tell, except by the time.
- The compiled text is in the repository beside its source, and CI compiles it again and compares, so that nobody needs clang to build a page.

## Consequences

- This is for the browser what decision 0096 is for a processor's wide registers: two requests, chosen when the program starts, with the same bits.
- `exp` and long formulas do not gain. If a program in a page needs that, the question of who frees an array comes back, and a GPU backend in a page has to answer it anyway.
- The step `loops-in-webassembly` builds it.
