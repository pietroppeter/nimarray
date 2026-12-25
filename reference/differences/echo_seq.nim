## nim 2: prints @[1, 2]
## nimony: refused: Type mismatch at [position]
when defined(nimony): import std/syncio
echo @[1, 2]
