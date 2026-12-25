## nim 2: prints 6
## nimony: refused: invalid type 'untyped' for a variable
when defined(nimony): import std/syncio
when defined(nimony): {.plugin: "parts/same".}
template twice(e: untyped): untyped =
  let v = e
  v + v
echo twice(3)
