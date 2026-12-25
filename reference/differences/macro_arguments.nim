## nim 2: prints the value
## nimony: refused: Type mismatch: expected: string but got: ref NimNode.Obj
when defined(nimony): import std/syncio
import parts/macros_const
const word = "the value"
named(word)
