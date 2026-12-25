## nim 2: prints true
## nimony: refused: expected non-nil value
when defined(nimony): import std/syncio
type R = ref object
  x: int
proc none(): R = nil
echo none() == nil
