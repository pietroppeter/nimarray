---
title: The look is Tessere
domain: How we work
status: accepted
date: 2026-12-24
---

## Context

The site was given a look called Abaco in one sitting, without Pietro, and the first post asked
whether it was the right one. Its first primary colour, a red, read as an error and became a
pink the same day. The post [The look, iterated](../devlog/the-look-iterated/) then put four
looks side by side, each with a name, six colours per mode, its shapes and three typefaces:
Abaco, Telaio, Tessere and Millimetrata. Any of them could be worn on the whole site, and the
three parts could be mixed.

## Decision

Pietro chose **Tessere**, on 24 December 2026, on a card that offered the four looks whole.

- The name is Tessere, the tiles of a mosaic: every tile holds one value.
- The colours are marble and basalt for paper and ink, porphyry purple for the reference, blue
  glass for nimarray, gold leaf for a warning and malachite for done.
- The shapes are tiles: three before a heading, a row as a rule, four in the wordmark, square
  corners and square dots.
- The typefaces are Space Grotesk for headings, Atkinson Hyperlegible Next for text and
  Atkinson Hyperlegible Mono for code.

## Consequences

- `docs/theme.nim` is Tessere. The try-out of the looks (its rules, its scripts) is removed.
- The post keeps showing the four looks from its own data, and the typefaces of the three not
  chosen stay in the repository for that page only.
- The roles of the six colours do not change, so no page had to change its blocks.
- A later change of look is a new record that supersedes this one.
