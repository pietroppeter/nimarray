---
title: The matrix product is `∙`, `//` and `%` are Python's, and one element is a view
domain: The design of the library
status: accepted
date: 2026-12-24
---

## Context

The step *Operators and brackets* gives arrays their operators. Most of it needs no decision:
`a + b` is `add(a, b)`, a number beside an array takes the dtype NumPy gives it, and the
brackets were decided in records 0026 and 0027. Three things are choices about the public
interface that a later session could make differently, so they are written here and wait for
Pietro. He decided all three on 24 December 2026, after the step *How array formulas are
written* had looked at what other libraries do and at what Nim offers: the first by choosing
among the options for the product, the other two by accepting them as built.

**1. The matrix product.** Python writes `x @ w`. Nim lets a library define `@` between two
values, but gives an operator its strength by its first character, and `@` is the weakest
there is: weaker than `+`, than `==`, than `and`. So `x @ w + b`, the first line of a
logistic regression, is read by Nim as `x @ (w + b)`. With broadcasting that often has a
shape that works, and the program computes something else without a word. Arraymancer avoids
the question: its `*` is the matrix product and `*.` multiplies element by element, which is
the opposite of NumPy and of the standard.

**2. Floor division and remainder.** Nim's own words are `div` and `mod`, and they round
towards zero: `-7 div 2` is -3 and `-7 mod 3` is -1. NumPy's `//` and `%` round down: -4 and
2. Nim lets a library define `//` and `%`, and both are as strong as `*`, as in Python.

**3. One element.** `a[1, 2]` is "one element, as an array with no axes" (decision 0026), and
what the brackets give is a view (decision 0012). NumPy makes an exception: when every axis
has a whole number, it hands back a number of its own, a copy. The difference shows in two
programs. A swap, `let old = a[0]; a[0] = a[1]; a[1] = old`, works in NumPy on a list and
not with a view (`old` changes with `a[0]`; with rows, NumPy has the same trap). And
`a[1, 2] += 1` works with a view and could not work with a copy: Nim has no way to turn
`a[i] += x` into a read, an addition and a write, as Python does, so the addition would be
done on the copy and lost, silently.

**What other libraries do** (read from their sources on 24 December 2026, after Pietro asked
whether they had been looked at; the step *How array formulas are written* has the full
survey):

| | Matrix product | Element by element | Remainder | One element |
|---|---|---|---|---|
| The standard, NumPy | `@` | `*` | `%`, rounds down, as Python's | the standard: an array with no axes; NumPy: a number |
| Arraymancer (544515d) | `*` | `*.` | `mod`, Nim's | not read |
| neo (6c6a81c) | `*` | `\|*\|` | none | the element (`var` on a `var` matrix) |
| ndarray, Rust (53df84a) | `a.dot(&b)` | `*` | `%`, Rust's, towards zero | the element, as a place |

Three things follow. There are two traditions for the product: `*` is the product and the
elementwise one is marked (Arraymancer, neo, and MATLAB and Julia before them), or `*` is
elementwise and the product is spelled apart (NumPy, the standard, Rust's ndarray). The
standard puts nimarray in the second, and no Nim library read uses `@`. Every library keeps
its own language's remainder under its own language's spelling. And on one element the
standard itself says what this record proposes: "for any index, or combination of indices,
which select a single value, the result must be a zero-dimensional array containing the
selected value" (`indexing.rst`, 2025.12); NumPy's number is the exception. The libraries
that return the element can, because they know its type when the program is compiled;
nimarray's dtype is a value (decision 0011).

**What Nim offers for the product**, from the research step: an operator that starts with
`*` or `%` is as strong as `*` (`*@`, R's `%*%`), and Nim has Unicode operators, twenty of
them as strong as `*`: `∙ ∘ × ★ ☆ ⊗ ⊘ ⊙ ⊛ ⊠ ⊡ ∩ ∧ ⊓` and a few more. Tried as plain
procedures on Nim 2.4, on JavaScript and on Nimony at the pin, `∙`, `⊗` and `×` group as
`*` does. And how special the product is: the standard's `matmul` is for matrices, read
generously (two vectors give the inner product; with more axes the last two are the matrix
and the others a stack that broadcasts). It is not a tensor product: `⊗` in mathematics sums
over nothing, and the general operation is `tensordot`.

## Decision

1. **The matrix product is `∙`**, the bullet operator, U+2219: `x ∙ w + b`. It is a plain
   procedure over `matmul`, as strong as `*`, so the product goes first and a chain is read
   from the left, as in Python, with no parentheses and nothing that looks at the program's
   text. In ASCII the product is `matmul(x, w)` or `x.matmul(w)`. `*` stays element by
   element, as in the standard. `@` is not defined on arrays.

   **Decided by Pietro**, 24 December 2026. He first leaned to `*` for the product ("I see
   no particular reasons not to go with * for matrix product. It is a small and easy to
   handle deviation from standard that might improve legibility"), then, after reading why
   Python added `@`: "The product operator is the crux. [...] I am tempted to keep * for
   the elementiwse operation but neither @ nor *@ convince me (the @ has special meaning in
   Nim for sequences). A tensor product Unicode operator would make sense? [...] we could
   have a ascii fallback (or just fall back to method calling)". Given the options, he chose
   "∙ with matmul as ASCII", and gave the reason: "picked dot symbol since now with AI the
   cost of Unicode operator is zero and it helps readability".

   What was built first, and is gone: `@` with a check, a macro on Nim 2 and a plugin on
   Nimony, that refused `x @ w + b` when compiled, because Nim reads it as `x @ (w + b)`.
2. **`//` and `%` are floor division and remainder, with Python's spelling and meaning.**
   `div` and `mod` are not defined on arrays: the words keep Nim's meaning for Nim's numbers
   and never mean something else on an array.
3. **One element through the brackets is a view, like every other part.** `a[1, 2]` shares
   the numbers; `toFloat(a[1, 2])`, `toInt` and `toBool` give a Nim number, and
   `copy(a[1, 2])` an array of its own. This is where nimarray differs from NumPy on purpose
   (decision 0004 asks for a record): the values are the same, the sharing is not.

**Points 2 and 3 were accepted by Pietro** the same day, as built: asked "Accept the other two
points of 0029 as built, and merge?", he chose "Yes, accept both and merge".

Also built, and following from records already accepted rather than new: `==` on two arrays
is an array of bools, as in NumPy (so `if a == b` does not compile; `toBool(all(a == b))`
does); the in-place operators take the array itself, not a `var` (decision 0014: the name
says it changes its argument); the logic of bools is Nim's `not`, `and`, `or`, `xor`.

The other ways, for each:

1. `@` with a check that refuses it beside another operator without parentheses (built
   first; the research step counted that about a quarter of the uses of `@` in scikit-learn
   would have needed parentheses);
   `@` with Nim's strength and a warning (wrong answers without a word); an ASCII spelling
   as strong as `*`, such as `*@` or `%*%`; `*` for the product and `*.` element by
   element, as Arraymancer (a line copied from NumPy would change meaning without a word);
   `⊗` (in mathematics another operation, kept free for `kron`); no operator.
2. `div` and `mod` with NumPy's meaning (familiar words, another meaning than on Nim's own
   numbers); or, beside `//` and `%`, `div` and `mod` with Nim's meaning, towards zero (each
   spelling keeps its language's meaning, as in the libraries above; it takes two new
   operations in a backend, and NumPy's values for them are `trunc(a / b)` and `fmod`).
3. A copy when every axis has a whole number, as NumPy (the swap works; `a[1, 2] += 1` must
   then be refused when compiled, which also refuses `a[0 .. 1] += 1`).

## Consequences

- A formula from a paper or from NumPy is typed almost as it is: the regression of the post
  *Operators and brackets* is its formula, on the three targets.
- A Python user has three things to watch, said in the documentation of the brackets and of
  `∙`: a range includes its end; the last item is `^1`; the matrix product is `∙`, not `@`.
  The third cannot go wrong silently (`@` between arrays does not compile); the first can.
- `∙` is on no keyboard: it is typed with an editor's shortcut, pasted, or written by an AI,
  and three characters look like it and are not operators (`·`, `⋅`, `•`: they do not
  compile). The user guide gets a section on the syntax, with this rationale (Pietro, the
  same day). Who cannot type it writes `matmul`.
- Only the brackets look at a program's text now, which on Nimony at the pin takes a plugin
  (the page *Nim 2 and Nimony*).
- A power (`**` in Python) is not built. Nim's `^` is the natural spelling, and is as strong
  as it should be; it waits for `pow`.
