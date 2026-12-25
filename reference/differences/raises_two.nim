## nim 2: prints 1
## nimony: refused: not a type
when defined(nimony): import std/syncio
when defined(nimony):
  type
    A = ref object of Exception
    B = ref object of Exception
else:
  type
    A = object of CatchableError
    B = object of CatchableError
proc f(): int {.raises: [A, B].} = 1
try: echo f()
except: echo "failed"
