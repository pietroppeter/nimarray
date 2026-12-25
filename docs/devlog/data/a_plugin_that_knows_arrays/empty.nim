## Compiles, until a plugin that changes nothing (same.nim) reads the module: then Nimony at the pin stops
## with a failed assertion of its own. The body of `nothing` is empty.
import std/syncio
when defined(read): {.plugin: "same".}
proc nothing() =
  when false: echo "never"
nothing()
echo "fine"
