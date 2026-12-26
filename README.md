# ❄️ narry

An array for [Nim](https://nim-lang.org): one array type whose element type and backend are values, the functions of the Array API standard, and a reference implementation. One
source compiles on Nim 2.4 and on [Nimony](https://github.com/nim-lang/nimony), the new Nim
compiler.

**It is an experiment, and young.** Version 0.1 has most of the names of the
[Array API standard](https://data-apis.org/array-api/latest/), with NumPy's values, on Nim, on Nimony and in a web page. Linear
algebra beyond products is missing, and names and syntax can still change ([changelog](CHANGELOG.md)).

```sh
<<<<<<< 5a3de1df89e88d8174df018915a7df44a0d8e7ca
nimble install narry
=======
nimble install "https://github.com/pietroppeter/narry@#head"
>>>>>>> 141a3649c5c5f16354b008638c7f3e1007192d04
```

```nim
import narry

let table = asarray([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]])
echo table + asarray([10, 20, 30])         # [[11.0, 22.0, 33.0], [14.0, 25.0, 36.0]]
echo sqrt(table.T)                          # a view, then a function
echo table[_, ^1 .. 0 | -1]                 # Python's table[:, ::-1]
echo table ∙ table.T                        # the matrix product
```

<<<<<<< 5a3de1df89e88d8174df018915a7df44a0d8e7ca
Start with the [user guide](https://pietroppeter.github.io/narry/guide/), or with
[a snowflake that grows from your name](https://pietroppeter.github.io/narry/devlog/narry-0-1/).
=======
narry was called nimarray until 26 December 2026 ([why, and what changed](https://pietroppeter.github.io/narry/devlog/from-nimarray-to-narry/)).

Start with the [user guide](https://pietroppeter.github.io/narry/guide/).
>>>>>>> 141a3649c5c5f16354b008638c7f3e1007192d04

narry is the first step of an experiment: how much of SciPy and scikit-learn can be written
in Nim. It follows the [Array API standard](https://data-apis.org/array-api/latest/) for which
functions exist and NumPy for the values they return (`reference/PIN` has the versions).

## The site

<https://pietroppeter.github.io/narry/>

- [User guide](https://pietroppeter.github.io/narry/guide/): where to start, with examples that run on Nim 2, on JavaScript and on Nimony, and the reasons for the syntax.
- [Roadmap](https://pietroppeter.github.io/narry/roadmap/): the steps, and where each stands.
- [Coverage map](https://pietroppeter.github.io/narry/coverage/): every function of the standard, and where narry stands on it.
- [Side quests](https://pietroppeter.github.io/narry/side-quests/): playful and historical detours, and their guidelines.
- [Nim 2 and Nimony](https://pietroppeter.github.io/narry/two-compilers/): what differs between the two compilers, as we find it.
- [Reference](https://pietroppeter.github.io/narry/api/): every exported name, with a small example; made from the source.
- [llms.txt](https://pietroppeter.github.io/narry/llms.txt): a map of the site for coding agents, which leads to the Reference in Markdown and JSON.
- [Upstream debt](https://pietroppeter.github.io/narry/upstream/): what we carry here and another project could have.
- [Switches](https://pietroppeter.github.io/narry/switches/): the compile switches, and what is tested.
- [Decisions](https://pietroppeter.github.io/narry/decisions/): every choice, short and dated.
- [Devlog](https://pietroppeter.github.io/narry/devlog/): every step, explained.
- [For agents building narry](https://pietroppeter.github.io/narry/agents/): the working rules (`AGENTS.md`).

## Working on it

```sh
sh tools/setup.sh         # Nim, the pages' dependencies, and the pinned Nimony (built from source)
nim r tests/all.nim       # the tests on Nim
sh tools/nimonytest.sh    # the tests on Nimony
nim js -d:nodejs -r tests/all.nim   # the tests on JavaScript (needs Node)
nim r tools/difftest.nim  # narry against NumPy's values (reference/values/)
nim r tools/guide.nim     # the user guide's examples (guide/), on the three targets
nim r tools/installcheck.nim   # installs the package with nimble, then compares the installed copy with NumPy
nim r docs/all.nim        # the pages, and the files for agents (llms.txt, the Reference in Markdown)
nim r tools/agentfiles.nim   # checks those files: links, length, every page named
```

## How it is made

narry is written by Pietro Peterlongo with Claude, an AI model by Anthropic: Claude writes
the code and the pages, Pietro decides and reviews. Every step is explained in the devlog, so
the work can be checked.

The library is MIT. It is an independent experiment, not affiliated with the Consortium for
Python Data API Standards, NumPy or the Nim project.
