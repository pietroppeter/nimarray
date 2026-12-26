## nim 2: prints 1
## nimony: refused: unhandled exception: semcall.nim(844, 17) `not convMatch.err`  [AssertionDefect]
when defined(nimony): import std/syncio
proc made(x: int; norm: string = ""): int = x
proc made(x: int; axes: openArray[int]; norm: string = ""): int = axes.len
proc made(x: int; s, axes: openArray[int]; norm: string = ""): int = s.len + axes.len
echo made(5, axes = [2])
