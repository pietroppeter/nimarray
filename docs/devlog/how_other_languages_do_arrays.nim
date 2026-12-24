## devlog: 23 Dec 2026 B | How other languages do arrays | Julia, Rust, C++, Fortran, APL, R, Mojo and Zig asked the same questions: where the array lives, how a new one plugs in, and what each would do differently.
## kind: research
import std/[strutils, strformat, json, os]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()

type Ecosystem = object
  ecosystem, lives, plugin, rank, order, eval: string

let ecosystems = parseFile(docsDir / "devlog" / "data" / "how_other_languages_do_arrays" /
  "ecosystems.json")["rows"].to(seq[Ecosystem])

nbText: &"""
nimarray wants to be an array *interface* with a reference implementation, in a language whose
array libraries have so far each been one library. Other languages made that choice long ago, in
every possible way. This post reads {ecosystems.len} array ecosystems from their own
documentation and source, asks each the same questions, and ends with what nimarray takes from
them. Python is left out on purpose: the Array API standard has
[a step of its own](../../roadmap/).

## The findings, first

- **There are three places an array can live**: in the language (Fortran, APL, R, Julia), in the
  standard library as a view over memory someone else owns (C++ `mdspan`), or in packages (Rust,
  Eigen, xtensor, Mojo, Zig). The further from the language, the more array types there are,
  and the more an interface between them is missed.
- **Julia is the closest to what nimarray wants**, and its lesson is double. An interface of two
  functions (`size` and `getindex`) gives a new array type everything else for free. But the
  interface is prose, nothing checks it, and Julia's own documentation warns that code written
  for arrays that start at 1 can return wrong results on arrays that do not.
- **Burn, the Rust library most like nimarray's plan, gave up the backend as a type parameter**
  in October 2026. Models and tensors used to be generic over a backend, as nimarray's functions
  will be generic over a concept. Now a device picked at run time selects the backend. The
  reasons given are recompilation time and simpler code. This is the finding that matters most
  for nimarray, and it is a question for Pietro below.
- **Functions should take a view, not the owner.** ndarray needed until version 0.17 (October
  2025) to find its `ArrayRef`; C++ put the view (`mdspan`) in the standard before any owning
  array; faer has `MatRef` and `MatMut` from the start.
- **Laziness inside the array type is the regret of C++.** Eigen and xtensor build expressions
  that are computed later, and both have a page of pitfalls about it. nimarray's reference
  implementation stays eager; a tracer is another backend.
- **Fortran already has the C struct that describes a strided array**: `CFI_cdesc_t`, in the
  standard since 2018. nimarray's C ABI (decision 0003) should read it before inventing one.
- **Nobody regrets a plain, slow default with a fast one behind a switch.** R swaps its BLAS
  without recompiling, Eigen and ndarray turn theirs on with a flag. That is decision 0006
  already.

## The questions

Every ecosystem below is asked the same five things.

1. **Where does the array live?** In the language, in the standard library, or in a package.
2. **How does a new kind of array plug in?** A new kind is a sparse array, an array on a GPU, a
   view of memory owned by another program. Is there an interface to satisfy, or do you copy
   your data into the one array type?
3. **Is the rank in the type?** The *rank* is the number of dimensions: 1 for a vector, 2 for a
   matrix. When it is part of the type, the compiler catches a matrix passed where a vector is
   wanted, and the standard's functions that return an array of a rank known only at run time
   become awkward.
4. **In which order are the elements stored?** A matrix is laid out in memory one row after the
   other (*row-major*, as C and NumPy do by default) or one column after the other
   (*column-major*, as Fortran does).
5. **Is an expression computed when it is written (eager), or later (lazy)?**

And one more that does not fit a table: what does each regret, in its own words where there are
any.
"""

nbMermaid """flowchart LR
  L[In the language] --> L1[Fortran, APL, R, Julia]
  S[In the standard library, as a view] --> S1[C++ mdspan]
  P[In packages] --> P1[Rust, Eigen, xtensor, Mojo, Zig]
""", "Where the array lives."

nbText: """
## The table

One row per ecosystem. *Not checked* means the sources read for this post did not say.
"""

block:
  let t = tabella(ecosystems, rownameCol = "ecosystem"):
    tabHeader "Arrays in other languages", "the same questions for each"
    colsLabel {"lives": "where the array lives", "plugin": "how a new array plugs in",
               "rank": "rank", "order": "order in memory", "eval": "eager or lazy"}
    optCssTheme()
  nbTable t

nbText: """
## Julia: an interface of two functions

In Julia the array is in the language, and it is also an interface. `Array` is one type among
many that are subtypes of `AbstractArray{T,N}`, where `T` is the element type and `N` the rank.
The manual has [a table of what a new array type must define](https://docs.julialang.org/en/v1/manual/interfaces/#man-interface-array):
`size(A)` and `getindex(A, i)`, plus `setindex!` if it can be written to. Everything else
(iteration, printing, slicing, `sum`, broadcasting, linear algebra) has a default written in
terms of those. The manual's own example is a vector of squares that stores nothing:

```julia
struct SquaresVector <: AbstractVector{Int}
    count::Int
end
Base.size(S::SquaresVector) = (S.count,)
Base.IndexStyle(::Type{<:SquaresVector}) = IndexLinear()
Base.getindex(S::SquaresVector, i::Int) = i*i
```

The same idea in Nim is a concept: say what a type must have, then write functions once for
every type that has it. This runs when the page is built:
"""

nbCode:
  type ArrayLike = concept
    proc len(a: Self): int
    proc at(a: Self, i: int): float

  # an array that stores its numbers
  type Dense = object
    data: seq[float]
  proc len(a: Dense): int = a.data.len
  proc at(a: Dense, i: int): float = a.data[i]

  # an array that stores nothing: the squares, as in Julia's manual
  type Squares = object
    count: int
  proc len(s: Squares): int = s.count
  proc at(s: Squares, i: int): float = float((i + 1) * (i + 1))

  # written once, for anything that is ArrayLike
  proc total[A: ArrayLike](a: A): float =
    for i in 0 ..< a.len: result += a.at(i)
  proc mean[A: ArrayLike](a: A): float = total(a) / a.len.float

  echo total(Squares(count: 4))            # 1 + 4 + 9 + 16
  echo mean(Dense(data: @[1.0, 2.0, 6.0]))

nbText: """
Three more things in Julia are worth knowing.

**Fast paths are opt-in interfaces of their own.** An array whose elements sit in memory at fixed
steps can say so by defining `strides(A)` and a pointer to its first element. The manual calls
this the [strided array interface](https://docs.julialang.org/en/v1/manual/interfaces/#man-interface-strided-arrays):
such an array "can utilize BLAS and LAPACK routines", with a warning not to define the methods
"if the underlying storage is not actually strided". Broadcasting has
[its own interface](https://docs.julialang.org/en/v1/manual/interfaces/#man-interfaces-broadcasting)
too, where an array type chooses the type of the result.

**GPU arrays reuse the idea one level up.** [GPUArrays.jl](https://github.com/JuliaGPU/GPUArrays.jl)
describes itself as "the counterpart of Julia's `AbstractArray` interface, but for GPU array
types": a new GPU backend subtypes `AbstractGPUArray`, provides a way to run kernels, and
"broadcasting, `mapreduce` and the other reductions, sorting, scans" then work "without further
methods". CUDA.jl, Metal.jl, oneAPI.jl and AMDGPU.jl are built on it.

**The built-in array is now written in Julia.** Since Julia 1.11 there is a lower-level `Memory`
type, and "most of the `Array` type is now implemented in Julia on top of `Memory`"
([release notes](https://github.com/JuliaLang/julia/blob/release-1.11/NEWS.md)). The array is
less special than it was.
"""

nbNote """
The interface is a table in a manual. Nothing checks that a type satisfies it, or that a function
uses only what it promises. The best known case is where indices start. `AbstractArray` lets an
array choose its own indices, and Julia's documentation for developers has a page,
[Arrays with custom indices](https://docs.julialang.org/en/v1/devdocs/offset-arrays/), that says
it plainly: "unconventional indexing breaks many people's assumptions that all arrays start
indexing with 1", and "the most frustrating bugs would be incorrect results or segfaults". Its
example is a loop `for i = 1:length(src)` marked `@inbounds`.

Yuri Vishnevsky's essay [Why I no longer recommend Julia](https://yuri.is/not-julia/) is the best
known telling of this from a user. He calls arrays with offset indices "a strong source of
correctness bugs": "using them would often result in out-of-bounds memory accesses, just like
those one might encounter in C or C++", and the cause was "not the indexing alone but its use
together with another Julia feature", `@inbounds`. His general point is the one above: "Julia
has no formal notion of interfaces, generic functions tend to leave their semantics unspecified
in edge cases". (Read on 24 December 2026, when the host became reachable.)
[ArrayInterface.jl](https://github.com/JuliaArrays/ArrayInterface.jl) exists because
"the AbstractArray interface in Base Julia is still relatively young": it is "a staging ground"
for extensions to it.
""", nkWarning, "What Julia regrets"

nbText: """
## Rust: four libraries and no interface

Rust has no array in the language beyond fixed-size arrays and slices, and no shared interface
between its array packages. Each of the four below is its own world, and converting between
them is the user's job.

### ndarray: one struct, generic over who owns the data

[ndarray](https://github.com/rust-ndarray/ndarray) is the NumPy of Rust: n dimensions, strided
views, broadcasting. Its one type is `ArrayBase<S, D>`: `S` says who owns the data (an owned
buffer, a borrowed view, a shared one, a copy-on-write one), `D` is the rank (`Ix1` to `Ix6`
fixed at compile time, or `IxDyn` at run time). `Array` and `ArrayView` are aliases of it. Matrix
multiplication is plain Rust by default, and BLAS behind the feature `blas`.

Its regret is how a function takes an array. For years there were several ways, and the general
one was this:

```rust
fn sum<S>(a: &ArrayBase<S, Ix1>) -> f64
where S: Data<Elem = f64>;
```

The [notes of release 0.17.0](https://github.com/rust-ndarray/ndarray/blob/master/RELEASES.md)
(14 October 2025) call it "powerful but verbose and often hard to read", and introduce a
reference type, `ArrayRef`, that every array can be borrowed as:

```rust
fn sum(a: &ArrayRef1<f64>) -> f64;
```

It "behaves like `&[T]` for `Vec<T>`". The first version of it was unsound and was withdrawn;
0.17.1 fixed it. The lesson is not about Rust: **the type a function takes should be the view,
and the owner should turn into a view for free.**

### nalgebra: the sizes in the type

[nalgebra](https://github.com/dimforge/nalgebra) is for linear algebra and geometry: vectors and
matrices only, column-major. Its one type is `Matrix<T, R, C, S>`, where `R` and `C` are the
number of rows and columns, each either a number known to the compiler or `Dyn`. So a 3 by 3
matrix lives on the stack and a product of mismatched sizes does not compile, while `DMatrix` is
sized at run time. Nim can say the same thing with `static int`:
"""

nbCode:
  type Mat[R, C: static int] = object
    data: array[R * C, float]

  proc `*`[R, K, C: static int](a: Mat[R, K], b: Mat[K, C]): Mat[R, C] =
    for i in 0 ..< R:
      for j in 0 ..< C:
        for k in 0 ..< K:
          result.data[i * C + j] += a.data[i * K + k] * b.data[k * C + j]

  var a: Mat[2, 3]
  var b: Mat[3, 4]
  echo compiles(a * b)   # 2x3 times 3x4
  echo compiles(b * a)   # 3x4 times 2x3: the compiler refuses

nbText: """
The price is that every function is generic over sizes and storage, and error messages are long.
The Array API standard has functions whose result has a shape known only at run time (`reshape`,
`nonzero`), so sizes in the type cannot be nimarray's main array. They can be a second one, later.

### faer: pure Rust, and fast

[faer](https://github.com/sarah-quinones/faer-rs) "implements low level
linear algebra routines and a high level wrapper for ease of use, in pure rust". It does not call
BLAS: its matrix product and its decompositions are its own, and it publishes
[benchmarks](https://faer.veganb.tw/benchmarks/) against the libraries it does not use. It has
three matrix types from the start, `Mat` (owns), `MatRef` and `MatMut` (borrow). For nimarray it
is the proof that the plain version of a borrowed piece
([decision 0006](../../decisions/#0006-a-core-for-both-compilers-what-is-missing-or-borrowed-lives-here-first-behind-switches))
need not stay slow for ever. Its benchmark page could not be read from here.

### Burn: a backend trait, and what happened to it

[Burn](https://github.com/tracel-ai/burn) is a deep learning framework, and the Rust project
whose design is nearest to nimarray's plan: a `Backend` trait that a backend implements, and
tensors written against it. Two things it does are worth copying, and one it undid.

**Backends that wrap backends.** Automatic differentiation is not a feature of each backend. It
is a backend that takes another backend and adds gradients: "Burn implements this by decorating
a concrete backend". Fusion (joining several operations into one kernel) and remote execution
are decorators too, and they compose. This is how a tracer can sit in front of any nimarray
backend without the backend knowing.

**One kernel language for many chips.** With its own compiler, CubeCL, kernels are written
"once in Rust" and "run on CUDA, ROCm, Metal, Vulkan and WebGPU". In the same release it removed its Candle
backend and deprecated the ones built on ndarray and on LibTorch: it now stands on its own
backends.

**What it undid.** Until this autumn a tensor was `Tensor<B, D>`, with the backend `B` as a type
parameter, and every model was generic over `B`. The
[notes of release 0.22.0](https://github.com/tracel-ai/burn/releases) (6 October 2026) say:
"models and tensors no longer carry a backend generic. Devices select where and how they run,
and editing a model requires much less recompilation." A tensor is now `Tensor<2>`, made on a
`Device` chosen at run time:

```rust
let device = Device::wgpu(Default::default()).autodiff();
let x: Tensor<2> = Tensor::random([32, 32], Distribution::Default, &device);
```

The `Backend` trait is still there underneath ("Burn is still built around the `Backend`
trait"); what changed is that user code no longer sees it. The cost is that some checks moved
to run time: the README says that `backward()` "checks graph participation at runtime".
"""

nbNote """
Burn's own [post on the release](https://tracel.ai/blog/release-0.22.0/) and its
[migration guide](https://burn.dev/books/burn/migrating-to-0.22.html) say more than the release
notes. The reason: the generic backend "gave us a flexible architecture, but it also tied
application code to a large dependency chain during compilation". The gain they report is in
rebuild times, "up to 15× faster": their example network went from 28.42 seconds to 4.57. The
cost: removing the autodiff bound "moves precondition checks to runtime". And one sentence that
matters for a library that wants to be an interface: "Out-of-tree backends are not supported in
Burn 0.22." Operations can be added to the built-in backends, but a third party cannot register
a new one.

So the trade is sharper than the paragraph above says: Burn bought fast rebuilds and simple user
code, and paid with the openness of the set of backends, for now.
""", nkInfo, "Added on 24 December 2026, from Burn's own pages"

nbNote """
nimarray's decision 0002 is "generic over concepts": a function like `mean` is compiled again for
each backend it is used with, as Burn's models were. Burn found that this made every type in an
application depend on the backend, and made a small edit recompile a lot. Nim compiles generics
the same way Rust does (a copy per type), so the question is real for us.

It is not a reason to change course before there is code. It is a thing to measure in the step
*The concepts*: how long a small estimator takes to compile against one backend and against
two, on Nim and on Nimony. And it is a reason to keep the door that decision 0003 already has:
a backend behind a C ABI is picked at link time or at run time, not by a type parameter.

**For Pietro:** should the step *The concepts* also measure compile time, and should the
alternative (one array type, the backend chosen at run time behind the C ABI) be written down as
a decision record now, or after the measurement?

**Pietro's answer**, 24 December 2026, in a decision quiz of three rounds: the backend is chosen
at run time ("I already feel like the answer should be at runtime"); the set of backends is
closed for now ("we could start with closed and open it up later"); and the built-in backends
are reached directly, without a table of functions, accepting a rewrite on the day the set is
opened ("the interface should not add costs"). It is
[decision 0015](../../decisions/#0015-the-backend-is-chosen-at-run-time-from-a-closed-set-reached-directly).
The same record has two rules he accepted afterwards: one module chooses the backend, and every
backend passes the same conformance test. Measuring compile time in the step *The concepts* is
[decision 0016](../../decisions/#0016-the-step-the-concepts-measures-compile-time-and-the-cost-of-dispatch-once),
accepted too, once it was explained ("Yes"). The measuring belongs to that step.
""", nkQuestion, "A question from Burn"

nbText: """
## C++: lazy libraries, and a view in the standard

### Eigen: expressions that are computed later

[Eigen](https://gitlab.com/libeigen/eigen) is the linear algebra library most C++ programs use:
headers only, vectors and matrices, `Matrix<Scalar, Rows, Cols>` with each size fixed or
`Dynamic`, column-major by default. Version 5.0.0 came out on 30 September 2025, four years
after 3.4.0. It can hand its products to an external BLAS when `EIGEN_USE_BLAS` is defined.

Its signature idea is the *expression template*. `a + b` does not add anything: it returns a
small object that remembers `a` and `b` and knows how to compute one element. Only assigning to
a matrix runs the loop, once, with no temporary array for the intermediate results. A sketch of
the idea in Nim, counting the work:
"""

nbCode:
  type
    Vec = seq[float]
    Sum = object          # the expression a + b, not computed yet
      a, b: Vec

  var additions = 0
  proc `+`(a, b: Vec): Sum = Sum(a: a, b: b)
  proc at(e: Sum, i: int): float =
    inc additions
    e.a[i] + e.b[i]
  proc eval(e: Sum): Vec =
    for i in 0 ..< e.a.len: result.add e.at(i)

  let c = @[1.0, 2.0, 3.0] + @[10.0, 20.0, 30.0]
  echo "after a + b: ", additions, " additions"
  echo c.at(0), " ", c.at(0)
  echo "after reading one element twice: ", additions, " additions"
  echo eval(c)

nbText: """
The last lines show the trap. `c` looks like an array and is not one: every read computes
again. In C++ the expression also holds references to `a` and `b`, which may be gone by the time
it is read.
"""

nbNote """
Eigen's documentation has a page of [common pitfalls](https://gitlab.com/libeigen/eigen/-/blob/master/doc/Pitfalls.dox)
whose advice is: "do not use the auto keywords with Eigen's expressions, unless you are 100% sure
about what you are doing". With `auto C = A*B;` the product "will be carried out multiple
times", and an expression can outlive the temporary it refers to. The same page points to another on *aliasing*,
for "wrong results in statements where the destination appears on the right hand side of the
expression": the result is written while it is still being read.

xtensor's [pitfalls page](https://xtensor.readthedocs.io/en/latest/pitfall.html) has the same
story: naming an intermediate result with `auto tmp` inside a function "introduced a bug",
because the expression that is returned still refers to `tmp` after it is destroyed.
""", nkWarning, "What Eigen and xtensor warn about"

nbText: """
### xtensor: NumPy's shape, C++'s machinery

[xtensor](https://github.com/xtensor-stack/xtensor) is "multi-dimensional arrays with
broadcasting and lazy computing", with containers "inspired by NumPy". It answers the rank
question three times: `xarray` (rank at run time), `xtensor<T, N>` (rank in the type),
`xtensor_fixed` (the whole shape in the type). Everything is an *expression*, and an "adaptor"
turns memory owned by someone else into one: that is how it works on NumPy, Julia and R arrays in
place. For nimarray it shows that one interface can serve three trade-offs of the rank, at the
price of the laziness above.

### mdspan: the view comes first

C++23 added `std::mdspan`: a multi-dimensional *view*. It owns nothing and computes nothing. It is a pointer and three
choices: the extents (each fixed or dynamic), a *layout policy* (how indices become a position:
row-major, column-major, strided, or your own), and an *accessor policy* (how a position becomes
an element). Its [reference implementation](https://github.com/kokkos/mdspan) comes from the Kokkos project,
a library for supercomputers, where it "underpins the primary data structures".

The layout policy is the small idea worth understanding. The same six numbers are two different
matrices, depending on the order one reads them in:
"""

nbCode:
  type Layout = enum rowMajor, columnMajor

  proc at(buffer: openArray[float], rows, cols: int, layout: Layout, i, j: int): float =
    case layout
    of rowMajor: buffer[i * cols + j]       # C, NumPy's default
    of columnMajor: buffer[i + j * rows]    # Fortran, Julia, R, Eigen, BLAS

  let buffer = [1.0, 2, 3, 4, 5, 6]
  for layout in Layout:
    echo layout
    for i in 0 ..< 2:
      var row: seq[float]
      for j in 0 ..< 3: row.add buffer.at(2, 3, layout, i, j)
      echo "  ", row

nbText: """
The working draft of the next standard, read from [its source](https://github.com/cplusplus/draft),
has `submdspan` (slicing, which was left out of C++23), padded layouts, and a header `<linalg>`:
"basic linear algebra algorithms" in the shape of BLAS, whose functions "view those elements
through `mdspan`". There is no owning multi-dimensional array in the draft. The order was: first
the view, then algorithms on the view, and the container last, if ever.

That order is the lesson. A view that every library can produce is worth more than a container
that every library must adopt. The cost is visible too: `mdspan` has no arithmetic and no
broadcasting, so it is a vocabulary for passing arrays around, not an array library.

## Fortran: the compiler owns the array

Fortran has had arrays since 1957, and since Fortran 90 whole arrays are values of the language:
`c = a + b` adds two arrays, `a(2:5, :)` is a section, a function declared `elemental` applies to
every element. Arrays are [column-major](https://fortran-lang.org/learn/quickstart/arrays_strings/),
start at 1 unless declared otherwise, and have a declared rank of at most 15.

```fortran
real :: a(3, 4), b(3, 4), c(3, 4)
c = a + 2.0 * b          ! whole arrays, no loop
c(:, 1) = 0.0            ! a section: the first column
```

There is one array and no interface: nothing plugs in. In exchange the compiler knows
everything, and BLAS and LAPACK, which every other row of the table ends up calling, are written
in Fortran against that array.

What Fortran took long to get is a way out. An array passed with its shape (an *assumed-shape*
argument) travels as a hidden descriptor that each compiler laid out in its own way, so C could
not read it. Fortran 2018 made it standard: the header `ISO_Fortran_binding.h` defines a C
struct, `CFI_cdesc_t`. This is it in [gfortran's copy](https://github.com/gcc-mirror/gcc/blob/master/libgfortran/ISO_Fortran_binding.h), abridged, with one comment added:

```c
typedef struct CFI_dim_t {
  CFI_index_t lower_bound;
  CFI_index_t extent;
  CFI_index_t sm;          // the stride, in bytes
} CFI_dim_t;

typedef struct CFI_cdesc_t {
  void *base_addr;
  size_t elem_len;
  int version;
  CFI_rank_t rank;
  CFI_attribute_t attribute;
  CFI_type_t type;
  CFI_dim_t dim[];
} CFI_cdesc_t;
```

A pointer, the size and type of an element, the rank, and for each dimension an extent and a
stride. That is a strided array as a C struct, with a version field, agreed by a standard. It is
exactly the thing nimarray's backends need to pass across a C ABI.

## APL and its family: everything is an array

In APL (Kenneth Iverson's notation of 1962, a running language from 1966) and its descendants J,
K and BQN there is no scalar: a number is an array of rank 0. The words *shape*, *rank* and
*reshape* are APL's. Two ideas are still ahead of most libraries.

```text
      m ← 2 3 ⍴ ⍳6      ⍝ reshape 1..6 into 2 rows of 3
      +/ m               ⍝ sum along the last axis
6 15
      +⌿ m               ⍝ sum along the first axis
5 7 9
```

**Rank as an operator.** In J and BQN a function is written for cells of one rank (a function on
vectors, say) and a *rank* modifier applies it to every such cell of a bigger array. It is
broadcasting for functions, not only for arithmetic.

**The leading axis convention.** BQN's documentation [explains it](https://mlochbaum.github.io/BQN/doc/leading.html):
functions work on the first axis, treating an array "as a list of its major cells", "because the
Rank modifier then allows it to apply to later axes as well". NumPy took the opposite default
for broadcasting (shapes are aligned from the last axis) and an `axis` argument on each
function, and the Array API standard follows NumPy. nimarray follows the standard, so this is
context, not a change. The history is the subject of a
[planned side quest](../../side-quests/).

## R: every value is a vector

R has no scalars either: `3` is a numeric vector of length 1. A matrix is a vector with an
attribute, `dim`; an array of any rank is the same with a longer `dim`. Storage is column-major
and indices start at 1.

```r
x <- 1:6
dim(x) <- c(2, 3)        # now a 2 by 3 matrix, filled by column
x[1, ]                   # a row... which comes back as a plain vector
```

Instead of broadcasting R has *recycling*: in `a + b` "the shorter vector is recycled as often as
need be" ([An Introduction to R](https://cran.r-project.org/doc/manuals/r-release/R-intro.html)).
The rule looks only at lengths, never at shapes:
"""

nbCode:
  proc recycle(a, b: seq[float]): seq[float] =
    for i in 0 ..< max(a.len, b.len):
      result.add a[i mod a.len] + b[i mod b.len]

  echo recycle(@[1.0, 2, 3, 4, 5, 6], @[10.0, 20])
  echo recycle(@[1.0, 2, 3, 4, 5, 6], @[10.0, 20, 30, 40])

nbText: """
The first line is what one wants. The second is almost certainly a mistake, and R answers it
anyway, with a warning that the longer length is not a multiple of the shorter. NumPy and the
standard refuse it: shapes `(6,)` and `(4,)` do not broadcast.

Two things R got right. **The BLAS is a shared library that can be replaced** without
recompiling R or any package: the [administration manual](https://cran.r-project.org/doc/manuals/r-release/R-admin.html)
describes OpenBLAS, BLIS, ATLAS and MKL as alternatives to the plain reference BLAS it ships.
And **ALTREP**, since R 3.5.0 (2018), is "a framework that allows packages to provide alternate
representations of basic R objects": a vector that is really a file on disk, or a range that
stores two numbers. It is an interface under the one array type, added about twenty-five years
after the type, in C, and its release note called it "still experimental". Starting with the interface
is cheaper.

Its regrets are the ones every R user learns: the row that silently becomes a vector unless one
writes `drop = FALSE`, and recycling. Both are a single type trying to be scalar, vector and
matrix at once.

## Mojo: an array type that left the standard library
"""

nbNote """
The first version of this section was written from search results, because Mojo's own sites
could not be reached, and it gave a reason for the removal that the sources do not give (freedom
to change the type without breaking the standard library). Pietro allowed the hosts, the release
notes and the forum were read on 24 December 2026, and the paragraph below is the corrected one.
""", nkInfo, "Corrected on 24 December 2026"

nbText: """
Mojo is Modular's language for AI in Python's syntax; it reached 1.0 on 11 August 2026. It has a
`SIMD` type in its standard library, and it has had several tensor types that came and went. In
May 2025 Modular's [roadmap](https://forum.modular.com/t/whats-next-for-mojo-near-term-roadmap/1395)
announced "deprecating `max.Tensor` in favor of a cleaner type hierarchy", "removing `NDBuffer`
from the kernel library APIs", and "standardizing on `ManagedTensorSlice` for host-side
operations and `LayoutTensor` for device-side (GPU) operations". When a user
[asked for a tensor in the standard library](https://forum.modular.com/t/about-the-decision-of-removing-the-max-tensor-apis-in-mojo/1519),
Brad Larson of Modular answered about the old one: "It is fundamentally incompatible with use on
GPUs, and we found that its design posed a lot of problems." The
[notes of v0.26.1](https://mojolang.org/releases/v0.26.1/) (29 January 2026) finish the job:
"`NDBuffer` has been removed. Use `LayoutTensor` instead."

The NumPy of Mojo is a community package, [NuMojo](https://github.com/Mojo-Numerics-and-Algorithms-group/NuMojo):
"`NDArray` is a Mojo-native SIMD-backed type, not a binding around NumPy or MAX's tensor types",
meant as "a familiar and essential building block for other Mojo libraries", "without the
additional weight of a machine learning back-propagation system". It says of itself that it "is
still early and may introduce breaking changes between minor versions".

There are two lessons. An array designed for memory the CPU can see did not survive the GPU: the
type had to be replaced, not extended. That is the reason nimarray's concepts are split by
capability, so that an array whose data lives elsewhere is a full citizen from the first day.
And an array type in a standard library is a promise that is hard to take back; nimarray is a
package, with a version, measured against a standard that has versions.

## Zig: no operators, on purpose

Zig's reference is short about it: "There is no operator overloading. When you see an operator
in Zig, you know that it is doing something from this table, and nothing else"
([language reference](https://ziglang.org/documentation/master/#Operators)). So no library can
make `a + b` add two arrays. What the language has is `@Vector`: a fixed-length group of numbers
"operated on in parallel, using SIMD instructions if possible", for which `+` does work, because
the compiler defines it.

Array libraries in Zig therefore spell everything as method calls, and the notable one is not a
NumPy at all. [ZML](https://github.com/zml/zml) is "a production inference stack": its `Tensor`
"is basically a `Shape` with an attached MLIR value". A model's `forward` function is compiled,
once, into a program for an accelerator, and data lives in a `Buffer` "allocated
on an accelerator" that the CPU may not even be able to see. Its four words (`Shape`, `Slice`,
`Buffer`, `Tensor`) are a clean statement of the three arrays of a
[planned side quest](../../side-quests/): data here, data elsewhere, no data yet.

For nimarray Zig is a reminder that operators are sugar. The standard names every operation as a
function (`add`, `multiply`, `matmul`); the operators are defined in terms of them, never the
other way round.

## What was not covered

D's [Mir](https://github.com/libmir/mir-algorithm) (`ndslice`), Chapel's domains, Futhark, Swift
for TensorFlow, Go's Gonum, Haskell's Accelerate and OCaml's Owl are all worth a look and were
not read. If one of them turns out to matter, it gets a post of its own.

Nothing here was run: no Julia, Rust, C++, Fortran, APL, R, Mojo or Zig was compiled for this
post. The code in other languages is quoted from the sources linked beside it, or (the Fortran,
R and APL snippets) written from the language's own documentation and not executed. The Nim
examples run when the page is built.

## What this changes for nimarray

| From | What nimarray takes | Where it goes |
| --- | --- | --- |
| Julia | A small required interface, with everything else derived from it; fast paths (strided memory) as separate, optional concepts | the step *The concepts* |
| Julia | An interface nobody checks is a source of wrong results: ship a conformance test that any backend can run, beside the concepts | the step *The concepts*, proposed |
| ndarray, mdspan, faer | Functions take a view; an owner becomes a view for free | the steps *The concepts* and *The reference CPU backend* |
| nalgebra, xtensor | The main array has its rank at run time, as the standard needs; sizes in the type can be a second array type later | noted, no step yet |
| Burn | Autodiff and tracing as backends that wrap a backend | the side quest *Three arrays from first principles* |
| Burn | A backend as a type parameter costs compile time and spreads through user code: measure it early | the question above |
| Eigen, xtensor | The reference implementation is eager; laziness is a backend, not a property of the array type | confirms the plan |
| Fortran | Read `CFI_cdesc_t` (and DLPack, which the standard uses) before designing the descriptor that crosses the C ABI | the step *The backend behind a C ABI* |
| Fortran, Julia, R, Eigen | Most of the numerical world is column-major and LAPACK expects it: strides must express both orders from the first backend | the step *The reference CPU backend* |
| R, Eigen, ndarray, faer | A plain default, a fast version behind a switch, the two compared | confirms decision 0006 |
| R | Broadcasting by shape, never recycling by length; an index drops a dimension and a slice keeps it, as the standard says | confirms decision 0004 |
| Mojo | An array designed around memory the CPU can see had to be replaced for the GPU: no concept may assume a pointer. And the array belongs in a versioned package | the step *The concepts*; confirms the plan |
| Burn | A closed set of backends is what run-time dispatch cost Burn: if nimarray ever dispatches at run time, a third party must still be able to add a backend | the question above |
| Zig | Every operator is sugar for a named function of the standard | the step *The first thirty functions* |
| APL | Leading axes and a rank operator: not adopted, the standard chose NumPy's way | the side quest *The first arrays* |

Nothing in the roadmap or in a decision record was changed by this post. Two rows are proposals
that a later step can take or leave (the conformance test, the descriptor), and one is a
question for Pietro (what Burn undid).

## Sources

Read for this post, in December 2026:

- Julia: the manual's [Interfaces](https://docs.julialang.org/en/v1/manual/interfaces/) and the
  developer page [Arrays with custom indices](https://docs.julialang.org/en/v1/devdocs/offset-arrays/),
  from their source in the [Julia repository](https://github.com/JuliaLang/julia); the
  [release notes of 1.11](https://github.com/JuliaLang/julia/blob/release-1.11/NEWS.md); the
  READMEs of [GPUArrays.jl](https://github.com/JuliaGPU/GPUArrays.jl) and
  [ArrayInterface.jl](https://github.com/JuliaArrays/ArrayInterface.jl).
- Rust: ndarray's [`lib.rs`](https://github.com/rust-ndarray/ndarray/blob/master/src/lib.rs) and
  [release notes](https://github.com/rust-ndarray/ndarray/blob/master/RELEASES.md); nalgebra's
  [`matrix.rs`](https://github.com/dimforge/nalgebra/blob/main/src/base/matrix.rs) and
  [`alias.rs`](https://github.com/dimforge/nalgebra/blob/main/src/base/alias.rs); faer's
  [README](https://github.com/sarah-quinones/faer-rs); Burn's
  [README](https://github.com/tracel-ai/burn) and [release notes](https://github.com/tracel-ai/burn/releases).
- C++: Eigen's [changelog](https://gitlab.com/libeigen/eigen/-/blob/master/CHANGELOG.md), its
  pitfalls page and its page on BLAS backends, from their source; xtensor's
  [README](https://github.com/xtensor-stack/xtensor) and pitfalls page; the README of the
  [reference implementation of mdspan](https://github.com/kokkos/mdspan); the
  [source of the C++ working draft](https://github.com/cplusplus/draft) (`containers.tex`,
  `numerics.tex`).
- Fortran: fortran-lang's [quickstart on arrays](https://fortran-lang.org/learn/quickstart/arrays_strings/),
  from its source; gfortran's [`ISO_Fortran_binding.h`](https://github.com/gcc-mirror/gcc/blob/master/libgfortran/ISO_Fortran_binding.h).
- APL family: BQN's [The leading axis convention](https://mlochbaum.github.io/BQN/doc/leading.html),
  from its source.
- R: [An Introduction to R](https://cran.r-project.org/doc/manuals/r-release/R-intro.html), the
  R Language Definition, [R Installation and Administration](https://cran.r-project.org/doc/manuals/r-release/R-admin.html)
  and the news of R 3.5.0, from the [mirror of R's source](https://github.com/wch/r-source).
- Mojo: [NuMojo's page](https://github.com/Mojo-Numerics-and-Algorithms-group/NuMojo); and, on
  24 December 2026, the [release notes of v0.26.1](https://mojolang.org/releases/v0.26.1/), the
  [list of releases](https://mojolang.org/releases/), Modular's
  [roadmap of May 2025](https://forum.modular.com/t/whats-next-for-mojo-near-term-roadmap/1395)
  and the [forum thread on the removed tensor](https://forum.modular.com/t/about-the-decision-of-removing-the-max-tensor-apis-in-mojo/1519).
- Also on 24 December 2026: Yuri Vishnevsky's [Why I no longer recommend Julia](https://yuri.is/not-julia/);
  Burn's [post on release 0.22.0](https://tracel.ai/blog/release-0.22.0/) and its
  [migration guide](https://burn.dev/books/burn/migrating-to-0.22.html).
- Zig: the [language reference](https://ziglang.org/documentation/master/), from its source;
  ZML's [README](https://github.com/zml/zml) and its page of concepts.

Named and not read (on 23 December the sandbox this was written in reached GitHub and little
else; the first three of the original list were read the day after and moved up):

- The discussion of Yuri Vishnevsky's essay on Julia's forum, and Burn's post on release 0.21.
- The WG21 papers behind `mdspan`, `submdspan` and `<linalg>` (P0009, P2630, P1673): the working
  draft was read instead.
- Kenneth Iverson's *A Programming Language* (1962) and *Notation as a Tool of Thought* (1979):
  the dates, and the claim about APL's words, are from memory of the secondary literature, and the side quest on the first arrays
  will read them properly.
"""

nbSave
