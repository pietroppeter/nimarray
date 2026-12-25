## nim 2: prints abc
## nimony: prints abcd
when defined(nimony): import std/syncio
let a = "abcd"
echo a[0 ..< ^1]
