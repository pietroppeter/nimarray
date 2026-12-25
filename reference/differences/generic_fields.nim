## nim 2: prints 3
## nimony: refused: Type mismatch: expected: set[T] but got: int64
when defined(nimony): import std/syncio
type P = object
  x: int
  y: string
proc total[T](p: T): int =
  result = 0
  for v in fields(p):
    when v is int: result = result + v
echo total(P(x: 3, y: ""))
