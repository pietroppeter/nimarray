## The membrane in the shape of an L, three squares around a corner: on the grid like the drums, and as Cleve Moler
## tells it in *The MathWorks Logo is an Eigenfunction of the Wave Equation* (2003), as a sum of waves that already fit the inner corner.
import nimarray
import drums

proc ell*(steps: int; backend = defaultBackend): Drum {.raises: ArrayError.} =
  ## Three squares of side 1, `steps` steps each, folded from half a square. The inner corner is at (0, 0).
  drum(squares, [spot(steps, 0), spot(steps, steps), spot(0, 0)],
       [@[[0, 1], [2, 3], [4, 5]], @[[1, 2], [3, 4]], @[]], 6, steps, backend)

proc wave(x, order: Array): Array {.raises: ArrayError.} =
  ## A Bessel function of the first kind, but for a constant factor, by its power series: enough for the small `x` here.
  let q = -(x * x) / 4.0
  var term = ones(shape(x), like = x)
  result = term
  for m in 1 .. 24:
    term = term * q / (float(m) * (order + float(m)))
    result = result + term

proc orders*(terms: int): Array {.raises: ArrayError.} =
  ## The first waves that are the same on both arms of the L: 2/3 of 1, 5, 7, 11, 13, 17 ...
  let j = arange(1, 3 * terms + 3, 2)
  let kept = j[j % 3 != 0]
  astype(kept[0 ..< terms], dtFloat64) * 2.0 / 3.0

proc waves*(eigenvalue, r, angle: Array; terms: int): Array {.raises: ArrayError.} =
  ## The waves at the points (r, angle), a column for each wave. Each is zero along both sides of the inner corner, and each
  ## vibrates at the pitch of `eigenvalue`, which may be a stack of them.
  let order = orders(terms)
  let far = r[_, newaxis] / 1.4142135623730951                        # 1 at the corners farthest away: no column is much smaller than another
  far ^ order * wave(sqrt(eigenvalue)[_, newaxis, newaxis] * r[_, newaxis], order) * sin(order * angle[_, newaxis])

proc outerEdge(points: int): tuple[r, angle: Array] {.raises: ArrayError.} =
  ## Points along one half of the outer edge, from the end of an arm to the far corner of the middle square.
  let along = (arange(points) + 0.5) / float(points)
  let (x, y) = (concat([ones(points), 1.0 - along]), concat([along, ones(points)]))
  (r: hypot(x, y), angle: atan2(y, x))

proc looseness*(eigenvalues: Array; terms: int): Array {.raises: ArrayError.} =
  ## How far from still the outer edge must be, at best, for each eigenvalue tried: the smallest singular value.
  let edge = outerEdge(2 * terms + 4)
  min(svdvals(waves(eigenvalues, edge.r, edge.angle, terms)), axis = -1)

proc tuned*(terms: int): float {.raises: ArrayError.} =
  ## The eigenvalue between 9 and 10.4 at which the waves hold the outer edge most still: try 41, and look closer around the best.
  var (low, high) = (9.0, 10.4)
  for look in 1 .. 10:
    let tried = linspace(low, high, 41)
    let best = toFloat(tried[toInt(argmin(looseness(tried, terms)))])
    let step = (high - low) / 40.0
    low = best - 1.5 * step
    high = best + 1.5 * step
  result = (low + high) / 2.0

proc mixture*(eigenvalue: float; terms: int): Array {.raises: ArrayError.} =
  ## How much of each wave: the last row of `Vh`, the direction the edge feels least.
  let edge = outerEdge(2 * terms + 4)
  let d = svd(waves(asarray([eigenvalue]), edge.r, edge.angle, terms)[0, _, _], fullMatrices = false)
  let row = d.Vh[^1, _]
  row / row[0]

proc heights*(eigenvalue: float; mix, x, y: Array; terms: int): Array {.raises: ArrayError.} =
  ## The first `terms` waves of the mixture, added up at the points (x, y).
  let angle = atan2(y, x)
  let turned = where(angle < -1e-12, angle + 2.0 * 3.141592653589793, angle)
  matmul(waves(asarray([eigenvalue]), hypot(x, y), turned, terms)[0, _, _], mix[0 ..< terms])
