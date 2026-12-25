## nim 2: prints 1
## nimony: refused: cannot prove that xs has been initialized
when defined(nimony): import std/syncio
proc build(): int =
  var xs: seq[int]
  xs.add 1
  result = xs.len
echo build()
