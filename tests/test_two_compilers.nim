## A canary for decision 0002: the smallest program in the style the library will be written in
## (a concept spelled out, a generic over it, a type of ours that satisfies it), which Nim 2.4 and
## Nimony must both compile and run. It tests the stage, not the library.
import std/assertions

type
  Addable = concept
    proc `+`(a, b: Self): Self
  Pair = object
    x, y: float

proc `+`(a, b: Pair): Pair = Pair(x: a.x + b.x, y: a.y + b.y)

proc twice[T: Addable](a: T): T =
  result = a + a

assert twice(21) == 42
let p = twice(Pair(x: 1.0, y: 2.0))
assert p.x == 2.0 and p.y == 4.0
