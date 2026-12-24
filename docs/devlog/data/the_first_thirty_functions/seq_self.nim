## A concept whose requirement takes a `seq[Self]`: Nim 2 matches it, Nimony at the pin does
## not. Run it with `nim r seq_self.nim` and with `nimony c -r seq_self.nim`.
when defined(nimony):
  import std/syncio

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
