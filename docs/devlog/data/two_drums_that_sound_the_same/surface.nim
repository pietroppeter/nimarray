## The membrane in the shape of an L as a surface seen as MATLAB's own example shows the logo, drawn as SVG.
import std/[algorithm, math]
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

const
  camera = [-145.5 - 77.4, -229.7 - 60.2, (283.6 - 63.9) / 0.9]   ## from the middle of the picture to the eye, in MATLAB's example
  peak = 160 / 0.9 / 100                                          ## the height of the top, when a square of the L is 1 wide

func seen(x, y, z: float): (float, float) =
  ## Where a point of the space is in the drawing: seen from far away along `camera`, with no perspective.
  let flat = hypot(camera[0], camera[1])
  let far = hypot(flat, camera[2])
  let across = (y * camera[0] - x * camera[1]) / flat
  let up = (z * flat - (x * camera[0] + y * camera[1]) * camera[2] / flat) / far
  (164 + across * 103, 192 - up * 103)

proc surface*(t: Tuned; terms: int): string {.raises: ArrayError.} =
  ## The first `terms` waves, added up and stretched so that the top has the logo's height. The missing square lies flat, on the left, as in
  ## the logo. The far tiles are drawn first, so that the near ones cover them.
  let n = 2 * steps + 1
  let side = (arange(n) - steps) / float(steps)
  let (x, y) = (broadcastTo(side[_, newaxis], [n, n]), broadcastTo(side[newaxis, _], [n, n]))
  let waved = heights(t.eigenvalue, t.mix, x.reshape([-1]), y.reshape([-1]), terms)
  let missing = (x > 0 and y < 0).reshape([-1])
  let h = toFloats(where(missing, 0.0, waved) / max(where(missing, 0.0, waved)))
  var tiles: seq[tuple[near: float; path, class: string]]
  for i in 0 ..< n - 1:
    for j in 0 ..< n - 1:
      let floor = i >= steps and j < steps            # the missing square
      var path = ""
      var mean = 0.0
      for k, (a, b) in [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]:
        let height = if floor: 0.0 else: h[a * n + b]
        let (px, py) = seen(float(steps - a) / float(steps), float(steps - b) / float(steps), height * peak)
        path.add (if k == 0: "M" else: "L") & d1(px) & " " & d1(py)
        mean += height / 4
      tiles.add (near: -(float(i) * camera[0] + float(j) * camera[1]), path: path & "Z",
                 class: if floor: "surface-floor" else: "surface-" & $max(0, min(9, int(mean * 9 + 1))))
  tiles.sort(proc (a, b: tuple[near: float; path, class: string]): int = cmp(a.near, b.near))
  result = "<svg class=\"drum\" viewBox=\"0 0 340 312\" role=\"img\" aria-label=\"The L-shaped membrane as a surface, from " & $terms & " waves\">"
  for tile in tiles: result.add "<path class=\"surface " & tile.class & "\" d=\"" & tile.path & "\"/>"
  result.add "</svg>"
