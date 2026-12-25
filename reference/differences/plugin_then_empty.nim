## nim 2: prints fine
## nimony: refused: unhandled exception: nifcore.nim(2026, 3) `i >= 0 and i < b.len`  [AssertionDefect]
when defined(nimony): import std/syncio
when defined(nimony): {.plugin: "parts/same".}
proc nothing() =
  when false: echo "never"
nothing()
echo "fine"
