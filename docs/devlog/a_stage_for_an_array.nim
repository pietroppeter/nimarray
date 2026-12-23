## devlog: 23 Dec 2026 A | A stage for an array | Where nimarray starts: two compilers checked on every change, the shape borrowed from nimaki, and a look called Abaco.
## kind: tooling
import std/[strutils, strformat, json, os]
import nimib
import ../blocks, ../site

nbInit
nb.usePost()

let roadmap = loadRoadmap()
let measured = parseFile(docsDir / "devlog" / "data" / "a_stage_for_an_array" / "measured.json")
let buildSeconds = measured["nimony_build_seconds"].getInt
var steps = 0
for p in roadmap: steps += p.steps.len

nbText: &"""
Pietro wants to know how much of SciPy and scikit-learn can be written in Nim. Both stand on an
array, so the experiment starts there: one array library that compiles on Nim 2.4 and on
[Nimony](https://github.com/nim-lang/nimony), the new Nim compiler. It will take many steps and
many sessions, reviewed from a phone. Before the first array, the work needs a place to happen.
This post is about that place.

## The findings, first

- **Both compilers run the tests from the first commit.** A small program in the style the
  library will be written in (a concept, a generic over it, a type that satisfies it) compiles
  and runs on Nim {pin.nim} and on Nimony at `{pin.shortNimony}`. CI runs it on both for every
  change.
- **The pin is one file**, `reference/PIN`: the version of the Array API standard, of NumPy, of
  Nim, and the commit of Nimony. Every page shows it in its footer.
- **The shape is nimaki's**, Pietro's port of a diagram renderer: working rules for agents, a
  setup script, pages built by CI, a devlog, decision records, a roadmap with owners, the review
  mode. Almost everything was copied and renamed.
- **Three things are new**: a second compiler in the setup and in CI, a reference made of a
  standard and a library instead of one program, and a look called Abaco.
- **Nimony takes about {buildSeconds div 60} minutes to build** from source on {measured["cores"].getInt} cores.
  CI keeps the built compiler in a cache, so only a new pin pays for it.

## Operetta, and which parts were picked

Pietro's projects made with an AI agent share a way of working that he sketched and named
*Operetta*, in the second part of
[A month of building with Claude](https://pietroppeter.github.io/claude-artifacts/a-month-with-claude/).
It is a list of parts, not a tool: a project picks the ones it needs, and adds more when a sign
shows that it is time. It has no repository of its own yet, so the parts were taken from
[nimaki](https://github.com/pietroppeter/nimaki), the newest project that has them all
([decision 0005](../../decisions/#0005-the-setup-is-nimaki-s-taken-part-by-part)).

| Part | From nimaki | What changed for nimarray |
| --- | --- | --- |
| `AGENTS.md`, also a page | the rules, nearly as they were | a section on writing for two compilers; no port map |
| `tools/setup.sh` | Nim nightly, PCRE, `deps.lock` | builds the pinned Nimony; Nim 2.4 instead of 2.2 |
| `reference/PIN` | Pele's version and commit | the standard, NumPy, Nim and Nimony |
| Pages built by CI | `docs/all.nim`, links and drift checks | a job per compiler for the tests |
| Devlog with letters | unchanged | the kind `port` is `build` |
| Roadmap with owners | unchanged | |
| Decision records | the format | seven new records |
| Blocks and theme | the blocks | a new look; the diagram blocks left out |
| Review mode | tabelline's, unchanged | |

Left for later, each when its sign shows: a referee and a coverage map (the next step),
benchmarks (with the first backend), a Python package, skills.
"""

nbNote """
nanuq and tabelline, two other libraries of Pietro's, write every behaviour as an OpenSpec
requirement with an example that runs. Pietro chose not to start with OpenSpec here: the Array
API standard already says what most functions must do
([decision 0004](../../decisions/#0004-the-array-api-standard-says-what-exists-numpy-says-the-values-no-openspec-for-now)).
""", nkInfo, "Why no specs of our own"

nbText: """
## The pin

A library measured against moving things needs fixed versions to be right about. The pin is one
small file that the setup script, CI and the footer of every page read:
"""

nbCode:
  for line in readFile(repoDir / "reference" / "PIN").splitLines:
    if line.len > 0 and not line.startsWith("#"): echo line

nbText: &"""
The standard says which functions an array library has: their names, arguments and rules. NumPy
says which values they return, because NumPy's values are what SciPy and scikit-learn's own tests
expect. The Nimony commit is the one an earlier experiment used, and it was still the newest on
the day of this post.

## Two compilers

Nim has two compilers today. Nim 2 is the one everybody uses. Nimony is a new implementation,
still changing every day, with its own standard library. A library written for Nim 2 alone would
be rewritten soon, so nimarray is written for both from the first line
([decision 0002](../../decisions/#0002-one-library-for-nim-2-4-and-nimony-generic-over-concepts)).

This is the test that keeps that true. A *concept* says what a type must be able to do: here,
be added to itself. A *generic* proc works for every type that satisfies the concept:
"""

nbText: "```nim\n" & readFile(repoDir / "tests" / "test_two_compilers.nim").strip & "\n```"

nbText: """
The page is built by Nim 2, so it cannot run Nimony here. CI does, with these two commands:

```sh
nim r tests/all.nim       # on Nim
sh tools/nimonytest.sh    # on Nimony
```
"""

nbNote """
Writing this small stage already found two differences. `echo` lives in `std/syncio` on Nimony
and in `system` on Nim 2. And Nimony reads neither `config.nims` nor `nim.cfg`, and rejects the
pragma `{.warning[UnusedImport]: off.}` with *unsupported pragma*: so paths go on its command
line, and warnings are switched off for Nim 2 in a `config.nims`. Both are now in
[the rules](../../agents/#writing-for-two-compilers), where the list will grow.
""", nkNim, "What differed already"

nbNote &"""
Checked on 23 December 2026: the tests pass on Nim {measured["nim"].getStr} and on Nimony
{measured["nimony_version"].getStr} at the pinned commit, in the sandbox where this was written.
The handoff measured Nim 2.4.2; this stage uses {pin.nim}, the version installed here. Not
checked: macOS and Windows, and Nim's own `devel` branch.
""", nkDone, "What was checked"

nbText: &"""
## The roadmap

The roadmap has {steps} steps in {roadmap.len} phases. Each bead is a step:
"""

nbPipeline roadmap.pipeline("../../roadmap/")

nbText: """
Phase 0 is this stage, a referee that compares nimarray's values with NumPy's, the explainer
that started the idea, an article that iterates on the look, and three pieces of research
Pietro asked for: the state of arrays and tensors in Nim and the people behind them, the Array
API standard and its history, and how other languages do arrays. Phase 1 is the first step of the plan Pietro brought from the
project where the experiment began: concepts, a CPU backend, about thirty functions, NumPy's
random numbers bit for bit, and the backend as a static library. A thread claims a step by
writing its name as the step's owner before it starts. The [roadmap](../../roadmap/) has the
detail.

Beside the phases there are [side quests](../../side-quests/): now and then a thread uses what
is built for something playful, or looks into the history of arrays. They have a page of their
own, with guidelines and a list of the planned ones that will change as the work goes.

## Abaco, the look

Every project of Pietro's has a look of its own. This one is called **Abaco**, abacus in
Italian: beads on rods in a wooden frame, the oldest array there is. A rod is an axis and a bead
is an element.

- Paper is boxwood and ink is walnut.
- Red lacquer is the reference: what the standard says and what NumPy does, and the step being
  built now.
- Indigo is nimarray: Nim, Nimony, links.
- Brass warns, and jade says done.

Three beads on a rod mark a heading, a rod with beads is a rule, and a step of the roadmap is a
bead. The button at the top switches between light and dark. The fonts are the ones nimaki
uses; only the colours and the marks are new.
"""

nbNote """
The look was made in one sitting, without Pietro. Is Abaco the right name and the right
palette, or should nimarray look like something else? The step `look` of the roadmap is an
article that tries variations side by side, to choose from.
""", nkQuestion, "For Pietro"

nbText: """
## What this changes for nimarray

- Every later step has a place: a branch, a post, a row of the roadmap, and tests on two
  compilers.
- The next step is the referee: NumPy's values in files, a tool that compares them on both
  compilers, and a coverage map of the standard's functions.
- One decision is still open. [Decision 0007](../../decisions/#0007-a-thread-merges-its-own-pull-request-when-ci-is-green-releases-wait-for-pietro)
  proposes that a thread merges its own pull request when CI is green; until Pietro accepts it,
  he merges.

## Sources

- [A month of building with Claude](https://pietroppeter.github.io/claude-artifacts/a-month-with-claude/),
  part two: Operetta, a first sketch.
- nimaki's first post, [A stage for a port](https://pietroppeter.github.io/nimaki/devlog/a-stage-for-a-port/),
  and its [repository](https://github.com/pietroppeter/nimaki), where the parts come from.
- The [Array API standard](https://data-apis.org/array-api/latest/) and [NumPy](https://numpy.org).
- [Nimony](https://github.com/nim-lang/nimony), whose README says how to build it.
- [An array for scientific Nim](https://pietroppeter.github.io/claude-artifacts/nim-array-api/),
  the page where the idea was first worked out.
"""

nbSave
