## nim 2: prints 0 | 2
## nimony: refused: undeclared identifier: i
when defined(nimony): import std/syncio
template each(n: int; body: untyped) =
  for i {.inject.} in 0 ..< n: body
template twice(): int = i + i
proc run() =
  each(2): echo twice()
run()
