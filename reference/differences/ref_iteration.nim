## nim 2: prints 3
## nimony: refused: cannot iterate over a location reached through a `ref`: an alias of the `ref` could mutate it during the loop; iterate by index, or over `uncheckedBorrow(...)` to take that risk
when defined(nimony): import std/syncio
type Buffer = ref object
  items: seq[int]
proc total(b: Buffer): int =
  result = 0
  for v in b.items: result = result + v
echo total(Buffer(items: @[1, 2]))
