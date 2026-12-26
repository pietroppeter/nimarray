## devlog: 26 Dec 2026 08:10 build.27 | A plain number in every function | `x % 360` worked, and `remainder(x, 360)`, the function under it, did not compile. Now every function of two arrays that the standard lets take a number takes one.
## kind: build
import nimib
import nimarray
import ../blocks

nbInit
nb.usePost()
nb.builtWith("src/nimarray/withnumbers.nim", "the forms with a number, whole")
nb.builtWith("src/nimarray/beside.nim", "what a number becomes beside an array")
nb.builtWith("tests/test_withnumbers.nim", "the test, on every backend")

nbText: """
## What was wrong

The post [A planet lost, and found with least squares](../a-planet-lost-and-found/) had angles to bring back to one turn of the circle: 370 degrees is 10, and -10 is 350. That
is a *remainder*, what is left after taking away whole turns. nimarray has two ways to write one, the operator `%` and the function `remainder`, and they are meant to be the same thing under
two names. They were not:

| What a program writes | Before | Now |
|---|---|---|
| `angles % 360` | works | works |
| `remainder(angles, 360)` | does not compile | works |
| `remainder(angles, asarray(360.0))` | works | works |

The third line is what the compiler asked for: the number, first made into an array by hand. The operators had been given a form for a plain number when they were written, and the functions under them had not.
"""

nbCode:
  let angles = asarray([370.0, -10.0, 45.0])
  echo remainder(angles, 360)
  echo angles % 360

nbText: """
## How many functions it was

The [Array API standard](https://data-apis.org/array-api/latest/) says, for each function, whether an argument may be a plain number. Reading its list beside ours gave twenty-two functions that refused one, and one
that took some and refused others:

| | Functions |
|---|---|
| Arithmetic | `add`, `subtract`, `multiply`, `divide`, `floorDivide`, `remainder`, `pow` |
| Comparisons | `equal`, `notEqual`, `less`, `lessEqual`, `greater`, `greaterEqual` |
| Logic, with a bool | `logicalAnd`, `logicalOr`, `logicalXor` |
| Bits | `bitwiseAnd`, `bitwiseOr`, `bitwiseXor`, `bitwiseLeftShift`, `bitwiseRightShift` |
| Searching | `searchsorted`, for the number searched |
| In part | `clip`, which took two floats or two whole numbers, and not one of each, nor one float alone, nor an array and a number |

`maximum`, `atan2`, `where` and a few more took a number already. The operators `==`, `and`, `or` and `xor` gained one small thing: a plain bool, as in `mask xor true`.
"""

nbCode:
  let x = asarray([0.5, 2.0, 9.0])
  echo clip(x, max = 2.5), " ", clip(x, 1, 2.5), " ", clip(x, asarray([1.0, 3.0, 5.0]), 6)
  echo toInt(searchsorted(asarray([10, 20, 20, 30]), 25))
  echo logicalXor(x < 1, true)

nbText: """
## What the number becomes

An array has a *dtype*, the kind of number it holds: `int8` is a whole number from -128 to 127, `float64` a number with decimals. A plain number in a program has none, so something must choose. The rule is NumPy's, and
the operators' already: the number takes the array's dtype when it can, and a number with decimals beside whole numbers makes everything `float64`.
"""

nbCode:
  let small = asarray([1, 2, 3], dtInt8)
  echo dtype(add(small, 1)), " ", dtype(add(small, 0.5))
  echo less(small, 300)

nbText: """
The last line is the one exception. 300 is not an `int8`, so `add(small, 300)` fails with a message. A comparison needs no room for the number, only an answer, and so it answers.

Each function has its forms written out, one for each kind of number on each side, and all of them end in one small procedure that makes the number into an array with no axes. This is all of `remainder`:

```nim
proc remainder*(x1: Array; x2: float): Array {.canFail.} =
  result = remainder(x1, beside(x1, x2))

proc remainder*(x1: Array; x2: int): Array {.canFail.} =
  result = remainder(x1, beside(x1, x2))

proc remainder*(x1: float; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)

proc remainder*(x1: int; x2: Array): Array {.canFail.} =
  result = remainder(beside(x2, x1), x2)
```

A single form for "any number" would be shorter. It would also be a generic, and a call that fits none of the forms would then be explained by the compiler in terms of that generic, and not with
the list of what may stand there.

## The power that is not a power

One function needed more care. NumPy does not compute `x ** 2` as a power, but as `x * x`: it is faster, and it is the exact product, rounded once. A square root takes the place of the power 0.5, and a division
that of -1. Does the function `numpy.power(x, 2)` do the same? I asked NumPy 2.5.5, with twenty thousand numbers of each dtype. It does for real numbers, and the answers are the operator's to the last bit. For
complex numbers it does not: there Python's `**` takes the short way and the function takes a true power, with other last digits. nimarray's `^` and `pow` now follow each its own.

The difference is small and it can be seen. Here the same thousand numbers are squared twice, by the number 2 and by an array that holds a 2 for each of them:
"""

nbCode:
  let many = randomState(1).randn([1000])
  let byNumber = pow(many, 2)
  let byArray = pow(many, fullLike(many, 2.0))
  echo toInt(sum(notEqual(byNumber, many * many))), " of 1000 differ from x * x, by a number"
  echo toInt(sum(notEqual(byArray, many * many))), " of 1000 differ from x * x, by an array"
  echo toFloat(max(abs(byArray - byNumber) / byNumber)) < 1e-15

nbText: """
## How it was checked
"""

nbNote("""NumPy's answers were written down first: 302 new cases, with numbers on either side, bools, bounds of `clip` in every mix and single numbers searched. Every case that has a number beside an array
is now run twice, through the operator and through the function (powers of complex numbers aside, where the two differ), on Nim 2, on Nimony and in JavaScript, on both backends of the library. All of them give NumPy's values.""", nkDone, "Checked")

nbText: """
## What this changes for nimarray

- An operator and its function accept the same things. A program can be written with either.
- The forms live in a module of their own, [`withnumbers.nim`](https://github.com/pietroppeter/nimarray/blob/main/src/nimarray/withnumbers.nim). A new function of two arrays gets its forms there, in the same pull request.
- Nothing that compiled before means something else now.

## Sources

- The Array API standard, 2025.12, [the elementwise functions](https://data-apis.org/array-api/latest/API_specification/elementwise_functions.html), [`clip`](https://data-apis.org/array-api/latest/API_specification/generated/array_api.clip.html) and [`searchsorted`](https://data-apis.org/array-api/latest/API_specification/generated/array_api.searchsorted.html): which arguments may be numbers.
- NumPy 2.5.5, run for the cases and for the question about powers.
"""

nbSave
