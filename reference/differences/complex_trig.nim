## nim 2: prints 0.0
## nimony: refused: undeclared identifier: 'sin'
when defined(nimony): import std/syncio
import std/complex
echo sin(complex(0.0, 0.0)).re
