## nim 2: prints 6 and 6
## nimony: prints 5 and 6
when defined(nimony): import std/syncio
type Box = ref object
  n: int
when defined(nimony):
  proc alone(x: Box): bool = cast[ptr int](x)[] == 0
else:
  proc alone(x: Box): bool = isUniqueRef(x)
proc both(x, y: Box): string = $x.n & " and " & $y.n
proc `+`(x, y: sink Box): Box =
  if alone(x):
    x.n = x.n + y.n
    result = x
  else: result = Box(n: x.n + y.n)
proc sums() =
  let one = Box(n: 1)
  let t = Box(n: 5)
  echo both(t, t + one)
sums()
