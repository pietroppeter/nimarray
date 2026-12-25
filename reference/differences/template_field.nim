## nim 2: prints 4
## nimony: refused: undeclared identifier: 'x'
when defined(nimony): import std/syncio
type P = object
  x: int
template get(p, field: untyped): untyped = p.field
echo get(P(x: 4), x)
