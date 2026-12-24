## Can `a[m] += x` be told from `b += x`? On Nim 2, yes: a macro with typed arguments sees
## the call that the brackets became. Run with `nim r`; `update_nimony.nim` is the other half.
import std/macros

type Arr = ref object
  items: seq[int]

proc pick(a: Arr; at: int): Arr = Arr(items: @[a.items[at]])
template `[]`(a: Arr; at: untyped): Arr = pick(a, at)

macro `+=`(a: Arr; b: int): untyped =
  let brackets = a.kind == nnkCall and a[0].eqIdent("pick")
  result = newCall(ident"echo", newLit(if brackets: "through the brackets" else: "an array"))

let a = Arr(items: @[1, 2, 3])
a += 1
a[2] += 1
