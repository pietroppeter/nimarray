## nim 2: prints true
## nimony: refused: Type mismatch: typedesc[int64] does not match constraint T
when defined(nimony): import std/syncio
let one = new(int)
echo isUniqueRef(one)
