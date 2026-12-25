## nim 2: prints true
## nimony: refused: expected non-nil value, got a conversion of nil: ref R.Obj not nil(nil)
when defined(nimony): import std/syncio
type
  R = ref object
    x: int
  Holder = object
    r: R
let h = default(Holder)
echo h.r == nil
