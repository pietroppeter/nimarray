## nim 2: prints 21
## nimony: failed with code 1
when defined(nimony): import std/syncio
proc made(shape: openArray[int]; kind: int = 0; place: int = 0): int = 10 * place + kind + shape.len
proc made(shape: openArray[int]; like: string): int = like.len
echo made([5], place = 2)
