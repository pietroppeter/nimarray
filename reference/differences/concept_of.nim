## nim 2: prints 9
## nimony: refused: Type mismatch: M does not match constraint Ring
when defined(nimony): import std/syncio
type
  Addable = concept
    proc `+`(a, b: Self): Self
  Ring = concept of Addable
    proc `*`(a, b: Self): Self
  M = object
    v: int
proc `*`(a, b: M): M = M(v: a.v * b.v)
proc twice[T: Ring](x: T): T = x * x
echo twice(M(v: 3)).v
