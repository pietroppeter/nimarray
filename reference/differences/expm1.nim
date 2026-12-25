## nim 2: refused: undeclared identifier: 'expm1'
## nimony: prints 0.0
when defined(nimony): import std/syncio
import std/math
echo expm1(0.0)
