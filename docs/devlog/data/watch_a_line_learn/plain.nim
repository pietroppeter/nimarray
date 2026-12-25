## What check.nim and bench.nim compare learn.nim with: a step written with loops, and the
## widest street between two kinds of points, found by trying every direction.
import std/math

proc plainLearn*(X: seq[float]; y: seq[float]; w: var seq[float]): float =
  ## One step at rate 1 over the rows of `X`, one after the other in memory.
  let (n, k) = (y.len, w.len)
  var g = newSeq[float](k)
  for i in 0 ..< n:
    var z = 0.0
    for j in 0 ..< k: z += X[i * k + j] * w[j]
    let off = 1.0 / (1.0 + exp(-z)) - y[i]
    for j in 0 ..< k: g[j] += X[i * k + j] * off
  result = 0.0
  for j in 0 ..< k:
    let step = g[j] / float(n)
    w[j] -= step
    result = max(result, abs(step))

type Street* = object
  angle*: float       ## the way across it, in degrees
  width*: float
  offset*: float      ## its middle is where x cos(angle) + y sin(angle) = offset

proc widestStreet*(xy, kind: seq[float]): Street =
  ## Tries a hundred directions in each degree.
  result = Street(angle: 0.0, width: -1.0, offset: 0.0)
  for k in 0 ..< 36_000:
    let angle = float(k) / 100.0
    let (c, s) = (cos(degToRad(angle)), sin(degToRad(angle)))
    var nearest = 1e9          # the first disc, going this way
    var farthest = -1e9        # the last square
    for i in 0 ..< kind.len:
      let along = xy[2 * i] * c + xy[2 * i + 1] * s
      if kind[i] > 0.5: nearest = min(nearest, along)
      else: farthest = max(farthest, along)
    if nearest - farthest > result.width:
      result = Street(angle: angle, width: nearest - farthest, offset: (nearest + farthest) / 2.0)
