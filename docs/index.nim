## The home page, docs/index.html: what nimarray is, where it stands, and where to go.
import std/strformat
import nimib
import blocks, site
import nimarray

let phases = loadRoadmap()
let posts = devlogPosts()

nbInit
nb.doc.filename = docsDir / "index.html"
nb.usePage(title = "nimarray", cadence = "kept up to date",
           description = "nimarray: an array for Nim and Nimony, with the functions of the Array API standard and a reference implementation.")

nbTitle "An array for scientific Nim", "nimarray: one array interface and a reference implementation, for two compilers", """
nimarray is an array library for [Nim](https://nim-lang.org): an interface that many backends
can satisfy, and a reference implementation that runs on a CPU. One source compiles on Nim 2.4
and on [Nimony](https://github.com/nim-lang/nimony), the new Nim compiler. It is the first step
of an experiment: how much of SciPy and scikit-learn can be written in Nim.
"""

nbText: &"""
## Where it stands

There is a first array, on two toy backends: one type that carries its dtype and its backend
as values, and the elementwise functions the referee has cases for
([One array, two backends](devlog/one-array-two-backends/)). Version {nimarrayVersion} is
still mostly the stage: the rules, the checks and this site. Each step below is a tile: grey when planned, purple while it is built, green when done.
"""

nbPipeline phases.pipeline("roadmap/")

nbText: &"""
The [roadmap](roadmap/) says what each step does and when it is done.

## What it is measured against

nimarray follows {pin.link}. The standard says which functions an array library has, and NumPy
says which values they return: when nimarray and NumPy disagree, nimarray is wrong. Every test
runs on both compilers.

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

nbText: "### Use it"
nbCards "the pages for using nimarray":
  nbCard("Reference", "api/", "kept up to date", nkNim):
    nbText "Every name nimarray exports, with its signature and a small example, read from the source."
  nbCard("Coverage map", "coverage/", "kept up to date", nkNim):
    nbText "Every function of the Array API standard, where nimarray stands on it, and the cases NumPy answered."

nbText: "### Follow the work"
nbCards "the pages for following the work":
  nbCard("Devlog", "devlog/", "dated posts", nkReference):
    nbText "Every step, explained: research, the library itself, tooling and side quests."
  nbCard("Roadmap", "roadmap/", "kept up to date", nkReference):
    nbText "The phases, their steps, who is working on each and when each is done."
  nbCard("Side quests", "side-quests/", "kept up to date", nkWarning):
    nbText "Playful and historical detours beside the roadmap: the guidelines, and the ones planned."

nbText: "### How it is made"
nbCards "the pages on how nimarray is made":
  nbCard("Decisions", "decisions/", "kept up to date", nkDone):
    nbText "Every choice a later session could make another way, short and dated."
  nbCard("Nim 2 and Nimony", "two-compilers/", "kept up to date", nkDone):
    nbText "What we found that differs between the two compilers, and what nimarray does about each."
  nbCard("Switches", "switches/", "kept up to date", nkDone):
    nbText "The compile switches the library reads, and the combinations that are tested."
  nbCard("For agents building nimarray", "agents/", "kept up to date", nkDone):
    nbText "The working rules of the repository, as the coding agents that build the library read them. A guide for agents that use nimarray is on the roadmap."

if posts.len > 0:
  nbText: "## Latest posts"
  nbCards "the latest posts":
    for i, p in posts:
      if i >= 3: break
      nbPostCard(p.title, "devlog/" & p.slug & "/", p.stamp, p.kind, p.lede)
nbSave
