## nim 2: prints 2
## nimony: refused: undeclared identifier: count
when defined(nimony): import std/syncio
template addOne() = count = count + 1
proc run(): int =
  var count = 1
  addOne()
  result = count
echo run()
