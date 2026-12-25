## nim 2: prints 0.3333333333333333
## nimony: prints 0.3333333432674408
when defined(nimony): import std/syncio
let x: float = 1/3
echo x
