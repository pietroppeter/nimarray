## nim 2: refused: the special identifier '_' is ignored in declarations and cannot be used
## nimony: prints 5
## nim 2:
## nimony:
when defined(nimony): import std/syncio
import parts/brackets_of_two
proc made[P](p: P; t: Table): int = t[_, 0]
echo made(2, Table(x: 3))
