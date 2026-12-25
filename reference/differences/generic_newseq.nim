## nim 2: prints 2
## nimony: refused: Type mismatch: T does not match constraint HasDefault
when defined(nimony): import std/syncio
proc make[T](x: T): seq[T] = newSeq[T](2)
echo make(1).len
