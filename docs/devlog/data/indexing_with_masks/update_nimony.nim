## Can `a[m] += x` be told from `b += x`? On Nimony, yes: a plugin sees a name, a call, or the
## brackets already expanded, as three kinds of expression. Run with `nimony c -r`.
import std/syncio

type Arr = object
  n: int

proc told(kind: int) = echo "kind ", kind
proc pick(a: Arr; at: int): Arr = Arr(n: a.n + at)
template `[]`(a: Arr; at: untyped): Arr = pick(a, at)
template `+=`(a: Arr; b: int): untyped {.plugin: "update_plugin".}

proc main() =
  let a = Arr(n: 1)
  a += 1          # a name
  a[2] += 1       # the brackets
  pick(a, 2) += 1 # a call
main()
