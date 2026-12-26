---
title: Sparse tables come in by two products
domain: The design of the library
status: accepted
date: 2026-12-26
touches: what a user types
look: "A few models take a sparse table, and the rest say no. The other two ways are none, which leaves words in texts out beyond a few thousand of them, and all, as scikit-learn, where one test in eight is about them."
---

## Context

A sparse table keeps only the numbers that are not zero. Pietro, on 26 December 2026: they may not always be required, or worth it. The post [Are sparse tables worth it?](../devlog/are-sparse-tables-worth-it/) measured four uses on real tables.

- **Words in texts** need one: with all the words the full table has 700 times the bytes, and with the 4,000 commonest it fits, learns 8 times slower and gets fewer answers right.
- **Categories turned into columns** need only the position of each 1. **A graph of neighbours** starts as two ordinary arrays. **A system on a grid** needs a product, which is a few slices.
- The models that learn from words ask for two products, the table times a full one and a full one times the table. Our logistic regression ran on a sparse table by changing types and names, and learnt the same.

The working names of the two libraries after narry are algy (after SciPy) and learny (after scikit-learn).

## Decision

1. **narry has no sparse array**: no backend, and no new request. Everything but a product would fill it.
2. **algy has a concept for a table that can multiply** (the two products and the sizes), one sparse table kept by rows, and a table of positions for categories. A program can bring its own, such as the slices of a grid.
3. **learny's models that learn by products take any table that can multiply**: linear models, naive Bayes, k-means, the main directions of a table. The others take an `Array`, and refuse the rest with a message that says so.
4. **It is built with the first model of learny that is given texts**, not before.

Pietro accepted it on 26 December 2026 as a start, and asked not to overdo sparse tables: anything past these four points is a new question for him.

## Consequences

- A model that learns by products is written so that its table is only multiplied, and never filled, centred or copied. The mean is taken away inside the product, as scikit-learn does.
- No arithmetic on sparse tables, no indexing, and no family of kinds to convert between.
- A sparse table lives on the processor. On a GPU it waits for somebody who needs it.
- Splitting a sparse system into triangles is not planned. Systems from meshes would ask for it, and then this is looked at again.
