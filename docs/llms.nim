## The files the site serves to agents (decision 0031), written when the site is built:
##
## - `docs/llms.txt`: a small index of the site in Markdown, in the format of the llms.txt
##   proposal (version 2.1: a `Base URL:` line and relative links);
## - `docs/api/index.md` and a `.md` per module: the Reference in Markdown, with the same data
##   as JSON beside each (`tools/apidoc.nim` makes them);
## - `docs/coverage/index.md`: the coverage map, one line per function of the standard.
##
## Not a page: it has no HTML. Nothing in these files is typed twice: the modules and their
## names come from the source, the pages from `sitePages` (the list the home page draws its
## cards from), the posts from their first lines, the numbers from `reference/PIN` and
## `docs/data/coverage.json`. So the files follow the library by being rebuilt. What is written
## by hand is `lede` and `toKnow` below: a pull request that changes what they say changes
## them. `nim r tools/agentfiles.nim` (in CI) checks the result.
import std/[json, os, strutils, strformat, tables]
import blocks, site
import ../tools/apidoc
import nimarray

const lede = """
An array for Nim: one array type whose element type and backend are values, the functions of
the Python Array API standard, and a reference implementation on a CPU. One source compiles on
Nim 2.4 or later and on Nimony, and runs on Nim's JavaScript backend.
"""

const toKnow = """
- A program starts with `import nimarray`: it exports everything a user needs.
- A list is written in plain brackets: `asarray([[1.0, 2.0], [3.0, 4.0]])`, `zeros([2, 3])`,
  `reshape(a, [2, -1])`, `sum(a, axis = [0, 1])`. A seq (`@[2, 3]`) works too.
- To make an array to use with `x`, write `zeros(3, like = x)`, `asarray(0.5, like = x)`: the dtype
  and the backend of `x`. For positions, `arange(n, backend(x))`.
- Names are the standard's, in camelCase: `unique_values` is `uniqueValues`.
  One is not: `var` is a word of Nim's, so it is `variance`.
- NumPy says the values: where nimarray and NumPy disagree, nimarray is wrong.
- An operator is a function under another name: `a + b` is `add(a, b)`. `*` multiplies element
  by element; the matrix product is `a ∙ b` (U+2219) or `matmul(a, b)`. `//` and `%` round
  down, as Python's.
- `astype` never fails on a number: a float loses its fraction, and one the integer cannot hold
  becomes the nearest it can (300.0 as `uint8` is 255; a NaN is 0). Integers wrap around.
- A power is `x ^ 2`, not `x ** 2`. A minus in front goes first: `-x ^ 2` is `(-x) ^ 2`, so
  write `-(x ^ 2)`. `not`, `and`, `or`, `xor`, `shl`, `shr` work on bools and on the bits of
  integers; a comparison goes before `and`: write `(flags and 4) == 4`.
- `/` on integers gives `float64`. `sqrt`, `exp` and the like take floats only: `astype` first.
- Several arrays go in a list, `concat([a, b])`, `meshgrid([x, y])`. Several answers come back as
  a seq (`meshgrid`, `unstack`, `broadcastArrays`, `nonzero`) or as a tuple with names:
  `uniqueCounts(x).counts`, `uniqueAll(x).inverseIndices`.
- The brackets are Nim's: `a[1..2]` includes both ends, `^1` is the last, `_` is a whole axis
  or an end left open (`a[1.._]`).
  What they give is a view, one element included.
- An array between the brackets is a mask (bools) or positions (integers, or `[2, 0]`), and
  what it reads is a copy; `a[a < 0] = 0` and `a[mask] += 1` change `a`. Two arrays of positions
  between the brackets fail: NumPy's `P[rows, cols]` (pairs) is `P.pointsAt(rows, cols)`, and
  `P[np.ix_(rows, cols)]` is `P.blockAt(rows, cols)`. To write there, `P.setPointsAt(rows, cols, x)`,
  `P.setBlockAt(rows, cols, x)` or `P.pointsAt(rows, cols) += x`. The ellipsis is `…` (U+2026) or `ellipsis`.
- `diagonal(a)` is a view that can be written, where NumPy's is read-only: `diagonal(a) += 1` changes `a`
  (NumPy's `np.fill_diagonal(a, 0)` is `diagonal(a)[_] = 0`). `vectorNorm` and `matrixNorm` are NumPy's
  `linalg.vector_norm` and `linalg.matrix_norm`, with `ord = inf` for the largest; there is no `norm` that guesses which.
- `echo a` prints an array. On Nimony `echo` needs `import std/syncio`, and code that computes
  goes in a procedure marked `{.raises: ArrayError.}`, called inside a `try` (the user guide
  has the program).
- Complex numbers: `1 + 2'j` (Python's `1 + 2j`), `complex(re, im)` for numbers and for arrays;
  `z.real` and `z.imag` are views and can be written. `<`, `max`, `sort`, `uniqueValues` and
  `astype` to a real dtype fail on them: say `abs(z)` or `real(z)`.
- Random numbers are NumPy's legacy ones: `let rng = randomState(42)`, then `rng.randn(2, 3)`,
  `rng.randint(0, 10, 5)`, `rng.permutation(8)`, `rng.choice(10, 3, replace = false)`: the
  same seed gives NumPy's `RandomState` numbers. There is no hidden global generator.
- Decompositions: `svd(x).U`, `.S`, `.Vh`, `eigh(x).eigenvalues`, `.eigenvectors`, `qr(x).Q`, `.R`, and `svdvals`,
  `eigvalsh`, `pinv`, `matrixRank`; `eig` and `eigvals`, for any square table, always give complex numbers, in no order; `cholesky(x)`, lower unless `upper = true`. A vector may point either way, as in NumPy: compare what the parts give
  back, or `abs`, never the vectors with NumPy's.
- Fourier transforms have no prefix: `fft`, `ifft`, `rfft`, `irfft`, `fftn`, `fftfreq`, `fftshift` and the others of the standard. `irfft(z, n = 7)` for an
  odd length. `fftn(x, axes = [0, 1], s = [8, 8])`: `axes` comes before `s`, so name them. Compare with NumPy within a few epsilons of the largest number of the answer.
- Systems of equations: `solve(A, b)` (not `inv(A) ∙ b`), `inv`, `det`, and `slogdet(x).sign`, `.logabsdet`. `b` with one axis is one right side; a
  table has one in each column. For many right sides over time keep `L = cholesky(A)` and call `choSolve(L, b)`; `solveTriangular(L, b)` reads the lower half
  unless `upper = true` (SciPy: the upper one). `solve` and `inv` raise for a table without an inverse, and `cholesky` for one that is not positive.
- Where an array's numbers live is its backend, a value: `bkCpu` computes, `bkTape` records.
  A program adds its own when it is built (`-d:nimarrayBackends=name`; the page Backends).
- The Reference is made from the source and its examples are run on every push: trust it over
  what you remember of NumPy or of other Nim libraries.
"""

let api = apiReference()
let coverage = parseFile(docsDir / "data" / "coverage.json")
let posts = devlogPosts()

proc put(path, text: string) =
  ## Writes the file when it changed.
  createDir(path.parentDir)
  if not fileExists(path) or readFile(path) != text: writeFile(path, text)

# ---- the Reference, in Markdown and as JSON
discard writeAgentFiles(api, docsDir / "api", agentIntro, standardSections())

# ---- the coverage map, in Markdown
var counts: CountTable[string]
for f in coverage["functions"]: counts.inc f["status"].getStr
let total = coverage["functions"].len

block:
  var text = &"""# nimarray: coverage map

Every function, attribute and constant of the Python Array API standard {pin.arrayApi}, and
where nimarray stands on it: {counts["done"]} of {total} done, {counts["started"]} started, {counts["left out"]} left out. A
line is the name in nimarray, the standard's name when it is written another way, the status
and a note. A name that is done is in the Reference: [index](../api/index.md). Part of
[llms.txt](../llms.txt).
"""
  var section = ""
  for f in coverage["functions"]:
    if f["section"].getStr != section:
      section = f["section"].getStr
      text.add &"\n## {section}\n\n"
    let (nim, name, note) = (f["nim"].getStr, f["name"].getStr, f["note"].getStr)
    text.add &"- `{nim}`" & (if name != nim: &" (`{name}`)" else: "") & ": " & f["status"].getStr &
             (if note.len > 0: ". " & note else: "") & "\n"
  put(docsDir / "coverage" / "index.md", text)

# ---- llms.txt
block:
  # the modules `import nimarray` exports are what a user reads; the rest is how it is made
  # (a module nobody in the library imports, such as nimarray/draw, is a user's too)
  var exported, imported: seq[string]
  for m in api:
    if m.name == "nimarray": exported = m.reexports
    else: imported.add m.imports
  for m in api:
    if m.name != "nimarray" and m.name notin imported and m.name notin exported: exported.add m.name
  var nNames = 0
  for m in api: nNames += m.symbols.len

  var text = &"""# nimarray

> {lede.strip.replace("\n", "\n> ")}

Base URL: {siteUrl}

The links of this file are relative to the file itself: `api/index.md` is beside it.

Version {nimarrayVersion}, early work: names and syntax can still change before 1.0. It is measured
against the Array API standard {pin.arrayApi} and NumPy {pin.numpy}; {counts["done"]} of the
standard's {total} names are done.

{toKnow.strip}

## Use it

To write a program with nimarray. These files are Markdown or JSON, made from the source, and
each is short enough to be read whole.

- [User guide](guide/index.md): where to start; how to make an array, read and change it with brackets, compute with operators and functions, and why the syntax is what it is, with examples that are run on Nim 2, on JavaScript and on Nimony
- [Reference, the index](api/index.md): every module and one line for each of the {nNames} exported names; start here to find a name
"""
  for m in api:
    if m.name in exported and m.symbols.len > 0:
      text.add &"- [{m.name}](api/{m.name.fileName}.md): {m.doc.firstSentence}\n"
  text.add """- [Reference as data](api/index.json): the index as JSON; each module has a `.json` file beside its `.md`
- [Coverage map](coverage/index.md): every function of the standard and whether nimarray has it yet
"""
  for p in sitePages:
    if p.group == "Use it": text.add &"- [{p.title}, the page for people]({p.href}): {p.what}\n"

  text.add "\n" & """
## How it is made

To change nimarray, or to know why it is the way it is. The modules are Markdown; the pages
are HTML, written for people.

"""
  for m in api:
    if m.name notin exported and m.name != "nimarray" and m.symbols.len > 0:
      text.add &"- [{m.name}](api/{m.name.fileName}.md): {m.doc.firstSentence}\n"
  text.add &"- [The working rules](https://raw.githubusercontent.com/pietroppeter/nimarray/main/AGENTS.md): AGENTS.md, for a coding agent that changes the repository\n"
  for p in sitePages:
    if p.group == "How it is made": text.add &"- [{p.title}]({p.href}): {p.what}\n"

  text.add "\n" & """
## Follow the work

Pages in HTML.

"""
  for p in sitePages:
    if p.group == "Follow the work": text.add &"- [{p.title}]({p.href}): {p.what}\n"

  text.add "\n" & """
## Optional

The dated posts, newest first: each step explained, with the code and the reasons. Pages in
HTML, some of them long.

"""
  for p in posts:
    text.add &"- [{p.title}](devlog/{p.slug}/): {(if p.reference.len > 0: p.reference else: p.kind)}, {p.date}. {p.lede}\n"
  put(docsDir / "llms.txt", text)
