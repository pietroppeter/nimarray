## nim 2: prints 7
## nimony: refused: cannot call a routine marked as `.raises` outside of a `try`..`except` block
when defined(nimony): import std/syncio
import std/strutils
echo parseInt("7")
