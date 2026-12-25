## nim 2: prints fine
## nimony: refused: unsupported pragma
when defined(nimony): import std/syncio
{.warning[UnusedImport]: off.}
echo "fine"
