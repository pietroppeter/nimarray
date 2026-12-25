## nim 2: prints 3
## nimony: refused: Type mismatch: Rope does not match constraint Joined
when defined(nimony): import std/syncio
type
  Joined = concept
    proc join(arrays: seq[Self]; axis: int): Self
  Rope = object
    n: int
proc join(arrays: seq[Rope]; axis: int): Rope =
  result = Rope(n: 0)
  for r in arrays: result.n = result.n + r.n
proc total[T: Joined](arrays: seq[T]): T = join(arrays, 0)
echo total(@[Rope(n: 1), Rope(n: 2)]).n
