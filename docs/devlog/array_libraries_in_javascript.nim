## devlog: 26 Dec 2026 03:47 research.18 | Array libraries in JavaScript | There are many, and they work in three ways: views over a typed array in plain JavaScript, arrays that live inside WebAssembly, and handles to memory on a graphics card. How each is made, which projects depend on it, ten of them timed beside nimarray, and which one to wrap as a backend.
## kind: research
import std/[json, os, strformat, strutils, tables, algorithm, sequtils, math]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "array_libraries_in_javascript"

# ---- the measurement: the fastest pass of each library, case and size, and what it answered
var
  fastest: Table[string, float]
  answered: Table[string, string]
  machine: Table[string, string]
for line in readFile(here / "measured.txt").splitLines:
  let parts = line.split(" | ")
  if line.startsWith("# "):
    machine[parts[0][2 .. ^1]] = parts[1 .. ^1].join(", ")
  elif parts.len == 5:
    let key = parts[0 .. 2].join("|")
    let ns = parseFloat(parts[3])
    if key notin fastest or ns < fastest[key]: fastest[key] = ns
    answered[key] = parts[4]

var numpyAnswers: Table[string, string]
for line in readFile(here / "numpy_answers.txt").splitLines:
  let parts = line.split(" | ")
  if parts.len == 3 and not line.startsWith("#"): numpyAnswers[parts[0] & "|" & parts[1]] = parts[2]

const libraries = ["loop", "loop-array", "ndarray", "numjs", "stdlib", "mathjs", "ml-matrix", "numpy-ts", "tfjs-cpu",
                   "tfjs-wasm", "jax-js", "nimarray", "nimarray (C)"]
const shown = {"loop": "a loop over Float64Array", "loop-array": "a loop over Array", "ndarray": "ndarray",
               "numjs": "NumJs", "stdlib": "stdlib", "mathjs": "math.js", "ml-matrix": "ml-matrix",
               "numpy-ts": "numpy-ts", "tfjs-cpu": "TensorFlow.js, cpu (float32)",
               "tfjs-wasm": "TensorFlow.js, wasm (float32)", "jax-js": "jax-js, wasm", "nimarray": "nimarray, nim js",
               "nimarray (C)": "nimarray, C"}.toTable

proc time(library, which: string; size: int): float = fastest[[library, which, $size].join("|")]
proc ns(library, which: string; size: int): string =
  ## Nanoseconds an item, with as many digits as mean something.
  let x = time(library, which, size)
  if x >= 100: formatFloat(x, ffDecimal, 0) elif x >= 10: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)
proc call(library, which: string; size: int): string =
  ## Microseconds for one call.
  let x = time(library, which, size) * float(size) / 1000
  if x >= 10: $int(x + 0.5) elif x >= 0.1: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)
proc sameBits(library, which: string; size: int): bool =
  answered[[library, which, $size].join("|")] == numpyAnswers[which & "|" & $size]

type TimeRow = object
  library: string
  small, medium, large: float

proc timings(which: string; sizes: array[3, int]; title, subtitle: string) =
  var rows: seq[TimeRow]
  for library in libraries:
    rows.add TimeRow(library: shown[library], small: time(library, which, sizes[0]),
                     medium: time(library, which, sizes[1]), large: time(library, which, sizes[2]))
  let labels = [insertSep($sizes[0], ','), insertSep($sizes[1], ','), insertSep($sizes[2], ',')]
  let t = tabella(rows, rownameCol = "library"):
    tabHeader title, subtitle
    colsLabel:
      small: labels[0]
      medium: labels[1]
      large: labels[2]
    fmtNumber(["small", "medium", "large"], decimals = 2)
    colsWidth {"library": "40%", "small": "22%", "medium": "16%", "large": "22%"}
    optCssTheme()
  nbTable t

# ---- npm: releases, downloads, dependents
let npm = parseFile(here / "npm.json")
var packages: Table[string, JsonNode]
for library in npm["libraries"]: packages[library["name"].getStr] = library

proc december(name: string; year: int): int = packages[name]["decembers"][$year].getInt
proc growth(name: string): string = $int(round(december(name, 2026) / december(name, 2024)))
proc dependents(name: string): int = packages[name]["dependentPackages"].getInt
proc users(name: string; most = 5): string =
  ## The most downloaded packages whose latest version depends on `name`, as a sentence.
  var names: seq[string]
  for d in packages[name]["dependents"]:
    let who = d["name"].getStr
    if d["how"].getStr notin ["dependencies", "peerDependencies"]: continue
    if ["nolb", "everything-registry", "sub-chunk", "ohos-ports", "@types/"].anyIt(it in who): continue
    names.add "`" & who & "`"
    if names.len == most: break
  names.join(", ")

type NpmRow = object
  library, releases: string
  now, named: int

const listed = ["ndarray", "ndarray-ops", "numjs", "@stdlib/ndarray", "mathjs", "ml-matrix", "numpy-ts",
                "@tensorflow/tfjs-core", "onnxruntime-web", "@huggingface/transformers", "@jax-js/jax", "pyodide",
                "zarrita", "apache-arrow", "gl-matrix"]

let counts = parseFile(here / "counts.json")
let kernels = counts["tfjsKernels"]
let asked = npm["asked"].getStr
let nodeVersion = machine["node"]

nbText: &"""
Pietro asked: *we need to research how array libraries work in JavaScript. There are some, right?* There are, and more
than in most languages, because the language has no array of numbers with a shape and every project that needed one
made it. nimarray already runs in a browser (the reference backend compiles with `nim js`, decision 0008), so this
post reads the others from their source, asks npm who depends on each, runs ten of them beside nimarray, and ends
with which one to wrap as a second backend for JavaScript, the side quest Pietro proposed.

## What we found

- **The language gives one thing: the typed array.** A block of bytes and a view that says what the bytes are. It came
  from WebGL in 2010 and is the only array all the libraries agree on. Shape, strides, broadcasting and a function
  for the whole array are left to libraries. Two things that would have helped were proposed and given up: vector
  instructions (2017, left to WebAssembly) and operator overloading (2023).
- **The libraries work in three ways.** A view over a typed array, computed in plain JavaScript (ndarray, NumJs,
  stdlib). An array that lives inside the memory of a WebAssembly module, where compiled loops with vector
  instructions run (numpy-ts, a backend of TensorFlow.js, NumPy itself in Pyodide). A handle to memory on the graphics
  card, read back with a wait (TensorFlow.js, ONNX Runtime Web, jax-js).
- **What projects depend on is not a NumPy.** The most used are the smallest: ndarray, which is a view and little else
  ({dependents("ndarray")} packages name it), a matrix with two axes (ml-matrix), and programs that run a trained model.
  The libraries that set out to be NumPy for JavaScript have {dependents("numjs")} (NumJs), {dependents("@stdlib/ndarray")} (stdlib's
  ndarray) and {dependents("numpy-ts")} (numpy-ts).
- **JavaScript has nobody to free memory, and each library pays for it its own way.** A typed array is collected
  like any object, and making one costs about half a microsecond. Memory in WebAssembly or on a graphics card is not
  collected: TensorFlow.js asks for `dispose` or `tidy`, jax-js counts references by hand (`x.ref`), numpy-ts asks
  the collector to tell it.
- **Measured in Node {nodeVersion}:** on ten numbers nimarray is, with math.js, the lightest library to call ({call("nimarray", "add", 10)} µs for
  `a + b`, where numpy-ts takes {call("numpy-ts", "add", 10)} and jax-js {call("jax-js", "add", 10)}). On a million, the two that compute in
  WebAssembly win by far: numpy-ts adds in {ns("numpy-ts", "add", 1000000)} ns a number where nimarray takes
  {ns("nimarray", "add", 1000000)}, and its product of two tables of 300 is as fast as nimarray compiled to C.
- **Only two give NumPy's digits for a sum: stdlib and nimarray.** The others add from the first number to the last,
  or in the order their vector instructions like.
- **The one to wrap is numpy-ts**, with jax-js after it for the graphics card. The reasons are at the end.

## What the language gives: a block of bytes and a view

An ordinary `Array` of JavaScript holds anything: numbers, strings, other arrays. A *typed array* holds numbers of one
kind, one after the other in memory. It is made of two objects. An `ArrayBuffer` is the block of bytes, and it cannot
be read. A view, such as `Float64Array`, says what the bytes are: which kind of number, from which byte, how many.
"""

nbText: """
```js
const bytes = new ArrayBuffer(48);                   // 48 bytes, all zero
const all = new Float64Array(bytes);                 // read as 6 floats of 8 bytes
const tail = new Float64Array(bytes, 16, 4);         // the same bytes, from the third float on
tail[0] = 2.5;
console.log(all[2]);                                 // 2.5: two views, one memory
const halves = new Float32Array(bytes);              // the same bytes again, as 12 floats of 4 bytes
```
"""

nbText: &"""
That is already a small part of what NumPy's array is: a buffer, a dtype, an offset and a length, and views that
share memory. What is missing is everything with more than one axis. A view has no shape, its step is always one
item, and `all + tail` is not an addition of arrays: it turns both into text and joins them.

There are twelve kinds of view today, and the list is close to NumPy's dtypes: whole numbers of 8, 16 and 32 bits
with and without a sign (and one of 8 bits that clamps, for pixels), of 64 bits as `BigInt64Array` and `BigUint64Array` (their items are `BigInt`s, not numbers),
floats of 32 and 64 bits and, since ECMAScript 2025, of 16. There is no complex one and no bool.

Typed arrays were not designed for numerical work. They come from WebGL, which had to hand vertices and pixels to
a graphics card and could not do it with arrays of anything. On 13 May 2010 Arun Ranganathan of Mozilla wrote to
the committee of the language:

> Browser vendors participating in the WebGL WG intend to implement the "Typed Arrays" specification, allowing for
> greater manipulation of binary data [...] The draft specification (a work in progress) resides at Khronos, which
> is typically an unusual home for something integral to the rest of the web platform. [...] it would be useful if
> Typed Arrays were taken on as a work item by TC-39, for more general inclusion in JavaScript.

They entered the language with ECMAScript 2015. What came after is mostly about memory, not about arrays: memory
shared between threads (`SharedArrayBuffer`, 2017), buffers that grow (2024), `Float16Array` (2025), and in 2026
`Math.sumPrecise`, a sum of floats that is rounded once, at the end.

Three years after that message, Mikola Lysenko started ndarray and listed what the language still lacked for
numbers:

> No pass-by-value for non-primitive data types. No way to control memory alignment for members of objects. No way
> to restrict references to pointers/prevent aliasing. No way to ensure arrays of objects are allocated in place.
> No operator overloading. No array operations. No SIMD instructions and data types.

Thirteen years later the list stands, and two of its lines were tried and closed:

| Proposal | What it was | How it ended |
| --- | --- | --- |
| SIMD.js | Vector instructions (four floats added at once) as values of the language | Taken out of the process in 2017: "implementers have found that implementing and optimizing for this case reliably creates a lot of complexity, and have made the decision to focus instead on delivering WebAssembly and SIMD instructions in WASM" |
| Operator overloading | `a + b` for a library's own types | Withdrawn in 2023: "implementation cost and complexity outweighed the expected benefit" |
| Typed Objects | Structs laid out in memory | Abandoned, "waiting for WebAssembly requirements to become clearer" |

So in JavaScript no library can make `a + b` add two arrays, and fast loops with vector instructions exist only
inside WebAssembly. Both facts shape every library below.
"""

nbNote("""
In Nim an operator is a procedure, so `a + b` adds two arrays also when the program is compiled to JavaScript: the
compiler turns it into a call. And a `seq[float]` of Nim is an ordinary `Array` there, not a typed array. nimarray
keeps its numbers in one (`compat/numbers.nim`). The measurement below says what that choice costs and saves.
""", nkNim, "nimarray, compiled to JavaScript")

nbText: &"""
## Three ways to make an array

| Where the numbers are | Who computes | Libraries | An answer is read |
| --- | --- | --- | --- |
| In a typed array (or in nested `Array`s) | Loops in JavaScript | ndarray, NumJs, stdlib, math.js, ml-matrix | at once |
| In the memory of a WebAssembly module | Compiled loops, with vector instructions | numpy-ts, TensorFlow.js (wasm), jax-js (wasm), NumPy in Pyodide | at once, sometimes with a copy |
| On the graphics card | Shaders, through WebGL or WebGPU | TensorFlow.js, ONNX Runtime Web, jax-js | after a wait (`await`) |

The first family is the one nimarray's reference backend belongs to. The next sections read one or two libraries of
each from their source.

## ndarray: four fields, and code written while the program runs

[ndarray](https://github.com/scijs/ndarray) (Mikola Lysenko, February 2013) is the oldest that is still everywhere.
Its whole idea is in its README: "ndarrays provide higher dimensional views of 1D arrays", and a view "has exactly 4
variables": `data`, `shape`, `stride` and `offset`. An item is at `data[offset + stride[0] * i + stride[1] * j]`.
It is NumPy's strided array and nimarray's (decision 0021: strides count items, as here), in {counts["ndarrayLines"].getInt} lines.

It has one unusual trait. JavaScript engines are fast on objects whose fields never change kind, so ndarray does not
have one class: it *writes the source of a class* for each dtype and number of axes the first time one is needed,
and compiles it with `new Function`. This is what it wrote for a `float64` view with two axes, printed from a running
program:
"""

proc piece(file, first, last: string): string =
  ## The lines of a file from the one that starts with `first` to the one before the line that starts with `last`.
  var on = false
  for line in readFile(here / file).splitLines:
    if line.startsWith(first): on = true
    elif on and last.len > 0 and line.startsWith(last): break
    if on: result.add line & "\n"
  doAssert result.len > 0, file & ": " & first

nbText: "```js\n" & piece("generated.txt", "function View2dfloat64", "// the loop").strip & "\n```"

nbText: """
A transpose swaps two strides and copies nothing. What ndarray does not have is any arithmetic. That is in other
packages: [cwise](https://github.com/scijs/cwise) takes the body of a loop as text and compiles the loop around it,
once for each combination of dtypes and memory orders it meets, and
[ndarray-ops](https://github.com/scijs/ndarray-ops) is a list of such bodies (`add`, `mul`, `exp`, ...). This is the
loop cwise wrote for `a += b` on two such views:
"""

nbText: "```js\n" & piece("generated.txt", "-----Generated cwise routine", "----------").strip & "\n```"

nbText: &"""
Two pointers walk the two buffers, and each axis adds its own step: the same loop nimarray's `pairs` runs
(`backends/cpu.nim`), written by a program and not by a template. Three things follow from the design:

- **No broadcasting and no promotion.** The wrapper cwise writes around that loop throws `Arrays do not all have the
  same shape!`. An answer goes into an array the caller made (`ops.add(dest, a, b)`), of the dtype the caller chose.
- **A page with a strict content security policy cannot use it**, because `new Function` is `eval`.
- **It is a currency more than a library.** Its wiki lists 46 modules that take and give ndarrays (images, signals,
  sorting, sparse matrices), each a package of its own.

[NumJs](https://github.com/nicolaspanel/numjs) (its last release is of 2021, and a fork,
[@d4c/numjs](https://github.com/grimmerk/numjs), goes on) puts NumPy's names on top of those packages: `nj.array`,
`a.add(b)`, `a.dot(b)`, with eight dtypes.

## stdlib: NumPy's model, loops written by hand

[stdlib](https://github.com/stdlib-js/stdlib) is a standard library for numerical work in JavaScript, and its
`ndarray` is the closest to NumPy's in its data. The constructor takes `dtype, buffer, shape, strides, offset, order`
and keeps flags for row-major and column-major contiguity and for read-only, as NumPy does. It has complex dtypes
(the buffer is a float array of pairs, read through accessors: what nimarray does, decision 0052), casting rules,
promotion and broadcasting.

Where ndarray generates loops, stdlib writes them out. The folder of its unary loop has a file for each number of
axes from 0 to 10, one more for any number of axes, a second form of each for buffers read through accessors, and
from two axes on a third and a fourth that go in blocks to fit the cache: {counts["stdlibUnaryLoops"].getInt} files for "apply a function to each
item". Under it is
BLAS written in JavaScript, on strided typed arrays (`ddot`, `dgemm`), with C and WebAssembly builds of some.

What it has little of, in the release measured here (0.4.1), is functions of whole arrays: adding two ndarrays means
handing a function of two numbers to its `binary` loop, which calls it for every item.

## numpy-ts: arrays inside WebAssembly

[numpy-ts](https://github.com/dupontcyborg/numpy-ts) (Nicolas Dupont; first release in October 2025) is the newest
attempt at a whole NumPy: {counts["numpyTsFunctions"].getStr} by its own count, checked against NumPy 2.4. It has
{counts["numpyTsDtypes"].getInt} dtypes, complex and 64-bit whole numbers included, views with strides, broadcasting, NumPy's promotion, and no dependency.

It is fast because its arrays do not live in JavaScript's memory. It asks for one block of WebAssembly memory when
it starts (256 MiB unless told otherwise, and never grown, so that views into it stay valid), keeps its own
allocator there, and each array is a typed array view into that block. A function such as `add` then looks at the
dtype and the size and, above a threshold (32 items for `add`), calls a kernel compiled from Zig with vector
instructions: one kernel for each dtype, `add_f64`, `add_f32`, `add_i64` and so on. Nothing is copied on the way in
or out, because the numbers were already there. Below the threshold, or when the block is full, it falls back to a
loop in JavaScript.

In 2013, under his post, Lysenko was asked why ndarray did not compile to asm.js, the ancestor of WebAssembly. He
answered: "In order to make ndarrays work in asm.js, they would need a custom allocator that is tied to some shared
asm.js heap. This is not unmanageable, but it is complicated." numpy-ts is that allocator, twelve years later.

The project says how it was written: its [AI disclosure](https://github.com/dupontcyborg/numpy-ts/blob/main/docs/latest/guides/ai-disclosure.mdx)
states that Claude wrote first versions of the functions and tests in the first months, and that the architecture
and the WebAssembly kernels were done by hand.

## TensorFlow.js: a tensor is a ticket

[TensorFlow.js](https://github.com/tensorflow/tfjs) (Google, 2018) was made for neural networks on the graphics
card of a browser, and its array shows it. A `tf.Tensor` holds no numbers: it has a shape, a dtype and a `dataId`,
a ticket for data that a *backend* owns. There are four backends, each with its own kernels: {kernels["cpu"].getInt} for plain JavaScript,
{kernels["webgl"].getInt} for WebGL, {kernels["webgpu"].getInt} for WebGPU and {kernels["wasm"].getInt} for WebAssembly.
An operation looks its kernel up by name in a registry for the backend that is on. It is nimarray's design of
backends (decision 0015) with more kernels and no concepts.

Three things are unlike NumPy:

- **Five dtypes**: `float32`, `int32`, `bool`, `complex64` and `string`. No `float64`: WebGL has none.
- **A tensor never changes** and has no views: a slice is a new tensor.
- **Reading waits, and memory is freed by hand.** `await t.data()` gives a typed array when the graphics card has
  finished. A texture is not collected with the object that names it, so a program calls `t.dispose()`, or wraps its
  work in `tf.tidy(...)`, which disposes of everything made inside but what is returned.

Its last release on npm, 4.22.0, is of October 2024, and the repository still takes fixes.
[ONNX Runtime Web](https://github.com/microsoft/onnxruntime) (Microsoft) is where running models went: it has a
tensor too (data, dims, and a `location` that is `cpu`, `texture`, `gpu-buffer` or `ml-tensor`), but no operations a
user calls. It runs a graph saved in a file. [transformers.js](https://github.com/huggingface/transformers.js)
stands on it and, since a program around a model still needs `mean` and `slice`, has one more array class of its
own, with PyTorch's names.

## jax-js: a compiler, and references counted by hand

[jax-js](https://github.com/ekzhang/jax-js) (Eric Zhang, 2025) is JAX rewritten in JavaScript, with NumPy's names:
"it translates array operations into a compiler representation, then synthesizes kernels in WebAssembly and
WebGPU". Operations are recorded, joined and compiled when an answer is read, which is what nimarray's `bkTape`
does as a toy and `oneLoop()` does on Nimony. It has `float64` (not on WebGPU, where the hardware lacks it),
gradients, `jit` and `vmap`.

Its README is the clearest on what memory costs in this language:

> Python ML libraries override the `__del__()` method to free memory, but JavaScript has no such API for running
> object destructors. This means that you have to track references manually.

So every function of jax-js *takes ownership* of its arguments, and an array that is used again must be passed as
`x.ref`:
"""

nbText: """
```js
// Bad: uses `x` twice, decrementing its reference count twice.
function foo_bad(x, y) { return x.add(x.mul(y)); }

// Good: the first usage of `x` is `x.ref`, adding +1 to refcount.
function foo_good(x, y) { return x.ref.add(x.mul(y)); }
```
"""

nbText: &"""
## How a formula is typed, and who frees the answer

| Library | `a * b + c` | The memory of an answer |
| --- | --- | --- |
| ndarray | `ops.mul(r, a, b); ops.addeq(r, c)` into an `r` made before | collected with the object |
| NumJs | `a.multiply(b).add(c)` | collected |
| stdlib | `binary([a, b, r], mul); binary([r, c, r], add)` | collected |
| math.js | `math.add(math.dotMultiply(a, b), c)` | collected |
| numpy-ts | `np.add(np.multiply(a, b), c)` or `a.multiply(b).add(c)` | freed when the collector says the object is gone, or by `dispose()`, or by `using` |
| TensorFlow.js | `tf.tidy(() => tf.add(tf.mul(a, b), c))` | by `dispose()` or `tidy` |
| jax-js | `np.add(np.multiply(a.ref, b.ref), c.ref)` | references counted by hand |
| nimarray | `a * b + c` | collected: on JavaScript an `Array` is an object like any other |

numpy-ts frees through a `FinalizationRegistry`, a part of the language since 2021 that calls a function some time
after an object was collected. The language promises neither when nor whether, so a loop that makes large arrays
can fill the 256 MiB before the collector has run, and the library then warns once and goes on in plain JavaScript.

This matters for a backend of nimarray. An `Array` is a reference (decision 0023), and on the JavaScript target Nim
leaves references to the collector and calls no destructor for what they hold. `destructor.nim`, in this post's
folder, checks it. Compiled to C it prints `destroyed 2`; compiled to JavaScript it prints:
"""

nbText: "```text\n" & readFile(here / "destructor.txt").strip & "\n```"

nbText: &"""
So nimarray, on JavaScript, cannot tell a library that an array is no longer needed. A library that frees by itself
can be wrapped. One that wants `dispose()` or counted references cannot, short of a registry of our own.

## Which projects depend on them

npm knows for every package which others name it, and [ecosyste.ms](https://packages.ecosyste.ms) serves the list.
Asked on {asked}. "Named by" counts every package that lists the library in any way, tests included, so it is an
upper bound. The releases are the years of the first and of the latest. The downloads are those of 1 to 25 December
2026, in thousands. `@tf` is `@tensorflow` and `@hf` is `@huggingface`.
"""

block:
  var rows: seq[NpmRow]
  for name in listed:
    let p = packages[name]
    rows.add NpmRow(library: name.replace("@huggingface/", "@hf/").replace("@tensorflow/", "@tf/"),
                    releases: p["first"].getStr[0 .. 3] & " to " & p["released"].getStr[0 .. 3],
                    now: (december(name, 2026) + 500) div 1000,
                    named: p["dependentPackages"].getInt)
  let t = tabella(rows, rownameCol = "library"):
    tabHeader "Array libraries on npm", "releases, thousands of downloads in December 2026, packages that name it"
    colsLabel:
      releases: "releases"
      now: "downloads"
      named: "named by"
    fmtInteger ["now", "named"]
    colsWidth {"library": "34%", "releases": "24%", "now": "22%", "named": "20%"}
    optCssTheme()
  nbTable t

nbText: &"""
And the most downloaded packages whose latest version lists each as a dependency or as a peer (checked one by one
in npm's registry, because a package that left years ago is still on the list):

- **ndarray**: {users("ndarray", 7)}. Images and 3D models: pixels read from a file are an ndarray
  (`get-pixels`), and so are the textures of a glTF model. `ndarray-ops` is under {users("ndarray-ops", 5)}.
- **ml-matrix**: {users("ml-matrix", 6)}. The statistics of the ml.js family, and the layout of graphs.
- **math.js**: {users("mathjs", 5)}. Mostly for its expressions and units, not its matrices.
- **TensorFlow.js** (its core): {users("@tensorflow/tfjs-core", 6)}. Faces, bodies and objects in a camera's picture.
- **ONNX Runtime Web**: {users("onnxruntime-web", 4)}. And transformers.js in turn is named by
  {dependents("@huggingface/transformers")} packages.
- **Pyodide** (Python and NumPy compiled to WebAssembly): {users("pyodide", 5)}. Notebooks, and agents that run Python.
- **zarrita** (reads Zarr arrays): {users("zarrita", 5)}. Maps and microscopes.
- **NumJs**: {users("numjs", 4)}, a few hundred downloads a month each or fewer.
- **numpy-ts**: {users("numpy-ts", 4)}. **jax-js**: {users("@jax-js/jax", 3)}. Both are a year old.
- **stdlib's ndarray**: nothing outside stdlib's own packages and ports of them.

What this says:

1. **The array people depend on is a small one.** ndarray is a view type with no arithmetic, and it is under
   {dependents("ndarray")} packages because it is small enough to be a common currency. The lesson nimarray took
   from the Array API standard (an interface, not a library) is the one npm teaches from the other side.
2. **Arrays in JavaScript mostly carry pixels, models and tiles**, not statistics. The two apart, `gl-matrix`
   (vectors of 2 to 4 numbers for graphics) and `apache-arrow` (columns of a table), are the largest of all.
3. **Nobody yet depends on a NumPy for JavaScript.** Three were written with care, and none has passed sixty
   dependents. Whoever needs NumPy in a browser has so far taken NumPy itself, in Pyodide.
4. **Do not read much into the downloads.** Since December 2024 those of `ndarray` grew {growth("ndarray")} times, those of math.js {growth("mathjs")}, and those
   of `ndarray-ops`, whose last release is of 2014, {growth("ndarray-ops")} times. That looks like machines installing more than people
   choosing.

## Ten libraries, timed beside nimarray

Five small cases on `float64`, each making a new array for its answer: `a + b`, `a * b + c`, `exp(a)`, `sum(a)` on
10, 1,000 and 1,000,000 numbers, and the product of two square tables with a side of 10, 100 and 300. Every library
gets the same numbers. Each library, case and size runs in a process of its own in Node {nodeVersion} on one core of
a shared machine ({machine["machine"]}), for five rounds of at least 10 ms, twice; the fastest round counts. The
times are nanoseconds for each number of the answer (for a product, for each multiplication).
`bench.mjs` and `measure.sh`, folded at the end of the page, are the whole method.

Beside the libraries there are two loops written by hand, over `Float64Array` and over `Array`, which say what plain
JavaScript can do, and nimarray compiled to C, which says what the machine can do. TensorFlow.js computes in
`float32`, so its numbers are for half the bytes. jax-js computes when an answer is read, so its cases read it.
"""

timings("add", [10, 1000, 1000000], "a + b", "nanoseconds a number, by how many numbers")
timings("matmul", [10, 100, 300], "The product of two tables", "nanoseconds a multiplication, by the side of the tables")
timings("sum", [10, 1000, 1000000], "sum(a)", "nanoseconds a number, by how many numbers")

nbFold "The other two cases: a * b + c, and exp(a)":
  timings("formula", [10, 1000, 1000000], "a * b + c", "nanoseconds a number, by how many numbers")
  timings("exp", [10, 1000, 1000000], "exp(a)", "nanoseconds a number, by how many numbers")

nbText: &"""
What the numbers say:

- **Making a typed array is dear.** The loop over `Float64Array` takes {call("loop", "add", 10)} µs to add ten numbers
  and the same loop over `Array` {call("loop-array", "add", 10)}: the difference is the cost of asking for a typed
  array. On a million numbers the two loops are equal ({ns("loop", "add", 1000000)} and {ns("loop-array", "add", 1000000)} ns).
  The step The reference CPU backend kept a `seq` on JavaScript for this reason, and it holds.
- **For a small array, nimarray is the lightest library**, with math.js ({call("nimarray", "add", 10)} and {call("mathjs", "add", 10)} µs a call). The ones that cross
  into WebAssembly pay for the crossing: numpy-ts {call("numpy-ts", "add", 10)} µs, TensorFlow.js on wasm
  {call("tfjs-wasm", "add", 10)}, jax-js {call("jax-js", "add", 10)}, which compiles and reads back.
- **For a large one, WebAssembly wins by three to ten times.** numpy-ts adds a million numbers in
  {ns("numpy-ts", "add", 1000000)} ns each, as fast as nimarray on C ({ns("nimarray (C)", "add", 1000000)}), where the best
  loop in JavaScript takes {ns("loop", "add", 1000000)}. Its product at a side of 300 takes {ns("numpy-ts", "matmul", 300)} ns a
  multiplication, nimarray on C {ns("nimarray (C)", "matmul", 300)}, and every library in plain JavaScript between
  {ns("ml-matrix", "matmul", 300)} and {ns("mathjs", "matmul", 300)}.
- **nimarray in JavaScript is with ndarray and NumJs on a thousand numbers, and behind them on a million**:
  {ns("nimarray", "add", 1000000)} ns against {ns("ndarray", "add", 1000000)} for `a + b`, and {ns("nimarray", "formula", 1000000)} against
  {ns("ndarray", "formula", 1000000)} for `a * b + c`. The loop over `Array` shows it is not the `seq`.
  And `exp` takes {ns("nimarray", "exp", 1000)} ns at a thousand where the others take about {ns("ndarray", "exp", 1000)}. Neither was looked into here.
- **Libraries that call a function for each number are slow whatever they are**: stdlib's loop takes
  {ns("stdlib", "exp", 1000000)} ns for `exp` where a loop around `Math.exp` takes {ns("loop", "exp", 1000000)}, and math.js and
  ml-matrix pay for nested arrays.

### The same digits as NumPy?

Each run also sums its answer up, and `numpy_answers.py` asks NumPy 2.5.5, the one of nimarray's pin, for the same sums. For `sum(a)` itself:

| Library | 1,000 numbers | 1,000,000 numbers |
| --- | --- | --- |
"""  & libraries.filterIt(it notin ["tfjs-cpu", "tfjs-wasm", "nimarray (C)"]).mapIt(
  "| " & shown[it] & " | " & (if sameBits(it, "sum", 1000): "NumPy's" else: "other digits") & " | " &
  (if sameBits(it, "sum", 1000000): "NumPy's" else: "other digits") & " |").join("\n") & &"""


NumPy adds floats in pairs, so its error grows slowly, and nimarray copies its order (`pairwiseSum`). stdlib's
`sum` does the same. A loop from the first number to the last agrees on a thousand numbers by luck and not on a
million, and numpy-ts most likely adds in the order of its vector instructions (its kernel was not read). numpy-ts says it is "validated against NumPy",
and it is, within a tolerance: its sum of a million is {answered["numpy-ts|sum|1000000"]} where NumPy's is
{numpyAnswers["sum|1000000"]}.

## What was checked and what was not

- Read from source, at the commits `counts.json` lists: ndarray, cwise, ndarray-ops, NumJs and its fork,
  numpy-ts, stdlib's `ndarray` and `blas`, math.js, ml-matrix, TensorFlow.js's core and backends, jax-js,
  the tensor of ONNX Runtime Web and of transformers.js.
- Run: the ten libraries of the tables, in Node only. **No browser and no graphics card**: the third family was read
  and not timed, so nothing here says how fast WebGL or WebGPU is.
- Pyodide was not run. gpu.js, vectorious, numeric.js and danfo.js were looked at on npm only.
- Lysenko's second post, on cache oblivious array operations, could not be fetched (the site answered 429), and
  neither could Khronos's wiki page of the Typed Array proposal (403).
- The dependents are npm's. A project that is an application and not a package (a web site, a notebook) is not
  counted anywhere.

## What this changes for nimarray

**The side quest: wrap numpy-ts.** Pietro proposed to wrap one of these as another backend for JavaScript. The
candidates, by what a backend of nimarray must do:

| | numpy-ts | stdlib | ndarray | TensorFlow.js | jax-js |
| --- | --- | --- | --- | --- | --- |
| Our dtypes | all, and float16 | all | no bool, no complex | 5, no float64 | most, float64 off the GPU |
| Views with strides | yes | yes | yes | no | no |
| Broadcasting and promotion | NumPy's | yes | no | its own | NumPy's |
| An answer at once | yes | yes | yes | not on a GPU | not on a GPU |
| Frees its own memory | yes | yes | yes | no | no |
| Faster than our loops | 3 to 10 times, large arrays | about the same | about the same | float32 only | on a GPU, not measured |
| Used by others | {dependents("numpy-ts")} packages | {dependents("@stdlib/ndarray")} | {dependents("ndarray")} | {dependents("@tensorflow/tfjs-core")} (core) | {dependents("@jax-js/jax")} |

numpy-ts is the only one that is both a different implementation and a faster one. It has what the capabilities ask
for (views, masks, `take`, sorting, a matrix product), it answers at once, and it frees its own memory, which a
backend on JavaScript must. What speaks against it is its age: a year, one author, {dependents("numpy-ts")} dependents. As a side
quest that is fine, and the conformance test will say how close to NumPy it really is: on a sum it will need the
tolerance that the referee has only for functions whose value moves (decision 0009).

What the side quest should measure, beyond the conformance test: the cost of moving a `seq` into WebAssembly memory
and back (our arrays and theirs are not the same memory, unlike the Arraymancer backend on C), from which size it
pays, and what happens when the 256 MiB are full.

**After it, the graphics card.** A backend on WebGPU is the one that would prove most about the interface, and
jax-js is the candidate, because it compiles what is recorded, as `bkTape` records. Two things stand in the way and
belong to the phase More than one real backend: reading is a wait, which no request of ours can express today, and
its memory is counted by hand, which nimarray on JavaScript cannot do.

**For our own backend in JavaScript**, three notes, none urgent:

- On a million numbers `a + b` takes {ns("nimarray", "add", 1000000)} ns where a loop over `Array` takes
  {ns("loop-array", "add", 1000000)}, and `a * b + c` {ns("nimarray", "formula", 1000000)} where two such loops would take about
  {formatFloat(2 * time("loop-array", "add", 1000000), ffDecimal, 1)}. Something is lost between the loop and the answer. The
  benchmark's page has these cases; a step on speed in JavaScript should start there.
- A typed array is not faster to compute on, and costs half a microsecond to make. The step that runs the tests in a
  browser planned to measure it again; this is the number for Node.
- Vector instructions reach JavaScript only through WebAssembly. If nimarray ever wants its own fast product in a
  browser, it is its C backend compiled to WebAssembly. With the numbers copied in and out, a product was no faster than
  plain Nim (Where a fit spends its time). numpy-ts shows the other way: arrays that live there from the start. Pietro asked for this
  to be looked at, starting from our own CPU backend: it is the research step *Our CPU backend in WebAssembly* of the
  [roadmap](../../roadmap/), in the phase of the backends.

**For the interface, nothing to change**, and one confirmation: the library most projects stand on is the one that
is only a view. An `Array` that other code can take and give without taking the rest is worth more there than one
more function.
"""

nbNote("""
The recommendation is numpy-ts first, as a backend from outside like `tests/outside/tally.nim`, and the graphics
card after it. If you would rather see the graphics card first (jax-js, or WebGPU directly), say so: it is a larger
piece of work, because reading an answer becomes a wait.
""", nkQuestion, "For Pietro: which one first?")

nbText: """
## Sources

The language:

- [JavaScript typed arrays](https://github.com/mdn/content/blob/main/files/en-us/web/javascript/guide/typed_arrays/index.md), MDN's guide.
- Arun Ranganathan, [Adoption of the Typed Array Specification](https://lists.w3.org/Archives/Public/public-script-coord/2010AprJun/0002.html), 13 May 2010, and [Kenneth Russell's reply](https://lists.w3.org/Archives/Public/public-script-coord/2010AprJun/0004.html).
- TC39, [finished proposals](https://github.com/tc39/proposals/blob/main/finished-proposals.md) (Float16Array, resizable buffers, `Math.sumPrecise`) and [inactive proposals](https://github.com/tc39/proposals/blob/main/inactive-proposals.md) (SIMD.js, operator overloading, Typed Objects).
- [SIMD.js](https://github.com/tc39/ecmascript_simd), whose README says why it stopped, and [Operator overloading in JavaScript](https://github.com/tc39/proposal-operator-overloading), withdrawn.
- [WebGPU](https://www.w3.org/TR/webgpu/) and the [Web Neural Network API](https://www.w3.org/TR/webnn/), both Candidate Recommendation Drafts of November 2026.

The libraries, each read from its repository:

- Mikola Lysenko, [Implementing Multidimensional Arrays in JavaScript](https://0fps.net/2013/05/22/implementing-multidimensional-arrays-in-javascript/), 22 May 2013, with the comments.
- [scijs/ndarray](https://github.com/scijs/ndarray), its [list of modules](https://github.com/scijs/ndarray/wiki/ndarray-module-list), [scijs/cwise](https://github.com/scijs/cwise), [scijs/cwise-compiler](https://github.com/scijs/cwise-compiler), [scijs/ndarray-ops](https://github.com/scijs/ndarray-ops).
- [nicolaspanel/numjs](https://github.com/nicolaspanel/numjs) and [grimmerk/numjs](https://github.com/grimmerk/numjs).
- [stdlib-js/stdlib](https://github.com/stdlib-js/stdlib): `@stdlib/ndarray`, `@stdlib/blas`.
- [dupontcyborg/numpy-ts](https://github.com/dupontcyborg/numpy-ts): `src/common/storage.ts`, `src/common/wasm/`, its changelog and AI disclosure.
- [josdejong/mathjs](https://github.com/josdejong/mathjs) and [mljs/matrix](https://github.com/mljs/matrix).
- [tensorflow/tfjs](https://github.com/tensorflow/tfjs): `tfjs-core/src/tensor.ts`, `tfjs-core/src/backends/backend.ts`, the four backends.
- [microsoft/onnxruntime](https://github.com/microsoft/onnxruntime/blob/main/js/common/lib/tensor.ts) and [huggingface/transformers.js](https://github.com/huggingface/transformers.js).
- [ekzhang/jax-js](https://github.com/ekzhang/jax-js), its README.

The numbers: [npm's registry](https://registry.npmjs.org) and its download counts, and
[ecosyste.ms](https://packages.ecosyste.ms) for the dependents, collected by `collect.py`.
"""

nbSave
