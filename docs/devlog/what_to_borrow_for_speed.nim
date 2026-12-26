## devlog: 25 Dec 2026 AV research.17 | What to borrow for speed | What a fast linear algebra library has that ours lacks, how large the tables are that programs give it, and four ways to borrow.
## kind: research
import std/[strutils, strformat, json, os, tables, math, sets]
import nimib
import ../blocks
import data/the_plan_for_linear_algebra/eigen
import data/what_to_borrow_for_speed/[wider, pictures]

nbInit
nb.usePost()

let here = docsDir / "devlog" / "data" / "what_to_borrow_for_speed"
let m = parseFile(here / "measured.json")
let gallery = parseFile(here / "gallery.json")

proc blas(way, question: string; side: int): float = m[way][question][$side].getFloat
proc eighOf(width, side: int): float = m["ours"][$width][$side][0].getFloat
proc part(width, side, which: int): float = m["ours"][$width][$side][which].getFloat
proc solveOf(width, side: int): float = m["ours_solve"][$width][$side].getFloat
proc ms(x: float): string = (if x < 0.1: &"{x:.3f}" elif x < 10: &"{x:.2f}" else: $int(x + 0.5))
proc whole(x: float): string = $int(x + 0.5)
proc grouped(n: int): string = insertSep($n, ',')

# what the examples of scikit-learn decompose
let limits = [10, 50, 200, 1000, int.high]
const ranges = ["up to 10", "11 to 50", "51 to 200", "201 to 1,000", "over 1,000"]
var asked: array[5, int]
var took: array[5, float]
var widest: Table[string, int]
var all, wide, widestSolve, widestEigh = 0
for c in gallery["calls"]:
  let (example, name, short, times, spent) = (c[0].getStr, c[1].getStr, c[2].getInt, c[4].getInt, c[5].getFloat)
  for i, limit in limits:
    if short <= limit:
      asked[i] += times
      took[i] += spent
      break
  all += times
  if short > 200: wide += times
  if name == "solve": widestSolve = max(widestSolve, short)
  if name == "eigh": widestEigh = max(widestEigh, short)
  widest[example] = max(short, widest.getOrDefault(example))
var narrow, wideExamples = 0
for example, side in widest:
  if side <= 50: inc narrow
  if side > 200: inc wideExamples
let shareOfTime = took.sum / 1000 / gallery["seconds"].getFloat
let nExamples = gallery["examples"].getInt
doAssert gallery["no_data"].len == 1

let liteSlower = blas("lite", "eigh", 500) / blas("openblas", "eigh", 500)
let productSlower = blas("lite", "product", 500) / blas("openblas", "product", 500)

nbText: &"""
Large tables are where [our plain linear algebra](../the-plan-for-linear-algebra/) falls behind NumPy's. NumPy does not do that work itself: it borrows it. Before we decide whether to borrow too, this post asks who needs it, what is worth
borrowing, and what each way costs. The choice is Pietro's, and his answer is at the end.

## In short

- **Few programs decompose large tables.** We ran the {nExamples} examples of scikit-learn and wrote down every table they decompose: {grouped(all)} of them, and {wide} have more than 200 columns and rows. The few large ones are very large, up to {grouped(widestSolve)}.
- **What is fast in a fast library is the matrix product.** NumPy carries a LAPACK of its own, for when it finds no other. It has the same methods and a plain product under them, and at 500 columns it takes {liteSlower:.1f} times as long as OpenBLAS for a table's eigenvectors.
- **Ours was slow for reasons of its own.** The same method, reading memory in another order, takes {ms(eighOf(2, 500))} ms where the plan's trial took {ms(eighOf(0, 500))}. With the processor's wider registers it takes {ms(eighOf(4, 500))}. OpenBLAS takes {ms(blas("openblas", "eigh", 500))}.
- **In a browser NumPy borrows nothing fast either.** It runs there on that same plain copy.
- **One door is open already.** A program on our [Arraymancer backend](../arraymancer-as-a-backend/) can ask an installed LAPACK today, with nothing new in nimarray.

## Two old names

**BLAS** and **LAPACK** come up in every sentence about fast linear algebra, so here is what they are.

- **BLAS** stands for *Basic Linear Algebra Subprograms*. It is a list of small jobs: a product of two tables, a sum of two columns, a triangle solved. It began as a list of names and arguments, not as a program, so that every maker of computers could write a fast one for theirs.
- **LAPACK** stands for *Linear Algebra PACKage*. It is the large jobs: solve a system, find eigenvalues, take a table apart. It is written *on top of* BLAS, and arranged so that most of the work is products of tables.

Both are Fortran, and both are older than most of their users. The BLAS came in three rounds, called levels, each for the computers of its day. Level 1 is jobs on one column, such as the sum of two: it was published in 1979, and the routine that still
ships carries the line "jack dongarra, linpack, 3/11/78". Level 2, a table times a column, was written in 1986 and published in 1988, and it reaches the full speed of the vector computers of those years. Level 3, a table times a table, was written in 1989 and
published in 1990, for computers with a cache and a slow memory behind it. What held those back, says the LAPACK Users' Guide, is "the rate of data movement between different levels of memory", and a product of two tables does far more arithmetic for each number it moves.

LAPACK is what that third level was made for. Before it there were two packages, EISPACK for eigenvalues (1976) and LINPACK for systems of equations (1979). The guide says LAPACK was designed to supersede both, "principally by restructuring the software to
achieve much greater efficiency", with "as much as possible of the computation" done by calls to the BLAS, so that the same Fortran is fast wherever somebody has written a fast BLAS. Its version 1.0 is dated 29 February 1992, and the names of its routines,
such as `dgesv` and `dsyevd`, are still what NumPy and SciPy call today.

That split is the trick. Whoever makes one job fast, the product, makes the whole of LAPACK faster. [A matrix product that fits the cache](../a-product-that-fits-the-cache/) tells how that one job is done.

**OpenBLAS** is a fast BLAS with a LAPACK inside, in one file. Its kernels are written by hand for each family of processors, most of them in assembly.

## How others borrow

| Who | What they use | How it arrives |
| --- | --- | --- |
| NumPy | OpenBLAS, or Apple's Accelerate on a recent Mac | Inside the package. The file is {whole(m["sizes"]["openblas"].getInt / 1_000_000)} MB on disk, about 8 MB to download |
| NumPy, when it finds none | `lapack_lite`, its own copy, translated from Fortran to C | {grouped(m["sizes"]["lite_lines"].getInt)} lines of C, compiled with it. NumPy's guide calls these routines "slow!" |
| NumPy in a browser | the same `lapack_lite` | Compiled to WebAssembly, with BLAS set to `none` |
| SciPy in a browser | OpenBLAS, its general version | A file of its own, after some repairs to its source |
| Julia | OpenBLAS | It comes with the language. A thin library between the two lets a program switch while it runs |
| Arraymancer | Its own product; LAPACK for decompositions | The one the user has installed, opened when the program starts |
| faer, in Rust | Nothing: all of it is Rust | Eigenvalues and singular values alone are over 12,000 lines |

Two things stand out. Whoever wants speed for everybody **ships the library inside**. And whoever asks the user to install one meets people for whom it does not load: Arraymancer's [issue 422](https://github.com/mratsim/Arraymancer/issues/422) has some
of the stories, on Windows above all.

faer is the one that borrows nothing and is still fast. In [its own benchmarks](https://faer.veganb.tw/benchmarks/minipc/), on one thread, its eigenvectors of a symmetric table and its LU run level with OpenBLAS from 64 columns to 4,096. It gets there
with kernels written for each processor's registers, which is the part OpenBLAS has too. The same plots have nalgebra, a Rust library whose decompositions have no such kernels: at 1,024 columns it does under a third of OpenBLAS's work in the same time for eigenvectors,
and about a fifth for LU. Below 32 columns it is level with the others or ahead. That is the place we are in.

## How large are the tables?

The [plan](../the-plan-for-linear-algebra/) said to ask this first. scikit-learn has a gallery of {nExamples} examples, from a line through ten points to maps of faces. We ran them all, with NumPy's and SciPy's functions replaced by ones that also write down the size of the table they are given.
Size here is the shorter side: a table of a thousand rows and four columns counts as 4.
"""

block:
  var bars: seq[Bar]
  for i in 0 .. 4:
    bars.add Bar(label: ranges[i], number: grouped(asked[i]), long: asked[i].float / asked.max.float, ours: false)
  nbSvg(barsPicture(bars, "How many tables of each size the examples of scikit-learn decompose"),
    "**Tables decomposed by the gallery, by their shorter side.** Nearly all have ten columns or fewer. The last two bars are there, and too short to see.")

nbText: &"""
- **{narrow} of the {widest.len} examples that decompose anything never go over 50.** At 50 our plain eigenvectors take {eighOf(2, 50) / blas("openblas", "eigh", 50):.1f} times OpenBLAS's time, a quarter of a thousandth of a second.
- **{wideExamples} examples go over 200.** Most are of one family: methods that compare *every row with every other row*, so the table is as wide as the data are long. A kernel ridge regression solves a system of {grouped(widestSolve)} equations. Maps of a curved surface ask for the
  eigenvectors of {grouped(widestEigh)} points.
- **Those few take {whole((took[3] + took[4]) / took.sum * 100)}% of the time spent in decompositions.** Rare, and when it happens it is what you wait for.
- **All of it together is {shareOfTime * 100:.1f}% of the gallery's time.** The rest is fitting, drawing and loading.
"""

nbNote(&"""
Examples are made to run quickly, so they are smaller than real work. One of the {nExamples} stopped when it fetched its data (the address it asks is gone), and is not counted. Products are not counted, nor what
scikit-learn's compiled code asks of BLAS directly. So: many programs live at the small end, and this does not say that none needs the large one.
""", nkWarning, "What this count does not see")

nbText: &"""
## Who is fast, and why

We asked the same questions of three libraries, on one thread: OpenBLAS (the file inside SciPy), NumPy's own `lapack_lite`, and ours where there is one.
"""

block:
  var t = "| 500 columns | OpenBLAS | NumPy's copy | Times as long |\n| --- | ---: | ---: | ---: |\n"
  for (name, question) in {"Product of two tables": "product", "Solve a system": "solve", "Cholesky": "cholesky", "QR": "qr", "Eigenvectors, symmetric": "eigh", "Singular values and vectors": "svd"}:
    let (a, b) = (blas("openblas", question, 500), blas("lite", question, 500))
    t.add &"| {name} | {ms(a)} | {ms(b)} | {whole(b / a)} |\n"
  nbText: t

nbText: &"""
Milliseconds. The two are the same LAPACK at heart, though NumPy's copy is an older one. They differ in the first row, the product, {whole(productSlower)} times as long in NumPy's copy, and every other row inherits part of that.

**So borrowing LAPACK alone, without a fast BLAS under it, would bring us little.** Here are the eigenvectors of a table of 500 columns, with ours beside them:
"""

block:
  let longest = max(eighOf(0, 500), blas("lite", "eigh", 500))
  proc bar(label: string; x: float; ours: bool): Bar = Bar(label: label, number: ms(x) & " ms", long: x / longest, ours: ours)
  nbSvg(barsPicture(@[bar("OpenBLAS", blas("openblas", "eigh", 500), false), bar("NumPy's own copy of LAPACK", blas("lite", "eigh", 500), false),
      bar("Ours, as the plan tried it", eighOf(0, 500), true), bar("Ours, in another order", eighOf(2, 500), true),
      bar("Ours, and four numbers at a time", eighOf(4, 500), true)], "Milliseconds for the eigenvectors of a symmetric table of 500 columns, for two libraries and three versions of ours"),
    "**Eigenvectors of a symmetric table of 500 columns, one thread.** Purple is borrowed, blue is plain Nim.")

nbText: &"""
### Threads help later than one expects

OpenBLAS can use four threads. A product of side 500 is then {blas("openblas", "product", 500) / blas("openblas_four_threads", "product", 500):.1f} times faster. The eigenvectors at 500 are {blas("openblas", "eigh", 500) / blas("openblas_four_threads", "eigh", 500):.1f} times faster, and a
system of 200 equations gains nothing. At 1,000 columns the eigenvectors gain {blas("openblas", "eigh", 1000) / blas("openblas_four_threads", "eigh", 1000):.1f} times.

## Why ours was slow

There is a rule here: before proposing to borrow something fast, find out why ours is slow. The plan's trial of `eigh` works in three parts. **Mirrors** turn the table into one with three diagonals. The mirrors are then multiplied together, which begins the **vectors**. A **walk** along the
diagonals removes what is left with many small turns, each of which must be done to the vectors too.

All three read far more memory than they need. `wider.nim` does the same arithmetic in another order:

1. **The mirrors** use half of the table, since the other half is its image. And while one mirror is being taken off, the next is already multiplied: one trip through memory, not three.
2. **The vectors** get their mirrors 32 at a time. That makes it a product of tables, and we have [a good product](../a-product-that-fits-the-cache/).
3. **The turns** are written down first and done later, on strips of 16 columns. A strip stays close to the processor while all its turns are done.
"""

block:
  var t = "| 500 columns, ms | Mirrors | Vectors | Walk | All |\n| --- | ---: | ---: | ---: | ---: |\n"
  t.add &"| The plan's trial | | | | {ms(eighOf(0, 500))} |\n"
  for (name, width) in {"Another order": 2, "4 at a time": 4, "8 at a time": 8}:
    t.add &"| {name} | {ms(part(width, 500, 1))} | {ms(part(width, 500, 2))} | {ms(part(width, 500, 3))} | {ms(eighOf(width, 500))} |\n"
  nbText: t & &"""

The first version runs on any processor. The other two ask the processor for registers that hold four or eight numbers. At 1,000 columns the new order takes {ms(eighOf(2, 1000))} ms where the old one took {ms(eighOf(0, 1000))}, and OpenBLAS {ms(blas("openblas", "eigh", 1000))}.

The idea of the third point is not ours to claim. Van Zee, van de Geijn and Quintana-Ortí wrote in 2014 that the old walk can keep up with the newer methods if its turns are done in an order the memory likes ([their paper](https://doi.org/10.1145/2535371)). They keep
32 sweeps of turns and apply them to 512 columns at a time, and they also join turns two by two in each direction, so that the numbers stay in the registers from one turn to the next: that alone made their loop over 60% faster. We did not join turns. The walk is still more
than half of our time, so that is where the next gain is.

They also say why to stay with the old walk. The newer methods "took many years to tweak and perfect" and "require an expert to maintain", where this one is the EISPACK routine of the 1960s with its turns in another order, and gives the
same numbers. What it reaches, by their own account, is "merely competitive with, not faster than" the newer ones, and only when every vector is wanted, as here.

Here it is at work, on this page, with a table of 60 columns:
"""

nbCode:
  let table = sample(60)
  let (values, vectors) = wider(table)
  let (back, square) = wrong(table, (values, vectors))
  echo "gives the table back: ", back < 1e-13
  echo "at right angles:      ", square < 1e-13

nbFold "The loop that does the turns, and the one that takes a mirror off":
  nbText codeOf("wider.nim", "turnLoop", "walkLoop")

nbText: &"""
### A system of equations, on our own product

The largest tables of the gallery are systems of equations, so we tried that too. `solve.nim` is about sixty lines: it makes the table a triangle 64 columns at a time, and what is left after each step is one product of tables.
"""

block:
  var t = "| Equations | Ours, any processor | Ours, 8 at a time | OpenBLAS |\n| ---: | ---: | ---: | ---: |\n"
  for n in [10, 50, 200, 500, 2000]: t.add &"| {grouped(n)} | {ms(solveOf(2, n))} | {ms(solveOf(8, n))} | {ms(blas(\"openblas\", \"solve\", n))} |\n"
  nbText: t & &"""

Milliseconds, one thread. At 2,000 equations the version that runs anywhere takes {solveOf(2, 2000) / blas("openblas", "solve", 2000):.1f} times OpenBLAS's time, and the one with wide registers {solveOf(8, 2000) / blas("openblas", "solve", 2000):.1f} times. Again the gap is mostly the product's.

## In a browser

There is no library to ask in a browser. What can be done is to compile one to **WebAssembly**, the compact code that browsers run beside JavaScript. We did that with NumPy's copy, and gave it the same tables, copied in and out:

| Columns | Ours, in JavaScript | NumPy's copy, in WebAssembly |
| ---: | ---: | ---: |
| 50 | {ms(m["plan_js"]["50"].getFloat)} | {ms(blas("lite_wasm", "eigh", 50))} |
| 200 | {ms(m["plan_js"]["200"].getFloat)} | {ms(blas("lite_wasm", "eigh", 200))} |
| 500 | {ms(m["plan_js"]["500"].getFloat)} | {ms(blas("lite_wasm", "eigh", 500))} |

Milliseconds for the eigenvectors, in Node. The file is {whole(m["sizes"]["lite_wasm_gz"].getInt / 1000)} KB compressed, and holds a product, the eigenvectors and the singular values.

For [the product alone](../where-a-fit-spends-its-time/) WebAssembly brought nothing, because our JavaScript does that well. Here it does bring something, {whole(m["plan_js"]["500"].getFloat / blas("lite_wasm", "eigh", 500))} times at 500 columns. But ours is the plan's trial, and the new order was
not tried in JavaScript. By the rule above, that comes first.

## What we did not find worth borrowing

- **A Fourier transform.** NumPy's is PocketFFT, one C++ file of under 4,000 lines. A plain one in Nim took 9.5 ns a number where NumPy took 6.4 ([A sound as a picture](../a-sound-as-a-picture/)). The step that builds it can start plain.
- **An `exp` on vectors.** It saved 10% to 18% of a fit. A plain one in Nim gave about half of that ([Where a fit spends its time](../where-a-fit-spends-its-time/)), and needs no library.
- **Intel's MKL.** Fast, and a download of 229 MB under a licence that is not open source.

## The door that is open already

An array of the Arraymancer backend *is* a tensor of Arraymancer, on the same numbers. And Arraymancer asks an installed LAPACK for its decompositions. So this runs today:
""" & "\n```nim\n" & readFile(here / "through_arraymancer.nim").split("\n")[2 .. ^1].join("\n") & "```\n" & &"""

The other fact we wanted to know: can the *same* source borrow on both compilers? `both_compilers.nim` calls a LAPACK written in C, and prints `{m["both_compilers"].getStr}` on Nim 2 and on Nimony.

## Four ways to borrow

| | What a user does | What they get | What we take on |
| --- | --- | --- | --- |
| **1. Nothing** | Nothing | Ours: {whole(eighOf(2, 500) / blas("openblas", "eigh", 500))} times OpenBLAS's time at 500 columns | Our own code to look after |
| **2. Another backend** | Asks for it, and installs what it needs | Full speed, and more digits that depend on the machine | A decomposition becomes something a backend can be asked for |
| **3. A switch in our backend** | Installs OpenBLAS, builds with an option | Full speed, on the arrays they have | A second path through our own backend, tested on every system |
| **4. A copy inside** | Nothing | NumPy's copy: no faster than ours on C | {grouped(m["sizes"]["lite_lines"].getInt)} lines of C we did not write, half a minute to compile |

The ways can be mixed. In all of them the plain version stays, and stays the default ([decision 0006](../../decisions/)).
"""

nbNote("""
Which of these, and for whom? This is a hard decision, costly to take back, so it is made with a decision quiz ([decision 0013](../../decisions/)): a fact, a question, at most three rounds.

**Pietro's answer**, 25 December 2026. The quiz did not ask him to pick a row of the table above: each round asked one question of its own, with three answers to choose from.

1. *Who pays for the few large tables?* Of "as fast as NumPy with the user doing nothing", "full speed for who asks for it" and "three to five times slower is fine for now", he chose **three to five times slower is fine for now**.
2. *Where do we send someone who wants full speed?* Of "to a backend that uses the library on their machine", "to a backend that carries its own copy" and "nowhere yet", he chose **nowhere yet**: the documentation says that large decompositions are slower, and we look again when someone asks.
3. *What do we do in a browser?* Of "carry NumPy's plain LAPACK as 90 KB of WebAssembly", "try our own new order in JavaScript first" and "nothing", he chose **nothing**: a browser gets the same plain code.

In the words of the table, that is the first row, *Nothing*, everywhere. So nimarray borrows nothing for speed for now: [decision 0093](../../decisions/#0093-nothing-is-borrowed-for-speed-yet) has the rounds, and the roadmap's steps for the decompositions build them plain, in blocks on our own product.
""", nkQuestion, "For Pietro")

nbText: &"""
## What this changes for nimarray

- **`linalg-solve` and `linalg-factor` write their loops on the matrix product**, in blocks. That is where the speed is, whoever makes the product.
- **`linalg-factor` starts from `wider.nim`**, not from the plan's trial, once it is compared with a textbook. The singular values were not tried.
- **The step *A matrix product as wide as the processor* matters more than we thought**: every decomposition stands on it. It also has a question to settle first. Pietro said today that our own backends stay minimal, and the record of it leaves a processor's own instructions to other backends (decision 0088, in [pull request 211](https://github.com/pietroppeter/nimarray/pull/211)).
- **No Fourier library and no `exp` is borrowed.**
- **Nothing is borrowed for speed for now** (decision 0093): no BLAS, no LAPACK, no copy inside, on C and in a browser. The question comes back when someone asks, or at the step that makes ready-made libraries.

## Sources

- The times are from `measure.sh`, below: {m["machine"].getStr}, gcc {m["gcc"].getStr}, the fastest of several runs, float64. Other processors were not tried, a Mac among them, and tables of random numbers are the only ones used. Read the ratios.
- The gallery is [scikit-learn 1.10.0](https://github.com/scikit-learn/scikit-learn/tree/1.10.0/examples), run by `gallery.py`.
- NumPy: [how it looks for a BLAS](https://numpy.org/doc/stable/building/blas_lapack.html); its [lapack_lite](https://github.com/numpy/numpy/tree/v2.5.5/numpy/linalg/lapack_lite) and what the browser build asks for, in [pyproject.toml](https://github.com/numpy/numpy/blob/v2.5.5/pyproject.toml).
  Sizes of the downloads: [scipy-openblas64](https://pypi.org/project/scipy-openblas64/) and [mkl](https://pypi.org/project/mkl/) on PyPI.
- [Pyodide's recipes](https://github.com/pyodide/pyodide-recipes/tree/main/packages) for NumPy, SciPy and OpenBLAS in a browser.
- Julia: [libblastrampoline](https://github.com/JuliaLinearAlgebra/libblastrampoline), whose README lists the libraries it can switch between.
- BLAS and LAPACK: the [LAPACK Users' Guide](https://netlib.org/lapack/lug/), third edition, 1999: its sections [LAPACK](https://netlib.org/lapack/lug/node7.html) (the name), [LAPACK compared with LINPACK and EISPACK](https://netlib.org/lapack/lug/node10.html), [LAPACK and the BLAS](https://netlib.org/lapack/lug/node11.html) and [The BLAS as the key to portability](https://netlib.org/lapack/lug/node65.html), and its [bibliography](https://netlib.org/lapack/lug/node151.html) for the years of the papers. The dates of writing and of version 1.0 are from the [reference LAPACK](https://github.com/Reference-LAPACK/lapack/tree/v3.12.1), which holds the reference BLAS too: its [README](https://github.com/Reference-LAPACK/lapack/blob/v3.12.1/README.md) (version 1.0), and the comments of
  [`ddot.f`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.1/BLAS/SRC/ddot.f), [`dgemv.f`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.1/BLAS/SRC/dgemv.f) and [`dgemm.f`](https://github.com/Reference-LAPACK/lapack/blob/v3.12.1/BLAS/SRC/dgemm.f).
- Rust: [faer](https://github.com/sarah-quinones/faer-rs), by sarah quiñones. Its lines were counted in the source. Its [benchmarks on an AMD Ryzen 7](https://faer.veganb.tw/benchmarks/minipc/) (22 September 2025) are plots without numbers: the ratios here were read off the `f64`, one thread plots for the self-adjoint eigenvalues and for LU with partial pivoting.
- Field Van Zee, Robert van de Geijn and Gregorio Quintana-Ortí, [Restructuring the tridiagonal and bidiagonal QR algorithms for performance](https://doi.org/10.1145/2535371), ACM Transactions on Mathematical Software 40 (3), 2014, read in the [authors' copy](https://repositori.uji.es/handle/10234/123806) at Universitat Jaume I. The quotations are from its conclusions; the sizes from section 9.3, the 60% from section 9.2.
- Licences: OpenBLAS, BLIS, LAPACK and PocketFFT are BSD; faer is MIT; Arraymancer is Apache 2.0.
- That BLAS began as a list of names, and that LAPACK is arranged around products, is general knowledge, not checked here.
"""

nbSave
