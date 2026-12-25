## devlog: 25 Dec 2026 AA research.12 | nimarray for Python | scikit-learn fits a logistic regression on a Nim array today, and with Arraymancer behind it. How nimarray could be released for Python as well as for Nim, what it would allow, and whether to release early, or in parts.
## kind: research
import std/[json, math, sequtils, strformat, strutils]
import nimib
import ../blocks

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "nimarray_for_python"
let
  results = parseFile(here / "results.json")
  wheels = parseFile(here / "wheels.json")
  parts = parseFile(here / "parts.json")
  learn = results["sklearn"]
  standard = results["standard"]
  estimators = results["estimators"].getElems
  published = wheels["published"]

proc file(name: string): string = readFile(here / name).strip
proc piece(name, first, lang: string): string =
  ## The declaration of a file that starts with `first`, as a fence: its line, then every line
  ## that is empty or indented further.
  let lines = readFile(here / name).splitLines
  proc indent(s: string): int = s.len - s.strip(trailing = false).len
  var i = 0
  while i < lines.len and not lines[i].strip.startsWith(first): inc i
  doAssert i < lines.len, name & " has no line starting with " & first
  let base = indent(lines[i])
  var j = i + 1
  while j < lines.len and (lines[j].len == 0 or indent(lines[j]) > base): inc j
  while lines[j - 1].len == 0: dec j
  "```" & lang & "\n" & lines[i ..< j].mapIt(if it.len > base: it[base .. ^1] else: it).join("\n") & "\n```\n"
proc n(node: JsonNode; key: string): int = node[key].getInt
proc time(x: float): string =
  if x >= 100: $int(round(x)) elif x >= 10: formatFloat(x, ffDecimal, 0).strip(chars = {'.'}, leading = false)
  elif x >= 1: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)
proc thousands(n: int): string = insertSep($n, ',')
proc speed(way, backend: string): JsonNode =
  for s in results["speed"]:
    if s["way"].getStr == way and s["backend"].getStr == backend: return s
  doAssert false, way & " " & backend

let
  plain = speed("ctypes", "cpu")
  mancer = speed("ctypes", "mancer")
  viaNimpy = speed("nimpy", "cpu")
  passing = estimators.filterIt(it["asks"].getStr.len == 0)
  tried = n(learn["plain"], "passed") + n(learn["plain"], "failed")
var worst = 0.0
for s in results["speed"]:
  for f in s["fits"]:
    worst = max(worst, f["apart"].getFloat)
    doAssert f["steps_numpy"] == f["steps_nimarray"]
doAssert worst < 1e-12
doAssert n(learn["borrowed"], "failed") == 0
let slower = plain["fits"].mapIt(it["nimarray_ms"].getFloat / it["numpy_ms"].getFloat)
proc call(s: JsonNode; name: string; items: int; who = "nimarray_us"): float =
  for c in s["calls"]:
    if c["call"].getStr == name and c["items"].getInt == items: return c[who].getFloat
  doAssert false, name

nbText: &"""
Pietro's idea of this morning: when nimarray is released it should be a Nim package, of course, and also a **Python** one. He named
two ways to do it, `uv add nimlang` and what nimaki does, and asked what it would allow: "for example we could have sklearn with an
arraymancer backend??". Then he asked whether we should have released parts of the library already. This post tries the first question
for real and answers the second. Nothing was published.

## What we found

- **It works today.** scikit-learn 1.10 fits a logistic regression on nimarray's arrays, with no change to scikit-learn: the same
  steps as with NumPy, and coefficients that agree to 12 digits.
- **With Arraymancer behind it, too.** A nimarray built with Arraymancer's matrix product as a backend is used by
  scikit-learn in the same way. So the answer to the question is yes.
- **Of scikit-learn's own tests for other libraries' arrays, {n(learn["plain"], "passed")} of {tried} pass.** All {n(learn["plain"], "failed")} that fail ask for
  linear algebra, which is phase 4. With NumPy's linear algebra lent to it, all {tried} pass.
- **The two ways are better together.** nimaki's way decides what is in the package (a C library, called from Python), and nimlang can build that same library for
  Linux, macOS and Windows from one Linux machine. That combination was tried and it builds.
- **An early release: yes, for Nim, and now.** nimarray already installs with `nimble`. **Separate packages for its parts: no.** The parts
  can be imported alone already, and splitting them has a cost at every release.

## What a Python package of a Nim library is

Python cannot read Nim. It can load a **compiled library**, a file of machine code (`.so` on Linux, `.dylib` on macOS, `.dll` on Windows), and call
the functions in it. So a Python package of a Nim library has two layers: the library, and some Python that makes it pleasant to use. `pip` or `uv` download them together in
one file, a **wheel**. The person who installs it needs no Nim and no compiler.

A library is compiled for one system and one processor, so there is a wheel for each. That leaves two choices, and they are separate:

1. **The door**: how Python calls Nim.
2. **The builder**: who compiles the library for every system.
"""

nbMermaid("""
flowchart TD
  P["scikit-learn"] --> W["nimarray, the Python layer: the names of the standard"]
  W -->|ctypes| C["A C library: capi.nim"]
  W -->|nimpy| N["A Python module: nimpy_door.nim"]
  C --> D["One function that calls the others by name: door.nim"]
  N --> D
  D --> A["nimarray"]
  A --> B1["cpu"]
  A --> B2["Arraymancer's product"]
""", "**What was built for this post.** Two doors side by side, so that they could be compared. Everything under them is the same.")

nbText: &"""
**nimaki's way.** The door is a *C ABI*: functions with C's plain types, which almost any language can call. Python calls them
with `ctypes`, which is part of Python. The builder is `cibuildwheel`: {n(published["nimaki"], "machines")} machines on GitHub, each compiling for its own system. nimaki
{published["nimaki"]["version"].getStr} is on PyPI as {n(published["nimaki"], "wheels")} wheels of {published["nimaki"]["smallest_mb"].getFloat} to {published["nimaki"]["largest_mb"].getFloat} MB.

**nimlang's way.** [nimlang](https://github.com/pietroppeter/uv-add-nimlang) is Pietro's package that brings Nim into a Python project: `uv add nimlang`, and there
is a Nim compiler, with Zig as its C compiler. The door is usually [nimpy](https://github.com/yglukhov/nimpy), which makes a Nim module look like a Python
one: a `{{.exportpy.}}` after a procedure and Python can import it. The builder is nimlang itself, and Zig can compile for a system other than the one it runs on.

### One function for the whole library

A door for an array library is usually long, because C has no generics: a sum of 32-bit floats and a sum of 64-bit floats are two functions. nimarray's is short, since
what an array holds and where it lives are values ([decisions 0011 and 0015](../../decisions/)). There is one type to hand over. One function takes a name, some arrays, and the
other arguments as JSON:

{piece("capi.nim", "proc na_call", "nim")}
The same with nimpy:

{piece("nimpy_door.nim", "proc call(", "nim")}
Python never sees a Nim array, only a number that stands for it, and gives the number back when it is done with it. JSON would be a slow way to pass the numbers of an array. Here it passes
`{{"axis": 0}}`.

### The two doors compared
"""

block:
  var t = "| | C library and `ctypes` | nimpy |\n|---|---|---|\n"
  for p in wheels["pythons"]:
    t.add "| Python " & p["python"].getStr & " | " & p["ctypes"].getStr & " | " & p["nimpy"].getStr & " |\n"
  t.add &"| `x + x`, 10 numbers | {time(call(plain, \"x + x\", 10))} µs | {time(call(viaNimpy, \"x + x\", 10))} µs |\n"
  t.add &"| `sum(x, axis=0)`, 10 numbers | {time(call(plain, \"sum(x, axis=0)\", 10))} µs | {time(call(viaNimpy, \"sum(x, axis=0)\", 10))} µs |\n"
  t.add "| An error of nimarray's arrives as | `ValueError` | `nimpy.ValueError`, which `except ValueError` does not catch |\n"
  t.add "| Who else can use it | R, Julia, C: anything that calls C | Python |\n"
  nbText t

nbText: &"""
nimpy's calls are a little quicker. For NumPy the same sum of two arrays of ten takes {time(call(plain, "x + x", 10, "numpy_us"))} µs, so either door is slow for tiny
arrays, and neither matters for large ones.

The **free-threaded** Python is the one without its global lock, where threads really run at once. nimpy knows by heart how Python lays out its
objects in memory, and there the layout is another. The C library knows nothing about Python, so it loads. Four threads at once still crash it, most likely because nimarray counts who holds
an array without a lock. nimaki had the same problem and solved it by letting one call in at a time; the C library needs the same before a release.

**We would ship the C library.** It is the door that keeps working when Python changes, and the one the roadmap wants anyway: the step *The backend behind a C ABI*.

## Built once, for every system

The surprise was here. nimlang's build hook is written for nimpy modules, but it compiles whatever Nim file it is given. Given `capi.nim`, it made a wheel with
the C library in it, and `ctypes` opened it. So the two ways are one:
"""

block:
  var t = "| Door | Built by | For | Size | Time | |\n|---|---|---|--:|--:|---|\n"
  for w in wheels["wheels"]:
    t.add &"""| {w["door"].getStr} | {w["builder"].getStr} | {w["system"].getStr} | {w["kilobytes"].getInt} KB | {(if w["seconds"].kind == JNull: "" else: $w["seconds"].getInt & " s")} | {(if w["ran"].getBool: "ran" else: "built only")} |""" & "\n"
  nbText t

nbText: &"""
All of them come from one Linux machine. *Built only* means what it says: there was no Mac and no Windows here to install them on. Before a release each has to be
installed on its own system and checked against the referee. nimaki's wheels taught that lesson: on Apple's processors a pixel was in another place.

A detail that saves work: Zig builds against an old Linux on purpose, so nimlang's wheel carries `manylinux_2_17`, the mark that says it runs on nearly any Linux. The wheel nimaki's hook
makes on a laptop has no such mark, and needs `cibuildwheel` for it.

### What nimlang needs first

Pietro expected that nimlang needs some updates. This is the list the try-out made, the most important first:

| What | Why | Until then |
|---|---|---|
| Nim 2.4, or a way to choose | It brings Nim {published["nimlang"]["nim"].getStr}, and nimarray promises 2.4. nimarray did compile and run on it, but nobody tests it there | works by luck |
| Flags for Nim in the hook | A library that Python calls needs `--mm:arc`, `-d:useMalloc` and `-d:noSignalHandler` | a `config.nims` beside the project |
| A kind of target for a C library | It works by giving the C library as an *extension*: on Windows it is then called `.pyd`, as a Python module is | the Python layer looks for both names |
| A cache for each system | Nim keeps one cache for a program's name. Three systems built at once wrote over each other's files, and all three failed | a `nimcache` of its own for each |
| Another name in the example | The hook's documentation shows `_core.nim`, and Nim refuses a module whose name starts with an underscore | another name |
| nimlang itself on Alpine and on Windows for ARM | It can build a wheel for Alpine, and cannot be installed there | build elsewhere |

The first two are already on [nimlang's own roadmap](https://github.com/pietroppeter/uv-add-nimlang/blob/main/ROADMAP.md), and so are the platforms. The other three are new.

## What it allows: scikit-learn on a Nim array

A library like scikit-learn used to call `np.sum(x)`, and `x` had to be NumPy's. The [Array API standard](../the-array-api-standard/) changed the question. The library asks the array which functions
go with it, and calls those:

```python
xp = x.__array_namespace__()   # whose array is this?
xp.sum(x)                      # then that library's sum
```

There is no list of accepted libraries to be added to. An array that has the method, and gives a module with the standard's names, is in. In our Python layer the method is this:

{piece("python/src/nimarray/__init__.py", "def __array_namespace__", "python")}
In Nim the same method was left out ([decision 0063](../../decisions/)), because there the compiler knows whose array it is. That stands. The record already said that a
Python package would write the name in its Python layer, and this is the place.

So this program runs, and scikit-learn does not know that the numbers live in Nim:

```python
{file("example.py")}
```

```text
{file("example.txt")}
```

It is still marked experimental in scikit-learn, and has to be turned on, by `set_config` and a variable of the environment.

### Is it right?

Three referees, none of them ours.

**A fit, next to the same fit on NumPy.** The optimiser took the same number of steps every time, and the largest difference in a coefficient was less than one part in a million million.
"""

block:
  var t = "| Rows, 20 columns | NumPy | nimarray | |\n|--:|--:|--:|--:|\n"
  for i, f in plain["fits"].getElems:
    t.add &"| {f[\"rows\"].getInt.thousands} | {time(f[\"numpy_ms\"].getFloat)} ms | {time(f[\"nimarray_ms\"].getFloat)} ms | {formatFloat(slower[i], ffDecimal, 1)} times |\n"
  nbText t

let productsNames = ["diagonal", "trace", "outer"]
var inProducts = 0
for a in learn["plain"]["asks"]:
  if a["name"].getStr in productsNames: inProducts += n(a, "tests")
nbText: &"""
Plain Nim on one thread is {formatFloat(min(slower), ffDecimal, 1)} to {formatFloat(max(slower), ffDecimal, 1)} times slower than NumPy with its assembly. For a first
version that is good news.

**scikit-learn's own check of an estimator.** It fits on NumPy's arrays and on the other library's, and compares. Of the {estimators.len} estimators we gave it, {passing.len} pass:
{passing.mapIt("`" & it["estimator"].getStr.split("(")[0] & "`").deduplicate.join(", ")}. Each of the others stopped at a name of linear algebra.

**scikit-learn's own tests.** Those that run once for every array library installed were run on nimarray alone: {n(learn["plain"], "passed")} pass, {n(learn["plain"], "failed")} fail, and
{n(learn["plain"], "skipped")} are skipped. This is what the failures ask for:
"""

block:
  var t = "| Missing | Tests that stop there |\n|---|--:|\n"
  for a in learn["plain"]["asks"]: t.add &"| `{a[\"name\"].getStr}` | {n(a, \"tests\")} |\n"
  nbText t

nbText: &"""
It is a shopping list for phase 4, from the customer. `svd` comes first, as [the plan for that phase](../two-ways-from-here/) expected from reading the code. `diagonal`, `trace` and `outer` are
a few lines each, and {inProducts} tests wait for them.

To see what hides behind those {n(learn["plain"], "failed")}, we lent nimarray the missing functions from NumPy: numbers out, NumPy's `svd`, numbers back. Then **all {tried} pass**. So
scikit-learn's tests find nothing else wrong, and the loan is a real option for a first Python release: whoever has scikit-learn has NumPy.

**The standard's own suite**, [array-api-tests](https://github.com/data-apis/array-api-tests), makes up arrays and checks what the standard says of each function. {n(standard, "passed").thousands} tests pass and
{n(standard, "failed")} fail:
"""

block:
  let why = {"linalg": "phase 4", "fft": "phase 4", "DLPack": "waits for the C ABI step",
             "special cases": "infinities, NaN and signs of zero"}
  var t = "| Group | Tests | |\n|---|--:|---|\n"
  for g in standard["groups"]:
    var reason = "one test"
    for (k, v) in why:
      if g["group"].getStr == k: reason = v
    t.add &"| {g[\"group\"].getStr} | {n(g, \"tests\")} | {reason} |\n"
  nbText t

nbText: &"""
The special cases are places like infinity divided with `//`, where NumPy gives one answer and the standard asks for another, and nimarray follows NumPy
([decision 0004](../../decisions/)). We ran the same tests on NumPy to be sure: {n(standard, "special_in_numpy_too")} of ours fail there too. The other {standard["special_ours"].len}
are ours to look at: the sign of a NaN, and `tanh` and `acosh` of complex numbers with a NaN or an infinity in them. They are written into the step that builds the package.
"""

nbNote &"""
Nine of scikit-learn's tests failed for a reason that took a while to see. SciPy has a function that asks whether an array comes from a library called MArray, and it looks for the
letters `marray` in the name of the module. They are there: ni**marray**.

The Python layer can give itself another name inside (`nim_array`), while people still write `import nimarray`. With that, {n(learn["borrowed"], "passed")} pass instead of
{n(learn["name"], "passed")}. That is what we did. The clean fix is in SciPy, one line, and it is for Pietro to say whether he wants to tell them.
""", nkWarning, "A clash of names"

nbText: &"""
## With Arraymancer behind it

[Arraymancer](https://github.com/mratsim/Arraymancer) is the tensor library Nim has, with a fast matrix product written in Nim. There are two ways to put it under scikit-learn.

**Wrap Arraymancer itself.** Its `Tensor[T]` is generic, so the door needs a version of each function for every dtype. Its functions have names of their own, and many of the standard's are not there. It would mean writing
most of nimarray again, in the wrapper.

**Put it behind nimarray.** A program can give nimarray a backend from outside ([decision 0037](../../decisions/)). nimarray keeps the names, the rules and the dtypes, and asks the backend for the work. This is what
nimarray is for, so this is what we tried. The new backend passes one request to Arraymancer, the matrix product, and leaves the rest to ours:

{piece("arraymancer_backend/mancer.nim", "proc matrixProduct", "nim")}
In Python it is one line, `nimarray.set_backend("mancer")`, and scikit-learn fits on it, with the same coefficients.
"""

block:
  var t = "| Matrix product | NumPy | nimarray | with Arraymancer |\n|---|--:|--:|--:|\n"
  for i, p in plain["products"].getElems:
    let size = p["n"].getInt
    t.add &"| {size} × {size} | {time(p[\"numpy_ms\"].getFloat)} ms | {time(p[\"nimarray_ms\"].getFloat)} ms | {time(mancer[\"products\"][i][\"nimarray_ms\"].getFloat)} ms |\n"
  nbText t

nbText: &"""
The largest product is {formatFloat(plain["products"][2]["nimarray_ms"].getFloat / mancer["products"][2]["nimarray_ms"].getFloat, ffDecimal, 1)} times faster, even though the numbers are copied on the way in and on the
way out. The **logistic regression is not** faster: it multiplies a matrix by a vector, and this small backend only passes on matrix by matrix. An estimator that would gain is one that multiplies large matrices, such as PCA or
Ridge, and those wait for linear algebra.

What was in the way, for whoever builds the real one (the step *A bridge to Arraymancer*, where the tensor itself is the storage):

- Arraymancer's settings for the C compiler are in its own `nim.cfg`, which a program that imports it does not read. We repeated them by hand.
- The product could be compiled for 64-bit floats, or for 32-bit ones, but both at once stopped with an error about a destructor (Nim 2.4.4). The backend converts.
- One module of Arraymancer has to be imported by hand before the product compiles.

The same door would serve any other backend: one on a GPU, or one that only records what is asked. scikit-learn would not notice.

### What still costs

**The numbers are copied** when an array crosses from NumPy to nimarray or back: {time(call(plain, "asarray, NumPy to nimarray", 1_000_000) / 1000)} ms for a million numbers. nimarray's public interface does not say where an array lies in memory. The step *The backend behind a C ABI* fixes that, and with it comes DLPack, the
standard's way to hand over an array without a copy. It is the one step that should come before the Python package.

## Should we have released parts already?

The question has two readings, and the answers differ.

### A first release before the library is complete

For Nim we could do it this week. `nimble install` from a copy of the repository worked at the first try: it takes only `src/`, needs no other package, and a small program outside the repository compiled
with it, to C and to JavaScript.

A version that starts with 0 promises little by custom, so the interface may still change. In favour of doing it early: someone else can try it, and what a stranger trips on is worth more than what we guess. Against: every release is a
moment to check, and some of the names people type were decided only this morning.

What is missing is small: a changelog, a check that installs the package and runs the referee on it (nimaki has one to copy), and Pietro's word on the version. Being in the list that `nimble` searches by
name is a request to another project, so it is his too. Until then people install it by its address.

### Parts on their own

Some parts look as if they could live alone: the drawing of an array, NumPy's random numbers, the referee's values. We looked at what each brings with it when it is imported.
"""

block:
  var t = "| Import only | Files of nimarray | Lines |\n|---|--:|--:|\n"
  for p in parts["parts"]:
    if p["module"].getStr in ["random.nim", "draw.nim"]:
      t.add &"| `nimarray/{p[\"module\"].getStr.split('.')[0]}` | {n(p, \"files\")} | {n(p, \"lines\").thousands} |\n"
  t.add &"| the drawing, cut free of `Array` | {n(parts[\"cut\"], \"files\")} | {n(parts[\"cut\"], \"lines\").thousands} |\n"
  t.add &"| all of nimarray | {n(parts[\"all\"], \"files\")} | {n(parts[\"all\"], \"lines\").thousands} |\n"
  nbText t

nbText: &"""
Each brings the backends, because each has a few procedures that take or give an `Array`. The cut is easy: we left out {n(parts["cut"], "left_out")} lines of the drawing, and what remained compiled alone and drew an array from its
memory, shape and strides. But most of what it still needs are the files on dtypes, values and shapes, and nimarray needs those too. Two packages would need a third under them, and three versions
that must agree at every release. That is a high price for {n(parts["all"], "lines").thousands} lines.

And nobody has to pay it. In Nim a program compiles only the modules it imports, so **a part is an import, not a package**: `import nimarray/random`, `import nimarray/draw`.

One by one:

- **Random numbers.** Useful alone in Nim: the same numbers as NumPy's `RandomState` from the same seed. In Python they are NumPy's already.
- **The drawing.** Useful alone in *both*. A Python user could draw any NumPy array, with its memory and its strides, and it needs no linear algebra and no speed. It is
  the one part that would make a nice small Python package before all the rest, and a cheap rehearsal of building wheels.
- **The referee's values.** Useful to other array libraries in Nim as test data. They are in the repository, and a link is enough.

## What we recommend

1. **nimarray 0.1 for Nim, now**, as one package. While this post was being written Pietro asked for exactly that: a 0.1 with a Christmas post to
   announce it. The day is being planned with him.
2. **Then the C ABI step**, brought forward from phase 5, because the Python package and the bridge to Arraymancer both wait for it.
3. **nimarray 0.x for Python** after that: the C library as the door, nimlang as the builder once it has the first two updates, and a check on each system. It can come before phase 4 if it borrows NumPy's linear algebra and says so.
4. **No package for a part.** If we want something small in Python first, the drawing is the one.

What a release must say on its first line: it is an experiment, it is slower than NumPy, and it is made to find out how much of this can be written in Nim.
"""

nbNote """
**The order of the C ABI step**: may it move from phase 5 to right after phase 3? The Python package would come sooner, and linear algebra a little later.

**Pietro's answer**, 25 December 2026: yes, next, with a performance article on build times as its post. It is carried out in [What a first build costs](../what-a-first-build-costs/).
""", nkQuestion, "For Pietro"

nbText: """
## What this changes for nimarray

- [Decision 0073](../../decisions/#0073-the-python-package-is-a-c-library-called-with-ctypes-and-one-package), accepted by Pietro the same day for now: the Python package is a C library called with `ctypes`, one package, with the standard's names written in Python.
- Two new steps on the [roadmap](../../roadmap/), in phase 6 until Pietro moves them: the 0.1 for Nim, and the Python package.
- The C ABI step has two more things to do: lend the address of an array, and let one call in at a time.
- The steps of phase 4 have scikit-learn's list, with the number of tests that wait for each function.
- The bridge to Arraymancer knows what was in the way.
- Nothing changes in `src/`. The try-out is in this post's data folder, and it is not a package to use.

## Sources

- scikit-learn 1.10.0: [its page on array API support](https://github.com/scikit-learn/scikit-learn/blob/1.10.0/doc/modules/array_api.rst), `sklearn/utils/_array_api.py` and its tests, run here.
- SciPy 1.18.1: [`_array_api.py`](https://github.com/scipy/scipy/blob/v1.18.1/scipy/_lib/_array_api.py), where `is_marray` is.
- [array-api-tests](https://github.com/data-apis/array-api-tests) at commit a25c14f, with 20 examples for each test. The default is more.
- [nimlang](https://github.com/pietroppeter/uv-add-nimlang) 0.0.3, its roadmap, and [its demo of a library](https://github.com/pietroppeter/uv-add-nimlang-lib-demo), which builds five systems from one machine and tests each wheel where it belongs.
- [nimpy](https://github.com/yglukhov/nimpy) 0.2.1. That the free-threaded layout is why it crashes is our reading of its code; the crash itself was seen.
- nimaki: [A C ABI](https://pietroppeter.github.io/nimaki/devlog/a-c-abi/) and [A wheel for Python](https://pietroppeter.github.io/nimaki/devlog/a-wheel-for-python/).
- [Arraymancer](https://github.com/mratsim/Arraymancer) 0.7.33, at commit 544515d.
- Times are from a shared machine, one thread, the best of several runs: read the ratios. The scripts that made every number are below, in `checks/`.
"""

nbSave
