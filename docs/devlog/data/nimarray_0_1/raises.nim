## One line marks a whole module for Nimony: every procedure under it may raise ArrayError.
## The same file compiles on Nim 2, which does not need the mark.
when defined(nimony): import std/syncio
import nimarray

{.push raises: ArrayError.}

proc scaled(x: Array): Array = x * 2.0 + 1.0

proc main() =
  echo scaled(arange(3))

{.pop.}

try: main()
except ArrayError as e: echo e.msg
