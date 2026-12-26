# Changelog

Every release of narry, newest first. A version is `MAJOR.MINOR.PATCH` and its tag is
`vMAJOR.MINOR.PATCH`; how the numbers move is decision 0077 (*Versions and releases*, on the
site's Decisions page).

## Unreleased

## 0.2.0 (date to be set)

A new name, and nearly the whole standard: linear algebra and Fourier transforms are in. A program written for 0.1 changes the name
where it is typed, and little else: the two sections after this one say what.

**Measured against:** the Array API standard 2025.12 and NumPy 2.5.5. **Compiles on:** Nim 2.4 or later, for C
and for a web page (`nim js`), and Nimony at commit `fe50052` (26 December 2026).

### The new name

**nimarray is now called narry** (decision 0113; the post *From nimarray to narry*). In a program, `nimarray` becomes `narry` wherever it is
written: `import narry`, `import narry/draw`, the switches (`-d:narryStop`, `-d:narryBackends`), the module `narry_backends`. An old switch is
not read any more, and nothing says so. In a `.nimble` file, `requires "narry"`. Releases up to 0.1.2 are nimarray's.

### What a 0.1 program may have to change

<<<<<<< a08ed2118df444fae5852e08c534f717dc2b39d7
- **`asarray` refuses a number the dtype cannot hold**, as NumPy 2 does: `asarray(@[1, 300], dtInt8)` was 1 and 44, and now it fails. For numbers that wrap around, use `astype`.

### What is new

- **222 of the 226 names of the standard**, where 0.1 had 185. Three of the others share memory with another library (DLPack), and one makes no sense in Nim.
- **All of linear algebra**, on every backend: `qr`, `eigh`, `eigvalsh`, `eig`, `eigvals`, `svd`, `svdvals`, `cholesky`, `pinv`, `matrixRank`, `solve`, `inv`, `det`, `slogdet`,
  `diagonal`, `trace`, `outer`, `cross`, `matrixPower`, `vectorNorm` and `matrixNorm`. They take real and complex tables, and stacks of them. The parts have the standard's names, capitals
  included: `svd(x).U`, `.S`, `.Vh`, `qr(x).Q`, `.R` (decision 0097). All of it is plain Nim, and borrows no library (the posts *Solving a system by halves* and *Eigenvalues that were lost*).
=======
- **A list is written in plain brackets**: `asarray([[1.0, 2.0], [3.0, 4.0]])`, `zeros([2, 3])`, `reshape(a, [2, -1])`, `sum(a, axis = [0, 1])`,
  `rng.randn([2, 3])`. A seq works as before.
- **`like = x`** makes a new array with the dtype and the backend of `x`: `asarray`, `zeros`, `ones`, `empty`, `full`, `arange`, `linspace`, `eye`.
- **A backend may follow the data**, without a dtype before it: `asarray([1.0, 2.0], bkTape)`, `zeros(3, backend(x))`.
- **`asarray` converts a list to the dtype it is asked for.** `asarray(@[1, 2], dtFloat32)` failed, with a message about 0 floats. A number the
  dtype cannot hold now fails, as one number did and as in NumPy 2: `asarray(@[1, 300], dtInt8)` was 1 and 44. For numbers that wrap around, `astype`.
- **A product of two tables of floats takes a third of the time**, on Nim 2 with gcc or clang, on a processor of Intel's or AMD's: the product goes in blocks, with a
  kernel as wide as the processor's registers, chosen when the program runs (decision 0096; the post *A product as wide as the processor*, #233). Every bit of every answer is as
  before, on every machine. `-d:narryPlainProduct` builds a program without it. JavaScript, Nimony and a Mac keep the loop they had.
- **A table times a vector is up to twelve times faster**, and a table times a few columns about twice: the products a fit asks for. A tall table on its
  side times a vector, `X.T ∙ g`, is level with NumPy's on one thread, and a fit of scikit-learn's on narry takes about half the time. In a browser
  the same products of `float64` take about half the time. Every bit of every answer is as before (the post *A table times a vector*).
- **The largest and the smallest of each short row** (`max(z, axis = 1)` with fewer than 32 numbers in a row) take a third of the time on C at ten numbers, and a ninth at two. In a browser `float32` and
  whole numbers no longer fall behind `float64`: a product of two `float32` tables takes an eighth of the time, a sum of an `int32` array a twentieth. Every bit of every answer is as before (the post *Short rows*, #277).
- **In a browser, `eigh` and `svd` take a third less time or better**, and `eig`, `eigvals`, `eigvalsh` and `svdvals` about a fifth less, with the same bits (the post *Whole numbers in a browser*, #280).
- **A plain number in every function of two arrays** that the standard allows one: `remainder(x, 360)`, `add(1, x)`, `greater(x, 0.5)`, `logicalAnd(mask, true)`, `searchsorted(marks, 20)`,
  and any mix of bounds in `clip` (`clip(x, max = 2.5)`, `clip(x, 1, 2.5)`). An operator and its function accept the same things (the post *A plain number in every function*, #274).
- **The decompositions**: `qr`, `eigh` and `eigvalsh` for a symmetric table, `eig` and `eigvals` for any square one, `svd` and `svdvals`, and what stands on them, `pinv` and `matrixRank`. They take
  real and complex tables, and stacks of them, on every backend and in a browser. The parts have the standard's names, capitals included: `svd(x).U`, `.S`, `.Vh`, `qr(x).Q`, `.R` (decision 0097).
- **Systems of equations**: `solve`, `inv`, `det`, `slogdet` and `cholesky`, and a negative power in `matrixPower`. The names of the standard's linalg extension are now all
  here (the post *Solving a system by halves*).
- **Seven functions of linear algebra**: `diagonal`, `trace`, `outer`, `cross`, `matrixPower`, `vectorNorm` and `matrixNorm`
  (Frobenius, 1, -1, `inf`, `-inf`; the norms that need singular values come with the decompositions). They have NumPy's values, on every backend.
- **The Fourier transforms**: all fourteen names of the standard's `fft` extension, `fft`, `ifft`, `rfft`, `irfft`, `hfft`, `ihfft`, `fftn`, `ifftn`, `rfftn`,
  `irfftn`, `fftfreq`, `rfftfreq`, `fftshift` and `ifftshift`, for any length, along any axes, on every backend (decision 0103; the post *Fourier transforms*) (#254).
- **In a browser, reading a complex array out no longer copies its numbers twice.** Two seqs of complex numbers can be compared on Nimony.
- **A diagonal is a view that can be written**: `diagonal(A) += 0.1` changes `A`, where NumPy's is read-only (decision 0095).
- **A first release build in a third of the time.** The loops of the CPU backend are in nine files in place of one, which the C compiler takes several
  at a time (the post *What a first build costs*). They are as fast as before.
- **The CPU backend as a static library**, for a program that asks: `nim r tools/library.nim` builds it, and `-d:narryLibrary=<the file>` links it, on Nim and on
  Nimony. C programs can use it too, with `narry.h`, also on memory that they already have (the page *Backends*; decision 0087).
- **In a browser, reading an array out and picking with a mask copy less.** The numbers were copied once or twice more on the way.
>>>>>>> b56717a1dbdd253e8a41e1a02cd93392aee11a77
- **`solveTriangular(L, b)` and `choSolve(L, b)`**, which the standard does not have (decision 0111): a system whose table is a triangle, and one whose table's `cholesky` was kept. With 200 equations and one
  right side they take about a tenth and a sixth of the time of `solve`. They read the lower half unless `upper = true`.
- **A diagonal is a view that can be written**: `diagonal(A) += 0.1` changes `A`, where NumPy's is read-only (decision 0095).
- **The Fourier transforms**: all fourteen names of the standard's `fft` extension, for any length, along any axes, on every backend (decision 0103; the post *Fourier transforms*).
- **A list is written in plain brackets**: `asarray([[1.0, 2.0], [3.0, 4.0]])`, `zeros([2, 3])`, `reshape(a, [2, -1])`, `sum(a, axis = [0, 1])`,
  `rng.randn([2, 3])` (decision 0094). A seq works as before.
- **`like = x`** makes a new array with the dtype and the backend of `x`: `asarray`, `zeros`, `ones`, `empty`, `full`, `arange`, `linspace`, `eye`.
- **A backend may follow the data**, without a dtype before it: `asarray([1.0, 2.0], bkTape)`, `zeros(3, backend(x))`.
- **`asarray` converts a list to the dtype it is asked for**: `asarray(@[1, 2], dtFloat32)` failed, with a message about 0 floats.
- **A plain number in every function of two arrays** that the standard allows one: `remainder(x, 360)`, `add(1, x)`, `greater(x, 0.5)`, `logicalAnd(mask, true)`, `searchsorted(marks, 20)`,
  and any mix of bounds in `clip` (`clip(x, max = 2.5)`, `clip(x, 1, 2.5)`). An operator and its function accept the same things (the post *A plain number in every function*).
- **The CPU backend as a static library**, for a program that asks: `nim r tools/library.nim` in a checkout builds it, and `-d:narryLibrary=<the file>` links it, on Nim and on
  Nimony. C programs can use it too, with `narry.h`, also on memory that they already have (the page *Backends*; decision 0087).
- **Nimony moves** from `c50870a` to `fe50052`. The library needed no change for it. Two seqs of complex numbers can be compared there.

### What is faster

The faster products give the same answers as before, to the last bit.

- **A product of two tables of floats takes a third of the time**, on Nim 2 with gcc or clang, on a processor of Intel's or AMD's: the product goes in blocks, with a
  kernel as wide as the processor's registers, chosen when the program runs (decision 0096; the post *A product as wide as the processor*). `-d:narryPlainProduct` builds a
  program without it. JavaScript, Nimony and a Mac keep the loop they had.
- **A table times a vector is up to twelve times faster**, and a table times a few columns about twice: the products a fit asks for. A tall table on its
  side times a vector, `X.T ∙ g`, is level with NumPy's on one thread, and a fit of scikit-learn's on narry takes about half the time. In a browser
  the same products of `float64` take about half the time (the post *A table times a vector*).
- **The largest and the smallest of each short row** (`max(z, axis = 1)` with fewer than 32 numbers in a row) take a third of the time on C at ten numbers, and a ninth at two. In a browser `float32` and
  whole numbers no longer fall behind `float64`: a product of two `float32` tables takes an eighth of the time, a sum of an `int32` array a twentieth (the post *Short rows*).
- **A first release build in a third of the time.** The loops of the CPU backend are in nine files in place of one, which the C compiler takes several
  at a time (the post *What a first build costs*).
- **In a browser, reading an array out and picking with a mask copy less**, complex arrays included.

### What is missing

- Speed in places: narry works on one thread, and large decompositions, a matrix product on a Mac and one on Nimony are slower than NumPy's.
- A way to apply your own function of one number to a whole array.
- Arrays on a GPU, and a Python package.

## 0.1.2 (25 December 2026)

A second backend that computes, for a program that asks for it. Nothing that a program types has changed, and no answer
has: a program written for 0.1.0 needs no edit.

**Measured against:** the Array API standard 2025.12 and NumPy 2.5.5. **Compiles on:** Nim 2.4 or later, for C
and for a web page (`nim js`), and Nimony at commit `c50870a` (25 December 2026).

- **Arraymancer as a backend**, for a program that has it: arrays whose numbers are Arraymancer's tensors, shared without a copy
  in both directions, and its matrix product (`import nimarray/backends/arraymancer`; the page *Backends*; decision 0084). Nim 2 on C only.
  nimarray itself still depends on nothing.
- **What it is fast at is the matrix product, on Intel and AMD.** At side 400, on an Intel machine and one thread, it is about 3 times faster than the CPU
  backend for `float64` and 1.5 times for `float32`. On other processors, such as Apple's, Arraymancer has no fast code for it, and the backend uses nimarray's own
  product. Most other functions are even or slower (the post *Arraymancer as a backend*).
- **Loops up to 26 times faster**, for the same answers to the last bit. On a million items, on a cloud machine with Nim 2: `round` 20 times, the matrix product of `float32` 26 times (side 400), `repeat` 9 times,
  `conj` and `copysign` 9 to 10 times, `ones` and `full` 7 times, a sum of `float32` 7 times, `any`, `all` and `countNonzero` 4 to 6 times, `arange` and `linspace` 4 times. The typical operation there
  takes 1.5 times NumPy's time, where it took 1.8 (the post *The slow loops, one reason each*).

## 0.1.1 (25 December 2026)

A faster matrix product in a web page, and a fresh Nimony. Nothing that a program types has changed, and no answer
has: a program written for 0.1.0 needs no edit.

**Measured against:** the Array API standard 2025.12 and NumPy 2.5.5. **Compiles on:** Nim 2.4 or later, for C
and for a web page (`nim js`), and Nimony at commit `c50870a` (25 December 2026).

- **The matrix product of `float64` arrays in JavaScript is three to ten times faster**, by the shapes (measured in Node). The browser's engine had stopped
  writing its innermost operation into the loop and called it each time; Nim now writes it there (the post *Where a fit
  spends its time*).
- **Nimony moves** from `26f2211` to `c50870a`. The library needed no change for it. From now on the commit is refreshed with every
  release (decision 0081).

## 0.1.0 (25 December 2026)

The first version: an array for Nim to try, and to argue about. It is an experiment, and names and syntax
can still change. The user guide on the site is where to start.

**Measured against:** the Array API standard 2025.12 and NumPy 2.5.5. **Compiles on:** Nim 2.4 or later, for C
and for a web page (`nim js`), and Nimony at commit `26f2211`.

### What is here

- **One array type**, `Array`, whose element type (bool, integers, floats, complex numbers) and backend are values.
- **185 of the 226 names of the standard**: creation, elementwise functions, broadcasting, reductions, sorting,
  sets, searching, shapes, the matrix product, casts and the limits of a dtype.
- **Operators and brackets**, as Nim writes them: `a[1 .. ^1, _]`, masks, lists of positions, writes in place. Views copy nothing.
- **`randomState`**: NumPy's random numbers, the same from the same seed.
- **`import nimarray/draw`**: an array as an SVG picture or as text, with its memory if you ask.
- **One loop for a whole formula**, on Nimony, experimental: a module that says `oneLoop()` gets one loop with no temporary
  arrays for each long formula, and the same answers to the last bit (`import nimarray/oneloop`; decision 0062).
- **Backends from outside**: a program can add its own when it is built.

### What is missing

- Linear algebra beyond products, and Fourier transforms.
- Speed: plain Nim on one thread, in most cases slower than NumPy on large arrays.
- A second backend that computes: beside the CPU one there is only a small one that records.
