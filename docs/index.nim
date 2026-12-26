## The home page, docs/index.html: what narry is, where it stands, and where to go.
import std/[json, os, strformat]
import nimib
import blocks, site
import narry

let phases = loadRoadmap()
let posts = devlogPosts()
var done, wanted = 0
for f in parseFile(docsDir / "data" / "coverage.json")["functions"]:
  inc wanted
  if f["status"].getStr == "done": inc done

nbInit
nb.doc.filename = docsDir / "index.html"
nb.usePage(title = "narry", cadence = "kept up to date",
           description = "narry: an array for Nim and Nimony, with the functions of the Array API standard and a reference implementation.")

nbTitle "An array for scientific Nim", "❄️ narry: one array interface and a reference implementation, for two compilers", """
narry is an array library for [Nim](https://nim-lang.org): an interface that many backends
can satisfy, and a reference implementation that runs on a CPU. One source compiles on Nim 2.4
and on [Nimony](https://github.com/nim-lang/nimony), the new Nim compiler. It is the first step
of an experiment: how much of SciPy and scikit-learn can be written in Nim.
"""

nbText: &"""
## Where it stands

narry was nimarray until version {narryVersion}. Before its first release under the new name, install it from the repository:

```sh
<<<<<<< 5a3de1df89e88d8174df018915a7df44a0d8e7ca
nimble install narry
=======
nimble install "https://github.com/pietroppeter/narry@#head"
>>>>>>> 141a3649c5c5f16354b008638c7f3e1007192d04
```

It has {done} of the {wanted} names of the Array API standard, with NumPy's values, and operators, brackets, random numbers
and drawings. Linear algebra beyond products is still missing, and names and syntax can still change.
[Its post](devlog/narry-0-1/) shows it with a snowflake, and the [user guide](guide/) is where to start.

Each step below is a tile: grey when planned, purple while it is built, green when done.
"""

nbPipeline phases.pipeline("roadmap/")

nbText: &"""
The [roadmap](roadmap/) says what each step does and when it is done.

## What it is measured against

narry follows {pin.link}. The standard says which functions an array library has, and NumPy
says which values they return: when narry and NumPy disagree, narry is wrong. Every test
runs on both compilers. Whole programs written with it, such as a regression, are measured against
scikit-learn {pin.scikitLearn} and SciPy {pin.scipy}.

## Why

- **One array for many libraries.** In Python, SciPy and scikit-learn are written against the
  [Array API standard](https://data-apis.org/array-api/latest/), so they run on NumPy, on a GPU
  or on a tracer. Nim's scientific libraries can share an interface in the same way.
- **For Nim 2 and for Nimony.** Nim 2 is here to stay, and Nimony is the new implementation
  of Nim, in heavy development. One source for both reaches the users of each, and Nimony checks generic
  code more strictly, so it finds mistakes that Nim 2 would only show later.
- **Backends behind a C ABI.** By default a backend is a static library, built once, so a
  program builds fast while you work on it, and a backend can be written in Nim 2, in Nimony
  or in C++. It can also be compiled from source with the program, which lets the compiler
  optimise across the two and makes a finished app smaller.

## Where to go
"""

# the living pages, from the list that also writes llms.txt (site.nim)
template cardsOf(groupName: string) =
  nbText: "### " & groupName
  nbCards "the pages of the group " & groupName:
    for p in sitePages:
      if p.group == groupName:
        nbCard(p.title, p.href, p.cadence, p.kind):
          nbText p.what

cardsOf "Use it"
cardsOf "Follow the work"
cardsOf "How it is made"

if posts.len > 0:
  nbText: "## Latest posts"
  nbCards "the latest posts":
    for i, p in posts:
      if i >= 3: break
      nbPostCard(p, "devlog/")
nbSave
