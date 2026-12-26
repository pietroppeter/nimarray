## devlog: 26 Dec 2026 20:30 tool.11 | A memory checker, and the bytes a failure kept | lengi runs a program one instruction at a time and watches every byte. It found a leak in narry. How it does it, and what else would have found it.
## kind: tooling
import std/[json, os, strformat, strutils]
import nimib
import tabelline, tabelline/nimib
import ../blocks

nbInit
nb.usePost()
nb.builtWith("tools/lengi.sh", "The script that runs narry's tests under lengi.")
nb.builtWith("tests/library/checked.nim", "The library and its C program as one program, for lengi.")

const data = docsDir / "devlog" / "data" / "a_memory_checker"

# What one_leak.sh printed: for each tool, how long the run took
proc milliseconds(tool: string): int =
  let lines = readFile(data / "one_leak.txt").splitLines
  for i, line in lines:
    if line.startsWith("== " & tool): return parseInt(lines[i + 1].split(", ")[1].split(' ')[0])
  doAssert false, tool

# What suite.sh printed: `run with AddressSanitizer 129 s, exit 0`
proc seconds(what: string): int =
  for line in readFile(data / "suite.txt").splitLines:
    if line.startsWith(what & " "): return parseInt(line[what.len + 1 .. ^1].split(' ')[0])
  doAssert false, what
proc inSeconds(tool: string): string = formatFloat(milliseconds(tool) / 1000, ffDecimal, 2)
proc minutes(s: int): string = (if s < 100: &"{s} seconds" else: &"{(s + 30) div 60} minutes")

# What tools/lengi.sh printed, a line for each program
proc programs(target: string): int =
  for line in readFile(data / "every_test.txt").splitLines:
    if line.startsWith("ok " & target & " "): inc result
proc lengiSeconds(target: string): int =
  for line in readFile(data / "every_test.txt").splitLines:
    if line.startsWith("wall " & target & " "): return parseInt(line.split(' ')[2])
  doAssert false, target

nbText: &"""
Pietro found [lengi](https://github.com/MojzisekJan/lengi), a new tool by Jan Mojzisek that looks for errors of memory in Nimony
programs, and asked whether narry should be checked with it. It should.

- **It found a leak in narry.** On Nim 2, an operation that a backend refuses kept 32 bytes, every time. It is fixed.
- **Nothing else.** {programs("nim")} test files on Nim 2, {programs("nimony")} on Nimony and the library as a C program uses it run without an error.
- **Two older tools find the same leak on Nim 2, and one of them is faster**: valgrind and AddressSanitizer.
- **On Nimony only lengi sees anything.** Nimony has an allocator of its own, and the other two cannot look inside it.

## What can go wrong with memory

A program asks for a piece of memory, uses it, and gives it back. Nim does the asking and the giving back by itself,
so most programs never think about it. narry has to: its loops read the numbers straight from their address, with no check on each
index (decision 0061), and a view reads numbers that belong to another array. Four things can then go wrong:

- **out of bounds**: reading or writing past the end of a piece;
- **use after free**: reading a piece that was given back;
- **not initialised**: using a number that nobody has written yet;
- **a leak**: a piece that nobody can reach any more, and nobody gave back.

The first three may give a wrong number, or stop the program, or do nothing at all that day. A leak never gives a wrong number.
The program grows, until the computer has no more to give.

## The leak

A whole number cannot be raised to a negative power and stay whole, so narry refuses. A program may catch the error and go on:

```nim
try: discard asarray([2, 3]) ^ asarray([1, -1])
except ArrayError: discard
```

Each time, 32 bytes stayed behind. This is what lengi said about a program that does it a thousand times:

```text
lengi: error: leak: heap block of 32 bytes is not reachable and was not freed;
       1000 more leaks of the same origin, 32000 bytes in total
```

The reason fits in a few lines, without narry. An object is made with a call inside its brackets, and the call fails:
"""

nbCode:
  type
    Inner = ref object
      n: int
    Outer = ref object
      inner: Inner

  proc made(n: int): Inner =
    if n < 0: raise newException(ValueError, "no")
    result = Inner(n: n)

  proc inOneLine(n: int): Outer = Outer(inner: made(n))

  proc inTwoLines(n: int): Outer =
    let inner = made(n)
    result = Outer(inner: inner)

  proc kept(f: proc (n: int): Outer {.nimcall.}): int =
    ## How many bytes are still in use after a thousand failures.
    let before = getOccupiedMem()
    for i in 1 .. 1000:
      try: discard f(-1)
      except ValueError: discard
    result = getOccupiedMem() - before

  echo "in one line:  ", kept(inOneLine)
  echo "in two lines: ", kept(inTwoLines)

nbText: """
In one line, Nim 2 first asks for the memory of `Outer`, then calls `made` to fill it. When `made` raises, the procedure is left
at once, and the new `Outer` has no name yet: nothing is there to give it back. In two lines, `made` comes first, and when it fails there is no
`Outer` to lose. Nimony gives the memory back in both.

narry writes one procedure for each request to a backend, and 19 of them had the one line. This is one of them, before and after:

```nim
result = Array(bk: bkCpu, cpu: binaryOn(op, a.cpu, b.cpu))
```

```nim
let made = binaryOn(op, a.cpu, b.cpu)
result = Array(bk: bkCpu, cpu: made)
```

A test now makes six operations fail a hundred times each, and wants no byte kept (`tests/test_pieces.nim`). The difference between the two compilers is on the page
[Nim 2 and Nimony](../../two-compilers/), and on [Upstream debt](../../upstream/) as something Nim could have. Nothing was sent.

## How lengi finds an error

A compiled program hands an address to the processor, and the processor reads what is there. It does not know which piece of memory the address was
meant for. lengi does not hand the program to the processor. It **interprets** it: it takes the code that Nimony makes just before C (or, for Nim 2, the C itself),
turns each procedure into a list of small instructions, and carries them out one by one, on a memory that it simulates.

That memory knows more than a real one. These are the three things that matter, from its
[`memory.nim`](https://github.com/MojzisekJan/lengi/blob/f9f19b7/src/memory.nim):

- **A pointer is an address and the piece it belongs to.** The two stay together when the pointer is copied or stored. An access outside of the
  piece is an error, even when the address falls inside another good piece.
- **Each byte knows whether it was written.** Copying an unwritten byte is fine. Computing with it is an error.
- **A piece that was given back keeps its entry**, with size 0, so that no access fits. And an address is never used twice.

A toy with the same three ideas is short. Ours has pieces of whole numbers in place of bytes:
"""

nbCode:
  type
    Piece = object
      numbers: seq[int]
      written: seq[bool]
      live: bool
    Pointer = object      # a piece, and where in it
      piece, offset: int

  var memory: seq[Piece]

  proc ask(n: int): Pointer =
    memory.add Piece(numbers: newSeq[int](n), written: newSeq[bool](n), live: true)
    result = Pointer(piece: memory.high, offset: 0)

  proc giveBack(p: Pointer) = memory[p.piece].live = false

  proc `+`(p: Pointer; n: int): Pointer = Pointer(piece: p.piece, offset: p.offset + n)

  proc problem(p: Pointer): string =
    if not memory[p.piece].live: "use after free"
    elif p.offset notin 0 .. memory[p.piece].numbers.high: "out of bounds"
    else: ""

  proc write(p: Pointer; v: int) =
    if problem(p) != "": echo "write: ", problem(p); return
    memory[p.piece].numbers[p.offset] = v
    memory[p.piece].written[p.offset] = true

  proc read(p: Pointer) =
    if problem(p) != "": echo "read: ", problem(p)
    elif not memory[p.piece].written[p.offset]: echo "read: not initialised"
    else: echo "read: ", memory[p.piece].numbers[p.offset]

  let a = ask(3)
  let b = ask(3)  # another good piece
  write(a, 7)
  read(a)
  read(a + 1)     # nobody wrote it
  read(a + 3)     # past the end, in `b`?
  giveBack(a)
  read(a)

nbText: """
Every read asks these questions, which is why it is slow: lengi's guide says about 20 times for a simple loop, and up to 90 for others.

## How it finds a leak

When the program ends, lengi follows every pointer. It starts from the variables that are still there, goes to the pieces they point to, then to the pieces those
point to, and so on. A piece that was not given back, and that no path reaches, is a leak.
"""

nbMermaid("""flowchart LR
  v([a variable]) --> a[an array]
  a --> s[its shape]
  a --> n[its numbers]
  l[a lost array]:::lost --> m[its shape]
""", "The program can still get to three of these pieces. No path leads to the last two: they are lost. lengi reports the lost array and only counts what hangs from it.")

nbText: """
On our toy it is a short loop. `points` says which piece points to which:
"""

nbCode:
  import std/sets

  proc lost(pieces: int; points: seq[(int, int)]; variables: seq[int]): seq[int] =
    var reached = variables.toHashSet
    var todo = variables
    while todo.len > 0:
      let here = todo.pop
      for (source, target) in points:
        if source == here and target notin reached:
          reached.incl target
          todo.add target
    for p in 0 ..< pieces:
      if p notin reached: result.add p

  # 0 is an array, 1 its shape, 2 its numbers; 3 is a lost array and 4 its shape
  echo lost(5, @[(0, 1), (0, 2), (3, 4)], variables = @[0])

nbText: &"""
lengi also remembers which line asked for each piece, and says it when asked (`--track`). And it groups what comes from the same place: one
report for our thousand and one lost objects.

## What else would have found it

We gave the same small program, on narry as it was, to the other tools at hand (ASan is short for AddressSanitizer). All of them see it:
"""

block:
  type Row = object
    tool, how: string
    time: string
  let t = tabella(@[
    Row(tool: "Nim's count", how: "the bytes in use, before and after", time: inSeconds("Nim's own count")),
    Row(tool: "ASan", how: "gcc or clang adds checks to the program", time: inSeconds("AddressSanitizer")),
    Row(tool: "valgrind", how: "runs the compiled program and watches it", time: inSeconds("valgrind")),
    Row(tool: "lengi", how: "interprets the program", time: inSeconds("lengi"))]):
    colsLabel {"tool": "tool", "how": "how it works", "time": "seconds"}
    optCssTheme()
  nbTable t

nbText: &"""
Alone, the program takes {inSeconds("alone")} seconds. lengi's time includes the compilation; the others' does not.

- **Nim's count** (`getOccupiedMem()`) needs no tool, and it is what our new test uses. But it answers only where somebody thought of asking.
- **AddressSanitizer** comes with the C compiler. It leaves a forbidden strip around each piece and checks every access against a map of what may be
  touched. At the end it looks for lost pieces, as lengi does. It does not see a number that nobody wrote.
  Its page says that it makes a program about twice as slow. For our leak it named only Nim's own allocator, not the line of narry.
- **valgrind** needs no special build of the program: it translates the machine code while it runs, and follows whether each bit was written.
  Its manual says 20 to 30 times slower. It does not run on the Macs of today. It named the whole chain of calls that led to our leak.
- Neither sees a wrong address that lands in another good piece.
- Both need `-d:useMalloc` on Nim 2. By default Nim asks the system for large rooms and divides them itself, and a tool
  that watches `malloc` sees only the rooms.

We did not try MemorySanitizer (clang's own tool for unwritten numbers), heaptrack, or the tools of a Mac.

## Bugs on purpose

A tool that finds nothing may be a good sign, or a blind tool. So we changed one line of narry at a time, on Nim 2, and ran the same tests under each. The last
line of the table is a bug that is not about memory: the address is good, and the number is the wrong one. *Yes* means that the tool reported an error of memory, *test* that only a test noticed.
"""

block:
  let bugs = parseFile(data / "planted.json")["bugs"]
  proc cell(b: JsonNode; tool: string): string =
    case b["tools"][tool]["kind"].getStr
    of "memory": "yes"
    of "crash": "crash"
    of "test": "test"
    else: "no"
  # the names of planted.json, short enough for a phone
  proc short(name: string): string =
    case name
    of "one-too-many": "a loop does one item too many"
    of "not-zeros": "zeros nobody wrote"
    of "never-given-back": "small arrays never given back"
    of "too-early": "a view of freed numbers"
    of "neighbour": "a diagonal starts one item late"
    else: doAssert false, name; ""
  type Row = object
    bug, alone, asan, valgrind, lengi: string
  var rows: seq[Row]
  for b in bugs:
    if b["name"].getStr == "none":
      for tool in ["the tests alone", "valgrind", "AddressSanitizer", "lengi"]: doAssert cell(b, tool) == "no"
    else:
      rows.add Row(bug: short(b["name"].getStr), alone: cell(b, "the tests alone"), asan: cell(b, "AddressSanitizer"),
                   valgrind: cell(b, "valgrind"), lengi: cell(b, "lengi"))
  let t = tabella(rows):
    colsLabel {"bug": "the bug", "alone": "no tool", "asan": "ASan", "valgrind": "valgrind", "lengi": "lengi"}
    optCssTheme()
  nbTable t

nbText: """
- lengi and valgrind found all four errors of memory. AddressSanitizer missed the numbers that nobody wrote, as expected.
- The tests alone say nothing about a leak. For the first two bugs they fail, but a crash does not say where.
- The view of freed numbers is a diagonal that outlives its table. It is shown with a short program, because a test of ours names that very mistake. The program printed
  `[140627648835648, 0, 0]` in place of `[0, 4, 8]`, and went on.
- For the last one no tool helps, and the comparison with NumPy does.

## Why only lengi, on Nimony

The table is about Nim 2. On Nimony we wrote one number past the end of a piece of 80 bytes. lengi stopped at the line. AddressSanitizer
and valgrind said nothing, with Nimony's default allocator and with the other one it offers (`-d:useMimalloc`, `-d:useLibc`): both ask the system for
large rooms and divide them inside the program. A piece from C's own `malloc` is seen.

## What it costs, and when we run it
"""

block:
  type Row = object
    what, compiler, time: string
  let t = tabella(@[
    Row(what: "the tests alone", compiler: "Nim 2", time: minutes(seconds("compile as it is") + seconds("run as it is"))),
    Row(what: "ASan", compiler: "Nim 2", time: minutes(seconds("compile with AddressSanitizer") + seconds("run with AddressSanitizer"))),
    Row(what: "valgrind", compiler: "Nim 2", time: "over " & minutes(seconds("stopped under valgrind after"))),
    Row(what: "lengi, 3 at a time", compiler: "Nim 2", time: minutes(lengiSeconds("nim"))),
    Row(what: "lengi, 3 at a time", compiler: "Nimony", time: minutes(lengiSeconds("nimony")))]):
    colsLabel {"what": "the whole suite", "compiler": "compiler", "time": "time"}
    optCssTheme()
  nbTable t

nbText: """
The times include the compilation. The first three use one core. We stopped valgrind after 20 minutes, in the 35th of the 43 test files: it had reported no error until then. lengi is too slow for every push, so it has a script, and a rule in [For agents building narry](../../agents/): it runs before each release, and after a change to code that handles memory.

```sh
# both compilers, and the library from C
sh tools/lengi.sh
# one test file on Nim 2, a few seconds
sh tools/lengi.sh nim reuse
```

lengi is a young project by one person, and its code runs on our machine. So the script takes one commit, which we looked through for
what it starts, writes and connects to; a newer one is looked at first.
"""

nbNote("""
Is AddressSanitizer worth a job in CI? It would have caught this leak on the day it was written, and three of the four planted errors. It is not added here: what
CI runs on every push is Pietro's to weigh.
""", nkQuestion, "On every push?")

nbNote(&"""
The whole suite runs without a report on both compilers, and so does the C program of `tests/library/`, with its four threads. **Not checked:** the GPU backend, because lengi does not know
the functions of the GPU's library and stops at the first; the Arraymancer backend; a build with `-d:release`, which gcc arranges in its own way.
""", nkDone, "What was checked")

nbText: """
## What this changes for narry

- **A failure costs no memory** on Nim 2, and a test keeps it so.
- **A call that can fail has a line of its own**, never inside the constructor of a `ref object`.
- **`tools/lengi.sh`** runs before a release and after a change to code that handles memory.

## Sources

- [lengi](https://github.com/MojzisekJan/lengi), its [guide](https://github.com/MojzisekJan/lengi/blob/f9f19b7/doc/guide.md) (how it works, its limits, its own comparison with other tools) and its source, at commit `f9f19b7`.
- The pull request of the fix: [309](https://github.com/pietroppeter/narry/pull/309).
- valgrind: the [manual of Memcheck](https://valgrind.org/docs/manual/mc-manual.html), the [quick start](https://valgrind.org/docs/manual/quick-start.html) (how much slower) and the [list of platforms](https://valgrind.org/info/platforms.html).
- clang: [AddressSanitizer](https://clang.llvm.org/docs/AddressSanitizer.html), [LeakSanitizer](https://clang.llvm.org/docs/LeakSanitizer.html), [MemorySanitizer](https://clang.llvm.org/docs/MemorySanitizer.html).
- Nimony's allocators: the first lines of `lib/std/system/memory.nim`, at our pin.
"""

nbSave
