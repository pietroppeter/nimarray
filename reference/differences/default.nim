## nim 2: prints 0
## nimony: refused: Type mismatch: expected: typedesc[seq[T]] but got: typedesc[T]
when defined(nimony): import std/syncio
type Shown = concept
  proc shown(a: Self): string
proc shown(a: int): string = "an int"
proc nothing[T: Shown](x: T): T = default(T)
echo nothing(3)
