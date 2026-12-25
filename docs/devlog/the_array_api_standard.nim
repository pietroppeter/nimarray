## devlog: 23 Dec 2026 C research.2 | The Array API standard | What the standard nimarray follows is, who wrote it, how it got NumPy, SciPy and scikit-learn to change, and what it leaves out on purpose.
## kind: research
import std/[strutils, strformat, json, os, tables, options, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

# ------------------------------------------------------------------------------------- the data
# counts.json is written by collect.py from the standard's own stub files; history.json holds
# the dated facts, each with its source. Every number in the text below is read from them.
let dataDir = docsDir / "devlog" / "data" / "the_array_api_standard"
let counts = parseFile(dataDir / "counts.json")
let history = parseFile(dataDir / "history.json")

type Version = object
  version, tagged: string
  core, extensions, inspection, added: int

var addedNames: Table[string, seq[string]]
var methodsOf: Table[string, int]

proc groupCount(v: JsonNode, group: string): int =
  for _, s in v["sections"]:
    if s["group"].getStr == group: result += s["names"].len

var versions: seq[Version]
for v in counts["versions"]:
  versions.add Version(
    version: v["version"].getStr, tagged: v["tagged"].getStr,
    core: v.groupCount("core"), extensions: v.groupCount("extension"),
    inspection: v.groupCount("inspection"), added: v["added"].len)
  addedNames[v["version"].getStr] = v["added"].mapIt(it.getStr)
  methodsOf[v["version"].getStr] = v.groupCount("array")

let latest = versions[^1]
let first = versions[0]
doAssert latest.version == pin.arrayApi, "the post describes " & latest.version & ", the pin says " & pin.arrayApi
let latestMethods = methodsOf[latest.version]
let latestSections = counts["versions"][^1]["sections"]
let functions = latest.core + latest.extensions + latest.inspection
let approximate = history["approximate_functions"].mapIt(it.getStr)
let now = history["versions_now"]
let sponsors = history["sponsors"].mapIt(it.getStr)

func year(date: string): string = date[0 .. 3]
func human(date: string): string =
  ## "2026-02-19" as "19 February 2026".
  const months = ["January", "February", "March", "April", "May", "June", "July", "August",
                  "September", "October", "November", "December"]
  let p = date.split('-')
  $parseInt(p[2]) & " " & months[parseInt(p[1]) - 1] & " " & p[0]

func eventDate(history: JsonNode, starts: string): string =
  for e in history["events"]:
    if e["what"].getStr.startsWith(starts): return e["date"].getStr.human
  raiseAssert "no event starts with " & starts

nbText: &"""
nimarray does not invent its list of functions. It follows the
[Python array API standard](https://data-apis.org/array-api/{pin.arrayApi}/), at the version
written in the pin, {pin.arrayApi}
([decision 0004](../../decisions/#0004-the-array-api-standard-says-what-exists-numpy-says-the-values-no-openspec-for-now)).
This post is about that document: what it is, where it came from, who wrote it, and what
it means for a library written in Nim. Pietro asked for it before the first array is built.

## The findings, first

- **The standard is a document and a test suite, and nothing else.** There is no reference
  library to copy. It says which functions exist, their signatures and their rules, so that
  code written against one array library runs on another.
- **It is small on purpose.** Version {pin.arrayApi} has {latest.core} functions in its core,
  {latest.extensions} in two optional extensions (linear algebra and Fourier transforms),
  {latest.inspection} for inspection, and an array object with {latestMethods} methods and
  attributes. NumPy's main namespace has several times that.
- **It was written by the maintainers of the libraries it standardises**, in a consortium
  announced on {history.eventDate("The Consortium is announced")}, started by Quansight Labs and
  chaired by Ralf Gommers. Most of the text is by Athan Reines.
- **It won.** NumPy rewrote part of its own namespace to match it in NumPy 2.0. SciPy and
  scikit-learn accept arrays from other libraries through it, which is why a GPU array can go
  through parts of both today.
- **It leaves a lot undefined, on purpose**: what an integer plus a float is, whether a slice
  is a view or a copy, how accurate `sin` is, what happens on wrong input. NumPy defines all
  of these. For nimarray, each gap is a choice to make.
- **Three things change for nimarray**: the coverage map can be generated from the standard's
  own files, the referee cannot ask for the last bit on every function, and the gaps need
  decisions. They are at the [end](#what-this-changes-for-nimarray).

## Many arrays, one way to write code

An *array* is a block of numbers of one type with a shape: a list, a table, a stack of
tables. In Python the array everybody knows is NumPy's. It was not the first: the standard
tells [its own history](https://data-apis.org/array-api/{pin.arrayApi}/purpose_and_scope.html#history)
in a paragraph. Numeric came in the mid-1990s, a second library, Numarray, in the early 2000s,
and in 2005 NumPy replaced both and ended that split. For about ten years NumPy was the only
array that mattered.

Then came graphics cards and deep learning, and with them new array libraries: TensorFlow,
PyTorch, CuPy, JAX, Dask, MXNet. Each copied NumPy's ideas and changed what it had to. An array
on a GPU cannot hand its numbers to C code. A library that compiles a whole computation before
running it cannot let you change one element in place.

The post that [announced the Consortium](https://data-apis.org/blog/announcing_the_consortium/)
shows the result with one function, the mean, as eight libraries spelled it in 2020:

```python
numpy:         mean(a, axis=None, dtype=None, out=None, keepdims=<no value>)
dask.array:    mean(a, axis=None, dtype=None, out=None, keepdims=<no value>)
cupy:          mean(a, axis=None, dtype=None, out=None, keepdims=False)
jax.numpy:     mean(a, axis=None, dtype=None, out=None, keepdims=False)
mxnet.np:      mean(a, axis=None, dtype=None, out=None, keepdims=False)
sparse:        s.mean(axis=None, keepdims=False, dtype=None, out=None)
torch:         mean(input, dim, keepdim=False, out=None)
tensorflow:    reduce_mean(input_tensor, axis=None, keepdims=None, name=None,
                           reduction_indices=None, keep_dims=None)
```

Almost the same, and not the same. A library built on arrays, such as SciPy or scikit-learn,
had to pick one. They picked NumPy, so their algorithms ran on a CPU only, and other projects
rewrote them for GPUs.

The standard's answer is small. Every conforming array can say which module holds its
functions. Code asks the array, calls that module `xp`, and uses only what the standard
promises:

```python
def center(x):
    xp = x.__array_namespace__()   # numpy, cupy, torch...: whoever made x
    return x - xp.mean(x)
```

`center` now works on a NumPy array, on a CuPy array on a GPU, on a PyTorch tensor. It never
imports any of them.
"""

nbMermaid """
flowchart TD
  U["Code that uses arrays: SciPy, scikit-learn, yours"]
  S(["The array API standard: names, signatures, rules"])
  U -->|"written against"| S
  S -.->|"implemented by"| N["NumPy"]
  S -.->|"implemented by"| C["CuPy"]
  S -.->|"implemented by"| P["PyTorch"]
  S -.->|"implemented by"| J["JAX"]
""", "The consumer depends on the standard, and gets whichever library made the array. The libraries do not know about each other."

nbText: """
Nim does this without asking the array anything. A *concept* says what a type must be able to
do, and a *generic* proc is compiled once for each type that satisfies it. Here are two small
"libraries": one keeps every number, the other is an array of one repeated value and stores
only that value.
"""

nbCode:
  type
    Centerable = concept
      proc mean(x: Self): float
      proc `-`(x: Self, s: float): Self
    Dense = object            # every element is stored
      data: seq[float]
    Constant = object         # n copies of one value: nothing to store but the value
      value: float
      n: int

  proc mean(x: Dense): float = x.data.foldl(a + b) / x.data.len.float
  proc `-`(x: Dense, s: float): Dense = Dense(data: x.data.mapIt(it - s))
  proc mean(x: Constant): float = x.value
  proc `-`(x: Constant, s: float): Constant = Constant(value: x.value - s, n: x.n)

  proc center[A: Centerable](x: A): A = x - mean(x)

  echo center(Dense(data: @[1.0, 2.0, 6.0]))
  echo center(Constant(value: 7.0, n: 1_000_000))

nbNote """
In Python the choice of library happens when the program runs: `xp` is looked up on the array.
In Nim it happens when the program is compiled: `center` becomes two procs, one per type, and
a type that lacks `mean` is refused before anything runs. The standard's `xp` and nimarray's
concepts answer the same question at different times
([decision 0002](../../decisions/#0002-one-library-for-nim-2-4-and-nimony-generic-over-concepts)).
""", nkNim, "The same idea, earlier"

nbText: &"""
## What "a standard" means here

The announcement separates three levels at which two libraries can agree:

1. which functions and objects exist;
2. the signature of each: its arguments, their order, their defaults;
3. the semantics of each: what comes back, also for `nan`, infinity and empty arrays.

The standard fixes all three for a chosen set of functions. It is not a library and has no
code to install: its [scope](https://data-apis.org/array-api/{pin.arrayApi}/purpose_and_scope.html#out-of-scope)
says that implementations are out of scope and that no reference implementation is planned.
What it has instead is a [test suite](https://github.com/data-apis/array-api-tests), written
with pytest and Hypothesis, that any library can run against itself.

Two choices shaped it, both stated in the announcement:

- **Be conservative.** Only standardise what most libraries already have and what people use.
  In its words, "there will be more consolidation than innovation".
- **Use data.** Two tools were written first.
  [array-api-comparison](https://github.com/data-apis/array-api-comparison) reads the
  documentation of every array library and lists what is common to all.
  [python-record-api](https://github.com/data-apis/python-record-api) runs the test suites of
  pandas, Matplotlib, scikit-learn, xarray and scikit-image and records every NumPy call they
  make, with its arguments. A function went in when it was in the intersection and in the
  recordings.

Why not declare NumPy the standard? The document answers: NumPy "was not designed with non-CPU
devices, graph-based libraries, or JIT compilers in mind", and the other libraries differ from
it for good reasons. So the standard is mostly NumPy, changed where a GPU or a compiler needs
it changed.

## The Consortium

The body behind it is the
[Consortium for Python Data API Standards](https://data-apis.org/). The idea, says the standard,
"grew gradually out of many conversations between maintainers during 2019-2020", and it became
clear that writing one more library to unite the others, as NumPy had done in 2005, could not
work any more: too many uses, too many owners, moving too fast.

[Quansight Labs](https://labs.quansight.org/) started it. The first commit of the
specification is from {counts["first_commit"].getStr.human}, and the Consortium was announced
on {history.eventDate("The Consortium is announced")}. How it was put together is in the
announcement and in its [governance](https://github.com/data-apis/governance):

- Every popular array and dataframe library was considered, and sorted into projects run by a
  community and projects backed by a company.
- Each community project was asked for at least one key contributor.
- Each company was asked the same thing: join, and pay {history["sponsor_ask_usd"].getInt div 1000},000
  dollars towards the engineering and the technical writing. A company that could not pay was
  still asked for a maintainer.
- The founding sponsors were {history["founding_sponsors"].mapIt(it.getStr).join(", ")}. The
  list today has {sponsors.len}: {sponsors.join(", ")}.
- Decisions are by consensus. If there is none, the members vote, by simple majority, with a
  week to vote. A chair is elected for a year.
- A new function goes through
  [stages](https://github.com/data-apis/governance/blob/main/process_document.md), from an idea
  to *finished*, and is finished only when its tests are written and several libraries ship
  it, with real use behind them.

The members' page lists {history["members"].getInt} people
(read at commit {history["members_read_at"].getStr}). The Consortium also worked on dataframes
(a [dataframe interchange protocol](https://data-apis.org/blog/dataframe_protocol_rfc/) came
out of it); this post stays with arrays. In {history.eventDate("A grant from").split(' ')[^1]} the work
got a [grant from the Chan Zuckerberg Initiative](https://data-apis.org/blog/eoss6_award/),
with Athan Reines as its principal investigator and Quansight receiving it.

## The people

A standard is written by people who had other jobs to do. These are the ones the sources name
most, with where each name was read. The repository of the specification has
{counts["commits"].getInt} commits by {counts["authors"].getInt} author names; the list is not
complete and its order means nothing.

| Who | What they did here | Also |
| --- | --- | --- |
| Ralf Gommers | Chair of the Consortium; wrote the announcement, the first draft's structure, and NumPy's two proposals to adopt it | NumPy and SciPy maintainer, Quansight Labs |
| Athan Reines | Has the most commits in the specification, wrote every release post since 2022, leads the grant | Author of stdlib, a numerical library for JavaScript |
| Aaron Meurer | The test suite, `numpy.array_api`, array-api-compat, array-api-strict; first author of the paper | SymPy maintainer |
| Stephan Hoyer | Proposed in 2019 that an array should say which module to use, the idea that became `__array_namespace__` | xarray's co-creator, NumPy and JAX maintainer |
| Matthew Barber | The test suite, built on Hypothesis | Hypothesis contributor |
| Leo Fang | CuPy's side, and the DLPack interchange | CuPy maintainer, NVIDIA |
| Stephannie Jiménez Gacha | The specification's text and its build | Quansight |
| Saul Shanabrook | python-record-api, the tool that recorded how NumPy is used | |
| Travis Oliphant | Consulted "on the history behind some decisions made early on in NumPy's life" | Creator of NumPy |
| Thomas Fan, Tim Head | scikit-learn's adoption: the first estimator was Thomas Fan's | scikit-learn maintainers |
| Lucas Colley, Evgeni Burovski | SciPy's adoption, and array-api-extra | SciPy maintainers |
| Mateusz Sokół, Nathan Goldbaum, Sebastian Berg | The standard inside NumPy 2.0 | NumPy maintainers |

Other names that the first draft's post credits: Adam Paszke (co-creator of PyTorch, and JAX),
Alexandre Passos, Paige Bailey, Edward Loper and Ashish Agarwal (TensorFlow), Sheng Zha and
Markus Weimer (MXNet), Tom Augspurger (Dask). CuPy had nobody in the room at first; its team
told the Consortium it would follow NumPy.

The whole story is told by its authors in a paper,
[Python Array API Standard: Toward Array Interoperability in the Scientific Python Ecosystem](https://proceedings.scipy.org/articles/gerudo-f2bc6f59-001)
(SciPy 2023), with seventeen authors from Meurer, Reines and Gommers to Oliphant.

## Six years, date by date
"""

block:
  var md = "| When | What |\n| --- | --- |\n"
  for e in history["events"]:
    md.add &"""| {e["date"].getStr.human} | [{e["short"].getStr}]({e["source"].getStr}) |""" & "\n"
  nbText md

nbText: """
Each line links its source. It took four and a half years from the idea, in a NumPy proposal,
to NumPy itself.
"""

nbText: &"""
A version is named after a year and a month, like a C standard (`C99`) and unlike a package:
`{first.version}`, then one a year. The name is when its content was frozen, not when it came
out: {first.version} was tagged on {first.tagged.human} and {latest.version} on
{latest.tagged.human}. A library says which version it implements in `__array_api_version__`.
"""

block:
  let t = tabella(versions, rownameCol = "version"):
    tabHeader "The five versions", "functions counted from the standard's own stub files"
    colsLabel:
      tagged: "tagged"
      core: "core"
      extensions: "ext."
      inspection: "insp."
      added: "new"
    optCssTheme()
  nbTable t

block:
  var md = "What each was about:\n\n"
  for v in versions:
    md.add &"- **{v.version}**: " & history["themes"][v.version].getStr & ".\n"
  nbText md

nbFold "What each version added, by name":
  var names = ""
  for v in versions[1 .. ^1]:
    names.add &"- **{v.version}** ({v.added}): " & addedNames[v.version].mapIt("`" & it & "`").join(", ") & "\n"
  nbText names

nbText: &"""
The standard grew from {first.core + first.extensions} functions to {functions} in
five versions, and the last two added {versions[^2].added} and {latest.added}. The release post
for {latest.version} says it: the work has moved "from defining the core interface to ensuring
long-term stability". For nimarray this is good news. The target moves slowly.

There were breaking changes, few and small. In 2023.12, `sum` and `prod` stopped turning
`float32` into `float64`. In {latest.version}, three functions return a tuple instead of a
list. The [changelog](https://data-apis.org/array-api/latest/changelog.html) lists each one.

## What is in {latest.version}
"""

block:
  type Row = object
    section, group: string
    functions: int
    examples: string
  var rows: seq[Row]
  for key, s in latestSections:
    if s["group"].getStr in ["array", "constants"]: continue
    let names = s["names"].mapIt(it.getStr)
    rows.add Row(section: s["title"].getStr, group: s["group"].getStr, functions: names.len,
                 examples: names[0 .. min(3, names.high)].join(", "))
  let t = tabella(rows, rownameCol = "section"):
    tabHeader &"The functions of {latest.version}", &"{functions} in all"
    colsLabel:
      group: "part"
      functions: "functions"
      examples: "the first few, by name"
    optCssTheme()
  nbTable t

nbText: &"""
Beside the functions:

- **An array object** with {latestMethods} methods and attributes: the operators (`+`, `@`,
  `<`, `[]`...), and `shape`, `dtype`, `ndim`, `size`, `device`, `T`, `mT`.
- **Fourteen data types**: `bool`, four signed and four unsigned integers (8 to 64 bits),
  `float32` and `float64`, `complex64` and `complex128`. A library picks its default float
  (`float32` or `float64`) and default integer, and says which.
- **Five constants**: `e`, `pi`, `inf`, `nan`, `newaxis`.
- **Broadcasting**: how two shapes become one, NumPy's rule.
- **Indexing**: integers, slices, `...`, `None`, a boolean array, and since 2024.12 integer
  arrays.
- **Devices**: an array has a `device`, creation functions take `device=`, and `to_device`
  moves an array. Two arrays on different devices should raise an error, not copy silently.
- **Interchange**: [DLPack](https://dmlc.github.io/dlpack/latest/), a small C structure that
  describes an array in memory, so one library can read another's array without copying.
- **Type promotion**: which type comes out when two types go in.

### Type promotion, as a program

Promotion is the part of the standard closest to a design decision of nimarray, so here it is
in full. The [rule](https://data-apis.org/array-api/{pin.arrayApi}/API_specification/type_promotion.html)
is a diagram, and the result depends only on the two types, never on the values:
"""

nbMermaid """
flowchart BT
  i8["int8"] --> i16["int16"] --> i32["int32"] --> i64["int64"]
  u8["uint8"] --> u16["uint16"] --> u32["uint32"] --> u64["uint64"]
  u8 --> i16
  u16 --> i32
  u32 --> i64
  f32["float32"] --> f64["float64"]
  f32 --> c64["complex64"]
  f64 --> c128["complex128"]
  c64 --> c128
  b["bool"]
""", "The promotion of two types is the first type both arrows reach. Integers, floats and bool are three islands: the standard says nothing about mixing them."

nbText: """
The whole rule fits in a few lines of Nim. `none` means that the standard does not say:
"""

nbCode:
  type DType = enum
    dBool = "bool", dInt8 = "int8", dInt16 = "int16", dInt32 = "int32", dInt64 = "int64",
    dUint8 = "uint8", dUint16 = "uint16", dUint32 = "uint32", dUint64 = "uint64",
    dFloat32 = "float32", dFloat64 = "float64", dComplex64 = "complex64", dComplex128 = "complex128"

  func bits(d: DType): int =       # of one number; a complex holds two
    case d
    of dBool: 1
    of dInt8, dUint8: 8
    of dInt16, dUint16: 16
    of dInt32, dUint32, dFloat32, dComplex64: 32
    of dInt64, dUint64, dFloat64, dComplex128: 64
  func signed(d: DType): bool = d in dInt8 .. dInt64
  func unsigned(d: DType): bool = d in dUint8 .. dUint64
  func floating(d: DType): bool = d in dFloat32 .. dComplex128
  func complex(d: DType): bool = d in {dComplex64, dComplex128}

  func promote(a, b: DType): Option[DType] =
    func sized(first: DType, n: int): DType = DType(first.ord + [8, 16, 32, 64].find(n))
    if a == b: return some a
    if a.signed and b.signed: return some sized(dInt8, max(a.bits, b.bits))
    if a.unsigned and b.unsigned: return some sized(dUint8, max(a.bits, b.bits))
    if a.unsigned and b.signed: return promote(b, a)
    if a.signed and b.unsigned:                     # the signed type must hold every unsigned value
      if b.bits == 64: return none DType            # nothing holds both int64 and uint64
      return some sized(dInt8, max(a.bits, 2 * b.bits))
    if a.floating and b.floating:
      let wide = max(a.bits, b.bits)
      if a.complex or b.complex: return some (if wide == 64: dComplex128 else: dComplex64)
      return some (if wide == 64: dFloat64 else: dFloat32)
    none DType                                      # bool with a number, an integer with a float

  proc show(a, b: DType) =
    let r = promote(a, b)
    echo alignLeft($a & " + " & $b, 22), "-> ", (if r.isSome: $r.get else: "not specified")

  show dInt8, dInt32
  show dUint8, dInt8
  show dUint32, dInt16
  show dFloat32, dComplex64
  show dFloat64, dComplex64
  show dUint64, dInt64
  show dInt64, dFloat32
  show dBool, dInt8

nbNote """
NumPy has an answer for the three lines that say *not specified*: `uint64 + int64` is
`float64`, `int64 + float32` is `float64`, and `bool + int8` is `int8`. Other libraries
answer differently. [The first draft's post](https://data-apis.org/blog/array_api_standard_release/)
gives the example of an integer array times a `float16` array: NumPy returned `float64`,
PyTorch `float16`, and TensorFlow raised an error. That disagreement is why the standard is
silent.
A Python number beside an array is a separate, simpler rule: it takes the array's type.
""", nkReference, "What NumPy does where the standard is silent"

nbText: &"""
## What is left out, on purpose

What a standard refuses to say is as much a decision as what it says. Each of these is written
down with its reason, in the [scope](https://data-apis.org/array-api/{pin.arrayApi}/purpose_and_scope.html#out-of-scope)
or in the [design topics](https://data-apis.org/array-api/{pin.arrayApi}/design_topics/index.html):

| Left out | Why, in short |
| --- | --- |
| An implementation | The standard is a document and tests; libraries implement it |
| How it runs: threads, lazy or eager, speed | That is each library's own business, and saying it would block adoption |
| The `out=` argument | Libraries that compile a whole computation cannot write into a given array |
| Whether a slice is a view or a copy | Libraries differ; code is told not to change an array that may be shared |
| Integer mixed with float, bool with number | Libraries disagree on the answer |
| The accuracy of `sin`, `exp`, `log` and {approximate.len - 3} others | Hardware and maths libraries differ; only `+ - * / %`, `sqrt` and `reciprocal` must be correctly rounded |
| What happens on wrong input | Too many cases, and exceptions cannot be made the same |
| Dates, strings, objects, `bfloat16`, extended precision | Not supported everywhere |
| Reading and writing files, polynomials, masked arrays, missing data | Not the core of an array library |
| A C API | Libraries share no common one; DLPack is the bridge |
| NumPy's ufuncs | A NumPy concept: a way to build functions, not a function |
| Mixing two libraries in one call | Left to the user |

Some functions are allowed to be missing. `unique_values`, `nonzero` and indexing with a
boolean array return a result whose *shape* depends on the values, and a library that
compiles before it runs cannot know that shape. The standard
[marks them](https://data-apis.org/array-api/{pin.arrayApi}/design_topics/data_dependent_output_shapes.html)
and lets such libraries leave them out. The same holds for turning an array into a Python
`bool` or `float`: a fully lazy library may refuse.

Random numbers are the one that matters most for nimarray's plan: the standard has none, so
scikit-learn's random draws are NumPy's alone, and the roadmap's step on the Mersenne Twister
follows NumPy with no standard to lean on.
"""

nbFold &"The {approximate.len} functions whose accuracy the standard does not fix":
  nbText approximate.mapIt("`" & it & "`").join(", ") & "\n\nThe standard also sets no accuracy for the statistical functions, for linear algebra, or for anything with complex numbers ([accuracy](https://data-apis.org/array-api/" & pin.arrayApi & "/design_topics/accuracy.html))."

nbText: &"""
## The tools around it

Four packages make the document usable. All four are the Consortium's.

| Package | What it is | For whom |
| --- | --- | --- |
| [array-api-tests](https://github.com/data-apis/array-api-tests) | The test suite: point it at a module and it reports what conforms | Array libraries |
| [array-api-compat](https://data-apis.org/array-api-compat/) | A thin wrapper that makes NumPy, CuPy, PyTorch and Dask behave as the standard says, and finds `xp` for any array | Libraries that consume arrays |
| [array-api-strict](https://data-apis.org/array-api-strict/) | An array that has *only* what the standard has, and fails on anything else | The tests of consuming libraries |
| [array-api-extra](https://data-apis.org/array-api-extra/) | Functions the standard does not have, written on top of it | SciPy, scikit-learn and others |

array-api-strict is the nearest thing to a reference implementation. It began inside NumPy as
`numpy.array_api` and was moved out when NumPy 2.0 no longer needed it. It wraps NumPy, so it
is a filter and not an implementation of its own. At the time of writing these are at
{now["array-api-compat"]["version"].getStr} (compat), {now["array-api-strict"]["version"].getStr}
(strict, which targets {latest.version}) and {now["array-api-extra"]["version"].getStr} (extra).

## How NumPy, SciPy and scikit-learn took it up

**NumPy** went the long way round. [NEP 47](https://numpy.org/neps/nep-0047-array-api-standard.html)
(January 2021, by Gommers, Hoyer and Meurer) put the standard in a separate module with a
separate array type, `numpy.array_api`, shipped in NumPy 1.22 on
{history.eventDate("NumPy 1.22.0")}. It could not go in the main namespace because NumPy's
promotion looked at values, and the standard forbids that. Experience showed the separate
array was good for testing and bad for real use.
[NEP 56](https://numpy.org/neps/nep-0056-array-api-main-namespace.html) (December 2023, by
Gommers, Sokół and Goldbaum) reversed it: NumPy 2.0, released on
{history.eventDate("NumPy 2.0.0")}, changed its promotion rules, added the missing names
(`acos` beside `arccos`, `concat`, `permute_dims`, `matrix_transpose`...) and became a superset
of the standard. The NEP goes further: the standard's design rules, such as a result type that
depends only on input types, are "now understood to be good practice in general" and were
applied to the rest of NumPy too. NumPy {now["numpy"]["version"].getStr}, the version in
nimarray's pin, declares `__array_api_version__ = "{now["numpy"]["declares"].getStr}"`.

**scikit-learn** was the first consumer. Its release 1.2 ({history.eventDate("scikit-learn 1.2.0")})
made one estimator, `LinearDiscriminantAnalysis`, accept any conforming array, in a pull
request by Thomas Fan. Support is still called experimental and is switched on with
`array_api_dispatch=True`. Its [documentation](https://scikit-learn.org/stable/modules/array_api.html)
on the main branch lists {history["sklearn"]["listed"].getInt} estimators, metrics and tools that
accept such arrays, tested with PyTorch, CuPy and dpnp. What cannot follow is the part of
scikit-learn written in Cython: compiled code needs NumPy's memory.

**SciPy** decided how in a [request for comments](https://github.com/scipy/scipy/issues/18286)
with one principle: the array type that goes in is the array type that comes out. SciPy 1.12
({history.eventDate("SciPy 1.12.0")}) had the first modules: `scipy.fft`, `scipy.cluster` and
part of `scipy.special`. It is switched on with the environment variable `SCIPY_ARRAY_API=1`,
and each function's documentation has a small table saying which library and device it supports.
The same limit applies: a function written in C, C++ or Fortran works for arrays that can be
turned into NumPy's and back, so not on a GPU.

The other array libraries: PyTorch and CuPy are reached through array-api-compat; JAX conforms
in `jax.numpy` since version 0.4.32; Dask through array-api-compat with gaps (no sorting);
ndonnx, PyData's sparse and mparray implement it themselves, and dpnp is supported too
([array-api-compat's list](https://data-apis.org/array-api-compat/supported-array-libraries.html)).
TensorFlow and MXNet, both in the room in 2020, are not on that list.
"""

nbNote &"""
Read for this post, on 23 December 2026: the specification at tag {latest.version} and its
changelog; the six posts of the Consortium's blog about arrays; its governance, members and
process documents; the READMEs and documentation of the four tools; NEP 37, 47 and 56 and
NumPy's page on the standard; SciPy's and scikit-learn's pages on it and their release notes;
release dates from the specification's git tags and from PyPI. The counts come from
`collect.py`, which reads the standard's stub files at commit `{counts["commit"].getStr[0 .. 6]}`.

**Not read**: the rendered sites (data-apis.org, numpy.org, scipy.org, scikit-learn.org are
not reachable from the sandbox where this was written), so each page was read as its source
file on GitHub and the links above were not opened. The paper was not read in full: its
authors are from a search result. The meeting minutes of the Consortium and the 2021 annual
report were not read. Whether PyTorch conforms without the wrapper today was not checked.
The roles in the table of people are as the sources name them, and may undersell someone.
""", nkDone, "What was checked, and what was not"

nbText: &"""
## What this changes for nimarray

1. **The coverage map can be generated.** The standard publishes every function as a Python
   stub with its signature, in
   [`src/array_api_stubs/`](https://github.com/data-apis/array-api/tree/main/src/array_api_stubs),
   under MIT. `collect.py`, beside this post, already lists them: {latest.core} core,
   {latest.extensions} in the extensions, {latest.inspection} for inspection,
   {latestMethods} on the array. The referee step can build `docs/data/coverage.json` from
   them instead of typing {functions} names. Decision 0004 says "about 180 functions"; the
   count agrees.
2. **The last bit is not always the right test.** The standard asks for correct rounding only
   for `+ - * / %`, `sqrt` and `reciprocal`. For {approximate.len} functions it says
   "implementation-dependent approximation", and NumPy's own values for them depend on the CPU
   and the maths library it was built with. The referee should compare exactly where the
   standard is exact (and always for types and shapes), and within a few units in the last
   place elsewhere.
3. **The extensions are optional, and so are the value-dependent functions.** `linalg` and
   `fft` can be separate modules that a backend may lack. `nonzero`, `unique_*` and boolean
   indexing belong to a capability of their own: a tracer backend cannot have them. This
   matches the split of concepts nimarray already plans, and names the first cut.
4. **No `out=`, and no promise about views.** nimarray's interface can leave out both, as the
   standard does, and stay open to a GPU array and a tracer. The CPU backend may use views
   inside; code written against the concepts must not rely on them.
5. **DLPack is the bridge to Python.** It is a C structure with a stable ABI, which is what
   decision 0003 puts in front of every backend. If a nimarray backend can export and import
   it, NumPy can read a nimarray array without copying, and the reverse.
6. **The standard's own tests could become a second referee.** They are Python. If nimarray
   gets a Python package over its C ABI, as nimaki has, `array-api-tests` can be pointed at it.
   It is a candidate step for later, not on the roadmap yet.
7. **The pin moves once a year, and gently.** A new version adds a handful of functions. The
   pin's two halves agree today: NumPy {now["numpy"]["version"].getStr} declares
   {now["numpy"]["declares"].getStr}.
8. **Names.** The standard's names in camelCase are settled: `permute_dims` is `permuteDims`.
   The standard chose C's names over NumPy's old ones (`acos`, not `arccos`; `concat`, not
   `concatenate`; `pow`, not `power`), so nimarray takes those.
"""

nbNote """
The standard is silent in three places where nimarray cannot be, because Nim wants a type for
every expression. For each, nimarray can do as NumPy does, or refuse to compile:

1. **An integer array plus a float array.** NumPy gives `float64`. Refusing means writing the
   conversion out, which is what the standard tells portable code to do anyway.
2. **`uint64` with a signed integer.** NumPy gives `float64`, which surprises most people.
3. **A slice: view or copy?** NumPy gives a view. The standard only warns against changing it.

Decision 0004 says NumPy decides the values. It does not yet say whether NumPy also decides
where the standard chose silence. My suggestion: follow NumPy for 1 and 3, because SciPy's and
scikit-learn's code relies on both, and refuse 2. This belongs to the step on concepts and
needs a decision record.

**Pietro's answer** (24 December 2026): yes to the suggestion. An integer with a float follows
NumPy, a slice is a view, and `uint64` with a signed integer is refused. He also chose that the
element type is read when the program runs (decision 0011), so the refusal is an error raised
then. It is
[decision 0012](../../decisions/#0012-where-the-standard-is-silent-numpy-decides-except-uint64-with-a-signed-integer).
""", nkQuestion, "For Pietro: follow NumPy into the gaps?"

nbText: """
## Sources

The standard and the Consortium:

- [Python array API standard, 2025.12](https://data-apis.org/array-api/2025.12/), and its
  [repository](https://github.com/data-apis/array-api) (specification, changelog, stubs)
- [Announcing the Consortium for Python Data API Standards](https://data-apis.org/blog/announcing_the_consortium/), Ralf Gommers, 17 August 2020
- [First release of the Array API Standard](https://data-apis.org/blog/array_api_standard_release/), Ralf Gommers, 10 November 2020
- The release posts by Athan Reines: [2022](https://data-apis.org/blog/array_api_v2022_release/),
  [2023](https://data-apis.org/blog/array_api_v2023_release/),
  [2024](https://data-apis.org/blog/array_api_v2024_release/),
  [2025](https://data-apis.org/blog/array_api_v2025_release/)
- [CZI EOSS 6 award](https://data-apis.org/blog/eoss6_award/), Athan Reines, 11 November 2024
- [Governance](https://github.com/data-apis/governance): the governance document, members and sponsors, the process document
- [Python Array API Standard: Toward Array Interoperability in the Scientific Python Ecosystem](https://proceedings.scipy.org/articles/gerudo-f2bc6f59-001), Meurer, Reines, Gommers and others, SciPy 2023

The tools: [array-api-tests](https://github.com/data-apis/array-api-tests),
[array-api-compat](https://github.com/data-apis/array-api-compat),
[array-api-strict](https://github.com/data-apis/array-api-strict),
[array-api-extra](https://github.com/data-apis/array-api-extra),
[array-api-comparison](https://github.com/data-apis/array-api-comparison),
[python-record-api](https://github.com/data-apis/python-record-api),
[DLPack](https://github.com/dmlc/dlpack).

The libraries:

- NumPy: [NEP 37](https://numpy.org/neps/nep-0037-array-module.html),
  [NEP 47](https://numpy.org/neps/nep-0047-array-api-standard.html),
  [NEP 56](https://numpy.org/neps/nep-0056-array-api-main-namespace.html),
  [Array API standard compatibility](https://numpy.org/doc/stable/reference/array_api.html)
- scikit-learn: [Array API support (experimental)](https://scikit-learn.org/stable/modules/array_api.html),
  [release notes of 1.2](https://scikit-learn.org/stable/whats_new/v1.2.html)
- SciPy: [Adding support for the array API standard](https://docs.scipy.org/doc/scipy/dev/api-dev/array_api.html),
  [RFC: SciPy array types and libraries support](https://github.com/scipy/scipy/issues/18286),
  [release notes of 1.12.0](https://docs.scipy.org/doc/scipy/release/1.12.0-notes.html)

The data of this post, and the script that counted the functions, are in
[`docs/devlog/data/the_array_api_standard/`](https://github.com/pietroppeter/nimarray/tree/main/docs/devlog/data/the_array_api_standard).
"""

nbSave
