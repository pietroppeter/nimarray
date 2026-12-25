## nim 2: refused: invalid type: 'R' in this context: 'seq[R]' for const
## nimony: prints 0
when defined(nimony): import std/syncio
type R = ref object
  x: int
const none: seq[R] = @[]
echo none.len
