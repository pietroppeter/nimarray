## nim 2: prints 3
## nimony: refused: Type mismatch: expected: string but got: seq[int64]
when defined(nimony): import std/syncio
var xs = @[1]
let ys = @[2, 3]
xs.add ys
echo xs.len
