## devlog: 24 Dec 2026 H research.5 | Labels and chunks | Should nimarray take pieces of xarray and Zarr? What each of the two is made of, what Julia, Rust and PyTorch did with the same pieces, and four options with a recommendation.
## kind: research
import std/[strutils, strformat, json, os, tables, sequtils, algorithm]
import nimib
import ../blocks
import nimarray/dtypes
import data/labels_and_chunks/[named, labelled, zarrtoy]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "labels_and_chunks"
let sizes = parseFile(here / "sizes.json")
let projects = sizes["projects"]
let spec = sizes["spec"]
let coverage = parseFile(docsDir / "data" / "coverage.json")

proc thousands(n: int): string = insertSep($n, ',')

proc size(project: string, part = ""): string =
  ## The lines of code of a project, or of one part of it, from sizes.json.
  if part.len == 0: thousands(projects[project]["total"].getInt)
  else: thousands(projects[project]["parts"][part].getInt)

proc answer(file, question: string): string =
  ## What a script wrote down for `question` (a line `question | answer` of `file`).
  for line in readFile(here / file).splitLines:
    let parts = line.split(" | ")
    if parts.len == 2 and parts[0] == question: return parts[1]
  doAssert false, file & " has no line for " & question

proc codeLines(file: string): int =
  ## The lines of a toy that are not blank and not only a comment.
  for line in readFile(here / file).splitLines:
    let s = line.strip
    if s.len > 0 and not s.startsWith("#"): inc result

proc part(file, start: string): string =
  ## The declaration of `file` that starts with `start`, up to the next blank line: the code
  ## as it is in the repository.
  let lines = readFile(here / file).splitLines
  var i = 0
  while i < lines.len and not lines[i].startsWith(start): inc i
  doAssert i < lines.len, file & " has no line starting with " & start
  var j = i + 1
  while j < lines.len and lines[j].len > 0: inc j
  "```nim\n" & lines[i ..< j].join("\n") & "\n```\n"

proc statusOf(name: string): string =
  ## The status of a function of the standard on the coverage map.
  for f in coverage["functions"]:
    if f["name"].getStr == name: return f["status"].getStr
  doAssert false, "the coverage map has no " & name

let zarrTypes = spec["v3_data_types"].mapIt(it.getStr)
let ours = toSeq(DType.low .. DType.high).mapIt(name(it))
let oursInZarr = ours.filterIt(it in zarrTypes)
let onlyZarr = zarrTypes.filterIt(it notin ours)
doAssert oursInZarr.len == ours.len   # the text below says so

let onlyZarrNames = onlyZarr.filterIt(it != "r*").mapIt("`" & it & "`").join(", ")
let namesShare = projects["xarray"]["total"].getInt div projects["xarray"]["parts"]["namedarray"].getInt
let zarrJlCodecs = ["ZarrBlosc", "ZarrZlib", "ZarrZstd"]
let zarrJlStores = ["ZarrGCS", "ZarrHTTP", "ZarrS3", "ZarrZip"]

nbNote(&"""
- **Nothing of xarray or Zarr needs to go inside `Array`.** Both are layers around an
  array, in every ecosystem read for this post. What they need from the array is small, and
  nimarray already plans it.
- **xarray is four layers, and only the first is small.** Names for the axes are
  {size("NamedDims.jl")} lines in Julia's NamedDims.jl and {size("xarray", "namedarray")} in
  xarray's own `namedarray`. Labels, alignment, groups and datasets are the rest of xarray's
  {size("xarray")} lines.
- **The one project that put names inside its array let them go.** PyTorch's named tensors
  were a prototype from version 1.3 to {answer("web_checks.txt", "pytorch last version with the page")}, and its
  documentation has no page for them after that. The ones that live are wrappers.
- **Zarr's core is small and its edges are not.** A toy on this page writes a Zarr store in
  {codeLines("zarrtoy.nim")} lines of Nim, and zarr-python, the reference library, reads it.
  What the toy lacks is compression, which means C libraries, and stores that are not a folder.
- **The two meet in one field.** Zarr's format 3 has a place for the names of the axes,
  `dimension_names`. A names layer and a Zarr reader would hand them to each other.
- **My recommendation: keep both out of `src/`, and try each as a side quest** on the real
  `Array`: a names layer written only with the standard's functions, and a reader for a real
  weather store. [The options](#the-options) are at the end, with what each costs.
""", nkDone, "The findings, first")

nbText: &"""
## The question

Pietro asked whether it makes sense to put some of what xarray and Zarr do in nimarray. He
asked it while reading [Why so many dimensions?](../why-many-dimensions/), where an array of
the weather has four axes and picking by the number of an axis starts to hurt.

What the two are, from the ground up, is in
[Where arrays are used](../where-arrays-are-used/#xarray-and-zarr-from-the-ground-up): xarray
gives names to the axes and labels to the positions, Zarr cuts an array in compressed pieces
on a disk. Read that section first if the two names are new. This post does not repeat it.
It takes each of the two apart, to see which pieces are small and which are a library, and
then looks at what others did with the same pieces.

## xarray is four layers

xarray's own page on [its internal design](https://docs.xarray.dev/en/stable/internals/internal-design.html)
says the project defines four data structures, "in order of increasing complexity". Each one
wraps the one before:
"""

nbMermaid """
flowchart TD
  T["DataTree: datasets in folders"]
  S["Dataset: several arrays on the same axes"]
  D["DataArray: labels along the axes"]
  V["Variable: names for the axes"]
  A["the array: NumPy's, or another"]
  T --> S
  S --> D
  D --> V
  V --> A
""", "The four layers of xarray, and the array under them. An arrow reads *is made of*."

nbText: &"""
| Layer | What it adds | What you can then write |
| --- | --- | --- |
| Variable | a name for each axis | `t.mean("time")`, and arithmetic that pairs axes by name |
| DataArray | labels along each axis (*coordinates*) | `t.sel(city="Roma")`, and arithmetic that lines up by label |
| Dataset | several arrays that share axes | temperature and wind on one grid, cut together |
| DataTree | datasets inside datasets | a model's output at several resolutions |

The user guide shows only DataArray and Dataset. The first layer is the interesting one for
nimarray, because xarray itself wants it out. Its
[roadmap](https://docs.xarray.dev/en/stable/roadmap.html) has a section called *Labeled array
without coordinates*:

> There is a need for a lightweight array structure with named dimensions for convenient
> indexing and broadcasting. Xarray includes such a structure internally (`xarray.Variable`).
> We want to factor out xarray's "Variable" object into a standalone package with minimal
> dependencies for integration with libraries that don't want to inherit xarray's dependency
> on pandas (e.g. scikit-learn).

That work has a home, the folder `xarray/namedarray`, {size("xarray", "namedarray")} lines.
At the commit read for this post it still imports from `xarray.core`, so it is not yet a
package of its own.

### Layer one: names

A small case where names matter. Three days of temperatures in three cities, and the wish to
know how far each city is from the mean of its day.
"""

nbCode:
  let t = named(["time", "city"], [3, 3],
                [3.0, 9, 15,     # Monday: Trento, Roma, Palermo
                 4, 11, 15,      # Tuesday
                 1, 10, 16])     # Wednesday
  let perDay = t.mean("city")    # one mean for each day
  echo perDay.dims, " ", perDay.data

nbText: """
Now subtract. An array without names pairs the axes by position, from the last one backwards:
that is NumPy's rule, and the standard's. `perDay` has three numbers and the last axis of `t`
has three positions, so the rule is satisfied. But the last axis of `t` is the cities, and
`perDay` is one number for each *day*:
"""

nbCode:
  echo minusByPosition(t, perDay).rows

nbText: """
No error, and nine plausible numbers. Monday's row should be -6, 0, 6: Roma had exactly
Monday's mean. It says -1. The same subtraction, paired by name:
"""

nbCode:
  echo (t - perDay).rows

nbText: &"""
That is the whole of layer one: an array, a list of names, and one function that turns a
name into the number of an axis. Everything else calls it. From the toy
(`named.nim`, {codeLines("named.nim")} lines, whole in the fold at the end of the page):

{part("named.nim", "func axis*")}
{part("named.nim", "func `-`*")}
"""

nbNote("""
xarray's `Variable`, PyTorch's named tensors and Julia's NamedDims.jl agree on what a names
layer does: pick and reduce by name (`mean("time")`), pair axes by name in arithmetic, and
refuse two axes that have the same name and different lengths. They differ on one point.
NamedDims.jl puts the names in the *type* (`NamedDimsArray{(:x, :y, :z)}`), so Julia's
compiler resolves them and the layer costs nothing when the program runs. xarray and PyTorch
keep them as values.
""", nkReference, "What the references agree on")

nbText: """
### Layer two: labels

A label says what a position *is*: position 1 along `city` is Roma. With labels, two arrays
can be lined up even when they do not hold the same things in the same order. Here this
week's temperatures, and the usual ones from another source, which lists the cities in
another order, lacks Trento and has Milano:
"""

nbCode:
  let week = Labelled(values: named(["city"], [3], [3.0, 9, 15]),
                      labels: {"city": @["Trento", "Roma", "Palermo"]}.toTable)
  let usual = Labelled(values: named(["city"], [3], [13.0, 8, 5]),
                       labels: {"city": @["Palermo", "Roma", "Milano"]}.toTable)
  let difference = week - usual
  echo difference.labels["city"], " ", difference.values.data
  echo week.sel("city", "Roma").values.data

nbText: &"""
Roma is compared with Roma and Palermo with Palermo, and the two cities that only one side
has are dropped. The toy does it in {codeLines("labelled.nim")} lines, because its labels are
strings and it looks each one up by walking the list. This is where the real thing grows:

- **Labels that are numbers and dates.** `sel(time="2026-12")` takes a month, and a
  latitude wants the *nearest* label, or a range. Each needs its own way to search.
  DimensionalData.jl calls them selectors (`At`, `Near`, `Contains`, `Where`), and its folder
  for lookups, {size("DimensionalData.jl", "Lookups")} lines, is the largest part of it.
- **An index.** Walking a list is fine for three cities. A year of hours needs a sorted
  index or a hash. xarray uses pandas's indexes for this, which is why it requires pandas.
- **Missing values.** The toy keeps only what both sides have. Keeping everything
  (`join="outer"` in xarray) needs a value for "Trento has no usual temperature", and an
  array of floats has none but NaN. The Array API standard lists "masked arrays, and missing
  data" as out of its scope.
- **Groups.** `groupby("time.season")` is what a data frame does, along one axis of an array.

So layer two is where an array library ends and a data frame library begins. xarray's
overview introduces `DataArray` as "an N-D generalization of a `pandas.Series`".

### Layers three and four

A `Dataset` is a dictionary of arrays that share axes, so one `sel` cuts them all. xarray
says it took this model from [netCDF](https://docs.unidata.ucar.edu/netcdf-c/current/netcdf_data_model.html),
the file format of weather and climate, whose data model is "variables, dimensions, and
attributes". A `DataTree` nests datasets, as netCDF 4 nests groups. Both are bookkeeping on
top of layer two, and neither asks anything new of the array.

### How large each part is
"""

block:
  var rows = "| Part of xarray | Lines of code | What it is |\n| --- | ---: | --- |\n"
  let what = {"namedarray": "layer one: an array with names",
              "core": "the data structures, indexing, alignment, missing values",
              "computation": "arithmetic, rolling windows, interpolation",
              "structure": "combining and merging",
              "indexes": "the indexes behind the labels",
              "backends": "reading and writing netCDF, HDF5, Zarr",
              "coding": "dates, units and other conventions of the files",
              "plot": "plotting"}
  for (name, text) in what:
    rows.add "| `" & name & "` | " & size("xarray", name) & " | " & text & " |\n"
  rows.add "| all of `xarray/`, tests left out | " & size("xarray") & " | |\n"
  nbText rows

nbText: &"""
Lines of code are not effort, and a count says nothing about how hard each line was. But the
proportion is plain: the names are one line in {namesShare} of the whole.

## Zarr is a description, chunks, and three kinds of edges

A Zarr array on a disk is a folder. To see what is in it, the toy writes one: six days by
four cities, in chunks of three days by two cities.
"""

nbCode:
  let store = getTempDir() / "labels_and_chunks.zarr"
  removeDir store
  discard writeZarr(store, @["time", "city"], @[6, 4], @[3, 2], example())
  for file in sorted(toSeq(walkDirRec(store, relative = true))):
    echo file, "  ", getFileSize(store / file), " bytes"

nbText: """
One file describes the array, and each of the others is one chunk: `c/1/0` is the second
chunk along the days and the first along the cities, 3 by 2 numbers of 4 bytes. The
description is JSON, and it is the whole of the format's idea:
"""

nbCode:
  echo readFile(store / "zarr.json")

nbText: """
The shape, the type, the shape of a chunk, how a chunk's file is named, what to put where
nothing was written, and `codecs`: the steps that turn a chunk in memory into the bytes of
its file. Here there is one step, "write the numbers as they are, little end first". Reading
is the same in reverse, and a question that touches few chunks opens few files. All six days
of the last city:
"""

nbCode:
  var z = openZarr(store)
  echo z.dims, " ", z.shape, " in chunks of ", z.chunk
  echo z.read(@[0, 3], @[5, 3])
  echo "chunk files opened: ", z.filesRead, " of 4"

nbText: &"""
Is this really Zarr, or something that only looks like it? zarr-python
{answer("check_zarr.txt", "zarr-python version")}, the reference library, was asked to open
the folder the toy wrote (`check_zarr.py`). Does it read it:
**{answer("check_zarr.txt", "reads the toy's store")}**. It sees the shape, the chunks and the
type as `{answer("check_zarr.txt", "shape, chunks, type it sees")}`, and the names of the axes
as `{answer("check_zarr.txt", "dimension names it sees")}`.

So the core of Zarr is {codeLines("zarrtoy.nim")} lines of Nim. The other direction shows
what is missing. The same array, written by zarr-python with its defaults, has these codecs:
`{answer("check_zarr.txt", "codecs zarr-python writes by default")}`. The toy stops at the
second one. The edges are of three kinds.

**Codecs.** An ordinary store is compressed, and to read it a library must decompress. The
specification names a few codecs that every implementation should have (`gzip`, `blosc`,
a checksum, a transpose, and sharding, below), and zarr-python's default is `zstd`. Each is a
C library with years of work in it. Zarr.jl shows the split well, since it is now several
packages in one repository: the core is {size("Zarr.jl", "ZarrCore")} lines, and each
compressor is a package of about a hundred lines
({zarrJlCodecs.mapIt(it & " " & size("Zarr.jl", it)).join(", ")}) that binds a C library.

**Stores.** The toy reads a folder. The same keys (`zarr.json`, `c/1/0`) can be the entries
of a zip file, the objects of a cloud bucket or addresses on a web server, and that is why
people use Zarr: a bucket can serve one chunk to each of a thousand readers. Zarr.jl has a
package for each of these too ({zarrJlStores.mapIt(it & " " & size("Zarr.jl", it)).join(", ")}).

**The format's own breadth.** Groups of arrays, the {zarrTypes.len - 1} data types and their byte
orders, chunks at the edge of an array, and two formats in use.

### Two formats

| | Format 2 | Format 3 |
| --- | --- | --- |
| The description | `.zarray`, and `.zattrs` for the user's notes | one `zarr.json` |
| The type | NumPy's own spelling, `<f8` | a name, `float64`; the byte order is a codec's business |
| A chunk's file | `0.1` | `c/0/1` |
| Compression | one `compressor`, and `filters` before it | a list of `codecs`, applied in order |
| Names of the axes | not in the format; xarray adds an attribute, `_ARRAY_DIMENSIONS` | a field, `dimension_names` |
| Many chunks in one file | no | yes, with the *sharding* codec |
| Words of the specification | {thousands(spec["v2"].getInt)} | {thousands(spec["v3_core"].getInt)}, and {thousands(spec["v3_codecs"]["sharding-indexed"].getInt)} for sharding |

Format 3 was accepted on 15 May 2023, and zarr-python writes it by default now
(format {answer("check_zarr.txt", "format zarr-python writes by default")} in the check
above). Sharding exists because a store with a million chunks is a million small files, which
file systems and buckets handle badly: a shard is one file that holds many chunks and a small
table of where each one starts. Both formats are in use. Zarr's site lists
{answer("web_checks.txt", "zarr implementations")} implementations in
{answer("web_checks.txt", "zarr language count")} languages, and
{answer("web_checks.txt", "zarr implementations reading v3")} of them say they read format 3.

### What "lazy" means here

Three different things are called lazy loading, and they cost very differently.

1. **Open without reading.** Opening a store reads the description only. The numbers are
   read when a part is asked for, and only the chunks of that part. The toy does this.
2. **Remember the cut, read later.** `ds.temperature.sel(city="Roma")` on a store reads
   nothing yet: xarray keeps a note of the cut and reads when the numbers are needed. Its
   design page calls these its "lazy indexing classes".
3. **Remember the computation.** `ds.temperature.mean("time")` on an array larger than
   memory needs something that computes chunk by chunk and never holds the whole. In Python
   that is Dask, a library of its own, and it is by far the largest of the three.

## What others did with the same pieces
"""

block:
  let pyDoes = answer("web_checks.txt", "pytorch says there it does not support").replace("; NN modules", "")
  nbText &"""
| | Names for the axes | Labels, datasets | Zarr |
| --- | --- | --- | --- |
| Python | inside xarray (`Variable`, `namedarray`), wanted out as a package | xarray, {size("xarray")} lines, on pandas | zarr-python, {size("zarr-python")} lines, on NumPy and a codecs package |
| PyTorch | inside the tensor, a prototype, then gone | none | none |
| Julia | NamedDims.jl, {size("NamedDims.jl")} lines, names in the type | DimensionalData.jl, {size("DimensionalData.jl")} lines | Zarr.jl, {size("Zarr.jl")} lines in {projects["Zarr.jl"]["parts"].len} packages |
| Rust | none that I know of | none that I know of | zarrs, {size("zarrs")} lines in {projects["zarrs"]["parts"].len} crates |
| The Array API standard | nothing | missing data is out of scope | I/O is out of scope |

**PyTorch is the one that put names inside the array.** A tensor got a `names` field in
version 1.3, and operations learned to accept a name where they took the number of an axis.
Every operation then needs a rule for the names of its result, and the page kept a list of
which ones had it. In the documentation of version
{answer("web_checks.txt", "pytorch last version with the page")}, many versions later, the
page still opens with "{answer("web_checks.txt", "pytorch warning there")}" and still says it
does not support {pyDoes}, nor the modules that neural
networks are built from. The documentation of the next version has no such page, and on
the main branch `torch/_tensor.py` no longer defines `refine_names` and `align_to`. I did not
find where PyTorch says why.

**Julia has both sizes, as packages.** NamedDims.jl is the names and nothing else: "a
zero-cost abstraction to add names to the dimensions of an array". DimensionalData.jl is
names and labels: it describes itself as "a pluggable, generalised version of AxisArrays.jl
with a cleaner syntax, and additional functionality found in NamedDims.jl", with "similar
goals to pythons xarray". Its `DimStack` is its answer to xarray's `Dataset`. Both wrap any Julia array, as
Julia's arrays share one interface
([How other languages do arrays](../how-other-languages-do-arrays/) explains it).

**Rust has the storage and not the labels.** zarrs is about as large as xarray. It is split
in crates for codecs, stores, metadata and chunk grids, and it hands what it reads to
`ndarray`, Rust's array crate, behind a switch that is on by default. I know of no names
layer for `ndarray`, and I did not search for one.

**The standard is silent on both, on purpose.** Its text has no word about names for axes
(searched in the draft at the commit in `sizes.json`). Its
[scope](https://data-apis.org/array-api/latest/purpose_and_scope.html) lists as out of scope
"I/O" and "masked arrays, and missing data", because "these topics are not core functionality
for an array library". xarray is one of the libraries the standard was written *for*: a
container that should be able to hold any conforming array.
"""

nbNote(&"""
Three things come back in every row.

1. **Names live in a wrapper.** Where they were put in the array itself, every operation of
   the library had to be taught, and it never finished.
2. **Names and labels are two sizes.** Even xarray wants the first without the second.
3. **Zarr is a library beside the array library**, split into a core, codecs and stores. It
   gives back an ordinary array.
""", nkReference, "What the others teach")

nbText: &"""
## What nimarray's design changes

Three decisions already taken make both layers cheaper here than in the languages above.

**One `Array` type, so a wrapper is written once.** In nimarray the type of the elements and
the backend are values (decisions [0011, 0015 and 0018](../../decisions/)). A wrapper is then
an object with an `Array` and a list of names, with no type parameters. It works on every
backend the day it is written, and names as values fit: nimarray would be on xarray's side
of the one point where the references differ, not on NamedDims.jl's.

**The standard already has what a names layer calls.** The toy above turns a name into a
number and then does four things: reduces along an axis, reorders axes, adds an axis of
length one, and lets arithmetic repeat it. In the standard those are functions that take the
number of an axis. On the [coverage map](../../coverage/) today:

| What the layer needs | The standard's function | In nimarray |
| --- | --- | --- |
| reduce along an axis | `sum`, `mean` and the others, with `axis` | {statusOf("mean")} |
| put the axes in an order | `permute_dims` | {statusOf("permute_dims")} |
| add an axis of length one | `expand_dims` | {statusOf("expand_dims")} |
| pick positions along an axis | `take` | {statusOf("take")} |
| repeat along the new axis | broadcasting in `subtract` and the rest | planned, with the CPU backend |

Nothing new is asked of `Array`. A names layer written with only these is also a test of the
library that no test of ours makes yet: can a container be built on the standard's functions
alone? [Where arrays are used](../where-arrays-are-used/#who-speaks-the-standard) found that
containers are the next adopters of the standard in Python.

**The types already match.** A Zarr reader turns the bytes of a chunk into an array, so the
two must agree on what a `float32` is. Zarr's format 3 names {zarrTypes.len - 1} types and a
raw one; nimarray has the {ours.len} of the standard. All {oursInZarr.len} of ours are among
Zarr's, with the same names (compared when this page is built). Zarr has
{onlyZarrNames} besides.

What a Zarr reader needs from nimarray is one thing: an array made from bytes that already
exist, a type and a shape, without copying them. The roadmap's step on the C ABI is where
the array's memory becomes an interface, and *Where arrays are used* asked for the same
thing for another reason (its point 5).
"""

nbMermaid """
flowchart TD
  L["a labels library: coordinates, datasets"]
  N["a names layer: an Array and a name for each axis"]
  Z["a Zarr package: description, chunks, codecs, stores"]
  A["nimarray: Array, the standard's functions"]
  L --> N
  N -->|"calls the standard's functions"| A
  Z -->|"bytes, type, shape"| A
  Z -->|"dimension_names"| N
""", "Where each piece would sit. Only the bottom box is nimarray."

nbText: &"""
## The pieces, one by one

The sizes are measured, in other people's code. The last two columns are my judgement. A
codec is a dependency, and `src/` has none today (decision 0006): one more reason for Zarr
to be a package of its own.

| Piece | Its size elsewhere | Belongs in `Array`? | Where it would sit |
| --- | --- | --- | --- |
| Names for the axes | {size("NamedDims.jl")} lines (NamedDims.jl), {size("xarray", "namedarray")} (xarray) | no: a wrapper | on top of nimarray, after *The first thirty functions* |
| Labels, picking by label, alignment | {size("DimensionalData.jl")} lines (DimensionalData.jl) | no | a library of its own |
| Datasets and trees | part of the row above | no | the same library |
| Zarr's core: description and chunks | {size("Zarr.jl", "ZarrCore")} lines (Zarr.jl's core), {codeLines("zarrtoy.nim")} in the toy | no | a package beside nimarray |
| Codecs | a C library each | no | that package |
| Stores other than a folder | a package each in Zarr.jl | no | that package, later |
| Computing chunk by chunk (Dask) | a library | no | not planned |
| An array from existing bytes, no copy | small | **yes** | the step *The backend behind a C ABI*, already planned |

## The options

**A. Keep both out, and try each as a side quest (recommended).** Nothing is added to
`src/` and the public interface does not change. Two side quests go on the roadmap:

- *Axes with names*, which [Why so many dimensions?](../why-many-dimensions/) proposed, gets
  a sharper task: a names layer over the real `Array`, written only with the standard's
  functions, on the weather of that post, and a list of what the standard did not give it.
  It can start when *The first thirty functions* is done.
- *A real weather store*: read a published Zarr store of weather data into nimarray arrays.
  It can start when the CPU backend is done, and it tells us what "an array from bytes" must
  look like before the C ABI step fixes it.

After the two quests we know from our own code whether either deserves to become a package.
Cost: two posts, when their time comes.

**B. Names inside `Array`.** `Array` gets a list of names, and every function that takes
`axis` also takes a name. It is the most convenient for a user, and the closest to what
Pietro felt reading the weather example. It is also PyTorch's road: every function of the
standard needs a rule for the names of its result, the interface is no longer the
standard's, and the one project that tried did not finish. Cost: a rule and tests for each of
the standard's functions, for as long as the library grows.

**C. A names module in nimarray now.** Like A, but the layer is built at once as
`nimarray/named`, shipped and documented with the library. It gets names to users sooner.
But it is designed before the functions it stands on exist, and Pietro's own words in
decision 0015 apply: "no need for generality before making things work in specific cases". Cost: one build step now, and probably a rewrite.

**D. A small xarray and a Zarr package, as projects of their own.** The full thing: labels,
datasets, compressed stores in the cloud. This is what makes Nim usable for weather and
climate data, and it is months of work that has nothing to do with the goal of the first
milestone, logistic regression. Cost: two libraries. It is the natural next project if the
quests of option A go well, not a part of nimarray.
"""

nbNote("""
Recommendation: **A**. It changes nothing that is hard to undo, it uses the two ideas to
test the library, and it leaves B, C and D open with better information. The decision record
[0024](../../decisions/) proposes it, and waits for you.

A second, smaller question inside A: should the names layer use run-time names only (as
xarray and this post's toy), or try names in the type as NamedDims.jl does? My view is
run-time only, as the dtype and the backend are. The side quest can try the other in a fold.

**Pietro's answer** (24 December 2026): option A, "Keep out, try as side quests". Decision
[0024](../../decisions/) is accepted, and the two quests are on the
[roadmap](../../roadmap/): *Axes with names* and *A real weather store*. The smaller question
is left to the quest.
""", nkQuestion, "For Pietro: which option?")

nbText: &"""
## What was checked and what was not

- **Checked by running.** The toys on this page run when the page is built. The store the
  Zarr toy writes was read by zarr-python {answer("check_zarr.txt", "zarr-python version")},
  value by value. The list of data types is compared with nimarray's when the page is built.
- **Searched.** The standard's draft, its text and the signatures of its functions, for a
  name given to an axis: none.
- **Checked by reading.** xarray's design page, roadmap and source layout; the Zarr
  specifications of both formats; the READMEs and sources of NamedDims.jl, DimensionalData.jl,
  Zarr.jl and zarrs; PyTorch's page on named tensors in several versions; the standard's
  scope. Each at the commit in `sizes.json`, or on the day of this post.
- **Measured.** Lines of code, by `sizes.py`: lines that are not blank and not only a
  comment, tests left out. Rust keeps unit tests inside its source files, so zarrs is
  counted with them.
- **Not checked.** xarray was not run. Nothing here measures speed. I did not look for a
  Nim library that decompresses `zstd` or `blosc`, so "codecs mean C libraries" is what the
  other ecosystems do, not a survey of Nim. Zarr's site lists Zarr.jl as reading format 2
  only, while its repository has a file for format 3's metadata; I did not test it. Why
  PyTorch's page went away is not said anywhere I read.

## What this changes for nimarray

1. **Nothing in `src/`.** `Array` gets no names, no labels and no storage. Proposed as
   decision 0024, which waits for Pietro.
2. **The side quest *Axes with names* has a sharper task** on the roadmap: the layer on the
   real `Array`, with the standard's functions only, and what was missing.
3. **A new planned side quest, *A real weather store***, after the CPU backend.
4. **The C ABI step has a second customer.** An array from existing bytes, without a copy,
   is what a Zarr reader needs, besides what *Where arrays are used* found. Its roadmap entry
   says so now.
5. **`dimension_names` is the bridge.** If both quests are done, the store's names become
   the layer's names. The second quest should show it.

## Sources

xarray:

- [Overview: Why xarray?](https://docs.xarray.dev/en/stable/getting-started-guide/why-xarray.html),
  for what labels enable and the netCDF model.
- [Internal design](https://docs.xarray.dev/en/stable/internals/internal-design.html), for
  the four data structures and the lazy indexing classes.
- [Development roadmap](https://docs.xarray.dev/en/stable/roadmap.html), section *Labeled
  array without coordinates*.
- [Zarr encoding specification](https://docs.xarray.dev/en/stable/internals/zarr-encoding-spec.html),
  for `_ARRAY_DIMENSIONS` and `dimension_names`.
- Its source, [pydata/xarray](https://github.com/pydata/xarray).

Zarr:

- [The core specification of format 3](https://zarr-specs.readthedocs.io/en/latest/v3/core/index.html)
  and [of format 2](https://zarr-specs.readthedocs.io/en/latest/v2/v2.0.html).
- [The sharding codec](https://zarr-specs.readthedocs.io/en/latest/v3/codecs/sharding-indexed/index.html).
- [Implementations](https://zarr.dev/implementations/), the list on Zarr's site.
- [zarr-developers/zarr-python](https://github.com/zarr-developers/zarr-python),
  [JuliaIO/Zarr.jl](https://github.com/JuliaIO/Zarr.jl), [zarrs/zarrs](https://github.com/zarrs/zarrs).

Names and labels elsewhere:

- [invenia/NamedDims.jl](https://github.com/invenia/NamedDims.jl) and
  [rafaqz/DimensionalData.jl](https://github.com/rafaqz/DimensionalData.jl), their READMEs
  and sources.
- PyTorch, [Named Tensors](https://docs.pytorch.org/docs/2.12/named_tensor.html), the page of
  version 2.12, the last that has it.
- Unidata, [The NetCDF Data Model](https://docs.unidata.ucar.edu/netcdf-c/current/netcdf_data_model.html).
- The Array API standard, [Purpose and scope](https://data-apis.org/array-api/latest/purpose_and_scope.html).

In this devlog: [Where arrays are used](../where-arrays-are-used/),
[Why so many dimensions?](../why-many-dimensions/),
[How other languages do arrays](../how-other-languages-do-arrays/).
"""

nbSave
