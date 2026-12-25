## devlog: 25 Dec 2026 AW build.18 | The first lines a user types | Plain brackets for every list, a new array made like another one, and nothing of ours to include. Seven awkward lines, how others write them, and what each became.
## kind: build
import std/[json, strformat, strutils]
import nimib
import nimarray
import ../blocks

nbInit
nb.usePost()
nb.builtWith("tests/test_first_lines.nim", "Every line of this post and more, on Nim, Nimony and JavaScript.")
nb.builtWith("src/nimarray/compat/lastnames.nim", "What Nimony needs for a list beside a named argument.")
nb.builtWith("docs/decisions/0094-the-first-lines.md", "The proposed record.")

const here = docsDir / "devlog" / "data" / "the_first_lines"
let calls = parseFile(here / "calls.json")["libraries"]
proc count(library, which: string; besides: openArray[string] = []): int =
  ## Calls of a kind, for every maker but these.
  for maker, n in calls[library][which]:
    if maker notin besides: result += n.getInt
proc placed(library: string; besides: openArray[string] = []): int = count(library, "both", besides) + count(library, "device", besides)
const plain = ["asarray", "arange"]

nbNote("""
- **A list is written in plain brackets everywhere**: `asarray([1.0, 2.0])`, `reshape(a, [2, 2])`, `sum(a, axis = [0, 1])`. Before, each wanted an `@`.
- **`like = x` makes a new array to use with `x`**, with its dtype and on its backend: `zeros(3, like = x)`, `asarray(0.5, like = x)`.
- **A backend can follow the data**: `asarray([1.0, 2.0], bkTape)`.
- **A program for Nimony includes nothing of ours.** It never had to.
- **Two lines stay as they are, on purpose**: a number does not become an array by itself, and there is no value that means *no array*.
- **We found a fault on the way**: `asarray(@[1, 2], dtFloat32)` failed.
- Programs written for 0.1 compile as they are, and nothing is slower that matters.
""", nkDone, "What we found")

nbText: """
The programs we wrote with nimarray, a piece of SciPy and a logistic regression, left a [list of awkward lines](../milestone-four/). They are
the lines of a first program, so everybody meets them. They are cheap to change now, while few programs exist. This changes what a user types, so
the record waits for Pietro, and this post is made to be judged from: each line before, after, and what others do.

## All seven, before and after

| | Before | After |
|---|---|---|
| 1 | `asarray(@[1.0, 2.0])` | `asarray([1.0, 2.0])` |
| 2 | `reshape(a, @[2, 2])` | `reshape(a, [2, 2])` |
| 3 | `asarray(@[1.0], dtFloat64, bkTape)` | `asarray([1.0], bkTape)` |
| 4 | `zeros(@[k], dtype(x), backend(x))` | `zeros(k, like = x)` |
| 5 | `f(x, asarray(0.5, dtype(x), backend(x)))` | `f(x, asarray(0.5, like = x))` |
| 6 | a NaN stands for an argument left out | the same, or an overload |
| 7 | `include nimarray/compat/canfail` | nothing |

The `@` still works, so no program has to change.

## Plain brackets

In Nim, `[1.0, 2.0]` is an array of fixed length and `@[1.0, 2.0]` a `seq`, a list that can grow. Our functions asked for a `seq`, though they never grow it.
Nim has a type for *either*, `openArray`, and other libraries use it or something like it:

| Library | Numbers | A shape |
|---|---|---|
| NumPy | `np.asarray([1.0, 2.0])` | `np.zeros((2, 3))` |
| Arraymancer (Nim) | `[1.0, 2.0].toTensor` | `zeros[float](2, 3)` |
| ndarray (Rust) | `array![1.0, 2.0]` | `Array::zeros((2, 3))` |
| MLX (Swift) | `MLXArray([1.0, 2.0])` | `MLXArray.zeros([2, 3])` |
| nimarray, now | `asarray([1.0, 2.0])` | `zeros([2, 3])` |

Nobody asks for a mark in front of the bracket. Arraymancer also takes the lengths of a shape one after the other. We do not, because what follows a shape here
is a value to fill it with, a dtype or a backend, and `full(2, 3, 7)` would be read in two ways.
"""

nbCode:
  echo asarray([[1.0, 2.0], [3.0, 4.0]])
  let a = reshape(arange(6), [2, -1])
  echo sum(a, axis = [0, 1]), " ", a[[1, 0]]
  echo asarray(@[@[1, 2], @[3, 4]])         # a seq from another part of a program

nbText: """
`asarray` was fifteen procedures, one for each kind of number and each depth of nesting. It is now one, which goes down into the lists until it finds numbers. This is the part that does:
"""
nbText: codeOf("src/nimarray/functions.nim", "gatherLists")
nbText: """
Nim takes the kind of a list from its first number: `[1.0, 2]` is floats, and `[1, 2.5]` does not compile. A list with rows of different lengths can only
be typed with `@`, and fails when the program runs.

### The fault behind it

A list of whole numbers could not be asked for as floats. The old library said:

```text
asarray(@[1, 2], dtFloat32)    fails: values of 0 floats for the shape (2)
asarray(@[1, 300], dtInt8)     gives [1, 44]
```

The first is a line many people type. The second hides a mistake, and NumPy 2 refuses it. Now a list follows the rule that one number already had: it takes the dtype, or fails.
"""
nbCode:
  echo asarray([1, 2], dtFloat32)
  try: echo asarray([1, 300], dtInt8)
  except ArrayError as problem: echo problem.msg

nbText: &"""
## An array like another one

This is the line that matters most once a program is more than a page. A function is given an `x`. It needs a zero, a column of ones, a constant. The
new array has to live where `x` lives, or the next operation fails. And it should hold what `x` holds: `zeros(3)` is `float64`, and one of those beside a
`float32` array makes everything after it `float64`. Nothing fails, the program is only slower and uses twice the memory.

scikit-learn and SciPy are written to run on many array libraries, so they have the same line to type. In Python it is

```python
xp.asarray(1.0 / n_samples, dtype=X.dtype, device=array_device(X))
```

We counted every call that makes an array this way, on a library the function was given (scikit-learn 1.10.0, SciPy 1.18.1, tests left out):

| Calls that name a device | scikit-learn | SciPy |
|---|---:|---:|
| all | {placed("scikit-learn")} | {placed("SciPy")} |
| of them, name the dtype too | {count("scikit-learn", "both")} | {count("SciPy", "both")} |
| only `zeros`, `ones`, `empty`, `full`, `eye`, `linspace` | {placed("scikit-learn", plain)} | {placed("SciPy", plain)} |
| of them, name the dtype too | {count("scikit-learn", "both", plain)} | {count("SciPy", "both", plain)} |

So whoever makes an array from nothing and says where nearly always says what it holds too. `like = x` is both in one word. (Not every dtype in the count is that of the same array. We
did not follow each variable to where it comes from.)
"""
nbCode:
  let x = asarray([0.5, 1.5], dtFloat32, bkTape)
  let ones2 = ones(2, like = x)
  echo dtype(ones2), " ", backend(ones2)
  echo dtype(x * asarray(0.5, like = x))

nbText: """
Others have it under several names:

- **PyTorch**: `x.new_zeros(3)`, with the dtype and the device of `x`.
- **NumPy**: `np.zeros_like(x)` has the dtype of `x`, and its shape too. `np.zeros(3, like=x)` exists since 2020 and means less than ours: it picks the *library* that makes the array, and the dtype stays `float64`.
- **MLX**: `zeros(like: x)`, dtype and shape.
- **The Array API standard**: only `dtype=` and `device=`. It says its choice is the most explicit one, "with its only downside being verbosity".

When the place matters and the dtype does not, give the backend. Positions are whole numbers whatever `x` holds: `arange(n, backend(x))`.

The formulas of our collection got shorter, and one got better. This one turned `float32` into `float64` before:

```nim
result = x[ellipsis, newaxis] * asarray(@[1.0, 10.0], backend = backend(x))   # before
result = x[ellipsis, newaxis] * asarray([1.0, 10.0], like = x)                # after
```

And the logistic regression:

```nim
var w = lbfgs(zeros(@[k * p], backend = backend(X)), ...)   # before
var w = lbfgs(zeros(k * p, like = rows), ...)               # after
```
"""
nbNote("""
`like` as *the dtype and the backend*, although NumPy's `like=` leaves the dtype alone? A NumPy user who knows it may expect `float64`. We recommend it: the word already means this in
`zerosLike`, and few people know NumPy's. The other ways are another word for it, or `like` for the backend alone.

**Pietro's answer**, 25 December 2026: as built. [Decision 0094](../../decisions/#0094-the-first-lines-a-user-types) is accepted, and [the user guide](../../guide/) says how to use it.
""", nkQuestion, "For Pietro")

nbText: """
## A number where a function wants an array

`x * 0.5` works, because our operators know about plain numbers. A function of your own does not: `scaled(x, 0.5)` fails to compile when `scaled` takes two arrays.
Nim can be told to turn one into the other, with a *converter*. We tried:

```nim
converter toArray(x: float): Array = asarray(x)
proc scaled(x, by: Array): Array = x * by

let x = asarray([1.0, 2.0], dtFloat32)
echo dtype(x * 0.5)            # dtFloat32
echo dtype(scaled(x, 0.5))     # dtFloat64
```

It compiles, and it is wrong in silence: the converter sees the number and not the `x` beside it. On another backend it fails when the program runs. JAX has an answer, an array that remembers it came from a
plain number and gives way to the others. It would be one more thing for every backend to carry, and NumPy does without. So the line stays explicit, and `like` makes it short: `scaled(x, asarray(0.5, like = x))`.

## An argument left out

Python has `None` for it. The search for a root takes up to six arrays that may be left out, and our version uses a NaN for each, as SciPy uses a NaN inside. We looked for something better to offer:

- **`Option[Array]`**, from Nim's standard library, works on Nim 2. The caller has to write `some(w)`. On Nimony at the pin it does not compile: its empty option needs an empty array to hold, and an `Array` there is never nothing.
- **A special array that means nothing**: every function would have to look for it, or compute with it.
- **An overload** without the argument, as `diff` has. For one or two arguments it is the best, for the caller too.

One program needed it so far, so the library adds nothing. If a second one does, we will know what to write.

## Nothing to include

On Nimony a procedure that can fail says so. Our examples included a file of the library for the word that says it, because the library does. A user has no need of it. This is
plain Nim, and compiles on both compilers, with and without the switch that makes a failure stop the program:

```nim
proc logsumexp(x: Array): Array {.raises: ArrayError.} = ...
```

All four example programs are written so now. One thing got stricter on Nim 2, where the old word meant nothing: a function handed to `findRoot` may now fail only with an `ArrayError`,
as it already had to on Nimony. A post of ours raised a `ValueError` in one, and was corrected.

## What it cost

"""
nbFold "Before and after, in nanoseconds":
  nbText: "```text\n" & readFile(here / "making.txt").strip & "\n```"
nbText: """
A list costs what it cost, to within the noise for the large ones. A shape is copied once more than before when it is given as a seq: `zeros(@[2, 3])` takes 209 ns instead of 193. In a view, which the library
makes all the time, a test that counts pieces of memory caught the same copy, and it is gone.

**Nimony stopped, with a fault of its own.** `zeros([2], backend = b)` ended in *[Bug] addArgsInstConverters*. We read the compiler. A list in brackets needs a conversion, so Nimony tries every overload a second time, and lays out the arguments
in the order each one wants. Then it builds the call with the layout of the *last one it tried*, not of the one it chose. If the last has no argument called `backend`, the layout is empty. So
on Nimony the last overload of `zeros` has every name there is, and a type that nobody can make:
"""
nbText: "```nim\n" & readFile(docsDir.parentDir / "src/nimarray/compat/lastnames.nim").split("\n\n")[^1].strip & "\n```"
nbText: """
It is on the page [Upstream debt](../../upstream/), with a program of six lines that shows it.

## What was checked, and what not

- The whole test suite passes on Nim, on JavaScript and on Nimony. A new test types every line of this post, and each argument by place and by name, on two backends.
- The signatures of Arraymancer (`544515d`), ndarray (`53df84a`) and MLX (`7dae910`) were read in their sources, and we did not run them. PyTorch's and JAX's behaviour is from their documentation.
- A list of `float32` or `uint8` *Nim* numbers, such as `@[1'f32, 2'f32]`, is still refused, with a message that says what is taken.

## What this changes for nimarray

- The [user guide](../../guide/), the Reference, the formulas and the examples are typed the new way.
- [Decision 0094](../../decisions/#0094-the-first-lines-a-user-types) has the seven answers.
- A new function that takes a list takes it in plain brackets, and one that makes an array from nothing has a `like`. Both are in the notes for agents.

## Sources

- [Milestone M4](../milestone-four/), the list; [The plan for linear algebra](../the-plan-for-linear-algebra/), the seventh line.
- scikit-learn 1.10.0 and SciPy 1.18.1, their sources, counted by the script below.
- [NEP 35](https://numpy.org/neps/nep-0035-array-creation-dispatch-with-array-function.html), NumPy's `like=`.
- [Device support](https://data-apis.org/array-api/latest/design_topics/device_support.html) in the Array API standard.
- PyTorch, [`Tensor.new_zeros`](https://docs.pytorch.org/docs/2.16/generated/torch.Tensor.new_zeros.html); JAX, [type promotion](https://docs.jax.dev/en/latest/101/type_promotion.html).
- [Arraymancer](https://github.com/mratsim/Arraymancer), [ndarray](https://github.com/rust-ndarray/ndarray), [MLX Swift](https://github.com/ml-explore/mlx-swift).
"""
nbSave
