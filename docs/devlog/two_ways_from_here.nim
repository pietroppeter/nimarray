## devlog: 25 Dec 2026 R plan.4 | Two ways from here | Linear algebra next, or first use the library on scikit-learn and SciPy? Both orders, Pietro's choice to use it first, and the plan that follows.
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

**We use it first.** We proposed it here with both orders side by side, and Pietro chose it on 25 December
([decision 0066](../../decisions/)). What the choice stood on comes first below, then [the plan](#the-plan).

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
  eigenvectors of a large matrix. The steps on the roadmap would not build them.
- **After the norm, the SVD and the eigenvectors of a symmetric matrix are called most**, and they are the hardest to write
  well. Solving a system, where one would start, is called less.

So the order of the steps of linear algebra should change, whichever way we go. Using the library first would tell us more of this kind.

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

The choice of a BLAS is the hard one, since it is the first package the library would depend on. In way 1 it would be made now, on
these numbers. In way 2 it is made later, with the profile of a real fit beside them. It is made with Pietro, as a
[decision quiz](../../decisions/).

## The plan
"""

# the steps and their order as they were when the phase opened, so that the post does not move with the roadmap
let plan = parseFile(here / "plan.json")
var titles: Table[string, string]
var kinds: Table[string, string]
for s in plan["steps"]:
  titles[s["id"].getStr] = s["title"].getStr
  kinds[s["id"].getStr] = s["kind"].getStr

nbText: """
Four stretches. The steps of a stretch run at the same time, and the side quests run beside them.
"""

block:
  var table = "| Stretch | Steps | Beside them |\n| --- | --- | --- |\n"
  for i, stretch in plan["order"].getElems:
    var steps, quests: seq[string]
    for id in stretch["steps"]: steps.add titles[id.getStr] & " (" & kinds[id.getStr] & ")"
    for id in stretch["side"]: quests.add titles[id.getStr]
    table.add "| **" & $(i + 1) & ". " & stretch["title"].getStr & "** | " & steps.join("; ") & " | " &
      quests.join("; ") & " |\n"
  nbText: table

nbText: """
### Stretch 1: Know what to compare with

- **How an optimiser walks, and when it stops.** Two correct optimisers end at different digits, because each stops when it
  is near enough. Before we write one we need to know how near scikit-learn asks for, how much SciPy's own answer moves, and
  which form of L-BFGS to write: SciPy's, with its small Cholesky, or the textbook's.
- **Which piece of SciPy.** Two or three candidates, each tried as a formula first: a distribution with the gamma function under it, an
  integration, and one the research finds. `scipy.signal` was a candidate, and needs `fft`, so it waits.
- **Answers to compare with.** What NumPy's files do for one function, for a whole fit: scikit-learn and SciPy run once, their answers
  are kept in files, and a test reads them on every compiler. This step also decides where the examples live. They
  are not part of the library.

None of the three waits for another. Neither do the two side quests: *Proofs that run*, and *Watch a regression learn*, where the
reader puts points on the page and sees the line move. That one needs only what is there today.

### Stretch 2: Build the two pieces

The optimiser and the piece of SciPy share nothing but the way to compare, so they are built side by side. The optimiser is tried first
on functions whose lowest point is known.

### Stretch 3: A fit, and what it costs

The **logistic regression**, with scikit-learn's coefficients on Nim, on Nimony and in JavaScript. Then a **profile**: the same fit beside
scikit-learn's, from a hundred rows to a hundred thousand, and where the time goes. It says which of the slow things above a real program feels.

### Stretch 4: Close the phase

Every step ends its post with what the library lacked or made awkward. The milestone post gathers those lists, and each item gets a step on the
roadmap or a reason to leave it. That list is what the phase is for.

### What can go wrong

- **The fit agrees only roughly, and we call it done.** So the research measures how close is close before anything is built.
- **We mend the library while we use it.** A bug is fixed at once. Something missing is written down, and mended at once only if the step cannot go on.
- **The piece of SciPy is too easy.** One that only adds and multiplies would teach nothing the formulas have not.

## Linear algebra, when it comes

Its steps stay on the roadmap, and are planned again when this phase ends. The count above already asks for two changes:

- `svd` and `eigh` before `solve` and `inv`, which are called less.
- A triangular solve and a least squares, outside the standard, because more
  is built on them than on `cross` or `eig`.

The numbers follow the order: this phase is phase 3 and ends with milestone M4, and linear algebra is phase 4 and ends with M5.
"""

nbNote("""
1. **Use it first.** What we recommended: the library meets the code it is for while everything in it is still
   easy to change, and linear algebra is then built for what was called.
2. **Linear algebra first**, as the roadmap said: right if the extensions of the standard should be complete before anyone uses them.

**Pietro's answer**, 25 December 2026: "using". It is [decision 0066](../../decisions/), and the
[roadmap](../../roadmap/) has the new order.
""", nkQuestion, "For Pietro: which way?")

nbNote("""
- **Which piece of SciPy** he would like to see first. The research will try two or three and recommend one.
- **What to borrow** for speed, when the profile is there.
""", nkQuestion, "Still for Pietro, later")

nbText: """
## What this changes for nimarray

- The usage phase comes next and has its steps, their order and its side quests on the [roadmap](../../roadmap/).
- What to borrow waits for the profile of a real fit.
- The steps of linear algebra have a new fact to start from: which decompositions scikit-learn calls, and how often.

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
