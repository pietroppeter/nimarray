## devlog: 25 Dec 2026 R | Two ways from here | Build linear algebra next, or first use the library on a piece of scikit-learn and a piece of SciPy? Both orders, what each one delays, and what we would do.
## kind: plan
import std/[strutils, strformat, json, os, tables]
import nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "two_ways_from_here"
let calls = parseFile(here / "calls.json")
let regression = parseFile(here / "regression.json")
let speed = parseFile(docsDir / "devlog" / "data" / "every_loop_over_plain_rows" / "measured.json")

nbText: """
## The question

Phase 2 is [closed](../milestone-three/). Two phases could come next, and neither needs the other to be
finished:

- **Linear algebra and Fourier transforms**: the two extensions of the standard, 39 names, of which two
  are done. It is next on the [roadmap](../../roadmap/) today.
- **Use it**: write a logistic regression in scikit-learn's style and a piece of SciPy with the library,
  compare their answers, and list what was missing or wrong.

**We would use it first.** This is a proposal. The roadmap keeps its order until Pietro chooses, and no step
of either phase starts before that.

## The two orders
"""

nbMermaid("""
flowchart TD
  b(["what to borrow"]) --> p["products, solve"] --> f["svd, eigh"] --> q["fft"] --> v["fast versions"] --> u["use it"]
  r["reference fits"] --> o["an optimiser"] --> l["a regression"] --> c["a piece of SciPy"] --> w["what was missing"] --> a["linear algebra"]
""", "On the left, linear algebra first: the library is used at the end. On the right, use it first: linear algebra is built at the end, with a list of what was called and what was slow. The round box is research.")

nbText: """
| | Linear algebra first | Use it first |
| --- | --- | --- |
| Comes soon | `solve`, `inv`, `qr`, `eigh`, `svd`, `fft`, and a fast matrix product | A fit that agrees with scikit-learn, a function that agrees with SciPy, and a list of real gaps |
| Waits | The first proof that the library serves what it is for | Everything built on a decomposition: PCA, linear regression by least squares, Gaussian processes. Large matrix products stay slow |
| Main risk | We build what nobody calls, and leave out what they do | We find that the pieces we chose need a decomposition after all |
| First decision for Pietro | What to borrow, the library's first dependency | Which piece of SciPy |

Phase 2 took a night. If the next ones go at that pace, whichever comes second waits for days, not months. The choice is less
about time than about what we will know when we build the second.

## What scikit-learn calls
"""

block:
  var total: CountTable[string]
  for home in calls["calls"].keys:
    for name, n in calls["calls"][home]:
      if name in ["LinAlgError", "LinearOperator", "aslinearoperator", "get_blas_funcs"]: continue
      total.inc(name, n.getInt)
  total.sort()
  const standard = {"norm": "`vectorNorm`, `matrixNorm`", "svd": "`svd`", "eigh": "`eigh`", "solve": "`solve`",
                    "inv": "`inv`", "pinv": "`pinv`", "qr": "`qr`", "cholesky": "`cholesky`", "svdvals": "`svdvals`",
                    "trace": "`trace`", "diagonal": "`diagonal`", "outer": "`outer`", "eigvalsh": "`eigvalsh`", "slogdet": "`slogdet`"}
  var inside, outside: seq[string]
  var insideCalls, outsideCalls = 0
  for name, n in total:
    if name in ["fft", "ifft"]: continue
    var known = false
    for (theirs, ours) in standard:
      if theirs == name:
        inside.add &"`{name}` {n}"
        insideCalls += n
        known = true
    if not known:
      outside.add &"`{name}` {n}"
      outsideCalls += n
  nbText: &"""
To see what a decomposition is wanted for, we counted the calls in scikit-learn's own Python, tests left out.
{calls["files_that_call"].getInt} of its {calls["files"].getInt} files call something from linear algebra or a Fourier transform, in NumPy or in SciPy.

| | Calls | Which, and how often |
| --- | --- | --- |
| In the standard's `linalg` | {insideCalls} | {inside.join(", ")} |
| Not in the standard | {outsideCalls} | {outside.join(", ")} |
| In the standard's `fft` | 2 | `fft` 1, `ifft` 1 |

Three things follow:

- **Nine names of the standard get nearly all of its calls**, the first nine of the list. `cross`, `eig`, `matrixPower` or
  twelve of the fourteen Fourier functions are never called.
- **Ten names it calls are not in the standard**: a triangular system, a system from a Cholesky factor, a few
  eigenvectors of a large matrix. Phase 3 as it is written would not build them.
- **After the norm, the SVD and the eigenvectors of a symmetric matrix are called most**, and they are the hardest to write
  well. Solving a system, where one would start, is called less.

So the order of phase 3 should change, whichever way we go. Using the library first would tell us more of this kind.

## Can it be used today?

"""

block:
  proc ms(who, what: string): string = &"{regression[who][what].getFloat:.2f}"
  var table = "| Milliseconds | nimarray | NumPy |\n| --- | --- | --- |\n"
  for (id, title) in {"z = X ∙ w": "`X ∙ w`", "exp(z)": "`exp` of a column", "loss and gradient": "**The loss and its gradient**", "X.T ∙ X": "`X.T ∙ X`"}:
    table.add &"| {title} | {ms(\"nimarray\", id)} | {ms(\"numpy\", id)} |\n"
  let ratio = regression["nimarray"]["loss and gradient"].getFloat / regression["numpy"]["loss and gradient"].getFloat
  nbText: &"""
Yes. The [collection of formulas](../how-array-formulas-are-written/) has 57 real ones, and 55 of them run with NumPy's values. Of the two left,
one needs `solve` and the other a median.

Speed is good enough to start. This is one step of a logistic regression on 20,000 rows of 50 numbers, on one thread:

{table}
A step takes {ratio:.1f} times as long as NumPy's. That is slow enough to see and fast enough to work with.

One fact goes against our proposal. scikit-learn's logistic regression calls SciPy's optimiser L-BFGS-B, and SciPy's
version of it, in C, solves small systems with a **Cholesky decomposition** and triangular solves. They are of the size
of its memory, ten or twenty rows. We would either write a small Cholesky beside the example, or write the textbook form of
the algorithm without bounds, which needs only products of vectors. Either way the answer to compare is the same: the coefficients of
the fit.

## What to borrow

The last step of phase 2 said what is still far from NumPy, and that these are better borrowed than polished. How many times as long
nimarray takes, compiled to C:
"""

block:
  proc ratio(size, what: string): string =
    let x = speed["c_after"][size][what].getFloat / speed["numpy"][size][what].getFloat
    if x < 10: &"{x:.1f}" else: $int(x + 0.5)
  nbText: &"""
| What | Times NumPy's | Who meets it first |
| --- | --- | --- |
| Product of two 400 by 400 matrices | {ratio("400", "matmul")} | Both ways: covariance, kernels, `X.T ∙ X` |
| `uniqueValues` | {ratio("1000000", "uniqueValues")} | Use it: the classes of a classifier, once a fit |
| `nonzero` | {ratio("1000000", "nonzero")} | Use it, rarely |
| Size of a complex number | {ratio("1000000", "complex abs")} | Fourier transforms |
| `exp` | {ratio("1000000", "exp")} | Use it: at every step of a fit |

`uniqueValues` and `nonzero` need no library, only a better way: a hash table for the first, as NumPy has, and for the second
a loop that does not guess. `exp` and the matrix product are the real candidates, and they come from different places: one from a library
of vector functions, the other from a BLAS. The complex modulus needs a slower path only where the numbers are
extreme.

The choice of a BLAS is the hard one, since it is the first package the library would depend on. In way 1 it is made now, on
these numbers. In way 2 it is made with the profile of a real fit beside them. In both it is made with Pietro, as a
[decision quiz](../../decisions/).

## If we use it first

| Step | Kind | What it leaves |
| --- | --- | --- |
| The plan, and which piece of SciPy | plan | An article with two or three candidates, and what each would test |
| Fits to compare with | tooling | scikit-learn's and SciPy's answers in files, as NumPy's are now |
| How optimisers stop | research | What L-BFGS does, and why two correct ones end at different digits |
| An optimiser | build | L-BFGS on arrays, compared on a few functions with known lowest points |
| A logistic regression | build | A fit with scikit-learn's coefficients, on Nim, Nimony and in a browser |
| A piece of SciPy | build | One function with SciPy's values |
| What was missing | plan | The milestone post: the list of gaps, each a step of a later phase |

The side quests that fit beside them: *Proofs that run*, and a new one, *Watch a regression learn*, in the reader's browser. The code stays beside the library, not in it.

## If linear algebra comes first

The steps are on the roadmap. Two things would change after the count above:

- `svd` and `eigh` move before `solve` and `inv`, which are called less.
- A triangular solve and a least squares join the list, outside the standard, because more
  is built on them than on `cross` or `eig`.
"""

nbNote("""
1. **Use it first.** We recommend this. The library meets the code it is for while everything in it is still
   easy to change, the choices of the last night included, and linear algebra is then built for what was called.
2. **Linear algebra first**, as the roadmap says. The right one if the extensions of the standard should be complete before anyone uses them, or if
   PCA and least squares are what we want to show first.

Whatever the answer, it moves two phases and drops nothing. When it comes, the chosen phase opens with its first step, and this note
records what was chosen.
""", nkQuestion, "For Pietro: which way?")

nbText: """
## What this changes for nimarray

- Nothing in the order yet. The [roadmap](../../roadmap/) names the question where the two phases are.
- The steps of phase 3 have a new fact to start from: which decompositions scikit-learn calls, and how often.

## Sources

- [scikit-learn](https://github.com/scikit-learn/scikit-learn/tree/d7914e80432c3d0ae44911ab67b4aeb0e3c2d391) at the commit
  the formulas were read from, counted by `calls.py`. A call through one of its own helpers counts once, where the helper is. Its
  Cython files were not counted, so these are the least there are.
- [SciPy's L-BFGS-B](https://github.com/scipy/scipy/blob/4164158619ac4514cef8d6a63367625d870ba4bd/scipy/optimize/src/lbfgsb.c), for the
  Cholesky decomposition it calls.
- The times of a step are from `regression.nim` and `regression.py`; the ones to borrow from
  [Every loop over plain rows](../every-loop-over-plain-rows/). Both ran on a shared machine: read the ratios.
- That L-BFGS without bounds needs only products of vectors, and what a BLAS is good for, is general knowledge, not checked
  here.
"""

nbSave
