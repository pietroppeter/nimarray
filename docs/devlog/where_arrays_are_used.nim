## devlog: 24 Dec 2026 F research.4 | Where arrays are used | Who in Python depends on NumPy and what an array is to each of them, from images to climate; who speaks the Array API standard; and the order of work this suggests for nimarray.
## kind: research
import std/[strutils, strformat, json, os, tables, sequtils, algorithm, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

# ------------------------------------------------------------------------------------- the data
# Four files beside this post, each written by a script that is there too:
#   libraries.json        the libraries, by area: what each is, by hand, with a source
#   pypi_deps.json        what the 15,000 most downloaded packages declare (pypi_deps.py)
#   survey.json           what each library's source does with NumPy (survey.py)
#   scipy_in_sklearn.json how much of SciPy scikit-learn uses (scipy_in_sklearn.py)
# Every number in the text is read from them.
let dataDir = docsDir / "devlog" / "data" / "where_arrays_are_used"
let libraries = parseFile(dataDir / "libraries.json")
let pypi = parseFile(dataDir / "pypi_deps.json")
let survey = parseFile(dataDir / "survey.json")
let sciSk = parseFile(dataDir / "scipy_in_sklearn.json")

let libs = libraries["libraries"].getElems
let surveyed = survey["libraries"]
let users = survey["users"].mapIt(it.getStr)
let numpyDeps = pypi["watch"]["numpy"]
let packages = pypi["packages"].getInt

func pct(part, whole: int): string = $int(round(100 * part / whole)) & "%"
func thousands(n: int): string = ($n).insertSep(',')
proc lib(name: string): JsonNode =
  for l in libs:
    if l["name"].getStr == name: return l
  raiseAssert "no library " & name
func mentions(s: JsonNode): int =
  ## How often a library's own code names the standard: the namespace hook, the helper that
  ## finds the namespace, and the standard's three packages.
  for key in ["__array_namespace__", "array_namespace(", "array_api_compat", "array_api_extra", "array_api_strict"]:
    result += s["protocols"][key].getInt

let withCApi = users.filterIt(surveyed[it]["c_api_files"].getInt > 0)
let speaking = users.filterIt(surveyed[it].mentions > 0)
let spread = survey["spread"]
let byClass = survey["uses_by_class"]
let allUses = byClass["standard"].getInt + byClass["renamed"].getInt + byClass["random"].getInt + byClass["outside"].getInt
let implementing = libs.filterIt(it{"standard"}.getStr == "itself").len
let wrapped = libs.filterIt(it{"standard"}.getStr == "wrapper").len
let unconfirmed = libs.filterIt(not it["confirmed"].getBool).mapIt(it["name"].getStr)
let notRequired = libs.filterIt(it["role"].getStr == "user" and pypi["libraries"][it["name"].getStr]["numpy"].getStr != "required").mapIt(it["name"].getStr)

proc classShare(names: openArray[string], cls: string): string =
  ## Of the places these libraries write a NumPy name, the share that falls in a class.
  var part, whole = 0
  for name in names:
    for c, n in surveyed[name]["by_class"]:
      whole += n.getInt
      if c == cls: part += n.getInt
  pct(part, whole)

nbText: &"""
nimarray began with two libraries in mind, SciPy and scikit-learn. Pietro asked to look
wider: what are arrays used for in Python, who depends on NumPy, what do they do with it, and
who has taken up the Array API standard besides those two. This post answers with counts:
the dependencies that {thousands(packages)} packages declare, and the source of {libs.len}
libraries read by a script.

## The findings, first

- **One package in nine needs NumPy.** Of the {thousands(packages)} most downloaded packages
  on PyPI, {thousands(numpyDeps["required"].getInt)} declare NumPy as a requirement
  ({pct(numpyDeps["required"].getInt, packages)}), and {numpyDeps["extra"].getInt} more offer
  it as an option. No other library on the watch list comes close: pandas has
  {pypi["watch"]["pandas"]["required"].getInt}, SciPy {pypi["watch"]["scipy"]["required"].getInt}.
- **An array is a different thing in each field, and the difference is the shape.** A sound
  is (samples, channels), a photo (height, width, 3), a satellite image (bands, rows,
  columns), a brain recording (epochs, channels, times), a weather forecast (time, level,
  latitude, longitude). Two dimensions are the exception, not the rule.
- **Most libraries ask NumPy for the same small set of things.** The {users.len} libraries
  that use arrays write {survey["distinct_names"].getInt} different NumPy names between them,
  but only {spread["half"]["names"].getInt} are used by half of them or more. Of those,
  {spread["half"]["standard"].getInt} are in the standard under the same name and
  {spread["half"]["renamed"].getInt} under another.
- **Many do not only call NumPy: they read its memory.** {withCApi.len} of the {users.len}
  have compiled code (C, C++, Cython, Rust) that uses NumPy's C interface. For them an array
  is a block of bytes with a known layout, and no list of functions can replace that.
- **The standard has few speakers yet.** Among the array libraries looked at,
  {implementing} implement it themselves and {wrapped} are reached through a wrapper. Among the {users.len} libraries that
  use arrays, {speaking.len} mention it in their code at all, and SciPy and scikit-learn
  both keep it behind a switch that is off by default.
- **xarray and Zarr are layers around an array, not arrays.** xarray gives the dimensions
  names and the positions labels. Zarr cuts an array in compressed pieces on a disk or in a
  cloud bucket. Both hand back a NumPy array in the end. They are explained
  [below](#xarray-and-zarr-from-the-ground-up).
- **For nimarray**: the order of the first functions can come from this count, `uint8` and
  `float32` matter as much as `float64`, and a documented memory layout matters as much as
  the functions. The list is at the [end](#what-this-changes-for-nimarray).

## How this was counted

Three scripts, kept with this post, each answering one question.

1. **Who declares NumPy?** `pypi_deps.py` takes the {thousands(packages)} most downloaded
   packages of the last thirty days
   ([hugovk's list](https://github.com/hugovk/top-pypi-packages), updated
   {pypi["list_updated"].getStr[0 .. 9]}) and reads from PyPI what the latest release of each
   requires. A requirement is *required* when pip always installs it and *optional* when it
   is behind an extra, as in `pip install dask[array]`.
2. **What do they do with it?** `survey.py` reads the source of {libs.len} libraries, chosen
   by hand to cover the areas below, from a clone of each repository. It uses Python's own
   parser to find every place a NumPy name is written through the module (`np.zeros`,
   `np.linalg.norm`), and looks for compiled code that uses NumPy's C interface and for the
   words of the standard. Tests, documentation and examples are left out.
3. **Two numbers the project started from**, checked by `scipy_in_sklearn.py` and by the
   survey: how much of SciPy scikit-learn uses, and how much of what the two ask of NumPy is
   in the standard.
"""

nbNote """
**Measured**: the declared dependencies, the counts of names, files and compiled sources.
**Read and written by hand**: what each library is, how it uses the array and the usual shape
of its arrays (`libraries.json`, with the page each sentence comes from). **Inferred**: the order of work at the end.

The survey cannot see a method called on an array (`a.sum()`, `a.reshape(2, 3)`, `a[1:]`),
because the parser does not know which variables are arrays. It counts each place a name is
written, not how often it runs. A package that needs NumPy only through another package is
not counted as declaring it. The choice of libraries is mine: it covers the fields, it is not
a sample.
""", nkInfo, "What is measured, and what is not"

nbText: &"""
## How many packages need NumPy

NumPy is the {numpyDeps["rank"].getInt}th most downloaded package, with
{thousands(numpyDeps["downloads"].getInt div 1_000_000)} million downloads in thirty days. The packages
ahead of it are plumbing: the tools that install packages and talk to cloud services. The
share that requires NumPy grows as the list goes down from the plumbing to the libraries
people choose:
"""

block:
  type Row = object
    first: string
    required, optional: int
    share: string
  var rows: seq[Row]
  for cut in ["100", "500", "1000", "2000", "4000", "8000", "15000"]:
    let r = numpyDeps["by_rank"][cut]
    rows.add Row(first: thousands(parseInt(cut)), required: r["required"].getInt,
                 optional: r["extra"].getInt, share: pct(r["required"].getInt, parseInt(cut)))
  let t = tabella(rows, rownameCol = "first"):
    tabHeader "Packages that declare NumPy", "among the first N by downloads"
    colsLabel:
      required: "require it"
      optional: "optional"
      share: "require it, %"
    optCssTheme()
  nbTable t

block:
  type Row = object
    library: string
    required, optional: int
  var rows: seq[Row]
  for name, w in pypi["watch"]:
    rows.add Row(library: name, required: w["required"].getInt, optional: w["extra"].getInt)
  rows.sort(proc (a, b: Row): int = cmp(b.required, a.required))
  let t = tabella(rows, rownameCol = "library"):
    tabHeader "The same count for other libraries", &"packages among the first {thousands(packages)} that declare each"
    colsLabel:
      required: "require it"
      optional: "optional"
    optCssTheme()
  nbTable t

nbText: &"""
Three things in this table are worth a second look.

- **Pillow, the image library, is required by {pypi["watch"]["pillow"]["required"].getInt} packages
  and does not itself need NumPy.** Neither do PyTorch, Polars, PyAV or SymPy. They work
  with NumPy arrays all the same, through a protocol and not through a dependency. More on
  that [below](#three-ways-to-depend-on-numpy).
- **The standard's own helper, array-api-compat, is required by
  {pypi["watch"]["array-api-compat"]["required"].getInt} packages**:
  {pypi["watch"]["array-api-compat"]["top_required"].mapIt(it.getStr).join(", ")}. The count
  is low also because SciPy and scikit-learn carry a copy inside themselves, which a
  declared dependency does not show.
- **CuPy is required by {pypi["watch"]["cupy"]["required"].getInt}.** A GPU array is something
  a package offers as an option ({pypi["watch"]["cupy"]["extra"].getInt} do), not something
  it can demand.
"""

nbFold "The first sixty packages that require NumPy":
  nbText numpyDeps["top_required"].mapIt("`" & it.getStr & "`").join(", ")

nbText: """
## What an array is, field by field

For each field: what the array holds there, then its libraries, each with what it declares
about NumPy and the usual shape of its arrays. The sentences are mine, and each name links to
the page or the file that says it.
"""

const areaText = {
  "Science and statistics": """
The field nimarray started from. Here an array is mostly a table of numbers, (samples,
features), or a vector. This is the two-dimensional world, and it is one field among many.""",
  "Images": """
A grey picture is a 2-D array of brightness. A colour picture has a third axis of length 3
(red, green, blue) or 4 (with alpha, the transparency). The numbers are usually `uint8`, one
byte from 0 to 255 per colour. Microscopes and medical scanners add depth and time, and the
same libraries then work on five axes.""",
  "Audio": """
A sound is a long list of samples: 44,100 numbers for each second of a CD, as `int16` in the
file and `float32` in memory. Stereo is a second axis of length 2. Analysis adds another: a
spectrogram says how loud each frequency is at each moment, a 2-D array (frequency, time).
The two libraries here do not agree on where the channels go: SoundFile puts them last,
librosa first.""",
  "Video": """
A video is a stack of pictures: (frames, height, width, 3). One second of full HD at 30
frames is 186 million bytes as an array, which is why video libraries decode a frame at a time
and hand each one over as an array.""",
  "Tables": """
A table is a set of columns, each a 1-D array with its own type. This is where NumPy's
arrays fit worst: text, dates and missing values are not numbers, and both pandas and Polars
now keep such columns in Arrow's memory format instead.""",
  "Plotting": """
A plot starts from arrays: every list or column given to Matplotlib is turned into one.
Drawing a picture is drawing an array, and the shape decides how: 2-D through a colour map,
(rows, columns, 3) as colours.""",
  "Weather and climate": """
The field with the most axes. A temperature forecast has a value for each time, each height
in the atmosphere, each latitude and each longitude, and often for each of fifty runs of the
model. The arrays are far bigger than memory, so they live in files (NetCDF, HDF5, Zarr) and
are read in pieces. The [next section](#xarray-and-zarr-from-the-ground-up) explains the two
libraries at the centre.""",
  "Maps": """
Two kinds of data. A raster is a picture of the ground from above, with one layer per band
of light the satellite measures: (bands, rows, columns). Rasterio's documentation points out
that image libraries order the same data as (rows, columns, bands), and gives two functions
to go from one to the other. Vector data is shapes (points, lines, polygons), and since
Shapely 2.0 an array holds the shapes themselves.""",
  "Astronomy": """
Images from a telescope are 2-D arrays, and a spectral cube adds wavelength as a third axis.
Astropy's contribution to the idea of an array is the unit: a `Quantity` is a NumPy array
that knows it is in metres or seconds.""",
  "Biology and medicine": """
Very different arrays under one roof: a matrix of cells by genes that is mostly zeros, a
brain scan in three dimensions and a fourth for time, electrical signals from a hundred
sensors, the positions of every atom of a protein at every step of a simulation.""",
  "Language and deep learning": """
Text becomes numbers, one vector per word, and models train on batches: (batch, tokens,
features) for text, (batch, channels, height, width) for images. The computing is done by
PyTorch or JAX; NumPy arrays are what goes in and what comes out.""",
  "Compilers": """
Numba is a special case: it does not use arrays so much as understand them. It compiles
Python code that works on NumPy arrays, so it has to know the array's layout in memory and
to reimplement NumPy's functions.""",
}.toTable

proc numpyWord(name: string): string =
  case pypi["libraries"][name]["numpy"].getStr
  of "required": "requires NumPy"
  of "extra": "NumPy is optional"
  else: "does not require NumPy"

block:
  for area in libraries["areas"]:
    let a = area.getStr
    if a notin areaText: continue      # the array libraries and the standard's tools come later
    var md = "### " & a & "\n" & areaText[a].strip & "\n\n"
    for l in libs:
      if l["area"].getStr != a: continue
      let name = l["name"].getStr
      md.add &"""- **[{name}]({l["source"].getStr})** ({numpyWord(name)}). {l["does"].getStr} {l["array"].getStr}"""
      if l["shape"].getStr.len > 0: md.add " *Usual shape: " & l["shape"].getStr & ".*"
      md.add "\n"
    nbText md

nbText: """
### The dimensions, side by side

The same list read the other way: for each number of dimensions, what it is somewhere.

| Dimensions | What it is, and where |
| --- | --- |
| 1 | The samples of a mono sound. A column of a table. A time series. |
| 2 | A table (samples, features). A grey image. A stereo sound (frames, channels). A spectrogram (frequency, time). A matrix (cells, genes). |
| 3 | A colour image (height, width, 3). A satellite image (bands, rows, columns). A brain scan (x, y, z). An experiment (epochs, channels, times). |
| 4 | A video (frames, height, width, 3). A batch of images (batch, channels, height, width). A forecast (time, level, latitude, longitude). A brain scan over time. |
| 5 and more | Microscopy (time, plane, row, column, channel). A forecast run fifty times (member, time, level, latitude, longitude). |

The order of the axes is a convention, and libraries disagree: channels last for a photo in
OpenCV, first for a batch in PyTorch; bands first in Rasterio; channels last in SoundFile,
first in librosa. Moving axes around (`permute_dims` in the standard) is everyday work.

The first axis is often not a direction in space. It is *which one*: which frame, which
band, which sample of the batch. That is the usual reason an array gains a dimension: there
were many of something that already was an array.

## xarray and Zarr, from the ground up

Both come from the weather and climate field, and both are answers to a problem that a
plain array has there.

### xarray: names for the axes

Take the temperatures of three cities over two days as a 2-D array. To read Rome on Tuesday
you must remember that days are axis 0 and cities axis 1, that Tuesday is position 1 and
Rome position 1. With four or five axes nobody remembers, and the mistake is silent: an
average over the wrong axis is still a list of plausible numbers.

[xarray](https://docs.xarray.dev/en/stable/user-guide/data-structures.html) wraps the array
and adds two things: a **name** for each axis (a *dimension*) and **labels** along each axis
(*coordinates*). Then code says what it means: `t.sel(city="Roma")`, `t.mean("time")`. A toy
version fits on the page. This is not xarray's code, only its idea:
"""

nbCode:
  type Labelled = object
    dims: seq[string]           # a name for each axis
    coords: seq[seq[string]]    # the labels along each axis
    data: seq[float]            # the plain array underneath, row by row

  func at(a: Labelled, where: openArray[(string, string)]): float =
    ## One value, found by the names. The order of `where` does not matter.
    var index = 0
    for i, dim in a.dims:
      var pos = -1
      for (d, label) in where:
        if d == dim: pos = a.coords[i].find(label)
      doAssert pos >= 0, "say where along " & dim
      index = index * a.coords[i].len + pos
    a.data[index]

  func mean(a: Labelled, dim: string): Labelled =
    ## The mean along the axis with this name, whichever position it has.
    let k = a.dims.find(dim)
    for i in 0 ..< a.dims.len:
      if i != k:
        result.dims.add a.dims[i]
        result.coords.add a.coords[i]
    result.data = newSeq[float](a.data.len div a.coords[k].len)
    for flat, value in a.data:
      var rest = flat
      var pos = newSeq[int](a.dims.len)
      for i in countdown(a.dims.high, 0):
        pos[i] = rest mod a.coords[i].len
        rest = rest div a.coords[i].len
      var target = 0
      for i in 0 ..< a.dims.len:
        if i != k: target = target * a.coords[i].len + pos[i]
      result.data[target] += value / a.coords[k].len.float

  let t = Labelled(dims: @["time", "city"],
                   coords: @[@["Mon", "Tue"], @["Trento", "Roma", "Palermo"]],
                   data: @[2.0, 9.0, 14.0,
                           4.0, 11.0, 15.0])
  echo t.at({"city": "Roma", "time": "Tue"})
  let perCity = t.mean("time")
  echo perCity.dims, " ", perCity.data
  echo perCity.at({"city": "Palermo"})

nbText: &"""
What xarray adds on top of this toy: labels that are numbers or dates (`sel(time="2026-12")`
takes a month), arithmetic that lines up two arrays by their labels and not by their
positions, groups (`groupby("time.season")`), and a `Dataset`, several arrays that share
dimensions, such as temperature and wind on the same grid.

How it relates to NumPy and to the standard:

- **xarray is not an array library.** It holds one. By default that is a NumPy array, and
  xarray requires NumPy (`{pypi["libraries"]["xarray"]["declares"].getStr}`) and pandas, whose
  indexes do the lookup by label.
- **The array inside can be another kind**: a Dask array for data bigger than memory, a
  sparse one, a CuPy one on a GPU, a Pint one with units. The documentation calls these
  [duck arrays](https://docs.xarray.dev/en/stable/user-guide/duckarrays.html): if it behaves
  like an array, xarray wraps it.
- **This is where the standard comes in.** To compute on the array inside without knowing
  its library, xarray asks it for its namespace, as the standard says. Its source does this
  in {surveyed["xarray"]["xp_files"].getInt} files. It also still uses NumPy's two older
  protocols, described [below](#three-ways-to-depend-on-numpy).
- **Named dimensions are not in the standard**, and not in NumPy. They are a layer above.

### Zarr: an array cut in pieces

A year of hourly temperatures on a grid of a quarter of a degree, the grid of the
[ERA5](https://confluence.ecmwf.int/display/CKB/ERA5%3A+data+documentation) record of past
weather, is 8,760 hours by 721 latitudes by 1,440 longitudes. As `float32` that is 36
billion bytes for one variable at one height. It does not fit in memory, and nobody wants all
of it: one person wants the map of one hour, another the whole year at one place.

[Zarr](https://zarr.readthedocs.io/en/stable/) is a file format for this. It cuts the array
in **chunks**, boxes of a fixed shape, compresses each one, and stores each as its own small
file, beside a small JSON file that says the shape, the type and the chunk shape. Reading a
part of the array means reading only the chunks that part touches. Because every chunk is a
separate file, the "disk" can be a cloud bucket, and many machines can read or write
different chunks at once.

The one decision is the shape of the chunks, and it depends on the question. Here is the
arithmetic, for the two people above and two ways of cutting:
"""

nbCode:
  const shape = [8760, 721, 1440]            # time, latitude, longitude
  const bytesPerValue = 4                    # float32

  func megabytes(chunk: openArray[int]): float = chunk.prod.float * bytesPerValue / 1e6

  func size(mb: float): string =
    if mb < 1000: mb.formatFloat(ffDecimal, 1) & " MB" else: (mb / 1000).formatFloat(ffDecimal, 1) & " GB"

  func chunksRead(chunk, first, last: openArray[int]): int =
    ## How many chunks hold the values from `first` to `last` (included) along each axis.
    result = 1
    for axis in 0 ..< chunk.len:
      result *= last[axis] div chunk[axis] - first[axis] div chunk[axis] + 1

  proc report(name: string, chunk: openArray[int]) =
    let map = chunksRead(chunk, [4000, 0, 0], [4000, 720, 1439])       # one hour, everywhere
    let series = chunksRead(chunk, [0, 300, 700], [8759, 300, 700])    # one place, all year
    echo name, ": a chunk is ", megabytes(chunk).size
    echo "  one map: ", map, (if map == 1: " chunk, " else: " chunks, "), size(map.float * megabytes(chunk))
    echo "  one place's year: ", series, (if series == 1: " chunk, " else: " chunks, "), size(series.float * megabytes(chunk))

  echo "the whole array: ", megabytes(shape).size
  report "a day of maps per chunk", [24, 721, 1440]
  report "a year of a small square per chunk", [8760, 16, 16]

nbText: &"""
The same data, and each way of cutting makes one question cheap and the other read
everything. That trade is the heart of the format. (The sizes are before compression, which
depends on the data.)

How it relates to NumPy and to the standard:

- **A Zarr array is on disk, and what you get from it is a NumPy array.** `z[4000]` reads
  the chunks, decompresses them and returns an ordinary array in memory. Zarr requires NumPy
  (`{pypi["libraries"]["Zarr"]["declares"].getStr}`), and its source does not mention the standard:
  it stores arrays, it does not compute on them.
- **The types are NumPy's.** The JSON says `float32` or `int16` and the byte order, so a
  chunk is exactly the memory of a small array, compressed.
- **Zarr is a specification as well as a library.** There are readers in C, Java,
  JavaScript, Julia and Rust. A reader needs to parse the JSON, decompress a chunk and say
  "these bytes are an array of this shape and type".
- **xarray and Zarr meet through Dask.** xarray opens a Zarr store as a Dask array with one
  task per chunk, so `ds.temperature.sel(time="2026-12").mean("time")` on a store in the cloud
  reads only the chunks it needs, a few at a time.
"""

nbMermaid """
flowchart TD
  Z["Zarr: chunks on a disk or in a bucket"]
  D["Dask: one small array per chunk, computed when asked"]
  X["xarray: names for the axes, labels for the positions"]
  N["NumPy: the array in memory"]
  Z -->|"read the chunks needed"| D
  D -->|"wrapped by"| X
  X -->|"the answer"| N
""", "Three layers around one idea. Each can be used without the others: Zarr alone returns NumPy arrays, and xarray alone wraps one."

nbText: &"""
## Three ways to depend on NumPy

"Depends on NumPy" hides three different relations, and they ask different things of a
library that wants to stand where NumPy stands.

**1. Calling its functions.** `np.zeros`, `np.concatenate`, `np.where`. This is what the
standard describes, and what another library can offer under the same names. Almost every
library here does it; the [next section](#what-they-ask-of-numpy) counts which names.

**2. Reading its memory.** A library with compiled code does not call `np.sum`. It asks
NumPy for the address of the numbers, their type, the shape and the strides, and loops over
the bytes in C. {withCApi.len} of the {users.len} libraries surveyed do this:
"""

block:
  type Row = object
    library: string
    files: int
    area: string
  var rows: seq[Row]
  for name in withCApi:
    rows.add Row(library: name, files: surveyed[name]["c_api_files"].getInt, area: lib(name)["area"].getStr)
  rows.sort(proc (a, b: Row): int = cmp(b.files, a.files))
  let t = tabella(rows, rownameCol = "library"):
    tabHeader "Compiled code that uses NumPy's C interface", "source files in C, C++, Cython or Rust"
    colsLabel:
      files: "files"
      area: "area"
    optCssTheme()
  nbTable t

nbText: &"""
This is the limit that SciPy and scikit-learn state in their own pages on the standard: a
function written in a compiled language works only on arrays that can be turned into
NumPy's and back. OpenCV is the plainest case: in Python its image type *is* the NumPy
array, and the conversion is in its C++ bindings, which are generated when it is built and
so are not in this count. For these libraries the interface is the layout in memory, not the names of the
functions.

**3. Passing for it.** Some objects are not NumPy arrays and want to be accepted as one.
Python and NumPy have grown several protocols for that, most of them a method with a double
underscore in its name that an object may have:

| Protocol | What the object says | Used by |
| --- | --- | --- |
| The buffer protocol, `__array_interface__` | "Here are my bytes, their type and shape" | Pillow, PyAV, SoundFile: this is how they need no NumPy |
| `__array__` | "Call this and I will make you a NumPy array" | pandas, xarray, PyTorch, most containers |
| `__array_ufunc__`, `__array_function__` | "When a NumPy function gets me, let me answer" | Dask, xarray, pandas, Astropy and Pint (units) |
| `__dlpack__` | "Here are my bytes, on this device" (also for GPUs) | PyTorch, JAX, CuPy, NumPy |
| `__array_namespace__` | "Here is the module with my functions" | the standard |

The first is how {notRequired.len} of the libraries here work with arrays without requiring
NumPy at all ({notRequired.join(", ")}). The third row is how Astropy's quantities and
xarray's labelled arrays go through NumPy's own functions and come out still themselves; it
is NumPy-only, and it is the mechanism the standard's `__array_namespace__` is meant to
replace with something simpler.

## What they ask of NumPy

The {users.len} libraries that use arrays write NumPy names in
{thousands(allUses)} places. NumPy's main namespace has
{sciSk["numpy_main_namespace"].getInt} names, and more in `linalg`, `fft` and `random`. The
libraries use {survey["distinct_names"].getInt} different names between them, and few are
used by many:
"""

block:
  type Row = object
    usedBy: string
    names, same, other, random, outside: int
  var rows: seq[Row]
  for (key, label) in [("three_quarters", "three quarters or more"), ("half", "half or more"), ("quarter", "a quarter or more")]:
    let s = spread[key]
    rows.add Row(usedBy: label, names: s["names"].getInt, same: s["standard"].getInt,
                 other: s["renamed"].getInt, random: s["random"].getInt, outside: s["outside"].getInt)
  let t = tabella(rows, rownameCol = "usedBy"):
    tabHeader "NumPy names, by how many libraries use them", &"of {users.len} libraries; and where each name stands in the standard"
    colsLabel:
      names: "names"
      same: "same name"
      other: "other name"
      random: "random"
      outside: "not in it"
    optCssTheme()
  nbTable t

nbText: &"""
*Same name* means the standard has it as NumPy spells it (`zeros`, `where`, `float32`).
*Other name* means the standard has the thing under another name or one short step away
(`concatenate` is `concat`, `np.array` is `asarray`, `np.ndarray` is the array object).
*Random* is `np.random`, which the standard leaves out. Counting places and not names, of
the {thousands(allUses)}: {pct(byClass["standard"].getInt, allUses)} same name,
{pct(byClass["renamed"].getInt, allUses)} other name, {pct(byClass["random"].getInt, allUses)}
random, {pct(byClass["outside"].getInt, allUses)} not in the standard.

The names most libraries use, first forty:
"""

block:
  type Row = object
    name: string
    libraries: int
    standard: string
  var rows: seq[Row]
  for n in survey["names"].getElems[0 ..< 40]:
    rows.add Row(name: n["name"].getStr, libraries: n["libraries"].getInt,
                 standard: (case n["class"].getStr
                            of "standard": "same"
                            of "renamed": n["standard_name"].getStr
                            of "random": "left out"
                            else: "not in it"))
  let t = tabella(rows, rownameCol = "name"):
    tabHeader "What most libraries ask of NumPy", &"the number of libraries, of {users.len}, whose own code writes the name"
    colsLabel:
      libraries: "libraries"
      standard: "in the standard"
    optCssTheme()
  nbTable t

block:
  var outside, random: seq[string]
  for n in survey["names"]:
    if n["libraries"].getInt * 4 >= users.len:
      if n["class"].getStr == "outside": outside.add "`" & n["name"].getStr & "` (" & $n["libraries"].getInt & ")"
    if n["class"].getStr == "random" and n["libraries"].getInt >= 6:
      random.add "`" & n["name"].getStr & "` (" & $n["libraries"].getInt & ")"
  nbFold &"The {outside.len} names outside the standard that a quarter of the libraries use":
    nbText outside.join(", ") & "\n\nIn brackets, the number of libraries. Many are about missing values (`nanmin`, `nan_to_num`), comparing with a tolerance (`allclose`, `isclose`), bytes (`frombuffer`), dates and text (`datetime64`, `str_`), and masked arrays (`ma`)."
  nbFold "The random names used by six libraries or more":
    nbText random.join(", ")

nbText: &"""
The types tell the same story as the shapes. `float64` is named by
{survey["names"].getElems.filterIt(it["name"].getStr == "float64")[0]["libraries"].getInt} of the
{users.len} libraries, `float32` by
{survey["names"].getElems.filterIt(it["name"].getStr == "float32")[0]["libraries"].getInt}, and `uint8`,
the byte of images, by
{survey["names"].getElems.filterIt(it["name"].getStr == "uint8")[0]["libraries"].getInt}. Outside
the thirteen types of the standard, `float16` is named by
{survey["names"].getElems.filterIt(it["name"].getStr == "float16")[0]["libraries"].getInt} and
`datetime64` by
{survey["names"].getElems.filterIt(it["name"].getStr == "datetime64")[0]["libraries"].getInt}.

### The two numbers the project started from

**"About 70% of the NumPy calls in SciPy and scikit-learn are in the standard."** Measured
here: of the places SciPy and scikit-learn write a NumPy name,
{classShare(["SciPy", "scikit-learn"], "standard")} are in the standard under the same name,
and {classShare(["SciPy", "scikit-learn"], "renamed")} more under another name. So the
number holds as a floor, and with the renamed ones it is higher. For all {users.len}
libraries the first share is {pct(byClass["standard"].getInt, allUses)}: SciPy and
scikit-learn are closer to the standard than the rest, which fits, since they are the ones
that rewrote code for it.

**"scikit-learn uses about a fifth of SciPy."** This one is not confirmed by a count of
names. SciPy {sciSk["scipy"].getStr} has {thousands(sciSk["scipy_public_names"].getInt)} public names in
the modules its documentation lists, and scikit-learn's Python code uses
{sciSk["used_by_sklearn"].getInt} of them, {pct(sciSk["used_by_sklearn"].getInt, sciSk["scipy_public_names"].getInt)}.
Where it uses SciPy is narrow:
"""

block:
  type Row = object
    package: string
    used, public: int
  var rows: seq[Row]
  for name, p in sciSk["by_package"]:
    if p["used"].getInt > 0: rows.add Row(package: "scipy." & name, used: p["used"].getInt, public: p["public"].getInt)
  rows.sort(proc (a, b: Row): int = cmp(b.used, a.used))
  let t = tabella(rows, rownameCol = "package"):
    tabHeader "What scikit-learn uses of SciPy", "public names its Python code imports or calls"
    colsLabel:
      used: "used"
      public: "of"
    optCssTheme()
  nbTable t

nbText: &"""
Sparse matrices, linear algebra and special functions make up most of it. The count leaves
out scikit-learn's Cython code, which calls SciPy's BLAS and LAPACK directly, so the true
share is a little higher, and a fifth may have been a count of packages or of lines. For the
roadmap the useful reading is the table: after the array, the parts of SciPy that
scikit-learn needs are `sparse`, `linalg` and `special`, in that order.

## Who speaks the standard

The earlier post on [the standard](../the-array-api-standard/) told how NumPy, SciPy and
scikit-learn took it up. This is the wider count. There are two sides: a library can
*implement* the standard (its arrays have the functions) or *accept* it (its code works on
any array that has them).

### Libraries that implement it
"""

block:
  var itself, wrapped: seq[string]
  for l in libs:
    if "standard" notin l: continue
    let note = l["standard_note"].getStr
    let line = "**" & l["name"].getStr & "**" & (if note.len > 0: " (" & note & ")" else: "")
    if l["standard"].getStr == "itself": itself.add line else: wrapped.add line
  nbText &"""
- **In the library itself** ({itself.len}): {itself.join(", ")}. Also ndonnx and mparray,
  which are on [array-api-compat's list](https://data-apis.org/array-api-compat/supported-array-libraries.html)
  and were not surveyed here.
- **Through the wrapper array-api-compat** ({wrapped.len}): {wrapped.join("; ")}.
- **Not at all**: TensorFlow and MXNet, as the earlier post found. Keras has its own
  NumPy-like layer, `keras.ops`, over the backend it runs on, and does not mention the
  standard in its source.

For the first group the check is in the source: each defines `__array_namespace__` on its
array. For the second, the array has no such method and array-api-compat supplies a
namespace from outside.

### Libraries that accept it

Of the {users.len} libraries that use arrays, {speaking.len} name the standard in their own
code: the method, the helper that finds the namespace, or one of the standard's packages.
"""

block:
  type Row = object
    library: string
    mentions, calls, files: int
  var rows: seq[Row]
  for name in speaking:
    let s = surveyed[name]
    rows.add Row(library: name, mentions: s.mentions, calls: s["xp_calls"].getInt, files: s["xp_files"].getInt)
  rows.sort(proc (a, b: Row): int = cmp(b.calls + b.mentions, a.calls + a.mentions))
  let t = tabella(rows, rownameCol = "library"):
    tabHeader "Code written for any array", "in each library's own source, tests left out"
    colsLabel:
      mentions: "names the standard"
      calls: "xp.f(...) calls"
      files: "in files"
    optCssTheme()
  nbTable t
  var md = "`xp.f(...)` is the convention for \"the function `f` of whichever library made this array\". What each does with it:\n\n"
  for row in rows:
    let l = lib(row.library)
    if "accepts" in l: md.add "- **" & row.library & "**: " & l["accepts"].getStr & "\n"
  nbText md

nbText: &"""
Two more, from the declared dependencies: of the {thousands(packages)} packages,
{pypi["watch"]["array-api-compat"]["required"].getInt} require array-api-compat (listed
[above](#how-many-packages-need-numpy)) and
{pypi["watch"]["array-api-strict"]["extra"].getInt} name array-api-strict as an option for
their tests ({pypi["watch"]["array-api-strict"]["top_extra"].mapIt(it.getStr).join(" and ")}).

What the count shows:

- **SciPy is far ahead**, with scikit-learn second. Between them they hold almost all the
  code written for any array, and both keep it behind a switch that is off by default.
- **The next adopters are containers**: xarray, AnnData, Pint, Astropy's units. A container
  holds somebody else's array and wants to compute on it without knowing whose it is, which
  is the very problem the standard solves.
- **The fields with the most dimensions have not moved.** No image, audio, video, plotting
  or map library here mentions the standard. pandas and Matplotlib do not. They take NumPy
  arrays, or anything that turns into one.
- **`xp` is older than the standard.** spaCy writes `xp.` in
  {surveyed["spaCy"]["xp_files"].getInt} files and never names the standard: there `xp` means
  "NumPy or CuPy", a convention from the GPU libraries that the standard later made general.
"""

nbNote &"""
Read for this post, on 24 December 2026: the PyPI metadata of the {thousands(packages)} most
downloaded packages ({pypi["errors"].getInt} could not be read); the source of {libs.len}
libraries at the commits recorded in `survey.json`; xarray's pages on its data structures
and on duck arrays; Zarr's user guide; array-api-compat's list of supported libraries; and,
for what each library does with the array and its usual shape, the page or file its name
links to.

**Not checked**: how often anything runs, since a count of places in source is not a count of
calls. Methods on arrays and indexing, which the parser cannot attribute. Whether the code
written for the standard in each library passes on arrays other than NumPy's. Libraries
outside PyPI, and private code, which is most of the code that uses NumPy. The ERA5 page
could not be opened by a script; the grid size is the well known one for a quarter of a
degree (180 / 0.25 + 1 by 360 / 0.25). The sentence on how the array is used was not found
on a page for {unconfirmed.join(" and ")}, and stands on knowledge of the library.
""", nkDone, "What was checked, and what was not"

nbText: &"""
## What this changes for nimarray

1. **The first functions can be picked by use.** The roadmap has a step called *The first
   thirty functions*. `survey.json` ranks every NumPy name by how many libraries use it, with
   its name in the standard. The {spread["half"]["names"].getInt} names used by half the
   libraries are a better first list than one made by hand: creation (`asarray`, `zeros`,
   `empty`, `arange`, `ones`, `full`, `linspace`), the reductions (`any`, `all`, `sum`,
   `mean`, `max`, `min`), `where`, `concat`, `isnan`, and the types.
2. **Types: `uint8` and `float32` are not second-class.** They are named by as many
   libraries as `float64`. A reference backend that is correct and fast only for `float64`
   would serve SciPy and miss images and sound. The thirteen types of the standard stay the
   limit: `float16`, dates and text are used, and they are a later question.
3. **Many dimensions from the first day.** Four and five axes are everyday in half the
   fields here. This is already the design; the examples and the tests should show it, not
   only matrices.
4. **Names for axes stay out of the array.** xarray shows that labelled dimensions are a
   layer that wraps an array, and that the layer can be written against the standard. If
   nimarray wants them one day, they are a second library on top.
5. **The memory layout is an interface too.** {withCApi.len} of {users.len} libraries read
   NumPy's memory from compiled code, and several of the most used work with arrays
   through a memory protocol alone. For a Nim array to be a common currency, other Nim code
   and C code must be able to read its bytes without copying. The roadmap's step on the C
   ABI covers the backend; this says the *array's* layout (pointer, type, shape, strides)
   should be documented and stable there too, with DLPack as the way out to Python.
6. **Outside the standard, a short list earns a place**: comparing with a tolerance
   (`allclose`, `isclose`, `array_equal`), the `nan` reductions, `frombuffer`, `pad`,
   `bincount`, `percentile` and `median`. The standard's own answer is a separate package,
   array-api-extra; nimarray can do the same with a module beside the standard's functions.
7. **Random numbers: two generators are in use.** `default_rng` (NumPy's newer generator,
   PCG64) is used by more libraries than `RandomState` (the Mersenne Twister). The roadmap
   plans the Mersenne Twister, which is what scikit-learn needs; the step should say whether
   PCG64 follows.
8. **After the array: `sparse`, `linalg`, `special`.** That is where scikit-learn leans on
   SciPy, and so the order for the SciPy side of the experiment.
9. **Reading a chunk of Zarr is a small thing an array library can do**: parse a JSON file,
   decompress, and view the bytes as an array. It would make a good side quest once the CPU
   backend exists, with a real weather file.
"""

nbNote """
The step *The first thirty functions* was planned before this count existed. I suggest that
its list is taken from `survey.json`: the names most libraries use, in the standard's
spelling, and that the roadmap says so.

Recommendation: yes. It replaces a guess with a measure, and it costs nothing: the step has
not started.

**Pietro's answer** (24 December 2026): yes, the recommended approach. The step
*The first thirty functions* on the [roadmap](../../roadmap/) now takes its list from the
ranking, and adds what a logistic regression needs beyond it. It is decision 0025, on the
[Decisions](../../decisions/) page.
""", nkQuestion, "For Pietro: pick the first functions from this ranking?"

nbText: """
## Sources

The counts:

- [top-pypi-packages](https://github.com/hugovk/top-pypi-packages), Hugo van Kemenade: the
  most downloaded packages, from PyPI's public download data
- PyPI's JSON API (for example [numpy](https://pypi.org/pypi/numpy/json)), for the
  dependencies each package declares
- The repositories of the libraries, listed with their commits in `survey.json`

xarray and Zarr:

- xarray: [Data structures](https://docs.xarray.dev/en/stable/user-guide/data-structures.html),
  [Working with numpy-like arrays](https://docs.xarray.dev/en/stable/user-guide/duckarrays.html)
- Zarr: [the user guide](https://zarr.readthedocs.io/en/stable/user-guide/), and
  [the specification](https://zarr-specs.readthedocs.io/en/latest/v3/core/index.html)
- [ERA5: data documentation](https://confluence.ecmwf.int/display/CKB/ERA5%3A+data+documentation), ECMWF

The standard:

- [array-api-compat: supported array libraries](https://data-apis.org/array-api-compat/supported-array-libraries.html)
- SciPy: [Support for the array API standard](https://docs.scipy.org/doc/scipy/dev/api-dev/array_api.html);
  scikit-learn: [Array API support (experimental)](https://scikit-learn.org/stable/modules/array_api.html)
- NumPy: [Interoperability with NumPy](https://numpy.org/doc/stable/user/basics.interoperability.html),
  on the protocols

Each library's entry above links the page its sentence was written from. The scripts and
their output are in the fold below.
"""

nbSave
