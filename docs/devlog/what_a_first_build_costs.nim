## devlog: 25 Dec 2026 AO perf.12 | What a first build costs | A program of five lines took 41 seconds to build, most of them for one file. Now it takes 16, or 2 with the backend as a library, which programs in C can use too.
## kind: performance
import std/[algorithm, json, math, os, strformat, strutils]
import nimib
import ../blocks
import data/what_a_first_build_costs/pictures

nbInit
nb.usePost()
nb.builtWith("src/nimarray/capi.nim", "The library's side of the C interface.")
nb.builtWith("src/nimarray/backends/linked.nim", "The program's side.")
nb.builtWith("src/nimarray/nimarray.h", "The same interface, for C.")
nb.builtWith("src/nimarray/compat/numbers.nim", "What holds the numbers of a buffer, or borrows them.")
nb.builtWith("tools/library.nim", "What builds the library.")
nb.builtWith("tools/librarytest.sh")
nb.builtWith("tests/library/client.c")
nb.builtWith("tools/bench/bench.nim", "The program that bridge.py builds four ways.")

const here = docsDir / "devlog" / "data" / "what_a_first_build_costs"
let measured = parseFile(here / "builds.json")
let bridge = parseFile(here / "bridge.json")["times"]
let builds = measured["builds"]
let levels = parseFile(here / "levels.json")["times"]
var slowed = 0
for name, ns in levels["-O3"]:
  if levels["-O2"][name].getFloat > 1.15 * ns.getFloat: inc slowed
let signSlower = int(round(levels["-O2"]["elementwise: sign(s)"].getFloat / levels["-O3"]["elementwise: sign(s)"].getFloat))

proc s(x: float): string =
  ## Seconds for a reader.
  if x >= 9.95: $int(round(x)) else: formatFloat(x, ffDecimal, 1)
proc first(name: string): float = builds[name]["first"].getFloat
proc edit(name: string): float = builds[name]["edit"].getFloat
proc mb(x: JsonNode): string = formatFloat(x.getFloat / 1e6, ffDecimal, 1)
proc files(which: string): seq[CFile] =
  for name, f in measured[which]: result.add CFile(name: name, seconds: f["seconds"].getFloat)
let old = files("files before")
let fresh = files("files now")
proc all(fs: seq[CFile]): float =
  for f in fs: result += f.seconds
proc ours(fs: seq[CFile]): seq[CFile] =
  for f in fs:
    if f.name.startsWith("backends/cpu"): result.add f
let big = measured["files before"]["backends/cpu"]
proc level(name: string): string = s(big["levels"][name].getFloat)
let vectoriser = big["levels"]["-O3"].getFloat - big["levels"]["-O3 -fno-tree-vectorize"].getFloat

# ---- the bridge
proc ns(way, name: string; n: int): float = bridge[way][name][$n].getFloat * float(n)
proc cases(n: int): seq[string] =
  for name, sizes in bridge["source"]:
    if sizes.hasKey($n): result.add name
proc typical(way, beside: string; n: int): float =
  ## The middle one of the ratios of all the cases.
  var r: seq[float]
  for c in cases(n): r.add ns(way, c, n) / ns(beside, c, n)
  r.sort()
  r[r.len div 2]
proc slower(n: int): int =
  for c in cases(n):
    if ns("linked", c, n) > 1.15 * ns("source", c, n): inc result
let arange = formatFloat(ns("linked", "making: arange(n)", 1000000) / ns("source", "making: arange(n)", 1000000), ffDecimal, 1)
proc x(way, beside: string; n: int): string = formatFloat(typical(way, beside, n), ffDecimal, 2)
proc call(way, name: string): string = $int(round(ns(way, name, 10)))
proc extra(way: string): string =
  var d: seq[float]
  for c in cases(10): d.add ns(way, c, 10) - ns("source", c, 10)
  d.sort()
  $int(round(d[d.len div 2]))

nbNote(&"""
- **The first `-d:release` build of a five line program took {s(first("before release"))} seconds, and takes {s(first("now release"))} now**, on four cores. No loop in C got slower, and no answer changed. In a browser every loop did, until the same evening: *What the bridge costs* says why.
- **One C file was the wait.** The CPU backend's loops were in it, all of them, so one core worked for {s(big["seconds"].getFloat)} seconds while three had nothing to do. They are nine files now.
- **About {s(vectoriser)} of those seconds are the C compiler looking for loops that can do several numbers at a time.** They are well spent: without that, the backend is slower.
- **Only the first build costs this.** After an edit it is about two seconds, before ({s(edit("before release"))}) and now ({s(edit("now release"))}).
- **The backend is also a static library**, of {mb(measured["library release"]["size"])} MB. A program linked to it builds in {s(first("linked release"))} seconds the first time, on Nim, and the same file serves Nimony and C.
- **The bridge costs about {extra("linked")} billionths of a second a call**, and half of that is C's own way to hand out memory.
""", nkDone, "What we found")

nbText: &"""
Pietro asked three things on 25 December: what the bridge to another library costs, whether nimarray can be a static library, and whether build times deserve an article. The step on the [roadmap](../../roadmap/) called *The backend
behind a C ABI* had all three in it. This is that article, and what was built on the way.

The program is this one:

```nim
import nimarray

let x = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
echo x ∙ x
echo sum(x)
```

## What happens in a build

Nim does not write machine code. It reads your program and every module it imports, writes a file in C for each module, and hands the files to a C compiler, here gcc. A last tool, the linker, puts the pieces together.

- **Nim's own part** takes {s(builds["nim alone"]["first"].getFloat)} seconds: reading, checking, and writing {old.len} files in C.
- **The C compiler's part** is the rest. It takes the files one by one, as many at a time as the machine has cores.
- **The next build is short** because Nim keeps the pieces. Only the files that came out different are compiled again, and after an edit of your program that is one small file.

So everything hangs on the C files of a first build, and on how they fit on the cores. Here they are, one bar for each file:
"""
nbSvg(coresPicture(@[("Before: version 0.1.2", old), ("Now", fresh)]), "Purple is the CPU backend, grey is everything else. Each row is a core, and time goes to the right. **Before**, one file keeps one core busy and the other three wait. **Now** the four share the work.")
nbHowMade: """
`measure.py` runs the C compiler on each file alone, with the command that Nim wrote for it, and keeps the seconds. The picture lays the files on four cores, the longest first, each on the core that is free first. Nim starts them in another order, so the
real build is a little less tidy.
""" & codeOf("pictures.nim", "coresPicture")

nbText: &"""
## One file, one core

The slow file was the CPU backend, {formatFloat(big["source"].getFloat / 1e6, ffDecimal, 1)} MB of C. Its loops are written once in Nim, and a template writes each out for every dtype and every operation, so that nothing is asked inside a loop. That is why they are fast, and it is also a lot of C.

A C compiler works on one file with one core. {s(big["seconds"].getFloat)} seconds for that file was the shortest any build could be, on any machine, however many cores it had.

The cure is dull: more files. The loops moved to modules of their own, by family, and Nim writes a C file for each.

| file | seconds | machine code |
|---|---:|---:|
""" & (block:
  var rows = ""
  for f in fresh.ours:
    rows.add &"| `{f.name}` | {formatFloat(f.seconds, ffDecimal, 1)} | {measured[\"files now\"][f.name][\"text\"].getInt div 1000} KB |\n"
  rows) & &"""

All the files together take the C compiler {s(all(fresh))} seconds, and {s(all(old))} before. The work is much the same. It is only that four cores can now share it.

One thing to watch: a generic procedure, one with a `[T]`, is compiled in the file that *calls* it. So what a file hands to the others has to be a procedure without a `[T]`, or the loops go back where they came from.

""" & codeOf("src/nimarray/backends/cpu/folds.nim", "foldNumbers") & &"""

## Where the seconds of that file go

We gave gcc the old file again with less to do:

| what gcc is asked | seconds |
|---|---:|
| everything, as `-d:release` asks (`-O3`) | {level("-O3")} |
| the same, one item at a time (`-fno-tree-vectorize`) | {level("-O3 -fno-tree-vectorize")} |
| a level less (`-O2`) | {level("-O2")} |
| the first level (`-O1`) | {level("-O1")} |
| nothing (`-O0`, what a build without `-d:release` asks) | {level("-O0")} |

A processor can add two, four or eight numbers with one instruction. To use it, the C compiler has to prove that the items of a loop do not depend on each other, then write the loop again, with a second version for the few items left over. It does so for hundreds of loops here, and that
is about {s(vectoriser)} of the {s(big["seconds"].getFloat)} seconds.

Could we ask for less? We timed the whole benchmark with the backend at `-O2`. On arrays of a thousand items {slowed} of {levels["-O3"].len} operations were more than 15% slower, and `sign` took {signSlower} times as long. A program is built a few times and its loops run for years, so the level stays.

**Without `-d:release`** the first build takes {s(first("now debug"))} seconds, and took {s(first("before debug"))}. While you write a program, that is the build to use, and the time to wait for is only the first.

In the tables *release* is a build with `-d:release` and *debug* one without. The times on Nimony are of its usual build, which asks the C compiler for less.

| the small program | before | now |
|---|---:|---:|
| first build, release | {s(first("before release"))} s | {s(first("now release"))} s |
| first build, debug | {s(first("before debug"))} s | {s(first("now debug"))} s |
| after an edit, release | {s(edit("before release"))} s | {s(edit("now release"))} s |
| after an edit, debug | {s(edit("before debug"))} s | {s(edit("now debug"))} s |
| the first on Nimony | {s(first("nimony before"))} s | {s(first("nimony now"))} s |
| after an edit on Nimony | {s(edit("nimony before"))} s | {s(edit("nimony now"))} s |

## The backend as a library

The other way not to wait is to compile the loops once and never again. A **static library** is a file of machine code that the linker copies into your program. [Decision 0003](../../decisions/) has wanted one since the first day, reached through C, because C is what every language can
call, and because a library made by Nim 2 can then serve a program made by Nimony.

```sh
nim r tools/library.nim
nim c -d:release -d:nimarrayLibrary=$PWD/build/libnimarray.a myprogram.nim
```

The program does not change. The first command takes {s(measured["library release"]["seconds"].getFloat)} seconds, once, and writes {mb(measured["library release"]["size"])} MB, {mb(measured["library release"]["zipped"])} when zipped.

| the small program | from source | with the library |
|---|---:|---:|
| first build, release | {s(first("now release"))} s | {s(first("linked release"))} s |
| after an edit, release | {s(edit("now release"))} s | {s(edit("linked release"))} s |
| the first on Nimony | {s(first("nimony now"))} s | {s(first("nimony linked"))} s |
| after an edit on Nimony | {s(edit("nimony now"))} s | {s(edit("nimony linked"))} s |
| the program's size | {mb(builds["now release"]["size"])} MB | {mb(builds["linked release"]["size"])} MB |

### Where to cut

Everything above the backend stays in the program: the functions of the standard, the brackets, the operators, which dtype two arrays become. All of that ends in a few requests to a backend, such as *add these two*, *sum over these axes*, *read this in another shape*. Those requests are the C interface, one function
for each. This is the whole of the one that adds:

""" & codeOf("src/nimarray/capi.nim", "turn", "nimarray_binary") & &"""

And this is what the program calls instead of the loop:

```nim
proc binary*(op: BinaryOp; a, b: CpuArray): CpuArray = taken(nimarray_binary(cint(ord(op)), h(a), h(b)))
```

The module with those has the names of the CPU backend, so the rest of nimarray does not know which of the two it got. That is also the proof: **the whole suite of tests runs against the library**, on Nim and on Nimony, with NumPy's values as the referee.

### Two runtimes in one program

The library was made by Nim, so it has a Nim runtime inside: what counts references, what raises errors. The program has another, and two things with one name cannot be linked. So the library's pieces are joined into one, and every name in it is made private, apart from those that start with `nimarray_`. On Linux two tools
of every C compiler do it, `ld -r` and `objcopy`.

The two never share an object. The program holds a handle, which is an address it may not look into, and gives it back once. An error does not cross either: the function answers with nothing, and the message waits to be asked for.

### Memory that is already there

A program in C, or in Python, has its numbers in memory of its own. Copying a million of them only to add them up is a waste, so an array can **borrow**: here is the address, this is the dtype and the shape, and call me when nobody reads it any more.

```c
nimarray a = nimarray_borrow(NIMARRAY_FLOAT64, 2, shape, NULL, numbers, 1, give_back, owner);
```

For this we changed what a buffer is. Its numbers were a Nim `seq`, and a `seq` keeps a note of its own before the first number: how much room there is. On memory of somebody else there is no place for that note. So on C a buffer now has the address, the length and, when the memory is lent, whom to tell.
Small arrays are as fast as they were.

### Several threads

A view and its array share a count of who reads them, and two threads that change a count at once lose one. So the library lets one call in at a time, and the others wait at a lock, as [nimaki does](https://github.com/pietroppeter/nimaki). Four threads that share an array, make views of it, borrow memory and fail on purpose, twelve thousand
rounds in all, give the right answers, and [valgrind](https://valgrind.org/) finds no memory lost and none used after it was given back.

## What the bridge costs

We built the benchmark's program with the library and from source, and let them take turns. Each number is the middle one of {cases(10).len} operations:

| time beside a build from source | 10 items | 1,000 | a million |
|---|---:|---:|---:|
| from source, with C's `malloc` | × {x("malloc", "source", 10)} | × {x("malloc", "source", 1000)} | × {x("malloc", "source", 1000000)} |
| **with the library** | × {x("linked", "source", 10)} | × {x("linked", "source", 1000)} | × {x("linked", "source", 1000000)} |

A call through the bridge takes about {extra("linked")} ns more than one inside the program: `a + b` on ten items goes from {call("source", "elementwise: a + b")} to {call("linked", "elementwise: a + b")} ns. The first row says where {extra("malloc")} of them come from. A Nim program has its own store of memory, which is quicker than C's `malloc` for small pieces. The library cannot use it: Nim's store
belongs to a thread, and here an array may be given back by a thread that Nim has never seen. What remains is the lock, the handle and the call.

On a million items most operations cost the same. {slower(1000000)} of {cases(1000000).len} take more than 15% longer, and which ones changes from one run to the next: C's `malloc` gives large pieces back to the system and asks for them again. One has a reason of its own, `arange`, {arange} times slower: it makes its numbers in the program, and the library copies them.

And the split of the file? The program from source beside version 0.1.2: × {x("source", "before", 10)} on ten items, × {x("source", "before", 1000)} on a thousand, × {x("source", "before", 1000000)} on a million. Nothing was lost.

**In JavaScript something was, and we had not measured it.** `a + b` went from 2 to 14 ns an item. The new kind of buffer made its numbers with `result = unwritten(n)`, and JavaScript code made by Nim copies a seq that a call hands back, item by item. Every value stayed right, so no test complained. The thread that grew snow crystals in a browser saw it the same evening. It is repaired, and `tests/test_copies.nim` now counts the copies.

## Which one to use

- **While you write a program**: from source, without `-d:release`. The first build takes {s(first("now debug"))} seconds.
- **If you start many small programs**, or build in a fresh machine each time, as tests in the cloud do: the library.
- **For the program you give to others**: from source. It is a little faster on small arrays.
- **From another language**: the library, with `nimarray.h`.

Decision 0003 has the library as the default. For now it is not: a default has to work for somebody who has just installed nimarray, and nobody has a library yet. Pietro said yes to ready-made ones in a release, once this interface is stable, and that is now a step of its own.
"""

nbNote """
[Decision 0087](../../decisions/) has what the interface is and what it promises: a number that rises when something in it changes, and from source as the default until a release has libraries to download. Is that right?

**Pietro's answer**, 25 December 2026: accepted, with from source as the default. The step *Ready-made libraries in a release*, on the [roadmap](../../roadmap/), is where the default is looked at again.
""", nkQuestion, "For Pietro"

nbText: &"""
## What was checked, and what was not

- On Linux, with gcc 13: the suite from source on Nim, Nimony and JavaScript; the suite with the library on Nim and on Nimony; a C program, also under valgrind; the Arraymancer backend, and a backend from outside.
- **macOS was not tried.** The tool has the commands for it. **Windows is not there**: hiding the names needs another tool.
- **On Nimony two things differ with the library.** The mathematical functions are then those of C, so the last digit of an `exp` can be another one than Nimony's own. And `oneLoop()` does nothing, because its loop would use Nimony's.
- **The times are of one machine**, in the cloud: {measured["machine"]["cores"].getInt} cores, {measured["machine"]["cpu"].getStr}. Each build was run three times, and the middle one counts. `measure.py` and `bridge.py` do it all.

## What this changes for nimarray

- The loops of the CPU backend stay in several files, and the working rules say why.
- A new request to a backend is written in the C interface too. The tests that run with the library notice a missing one.
- The enums that cross the bridge only grow at their end.
- CI runs the suite with the library on both compilers, on the machines that already run the other variants.
- [Ready-made libraries in a release](../../roadmap/) are a step of phase 6. The [Python package](../nimarray-for-python/) has what it was waiting for.

## Sources

- nimarray: version 0.1.2, and this step's pull request. Everything timed here is in the fold below.
- [nanuq](https://github.com/pietroppeter/nanuq), which ships static libraries with its releases, and [nimaki](https://github.com/pietroppeter/nimaki), whose C interface showed the way for errors and threads.
- gcc's manual on [what each level turns on](https://gcc.gnu.org/onlinedocs/gcc-13.3.0/gcc/Optimize-Options.html), and binutils on [`objcopy`](https://sourceware.org/binutils/docs/binutils/objcopy.html).
- [Nim's compiler guide](https://nim-lang.org/docs/nimc.html), on the cache of C files.
"""

nbSave
