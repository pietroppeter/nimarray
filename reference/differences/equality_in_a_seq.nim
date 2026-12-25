## nim 2: prints true
## nimony: refused: cannot call a routine with side effects from a `.noSideEffect` context
when defined(nimony): import std/syncio
type P = object
  x: int
proc `==`(a, b: P): bool = a.x == b.x
echo @[P(x: 1)] == @[P(x: 1)]
