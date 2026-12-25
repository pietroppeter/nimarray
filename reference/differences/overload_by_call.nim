## nim 2: prints a call
## nimony: refused: undeclared identifier: call
when defined(nimony): import std/syncio
proc how(x: int{call}): string = "a call"
proc how(x: int): string = "a name"
proc f(): int = 1
echo how(f())
