## devlog: 25 Dec 2026 AG plan.5 | Milestone M4, and a look back at using the library | A piece of scikit-learn and a piece of SciPy run on nimarray, with the originals' answers. What was missing, what was only awkward, and what to decide before linear algebra.
## kind: plan
import std/[strutils, strformat, json, os, sequtils]
import nimib
import ../blocks
import ../site
import nimarray
import ../../tools/referee
import ../../tests/answers
import ../../examples/scikit_learn/logistic_regression
import ../../examples/scipy/elementwise
import ../../reference/scikit_learn/logistic_regression as fromScikitLearn
import ../../reference/scipy/elementwise as fromScipy
from ../../tools/humandecisions import readDecisions, count, dwHanded, dwOwn, dwChose, dwOk

include nimarray/compat/canfail

nbInit
nb.usePost()
nb.builtWith("examples/scikit_learn/logistic_regression.nim", "The piece of scikit-learn.")
nb.builtWith("examples/scipy/elementwise.nim", "The piece of SciPy.")
nb.builtWith(".github/workflows/ci.yml", "The checks that run on every push, with the change of this post.")

let here = docsDir / "devlog" / "data" / "milestone_four"
let history = parseFile(here / "history.json")
let ci = parseFile(here / "ci.json")
let fits = parseFile(docsDir / "devlog" / "data" / "where_a_fit_spends_its_time" / "measured.json")["fits"]
let phases = loadRoadmap()
let milestones = loadMilestones()

proc phase(id: string): Phase =
  for p in phases:
    if p.id == id: return p

proc milestone(id: string): Milestone =
  for m in milestones:
    if m.id == id: return m

proc stepLink(id: string): string =
  ## A step by its title, with a link to its phase; it has to be on the roadmap.
  for p in phases:
    for s in p.steps:
      if s.id == id: return &"[{s.title}](../../roadmap/#{slugify(\"Phase \" & p.id & \": \" & p.title)})"
  doAssert false, "no step " & id & " on the roadmap"

let usage = phase("3")
let merges = history["merges"].getElems
let claims = merges.countIt(it["claim"].getBool)
let decisions = readDecisions()
let (own, ok, handed) = (decisions.count(phase = 3, weight = dwOwn) + decisions.count(phase = 3, weight = dwChose),
                         decisions.count(phase = 3, weight = dwOk), decisions.count(phase = 3, weight = dwHanded))
proc ms(program: string): string = $int(fits[program]["10 64 1797"][0].getFloat * 1000.0 + 0.5)

nbText: &"""
## The milestone

**M4 · {milestone("M4").title}.** {milestone("M4").proof}

- **Reached.** The regression takes scikit-learn's steps and ends at its coefficients. The root finder and its three siblings give SciPy's answers. The
  proof runs below.
- **No function was missing, and no number was wrong.** We expected this phase to find holes and bugs in the array. The two pieces, {history["examples"].getInt} lines, needed no change in `src/`.
- **What it found is how the library feels to use**: six awkward lines, all in the first minutes of a program. They have a step on the roadmap now.
- **It is fast enough to be useful.** Learning to read 1,797 handwritten digits takes {ms("c_after")} ms, and scikit-learn {ms("sklearn")}, on one thread.
- **Two questions are open for Pietro** before the next phase starts. They are [near the end](#what-waits-for-pietro).

## The proof, run on this page

The answers of the originals are kept in files, as NumPy's are. First the regression: nine fits, on the backend that computes and on the one that
records. For each, whether it took scikit-learn's steps, and whether it ended at its coefficients.
"""

nbCode:
  proc farthest(a, b: Array): float {.canFail.} = toFloat(max(abs(a - b)))

  proc everyFit(backend: Backend) {.canFail.} =
    var (fits, sameSteps, far) = (0, 0, 0.0)
    for c in parseReference(logisticRegressionCases).cases:
      let model = logisticRegression(alpha = arg(c, "alpha").floatValue, fitIntercept = arg(c, "intercept").boolValue,
                                     tol = arg(c, "tol").floatValue, maxIter = arg(c, "maxSteps").intValue)
      let fitted = model.fit(given(c, "X", backend), given(c, "y", backend))
      inc fits
      if fitted.nIter == int(answer(c, "steps").i[0]): inc sameSteps
      far = max(far, max(farthest(fitted.coef, wanted(c, "coef", backend)),
                         farthest(fitted.intercept, wanted(c, "intercept", backend))))
    echo backend, ": ", fits, " fits"
    echo "  the same steps:   ", sameSteps
    echo "  all within 1e-12: ", far < 1e-12
    doAssert fits == 9 and sameSteps == fits and far < 1e-12

  for backend in Backend: everyFit(backend)

nbText: """
Then SciPy's `find_root`. Every case of ours, and all ten answers of each: the root, the last places around it, how often the function was asked, why the search
ended.
"""

nbCode:
  proc f(name: string): Elementwise =
    result = proc (x: Array; args: seq[Array]): Array {.closure, canFail.} =
      case name
      of "cubic": x * x * x - 2 * x - args[0]
      of "line": x - args[0]
      of "bump": x * x + args[0]
      of "inverse": 1 / x - args[0]
      of "chain": exp(x) - args[0] * x
      of "kepler": x - args[1] * sin(x) - args[0]
      else: raise newException(ArrayError, "no function " & name)

  proc number(c: RefCase; name: string; other: float): float =
    if hasArg(c, name): arg(c, name).floatValue else: other

  proc everyRoot() {.canFail.} =
    var (cases, same, all) = (0, 0, 0)
    for c in parseReference(elementwiseCases).cases:
      if c.function != "findRoot" or hasArg(c, "stopAfter"): continue   # stopped by the caller: only in the test
      var args: seq[Array]
      for k in ["arg0", "arg1"]:
        if hasArg(c, k): args.add given(c, k, bkCpu)
      let r = findRoot(f(arg(c, "f").str), (left: given(c, "left", bkCpu), right: given(c, "right", bkCpu)), args,
                       tolerances(number(c, "xatol", NaN), number(c, "xrtol", NaN), number(c, "fatol", NaN), number(c, "frtol", NaN)),
                       if hasArg(c, "maxiter"): arg(c, "maxiter").intValue else: -1)
      inc cases
      for (name, got) in {"x": r.x, "fX": r.fX, "success": r.success, "status": r.status, "nfev": r.nfev, "nit": r.nit,
                          "left": r.bracket.left, "right": r.bracket.right, "fLeft": r.fBracket.left, "fRight": r.fBracket.right}:
        let (a, b) = (toRef(values(got)), answer(c, name))
        doAssert a.shape == b.shape and a.dtype == b.dtype
        for i in 0 ..< a.f.len: (inc all; if sameBits(a.f[i], b.f[i]): inc same)
        for i in 0 ..< a.i.len: (inc all; if a.i[i] == b.i[i]: inc same)
    echo cases, " cases, ", all, " numbers"
    echo "with SciPy's bits: ", same
    doAssert float(same) > 0.9 * float(all)

  everyRoot()

nbNote("""
This page is built by Nim 2 and compiled to C. On every push the tests compare more: all four functions of the piece of SciPy, 69 cases, and what the regression answers for new rows. They run on Nim, on **Nimony**
and in JavaScript. Where a function has a `sin` or an `exp`, the last digit differs from one target to another, and there a root is allowed to be near instead of the same.
The backend that records cannot run the piece of SciPy, and says so.
""", nkDone, "What was checked, and where")

nbText: """
## What the phase built

"""

block:
  var steps = "| Step | Kind | Time |\n| --- | --- | ---: |\n"
  proc minutes(s: string): int = parseInt(s[8 .. 9]) * 1440 + parseInt(s[11 .. 12]) * 60 + parseInt(s[14 .. 15])
  for s in usage.steps:
    if s.id == "milestone-4" or s.post.len == 0: continue
    if s.id == "python-release": continue # it moved to this phase after the post was written
    var took = ""
    for h in history["steps"]:
      if h["id"].getStr == s.id and h["started"].getStr.len > 0 and h["done"].getStr.len > 0:
        took = $(minutes(h["done"].getStr) - minutes(h["started"].getStr)) & " min"
    steps.add &"| [{s.title}](../{s.post}/) | {s.kind} | {took} |\n"
  nbText: steps & &"""

The time runs from the merge that claimed a step to the merge that finished it. The last one was written in a quarter of an hour; the rest of its time it waited for the tag of version 0.1. All of it is
{merges.len} merges in less than four hours, on the morning of 25 December, {claims} of them claims.

The library itself changed four times: `pointsAt` and `blockAt` for two lists between the brackets, `oneLoop()` for a formula on Nimony, version 0.1, and the one that came from measuring a fit: loops on `float64` in a
browser, which made the fit on the digits {fits["js_before"]["10 64 1797"][0].getFloat / fits["js_after"]["10 64 1797"][0].getFloat:.1f} times faster there.

## The side quests

| Side quest | What it found |
| --- | --- |
| [Proofs that run](../proofs-that-run/) | Iverson's proofs of 1979 hold on random arrays. Of five bugs planted in the library our tests missed two, and a new test of this kind finds all five. |
| [Watch a line learn](../watch-a-line-learn/) | A regression to play with. The textbook's loss gives NaN in an ordinary fit, and `logaddexp` does not: the real regression was written that way from its first line. |

Four more were planned beside the phase and not started. They stay on the [list](../../side-quests/), and *One loop in a browser* has a new reason: a browser is where a program still loses most.

## What was missing or awkward

This list is the reason for the phase. Each line was typed again for this post, on the library as it is now, and each has a place or a reason.
"""

block:
  let gaps = @[
    ("`asarray([1.0, 2.0])` does not compile: it wants `@[1.0, 2.0]`. `stack([a, b])` takes plain brackets", "first-lines", ""),
    ("`asarray(x, bkTape)` does not compile, because the second place is the dtype", "first-lines", ""),
    ("Every new array must be told its backend, and forgetting it shows only on another backend", "first-lines", ""),
    ("A function of the user's wants an array where a number would do. `asarray(0.0)` is `float64`, also beside `float32`", "first-lines", ""),
    ("An argument that may be left out has no value to stand for it", "first-lines", ""),
    ("A program for Nimony includes a file of a folder called `compat`", "first-lines", ""),
    ("No way to carry a function of one number over an array. For the gamma function a loop was nine times as fast", "every-number", ""),
    ("The largest of each short row is slow on C; `float32` and whole numbers in a browser", "short-rows", ""),
    ("A faster matrix product and `exp` on C", "borrowing", ""),
    ("The length of a vector, and the product of two vectors as a number", "linalg-products", "comes with `vectorNorm` and `vecdot`"),
    ("No way to say *compute this now*. The recording backend also refuses `w -= step`, and a write at positions", "", "A question of phase 5, where a backend that records becomes a real one"),
    ("Classes with names, `cat` and `dog`, cannot be in an array", "", "Left out: the standard has numbers and bools. The names stay in a list beside the array"),
    ("`expit`, `logsumexp` and `softmax` are not in the library", "", "Left out: they are SciPy's. They are one module of the examples now"),
    ("On Nimony `1/3` is a number of 32 bits, and says nothing", "", "A rule for us, and a row on the page [Nim 2 and Nimony](../../two-compilers/)")]
  var t = "| What | Where it goes |\n| --- | --- |\n"
  for (what, step, why) in gaps:
    let place = if step.len > 0: stepLink(step) & (if why.len > 0: ": " & why else: "") else: why
    t.add &"| {what} | {place} |\n"
  nbText: t

nbText: &"""
Three steps are new: *What a user types first*, *A function of one number, for a whole array*, and *Short rows, and the other dtypes in a browser*. They are in the next phase, whose plan will say when.

The other half of the list is what we found in other people's work. SciPy's optimiser can [stop halfway and call it a success](../an-optimiser-beside-scipys/), and scikit-learn answers minus infinity where a logarithm
[has a value](../a-logistic-regression-like-scikit-learns/). We told nobody: to report them or not is Pietro's choice.

## Looking back

### What went well

- **Research with a try-out.** Three pieces of SciPy were written small before one was chosen, and the optimiser's rules were known before it was built. Each build step then took about 25 minutes.
- **Answers first, and two of them.** scikit-learn stops before the lowest point. Because the files held both places, a small difference never needed an argument.
- **Measuring changed the plan.** The first try at a matrix product in WebAssembly was more than three times faster than ours. Then we found out why ours was slow, and fixed it, and WebAssembly was no faster. We would have borrowed something for nothing.
- **The library stayed closed.** The examples may use only what a user can, and that rule turned every inconvenience into a line of the list above.

### What went badly

- **Version 0.1 was made before this list was read.** The six awkward lines are in it. They were known, one by one, in the posts, and nobody put them together in time. They can still change in 0.2, but now somebody may have typed them.
- **We tested ourselves.** The agents who wrote the examples know the library, or can read all of it. That no function was missing is a fact. That it is pleasant to use is something only a stranger can say, and 0.1 on the forum may bring some.
- **The same functions were written three times.** Each program brought its own `expit` and `softmax`, until the last step gave them a module. The next step then found one `exp` computed twice in them.
- **A release holds the rest.** Once the version was merged, nothing that changes the library could be merged until its tag existed. It is the right order, and a finished step waited for three quarters of an hour.

### The human decisions

The record of the phase has {own + ok + handed} entries: {own} are his own or a choice against ours, {ok} accept what was recommended, {handed} he left to us. Together they say:

- **He read the pile.** The last phase left many choices made without him. In twenty minutes he went through the proposed records one by one, and most stayed as they were.
- **Where he differed, he wanted Nim's way or a clearer one.** NumPy reads `P[rows, cols]` as pairs, and he expected a block. Now the brackets refuse it, and `pointsAt` and `blockAt` say which. We had advised against a plugin that rewrites formulas; he wanted what Nimony can do
  used, and `oneLoop()` is in 0.1.
- **He corrected the order, not the work.** The phases have their numbers in the order they come, because he sent back our shortcut of keeping the old ones.
- **He asked to be asked less.** Whether `fit` gives back a new object is a choice about an example, not about the library. Such records now have a section of their own, and later ones will not be put to him.
- **He opened two roads nobody had planned**: a Python package, and a release on Christmas day. They belong to the last phase, and part of it has already happened.

The whole list:
"""

nbHumanDecisions 3

nbText: &"""
## The checks

CI ran {ci["runs"].getInt} times since the last look: {ci["cancelled"].getInt} runs were cancelled by a newer push, and {(if ci["failed"].len == 0: "**none failed**" else: $ci["failed"].len & " failed")}. But it became slow. The middle time of twenty runs, in seconds:

"""

block:
  proc after(id: string): string =
    ## for each run after the change, the slowest of the machines that share the job
    var times: seq[string]
    for run in ci["after"]:
      var slowest = 0
      for name, time in run["seconds"]:
        if name == id or name.startsWith(id & " ("): slowest = max(slowest, int(time.getFloat))
      times.add $slowest
    times.join(", ")
  var table = "| Job | At the start | At the end | After, two runs |\n| --- | ---: | ---: | ---: |\n"
  for (id, title) in {"nim": "Tests on Nim and JavaScript", "nimony": "Tests on Nimony", "pages": "Building the pages"}:
    table.add &"| {title} | {int(ci[\"first_twenty\"][id][\"median\"].getFloat)} | {int(ci[\"last_twenty\"][id][\"median\"].getFloat)} | {after(id)} |\n"
  nbText: table & """

A push waits for the slowest. The examples are tested four times on Nimony, with four settings, and the pages now run fits of their own. So two things changed here, and everything that was checked still is.

- **Two machines for each compiler.** One runs the tests as they are, the other the same tests with what a program can add: a backend from outside, one loop for a formula. It costs two more machines on every push.
- **The pages are built without stack traces.** On our machine the build went from 128 seconds to 78. A page that fails still says which line, but not which calls led there; building it by hand does.

The last column has two runs, and for each the slower machine of the pair. The same tests on Nimony took 131 seconds in one run and 192 in the next, so how much this saves will show after some more runs. The first of the two compiled the pages from nothing, because their settings had changed.

## What changes in the rules

| What went badly | The rule |
| --- | --- |
| A release before the list | Before a release, read what users of the library found awkward, and decide each line a user types. |
| Almost borrowing for nothing | Before proposing to borrow something fast, find out why ours is slow. |
| Three copies of `softmax` | What a second example needs moves to a module the examples share, at the second time. |

## The split into phases

"""

block:
  var table = "| Phase | What it proves | Still right? |\n| --- | --- | --- |\n"
  for (id, verdict) in {
      "4": "Yes, and it knows more now. scikit-learn's tests stop most often at `svd`, then at `diagonal`. A borrowed product is worth 18% to 42% of a fit with ten classes on C, and nothing with two classes or in a browser. The three new steps join it, and its plan is written before anything is built.",
      "5": "Yes. Its first step, the C ABI, is wanted sooner: see below.",
      "6": "Partly done. Version 0.1 for Nim is made, long before the library is complete, and that was right. What is left is the Python package, a complete version, and the look back at the whole experiment."}:
    let p = phase(id)
    let before = outlineOf24December(id)
    var proof = ""
    for m in milestones:
      if m.after == id: proof = &"**{m.id}.** " & (if before.milestone.len > 0: before.milestone else: m.title)
    table.add &"| **{id}.** {(if before.title.len > 0: before.title else: p.title)} | {proof} | {verdict} |\n"
  nbText: table

nbText: &"""

The next phase opens with {stepLink("plan-4")}, an article that puts its steps in order. It has not started: when it does is for Pietro to say.

## What waits for Pietro
"""

nbNote("""
**May the step for the C ABI come right after this phase, before linear algebra?** It makes the library callable from C, and the Python package and the bridge to Arraymancer both wait for it.
[nimarray for Python](../nimarray-for-python/) recommends it.

- *Moved up*: a Python package comes sooner, and lends NumPy's linear algebra until ours exists. It is also the door through which a borrowed BLAS would share memory.
- *Left where it is*: linear algebra comes sooner, and with it more models of scikit-learn, in Nim.

It does not change what any phase proves.
""", nkQuestion, "The order")

nbNote("""
**Is the door for Python a C library, called with `ctypes`?** This is [decision 0073](../../decisions/), still proposed. The other way is nimpy, whose calls are a few microseconds quicker, and which crashed on the
Python without a global lock. If the C ABI is moved up, this is the first thing it needs to know.
""", nkQuestion, "The door")

nbText: """
**What to borrow** for linear algebra is a third choice, and not ready to be made. The step *What to borrow* first adds what this phase did not measure: the decompositions. Then it asks him, a fact and a question at a time.

## What this changes for nimarray

- Three new steps on the [roadmap](../../roadmap/), and one more line in the questions of the phase on backends.
- Three rules in the page for agents.
- CI shares the tests of each compiler between two machines.
- Nothing in `src/`.

## Sources

- The history of the roadmap and the merges, read from git by `history.py`, and the runs of CI, read by `ci.py` (both in the fold below).
- The times of a fit are from [Where a fit spends its time](../where-a-fit-spends-its-time/), which says how they were taken.
- What was awkward is from the posts of the phase, linked above, and was tried again on 25 December with the library of version 0.1.
- The counts of scikit-learn's tests are from [nimarray for Python](../nimarray-for-python/).
"""

nbSave
