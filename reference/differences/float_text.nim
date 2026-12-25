## nim 2: prints 0.0000001 | 1e+20 | 10000000000000000.0
## nimony: prints 0.0000001 | 1e+20 | 10000000000000000.0
when defined(nimony): import std/syncio
echo 1e-7
echo 1e20
echo 1e16
