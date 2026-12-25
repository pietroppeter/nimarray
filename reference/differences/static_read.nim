## nim 2: prints 3
## nimony: refused: cannot evaluate expression at compile time: undeclared identifier: 'staticRead'("parts/three.txt")
when defined(nimony): import std/syncio
const text = staticRead("parts/three.txt")
echo text.len
