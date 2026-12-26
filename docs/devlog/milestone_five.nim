## devlog: 26 Dec 2026 10:20 plan.7 | Milestone M5, and a look back at linear algebra | Thirty-nine names of the standard in plain Nim, and two models of scikit-learn that stand on them. What went well, a wrong answer that our own judge let through, and what waits before 0.2.
## kind: plan
import std/[json, os, sequtils, strformat, strutils]
import nimib
import ../blocks
import ../site
import narry
import ../../tools/referee
import ../../tests/answers
import ../../examples/scikit_learn/linear_regression
import ../../examples/scikit_learn/pca
import ../../reference/scikit_learn/linear_regression as theirLines
import ../../reference/scikit_learn/pca as theirDirections
from ../../tools/humandecisions import readDecisions, count, dwHanded, dwOwn, dwChose, dwOk

nbInit
nb.usePost()
nb.builtWith("examples/scikit_learn/linear_regression.nim", "The line.")
nb.builtWith("examples/scikit_learn/pca.nim", "The PCA.")
nb.builtWith("tests/test_linear_models.nim", "The test that compares both with scikit-learn, number by number.")
nb.builtWith(".github/workflows/ci.yml", "The checks that run on every push, with the change of this post.")

let here = docsDir / "devlog" / "data" / "milestone_five"
let phase = parseFile(here / "phase.json")
let history = parseFile(here / "history.json")
let ci = parseFile(here / "ci.json")
let times = parseFile(here / "times.json")
let merges = history["merges"].getElems
let claims = merges.countIt(it["claim"].getBool)
let decisions = readDecisions()
let (own, ok) = (decisions.count(phase = 4, weight = dwOwn) + decisions.count(phase = 4, weight = dwChose), decisions.count(phase = 4, weight = dwOk))
doAssert decisions.count(phase = 4, weight = dwHanded) == 0
doAssert phase["linalg_done"].getBool and phase["fft_done"].getBool
proc names(which: string): string = phase[which].getElems.mapIt("`" & it.getStr & "`").join(", ")
proc beside(f: string): string = formatFloat(times["nim"][f].getFloat / times["numpy"][f].getFloat, ffDecimal, 1)
proc browser(f: string): string = formatFloat(times["js"][f].getFloat / times["numpy"][f].getFloat, ffDecimal, 0).strip(leading = false, chars = {'.'})

nbNote(&"""
- **The milestone is reached.** All {phase["linalg"].len} names of the standard's linear algebra and all {phase["fft"].len} of its Fourier transforms are here, in plain Nim, on every backend and in a browser. A PCA and a linear regression written with them give scikit-learn's answers: [the proof](#the-proof-run-on-this-page) runs below.
- **{phase["done"].getInt} of the {phase["names"].getInt} names of the standard are done.** Three wait for a way to hand memory to another library, and one has no meaning in Nim.
- **Nothing was borrowed.** We expected to need somebody else's fast code, and asked first what it would give. The answer was: less than it costs.
- **The worst moment was a wrong answer.** `eig` lost eigenvalues without an error, and the judge we had built to catch that let it through. A side quest found it.
- **For Pietro:** two proposed decisions, and the tag of version 0.2.0. They are [near the end](#what-waits-for-pietro).
""", nkDone, "In short")

nbText: """
## The milestone

**M5 · The extensions.** The standard for arrays has a core, which phase 2 finished, and two extensions that a library may leave out. One is *linear algebra*: what can be done with a table of numbers when it stands for a set of equations, or for something that turns and stretches
space. The other is the *Fourier transform*, which writes a signal as a sum of waves.

Linear algebra is where a table is taken apart into simpler ones, a *decomposition*, and models are built on the parts. This is what stands on what:
"""

nbMermaid("""
flowchart TD
  P[a product of two tables] --> D[qr, eigh, svd: a table taken apart]
  P --> S[solve, inv, det, cholesky: equations]
  D --> V[pinv, matrixRank, least squares]
  D --> C[PCA]
  V --> L[linear regression]
  S --> T[solving with a triangle]
""", "An arrow goes from what is built first to what uses it.")

nbText: """
## The proof, run on this page

scikit-learn's answers are kept in files, with the exact answer beside them, computed with many more digits. First the **line**: for each case, how far our coefficients are from the exact ones, beside how far they may be. A float has about 16
digits, and some tables lose more of them than others whoever does the sums; so the distance is counted in *roundings*, times how much that table multiplies one.
"""

nbCode:
  proc farthest(a, b: Array): float = toFloat(max(abs(a - b)))

  proc everyLine(backend: Backend) =
    var (cases, worst, rows) = (0, 0.0, 0.0)
    for c in parseReference(linearRegressionCases).cases:
      if c.label == "a-loose-tolerance": continue          # it asks for another answer on purpose: only in the test
      let model = linearRegression(fitIntercept = arg(c, "fitIntercept").boolValue)
      let fitted = model.fit(given(c, "X", backend), given(c, "y", backend))
      let rounding = 2.220446049250313e-16 * answer(c, "reach").f[0]
      inc cases
      worst = max(worst, farthest(fitted.coef, wanted(c, "exactCoef", backend)) / rounding)
      rows = max(rows, abs(fitted.score(given(c, "X", backend), given(c, "y", backend)) - answer(c, "score").f[0]))
    echo backend, ": ", cases, " lines"
    echo "  the farthest coefficient is within ", int(worst) + 1, " roundings"
    echo "  the same score as scikit-learn to 1e-12: ", rows < 1e-12
    doAssert cases == 10 and worst < 8 and rows < 1e-12

  for backend in Backend: everyLine(backend)

nbText: """
Then the **PCA**, which finds the directions in which a cloud of points is widest. Every case that asks for a number of directions; ours beside the exact ones:
"""

nbCode:
  proc everyDirection(backend: Backend) =
    var (cases, worst) = (0, 0.0)
    for c in parseReference(pcaCases).cases:
      if not hasArg(c, "nComponents") or arg(c, "nComponents").kind == "float": continue
      let solver = if hasArg(c, "svdSolver") and arg(c, "svdSolver").str == "covariance_eigh": covarianceEigh else: autoSolver
      let whiten = hasArg(c, "whiten") and arg(c, "whiten").boolValue
      let fitted = pca(nComponents = arg(c, "nComponents").intValue, whiten = whiten, svdSolver = solver).fit(given(c, "X", backend))
      let reach = expandDims(wanted(c, "reach", backend), axis = 1) * 2.220446049250313e-16
      inc cases
      worst = max(worst, toFloat(max(abs(fitted.components - wanted(c, "exactComponents", backend)) / reach)))
    echo backend, ": ", cases, " clouds, the farthest direction within ", int(worst) + 1, " roundings"
    doAssert cases > 0 and worst < 8

  for backend in Backend: everyDirection(backend)

nbNote(&"""
This page is compiled to C. On every push the tests compare more, on Nim, on **Nimony** and in JavaScript: the predictions, the shares, the way back, and every name of the two extensions. Where an answer is one (a determinant, a transform) it is held to NumPy's or to the exact one. Where many are right (a decomposition), it is
put back together and must give the table it came from. And [scikit-learn's own tests](../a-pca-and-a-line/) ran on our arrays: all 770 that use the array standard pass.
""", nkDone, "What was checked, and where")

nbText: &"""
And how fast? Beside NumPy, on one thread, on tables of 200 rows and 200 columns (400 for the product), from today's run of the [benchmark](../../benchmark/):

| Function | Nim 2, times NumPy's | In a browser, times NumPy's |
| --- | ---: | ---: |
| `qr` | {beside("qr(s)")} | {browser("qr(s)")} |
| `eigh` | {beside("eigh(h)")} | {browser("eigh(h)")} |
| `svd` | {beside("svd(s)")} | {browser("svd(s)")} |
| `solve` | {beside("solve(p, x)")} | {browser("solve(p, x)")} |
| `cholesky` | {beside("cholesky(p)")} | {browser("cholesky(p)")} |
| `matmul` | {beside("matmul")} | {browser("matmul")} |

On ten rows ours is the faster one in nearly every line of it.

The names, for the record. Linear algebra: {names("linalg")}. Fourier transforms: {names("fft")}.

## What the phase built

It was planned with {history["at_the_start"].len} steps and closed with {phase["steps"].len + 1}. Some grew out of others, and some were done early because Pietro asked: a benchmark, a backend, research on small devices, a new name.

"""

block:
  let lines = {
    "plan-4": "The order: what a right answer is comes first.",
    "first-lines": "Plain brackets for every list, `like = x` for an array made like another.",
    "benchmark": "Every function beside NumPy, on a page.",
    "benchmark-two-machines": "Some of our slowness belonged to the machine.",
    "slow-loops": "Rounding 20 times faster, a sum of `float32` 7.",
    "c-abi": "The CPU backend as a library for C. A first build went from 41 seconds to 16.",
    "wide-product": "The product of two tables in a third of the time.",
    "table-by-vector": "The product a fit asks for most, level with NumPy.",
    "numbers-welcome": "`remainder(x, 360)` compiles.",
    "short-rows": "The largest of ten numbers, without guessing.",
    "borrowing": "What a borrowed library would give, measured. We borrowed nothing.",
    "same-decomposition": "What makes a decomposition right, and the tables that break a solver.",
    "linalg-products": "Norms, traces, and a diagonal that can be written.",
    "linalg-solve": "Systems of equations, by cutting tables in halves.",
    "linalg-factor": "`qr`, `eigh`, `svd` and what stands on them.",
    "linalg-beyond": "Least squares and triangles, written as a user would.",
    "decomposition-models": "The two models of the proof.",
    "triangles": "`solveTriangular` and `choSolve` join the library.",
    "fft": "Fourteen transforms, for any length.",
    "linalg-eig": "Eigenvalues of any table, in complex numbers.",
    "eig-balance": "The eigenvalues that were lost, found again.",
    "uses-research": "Who used all this, and for what: 27 ideas for side quests.",
    "fast-linalg": "What our own code still wasted: something in a browser, little on C.",
    "fresh-pin": "A newer Nimony, and fifty questions to ask both compilers.",
    "arraymancer-bridge": "The first backend that is not ours.",
    "backends-impact": "Who switched arrays in SciPy and scikit-learn, and what it gave them.",
    "small-devices-research": "What a library gives up to fit a small device.",
    "how-small": "narry without an operating system: it runs, and is larger than it has to be.",
    "javascript-arrays": "The array libraries of JavaScript, and three ways they work.",
    "rename": "nimarray became narry."}
  var t = "| Step | Kind | What came of it |\n| --- | --- | --- |\n"
  for s in phase["steps"]:
    let said = lines.filterIt(it[0] == s["id"].getStr)
    doAssert said.len == 1, "no line for " & s["id"].getStr
    t.add &"| [{s[\"title\"].getStr}](../{s[\"post\"].getStr}/) | {s[\"kind\"].getStr} | {said[0][1]} |\n"
  nbText: t & &"""

In git it is {merges.len} merges in a day, {claims} of them claims and {merges.countIt(it["library"].getBool)} with a change to the library. What changes for a user is in the
[changelog](https://github.com/pietroppeter/narry/blob/main/CHANGELOG.md).

## The side quests

| Side quest | What it found |
| --- | --- |
| [A matrix product that fits the cache](../a-product-that-fits-the-cache/) | How Arraymancer's product works, one idea at a time. Some of its ideas came back later in our own. |
| [A snowflake with a crank](../a-snowflake-with-a-crank/) | narry runs on a small game console, and the crystal is the same to the last bit. |
| [How snow crystals grow](../how-snow-crystals-grow/) | Four models of four hundred years of questions. A change to a loop had made `a + b` six times slower in a browser, and this is where it showed. |
| [A backend in WebAssembly](../a-backend-in-webassembly/) | A JavaScript library passes our tests as a backend, with products nine times faster in a browser. Phase 5 starts from it. |
| [A picture in few numbers](../a-picture-in-few-numbers/) | What `svd` is, with a slider. |
| [A planet lost, and found](../a-planet-lost-and-found/) | What least squares are for: Ceres, in 1801. |
| [Two drums that sound the same](../two-drums-that-sound-the-same/) | What eigenvalues are, for the ear. |
| [Roots that fly](../roots-that-fly/) | **The bug of the phase**: `eig` answered 105 twice and eighteen zeros, where the answers were 1 to 20. |
| [Name that tune](../name-that-tune/) | What a Fourier transform is for, on an old song in noise. |

Before this phase side quests were a rest between steps. Here two of the nine found something wrong in the library that no test had, because they used it for something nobody had planned.

### The clean-up

A phase now ends by going through the list of side quests. {phase["quests_before"].getInt} were waiting, and {phase["quests_after"].getInt} still are. {phase["merged"].len} became part of another:

"""

block:
  var t = ""
  for m in phase["merged"]: t.add &"- *{m[0].getStr}* is now in *{m[1].getStr}*\n"
  t.add &"\nAnd {phase[\"dropped\"].len} were dropped:\n\n"
  for m in phase["dropped"]: t.add &"- *{m[0].getStr}*: {m[1].getStr}\n"
  nbText: t & """

The rule also says that a quest passed over at two clean-ups leaves. The first clean-up was only this morning, so nobody left for that reason: we now count clean-ups of different phases. *The first chain* and *Snow in three dimensions* stay, as Pietro asked. The next ones, in order, are on the
[side quests](../../side-quests/) page: they start with three arrays from first principles, then the shaders, which belong to the phase that comes.

## Looking back

### What went well

- **We said what a right answer is before building anything.** Two correct decompositions can differ in every sign. Knowing how to compare them, and having the tables that break a solver, made the first three builds quick: `qr`, `eigh` and `svd` took an hour.
- **We measured before borrowing.** The plan had a step for fast code from others, and a quiz for Pietro about it. The measurements said that it would help large tables only, and that most programs have small ones. So the library still needs nothing but Nim.
- **The posts taught what the words mean.** A planet, two drums, a song: each word of the subject got a story of its own, and the library was used by nine programs that were not tests.
- **Other people's tests.** The 770 of scikit-learn are the best evidence we have, because we did not write them.

### What went badly

- **The judge had a hole.** It put a decomposition back together and compared tables, and a wrong small eigenvalue disappears beside a large number. We had tested the judge, with the wrong answers we could think of. The new one holds the exact eigenvalues and counts a rounding beside the part it belongs to.
- **We made loops slower, twice, and saw it late.** One change to a loop that others share made `a + b` six times slower in a browser. Another, today, made `-a` three times slower on C, after its post was written. The tests cannot see it, because the answers are the same. The benchmark can.
- **A plan stayed on the roadmap after its reason was gone.** Pietro decided to borrow nothing on the first evening. The step that was to borrow kept its old text until this morning, and we would have started from it.
- **Old posts broke new pull requests.** Some posts read the code of the library, or its counts, each time the site is built. When the library moved, a post about yesterday stopped building, or worse, said something no longer true.
- **We wrote for people who know the subject.** Pietro read *Eigenvalues that were lost* and could not see what was wrong in it. Neither could most readers.
- **Ideas grew faster than work.** The planned side quests went from 28 to 81 in two days, because each finished one proposed three.

### The human decisions

"""

nbText: &"""
The record of the phase has {own + ok} entries. Pietro decided {own} alone or against what we advised, and accepted what was recommended in {ok}. Together they say:

- **Small, and in plain Nim.** Three to five times slower than NumPy on a large table is fine, and a stronger backend is there for who wants more. Pietro gave another reason too: steering an AI on performance takes an expertise that is easy to lack, and benchmarks lie easily. One exception was allowed, for the
  product of two tables.
- **The next phases are other ones.** Phase 5 is about GPUs and phase 6 is the complete library, for Nim and for Python. The first came from the question of a post, the second from a reading of the roadmap.
- **The posts are read by a reader.** Most of the corrections are about them: numbers for sections and figures, no assumed knowledge, no point after a whole number, codes that name a post.
- **More, and then less.** First twice or three times the side quests; then, when the list had grown, the clean-up.
- **The library has a name**, and the old one is not kept alive anywhere.

The whole list:
"""

nbHumanDecisions 4

proc failedAt(step: string): int =
  for f in ci["failed"]:
    if f["steps"].getElems.anyIt(it.getStr == step): inc result
proc median(when0, job: string): string = $int(ci[when0][job]["median"].getFloat)

nbText: &"""
## The checks

CI ran {ci["runs"].getInt} times in the phase. {ci["cancelled"].getInt} runs were cancelled by a newer push, and {ci["failed"].len} failed, all on pull requests: {failedAt("Build the pages")} because a page did not build, {failedAt("Run jiro4989/setup-nim-action@v2")} because the site that serves
Nim was down (we no longer need it), and one in a test on Nimony. `main` never failed.

It became slow again. The middle time of twenty runs, in seconds:

| Job | At the start | At the end |
| --- | ---: | ---: |
| Tests on Nim and JavaScript | {median("first_twenty", "nim (library)")} | {median("last_twenty", "nim (library)")} |
| The same tests with what a program can add | {median("first_twenty", "nim (variants)")} | {median("last_twenty", "nim (variants)")} |
| Tests on Nimony | {median("first_twenty", "nimony (library)")} | {median("last_twenty", "nimony (library)")} |
| The same, with what a program can add | {median("first_twenty", "nimony (variants)")} | {median("last_twenty", "nimony (variants)")} |
| Building the pages | {median("first_twenty", "pages")} | {median("last_twenty", "pages")} |

The second job now runs the whole suite four times: with a backend from outside on two targets, on Arraymancer, and on the library. So it is cut in two, *variants* and *backends*, on a machine each. It costs one more machine on every push, with about 40 seconds to set it up, and the wait goes down by about a minute and a half. Every check is still there.

## What changes in the rules

| What went badly | The rule |
| --- | --- |
| Loops made slower | A change to a loop that others share runs the whole benchmark, on C and in JavaScript, before its post is written. |
| A plan without its reason | A decision that changes what a planned step will do rewrites that step in the same pull request. |
| Old posts that break | A dated post reads its numbers and quotes its code from its own data folder. Only what must stay true, such as a proof, runs on the library of today. |
| Two clean-ups in a day | A quest leaves when the clean-ups of two different phases have passed it over. |

The other three have their rules already: a mistake that the judge missed becomes a test of the judge, a post explains the words of its subject, and a finished quest proposes one new quest at most.

## The split into phases

| Phase | Still right? |
| --- | --- |
| **5.** Arrays on a GPU | Yes, and more useful than before. Our solvers and transforms are plain Nim that takes the numbers out of a backend, so on a GPU they would come back to the processor each time. How much that matters is a question for its plan. |
| **6.** The complete library, for Nim and for Python | Yes. It receives three steps from this phase: a function of one number for a whole array, and two about speed on a Mac and on Nimony. None is needed for the milestone, and two of them want a Mac. |

The next phase opens with its plan, a step that is on the [roadmap](../../roadmap/) now. The research that Pietro asked for is done, and the way in is chosen: WebGPU. What the plan has to answer first is how a program says *compute this now*: a GPU is fast when many operations are handed over together, and nothing in narry says when to
stop collecting them.

## Before version 0.2

The last look back made a rule: before a release, read what users of the library found awkward, and decide each line. A spelling is hard to change afterwards. These are the lines of this phase:

| What a user meets | What we do |
| --- | --- |
| `remainder(x, 360)` did not compile, `x % 360` did | Changed: every function takes a number where the standard does |
| A list needed `@[...]`, a new array had to be told its backend | Changed: plain brackets, and `like = x` |
| `svd(x).U` has a capital, and nothing else in narry does | Stays: Pietro chose the standard's names ([0097](../../decisions/#0097-the-decompositions-keep-the-standard-s-names-and-are-plain-nim-on-every-backend)) |
| `eig` of a real table answers in complex numbers, also when all of them are real | Stays, proposed (0100, below): the dtype of an answer does not depend on its numbers |
| An eigenvector may point either way, and another version may turn it | Stays: it is so in NumPy. The guide says it |
| A table that has no inverse may give nonsense and no error, when a rounding hides it | Stays: it is so in NumPy, on some machines. The guide warns |
| *No inverse* has no error of its own | Waits for the Python package, the first who needs to tell it apart |
| `fftn(x, axes, s)`: the axes first, where NumPy has the lengths first | Stays: the other order stops Nimony. It is on the page [Nim 2 and Nimony](../../two-compilers/) |
| The switches have the new name, and an old one is ignored without a word | Stays: the changelog says it first |

## What waits for Pietro
"""

nbNote("""
**[0100](../../decisions/#0100-eig-is-computed-in-complex-numbers-and-sweeps-the-dust-of-a-real-table): `eig` computes in complex numbers, and sweeps the dust.** A real table can have eigenvalues that are exactly real. Computed with complex numbers, they come out with a tiny imaginary part, such as 0.0000000000000001. narry
sets it to zero when it is within a few roundings of zero.

- *As it is*: one solver for real and complex tables, so half the code.
- *The other way*: a second solver for real tables, as LAPACK has, which never makes the dust and takes less time on large tables.

We would keep it. It can change later without a user's program changing.
""", nkQuestion, "A proposed decision: eig")

nbNote("""
**[0077](../../decisions/#0077-versions-and-releases): how the version moves.** While it is 0.something, a change to what a user types moves the middle number, and nothing else is promised. That is why the next one is 0.2.0. The other way is to promise that a program of 0.1 keeps compiling for a while.

We would keep it: nobody depends on narry yet, and a promise is easier to add than to take back.
""", nkQuestion, "A proposed decision: versions")

nbText: """
And **the tag of version 0.2.0**, which is Pietro's to make.

## What this changes for narry

- The [roadmap](../../roadmap/): phase 4 is closed, phase 5 has its plan as its first step, and three steps moved to phase 6.
- The [side quests](../../side-quests/): eleven fewer, and a new order for the next ones.
- Four rules in the page [for agents](../../agents/).
- CI runs the tests of the backends on a machine of their own.
- Nothing in `src/`.

## Sources

- The merges and the steps are read from git by `history.py`, the runs of CI by `ci.py`, and the roadmap of the day is in `phase.json` (all in the fold below).
- The times are from the benchmark's run of 26 December on the cloud machine, kept in `times.json`.
- What went badly is from the posts linked above: [Eigenvalues that were lost](../eigenvalues-that-were-lost/), [How snow crystals grow](../how-snow-crystals-grow/), [Short rows](../short-rows/).
"""

nbSave
