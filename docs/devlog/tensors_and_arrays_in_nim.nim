## devlog: 23 Dec 2026 D | Tensors and arrays in Nim: the state of things, and the people | Eleven years of arrays in Nim, read from their own source and history: what exists, who made it, which arguments were already had, and what nimarray takes from each.
## kind: research
import std/[strutils, strformat, json, os, algorithm, sequtils]
import nimib
import tabelline, tabelline/nimib
import ../blocks, ../site

nbInit
nb.usePost()

# ------------------------------------------------------------------------------------------ data
# Every number of this post comes from two files: repos.json (written by collect.py from the git
# history of each library) and experiments.json (written by experiments.sh).
let dataDir = docsDir / "devlog" / "data" / "tensors_and_arrays_in_nim"
let collected = parseFile(dataDir / "repos.json")
let experiments = parseFile(dataDir / "experiments.json")
let repos = collected["repos"].getElems

proc repo(name: string): JsonNode =
  for r in repos:
    if r["repo"].getStr.split('/')[1].toLowerAscii == name.toLowerAscii: return r
  raiseAssert "no repository named " & name

func year(r: JsonNode, key: string): string = r[key].getStr[0 .. 3]
func n(r: JsonNode, key: string): int = r[key].getInt
func thousands(x: int): string = (if x >= 1000: $(x div 1000) & "," & align($(x mod 1000), 3, '0') else: $x)
func gh(r: JsonNode): string = "https://github.com/" & r["repo"].getStr
func at(r: JsonNode, path: string): string = gh(r) & "/blob/" & r["head"].getStr & "/" & path
func commitsOf(r: JsonNode, person: string): int =
  for t in r["top"]:
    if t["name"].getStr == person: return t["commits"].getInt

proc decision(number: string): string =
  ## A link to a decision record, with the anchor the Decisions page gives it.
  for f in walkFiles(docsDir / "decisions" / (number & "-*.md")):
    for line in lines(f):
      if line.startsWith("title:"):
        return "[decision " & number & "](../../decisions/#" & slugify(number & " " & line[6 .. ^1].strip) & ")"
  raiseAssert "no decision " & number

let am = repo("Arraymancer")
let neo = repo("neo")
let linalg = repo("linear-algebra")
let tattletale = repo("tattletale")
let platonic = repo("platonic")
let manu = repo("manu")
let first = repos.mapIt(it.year("first")).min
let amFirstYear = am["years"][am.year("first")].getInt
let amLastYears = am["years"]["2025"].getInt + am["years"]["2026"].getInt
let tensorceryLines = tattletale["parts"]["tensorcery"].getInt
var allCommits = 0
var byPerson: seq[(int, string)]
for r in repos:
  allCommits += r.n("commits")
  for t in r["top"]:
    var found = false
    for p in byPerson.mitems:
      if p[1] == t["name"].getStr: p[0] += t["commits"].getInt; found = true
    if not found: byPerson.add (t["commits"].getInt, t["name"].getStr)
byPerson.sort(Descending)
let topThreeShare = (byPerson[0][0] + byPerson[1][0] + byPerson[2][0]) * 100 div allCommits

nbText: &"""
nimarray wants to be one array interface for Nim, with a reference implementation. Nim has had
arrays for {2026 - parseInt(first)} years, so before writing a line the question is: what is
already there, who made it, and what did they learn? This post reads {repos.len} repositories
from their own source and history, and the Nim forum where their authors explained themselves.

## The findings, first

- **There is one array that everything stands on: [Arraymancer]({gh(am)})**, started by Mamy
  Ratsimbazafy in {am.year("first")}: {thousands(am.n("nimLines"))} lines of Nim,
  {thousands(am.n("commits"))} commits by {am.n("people")} people. The dataframe, the plots, the
  numerical methods and the signal processing of SciNim all import its `Tensor[T]`.
- **It is alive, and quiet.** {amFirstYear} commits in its first year, {amLastYears} in the last
  two. Its last release is {am["lastTag"].getStr.split(' ')[0]}, of
  {am["lastTag"].getStr.split(' ')[1]}. Its author stepped back in 2021 and others have kept it
  working since.
- **Its author is writing another one.** In 2026 Mamy started
  [Tensorcery]({at(tattletale, "workspace/tensorcery/DESIGN.md")}), inside his inference engine
  Tattletale: {thousands(tensorceryLines)} lines so far, for GPUs first. Its design document
  opens with what Arraymancer taught him, and the first lesson is about the `T` in `Tensor[T]`.
- **Nobody has separated the interface from the implementation.** Every library has its own
  concrete type. It was tried once, in 2023: [Platonic]({gh(platonic)}), {platonic.n("nimLines")}
  lines of concepts written in a week, never used. That is the gap nimarray is for.
- **Four arguments were already had**, in public, by the people who had to live with the answer:
  sizes in the type, copy or share on assignment, broadcasting in `+` or in its own operator, and
  the element type in the type. nimarray can start from their conclusions.
- **Nothing here runs on Nimony or in a browser yet.** We tried Arraymancer and manu, the one
  library in pure Nim, on nimarray's three targets: both work on Nim 2, neither compiles to
  JavaScript, neither compiles on Nimony at our pin.
- **It is a handful of people.** Three of them made {topThreeShare}% of the
  {thousands(allCommits)} commits of these repositories. When one of them is busy, a library
  waits.
"""

nbNote("""
nimarray stands on this work. It follows the Array API standard so that code written for one
array can run on another; Arraymancer is the array Nim has, and the first one nimarray should
be able to hand its data to. Nothing below is a ranking.
""", nkInfo, "How to read this post")

# ---------------------------------------------------------------------------------------- history
nbText: &"""
## Eleven years, in one table

Each row is a repository, with what its git history says: the year of its first and of its last
commit, how many commits, and how many people made them.
"""

block:
  type Row = object
    library, what, years: string
    commits, people: int
  const what = {
    "linear-algebra": "vectors and matrices on BLAS, sizes in the type",
    "nimblas": "the BLAS interface, wrapped",
    "ArrayFire-Nim": "wrapper of ArrayFire (C++)",
    "Arraymancer": "n-dimensional tensors, deep learning",
    "nimcuda": "CUDA, wrapped",
    "neo": "vectors and matrices, dense and sparse, CPU and GPU",
    "nimlapack": "LAPACK, wrapped",
    "manu": "matrices in pure Nim, a port of JAMA",
    "nimtorch": "PyTorch's ATen, generated bindings",
    "laser": "fast kernels: loops, SIMD, matrix product",
    "ggplotnim": "plots, on Datamancer",
    "numericalnim": "integration, ODE, optimisation, on Arraymancer",
    "weave": "a multithreading runtime",
    "Datamancer": "dataframes, on Arraymancer",
    "nimfftw3": "FFTW, wrapped",
    "flambeau": "libtorch (C++), wrapped",
    "impulse": "signal processing, on Arraymancer",
    "getting-started": "SciNim's tutorials",
    "Unchained": "units checked when compiling",
    "scinim": "SciNim's shared pieces, NumPy arrays from Nim",
    "exprgrad": "a differentiable array language, compiled",
    "platonic": "concepts for vectors, matrices, tensors",
    "tattletale": "an inference engine, with Tensorcery in it",
  }.toSeq
  var sorted = repos
  sorted.sort(proc (a, b: JsonNode): int = cmp(a["first"].getStr, b["first"].getStr))
  var rows: seq[Row]
  for r in sorted:
    let name = r["repo"].getStr.split('/')[1]
    var w = ""
    for (k, v) in what:
      if k == name: w = v
    doAssert w.len > 0, "no description for " & name
    rows.add Row(library: "[" & name & "](" & gh(r) & ")", what: w,
      years: (if r.year("first") == r.year("last"): r.year("first") else: r.year("first") & "–" & r.year("last")[2 .. 3]),
      commits: r.n("commits"), people: r.n("people"))
  let t = tabella(rows):
    tabHeader "Arrays in Nim, and what stands on them", "by first commit; read on " & collected["collected"].getStr
    fmtMarkdown "library"
    colsLabel {"what": "what it is"}
    optCssTheme()
  nbTable t

nbText: &"""
Three things show in the dates. Two libraries were born within six weeks of each other in spring
2017, [neo]({gh(neo)}) and Arraymancer, with different ideas of what an array is. 2018 to 2020
is when most of what exists was started. And after 2021 the new things are few: an experiment
with a compiler (exprgrad), an experiment with concepts (Platonic), and in 2026 Tensorcery.

## How they fit together

An arrow means *is used by*.
"""

nbMermaid """flowchart TD
  blas["BLAS, LAPACK"] --> wrap["nimblas, nimlapack"]
  cuda["CUDA"] --> nimcuda
  wrap --> neo
  nimcuda --> neo
  wrap --> am["Arraymancer"]
  nimcuda --> am
  laser --> am
  am --> datamancer["Datamancer"]
  datamancer --> ggplotnim
  am --> numericalnim
  am --> impulse
  am --> scinim
  torch["libtorch"] --> flambeau
  torch --> nimtorch
  gpu["Crucible, Ceramic"] --> tensorcery["Tensorcery"]
""", "Who uses whom, from the `requires` lines of each package and its imports. manu, exprgrad and Platonic stand alone."

nbText: &"""
The picture has one centre. Jaremy Creechley, the author of Platonic, said it in 2023:
"Currently most of SciNim is tied to ArrayMancer's `Tensor[T]` or sometimes just seq's making it
harder to reuse code with say stand alone Cuda or other NN libraries"
([forum](https://forum.nim-lang.org/t/10223)). A function written for Arraymancer's tensor
cannot take a flambeau tensor or a neo matrix. That is what an interface is for.

## Four ideas of what an array is

### neo: a vector and a matrix, and BLAS underneath

Andrea Ferretti started [linear-algebra]({gh(linalg)}) in {linalg.year("first")}, first
published under UniCredit's account, and it is the first of all: {linalg.n("commits")} commits, nearly all his. It has
two types, a vector and a matrix, and its job is to bring to Nim the libraries that already
compute fast: BLAS, LAPACK, CUDA. In 2017 he rewrote it as neo. This is neo's matrix, from its
[README]({at(neo, "README.md")}):

```nim
type
  Matrix*[A] = ref object
    order*: OrderType      # stored by rows or by columns
    M*, N*, ld*: int       # rows, columns, leading dimension
    fp*: ptr A             # where the numbers start
    data*: seq[A]
    shape*: set[MatrixShape]
```

Everything BLAS needs is a field: the pointer, the order, the leading dimension. He explained
the choice on the [forum](https://forum.nim-lang.org/t/3214) in 2017: an interface "more familiar
for people coming from linear algebra (everything there is expressed in vectors and matrices), as
opposed from the popular Numpy approach where everything is a n-dimensional tensor". He also
took the wrappers out of neo, "so that they could be used by other libraries in the Nim
ecosystem". Arraymancer uses them to this day.

### Arraymancer: one tensor of any rank

Mamy Ratsimbazafy started Arraymancer in April {am.year("first")} because he needed more than two
dimensions: "you need 4-dimensional tensors for deep learning on images (Number of images, RGB
colors, height, width)" (the [same thread](https://forum.nim-lang.org/t/3214)). Its first README
says he had tried linear-algebra's types first, for his automatic differentiation library, and
could not make them fit. This is its tensor today, from
[datatypes.nim]({at(am, "src/arraymancer/laser/tensor/datatypes.nim")}):

```nim
type
  Tensor*[T] = object        # Total stack: 128 bytes = 2 cache-lines
    shape*: Metadata         # the size along each axis
    strides*: Metadata       # how far to step in the storage to move one place along each axis
    offset*: int             # where the first element is
    storage*: CpuStorage[T]  # the numbers, shared by reference
```

This is NumPy's design: a shape, strides, an offset, and a storage that many tensors can share.
A small version of it runs here. The point of strides is that a transpose moves no number:
"""

nbCode:
  type Strided = object
    data: ref seq[float]      # the storage: a view shares it
    shape, strides: seq[int]
    offset: int

  proc `[]`(a: Strided, i, j: int): float =
    a.data[a.offset + i * a.strides[0] + j * a.strides[1]]

  proc transposed(a: Strided): Strided =
    Strided(data: a.data, offset: a.offset,
            shape: @[a.shape[1], a.shape[0]], strides: @[a.strides[1], a.strides[0]])

  let numbers = new seq[float]
  numbers[] = @[1.0, 2, 3, 4, 5, 6]
  let m = Strided(data: numbers, shape: @[2, 3], strides: @[3, 1])
  let t = m.transposed
  echo "m[0, 2] = ", m[0, 2], ", t[2, 0] = ", t[2, 0]
  numbers[][2] = 30                      # change the storage once
  echo "m[0, 2] = ", m[0, 2], ", t[2, 0] = ", t[2, 0]

nbText: &"""
Around this type Arraymancer grew a whole stack. Its `tensor` folder is
{thousands(am["parts"]["tensor"].getInt)} lines; the neural networks (`nn` and `nn_primitives`)
are {thousands(am["parts"]["nn"].getInt + am["parts"]["nn_primitives"].getInt)}; linear algebra
on LAPACK is {thousands(am["parts"]["linear_algebra"].getInt)}; and the part that looks like
scikit-learn (`ml`: PCA, k-means, DBSCAN, least squares) is {am["parts"]["ml"].getInt} lines. The
GPU has its own types, `CudaTensor[T]` and `ClTensor[T]`, chosen with compile flags.

The fast loops came from [laser]({gh(repo("laser"))}), Mamy's laboratory of {repo("laser").year("first")}:
strided iteration, SIMD, and a matrix product written in Nim that its README measures at 98% of
OpenBLAS's speed on float64 with threads.
Part of laser now lives inside Arraymancer ({thousands(am["parts"]["laser"].getInt)} lines).

### The wrappers: the array lives in another library

Three projects took the other road: do not write the array, borrow one.
[ArrayFire-Nim]({gh(repo("ArrayFire-Nim"))}) ({repo("ArrayFire-Nim").year("first")}) wraps
ArrayFire. [nimtorch]({gh(repo("nimtorch"))}) ({repo("nimtorch").year("first")}, by Giovanni
Petrantoni and Jörg Wollenschläger) generated its bindings from PyTorch's own description of
its functions, with Nim's C++ backend: {repo("nimtorch").n("commits")} commits in under a year,
then it stopped. [flambeau]({gh(repo("flambeau"))}) ({repo("flambeau").year("first")}) wraps
libtorch: Mamy started it, Regis Caillaud (Clonkk) has carried it since, and released v0.1.0
in January 2026. Its README still says "not ready for general use".

What a wrapper gives is a great deal of working code at once. What it costs is the other
library: flambeau needs `nim cpp` and downloads libtorch when it installs. Mamy built Tattletale
on libtorch first, and in September 2026 wrote that he would "completely remove
libtorch/C++/pcre2 and all non-Nim dependencies" and so "write Yet Another Tensor Library"
([forum](https://forum.nim-lang.org/t/13917)).

### Tensorcery: no `T`, and nothing runs until you look

[Tensorcery]({at(tattletale, "workspace/tensorcery/README.md")}) is that library. It is young
(its first views landed in November 2026) and made for one job, running language models on
GPUs. Its [design document]({at(tattletale, "workspace/tensorcery/DESIGN.md")}) is the most
useful page this research found, because it is Arraymancer's author saying what he would do
differently:

```nim
type Tensor* = ref object
  engine: AnyEngine     # which hardware: erased, so no generic parameter
  node: TensorGraph     # a node of a graph of operations, not a buffer
```

Two differences. The tensor has **no element type in its type**: the document says Tensorcery
"draws from lessons learned from implementing my previous tensor library Arraymancer,
in-particular serialization/deserialization being impossible when the datatype is part of the
public static type". And it is **lazy**: `a + b` records an addition, and work happens when a
value is read (`item`, `eval`), as in Apple's MLX. Arraymancer computes at once, as NumPy does.

Two more are worth a line. [manu]({gh(manu)}) by Antonis Geralis is matrices in pure Nim, a port
of NIST's JAMA with no BLAS at all: LU, QR, SVD, eigenvalues in {thousands(manu.n("nimLines"))}
lines. And [exprgrad]({gh(repo("exprgrad"))}) by Can Lehmann is a small compiler: you write the
loops of an array operation in a little language, and it derives the gradient and generates
the code.

## Four arguments that were already had

Each of these is a choice nimarray must make too. Each was made in Nim, changed, and explained.

### Should the size be in the type?

`Matrix[3, 4]` instead of `Matrix`: the compiler then refuses to multiply a 3×4 by a 5×2.
linear-algebra had this in 2015. Its README now starts with what its author concluded: "Using
static types to encode dimensions was a nice experiment, but it turned out to be one more
dimension to support (along with 32 vs 64 bit, CPU vs GPU, dense vs sparse...)". neo keeps it as
a thin optional layer (`neo/statics`). Mamy tried it too and [wrote in 2023](https://forum.nim-lang.org/t/10223):
"Using static dimensions generate significant frictions for both the developer and the user",
with the example that ends the argument: a model read from a file has sizes nobody knows when
compiling. In the same thread Andreas Rumpf, Nim's author, drew the line between two domains:
sizes in the type make sense "for small matrixes like 4x4 or 3x3", and big matrices need
different memory management, so they "require different types even though in math they use the
same types".

### Does `b = a` copy?

Arraymancer began with Nim's own rule: assignment copies. Mamy in 2017: "I choose to have value
semantics for my tensors, meaning it's copy on assignation... It avoids a lot of beginners
gotchas". Eight months after the first commit, the [changelog]({at(am, "changelog.md")}) of
v0.3.0 says: "Tensors uses reference semantics now: `let a = b` will share data by default and
copies must be made explicitly". Deep learning moves large tensors around all the time, and
copies were too dear. The two rules, with a seq and a ref:
"""

nbCode:
  var a = @[1.0, 2.0]
  var b = a                 # a seq is a value: this is a copy
  b[0] = 9
  echo "value: a = ", a

  type Shared = ref object
    data: seq[float]
  let c = Shared(data: @[1.0, 2.0])
  let d = c                 # a ref is shared: this is the same storage
  d.data[0] = 9
  echo "reference: c = ", c.data

nbText: &"""
### Does `+` broadcast?

In NumPy, `a + 1` adds 1 to every element, and a column plus a row makes a table: the shapes
are *broadcast*. Andrea and Mamy both wanted `+` and `*` to mean what they mean in linear
algebra, so in Arraymancer broadcasting has its own operators, with a dot: `a +. 1.0`, `a *. b`.
"The benefit is that if you have strange results you can grep those." The Array API standard
decides the other way: `+` broadcasts, and the matrix product is its own function, `matmul`.

### Should the element type be in the type?

`Tensor[float32]` tells the compiler what is inside, and Nim generates fast code for exactly
that. The cost shows the day the type is only known when the program runs: reading a file. In
2023 Mamy wrote "I would even remove the T in `Tensor[T]`, making the backend even more useful
for datamancer and avoiding end users to tell me the type when loading a `.npy` file, it's
already there after all". In 2026 he did it. The problem, small enough to run:
"""

nbCode:
  type
    Typed[T] = object            # the element type is part of the type
      data: seq[T]
    DType = enum f32 = "float32", f64 = "float64", i64 = "int64"
    Erased = object              # the element type is a value, known when running
      dtype: DType
      bytes: seq[byte]

  proc loadTyped[T](header: string): Typed[T] =
    if header != $T:
      raise newException(ValueError, "the file holds " & header & ", the program asked for " & $T)

  proc loadErased(header: string): Erased =
    Erased(dtype: parseEnum[DType](header))

  let fileSays = "float32"       # read from the file: the compiler cannot see it
  echo "erased: a tensor of ", loadErased(fileSays).dtype
  try:
    discard loadTyped[float64](fileSays)   # the caller had to guess a type when compiling
  except ValueError as e:
    echo "typed: ", e.msg

nbText: &"""
Jaremy answered in that thread with the other side: at some point a loop over floats must be
written for floats, and a library that fixes the list of element types cannot hold a user's own
type, such as a number with a unit. Datamancer shows the middle: its column is an object with a
case for each kind, and inside each case an Arraymancer `Tensor[float]`, `Tensor[int]`,
`Tensor[string]`. The Array API standard sides with the value: an array has a `dtype` attribute,
and the type of the array does not change with it.

## Tried here: three targets

nimarray compiles one source on Nim 2, on Nimony, and to JavaScript. Where do today's libraries
stand? We tried the two that had a chance: Arraymancer, and manu, which is pure Nim. Nim
{experiments["nim"].getStr}, Nimony {experiments["nimony"].getStr} at our pin.
"""

block:
  type Row = object
    library, target, outcome: string
  var rows: seq[Row]
  for e in experiments["tries"]:
    rows.add Row(library: e["library"].getStr, target: e["target"].getStr,
      outcome: (if e["ok"].getBool: "**works**, " & $e["seconds"].getFloat & " s to compile and run"
               else: "no: `" & e["why"].getStr.split("Error: ")[^1].replace("`", "'") & "`"))
  let t = tabella(rows):
    fmtMarkdown "outcome"
    colsLabel {"outcome": "what happened"}
    optCssTheme()
  nbTable t

nbText: &"""
On Nim 2.4 both work at the first try, and Arraymancer compiles in about three seconds: nine
years of other people's care. On JavaScript both stop at memory: they allocate with `alloc`
and `deallocShared`, which the JavaScript backend does not have. On Nimony, Arraymancer stops
at its first module (it asks the compiler's version with `NimMajor`; further on, its macros use
`quote`), and manu makes the compiler itself fail, which is a bug of Nimony at this commit and
not of manu. And the last row is the friction Mamy named in 2026, "the same linking friction I
had with Arraymancer and BLAS": the program compiles, and fails where it runs if the library is
not there.
"""

nbNote("""
None of this is a fault. None of these libraries was written for Nimony or for a browser, and
Nimony changes week by week. It says where nimarray is alone for now: an array that compiles on
Nimony and to JavaScript does not exist yet in what we read.
""", nkNim, "What the table says, and what it does not")

# ----------------------------------------------------------------------------------------- people
let vindaarAm = am.commitsOf("Vindaar")
nbText: &"""
## The people

Counted from the commits of the {repos.len} repositories (merges left out; a person who commits
under two names is counted once).

- **Andrea Ferretti** ([andreaferretti](https://github.com/andreaferretti)) made the first:
  linear-algebra ({linalg.year("first")}), then neo, and the wrappers nimblas, nimlapack and
  nimcuda that Arraymancer still imports. {linalg.commitsOf("Andrea Ferretti") + neo.commitsOf("Andrea Ferretti")}
  commits in the two libraries. The wrappers now live in SciNim.
- **Mamy Ratsimbazafy** ([mratsim](https://github.com/mratsim)) made Arraymancer
  ({am.commitsOf("Mamy Ratsimbazafy")} of its commits), laser, the threading runtime
  [weave]({gh(repo("weave"))}), the first commits of flambeau and impulse, and now Tattletale
  ({tattletale.n("commits")} commits in 2026, alone). The changelog of Arraymancer 0.7.0, in
  2021, thanks "@Vindaar for maintaining the repo, the docs, pretty-printing and answering many
  many questions on Discord while I took a step back".
- **Sebastian Schmidt** ([Vindaar](https://github.com/Vindaar)) is that maintainer
  ({vindaarAm} commits in Arraymancer, 2017 to 2024), and the author of the layer above:
  [Datamancer]({gh(repo("Datamancer"))}) ({repo("Datamancer").commitsOf("Vindaar")} commits),
  [ggplotnim]({gh(repo("ggplotnim"))}) ({thousands(repo("ggplotnim").commitsOf("Vindaar"))}),
  [Unchained]({gh(repo("Unchained"))}). He used the stack for his thesis in physics, as
  Pietro's talk tells.
- **Regis Caillaud** ([Clonkk](https://github.com/Clonkk)) carries flambeau, the FFTW wrapper,
  the bridge to Julia, and the piece of [scinim]({gh(repo("scinim"))}) that reads NumPy arrays
  from Nim. In February 2026: "I've been trying to keep up with my limited time to maintain"
  flambeau ([forum](https://forum.nim-lang.org/t/13676)).
- **Hugo Granström** ([HugoGranstrom](https://github.com/HugoGranstrom)) wrote
  [numericalnim]({gh(repo("numericalnim"))}) ({repo("numericalnim").commitsOf("HugoGranstrom")}
  commits) and much of SciNim's [getting started]({gh(repo("getting-started"))}).
- **Angel Ezquerra** added many NumPy-like functions to Arraymancer in 2023 and 2024
  ({am.commitsOf("Angel Ezquerra")} commits) and made BLAS easier to find on Windows and Linux.
- **lilkeet** has kept the GPU side building since 2024, in nimcuda and in Arraymancer.
- **Antonis Geralis** ([planetis-m](https://github.com/planetis-m)) wrote manu, and now
  contributes to Nimony itself.
- **Jaremy Creechley** ([elcritch](https://github.com/elcritch)) wrote Platonic, and in 2026 is
  still asking for the same thing from Nimony: sizes of arrays resolved when compiling.
- And the newest commits of Arraymancer, in autumn 2026, are a transformer and a small GPT by
  **Phil Wang** (lucidrains).

[SciNim](https://github.com/SciNim) is the organisation where most of this lives. It is not a
library: it is a home, so that a package survives its author changing jobs. Pietro's talk
[Sailing Seas of Scientific Nim](https://pietroppeter.github.io/talk-sailing-seas-scientific-nim/),
given in November 2026 at the same conference where Mamy presented Tattletale, put the risk in
one line: the ecosystem depends on a few contributors, and "when life happens, development
stops".
"""

block:
  type Row = object
    year: string
    commits, people: int
  var rows: seq[Row]
  for y, c in am["years"]:
    rows.add Row(year: y, commits: c.getInt, people: am["peoplePerYear"]{y}.getInt)
  let t = tabella(rows):
    tabHeader "Arraymancer, year by year", "commits, and the people who made them"
    optCssTheme()
  nbTable t

nbText: &"""
## An interface was tried once

In May 2023 Jaremy Creechley published [Platonic]({gh(platonic)}): "a repo for developing a set
of Concepts for core math types like Matrices, Vectors, and Tensors. Ideally if it works well
something like this could be added to SciNim for a common interface"
([forum](https://forum.nim-lang.org/t/10223)). It is the idea of nimarray, three years early.
The repository has {platonic.n("commits")} commits, all between {platonic["first"].getStr} and
{platonic["last"].getStr}, and its README says "it's currently more of a proposal and is not
used anywhere".

Why did it stop? The thread shows it. It began from the hardest question (sizes in the type),
where the two people with the most experience disagreed with it; it had no implementation of
its own to prove the concepts could be satisfied; and no library adopted it, because adopting
it gave a library nothing that day. The forum thread is the best argument we found *for* an
interface, and the repository is a warning about how to make one.

## What Nimony changes

Three things, as far as we could check.

- **The old libraries do not come along by themselves.** The table above says so. Arraymancer
  leans on macros (its slicing syntax, its `network` block, its loop fusion), and Nimony's are
  not Nim 2's: at our pin `quote` is missing, and a forum member summed up the direction as
  "the libraries that heavily depend on macros have to be refactored to be type safe compiler
  plugins" ([forum](https://forum.nim-lang.org/t/14222)). Porting Arraymancer would mean
  rewriting the parts that make it pleasant.
- **Nimony checks more.** Andreas Rumpf in October 2026: Nimony "caught up with borrow checking,
  has static array index checking" ([forum](https://forum.nim-lang.org/t/14222)). It also checks
  a generic when it is declared, which is why nimarray spells out its concepts
  ([Nim 2 and Nimony](../../two-compilers/)). The old wish for sizes checked by the compiler may
  get a better answer there than `static[int]` gave in 2015. We did not try it.
- **One source for both is new for arrays, but not new.** Pietro's
  [yammy](https://github.com/pietroppeter/yammy) does it for a parser. nimarray is the first
  attempt we know of to do it for numbers.

## What this changes for nimarray

1. **The interface is the contribution; say so.** Nim has a good array. It lacks a way to write
   a function once for Arraymancer's tensor, a GPU tensor and a browser's. That is
   {decision("0002")}, and this research confirms it.
2. **Do not repeat Platonic.** An interface needs an implementation and a user from the first
   day. The roadmap already has both (the reference backend, then logistic regression). Add a
   third proof: a second backend that nimarray did not write.
3. **Hand data to Arraymancer.** A new step is on the roadmap, *A bridge to Arraymancer*
   (Pietro, 24 December 2026: it stays):
   an Arraymancer `Tensor[T]` satisfies nimarray's concepts through a small adapter, and data
   crosses without a copy. It makes nimarray useful to the people in this post, and it is the
   second backend of point 2.
4. **Sizes stay out of the type.** Shapes are values. Two authors tried the other way and came
   back, and the standard agrees.
5. **`+` broadcasts and `matmul` is a function**, as the standard says ({decision("0004")}).
   This differs from Arraymancer's `+.` on purpose, and the bridge's page must say it loudly:
   a user of both will meet it.
6. **Plain Nim first, BLAS by choice.** The last row of the table is why {decision("0006")} has
   a plain version of every borrowed piece as the default. laser's matrix product (Apache-2.0)
   and manu's decompositions (MIT) are the first places to look when nimarray needs a fast
   product or an SVD in Nim; both need a header and a `NOTICE` if ported.
7. **Memory is the JavaScript problem.** Both libraries we tried failed on `alloc`. The
   reference backend keeps its numbers in a `seq`, and aligned buffers are a native-only piece
   behind a switch ({decision("0008")}).
"""

nbNote(&"""
**Is the element type part of the array's type?** `Array[float32]`, as in Arraymancer, or one
`Array` with a `dtype` field, as in the standard, NumPy and Tensorcery? Arraymancer's author
names the first as his main regret; the standard's `astype`, `result_type` and reading files
are natural with the second; fast loops and a user's own element types are natural with the
first. A concept can ask for either, or let a backend choose. This should be decided, with a
record, in the step *The concepts*, before any function is written: it shapes every signature.

**Pietro's answer**, 24 December 2026: dtype. An array has one type, and what it holds is a
`dtype` value, as in the standard. It is {decision("0011")}.
""", nkQuestion, "Answered: the element type is a dtype")

nbNote(&"""
**Does `b = a` copy?** Arraymancer started with copies and moved to sharing within a year. The
standard leaves views to each library and tells portable code not to rely on either. nimarray's
reference backend must pick one and its tests must pin it. A second record, same step.

**Pietro's answer**, 24 December 2026: it shares, as a slice does; a copy is asked for by name,
and an array can be marked read-only. Decided for the reference implementation; whether every
backend must do the same is still open. It is {decision("0014")}.
""", nkQuestion, "Answered: assignment shares")

nbText: &"""
Two more things the roadmap may want later, noted here and not added: Tensorcery as a GPU
backend (it has WebGPU, which fits the browser; it is lazy, which fits the split between
concepts that a tracer can satisfy and those that need the data), and a page that maps
Arraymancer's function names to the standard's.

## What was checked, and what was not

- Checked: every number above comes from `git log` of a clone made on
  {collected["collected"].getStr} ([collect.py](https://github.com/pietroppeter/nimarray/blob/main/docs/devlog/data/tensors_and_arrays_in_nim/collect.py)),
  and the table of tries from running the compilers
  ([experiments.sh](https://github.com/pietroppeter/nimarray/blob/main/docs/devlog/data/tensors_and_arrays_in_nim/experiments.sh)).
  The quotes were read on the Nim forum and in the files linked.
- People are counted by the names in the commits, merged by hand where one person uses two.
  Commits measure presence, not worth: answering questions and reviewing leave no commit.
- Not read: the issue where Tensorcery's design was first discussed
  ([tattletale #111](https://github.com/mratsim/tattletale/issues/111)), Mamy's 2017 article on
  Arraymancer, the page of SciNim's getting started and the conference programme. They were out
  of reach from where this was written; the design document and the forum say the same things
  first hand.
- Not counted: SciNim's Discord and Matrix rooms, where much of the help happens; private use;
  and libraries for small fixed-size vectors (graphics), which are another domain.
- Not tried: flambeau and neo (they need libtorch and a rewrite of imports for today's Nim),
  the GPU side of anything, and Tensorcery, which needs a Mac with Metal.
"""

nbFold "Every repository, as collected":
  block:
    type Row = object
      repository, first, last, licence, release: string
      commits, people, lines: int
    var rows: seq[Row]
    for r in repos:
      rows.add Row(repository: "[" & r["repo"].getStr & "](" & gh(r) & ")", first: r["first"].getStr,
        last: r["last"].getStr, licence: r["licence"].getStr, release: r["lastTag"].getStr,
        commits: r.n("commits"), people: r.n("people"), lines: r.n("nimLines"))
    let t = tabella(rows):
      fmtMarkdown "repository"
      colsLabel {"lines": "lines of Nim", "release": "last tag"}
      optCssTheme()
    nbTable t

nbText: &"""
## Sources

- The repositories, each at the commit read: [Arraymancer]({gh(am)}/tree/{am["head"].getStr})
  (README, changelog, `src/arraymancer`), [linear-algebra]({gh(linalg)}), [neo]({gh(neo)}),
  [laser]({gh(repo("laser"))}), [flambeau]({gh(repo("flambeau"))}),
  [nimtorch]({gh(repo("nimtorch"))}), [manu]({gh(manu)}), [exprgrad]({gh(repo("exprgrad"))}),
  [Platonic]({gh(platonic)}), [Datamancer]({gh(repo("Datamancer"))}),
  [Tattletale]({gh(tattletale)}/tree/{tattletale["head"].getStr}) and Tensorcery's
  [design document]({at(tattletale, "workspace/tensorcery/DESIGN.md")}).
- The Nim forum: [Linear algebra library](https://forum.nim-lang.org/t/1918) (Andrea Ferretti,
  2016), [Hacktoberfest project contributions?](https://forum.nim-lang.org/t/3214) (neo and
  Arraymancer explained by their authors, 2017),
  [Platonic: core math concepts](https://forum.nim-lang.org/t/10223) (2023),
  [What are few Machine learning frameworks in Nim](https://forum.nim-lang.org/t/13676) (2026),
  [Tattletale](https://forum.nim-lang.org/t/13917) and
  [its second part](https://forum.nim-lang.org/t/14241) (2026),
  [Scientific Nim at Compute! Paris 2026](https://forum.nim-lang.org/t/14100),
  [AI Infrastructure Language](https://forum.nim-lang.org/t/14222) (2026).
- [Sailing Seas of Scientific Nim](https://pietroppeter.github.io/talk-sailing-seas-scientific-nim/),
  Pietro's talk at Compute! Paris 2026.
- The [Array API standard](https://data-apis.org/array-api/latest/), for what it says on
  broadcasting, `dtype` and views.
"""

nbSave
