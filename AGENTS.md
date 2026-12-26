# Working on narry

Notes for coding agents (and people) changing this repository: an array library for Nim, one
source for Nim 2.4 and Nimony, built one explained step at a time. This file holds the working
rules. It is rendered on the site as *For agents building narry*, so a change here is reviewed like any
page. It is adapted from [nimaki](https://github.com/pietroppeter/nimaki)'s.

## The goal, and the reference

- narry is an array for Nim: one array type whose element type and backend are values, the
  functions of the Array API standard, and a reference implementation on a CPU. It is the first step of an experiment: how much of SciPy and
  scikit-learn can be written in Nim. It starts under Pietro's account, and moves to SciNim if
  it works.
- One source compiles on Nim 2.4 or later and on Nimony (decision 0002). Code that only one of
  the two compiles is not merged.
- The interface and the reference implementation also run on Nim's JavaScript backend, `nim js`
  (decision 0008), so an array can live in a web page.
- The reference is pinned in `reference/PIN`: the version of the
  [Array API standard](https://data-apis.org/array-api/latest/), of NumPy, of SciPy and scikit-learn (what
  the programs of `examples/` are compared with), of Nim, and the commit of Nimony. Every page shows the pin in its footer, read from that file.
- The standard says which functions exist, their names (in camelCase here), arguments and rules.
  One name is not: `var` is a word of Nim's, so it is `variance` (decision 0045). NumPy says the values. When narry and NumPy disagree on a value, narry is wrong, unless
  a decision record says the difference is wanted (decision 0004).
- narry is MIT (`LICENSE`). NumPy is BSD-3-Clause: a file ported from NumPy, or from any
  other project, starts with a header naming the file it comes from (`## port-of:`), and the
  first such file adds a `NOTICE` with the copyright notices. Check the licence of anything
  before reading it closely or reusing it.
- Everything outside this repository is read only: no issues, comments or pull requests on Nim,
  Nimony, NumPy, the standard or any other project. What we find about them goes in a post.

- **narry was called nimarray** until 26 December 2026 (decision 0113). The new name is used everywhere, in old decision records and in the titles of threads too. The old one stays only in patches,
  in the changelog of releases up to 0.1.2, in links to a file at an old commit, and where a text is about the rename. A branch or a pull request that still says nimarray
  comes across with `python3 docs/devlog/data/from_nimarray_to_narry/rename.py --sync origin/main`. A measurement that takes the library from a commit
  before the rename (`git archive`) runs from a checkout of that commit's time.

## Steps

- The work goes in steps. A step is a well defined task (research, a plan, a piece of the
  library, tooling), small enough to verify, and it ships with an explainer: a devlog post.
- **Every big task gets a devlog post**: a step, a tool, a piece of infrastructure, a research
  finding, a replan. Small fixes do not need one.
- **Claim before you start.** The roadmap (`docs/data/roadmap.json`, page *Roadmap*) lists the
  steps with an `owner` field. A thread claims a step by setting `owner` to its thread title and
  `status` to `started`, in a small pull request merged first, so no step is done twice. A step
  that is not on the roadmap is added there the same way.
- One branch and one pull request per step, with the code and the post together.
- **Who merges** (decision 0007): a thread merges its own pull request when CI is green on
  both compilers and it has rebased on `main`. Tags, releases, a new pin and a decision record
  that changes the public interface wait for Pietro.
- The pull request that ships a step sets its `status` to `done`, `post` and `pr` in the roadmap. A side quest also sets
  `beside`, the id of the phase it ran beside: the Devlog page counts its posts by phase from there, and does not build without it.
- **The roadmap is reevaluated from time to time, and changed when it should be** (Pietro,
  24 December 2026): when a milestone is reached, when a phase nears its end, and about every
  ten merged steps. Ask of every planned step, every outline of a later phase and the short
  list of side quests whether it is still worth doing, in the right place and the right size;
  change what is not, in a pull request that says what changed and why. A phase that has no steps yet
  is an outline (a goal, a milestone, open questions): its steps are written by the plan
  step that opens it, at the latest. A change of the project's goal goes to Pietro first.
- **A phase opens with its plan step** (decision 0050; Pietro, 24 December 2026). The first
  step of a phase is of kind `plan`, named after the phase (`plan-2`), and its article
  discusses what the phase will do and why, before most of it is built. A phase is a mix of
  research, side quests and build steps: a build step that has to choose (a syntax, a way to
  store, what to borrow) has a research step before it, in its `needs`, and every stretch of
  the work has a side quest beside it. The plan checks that everything the phase's milestone
  counts belongs to a step: seven names of the core belonged to none in phase 2. The order is the phase's `order` in the roadmap; a step
  added while the phase runs is added there too.
- **A phase ends with its milestone step** (decision 0042; Pietro, 24 December 2026). The last step of a phase is of kind `plan` and is named
  after the milestone (`milestone-2`). Its post does four things: it shows the milestone
  reached, with the proof run on the page; it lists what the phase built, its steps and its side quests, each side
  quest with its link and a line on what it found; it looks back at the phase (what went well, what
  was messy, and the changes to this file that follow, made in the same pull request); and it
  looks at the split into phases as a whole (decision 0043): the next phase has a goal, a
  milestone and a plan step when it ends. The look back has a short section on
  the human decisions of the phase: `nbHumanDecisions 2` lists them, and a few sentences review
  them, such as what was sent back twice, what was reversed, and what was left to the agents and
  still waits for him (Pietro, 25 December 2026; decision 0044). What the next phase does in detail is in the article
  of that plan step, which the post links and does not repeat (decision 0050). While a phase runs, a new step goes to the
  phase it belongs to, not to the one under way, unless the milestone needs it. A step of a later phase that is
  done early moves to the phase it was done in, and the later phase's goal and milestone are looked at again: they may be
  about something else by then (Pietro, 26 December 2026). Only the research a phase starts from stays with it.
- **A decision that changes what a planned step will do rewrites that step** in the same pull request (the look back at phase 4: a step that was to borrow fast code kept its text for most of a day after decision 0093 chose to borrow nothing).
- **No step collects leftovers.** What a step leaves undone is written into the step that will
  build it, or becomes a step of its own with a *done when* (the look back at phase 1).
- **Before a release, read what users of the library found awkward** (the milestone posts, the steps with what waits) and decide
  each line that a user types: change it, or say it stays. After a release a spelling is harder to change (the look back at the usage phase:
  0.1 was made while the list of six awkward lines was still open).
- **Before proposing to borrow something fast, find out why ours is slow.** In a browser a product in WebAssembly looked three
  times faster, until ours stopped waiting for function calls; then it was not faster at all.
- **When threads run at once, the numbers of devlog posts and of decisions are given with the task**, so
  that two of them never take the same one. A gap in the numbers is fine.
- **Research comes first.** Phase 0 has research steps (the state of arrays in Nim and its
  people, the Array API standard and its history, how other languages do arrays): in-depth
  articles, each from primary sources, each ending with what it changes for narry. They are
  steps like any other, claimed on the roadmap.
- **Research that proposes how to build something tries it on the cases most likely to break it**, on
  each compiler, and not only on the ones that show its speed (the look back at phase 2: a design for
  reusing memory was fast, and gave wrong numbers on Nim 2 without an error).
- **Side quests.** Once building has started, from time to time (after a milestone, or about
  every five build steps) one thread takes a side quest: a post of kind `side` that uses the
  library for something interesting and playful, or tells a piece of the history of arrays. It
  is its own step in *Along the way* (`along` in `docs/data/roadmap.json`), added and claimed
  there first, and it never holds up a step of a phase. It adds nothing to `src/`: what it
  needs and the library lacks is a toy in the post's own data folder. The page *Side quests*
  (`docs/side_quests.nim`) has the guidelines and the planned ones; both change as we learn:
  update the page in the pull request that learns something about side quests. **A finished quest proposes at most one new one**, only if it is
  better than one already in the pool, and **the list is cleaned up at the plan and at the milestone of each phase**: alike quests are merged, answered ones dropped, and one that the clean-ups of two different phases
  passed over leaves (Pietro, 26 December 2026). What leaves goes to `docs/data/side_quests_gone.json`, with its reason.
- **A release** (decision 0077): bump `narry.nimble`, `src/narry/version.nim` and `tests/test_version.nim`, add the
  section of `CHANGELOG.md`, run `nim r tools/installcheck.nim` and `sh tools/lengi.sh`, and merge. `vX.Y.Z` is tagged on a green
  `main` when Pietro says so.
- **A thread's title follows its goal** (Pietro asked, 26 December 2026): it changes when the goal does, not at every step. A step keeps
  the `owner` it was claimed with, so the title a thread had before goes in the `was` column of `docs/devlog/data/what_two_releases_took/sessions.tsv`.
- **The effort is counted, not logged** (the post *What two releases took*). What was done is in the roadmap, the pull requests and the posts. To count again, bring `sessions.tsv` and `said.json`
  of that folder up to date and run its `collect.py`, whose first comment says how. Pietro's messages are counted, never copied.
- The work must survive a session reset. What a later session needs is in the repository (this
  file, the roadmap, the devlog, decision records), not in a chat.

## The referee

- NumPy's values are in `reference/values/`, one Nim module per function, written by
  `uv run tools/reference.py` (NumPy at the pin; CI never runs Python). A case is a call: the
  arguments and what NumPy returned, floats as the hexadecimal of their bits.
- `tools/difftest.nim` compares what there is with them, and tests itself first:
  `nim r tools/difftest.nim`, `sh tools/nimonytest.sh tools/difftest.nim`,
  `nim js -d:nodejs -r tools/difftest.nim`. The tests run it too (`tests/test_referee.nim`).
  `tools/referee.nim` reads the files and compares; `tools/conformance.nim` runs every case
  the library can answer on every backend, through the one array type, and checks the
  promotion table against NumPy's `result_type`. `tests/test_attributes.nim` asks each array of the
  files for its dtype, shape, `ndim` and `size`, on every backend, and moves it to the others.
- **A complex case is compared whole** (decision 0052): `whole` in a case is how many epsilons of its modulus
  the answer may be away, beside `tol` for real numbers. The complex cases are in
  `tools/reference_complex.py`, which `tools/reference.py` runs in a process of its own with some of
  the processor's instructions turned off: NumPy's complex product changes with the processor,
  and only without them it is the textbook formula, the same bits everywhere.
- **A Fourier transform is compared as a whole** (decision 0103): every number of it is a sum of the whole signal, so `signal` in a case is how many
  epsilons of the largest number of the answer each number may be away. 8 are allowed; NumPy and narry are each up to about 3 from the exact answer (`docs/devlog/data/fourier_transforms/accuracy.py`).
- **Cases before code.** A step that builds a function first adds its cases to
  `tools/reference.py` and commits the files it writes, then writes the function against them.
  A function is done when difftest finds NumPy's values on the three targets; its row in
  `docs/data/coverage.json` (the page *Coverage map*) then says `done`.
- **A NaN gets a test of its own** (`tests/test_nan.nim`; the post *Not a number, a biography*): random numbers seldom hold one, and a shortcut in a loop (skip the zeros, ask only `<`) loses it.
  A new reduction, sort or product adds its line there. Nothing here is built with `-ffast-math`, which makes `isnan` false for everything.
- The same value is the same bits, the sign of a zero included. A case may carry a tolerance
  in units in the last place (`tol`) only for a function whose NumPy value moves between
  machines, with the measurement kept in the repository (decision 0009).
- **A decomposition has more than one right answer** (decision 0092): its vectors are never compared with NumPy's digits. `judge(c, parts)` in
  `tools/decompositions.nim` asks what it must satisfy (the parts give the table back, right angles, the order of the values), in roundings, with one limit for every table. The tables are in
  `reference/decompositions/` (`uv run tools/decompositions.py`), and `tests/decomposition_answers.nim` has the right and wrong answers that test the judge: a mistake a solver made, and the judge missed, is added there. A solver
  divides its table by a power of two before it squares anything, and looks for a NaN first.
- **The decompositions are plain Nim outside the backends** (decision 0097): `src/narry/decompositions.nim` takes the numbers out with `values`, and
  `src/narry/factors.nim` (ported in part from LAPACK) works on a `Grid`, a table as one row of floats; `src/narry/schur.nim` has `eig`'s solver, always in complex numbers, which balances a table first. `tests/test_factors.nim` runs every hard table
  through them on every backend; `pinv` and `matrixRank`, which have one right answer, are compared with NumPy's (`reference/decompositions/pinv.nim`). A new
  one adds its tables to `tools/decompositions.py` first. **Put back, a wrong small value passes** when the table has far larger numbers: `eig`'s tables hold their exact eigenvalues and how far a
  rounding moves each (`exact_eigenvalues`), and a rounding is counted beside the part of the table it belongs to, never beside the whole. A walk that looks for values that are nothing asks beside its neighbours as well as beside the whole
  table, or it never ends on a table whose values are all equal.
- **Systems of equations are in `src/narry/systems.nim`**: `solve`, `inv`, `det`, `slogdet` and `cholesky` cut a table in halves, down to 16 columns, and what stands between
  the halves is one product (`minusProduct`), the library's own on the CPU backend. So a faster product makes them faster, and their speed is looked for there first. A new solver on triangles uses `down` and `up`. They are
  judged by `tests/test_systems.nim`: an answer is put back and must give what was asked, and a determinant is compared with the exact one, made with fractions, within how far
  roundings of the table can move it (`exact_det` in `tools/decompositions.py`). Never ask for NumPy's digits there.
- The referee compiles on the three targets, so it opens no file and uses no `cast`; keep it so.
- **Identities on random arrays** (`tests/test_identities.nim`; the post *Proofs that run*) check what the stored
  cases cannot, large arrays: `(m ∙ q).T` is `q.T ∙ m.T`, a sum is the sum of its two parts. A loop that works
  in blocks, or treats the last few items apart, gets an identity whose two sides cut the work
  differently, at a size past the block. Whole numbers of any size obey them to the bit (they wrap around), and so do
  floats that are small whole numbers; other floats do not. Random numbers seldom put the worst one in the
  worst place: put it there (a sorted list has its largest at the end).
- `uv run tools/coverage.py` rewrites the coverage map from the standard's stubs, keeping
  `status` and `note`; run it when the pin moves.

## Arrays, dtypes and backends

- An array is one type, `Array`. What it holds is its dtype and where its numbers live is its
  backend: both are values, read when the program runs (decisions 0011 and 0015).
- **Two modules know the backends**: `src/narry/backend.nim`, which has every request under
  its name with its documentation, and `src/narry/dispatch.nim`, which has what a macro
  writes (decision 0037): the enum `Backend`, the type `Array` (a reference to a variant over
  the backends; decision 0023) and, for each request, a procedure with a branch per backend
  (`unaryAt`). A backend is reached directly, with a `case`. No other module of the library
  names a backend, and a function of the standard never does.
- **The list of backends is closed when a program is built** (decision 0037): the library's
  own, `cpu` and `tape`, then the ones of `-d:narryBackends=tally,other`, which the
  program's module `narry_backends` imports and exports. `declareBackends`
  (`src/narry/compat/backends.nim`, body in `backendsbody.nim`) writes the branches from
  the list. A new request adds its `...On` procedure to `dispatch.nim`, one `request(...)`
  line to `backendsbody.nim`, and its documented procedure to `backend.nim`. The body of the
  macro is text handling only (strings, no seq, no procedure of another module): on Nimony a
  macro is a program of its own.
- **The concepts check the backends** (`src/narry/concepts.nim`; decision 0018):
  `Stored`, `Elementwise`, `Indexed`, `Viewed`, `Shaped`, `Reduced`, `Arranged`, `Multiplied`,
  `Masked`, one per capability, every requirement spelled out
  (`Viewed` includes `memory`, the whole buffer as one row, which the drawings need). A
  backend satisfies the ones it can; `backend.nim` calls it through procedures generic over
  them. A user's program never names a concept.
- **Everything follows from a backend's name.** For `tally`: the type `TallyArray`,
  `emptyTallyArray()`, the constant `tallyCapabilities` (a set of `Capability`, the concepts
  it says it satisfies; `has` reads it), and it becomes `bkTally`. `own(a, TallyArray)` and
  `asarray(own)` take a backend's own array out of an `Array` and put one in.
- **To add a backend to the library**: a module in `src/narry/backends/`, its name in the
  list of `backendsbody.nim`, and the conformance test passing on the targets it supports.
  **From outside**: the page *Backends* (`docs/backends.nim`) says how, and
  `tests/outside/tally.nim` is one, which the tests run with
  (`--path:tests/outside -d:narryBackends=tally,half`, on the three targets, in CI).
- **A backend may lack dtypes** (decision 0115): it says which it has in `<name>DTypes`, as `tests/outside/half.nim`, which has no number of 64 bits. So no function writes
  `dtFloat64` or `dtInt64` for a dtype the program did not name: it is `fitted(dtInt64, backend)` (`src/narry/defaults.nim`, which every module may import), and positions
  that the library makes itself are too (`positionsOn` in `functions.nim`). A dtype that was named goes through as it is and fails in `checkHeld`. An optional `dtype` is therefore a second overload, never a default of
  `dtFloat64`. An example computes in `floatOf(x)` (`examples/floats.nim`).
- A test that needs a dtype starts its loop over the backends with `if not held(dtFloat64, backend): continue`. What must hold with less is in `tests/test_half_the_digits.nim`. The referee asks a backend without 64 bits the
  same cases, with whole numbers in 32 bits and NumPy's answer rounded (`asked` in `tools/conformance.nim`).
- **The Arraymancer backend** (`src/narry/backends/arraymancer.nim`; decision 0084) is in the package and imported by nothing: its
  arrays are Arraymancer's tensors. `sh tools/arraymancer.sh r tests/all.nim` fetches Arraymancer at its commit and runs the whole suite on it, as CI
  does. A new request is written there too: `fromCpu(request(onCpu(a)))` is always a right answer. In a module that `forEach` loops fill, count what is
  written for C: each is two loops, for each operation and dtype (the first version made a C file of 74 MB).
- **The GPU backend** (`src/narry/backends/gpu.nim`; decision 0121) is imported by nothing too. `sh tools/gpu.sh r tests/all.nim` fetches wgpu-native and runs the suite on it, and
  `NIMONY_FLAGS="$(sh tools/gpu.sh --flags)" sh tools/nimonytest.sh` does on Nimony. Without a GPU it needs `mesa-vulkan-drivers`. In `gpu/`: `through_wgpu.c` has every call to WebGPU and all the state (Nimony refuses a global that
  is not synchronised), `kernels.nim` the text of the kernels, `careful.nim` the functions that pass the judge (decision 0117).
  - **An operation is written down, not run** (decision 0122): `Numbers` is either a room or the operation that gives it, and `compute` turns a formula into one kernel (`Plan`, `Recipe`). Before anything touches a room, `compute` the numbers; before
    a write, `ownRoom`. What reads `x.room` without it reads whatever was there.
  - A step hands a float to the next through `kept` (`kernels.nim`), or the driver's compiler rewrites the formula and its last bit moves. A number of the program is told, never written in a kernel's text. A change there runs `randomPrograms` in `tests/gpu/test_gpu.nim`, on a Mac too (CI does):
    it found a zero of the wrong sign on its first run.
  - **A matrix product has two kernels** (decision 0123): `blockKernel`, and `productKernel`, the plain one, kept as its check (`gpuPlainProducts(true)`). A change to the first runs `products` in `tests/gpu/test_gpu.nim`, on a Mac too, and is timed there with
    `docs/devlog/data/a_product_in_blocks/products.nim`: what wins on the Linux stand-in says nothing about a GPU. A new kernel is tried first on its own, with `gen.py` and `try.c` of that folder.
  - `to` between this backend and the CPU backend is `gpuToCpu` and `gpuFromCpu`, straight from memory to memory; other pairs of backends go through `Values`.
  - The address of a text's letters is good only while the variable lives: Nimony keeps a short text inside it (`textStart` is a template for that).
  - A new elementwise operation is a line in `formula` there, and an empty text sends it to the processor. A new request is `sent(request(byProcessor(a)))` until it has a kernel.
  - A kernel never reads and writes one room under two names (`writeOver`), is told everything in one row of whole numbers, so that it is compiled once and not for each shape, and cannot fail: what must fail is checked before.
  - WGSL has reserved words (`as`), no constant for a NaN, and drivers that take NaN for impossible: look at the bits (`is_nan`).
- A test does not name a backend where it means a capability: `has(backend, capViews)`, not
  `backend == bkCpu`, so that it holds for a backend it has never heard of.
- A function of the standard is written once, in `src/narry/functions.nim`: it promotes its
  arguments (`resultType`, decision 0012) and asks the backend for one operation (`apply`). It
  never changes its arguments (decision 0014).
- **Every failure goes through `fail`** (`src/narry/compat/failing.nim`; decision 0019):
  it raises `ArrayError` on Nim 2 and on Nimony; with `-d:narryStop` it stops the program
  instead. A procedure that can fail, or calls one that can, carries `{.canFail.}`: the module
  imports `compat/failing` and has `include compat/canfail` (Nimony refuses an unmarked one).
  A check that can fail has a twin that answers (`promote` beside `resultType`, `has`,
  `supports`). A test asserts a failure with `fails(expression)`, and its body is a procedure
  marked `canFail`, called inside a `try` (`tests/test_backends.nim` shows how).
- Run the tests on Nimony both ways before pushing a change to what can fail:
  `sh tools/nimonytest.sh` and `NIMONY_FLAGS=-d:narryStop sh tools/nimonytest.sh`.
- **A backend answers a few requests, and the functions are written with them.** Beyond
  elementwise work a backend has `fill`, `select`, `reduce` (sum, product, largest, smallest,
  any, all, over some axes), `scan` (a running sum or product), `join`, `take`, `sort`,
  `argsort`, `search`, `matrixProduct`, the five ways to read an array in another shape
  (`reshape`, `permute`, `slice`, `broadcastTo`, `diagonal`) and one that takes an item along an axis (`pick`), and, for a backend that is indexed, `write`
  (one array's numbers over another's, in place) and `scatter` (at a list of positions), and
  `writeWhere` (where a mask is true) for one that is masked. Every other function of the standard is
  written once in `functions.nim` from those: `mean` is a `reduce` and a division, `stack` a
  `reshape` and a `join`, `diff` two `slice`s and a subtraction, `roll` two `slice`s and a
  `join`. Before adding a request, try to write the function with the ones there are (the posts
  *The first thirty functions* and *Seventeen functions and no new request*).
- **Several arrays go in as a list, and several answers come back as a seq or as a tuple with
  names** (decision 0051): `meshgrid([x, y])` gives a `seq[Array]`, `uniqueCounts(x)` a
  tuple with the standard's names in camelCase.
- Joined arrays have a memory order of their own (`joinedOrder` in `cpu.nim`): NumPy's `concat`
  decides it from the outermost axis, where an elementwise operation starts from the last.
- **A function whose answer's shape depends on the numbers is written with a mask** (decision 0061): `take` and `scatter` accept an array of bools with one axis in place of positions, and
  `takeWhere(x, mask, axis)` is that request. `nonzero` is the mask over 0, 1, 2, ..., and `uniqueValues` is a
  sort, a comparison of each item with the one before, and the mask. A backend that records runs what leads
  to the mask. Reading the numbers out (`values`) is the last resort (`repeat` with an array of counts).
- `join` takes a seq of arrays, and Nimony at the pin does not match a concept's requirement
  with a `seq[Self]` parameter: it is the one request that is not in a concept, and
  `backend.nim` calls each backend's `join` by name.
- The library has two backends: `bkCpu`, the reference implementation, which computes, and
  `bkTape`, a toy that records each request, with the dtype and the shape of its answer, and
  runs them on the CPU backend when the numbers are read. A step names the steps it reads, so an
  array used twice is one step read twice. When it runs, the numbers of every array the program still holds are
  kept, not only of the one that is read (decision 0116). Steps that go item by item in one shape are run together, 8192 items at a
  time (`runInBlocks`), when their arrays lie in reading order; `tests/test_tape.nim` compares
  the bits with the CPU backend's, so a new kind of step says in `isItemByItem` whether it is one. It is not viewed (its arrays are not places in memory, and have no strides), and
  everything else but `Reused`. **A write is recorded as a new step of the whole array**, and a part knows how it is read from its whole (`Place`, `path`), so parts see writes and can be
  written, as views do. A new way to read an array in place is a `Call` beside `cReshape`, with a branch in `read`, `shapeRead` and its strides. A test of a function runs on every backend
  (`for backend in Backend`).
- **A backend that computes with 32 bits** (decision 0117) is at most 4 units in the last place from the exact answer, and half a unit for plain arithmetic: `tests/test_float32.nim` asks it. A GPU's own functions do not
  pass; `careful.wgsl` of the post *A right answer in float32* has ones that do, on Metal, DirectX, Vulkan and in Chrome. A driver may rearrange additions, so ask again on each machine, and always on a Mac.
- **The sums and products of the linalg extension are in `linalg.nim`**, and take NumPy's order (`numpy/linalg/_linalg.py`): a norm over
  several axes reads them as one row, in the order given; `matrixPower` takes NumPy's products. A negative power is the power of `inv`.
- **Floats are added in NumPy's order** (`reduce` in `cpu.nim`, `pairwiseSum` in
  `kernels.nim`): the axes are walked from the smallest stride, a run is added in pairs, and
  runs that do not follow each other in memory are gathered 8192 items at a time. Changing
  that order changes the last bits of a sum; the referee's cases on views catch it.
- **The CPU backend** (`src/narry/backends/cpu.nim`, with its loops in the files of `backends/cpu/`, a family each): an array is a way to read a buffer.
  The buffer holds numbers of the dtype's own type behind a `ref` (`Numbers`, in `compat/numbers.nim`: a `seq` on JavaScript, a piece of memory on C, which may be lent by somebody else); the array is a shape, strides
  and an offset, **counted in items** (decision 0021), and is never changed once made: a view
  is a new one on the same buffer. `b = a` and every view share the numbers (decision 0014);
  `copy` does not. `a.writeable = false` marks the buffer read-only, for good (decision 0020).
- **A loop is chosen once per call, and runs over plain rows.** In the files of `cpu/` a loop is written once and
  compiled once per dtype and per operation, by templates. `floatTrio`/`signedTrio`/`unsignedTrio`/`complexTrio`
  take the rows of the buffers (`rowOf`, `rowToWrite` of `compat/rows.nim`, never an `openArray`, which is slow on
  JavaScript) and name how an item is read: `xget(i)` wide, `xown(i)` at its own width. `perFloatArithmetic`
  and its like make the operation a constant. Then `pairs` walks the items through the strides, and `quickPairs` does the
  same for a body so short that C should do several items at a time.
  - **A loop over many short rows** (the post *Short rows*) uses `eachRun` (`buffers.nim`), whose innermost axis has a loop of its own. Where an item waits for the one before, take a number of
    each of 128 rows in turn (`rowsAtOnce` in `folds.nim`): each row keeps its order, so its bits, and no `if` is guessed. Time such a loop on sorted numbers too: a time that depends on the numbers is a guess.
    Never put `eachRun` under `pairs`, `quickPairs` or `folding`: with one loop more, gcc does the items of `-a` one at a time, and clang those of a sum of `uint8`.
    On Nimony a name injected by `eachRun` does not pass through a second template: write the loop out there.
  - **No index is checked inside a loop, in any build** (decisions 0054 and 0061). `checkWalk` checks
    the whole walk before it starts, against the lengths of the rows: `pairs` and `quickPairs` call it, and a loop
    that does not use them calls it, or `checkPlaces`, by itself. Never remove it.
  - A new elementwise operation is a name in `ops.nim`, a branch in a kernel of `kernels.nim` and a branch in the
    `per...` template of its family. One as cheap as an addition is also a line in `isPlain`, in `perPlain` and in
    `plain` (`plain.nim`); integers wrap around with `compat/wrapping.nim`. `supports` says for which dtypes it is,
    `operandDType` what its arguments become first (integers that are divided become `float64`), and a maths function
    that a target lacks or answers differently goes in `compat/maths.nim`.
  - **Keep the loops in several files** (the post *What a first build costs*): Nim gives the C compiler a file for each module, and one core works on each. In one file
    a first `-d:release` build took 50 seconds, and in nine it takes 15. When one of them takes much longer than the others, split it. What a file hands to another
    is a procedure that is not generic: a generic one is compiled in the file that calls it.
  - Keep each procedure that holds loops small (one family): a JavaScript engine does not optimise a function of thousands
    of lines. A template may not use a name another template injects (Nimony checks it when declared): write the loop
    in a procedure.
- **The CPU backend is also a library with a C interface** (decisions 0003 and 0087): `nim r tools/library.nim` builds it from `src/narry/capi.nim`, and
  a program built with `-d:narryLibrary=<the file>` gets `backends/linked.nim` in place of `cpu.nim`. So import `narry/compat/cpubackend`, which chooses, never `backends/cpu`.
  - A new request, or another signature, is written in `capi.nim`, in `narry.h` and in `linked.nim` too. The enums that cross the line (`DType`, the operations, `CopyMode`, `Place`)
    only grow at their end; then `nim r tools/library.nim --header`. Anything else that changes raises `narryAbi` (`version.nim`).
  - No exception leaves `capi.nim`, and no call works outside its `turn`. Run `sh tools/librarytest.sh` after a change to it: a C program, and the suite on Nim and on Nimony.
  - It also compiles to WebAssembly, without threads (`docs/devlog/data/our_loops_in_webassembly/build.sh`; the post *Our loops in WebAssembly*). **An array whose numbers live outside
    JavaScript is never given back while a page computes without a pause**: say who frees it before building such a backend, or copy the numbers in and out for the few requests that do much work on each (decision 0119).
- **New memory is not zeros.** `newBuffer(dtype, n)` gives numbers the caller must write, every one; ask for
  `zeros = true` when some stay as they are.
- **What `nim js` copies.** `result = f(x)` copies the seq or the object `f` has just made, field by field; so does an `if`
  that gives a seq. Hand it on with `hand(result, f(x))` (`compat/handing.nim`) where a small array passes, and fill
  a `var` object field by field. Look for `nimCopy` in what `nim js` writes when a loop is slow there: an array that went through it is kept by the engine as a list of objects, and every loop over it afterwards is several times slower (`svd` was six times; `give` in `factors.nim`). `tests/test_copies.nim`
  counts the copies of 1,000 items or more and wants none: a new function goes in it.
- **In JavaScript a place in a table may be a float.** An engine may keep `200` as a float once it has been through an object, and then every index of a loop is converted: turns took more than twice as long. A table that plain
  Nim works on (`Grid`) says `asPlace` (`compat/rows.nim`) of its sizes when it is made, and a small loop called many times says it of its arguments. To look for it, run one function in a program of its own under `node --trace-deopt` and search for *not a Smi*. The
  benchmark hides it, because of what runs before (the post *Whole numbers in a browser*).
- **A small procedure that a loop calls from another module is `{.inline.}`.** Nim 2 writes a C file for each module, and a call in a loop makes C do
  the items one at a time: `single` without it made every `float32` loop up to seven times slower (the post *The slow loops, one reason each*).
- **A question that depends on the numbers is dear in a loop**: write it as arithmetic, or ask it for a block of 128 items at a time (`asking` in `cpu.nim`).
  gcc does not negate bools many at a time: read them with `asBytes`. Time a loop with gcc and with clang, a Mac's compiler: the loop for `max` that is good for one is bad for the other.
- **A small procedure inside a loop may stay a call in a browser**: an engine writes only so much code into one function, and the matrix
  product was seven times slower for its eight calls to `plain`. There, `plain` is a template with the operation known at compile time, for every dtype. And there a 64-bit integer is a BigInt: a sum of
  narrower integers goes through a float first, a million items at a time (`narrowSum` in `folds.nim`), which is exact.
- **A matrix product has four loops, and one order** (`backends/cpu/product.nim`; the post *A table times a vector*): `rowsMultiplied` chooses by the shape and by how the
  left side lies in memory, and in each loop every item of the answer takes its products from the first to the last. A new loop keeps that. After a change there, run the
  post's `bits.nim` on the library before and after (the same text, with gcc, with clang and for JavaScript) and its `measure.sh`, which also times the products the step was
  not about: the first version made one of those twice as slow. A sum kept in a variable waits for itself, so several rows go together, each with its own. In a browser the new
  loops are for `float64` and up to 16 columns: a long loop is slow there until the engine has warmed up, so time a product from its first call too (the benchmark's
  rounds of 10 ms do), and the other dtypes as well.
- **The product of two tables of floats may use the processor's wide registers** (decision 0096, an exception to 0088 for this one request; `backends/cpu/wide.nim`, whose
  code is in `widebody.nim`; the post *A product as wide as the processor*). Nim 2 on C with gcc or clang, on Intel's and AMD's processors: blocks of 256 steps and 96 rows, a tile
  of 6 by 8 or 12 by 16 items in registers, the kernel chosen when the program starts. The order of each item's additions is the plain loops', so the bits are. After a change
  there, run `tests/test_wide.nim` with `-d:release` too (a build without optimisation never fuses a product and its sum, and hides that mistake), with gcc and with clang, and the
  post's `measure.sh`: its page fails to build when a shape is slower than the plain loop. `setWideLanes(0)` gives the plain loops in a test or a measurement.
- **To see where a program's time goes**, build it with the backend that holds a stopwatch,
  `docs/devlog/data/where_a_fit_spends_its_time/watch.nim` (its first comment says how): it times every request, on C and on JavaScript.
- **Errors of memory are looked for with lengi** (the post *A memory checker, and the bytes a failure kept*): `sh tools/lengi.sh` runs every test file under it, on Nim 2, on Nimony, and the library as C uses it.
  Run it before a release and after a change to code that handles memory (`numbers.nim`, `rows.nim`, `owners.nim`, `capi.nim`, `linked.nim`, a walk or a view), first on the files that touch it: `sh tools/lengi.sh nim reuse views`. An `ERROR`
  is a bug to fix, not to mark. The script holds lengi's commit: read what changed in lengi before moving it. On Nimony no other tool sees inside the allocator.
- **A call that can fail has a line of its own**, never between the brackets of a `ref object`'s constructor: `let made = f()`, then `Array(cpu: made)`. Nim 2 loses the new object when `f` fails.
- **Pieces of memory are counted** (`tests/test_pieces.nim`, Nim 2 on C): a new array is six, a view four. A change that
  asks for more fails there.
- **A change to a loop that others share runs the whole benchmark**, on C and in JavaScript (`tools/bench/bench.nim`, each group on the version before and after), before its post is written. The tests cannot see it: the answers are the same (the look back at phase 4: `-a` became three times slower that way,
  and `a + b` six times in a browser).
- **Before and after a change to a loop**, run `docs/devlog/data/every_loop_over_plain_rows/bench.nim` (its `measure.sh` says
  how, a size can be given), on C and on JavaScript: what is faster on one can be slower on the other. A change to what
  the loops read (the buffer, the rows) or to the files they are in is a change to every loop: `a + b` became six times slower on JavaScript that way, and C did not move (the post *How snow crystals grow*).
- **An operand the program cannot name is written over** (decision 0058). `+ - * /` go through
  `reusing` and the request `binaryOver`; `+=` and its siblings through `update`; both belong to the
  capability `Reused`, and a backend without it is asked for a new array. **Never give an operator or
  a function a `sink Array` parameter to write over on Nim 2**: in `maximum(t, t + a)` the array is lent and
  handed over at once, and the numbers are wrong with no error. On Nim 2 only `T{call}` is safe (`overACall` in
  `operators.nim`). Ask `alone` before taking another reference to the array or its buffer (`let x = a.buf`
  is an owner). A plugin that reads whole expressions adds nothing to this. A change here runs `tests/test_reuse.nim` on the three targets, and on Nim 2 with `--mm:arc` too.
- **One loop for a whole formula is asked for by name, on Nimony only** (decision 0062, experimental). `oneLoop()`
  (`oneloop.nim`) hands a module to the plugin `compat/plugins/joined.nim`, which writes the loop and, beside it, the
  expression as it was; `compat/onepass.nim` chooses when the program runs. Not one bit of an answer may change: a new function joins
  through `unaryFloat`, the kernel the library uses, with a formula in `tests/one_loop/expressions.nim`. After a change there, to the operators,
  to a kernel of `float64` or to the pin, run `sh tools/onelooptest.sh`: the whole suite as if every test asked for it, with a count of
  the formulas that joined.
- **Views are checked two ways.** The referee's cases say which values a view has
  (`reference/values/`); `reference/chains.nim` (written by `uv run tools/chains.py`) has
  NumPy's shape, strides, offset and sharing for 1991 chains of views, and
  `tests/test_views.nim` compares all of them. A new kind of view adds its operation to both.
- **A new array lies in memory in the order of its arguments**, as NumPy's `order='K'`
  (`memoryOrder` in `cpu.nim`): the sum of two transposed arrays is a transposed array, and so
  is a reduction's answer. A later sum adds in that order, so it is seen in the last bits of a
  variance. A loop that fills a new array walks its arguments with `reordered` shapes and
  strides and ends with `fresh(buffer, shape, order)`. `reference/orders.nim` (written by
  `uv run tools/orders.py`) has NumPy's strides for 700 operations on views, and
  `tests/test_orders.nim` compares them.
- **Complex numbers** (decisions 0052 and 0056). The buffer of a complex array is a float buffer, real part,
  imaginary part; the array has its own dtype beside the buffer's, and its shape, strides and
  offset count complex numbers. In `cpu.nim`, what treats the two parts alike (add, negate, copy, write,
  join, take) turns the array into floats with one more axis of 2 (`asPairs`, `fromPairs`) and uses the
  loops there are; what does not has a loop in `complexTrio`. `real` and `imag` are `part`, a view.
  - The arithmetic is in `complexkernels.nim`, ported from NumPy, for arrays and for one number alike;
    `std/complex` gives only the type, `Complex[float]`. `compat/contraction.nim` keeps C from fusing a
    product and a sum.
  - A short loop is written on the parts (`xre(i)`, `xim(i)`, `opair`), not on a `Number`: in a browser each `Number`
    is an object made and thrown away, and a product took 300 ns instead of 18.
  - Complex numbers have no order. `supports` (`ops.nim`) says which operations they lack, and `refusal` and
    `castRefusal` hold the two messages: those three are the place where that is said.
  - One number is typed `1 + 2'j`; `complexnumbers.nim` has what a program does with it.
- **A list a user types is an `openArray`** (decision 0094): numbers, a shape, axes, positions, in a new function too, and the body
  hands it on with `@`. So `[2, 3]` and `@[2, 3]` both compile. `reshape`, `permuteDims` and `broadcastTo` have a second overload for a seq, because the library
  calls them for every view and a copy is a piece of memory. Examples are typed with plain brackets.
- **A function that makes an array from nothing has three forms**: `(…; backend = defaultBackend)`, `(…; dtype; backend = defaultBackend)` and `(…; like: Array)`,
  which is the dtype and the backend of `like`. Inside a function, `like = x` for an array to compute with, `arange(n, backend(x))` for positions.
- **On Nimony the last overload of a name has every argument's name**, or a list in brackets beside a named argument stops the compiler.
  `compat/lastnames.nim` says why. A new function with a list gets its lines in `tests/test_first_lines.nim`, with each argument by name.
- **The Fourier transforms are plain Nim outside the backends too** (decision 0103): `src/narry/fourier.nim` takes the numbers out, `src/narry/waves.nim` works on rows of floats. A signal has the same bits
  alone and among others (`tests/test_fourier.nim`), so a new loop there does the same arithmetic for one signal and for sixteen. After a change, run `docs/devlog/data/fourier_transforms/measure.sh` and `accuracy.py`.
- **An optional list goes after the ones an overload already has.** On Nimony `fftn(x, axes = [0, 1])` stops the compiler when the last overload has another argument without a default before `axes`: so it is
  `fftn(x, axes, s)`, not NumPy's `s, axes`.
- **No forward declaration of a procedure that can fail**: on Nim 2 `canFail` is empty, a declaration
  without a body is taken to raise anything, and every user's `{.raises: ArrayError.}` stops
  compiling. The guide's whole program (`guide/nimony.nim`) catches it. Order the procedures instead.
- One element is a `Scalar` (`src/narry/scalars.nim`; decision 0022), read and written
  with `item` and `setItem`; an index is a list in brackets, `item(a, [1, 2])`. `Values` is
  for a whole array entering or leaving a backend.
- A test asserts that a statement fails with `refuses(statement)` (`fails` is for an
  expression). An assignment needs a second pair of parentheses: `refuses((a[0] = 1))`.
- **Drawing an array** is `src/narry/draw.nim` (decision 0028), a module the entry point
  does not import: `draw(a)` gives SVG text, `drawText(a)` plain text. By default a drawing
  is the array under a header (shape, dtype, backend): it is for looking at data. The memory
  with its strides (`memory = true`), the words under the drawing (`notes = true`) and marks
  (`mark`, `itemsReadBy`) are asked for; a long axis is drawn as its head and its tail
  (`edge`), or as the steps `keep` names. The common options are arguments of `draw`, the
  rarer ones fields of `drawOptions`. It works on a `Strided` (the memory as one row, a
  shape, strides, an offset), so a post with a toy of its own fills one and gets the same
  drawing. It writes its own digits for a float, so the three targets draw the same text:
  keep it free of `$` on a float. A drawing has classes and no colour for its tiles;
  `drawCss()` has the rules, on CSS variables, and `docs/theme.nim` maps them to the tokens.
- A page shows a drawing with `nbFigure "caption": draw(a, memory = true)`: the picture, then
  the code as it is written in the page, then the caption. `nbArray(a, caption)` is the short
  form without the code, for a page that is not about drawing. A post keeps a drawing of its
  own only for what the library does not draw.
- **An operator is a function under another name** (`src/narry/operators.nim`): `a + b`
  is `add(a, b)`, and it adds nothing but the spelling. A number on either side becomes an
  array with no axes of the dtype NumPy gives it (`beside`): the array's own, `float64` for a
  float beside integers, `int64` for an integer beside bools. `//` and `%` are Python's;
  `!=`, `>`, `>=` come from `==`, `<`, `<=`, as for every type in Nim. A power is `^`, and the
  bits are Nim's words, `not`, `and`, `or`, `xor`, `shl`, `shr` (decision 0046): `-x ^ 2` is
  `(-x) ^ 2`, so a formula is written `-(x ^ 2)`; and the operators on bits refuse a bool
  beside an integer (`sameLogic`), where the functions promote as NumPy does. The matrix product is `∙`
  (U+2219, as strong as `*`), with `matmul` as its ASCII spelling; `@` is not defined on
  arrays (decision 0029). A new function of
  two arrays gets its operator there, with its five forms. Every function of two
  arrays that the standard lets take a number takes one on either side, in `src/narry/withnumbers.nim`: a new one
  gets its forms there. The referee runs a case with a number through the operator and through the function. `x.T` and
  `x.mT` are `matrixTranspose` (`T` for two axes only, as the standard says).
- **The in-place operators and the writes through brackets write into the array**, unless
  an array stands between the brackets.
  `a += b` asks the backend for `update`, which computes over `a`'s numbers; when it answers no (another
  dtype, an operation that is not plain) `a + b` is computed, NumPy's rule for writing it back is checked
  (`sameKind`) and `write` puts it over `a`; `a[1, _] = x` writes over the view the brackets read. Both take a plain
  `Array`, not a `var`: what the brackets give is not a variable. Nothing else in the library
  changes an argument (decision 0014).
- **`astype` never fails on a number** (decision 0047): integers wrap around, a float loses its
  fraction, and a float the integer cannot hold becomes the nearest end of its range, a NaN 0.
  `tools/reference.py` has no case there, because NumPy's own answer moves. `floatToSigned` and
  `floatToUnsigned` (`kernels.nim`) are the one place that says it. A write through brackets still
  refuses a float for integers: `assign` checks it, not `astype`.
- **Several dtypes are promoted together**, with `resultType` on the whole list, never two at a
  time: `int8`, `uint16` and `float32` make `float32`, and pair by pair they make `float64`.
- `src/narry/limits.nim` has what a program asks of a dtype (`finfo`, `iinfo`, `resultType`
  with arrays and numbers) and of the library (`arrayNamespaceInfo()`). **A step that adds what
  `capabilities` or `dtypes` deny today** changes
  their answers in the same pull request.
- **The brackets are Nim's** (`src/narry/brackets.nim`; decisions 0026 and 0027): `..`
  includes its end, `^1` is the last, `_` a whole axis or the open end of a range (`1 .. _`), a step goes after a bar, a negative
  number and an index out of the axis fail. Each index becomes an `Index` value (`ix`,
  `toIndex`) and `index` turns the list into `pick`, `slice` and `expandDims`: no backend
  knows the brackets. What they give is a view, one element included (decision 0029).
  Documentation writes `..`, and says where a Python user must watch out.
- **An array between the brackets picks a copy** (decisions 0048 and 0053): bools
  are a mask, integers are positions. `picked` takes the indices apart into a view and the
  arrays that pick from its axes; `places` says where the items are (a mask is itself, and a
  recording backend runs what leads to it); `read` is `take` or `takeWhere` there and
  `writePicked` is `writeWhere` or `scatter`.
- **Two arrays between the brackets fail** (decision 0048): pairs are `P.pointsAt(rows, cols)`, a block is
  `P.blockAt(rows, cols)`, and they are written with `setPointsAt` and `setBlockAt` (decision 0076) or updated with `+=`. All go through `index` and `assign`, with the way marked on each index
  (`inPairs`, `inBlock`); `crossing` turns a block into pairs that broadcast.
- **No write into a copy is lost.** The seven operators in place are in `compat/inplace.nim`: they
  look at their left side, and `a[mask] += x` becomes `updatePart`, which writes the part back.
  Every other array on the way to a write goes through `placeToWrite`, which fails if it was
  picked: `a[mask][0] = 1`. `compat/leftside.nim` (Nim 2) and `compat/plugins/leftside.nim` (Nimony) say
  which functions give a view of their first argument (`viewers`): **a new function that can
  return a view goes in both lists**, with a line in `tests/test_indexing.nim`.
- **What looks at a program's text is in `compat/syntax.nim`**: a macro on Nim 2, a plugin on
  Nimony (`compat/plugins/`, one small program each), because Nimony at the pin runs a
  `macro` through one file per macro and two modules compiled at once read each other's
  answers. A change to one is a change to the other; `tests/test_operators.nim` runs both.
  Do not write a `macro` the library's users call.
- The referee has cases for all of it under names of its own: `getitem`, `setitem`, `iadd`
  and the like, with the index as narry writes it (`0..^1|2,_`); `tools/reference.py`
  turns it into NumPy's.

## Random numbers

- `src/narry/random.nim` is NumPy's legacy generator, `RandomState` (decision 0041): the
  Mersenne Twister and NumPy's old ways of making floats, integers, normal numbers, shuffles
  and choices from it, ported from NumPy's C. A generator is made with a seed
  (`randomState(42)`) and every draw is a call on it; nothing is hidden in the module.
- The numbers are made in plain Nim, on `seq`s, and handed to the backend whole
  (`asarray(values, backend)`): no backend has a request for random numbers.
- The referee has a file per draw, `reference/values/random_*`: a case is a seed, what is
  drawn before (`before`: the answer of a call depends on everything drawn since the seed),
  one call and NumPy's answer. Whole numbers, permutations, choices and the floats of
  `randomSample` and `uniform` are compared to the bit; the draws through a logarithm within
  the tolerance of `TOLERANCE` in `tools/reference.py`.
- **A new draw is a port of NumPy's legacy code for it** (`numpy/random/src/legacy/`,
  `mtrand.pyx`), never a formula from a textbook: the same distribution drawn another way is
  other numbers. Add its cases first, with a case after other draws, and keep the order in
  which NumPy takes words from the stream.
- An `int` has 32 bits on JavaScript: the generator counts in `uint32`, `uint64` and `int64`
  inside, and a case whose range does not fit an `int` is `not yet` there.

## The formulas

- `formulas/formulas.nim` holds real formulas written with narry (from scikit-learn, SciPy
  and textbooks); `tools/formulas.py` holds the same in NumPy and writes their values
  (`reference/formulas.nim`) and their text (`formulas/formulas.json`) with
  `uv run tools/formulas.py`; `tests/test_formulas.nim` compares the two on every backend, on
  the three targets. The post *How array formulas are written* explains the collection.
- A formula is typed as a user would type it. Where narry lacks something, a line
  `# detour:` above the formula says what; a formula that cannot be written is an entry of
  `notYet` with what it waits for.
- **A pull request that changes how something is spelled** (an operator, the brackets, a
  function's name or arguments) changes the formulas that use it, and one that adds what a
  formula waits for removes its detour or its `notYet` entry, in the same pull request.
- **Before proposing a record about the public interface**, read how the libraries a user
  comes from spell the same thing (the post's tables are a start), and type real formulas with
  the proposal.
- The user guide and the usage phase take their examples from there. To add a formula: write
  it in `tools/formulas.py`, run the script, write it in `formulas/formulas.nim` with its
  branch in `compute`, and update the counts in the test.

## Examples: programs written with narry

- A piece of scikit-learn or of SciPy written with narry is an example (decision 0067): `examples/scikit_learn/`,
  `examples/scipy/`, a module for each piece. It imports `narry` and what a user may import, never
  a module marked *Internal* nor a backend's; `src/` never imports it. What it needs and the library lacks is a gap to write
  down, not a reason to reach inside.
- **The answers come first.** `uv run tools/fits.py` asks scikit-learn and SciPy at the pin and writes
  `reference/scikit_learn/` and `reference/scipy/`, one Nim module for each piece, at the path the example has. To add a
  piece: a function in the script that returns its cases, and a line in `FILES`. A case with several answers has an
  `answer` line for each, by name, and ends with `end`; `answer(c, "coef")` of `tools/referee.nim` reads one.
- **A fit has two answers in the files**: where scikit-learn stopped (`coef`, `intercept`, `loss`, `steps`), and the lowest
  point of the loss (`lowestCoef`, `lowestIntercept`, `lowestLoss`), found with 50 digits. `closeCoef` is
  scikit-learn again with `tol` 1e-8, `stop` why it stopped, and `reach` times the largest slope left bounds the distance to the lowest point. At its defaults
  scikit-learn stops about 3 parts in 10,000 away from the lowest point, so an optimiser of ours is held to the
  lowest point, and only loosely to scikit-learn's numbers. `apart(got, want)` is the distance; the caller says how
  much is allowed, and why. Check `lossAt` and `slopeAt` first: the formula at a given point, with no optimiser in the way.
- `examples/scipy/elementwise.nim` solves many small problems at once, and `search` in it is the loop for others of that kind.
  An array of its state that the loop shrinks is a field of an object, and `fields` walks them; a choice between two numbers is a
  `where`, and a mask is for work that must not be done. Its cases are calls with settings in `elementwise_cases` of `tools/fits.py`.
- `examples/scipy/linalg.nim` has `solveTriangular`, `choSolve` and `lstsq`. Never solve a triangle with `solve`: it brings up the largest number of a column, and loses unknowns that going down the rows keeps
  (the post *A triangle, and the answer that misses least*). Its cases hold the exact answer and its `reach`, how far that moves when what is given moves by a rounding: compare with those, not with SciPy's digits.
  `solveTriangular` and `choSolve` are also in the library now (decision 0111), fast: use those. The ones here are the plain version `tests/test_triangles.nim` compares them with, so a file that imports
  this module says `import narry except solveTriangular, choSolve`. On Nimony `linalg.x` is ambiguous with the library's module: import it `as plain`.
- `examples/scipy/optimize.nim` is L-BFGS, with SciPy's names and defaults. It never calls the function: `lbfgs(x0)`, then
  `tell(value, slopes)` while `why` is `walking`. It takes SciPy's steps, so another number of steps is a bug, except where the function has
  no finite number (decision 0075). Its search along a direction is `search.nim`, a port: change it only with SciPy's C beside it.
  `fitOf` in `tests/answers.nim` fits a regression with scikit-learn's settings.
- **Rows where the caller put them, the optimiser on `bkCpu`** (decision 0124): the coefficients go to the rows with `to`, and the slopes and the loss come back in one array, so on a GPU a look is one wait (`aFitWaitsOnceALook` in `tests/gpu/test_gpu.nim`). In `float32`, and only there, the walk asks the slopes when the loss cannot tell a small step, so its steps are not always SciPy's.
- `examples/scikit_learn/pca.nim` and `linear_regression.nim` stand on the decompositions; `checks.nim` has what every model asks of `X` first. A direction may point either way: `pointed` turns it as scikit-learn
  does (`svd_flip`), and only then is it compared with the exact one. The value of an enum of an example must not be the name of a function of the library: on Nimony `full` is then taken for the other.
- **scikit-learn's own tests** run on our arrays with `bash docs/devlog/data/a_pca_and_a_line/python/again.sh OUT` (a minute; needs uv). All 770 pass; run it after a change to what a function of the standard answers.
- `examples/scikit_learn/logistic_regression.nim` is the shape of a model (decision 0078): `logisticRegression(alpha = 0.1)` has the settings, `fit(X, y)` gives back
  another object, which has `predict` and what was learnt, with scikit-learn's names in camelCase (`coef_` is `coef`). `expit`, `logExpit`, `logsumexp` and `softmax` are in `examples/scipy/special.nim`: use them,
  not the formula of a textbook, which overflows.
- **A program that keeps an array it was handed copies it** (`astype(x, dtFloat64)` does): `b = a` shares the numbers, and the caller may write over them.
- **Every function has one home** (decision 0114; the post *Where each function lives*). Ask in this order: the standard names it (narry); it is much slower written outside, even as a plain loop on `values`, measured, and has a caller (narry); it learns from a table of samples (scikit-learn's side, all clusters
  included); SciPy still wants it (SciPy's side). `examples/scikit_learn/` may use `examples/scipy/`, never the other way, and what both need goes down, not into a copy.
- **What a second example needs moves to a module the examples share**, at the second time and not the third: `expit` and `softmax` were
  written three times before `examples/scipy/special.nim`.
- **An example marks what can fail with `{.raises: ArrayError.}`**, as a user's program does, and includes nothing of `compat/` (decision 0094), and so does the test that calls it:
  on Nimony with `-d:narryStop`, `canFail` says nothing, and a procedure without a mark may not call one that has it.
- **A model that learns by products only multiplies its table** (`X ∙ w`, `r ∙ X`): it never fills, centres or copies it. Then a sparse table, or one that keeps only the positions of categories, can come in by changing
  types (the post *Are sparse tables worth it?*; decision 0118). There is no sparse backend: anything but a product would fill it.
- **In a generic procedure, `a[_, 0]` does not compile on Nim 2**: write `a[wholeAxis, 0]`. Do not call a type parameter `T` there, because `x.T` is then the type and not the transpose, and name with `mixin` what each type brings (`shape`, `∙`).
- An example has a test, `tests/test_<piece>.nim`, on the three targets; `tests/test_fits.nim` checks the files themselves.

## The benchmark

- The page *Benchmark* (`docs/benchmark.nim`) shows the last run of `tools/bench/run.py` on each machine, from `docs/data/bench/<label>.json`: narry on Nim 2,
  on Nimony and in JavaScript beside NumPy on one thread. `tools/bench/bench.nim` has the cases, `tools/bench/bench.py` the same in NumPy, under the
  same names and on the same numbers; the run stops when the two answers differ. It does not run in CI: numbers of shared machines move too much.
- **Every significant update of it is published with a devlog post of kind `performance`** (Pietro, 25 December 2026): the results, and why it is slower or faster and
  where, each reason with a measurement. The post keeps a copy of its run in its data folder, so its numbers stay when the page moves on.
- A pull request that makes a loop faster or slower runs `python3 tools/bench/run.py --label cloud` again on a quiet machine (half an hour, nothing else running) and commits the file. Compare the
  ratios with NumPy, which ran in the same half hour, and not the nanoseconds of two machines.
- **A machine is a label** (Pietro, 25 December 2026, after cicak's benchmark): `--label mac` writes a file of its own, and the page puts the machines side by side by their time beside NumPy's.
  The cloud's run is the one the page tells in detail. On a new machine run `--check` first (a minute). `--with arraymancer` times that backend too, with its threads only where the C compiler has OpenMP. A machine's name says what it is, never whose: the file has no host name.
- A new function of the standard that computes gets a case in both files; `docs/benchmark.nim` fails to build when a function
  of the coverage map is neither timed nor in its list of what is not.

## The API reference

- The page *Reference* (`docs/api.nim`) is made from the source by `tools/apidoc.nim` when the
  site is built: every exported name of every module under `src/`, its signature, its doc
  comment and its examples. Nothing in it is written by hand, so it cannot fall behind
  (decision 0017).
- **Every exported name has a doc comment** (`##`, in Markdown, under the declaration; a
  module's is at its top, and its first line says what the module is). Say what the name does
  and where it differs from NumPy or the standard.
- **Every exported proc, func, template, macro and iterator has a small example**: a ```nim
  fence in its doc comment, followed by a ```text fence with what it prints. The example is a
  few lines, starts from `import narry` (already there: do not write it) and ends with an
  `echo`. An example of a module the entry point leaves out starts with its `import` line
  (`import narry/draw`). For overloads, the first one carries the doc comment.
- `nim r tools/apidoc.nim --check` (in CI, on Nim 2) runs every example and fails when a name
  has no doc comment, a function has no example, an example does not print its ```text fence,
  or the coverage map says a function is `done` and no module exports it. Run it before
  pushing a change to `src/`. The examples show; the referee proves (the values are tested
  against NumPy on the three targets by difftest, not here).
- A line `# ---- name` in a module starts a section: the names under it are grouped under that
  heading on the page. Use the standard's section names where they fit.
- The rule on examples is a trial (Pietro: "adopt it now and see if we need to allow for
  exceptions later"). When it gets in the way, say so in the pull request: an exception is a
  new decision record, not a quiet skip.
- **The site serves the same to agents** (decision 0031): `llms.txt` at its root, a small map
  in Markdown; the Reference as Markdown and JSON, an index of one line per name and a file per
  module (`api/index.md`, `api/narry-functions.md`, and `.json` beside each); the coverage
  map as `coverage/index.md`. `docs/llms.nim` writes them when the site is built, from the
  source, `sitePages` (`docs/site.nim`), the posts, `reference/PIN` and the coverage map.
- **`llms.txt` is kept up to date as the library moves** (Pietro, 24 December 2026). Most of
  it follows by being rebuilt. What is written by hand is `lede` and `toKnow` in
  `docs/llms.nim`, the few things a user's agent must know first: a pull request that changes
  the public interface reads them and changes what is no longer true, in the same pull request.
  A new living page adds its line to `sitePages`, which gives it its card on the home page and
  its line in `llms.txt`.
- `nim r tools/agentfiles.nim` (in CI, after the pages are built) fails when a link of
  `llms.txt` or of a file it leads to leads nowhere, when a file for agents is longer than
  80,000 characters (an agent's fetch tool drops the end of a longer one: split it, a module by
  section), when a page is not in `llms.txt`, or when a page does not name `llms.txt` and its
  Markdown twin in its head (`usePage` does it; `markdown = "index.md"` names a twin).
- Something not meant for users is not exported, or lives in a module whose doc comment says
  it is internal. A module whose doc comment starts with `Internal:` is left out of the
  Reference and of the check. A name of it that a program may use is exported again by name
  by a module that is in, with its doc comment under that line (`export dispatch.Backend` in
  `backend.nim`): it is how a name that a macro writes is documented.

## The user guide

- The page *User guide* (`docs/guide.nim`, served at `guide/`) is where a user starts: a
  living page, kept up to date like the Reference. **A pull request that changes the public
  interface changes the guide in the same pull request**: its text, its examples, and the
  section *The syntax, and why* when a spelling changes (Pietro, 24 December 2026: the guide
  gives the reason for each choice of syntax, in his words where a decision record has them).
- Its examples are programs in `guide/`, one file per section, as a user would type them:
  `import narry`, then code. A line `# ---- name` starts an example; what comes before
  the first is shared by the file's examples. `guide/<file>.txt` holds what each prints. A
  file whose first line is `## whole program` is one example, compiled exactly as it is.
- `nim r tools/guide.nim` (in CI) runs every example on Nim, on JavaScript and on Nimony and
  fails when one does not print what its `.txt` says; `--target:nim` runs one target,
  `--update` rewrites the `.txt` files from Nim (read the diff before committing it). The
  page shows the code and the `.txt`, never runs an example itself, and fails to build when
  an example of `guide/` is not shown.
- The page carries the same examples compiled for a browser (`browserProgram` in
  `tools/guide.nim`), with a button that runs them where the reader is, and writes its twin
  in Markdown for agents, `guide/index.md`, the first link of `llms.txt`.
- An example prints only what is the same text on the three targets. An array and a `Scalar`
  are (`compat/floattext.nim` lays out the digits); a plain Nim float below 0.000001 or from
  1e17 on may be written another way on JavaScript (the page *Nim 2 and Nimony*); `exp` and
  `log` may differ in their last bit, so round what comes out of them
  (`round(x * 1000) / 1000`).
- `echo a` prints an array on Nimony too: `src/narry/compat/printing.nim` gives Nimony's
  `echo` a `write` for what the library hands back. A new type a user would print gets its
  `write` there.

## Writing for two compilers

- Run the tests the three ways before pushing: `nim r tests/all.nim`, `sh tools/nimonytest.sh`
  and `nim js -d:nodejs -r tests/all.nim` (needs Node, which only runs the tests: the target
  of the JavaScript is the browser). `nim r tools/guide.nim` runs the user guide's examples
  the same three ways. After a change to `backend.nim`, `dispatch.nim`, the concepts or the
  macro, run the tests also with the backend from outside: add
  `--path:tests/outside -d:narryBackends=tally,half` (on Nimony, in `NIMONY_FLAGS`, with the
  whole path).
- Nimony checks the body of a generic when it is declared; Nim 2 only when it is used. So an
  error can show on Nimony alone: fix the code, do not work around the compiler.
- What differs between the two compilers is on the page *Nim 2 and Nimony*
  (`docs/two_compilers.nim`, from `docs/data/two_compilers.json`). Read it before writing code
  for the library. A pull request that finds a new difference, or finds that one is gone, adds
  or changes its row there, with how it was checked and at which pin.
- The ones met most often: spell out every requirement of a concept (`proc \`+\`(a, b: Self):
  Self`; Nim 2 accepts `concept of` and ignores the parent's requirements); a generic that
  needs a default value asks for it in its concept; a name bound late in a generic is a `mixin`
  in Nim 2; `echo` is in `std/syncio` on Nimony, imported under `when defined(nimony)`; Nimony
  reads neither `config.nims` nor `nim.cfg`.
- Nimony's `macro` is not safe in a library at the pin (one file per macro, shared by the
  modules compiled at once): use a template plugin there, as `compat/syntax.nim` does. After
  a failure that looks impossible on Nimony, empty `nimcache/` and run again before believing it.
- Neither compiler names the missing requirement when a type does not satisfy a concept: test
  each concept with a small type of your own.
- **Write a fraction as `1.0/3.0`, never `1/3`**: on Nimony the second is a `float32`, also in a `float` variable,
  and nothing says so.
- For JavaScript (decision 0008): no raw pointers, `cast`, `copyMem` or C imports in the
  interface or the reference implementation, unless a `when defined(js)` branch does the same
  another way. JavaScript's only number is a 64-bit float: test 64-bit integers, unsigned
  wrap-around and 32-bit floats there on purpose.
- The library is a core that both compilers compile, plus compatibility modules for what one
  of the two lacks (decision 0006). What Nim or Nimony should have in its standard library is
  written here for now and moves upstream later; so is what is borrowed. `src/` has no package
  dependency yet: the first one is a new decision (Nimony's package manager is `pnak`).
- Compile switches (`when defined(...)`) are few, and appear only in the compatibility modules
  and in the backends, never in the array functions. A piece meant for upstream starts with a
  line saying where it should go (`## upstream: Nim, std/...`). A new switch adds its row to
  `docs/data/switches.json` (the page *Switches*) in the same pull request. Not every
  combination is tested: the page says which ones CI runs.
- Something fast that is borrowed (matrix multiplication) has one way in from C and another
  from JavaScript, behind a switch. Its plain version in Nim is always there and is the default;
  the test of the fast one computes the same thing both ways and compares.
- **The Nimony pin is kept fresh** (decision 0081; Pietro, 25 December 2026). It moves with every release, and
  when a phase opens. Nimony changes every day, and a difference that is gone is code we can remove. How:
  1. Build the newest commit beside the pinned one: clone Nimony into a folder and run `nim c -r src/hastur/hastur build all`
     there (about four minutes). Every tool here uses the one in `$NIMONY_HOME`.
  2. `NIMONY_HOME=<folder> nim r tools/differences.nim` asks both compilers every program of `reference/differences/` again
     (a minute) and prints the answers that changed. For each: its row in `docs/data/two_compilers.json`, the code that
     worked around it, then `--update` to write the new answer. A difference that is gone leaves with its program.
  3. Run what CI runs on Nimony with that `NIMONY_HOME`, and a benchmark on both. Empty `nimcache/` between two compilers.
  4. If something breaks and has no clean way around, take the newest commit that works, and say what broke in the post.
  5. Tell a thread that is measuring speed before merging. Change `NIMONY` and `NIMONY_DATE` in `reference/PIN`, and the commit in the setup
     script of the cloud environment, which Pietro approves.
- **A compatibility piece is checked too when the pin moves**: one that upstream now has is removed (it becomes an
  ambiguous call otherwise). A new difference gets its program in `reference/differences/` in the pull request that finds it.
- **What could go upstream is on the page *Upstream debt*** (decision 0082; `docs/data/upstream.json`), by the project it could go to. A pull request
  that works around another project where a change there would remove the workaround, or copies a piece from a sister project, adds an
  item; a file marked `## upstream:` must be in one, or the page does not build. When a pin moves, look at that
  project's items again: one that landed takes our copy with it. The page only tracks: what is sent is Pietro's choice.
- **What the Array API standard could have is on the same page** (Pietro, 26 December 2026), as a project of its own. A step that builds a piece of SciPy or
  scikit-learn, or a post, that needs a function the standard does not have adds an item there: what is missing, who needs it and how they get by
  (`needed`: look at `sklearn/utils/_array_api.py` and at what SciPy takes from array-api-extra), where the standard discusses it (`talk`: search its
  issues, the closed ones too, and say so when there is none), and what narry does. Something the standard left out on purpose is a `question`.
- A backend sits behind a C ABI: a static library by default, and a backend written in Nim can
  also be compiled from source with the program (decision 0003).

## Setup

- In a fresh checkout or sandbox, run `sh tools/setup.sh` first. It installs what is missing
  (Nim from GitHub nightlies, PCRE for the pages), clones the pages' dependencies (nimib, tabelline, nimaki,
  yammy and what they need) at the commits of `deps.lock` into `deps/` (not committed; `nim.cfg` puts them on the path) and builds the
  Nimony of `reference/PIN` into `~/.local/nimony` (about six minutes the first time). Safe to
  rerun. `--no-nimony` skips Nimony, when only the pages are needed.
- `nim r tests/all.nim` runs the tests on Nim, `sh tools/nimonytest.sh` on Nimony,
  `nim js -d:nodejs -r tests/all.nim` on JavaScript.
  `nim r docs/all.nim` builds every page. The HTML is not committed: CI builds it and deploys
  `docs/` to GitHub Pages from `main`.
- To change a dependency of the pages, change its commit in `deps.lock` (and `nim.cfg` for a new
  one), rerun the setup, build the pages. To move Nimony, change `NIMONY` and `NIMONY_DATE` in
  `reference/PIN`, in a pull request of its own.
- `uv run tools/reference.py`, `uv run tools/chains.py`, `uv run tools/orders.py`, `uv run tools/formulas.py`, `uv run tools/fits.py`, `uv run tools/decompositions.py` and `uv run tools/coverage.py` need uv, and pypi.org for NumPy.
  Only a step that adds cases or moves the pin runs them.
- Network: GitHub is enough (and pypi.org, for the two Python scripts). If a step needs another host, ask Pietro for it by its
  exact name (he wants to be asked every time: 24 December 2026), and carry on with the rest
  meanwhile. A source that stays unread is named in the post's sources.
- **When Pietro gives new sources** (a host he allows, a paper, a link), rewrite the post as
  if they had been read from the start: fold what they add or correct into the text. No note
  in the post about what was blocked, allowed or read later (Pietro, 24 December 2026). This
  is the one case where a dated post is rewritten.

## Layout

```
src/narry.nim           the entry point
src/narry/              the library; version.nim has the version
  dtypes.nim            the dtypes and their promotion
  values.nim            Values: an array's numbers outside any backend
  scalars.nim           Scalar: one number and its dtype
  shapes.nim            broadcasting, strides, Python's slices: the arithmetic of views
  reshaping.nim         NumPy's rule for a reshape without a copy (ported)
  ops.nim               the elementwise operations, as two enums
  concepts.nim          what a backend's array must have: Stored, Elementwise, Indexed, Viewed, Shaped, Reduced, Arranged, Multiplied, Masked
  defaults.nim          which dtypes a backend holds, and what becomes of one nobody named
  backend.nim           every request to a backend under its name, documented; exports Backend and Array
  dispatch.nim          what a macro writes from the list of backends: Backend, Array, a branch per backend
  backends/             cpu.nim (the reference implementation; its loops in cpu/, a file per family), linked.nim (the same names, from the library), tape.nim (records, then runs on cpu.nim), arraymancer.nim (Arraymancer's tensors, for a program that asks), gpu.nim (arrays in a GPU's memory, for a program that asks; gpu/ has its kernels and the C over WebGPU)
  kernels.nim           each operation on one number, with NumPy's answers
  plain.nim             the cheapest operations and the sum in pairs, over plain rows, at a dtype's own width
  complexkernels.nim    the same for complex numbers (ported)
  complexnumbers.nim    one complex number in a program: `1 + 2'j`, its arithmetic, its text
  functions.nim         the functions of the standard, written once
  linalg.nim            the linalg extension's sums and products: outer, cross, trace, matrixPower, the norms
  decompositions.nim    qr, eigh, svd, cholesky, the values alone, pinv and matrixRank, solve, inv, det and slogdet: plain Nim, for every backend
  factors.nim           the solvers under them, on one table (ported in part from LAPACK)
  fourier.nim           the fft extension: plain Nim, for every backend
  waves.nim             the transforms under it, on rows of floats: the passes, the chirp, the folding of a real signal
  schur.nim             the solver of eig: a balanced table, an almost triangular one, the QR walk, the vectors of a triangle
  systems.nim           systems of equations by halves: elimination with pivoting, triangles, Cholesky
  limits.nim            the limits of a dtype, resultType with arrays and numbers, the standard's inspection
  operators.nim         the operators: a function under another name, a number on either side, in place
  withnumbers.nim       the functions of two arrays with a number in place of one
  beside.nim            what a number becomes beside an array, for the two above
  brackets.nim          indexing with brackets, as Nim writes it, with masks and positions: read and written
  random.nim            random numbers: NumPy's RandomState, the same draws from the same seed (ported)
  oneloop.nim           oneLoop(): one loop for a whole formula, on Nimony, for a module that asks (not imported by the entry point)
  draw.nim              draw and drawText: an array as SVG or as text (not imported by the entry point)
  compat/               what differs by compiler or target: failing.nim, single.nim, syntax.nim, printing.nim, floattext.nim,
                        maths.nim (expm1, log1p, a power as C says it), backends.nim (the macro declareBackends; its body is backendsbody.nim),
                        inplace.nim (`+=` and the others), leftside.nim (how a macro reads the left side of a write),
                        rows.nim (a row of numbers a loop walks without checks, and new memory), numbers.nim (what holds a buffer's numbers, or borrows them), cpubackend.nim (the CPU backend, from source or from the library), handing.nim (a result handed on without a copy), owners.nim (who else holds a reference), onepass.nim (what the loops of oneLoop() call), wrapping.nim (integers that wrap around)
  capi.nim, narry.h     the CPU backend for C: the functions, and what each does
  compat/lastnames.nim   Nimony only: overloads nobody can call, so that a list in brackets stands beside a named argument
  compat/plugins/       Nimony's plugins: index.nim and placed.nim for syntax.nim, update.nim for inplace.nim, leftside.nim, joined.nim for oneloop.nim
narry.nimble            the package, for Nim 2; CHANGELOG.md the releases
tests/                  tests; tests/all.nim runs them all: Nim, Nimony, JavaScript
tests/test_withnumbers.nim  a number in every function of two arrays, on every backend
tests/test_copies.nim   on JavaScript: no operation copies the numbers it has just made
tests/test_short_rows.nim  the largest, smallest and sum of rows of 1 to 40 numbers, against one number at a time
tests/test_triangles.nim  solveTriangular and choSolve beside SciPy's cases and the plain version, on every backend
tests/test_systems.nim  solve, inv, det, slogdet and cholesky on the hard tables, on every backend
tests/test_factors.nim  the decompositions of the library on the hard tables, on every backend
tests/test_fourier.nim   the transforms: the definition, the way back, every length to 130, stacks, what fails
tests/test_nan.nim      one NaN in every place where a loop could lose it, on every backend
tests/test_identities.nim  what holds whatever the numbers are, on random arrays of any size
tests/test_wide.nim     the product in blocks gives the bits of the plain loops, at each width of register the processor has
tests/test_float32.nim  every elementwise function in float32, on every backend, within the limits of decision 0117
tests/arraymancer/      the module that lists the Arraymancer backend, and its own test
tests/gpu/              the module that lists the GPU backend, and its own test: when it waits, what becomes of its memory
tests/library/          a C program that uses the library, and checked.nim, the same for lengi
tests/outside/          two backends that live outside src/ (tally.nim; half.nim, with no number of 64 bits) and the module that lists them
tests/test_half_the_digits.nim  float32 in, float32 out in the examples; the default dtypes of each backend
reference/PIN           what narry is measured against
reference/values/       NumPy's values, a Nim module per function (written by tools/reference.py)
reference/chains.nim    NumPy's strides and sharing on chains of views (written by tools/chains.py)
reference/orders.nim    the order NumPy's answers lie in memory (written by tools/orders.py)
reference/formulas.nim  NumPy's values for the formulas (written by tools/formulas.py)
reference/scikit_learn/ scikit-learn's answers, a module per piece (written by tools/fits.py)
reference/scipy/        SciPy's answers, the same way
reference/decompositions/ tables that break a solver, with one right answer each (written by tools/decompositions.py)
reference/differences/  where Nim 2 and Nimony differ: a small program each, with what both compilers answered
examples/               programs written with narry, a folder per library they follow: scipy/elementwise.nim (roots and minima), scipy/optimize.nim, scipy/special.nim, scipy/linalg.nim (triangles, a Cholesky factor, least squares), scikit_learn/logistic_regression.nim, scikit_learn/pca.nim, scikit_learn/linear_regression.nim
formulas/               real formulas: formulas.nim (in narry), formulas.json (in NumPy, written by tools/formulas.py)
guide/                  the examples of the user guide: a program per section, and what each example prints (.txt)
tools/                  setup.sh, nimonytest.sh, onelooptest.sh, links.nim, drift.nim, sync_review.sh
  reference.py          asks NumPy and writes reference/values/ (uv)
  reference_complex.py  the cases of complex numbers, run by reference.py in a process of its own
  chains.py             asks NumPy and writes reference/chains.nim (uv)
  orders.py             asks NumPy and writes reference/orders.nim (uv)
  formulas.py           the formulas in NumPy: asks for their values, writes reference/formulas.nim and formulas/formulas.json (uv)
  fits.py               asks scikit-learn and SciPy for whole programs, writes reference/scikit_learn/ and reference/scipy/ (uv)
  library.nim           builds the static library; checks that narry.h agrees with it
  librarytest.sh        uses the library from C, Nim and Nimony
  lengi.sh              runs the tests under lengi, which looks for errors of memory
  decompositions.py     asks NumPy for the decompositions of hard tables, writes reference/decompositions/ (uv)
  decompositions.nim    judges a decomposition by what it must satisfy, on the three targets
  referee.nim           reads the values and compares, on the three targets
  judge32.nim           what a right float32 is: the numbers to ask, the distance, the limit of each function
  difftest.nim          the comparison, with its self test
  differences.nim       asks both compilers the programs of reference/differences/ again, and says what changed
  conformance.nim       the referee's cases on every backend, and the promotion table
  coverage.py           writes docs/data/coverage.json from the standard's stubs (uv)
  installcheck.nim      installs the package with nimble and runs the referee on the installed copy, on the three targets
  bench/                the benchmark: bench.nim (the cases), bench.py (the same in NumPy), run.py (builds, runs, writes docs/data/bench/<label>.json)
  apidoc.nim            the API as data, from the source; --check keeps the Reference honest
  arraymancer.sh        nim with the Arraymancer backend: fetches Arraymancer, gives the flags
  gpu.sh                nim with the GPU backend: fetches wgpu-native, gives the flags
  guide.nim             runs the examples of guide/ on the three targets; the same examples as a program for a browser
  agentfiles.nim        checks llms.txt and the files it leads to: links, length, every page named
  humandecisions.nim    reads the human decisions with yammy; --check checks every entry
docs/                   the site: every page is a nimib notebook, built by Nim 2
  all.nim               builds every page in one program; a new page adds its import here, a post nothing
  theme.nim             the look: fonts, colours, every CSS rule
  blocks.nim            the blocks of the pages, the pin, and usePage / usePost
  site.nim              the data the living pages share; sitePages, the list of the living pages
  llms.nim              writes llms.txt, the Reference in Markdown and JSON, the coverage map in Markdown
  review.nim            the review mode (tabelline's, changed here), assets/review.js
  assets/katex/         KaTeX, for nbMath: its VERSION says where it comes from
  data/roadmap.json     the roadmap
  data/coverage.json    every function of the standard and its status; coverage.nim is its page
  decisions/NNNN-*.md   the decision records; decisions.nim is their page
  guide.nim             the page User guide: where a user starts; shows the examples of guide/
  benchmark.nim         the page Benchmark: narry beside NumPy, the last run of tools/bench/run.py on each machine
  benchmarks.nim        reads a run of the benchmark and draws it, for the page and for the posts
  api.nim               the page Reference: every exported name, its doc comment and examples
  human_decisions.nim   the page Human decisions: what Pietro decided, from data/human_decisions/
  data/human_decisions/ his decisions, in YAML: classes.yaml, and a file per step that recorded some
  side_quests.nim       the page Side quests: guidelines, and the planned ones
  two_compilers.nim     the page Nim 2 and Nimony: what differs, as we find it
  upstream.nim          the page Upstream debt: what could move to another project, from data/upstream.json
  switches.nim          the page Switches: the compile switches the library reads
  backends.nim          the page Backends: the ones there are, what each can do, how a program adds one
  devlog/<slug>.nim     a post; devlog/data/<slug>/ its data and images
```

## Decisions

- Read the decision records (`docs/decisions/`, the page *Decisions*) before choosing anything
  a later session could choose differently. A new choice of that kind is a new record
  (`docs/decisions/NNNN-slug.md`: front matter with title, domain, status, date; then Context,
  Decision, Consequences). A proposed one also has `touches` (`what a user types`, `what stays inside`
  or `how we work`) and `look`: the one thing Pietro should look at, and the other way it could have
  gone. The page lists the proposed records with them, under *Waiting for Pietro*. The page groups records by domain (the list is in
  `docs/decisions.nim`). A record is `accepted` only when Pietro decided it in his own words,
  `proposed` until then; once on `main` it is not rewritten, a new one supersedes it.
- **Examples need few records.** A choice about a program of `examples/` gets a record only when the next example has to follow it, with the domain *The examples*, the last section of the page.
  What concerns one example is said in its post. Such a choice does not wait for Pietro: the thread makes it, and he can reverse it (he asked on 25 December 2026 whether to skip these or set them apart).
- When Pietro decides something in a chat, the thread that hears it writes the record in its
  next pull request.
- **A hard decision is made with a decision quiz** (decision 0013): one that is costly to
  reverse, such as the public interface, a dependency or what the reference is. A round gives
  Pietro one fact with enough context to judge it without having read the code, then asks what
  follows from it, one question at a time; at most three rounds; at least one fact cuts
  against the thread's own view; the recommendation comes only after his answers; his answers
  go in the record in his words. Anything else gets a recommendation and a plain question.

- **The human decisions are recorded too** (decision 0044): when Pietro decides, reverses or sends back something, the thread that hears it adds an entry in its
  next pull request, in a file of its own, `docs/data/human_decisions/<yyyy-mm-dd>-<step id>.yaml`.
  A decision taken in the project's chat is recorded by the thread it affects, or else by the one
  that keeps the roadmap. An entry is short: `at` (UTC), `phase`, `about`, `context`, `decision`
  (a summary, not his words), `kind` and `weight`, and when they apply `toward`, `asked`,
  `reverses`, `corrects`, `record`, `source`. `about`, `kind`, `weight` and `toward` are enums of
  `tools/humandecisions.nim`: a word that is not there fails the check, which lists the ones there
  are. `classes.yaml` in that folder says what each means. A new subject is added in both places,
  when none fits. Accepting the recommended option is an entry of weight `ok`; a choice the agents make
  because he handed it to them is `handed`, never `own` or `chose`. Nothing personal goes in it.
  `nim r tools/humandecisions.nim --check` (in CI) checks the entries, and the page *Human
  decisions* shows them.

## A devlog post

- One notebook, `docs/devlog/<slug>.nim` (snake_case; `a_stage_for_an_array.nim` is served at
  `devlog/a-stage-for-an-array/`). `docs/all.nim` finds it: a post adds no line there.
- Its first line is `## devlog: 26 Dec 2026 17:45 side.17 | Title | One-sentence lede.`: the day, the hour
  (UTC; it only orders the posts of a day, and no page shows it) and the post's number (decision 0098).
- **A post's number is a code and a number**: `research`, `plan`, `build`, `tool` (kind `tooling`), `perf` (kind
  `performance`), `side` or `release`, then the next free number of that code, also counting the open pull requests.
  **A number never changes**, not even when the post changes kind, and a gap is fine. The full reference is
  `side.17 · 26 Dec 2026`; the address of a post has no number in it, and `devlog/#side.17` leads to its card. The posts of
  the first three days have a letter in place of the hour. A post begun with a letter alone still builds if it is dated
  25 December 2026 or before, and gets its number in the next pull request that touches it. Two posts with one number fail the
  build.
- Its second line is `## kind: research` (or `plan`, `build`, `tooling`, `performance` for one that is mainly about speed, `side` for a
  side quest). The kind is all a post has to say: the devlog list, the home page and the post
  itself show it as a tag with its word and its colour (`kindTag`, `nbPostCard`), and the
  roadmap does the same for a step.
- After `nbInit`, call `nb.usePost()`: it sets the output file, the look, the title, the
  contents and the review mode. Then Markdown and blocks, then `nbSave`.

```nim
## devlog: 23 Dec 2026 17:45 build.7 | Broadcasting, explained | How two shapes become one.
## kind: build
import nimib
import ../blocks

nbInit
nb.usePost()

nbText: """
## First section
Markdown here.
"""

nbSave
```

- A post tells one step as it happened. It is dated and not rewritten afterwards; typos, links
  and small corrections are fine. What must stay true goes in a living page or in this file.
- **A dated post reads its numbers, and quotes the code of `src/`, from its own data folder**: copy them there on the day. A post that reads the coverage map or a procedure of the library stops building, or says something untrue, when they
  change. Only what must stay true, such as a proof, runs on the library of today.
- **When Pietro answers a question a post asks** (an `nkQuestion` note), the post records the
  answer in that note: **Pietro's answer**, the date, what he chose, and a link to where it is
  carried out.
- **A post ends with everything else it was built with** (Pietro, 24 December 2026, after
  yammy's docs): the fold *Everything else this page was built with*, above the notebook's own
  source in the footer, shows every file of the post's data folder
  (`docs/devlog/data/<the notebook's name>/`), whole, read when the page is built. `usePost`
  does it: a post only has to keep there what it used (data, the script that wrote the data,
  code, what a tool printed). A file says what it is in its first comment (`##` in Nim, `#` in a
  script, `//` in JavaScript, `"about"` in JSON), which the fold shows. For a file that lives elsewhere, such as a
  tool in `tools/`, the post calls `nb.builtWith("tools/reference.py")` after `nb.usePost()`
  (a second argument says what the file is; a folder adds every file in it).
- **An interesting picture says how it was made** (Pietro, 25 December 2026). Right under it goes
  `nbHowMade`, the fold *How this picture was made*: the steps in words, the code that made what
  the picture shows and the code that drew it, and the references (where the idea, the algorithm
  or the data come from). `codeOf("pictures.nim", "slicesPicture")` takes the code from the
  file that ran, so nothing is copied by hand; `codeOf("", "run")` takes it from the notebook. One
  fold serves pictures made the same way, under the last of them. It is for pictures and
  interactive figures; `nbFigure` shows its code already, `nbMermaid` its text, and a plain bar or line
  chart of timings needs none (the post says how they were measured). The fold *Everything else
  this page was built with* does not replace it. *Fortran 90, the array language in plain sight* has an example.
- Lead with the findings. Readable on a phone in ten to fifteen minutes; long listings and raw
  data go in `nbFold`. End with `## What this changes for narry` (in a side quest, `## What
  this taught narry`) and `## Sources`.
- Explain each concept from scratch, with a small example that runs on the page. The words of the subject too
  (an eigenvalue, balancing, LAPACK). A post about a mistake opens with the right answer beside the wrong one (Pietro, 26 December 2026).
- **A post that shows a piece of `src/` keeps its own copy** in its data folder (`tape_that_day.nim`), and does not read it from the source when it is built: the source moves on, and a post had been showing a whole file
  in place of six lines since the line it stopped at was gone.
- A post about code shows the code: what is small in full, copied from the source, and for
  each piece why it exists and why it is built that way. A design cannot be judged from a
  description of it (Pietro's review of *One array, two backends*).
- Nim code that can run, runs (`nbCode`), so the page proves itself. Numbers in the text come
  from code or a data file, not typed by hand. A float with no decimals is `{wholeNumber(x)}` (`docs/blocks.nim`): Nim's `{x:.0f}` writes `6.`, with its point. Code in other languages is a fence with its
  language (`python`, `c`, `sh`, `json`), highlighted at build time.
- Say what was checked and what was not. A claim about a project or a person links its source.
  If a source could not be read, say so.

## Pages

- **Blocks, not HTML.** A page is Markdown in `nbText`, nimib's blocks, tabelline's `nbTable`
  and the blocks of `docs/blocks.nim`: `nbTitle`, `nbToc`, `nbNote(text, kind, title)`,
  `nbCards`/`nbCard`, `nbFold`, `nbHumanDecisions`, `nbSvg`, `nbArray`, `nbFigure`, `nbMermaid`, `nbPipeline`, `nbPhases`, `status`,
  `nbMath(latex, caption)` for a formula on a line of its own (KaTeX from `docs/assets/katex/`, never nimib's `useLatex`, which takes it from another site), and
  `nbInteractive` with `nbAppScript` for a figure that answers when pressed: its code is Nim,
  compiled with `nim js` when the page is built and inlined, never JavaScript written by hand. No HTML tags in `nbText`, no CSS
  and no colours in a page. What is needed a second time becomes a block in `docs/blocks.nim`,
  and its CSS goes in `docs/theme.nim`, from the tokens. `nbRawHtml` is a last resort, with a
  comment saying why.
- Notes have kinds: `nkReference` for what the standard says or NumPy does (primary colour),
  `nkNim` for how narry does it in Nim and Nimony (secondary), `nkDone` for what was
  verified, `nkWarning`, `nkQuestion` for what is open (for Pietro or a later step), `nkInfo`,
  `nkPlain`.
- Tables and diagrams matter when writing for people: use them where a paragraph would
  struggle. Tables: a Markdown table for a few rows of text; tabelline (`tabella(rows): ...`
  with `optCssTheme()`, then `nbTable t`) for data. Diagrams: `nbMermaid(text, caption)`, Mermaid
  text drawn by [nimaki](https://github.com/pietroppeter/nimaki) when the page is built, in
  the colours of the look, with its text folded under it; `nbFigure` (or `nbArray(a, caption)`) for a
  narry array, drawn by the library; `nbSvg(svgText, caption)` for a drawing the page
  makes itself.
- The look is Tessere, the tiles of a mosaic (`docs/theme.nim`; decision 0010), in two modes,
  light and dark, from six colour tokens per mode: paper (marble), ink (basalt), primary
  (porphyry purple: the reference, and what is being built now), secondary (blue glass:
  narry, Nim, links), warning (gold leaf, never text), success (malachite: done). Corners
  and dots are square. A photograph takes its greys from `--photo-dark` and `--photo-light`,
  the same in both modes, so that light stays light. Check a new block in both modes and at
  390px wide.
- The post *The look, iterated* shows the four looks Tessere was chosen among, from its own
  data (`docs/devlog/data/the_look_iterated/looks.json`), with the blocks `nbLooks`,
  `nbLookSpecimen` and `nbFontSample`; the typefaces of the other three (`postFaces` in
  `docs/theme.nim`) are kept for that page only.
- Every page has a table of contents when it has sections (`nbToc`; `usePost` adds it).
- **The sections of every page are numbered** (Pietro, 26 December 2026: "They should be everywhere"): 2 for a `##` heading, 2.1 for a `###` under it, in the contents
  and at the heading, after its three tiles, so a reader can say *side.19, section 2.1* or *Roadmap, section 3*. `usePage` does it when the page is built: never type a number in
  a heading. The anchors do not change (`#the-memory`). On a living page a number moves when a section is added: link the anchor, and say the number.
- **The figures of every page are numbered too**, straight through the page: *Figure 3*, before the caption, with the anchor `#figure-3`,
  so a reader can say *side.19, figure 3*. Every drawing counts (`nbSvg`, `nbFigure`, `nbArray`, `nbMermaid`) and every
  interactive figure (`nbInteractive`); a table and a formula do not. A new block that shows a figure takes its number from `nb.nextFigure`.
- Every page shows its own notebook, folded in the footer, and the pin: `usePage` does it.
- No remote assets: fonts, scripts and styles are in `docs/assets/`. `-d:singleFile` inlines
  them, for a page that must work alone.
- A living page (home, user guide, roadmap, coverage map, benchmark, reference, backends, side quests, Nim 2 and Nimony, upstream debt, switches, decisions, human decisions, this one)
  is kept up to date and reads its data from `docs/data/`. A new living page gets a line in `sitePages` (`docs/site.nim`): its card on the home page and its line in `llms.txt`, in the group of the question a reader brings: *Use it*, *Follow the work* or *How it is made*.
- Every link leads somewhere. Pages are served as `<name>/index.html`, so a post links the
  roadmap as `../../roadmap/` and another post as `../<slug>/`. After building the pages,
  `nim r tools/links.nim` checks every link inside the site (files and `#anchors`) and to files
  of this repository; `nim r -d:ssl tools/links.nim --external` asks other sites too (404 and
  410 fail). CI runs the first on every run and the second once a week.
- `nim r tools/drift.nim --fail --allow:docs/theme.nim --allow:docs/blocks.nim
  --allow:docs/review.nim docs/` (in CI) fails when a page holds HTML, a style, a script or a
  hex colour.

## Review mode

- Every page has it (`usePage`, `usePost`): *Page revision N · edited D* under the lede,
  and **✎ Review** beside it. The revision is the number of commits that changed the page's source,
  so CI checks out the whole history. Say *page revision* wherever a reader sees it: *version* is
  the library's (Pietro, 25 December 2026).
- A page can name the library beside it, *Written for narry 0.1.0*:
  `usePage(library = "narry " & narryVersion)`. Without it, nothing is shown.
- Pietro selects text, comments, and exports the comments as Markdown with a YAML block
  (`format: nimib-review/5`). When such an export is pasted in a chat, follow the skill
  `.claude/skills/nimib-review/`.
- `docs/review.nim` and `docs/assets/review.js` come from tabelline (`docs/assets/REVIEW_VERSION`
  has the commit) with two changes made here: the words *page revision* with the library's name, and the numbers of the section and of the figure
  in an export (`In “The memory” (#the-memory), section 2.1, figure 3`).
  Make other changes in tabelline, then `sh tools/sync_review.sh`, which stops, and copies
  nothing, while tabelline's copy lacks them. A single review mode in nimib is planned to replace
  the copies.
- The export's `version:` field and the keys of the comments stored in a browser
  (`nimib-review:<page>@v<N>`) keep the older word: the skill reads the first, and a new key would
  lose the comments a reader has not exported yet.

## Tone and privacy

- This is built in public. Professional, playful, kind to every project and person named;
  credit sources and people for their work. narry stands on Arraymancer, NumPy and the Array
  API standard: never frame it as competing with them.
- The site says in its footer that the project is independent. Do not use other projects' logos.
- narry's emoji is the snowflake, ❄️ (Pietro, 25 December 2026): it is the pages' icon in a browser's tab, and it
  stands before the name in the README's title and in the home page's. The mark beside the name stays the four tiles.
- Nothing personal about Pietro goes in the repository or on the site, beyond his being the
  author and reviewer.

## Handing work to Pietro

- He reviews mostly on his phone. A reply that delivers a page links it rendered (the GitHub Pages
  URL after merge; before, a published preview), and links the pull request.
- A visual change comes with a phone-width screenshot.
- A change to CI comes with what it costs on every run (measured) and what it catches.
