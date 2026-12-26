---
title: On a GPU a product is made in blocks, and a long one in pieces
domain: The design of the library
status: proposed
date: 2026-12-26
touches: what stays inside
look: "A product with a small answer and a long way to go, such as `X.T ∙ e` of a fit with 100,000 rows, adds its numbers in pieces of 512. The last digits are not those of adding from the first to the last: they are nearer to the exact answer. It is the same exchange as for a long sum, to which Pietro said yes. The other way is to keep the order, and be about ten times slower there."
---

## Context

The first matrix product of the GPU backend gave each item of the answer a worker of its own, which read a whole row and a whole column. The post *A matrix product in blocks* compares fourteen kernels on GitHub's Mac.

## Decision

- **A worker makes a block of the answer, four rows by four columns**, or four by one when the answer is a column. A number that is fetched serves four items. The products of an item are still added from the first to the last, so a kernel's order is that of the plain way.
- **The kernel reads any array through its strides**: nothing is packed or copied before.
- **When the answer has at most 4,096 numbers and each adds 1,024 products or more, they are added in pieces of 512**, and the sums of the pieces after. A small answer would give work to few workers.
- **The plain kernel stays**, behind `gpuPlainProducts(true)`, and the tests compare the two.
- **Two things that were tried stay out**: a kernel without checks of its indices, which gained nothing once the work was in blocks, and after a mistake of ours would read memory that is not ours; and the GPU's own products of 8 by 8, which helped at side 1,024 and not at 2,048, and need a change to wgpu-native.

## Consequences

- Added in pieces, a product is held to the rule of decision 0121 for a long sum: away by one unit in the last place of the sum of the sizes at most.
- The same product can have other last digits with 1,023 steps and with 1,024.
- On a graphics card with memory of its own, tiles in the memory of a group may win. They lost on Apple's and on the processor that plays a GPU, and no other was here to ask.
