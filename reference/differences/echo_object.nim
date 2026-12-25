## nim 2: prints P 4
## nimony: refused: Type mismatch at [position]
when defined(nimony): import std/syncio
type P = object
  x: int
proc `$`(p: P): string = "P " & $p.x
echo P(x: 4)
