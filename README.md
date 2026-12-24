# nimarray

A generic array interface for [Nim](https://nim-lang.org) and a reference implementation. One
source compiles on Nim 2.4 and on [Nimony](https://github.com/nim-lang/nimony), the new Nim
compiler.

**There is no array yet.** The repository holds the stage (the working rules, the checks on two
compilers, the site) and the referee: NumPy's values in files, and the program that compares. The [roadmap](https://pietroppeter.github.io/nimarray/roadmap/) says
what comes next.

nimarray is the first step of an experiment: how much of SciPy and scikit-learn can be written
in Nim. It follows the [Array API standard](https://data-apis.org/array-api/latest/) for which
functions exist and NumPy for the values they return (`reference/PIN` has the versions).

## The site

<https://pietroppeter.github.io/nimarray/>

- [Roadmap](https://pietroppeter.github.io/nimarray/roadmap/): the steps, and where each stands.
- [Coverage map](https://pietroppeter.github.io/nimarray/coverage/): every function of the standard, and where nimarray stands on it.
- [Side quests](https://pietroppeter.github.io/nimarray/side-quests/): playful and historical detours, and their guidelines.
- [Nim 2 and Nimony](https://pietroppeter.github.io/nimarray/two-compilers/): what differs between the two compilers, as we find it.
- [Reference](https://pietroppeter.github.io/nimarray/api/): every exported name, with a small example; made from the source.
- [Switches](https://pietroppeter.github.io/nimarray/switches/): the compile switches, and what is tested.
- [Decisions](https://pietroppeter.github.io/nimarray/decisions/): every choice, short and dated.
- [Devlog](https://pietroppeter.github.io/nimarray/devlog/): every step, explained.
  - [A stage for an array](https://pietroppeter.github.io/nimarray/devlog/a-stage-for-an-array/) (23 Dec 2026)
  - [The referee](https://pietroppeter.github.io/nimarray/devlog/the-referee/) (23 Dec 2026)
- [For coding agents](https://pietroppeter.github.io/nimarray/agents/): the working rules (`AGENTS.md`).

## Working on it

```sh
sh tools/setup.sh         # Nim, the pages' dependencies, and the pinned Nimony (built from source)
nim r tests/all.nim       # the tests on Nim
sh tools/nimonytest.sh    # the tests on Nimony
nim js -d:nodejs -r tests/all.nim   # the tests on JavaScript (needs Node)
nim r tools/difftest.nim  # nimarray against NumPy's values (reference/values/)
nim r docs/all.nim        # the pages
```

## How it is made

nimarray is written by Pietro Peterlongo with Claude, an AI model by Anthropic: Claude writes
the code and the pages, Pietro decides and reviews. Every step is explained in the devlog, so
the work can be checked.

The library is MIT. It is an independent experiment, not affiliated with the Consortium for
Python Data API Standards, NumPy or the Nim project.
