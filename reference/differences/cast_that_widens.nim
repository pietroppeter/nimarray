## nim 2: prints -1
## nimony: prints 255
when defined(nimony): import std/syncio
let small = -1'i8
echo cast[int16](small)
