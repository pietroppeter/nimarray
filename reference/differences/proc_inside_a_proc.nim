## nim 2: prints 3
## nimony: refused: cannot access local variable `row` from another routine; mark the proc with `.closure`
when defined(nimony): import std/syncio
proc outer(): int =
  var row = 2
  proc inner(): int = row + 1
  result = inner()
echo outer()
