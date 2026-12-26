## nim 2: prints 32000 bytes kept
## nimony: prints 0 bytes kept
## A call that raises, written inside the constructor of a `ref object`: is the new object given back?
when defined(nimony): import std/syncio
type
  Inner = ref object
    n: int
  Outer = ref object
    inner: Inner

when defined(nimony):
  {.pragma: mayFail, raises.}
  proc stop() {.raises.} = raise ValueError
else:
  {.pragma: mayFail.}
  proc stop() = raise newException(ValueError, "no")

proc made(n: int): Inner {.mayFail.} =
  if n < 0: stop()
  result = Inner(n: n)

proc wrapped(n: int): Outer {.mayFail.} = Outer(inner: made(n))

proc attempt() =
  try: discard wrapped(-1)
  except: discard

attempt()
let before = getOccupiedMem()
for i in 1 .. 1000: attempt()
echo getOccupiedMem() - before, " bytes kept"
