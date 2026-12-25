## nim 2: prints 2
## nimony: refused: mutable argument aliases with immutable parameter
when defined(nimony): import std/syncio
type Num = object
  items: seq[int]
proc add(a: var Num; b: Num) =
  a.items.add b.items[0]
var x = Num(items: @[2])
x.add x
echo x.items.len
