## nim 2: prints 7
## nimony: refused: cannot call a routine marked as `.raises` outside of a `try`..`except` block
when defined(nimony): import std/syncio
import std/strutils
proc number(s: string): int = parseInt(s)
try: echo number("7")
except: echo "failed"
