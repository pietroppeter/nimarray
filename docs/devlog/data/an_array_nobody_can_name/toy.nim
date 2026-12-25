## Why `sink` operators are not safe on Nim 2 (decision 0058): `t` is lent to `both`, then handed
## over to `+`, which writes over it. Prints `6 and 6` on Nim 2.4.4 (--mm:orc and --mm:arc). On Nimony
## at the pin, with `import std/syncio` and `cast[ptr int](x)[] == 0` for `isUniqueRef(x)`, it prints
## `5 and 6`.
type Box = ref object
  n: int
proc both(x, y: Box): string = $x.n & " and " & $y.n
proc `+`(x, y: sink Box): Box =
  if isUniqueRef(x):          # nobody else has x: write over it
    x.n += y.n
    result = x
  else: result = Box(n: x.n + y.n)
proc sums =
  let one = Box(n: 1)
  let t = Box(n: 5)
  echo both(t, t + one)
sums()
