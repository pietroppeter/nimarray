## nim 2: prints 3
## nimony: refused: not a type
when defined(nimony): import std/syncio
template make(T: untyped) =
  proc f(x: T): T = x
make(int)
echo f(3)
