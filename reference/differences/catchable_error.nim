## nim 2: prints caught
## nimony: refused: undeclared identifier: CatchableError
when defined(nimony): import std/syncio
type E = object of CatchableError
try: raise newException(E, "caught")
except E as e: echo e.msg
