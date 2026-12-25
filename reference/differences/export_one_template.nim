## nim 2: prints 8
## nimony: refused: template 'twice' must be called
when defined(nimony): import std/syncio
import parts/passes_on
echo twice(4)
