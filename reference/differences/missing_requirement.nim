## nim 2: refused: type mismatch
## nimony: refused: Type mismatch: Half does not match constraint Both
when defined(nimony): import std/syncio
type
  Both = concept
    proc one(a: Self): int
    proc two(a: Self): int
  Half = object
proc one(a: Half): int = 1
proc use[T: Both](x: T): int = one(x)
echo use(Half())
