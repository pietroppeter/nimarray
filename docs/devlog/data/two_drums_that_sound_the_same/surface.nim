## The membrane in the shape of an L as a surface seen from above its missing corner, drawn as SVG.
import std/algorithm
import nimarray
import membrane, picture

const
  steps = 10
  allTerms* = 8

type Tuned* = object
  eigenvalue*: float
  mix*: Array

proc tuneIt*(): Tuned {.raises: ArrayError.} =
  let e = tuned(allTerms)
  Tuned(eigenvalue: e, mix: mixture(e, allTerms))

proc surface*(t: Tuned; terms: int): string {.raises: ArrayError.} =
  ## The first `terms` waves, added up. The far tiles are drawn first, so that the near ones cover them.
  let n = 2 * steps + 1
  let side = (arange(n) - steps) / float(steps)
  let (x, y) = (broadcastTo(side[_, newaxis], [n, n]), broadcastTo(side[newaxis, _], [n, n]))
  let h = toFloats(heights(t.eigenvalue, t.mix, x.reshape([-1]), y.reshape([-1]), terms))
  func corner(i, j: int): (float, float) =
    let (a, b) = (float(i - steps) / float(steps), float(j - steps) / float(steps))
    (170 + (a + b) * 80, 150 + (a - b) * 38 - h[i * n + j] * 150)
  var tiles: seq[tuple[near: int; path: string; level: int]]
  for i in 0 ..< n - 1:
    for j in 0 ..< n - 1:
      if i >= steps and j < steps: continue            # the missing corner
      var path = ""
      var mean = 0.0
      for k, (a, b) in [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]:
        let (px, py) = corner(a, b)
        path.add (if k == 0: "M" else: "L") & d1(px) & " " & d1(py)
        mean += h[a * n + b] / 4
      tiles.add (near: i - j, path: path & "Z", level: max(0, min(9, int(mean * 17 + 1.5))))
  tiles.sort(proc (a, b: tuple[near: int; path: string; level: int]): int = cmp(a.near, b.near))
  result = "<svg class=\"drum\" viewBox=\"0 0 340 235\" role=\"img\" aria-label=\"The L-shaped membrane as a surface, from " & $terms & " waves\">"
  for tile in tiles: result.add "<path class=\"surface surface-" & $tile.level & "\" d=\"" & tile.path & "\"/>"
  result.add "</svg>"
