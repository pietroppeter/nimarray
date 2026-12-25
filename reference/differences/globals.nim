## nim 2: prints 1
## nimony: refused: unsynchronized access to global variable 'registry'; pass it to a `.sync` routine or use `{.cast(assumeSync).}`
when defined(nimony): import std/syncio
var registry = 1
proc read(): int = registry
echo read()
