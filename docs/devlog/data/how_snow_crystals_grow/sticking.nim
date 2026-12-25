## Sticking particles, after Thomas Witten and Leonard Sander's diffusion-limited aggregation (1981), on the floor of
## six-sided tiles: particles wander at random, and one that comes to touch the ice stays there for good. Witten and
## Sander let one particle go at a time; here many wander at once, as arrays of rows and columns, and none sees the others.
import std/math
import nimarray
import hexgrid

type
  Aggregate* = object
    ice*: Array            ## bools: where a particle has stuck
    far*: Array            ## how many tiles each one is from the middle
    row*, col*: Array      ## where each wandering particle is, counted from the middle
    rng: RandomState
    edge*, reach*, stuck*, steps*: int

const
  rowMove = [0, 0, 1, -1, 1, -1]     ## the six ways to a neighbour
  colMove = [1, -1, 0, 0, -1, 1]

proc release(rng: RandomState; reach, count: int): tuple[row, col: Array] {.raises: ArrayError.} =
  ## Places for `count` particles on a circle a little outside the ice.
  let radius = float(reach + 6)
  let angle = rng.uniform(0.0, 2.0 * PI, [count])
  let row = round(sin(angle) * (radius / (sqrt(3.0) / 2.0)))
  result = (astype(row, dtInt64), astype(round(cos(angle) * radius - row / 2.0), dtInt64))

proc aggregate*(particles: int; edge = 60; seed = 1611): Aggregate {.raises: ArrayError.} =
  ## One tile of ice, and `particles` particles around it.
  let rng = randomState(seed)
  let start = release(rng, 0, particles)
  result = Aggregate(ice: seed(edge), far: tilesFromMiddle(edge), row: start.row, col: start.col, rng: rng,
                     edge: edge, reach: 0, stuck: 0, steps: 0)

proc wander*(a: var Aggregate) {.raises: ArrayError.} =
  ## One step of every particle to a neighbour drawn at random; the ones that now touch the ice stick.
  let way = a.rng.randint(0, 6, [size(a.row)])
  a.row = a.row + take(asarray(rowMove), way)
  a.col = a.col + take(asarray(colMove), way)
  let distance = (abs(a.row) + abs(a.col) + abs(a.row + a.col)) // 2
  let lost = distance > a.reach + 12                         # too far out: start again from the circle
  let beside = neighbours(a.ice) > 0
  let touches = beside.pointsAt(a.row + a.edge, a.col + a.edge) and not lost
  let stuck = toInt(countNonzero(touches))
  if stuck > 0:
    a.ice.setPointsAt(a.row[touches] + a.edge, a.col[touches] + a.edge, true)
    a.reach = reach(a.ice, a.far)
    a.stuck += stuck
  let again = touches or lost
  let fresh = release(a.rng, a.reach, size(a.row))
  a.row = where(again, fresh.row, a.row)
  a.col = where(again, fresh.col, a.col)
  inc a.steps

proc grown*(particles: int; edge = 60; seed = 1611): Aggregate {.raises: ArrayError.} =
  result = aggregate(particles, edge, seed)
  while result.reach < edge - 14: result.wander()
