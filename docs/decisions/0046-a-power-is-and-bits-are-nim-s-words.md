---
title: A power is `^`, and bits are Nim's words
domain: The design of the library
status: proposed
date: 2026-12-24
touches: what a user types
look: `and`, `or` and `xor` between arrays refuse a bool beside an integer, where NumPy goes on. `-x ^ 2` is settled: Pietro keeps it as Nim reads it (25 December 2026).
---

## Context

The step *The rest of the elementwise functions* gives arrays a power, the bits of integers and
the shifts. Python spells them `**`, `~`, `&`, `|`, `^`, `<<` and `>>`. Nim has all of them for
its own numbers under other names: `^`, `not`, `and`, `or`, `xor`, `shl`, `shr`. The rule of
the earlier records is to do what a Python user knows, and Nim's own way where Nim has one
(0026, 0029).

Nim decides the strength of an operator from its spelling, and a library cannot change it.
Tried on Nim 2.4:

| Written | Nim reads | Python reads the same thing as |
|---|---|---|
| `2 * x ^ 2` | `2 * (x ^ 2)` | the same |
| `x ^ y ^ z` | `x ^ (y ^ z)` | the same |
| `-x ^ 2` | `(-x) ^ 2` | `-(x ** 2)` |
| `2 * x ** 2`, if `**` were defined | `(2 * x) ** 2` | `2 * (x ** 2)` |
| `1 + a shl 2` | `1 + (a shl 2)` | `(1 + a) << 2` |
| `a > 1 and a < 4` | `(a > 1) and (a < 4)` | `a > (1 & a) < 4` |
| `flags and mask == mask` | `flags and (mask == mask)` | `(flags & mask) == mask` |

Two of these can give a wrong answer in silence. `exp(-x ^ 2)`, a bell curve copied from
Python, grows where it should fall. And `flags and mask == mask` puts a bool beside integers, which
NumPy's rules accept, counting true as 1.

## Decision

1. **A power is `^`**, with Nim's strength, on arrays, with a number on either side, and in
   place (`^=`). `**` is not defined. With the numbers 2, 0.5 and -1 as exponents it is a
   product, a square root and a division, as in NumPy.
2. **`-x ^ 2` means `(-x) ^ 2`**, as for Nim's own numbers. The Reference, the user guide and
   `llms.txt` say so. Nothing refuses it.
3. **Bits are Nim's words**: `not`, `and`, `or`, `xor` on bools and on integers, `shl` and `shr`
   on integers. Python's symbols are not defined.
4. **These operators refuse a bool beside an integer.** The functions (`bitwiseAnd` and the
   others) promote as NumPy does. The error says where the parentheses go.
5. **Functions keep the standard's names**, so `asin` and not `arcsin`, which is both NumPy's
   older name and Nim's; the functions of floats refuse integers, as the standard allows
   (NumPy turns them into floats of a size that depends on the integer's).

**Chosen by the agents, not by Pietro.** On the evening of 24 December 2026 he left the open
choices to the threads until his review: "Keep working and take decision yourself. I will
review tomorrow". This record stays `proposed` until then. All five points are a few lines to
change today, and harder to change once programs use them; point 2 first.

The other ways, for each:

1. `x.pow(2)` and no operator; `^.`, as Arraymancer.
2. Refuse `-x ^ 2` when compiled and ask for the parentheses, as JavaScript does: a macro on
   Nim 2 and a plugin on Nimony that look at the program's text, which decision 0029 took out
   for `@`.
3. `&` and `|`: in Nim `&` joins strings and seqs, and both would have other strengths than in
   Python.
4. Promote, as NumPy does, and let the mistake pass; refuse in the functions too, which would
   be a difference from the referee's values.
5. Nim's `arcsin` beside `asin`; `sqrt` of integers gives `float64`.

**Pietro's answer on point 2**, 25 December 2026, asked whether `-x ^ 2` should be refused when a program is compiled, as the
agents suggested after *Heal a picture*: "for me it is normal that reading and the fact we need parentheses, move on no
refusal". So point 2 stands as written. He has not spoken of the other points, and the record stays `proposed` for them.

## Consequences

- A formula is typed almost as in NumPy; the minus in front of a power is one more place, after
  `0 .. 2`, where a habit from Python gives another answer without an error.
- A mask is `a > 1 and a < 4`, with no parentheses.
- Code that adds bools to bits on purpose calls the function.
