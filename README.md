# nimarray

An array for [Nim](https://nim-lang.org): one array type whose element type and backend are values, the functions of the Array API standard, and a reference implementation. One
source compiles on Nim 2.4 and on [Nimony](https://github.com/nim-lang/nimony), the new Nim
compiler.

**There is an array, and a reference implementation that computes.** One array type, `Array`,
carries its element type (its dtype) and its backend as values. The CPU backend holds numbers
at their real width and reads them through strides, so a reshape, a slice, a transposition and
a broadcast copy nothing; `b = a` shares, `copy` does not, and an array can be marked
read-only. The elementwise functions broadcast and return NumPy's values on Nim, on Nimony and
on JavaScript. The [roadmap](https://pietroppeter.github.io/nimarray/roadmap/) says what comes
next, and the [reference](https://pietroppeter.github.io/nimarray/api/) what there is.

```nim
import nimarray

let table = asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]])
echo table + asarray(@[10, 20, 30])         # [[11.0, 22.0, 33.0], [14.0, 25.0, 36.0]]
echo sqrt(matrixTranspose(table))           # a view, then a function
echo slice(table, 1, step = -1)             # Python's table[:, ::-1]
```

nimarray is the first step of an experiment: how much of SciPy and scikit-learn can be written
in Nim. It follows the [Array API standard](https://data-apis.org/array-api/latest/) for which
functions exist and NumPy for the values they return (`reference/PIN` has the versions).

## The site

<https://pietroppeter.github.io/nimarray/>

- [User guide](https://pietroppeter.github.io/nimarray/guide/): where to start, with examples that run on Nim 2, on JavaScript and on Nimony, and the reasons for the syntax.
- [Roadmap](https://pietroppeter.github.io/nimarray/roadmap/): the steps, and where each stands.
- [Coverage map](https://pietroppeter.github.io/nimarray/coverage/): every function of the standard, and where nimarray stands on it.
- [Side quests](https://pietroppeter.github.io/nimarray/side-quests/): playful and historical detours, and their guidelines.
- [Nim 2 and Nimony](https://pietroppeter.github.io/nimarray/two-compilers/): what differs between the two compilers, as we find it.
- [Reference](https://pietroppeter.github.io/nimarray/api/): every exported name, with a small example; made from the source.
- [llms.txt](https://pietroppeter.github.io/nimarray/llms.txt): a map of the site for coding agents, which leads to the Reference in Markdown and JSON.
- [Switches](https://pietroppeter.github.io/nimarray/switches/): the compile switches, and what is tested.
- [Decisions](https://pietroppeter.github.io/nimarray/decisions/): every choice, short and dated.
- [Devlog](https://pietroppeter.github.io/nimarray/devlog/): every step, explained.
  - [A stage for an array](https://pietroppeter.github.io/nimarray/devlog/a-stage-for-an-array/) (23 Dec 2026)
  - [The referee](https://pietroppeter.github.io/nimarray/devlog/the-referee/) (23 Dec 2026)
  - [The reference CPU backend](https://pietroppeter.github.io/nimarray/devlog/the-reference-cpu-backend/) (24 Dec 2026)
  - [An llms.txt, and the Reference in Markdown](https://pietroppeter.github.io/nimarray/devlog/an-llms-txt/) (24 Dec 2026)
- [For agents building nimarray](https://pietroppeter.github.io/nimarray/agents/): the working rules (`AGENTS.md`).

## Working on it

```sh
sh tools/setup.sh         # Nim, the pages' dependencies, and the pinned Nimony (built from source)
nim r tests/all.nim       # the tests on Nim
sh tools/nimonytest.sh    # the tests on Nimony
nim js -d:nodejs -r tests/all.nim   # the tests on JavaScript (needs Node)
nim r tools/difftest.nim  # nimarray against NumPy's values (reference/values/)
nim r tools/guide.nim     # the user guide's examples (guide/), on the three targets
nim r docs/all.nim        # the pages, and the files for agents (llms.txt, the Reference in Markdown)
nim r tools/agentfiles.nim   # checks those files: links, length, every page named
```

## How it is made

nimarray is written by Pietro Peterlongo with Claude, an AI model by Anthropic: Claude writes
the code and the pages, Pietro decides and reviews. Every step is explained in the devlog, so
the work can be checked.

The library is MIT. It is an independent experiment, not affiliated with the Consortium for
Python Data API Standards, NumPy or the Nim project.
