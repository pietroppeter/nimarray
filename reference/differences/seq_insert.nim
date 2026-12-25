## nim 2: prints 2
## nimony: refused: undeclared identifier: 'insert'
when defined(nimony): import std/syncio
var xs = @[1, 3]
xs.insert(2, 1)
echo xs[1]
