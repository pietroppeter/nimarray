## Backends, docs/backends/index.html: the backends there are, what each can do, and how a
## program adds its own (decision 0037). Kept up to date: the tables are read from the library
## and from src/nimarray/concepts.nim when the page is built, and the example is the backend
## the tests run with (tests/outside/).
import std/[os, strutils, strformat]
import nimib
import tabelline, tabelline/nimib
import blocks
import nimarray

let root = docsDir.parentDir
let conceptsSource = readFile(root / "src" / "nimarray" / "concepts.nim")
let tallySource = readFile(root / "tests" / "outside" / "tally.nim")
let listSource = readFile(root / "tests" / "outside" / "nimarray_backends.nim")

type ConceptRow = object
  name, requests: string

proc conceptRows(): seq[ConceptRow] =
  ## Each concept of concepts.nim with the names of its requirements, read from the source.
  for line in conceptsSource.splitLines:
    let s = line.strip
    if s.endsWith("* = concept"):
      result.add ConceptRow(name: s.split('*')[0])
    elif s.startsWith("proc ") and result.len > 0 and line.startsWith("    "):
      let name = "`" & s[5 ..< s.find('(')] & "`"
      if name notin result[^1].requests:
        result[^1].requests.add (if result[^1].requests.len > 0: ", " else: "") & name
  for r in result.mitems:
    if r.name == "Arranged": r.requests.add ", `join`"

const conceptOf = [capElementwise: "Elementwise", capIndexed: "Indexed", capViews: "Viewed", capShaped: "Shaped",
                   capReduced: "Reduced", capArranged: "Arranged", capMultiplied: "Multiplied", capMasked: "Masked",
                   capReused: "Reused"]
let concepts = conceptRows()
doAssert concepts.len == 10, "concepts.nim has " & $concepts.len & " concepts: this page names 10"

nbInit
nb.doc.filename = docsDir / "backends" / "index.html"
nb.usePage(section = "Backends", cadence = "kept up to date", title = "Backends · nimarray", homeHref = "../",
           description = "The backends of nimarray, what each can do, and how a program adds its own when it is built.")

nbTitle "Backends · kept up to date", "Backends", """
An array says what it holds, its dtype, and where its numbers live, its backend. Both are
values. This page lists the backends, says what a backend has to be able to do, and shows how
a program adds one of its own.
"""

nbToc

nbText: &"""
## The backends there are

The library has {ord(high(Backend)) + 1} of its own. A function that makes an array takes the backend as
its last argument, and `bkCpu` is the default; every other function works on the backend of
the array it is given.
"""

nbCode:
  let a = asarray(@[1.0, 2.0, 3.0])   # on bkCpu
  let b = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTape)
  echo backend(a + a), " ", backend(b + b)
  echo b + b
  # two backends in one call fail: move one
  echo fails(a + b), " ", a + to(b, bkCpu)

block:
  type Row = object
    backend, what: string
  var rows: seq[Row]
  for bk in Backend:
    var lacks = ""
    for c in Capability:
      if not has(bk, c): lacks.add (if lacks.len > 0: ", " else: "") & "`" & conceptOf[c] & "`"
    rows.add Row(backend: "`" & $bk & "`",
                 what: (if bk == bkCpu: "The reference implementation: it computes, on the CPU, when it is asked."
                        elif bk == bkTape: "A toy that records each request, with the dtype and the shape of its answer, and computes when the numbers are read. It is how a backend that sends work elsewhere looks from the library."
                        else: "Added by this build.") &
                       "<br>*What it cannot do:* " & (if lacks.len == 0: "nothing" else: lacks))
  let t = tabella(rows):
    colsLabel {"backend": "backend", "what": "what it is"}
    fmtMarkdown "backend"
    fmtMarkdown "what"
    colsWidth {"backend": "5em"}
    optCssTheme()
  nbTable t

nbText: """
`has(backend, capability)` answers before a call that would fail:
"""

nbCode:
  echo has(bkCpu, capIndexed)
  echo has(bkTape, capIndexed)
  # the tape is not indexed: read its values
  echo fails(item(b, [0]))
  # but it takes one value through a mask: it records a choice between two arrays
  echo has(bkTape, capMasked)
  let c = copy(b)
  c[c > 2.0] = 0
  echo c

nbText: &"""
## What a backend has to do

A backend is a module with one type, its own array, and a few procedures on it: the
requests. The library groups the requests in {concepts.len} concepts, and a backend says which it
satisfies. `Stored` is the one every backend has. Every function of the standard is written
once, in the library, with these requests: a backend does not write `mean` or `stack`.
"""

block:
  let t = tabella(concepts):
    colsLabel {"name": "concept", "requests": "the requests it asks for"}
    fmtMarkdown "requests"
    colsWidth {"name": "7.5em"}
    optCssTheme()
  nbTable t

nbNote("""
The concepts are in `src/nimarray/concepts.nim`, each with the whole signature of its
requests. A backend that says it has a capability and lacks one of its requests does not
compile, on Nim and on Nimony. Neither compiler names the request that is missing, so test
a new backend one concept at a time (`tests/test_backends.nim` shows how).
""", nkNim, "Checked when the program is compiled")

nbText: """
## Adding your own

A program adds a backend when it is built. Three things: the backend's module, a module
that lists it, and a switch.

**1. The backend's module.** Everything follows from the backend's name. For a backend named
`tally`:

| The library looks for | which is |
| --- | --- |
| `TallyArray` | the backend's own array type |
| `emptyTallyArray()` | an array with no item, to load values into |
| `tallyCapabilities` | a set of `Capability`: the concepts it says it satisfies |
| the requests | the procedures of those concepts, on `TallyArray` |

The module imports the library's modules it needs (`nimarray/dtypes`, `nimarray/values`,
`nimarray/concepts` and so on), and never `nimarray` itself, which is compiled after it. It
may compute with the CPU backend (`nimarray/backends/cpu`), as the tape does. The one the
tests of nimarray run with is `tally`: it computes with the CPU backend and keeps, with each
array, the tally of the requests that made it.
"""

nbFold "tests/outside/tally.nim, whole":
  nbText: "```nim\n" & tallySource.strip & "\n```"

nbText: """
**2. A module that lists it.** The program has a module named `nimarray_backends` on its path.
It imports and exports the module of each backend:
"""

nbText: "```nim\n" & listSource.strip & "\n```"

nbText: """
**3. The switch.** The program is built with the names, with commas between them:

```sh
nim c -d:nimarrayBackends=tally myprogram.nim
```

The backend is then one of the backends: `bkTally` is in the enum `Backend`, after the
library's own, and every function of the library works on its arrays.

```nim
import nimarray
import tally

let t = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTally)
echo mean(t * 2)                         # 4.0
echo own(mean(t * 2), TallyArray).asked  # what only this backend knows
```

`own(a, TallyArray)` is the array as its backend keeps it, and `asarray(own)` is the way
back. It fails on an array of another backend.
"""

nbNote("""
- The list is closed when the program is compiled. A backend cannot be added while the
  program runs, or just by importing a package: the build names it.
- Two packages that each bring a backend are both named by the program that uses them.
- A backend's name is letters only, and starts with a small letter.
- On Nimony the module `nimarray_backends` and the switch work the same way.
""", nkWarning, "What it does not do")

nbText: """
## How a backend is reached

Directly. When the library is compiled, a macro writes, for each request, a procedure with one
branch per backend of the list, the program's own included. A call on an array goes to its
backend through that branch: there is no table of functions and no indirect call, for the
library's backends and for the others alike. The post
[An open set of backends](../devlog/an-open-set-of-backends/) shows the macro and what a call
costs before and after, and [decision 0037](../decisions/) is the choice.

## Arraymancer's tensors, as a backend

[Arraymancer](https://github.com/mratsim/Arraymancer) is the tensor library Nim users know. For a program that has it, nimarray has a
backend whose arrays *are* its tensors: `src/nimarray/backends/arraymancer.nim`, on Nim 2 for C. The library does not import it
and does not depend on Arraymancer ([decision 0084](../decisions/)).

It is added as any other. The module that lists it is two lines:

```nim
import nimarray/backends/arraymancer
export arraymancer
```

The program is built with `-d:nimarrayBackends=arraymancer` and a few flags for the C compiler, which are in `tools/arraymancer.sh`:
Arraymancer keeps them in a file that a program using it does not read. In a checkout of nimarray the script does all of it:

```sh
sh tools/arraymancer.sh c -d:danger -d:openmp myprogram.nim
```

An array and a tensor share their numbers, in both directions:

```nim
import nimarray
import nimarray/backends/arraymancer
import arraymancer/tensor

var t = [[1.0, 2.0], [3.0, 4.0]].toTensor()
let a = asarray(fromTensor(t))                    # a nimarray array on the tensor's numbers
a[0, 0] = 10.0
echo t[0, 0]                                      # 10.0
let u = asTensor(own(a.T, ArraymancerArray), float64)   # and a tensor on the array's
```

What to know before choosing it:

- On an Intel or AMD processor its matrix product is much faster than `bkCpu`'s, above all for `float32`, and `-d:openmp` spreads it over the cores. The post
  [Arraymancer as a backend](../devlog/arraymancer-as-a-backend/) has the times.
- On an Apple processor (an M3 Pro) its `float64` product is 2.6 times slower than `bkCpu`'s at side 400, and the `float32` one 3.6 times faster: Arraymancer has no
  vector code for ARM. Apple's own C compiler has no OpenMP either.
- `-d:openmp` needs `-d:danger`: with Nim's checks on, the C that Arraymancer gives does not compile.
- A tensor has at most 6 axes. `-d:LASER_MAXRANK=8` allows more.
- It does not run on Nimony or in a browser, because Arraymancer does not.

## Checking a backend

A backend is in when it passes the conformance test: every case NumPy answered, computed on
that backend through the one array type, with the same bits. The tests of this repository
run on every backend of the build, so the same commands check a new one:

```sh
nim r --path:tests/outside -d:nimarrayBackends=tally tests/all.nim
nim js -d:nodejs --path:tests/outside -d:nimarrayBackends=tally -r tests/all.nim
NIMONY_FLAGS="--path:$PWD/tests/outside -d:nimarrayBackends=tally" sh tools/nimonytest.sh
```

A case that needs a capability the backend lacks is counted apart, not failed. The
[coverage map](../coverage/) says which functions have cases.
"""

nbSave
