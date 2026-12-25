## devlog: 25 Dec 2026 AP | How small can nimarray get? | The smallest program with an array in it, for a processor without an operating system. nimarray runs there as it is, it is larger than it has to be, and most of what makes it large is loops for dtypes the program never uses.
## kind: research
import std/[json, math, strformat, strutils]
import nimib
import ../blocks
import data/how_small_can_nimarray_get/bytes

nbInit
nb.usePost()

let measured = parseFile(docsDir / "devlog" / "data" / "how_small_can_nimarray_get" / "measured.json")
proc size(build: string): string = $int(round(measured["sizes"][build]["program"].getFloat / 1000)) & " KB"
proc part(build, name: string): string = $int(round(measured["sizes"][build]["parts"][name].getFloat / 1000)) & " KB"
let (narrow, wide) = (measured["crystal"]["float32"], measured["crystal"]["float64"])
proc millions(run: JsonNode): string = formatFloat(run["instructions"].getFloat / 1e6, ffDecimal, 1)
proc megabytes(run: JsonNode): string = formatFloat(run["memory"].getFloat / 1e6, ffDecimal, 2) & " MB"
let slower = int(round(wide["instructions"].getFloat / narrow["instructions"].getFloat))
let saved = int(round(100 * (1 - measured["sizes"]["float32"]["program"].getFloat / measured["sizes"]["all"]["program"].getFloat)))
let ice = insertSep($int(narrow["ice"].getFloat), ',')
doAssert narrow["ice"] == wide["ice"] and narrow["steps"] == wide["steps"]

nbNote(&"""
- **nimarray compiles for a Cortex-M7 without a change**, with no operating system under it, and on an emulated one its own tests pass.
- **The smallest program with an array is {size("all")}.** Nim and C alone are {size("nothing")}.
- **With only `float32` it is {size("float32")}**, {saved}% less, with loops left out and nothing rewritten.
- **`float32` is also what makes it quick there.** The same work takes {slower} times as many instructions in `float64`, which this processor has to imitate.
- **A rule for our own backends** came first: no packages, small, fast enough, and the interface for those who need more ([decision 0088](../../decisions/)).
""", nkDone, "What we found")

nbText: &"""
Should nimarray keep small devices in mind? Pietro asked it with an idea about our own backends: they need no packages and stay minimal, but fast enough, and the interface leads to more powerful ones. Whether a small device fits
that idea is a question of size. So this step measured it, on the processor of a small device: the [Playdate](https://play.date), a game console with a crank. The snowflake that grows on it has
[an article of its own](../a-snowflake-with-a-crank/).

## What is small about it

A Playdate has an ARM **Cortex-M7**, a processor for devices, with [16 MB of memory](https://en.wikipedia.org/wiki/Playdate_(console)). Three things are different from a computer:

- **There is no operating system to lean on.** The program brings what it needs, C's mathematics included, and a function that is not in the program is not anywhere.
- **It counts in 32 bits.** An `int` of Nim has 32 bits there, as it has in a browser, so nimarray was ready for it.
- **It computes with `float32` only.** For a `float64` the C compiler writes a small program that works out each sum with whole numbers. [Panic's guide](https://sdk.play.date/inside-playdate-with-c) to the console calls that "extremely slow in comparison".

16 MB is a lot for this family. Many of its members count their memory in kilobytes, and a program of {size("all")} does not fit in them.

## The smallest program

This is it: four numbers, a product, a sum, and the sum of them all.

""" & codeOf("four_numbers.nim", "main") & &"""

It was compiled for the Cortex-M7 with the option for the smallest code, and the linker told to drop every function nobody calls:

| what is in the program | size |
|---|---:|
| Nim and C, no nimarray | {size("nothing")} |
| nimarray, every dtype | {size("all")} |
| without complex numbers | {size("no complex")} |
| only `bool`, `int64`, `float32`, `float64` | {size("bool, int64, floats")} |
| only `bool`, `int64`, `float32` | {size("bool, int64, float32")} |
| **only `float32`** | **{size("float32")}** |

Asked for speed, the program with every dtype takes {size("all, -O2")} with `-O2` and {size("all, -O3")} with `-O3`.

## Why the linker cannot help

The program multiplies and adds `float32`. Why does it carry a loop that takes the remainder of `uint16`?

Because in nimarray the dtype and the operation are **values**, read when the program runs ([decision 0011](../../decisions/)). The multiplication looks like this inside, much shortened:

```nim
case x.dtype
of dtInt8: ...       # a loop
of dtInt16: ...      # another
of dtFloat32: ...    # the one we need
```

A linker drops a function that nobody calls. Here every loop is called from somewhere, and only the run says that the call never happens. A library where the dtype is part of the type, as in `Tensor[float32]`, does not have this: the compiler writes only the loops
that are asked for. It is the price of having one array type.
"""

nbSvg(bytesPicture(measured, "all", "float32"), "Where the bytes are, in thousands. **Purple**: every dtype. **Blue**: only `float32`.")

nbText: &"""
Arithmetic and the casts are the largest: arithmetic is written out for each dtype and each operation, and a cast for each *pair* of dtypes. With only `float32`, the casts go from {part("all", "casts")} to {part("float32", "casts")}.

What does not shrink is C's mathematics, {part("float32", "C's libraries")} of it, now the largest part. Our `sin`, `exp` and `pow` compute in `float64` and round at the end, because that is how the `float32` answers come out right. So a program with nothing but `float32` still
carries the `float64` mathematics, and the arithmetic that imitates `float64`.

## A build with fewer dtypes

The experiment is a script that changes a copy of nimarray. Where a loop is chosen, it asks whether the build wants that dtype:

```nim
of dtInt8:
  when keeps(dtInt8):
    ...              # the loop
```

`when` is decided by the compiler, so an unwanted loop is never written. The list comes from the command line, `-d:nimarrayDtypes=float32`. One check keeps it honest. Every array gets its memory in one procedure, and that one now fails for a dtype that was left out:

```text
this build has no loops for int64
```

No array of that dtype can exist, so no missing loop can be asked for. It works because the CPU backend has one place where memory is made and a few templates where loops are chosen.

It has one surprise for a user. `arange(12)` makes `int64`, so in the smallest build it fails, and a program types its numbers or asks for `float32`. The mean of a bool or of an integer is a `float64`. These are the standard's rules, and a small build runs into them.

## Does it run?

A program that compiles may still be wrong. QEMU, an emulator, has a board with a Cortex-M7, so the programs could run. Two things were tried.

**Our own tests.** All of nimarray's test files, one program each, compiled for the board. All 28 files pass. They include the referee, which compares with NumPy's values.

**A real calculation.** The [snowflake](../a-snowflake-with-a-crank/) of the release post: {int(narrow["steps"].getFloat)} steps on a floor of 14,641 tiles, each step about forty operations on whole arrays.

| | `float32` | `float64` |
|---|---:|---:|
| instructions for a step | {millions(narrow)} million | {millions(wide)} million |
| most memory in use at once | {megabytes(narrow)} | {megabytes(wide)} |
| pieces of memory asked for in a step | {int(narrow["pieces"].getFloat)} | {int(wide["pieces"].getFloat)} |
| deepest stack | {narrow["stack"].getFloat / 1000:.1f} KB | {wide["stack"].getFloat / 1000:.1f} KB |

Both grow the same crystal, with {ice} tiles of ice. An emulator counts instructions; it does not say how long they take, since a real processor also waits for its memory. Seconds need the console.

{int(narrow["pieces"].getFloat)} pieces of memory in a step is a lot of asking. An array has its shape, its strides and its numbers in separate pieces, and every view makes a few more. On a computer it is not seen. On a device that has little memory, it is the next thing to look at.
"""

nbNote("""
**Not measured**: time on a real device, and any other processor. **Not tried**: a list of *operations* beside the list of dtypes, which would drop `sin` from a program that never asks for it. [The libraries made for small devices](../arrays-on-small-devices/) do this.
Nimony was not tried on this processor either.
""", nkWarning, "What was not checked")

nbText: """
## What this changes for nimarray

- **[Decision 0088](../../decisions/)**: our own backends need no package, stay minimal and fast enough, and the interface is the way to more power. The CPU backend must keep compiling for a processor like this one. Nothing is promised about its size.
- **A new step on the [roadmap](../../roadmap/)**: *Only the loops a program needs*. It turns the experiment into a switch, once the CPU backend is in several files. It would also make every build quicker, on a computer too, because fewer loops are compiled.
- **`asarray` does not take a list of `float32`.** Numbers on a small device are `float32` from the start, and today they go through a list of `float64`. This is written in the same step.

## Sources

""" & &"""- Measured with `measure.py`, at the foot of this page with everything else it was built with: nimarray at commit `{measured["commit"].getStr}` (0.1.2, with the CPU backend split in files by the step on the C ABI, not merged when this was written),
  {measured["gcc"].getStr}, {measured["nim"].getStr.split(" [")[0]}, {measured["qemu"].getStr.split(" (")[0]}.
- [Inside Playdate with C](https://sdk.play.date/inside-playdate-with-c), Panic's guide, in the version that comes with their SDK 2.5.0: section 8.1 is about `float` and `double`.
- [Playdate (console)](https://en.wikipedia.org/wiki/Playdate_(console)) on Wikipedia, for the memory.
- [playdate-nim](https://github.com/samdze/playdate-nim), by Samuele Zolfanelli, whose settings for the console's processor we used.
"""

nbSave
