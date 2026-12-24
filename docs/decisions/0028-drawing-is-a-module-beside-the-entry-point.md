---
title: Drawing an array is a module of the library that the entry point leaves out
domain: The design of the library
status: proposed
date: 2026-12-24
---

## Context

The side quest [Pictures of an array](../devlog/pictures-of-an-array/) drew a toy array as
its memory, its strides and its shape. Pietro asked, on 24 December 2026: "how are the
drawings made? Did we add an api for that? I think a standard way to visualize could be a
nice addition. Should we add this to the library and keep it updated?", and chose to do it
after the CPU backend, on the real array. The step
[A standard way to draw an array](../devlog/a-standard-way-to-draw-an-array/) built it, and
had to choose what the roadmap left open: where the function lives and what it is called,
where a drawing gets its colours outside this site, whether there is a text drawing, and when
a large array is cut.

What was measured: a small program grows by about 60 KB in C and 108 KB in JavaScript when it
draws one array; one that does not import the module carries nothing of it.

## Decision

Proposed, waiting for Pietro. The options he was given for where it lives:

- **A. A module of nimarray that `import nimarray` leaves out** (recommended, and what the
  step built): `import nimarray/draw` gives `draw(a)`, SVG text, and `drawText(a)`, plain
  text. It is released, tested on the three targets and documented with the library, so it
  cannot fall behind it; a program that draws nothing pays nothing.
- **B. Part of `import nimarray`**: `draw` is always there, as `$` is. One import less to
  know about; every program can name it, and Nim leaves it out of a program that does not
  call it. The entry point then promises a drawing API to everybody.
- **C. A package of its own**: the library stays smaller on paper, and the drawing needs its
  own releases and can fall behind the array it draws.

With it, the choices the step made, each small and easy to change:

1. **Names**: `draw` for SVG, `drawText` for a terminal, `drawBeside` for arrays on one line
   with a sign between them (`a + b = c`), `drawOptions` for the options, `drawCss` for the
   rules a site takes.
2. **What `draw(a)` shows** (Pietro's review, 24 December 2026: "do not be driven by our
   initial use to explain arrays and their memory"): the array as its shape says, under a
   header with its shape, its dtype and its backend, for looking at what an array holds.
   Each other part is asked for and controls its own words: `memory = true` (the memory,
   the jumps, the strides and the start), `notes = true` (which axis went where), `mark`
   (items to mark; `itemsReadBy(a, v)` lists the ones a view reads). What was left out of
   a large array and a `legend` are always written.
3. **The common options are arguments of `draw`**: `draw(a, memory = true, edge = 3)`. The
   rarer ones (names of axes, `keep`, the look) are fields of `drawOptions`, given whole.
   `drawText` has the same defaults and takes `memory`.
4. **What is drawn** is one record, `Strided` (the memory as one row, a shape, strides, an
   offset), so a page with a toy array of its own can use the same drawing. `strided(a)`
   makes it from an `Array`.
5. **One new function in the core**: `memory(a)`, all the numbers an array reads from, also
   the ones a view steps over, as a copy. A drawing cannot be made without it, and it is the
   only thing the drawing asked of a backend (a requirement of the concept `Viewed`).
6. **Colours**: a drawing has classes and no colour of its own for the tiles. By default it
   carries the CSS and a palette for light and dark (following the reader's system) and its
   own paper, so a saved file stands alone in a browser. A site asks for `style = false`
   (or takes the colours away from a drawing with `withoutStyle`), takes `drawCss()` once
   and sets a few CSS variables: this site does.
7. **Any number of axes**: the last two are a grid, the one before repeats the grid side by
   side, the one before that repeats the line of grids; of the axes before those only the
   first step is drawn.
8. **Large arrays**: an axis too long to draw is drawn as its head and its tail, with dots
   in the gap and the numbers of the steps beside it, as NumPy prints one; so is the memory.
   By default a drawing holds at most 48 items of memory and 4096 tiles (`maxMemory`,
   `maxTiles`), 12 grids on a line and 6 lines. `edge` asks for so many steps at each end of
   every axis, `keep` names the steps of each axis (`headAndTail` writes the list, with
   steps in between), and the drawing says what it drew of how much.
9. **A backend without views** (the tape) is drawn as the array alone, and the drawing says
   that the backend does not show how it keeps its numbers.
8. `$` stays the nested brackets: it is not replaced by `drawText`.

## Consequences

- The Reference has the module, with an example for each function, and the tests run it on
  Nim, on Nimony and on JavaScript, where the text drawing is compared letter by letter.
- The posts *Pictures of an array*, *Why so many dimensions?* and *The reference CPU backend*
  draw with the library; what only one post draws (a mosaic, a sound) stays in that post.
- A page of this site draws an array with the block `nbArray`.
- Non-browser programs that read SVG without CSS variables show the tiles black. If that
  matters, a later option writes the colours in each tile.
- If Pietro chooses B, the entry point imports and exports the module and nothing else
  changes; if C, the module moves out with its tests and the posts depend on the package.
