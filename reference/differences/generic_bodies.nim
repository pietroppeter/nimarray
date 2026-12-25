## nim 2: prints 6
## nimony: refused: Type mismatch: expected: set[T] but got: T
when defined(nimony): import std/syncio
type Shown = concept
  proc shown(a: Self): string
proc doubled[T: Shown](x: T): T = x + x
proc shown(a: int): string = "an int"
echo doubled(3)
