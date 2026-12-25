## Compiles, until a plugin that changes nothing (same.nim) reads the module: then Nimony at the pin refuses
## the `let` of the template. `let v: int = e` is accepted.
import std/syncio
when defined(read): {.plugin: "same".}
template twice(e: untyped): untyped =
  let v = e
  v + v
echo twice(3)
