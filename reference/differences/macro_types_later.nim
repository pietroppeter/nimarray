## nim 2: prints true
## nimony: refused: undeclared identifier: Made
when defined(nimony): import std/syncio
import parts/macros_type
declares()
proc kindOf(m: Made): Kind = m.k
echo kindOf(Made(k: kOne, x: 3)) == kOne
