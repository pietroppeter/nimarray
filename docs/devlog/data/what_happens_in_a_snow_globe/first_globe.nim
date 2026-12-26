## The motion of the first globe, copied as it was on 26 December 2026 from a draft of another post: what the post compares the new one with.
## The air of a snow globe, and the snow it carries. The air is Jos Stam's way with a fluid whose edges meet ("A Simple Fluid
## Solver Based on the FFT", 2001): it carries itself along, then the Fourier transform takes out whatever would pile up.
from std/math import nil
import narry

const
  side* = 64                 ## the squares of air along an edge of the box
  glass* = 0.47              ## the radius of the globe: the box is 1 by 1, and its middle is the globe's
  ground* = 0.80             ## how far down the snow lies

type
  Air* = object
    u, v: Array              ## how fast the air of each square moves, to the right and down, in boxes a second
    x, y: Array              ## where each square is
    inside: Array            ## 1 in the globe, 0 outside: there the air stands still
    kx, ky, far: Array       ## the waves of the transform, and the square of how many times each repeats
  Snow* = object
    x*, y*: Array            ## where each flake is
    fall*: Array             ## how fast it sinks in still air
    rest*: Array             ## how deep in the snow it comes to lie
    wide*: Array             ## its width, so that it stays inside the glass

proc stillAir*(): Air {.raises: ArrayError.} =
  ## A globe nobody has shaken.
  let at = (arange(side) + 0.5) / float(side)
  let (x, y) = (broadcastTo(at[newaxis, _], [side, side]), broadcastTo(at[_, newaxis], [side, side]))
  let kx = broadcastTo(rfftfreq(side)[newaxis, _] * float(side), [side, side div 2 + 1])
  let ky = broadcastTo(fftfreq(side)[_, newaxis] * float(side), [side, side div 2 + 1])
  let far = kx * kx + ky * ky
  Air(u: zeros([side, side]), v: zeros([side, side]), x: x, y: y,
      inside: minimum(maximum((0.49 - hypot(x - 0.5, y - 0.5)) * 24.0, 0.0), 1.0),
      kx: kx, ky: ky, far: where(far == 0.0, 1.0, far))

proc between(fields: openArray[Array]; x, y: Array): seq[Array] {.raises: ArrayError.} =
  ## The fields at any points, from the four squares around each point.
  let (px, py) = (x * float(side) - 0.5, y * float(side) - 0.5)
  let (left, up) = (floor(px), floor(py))
  let (a, b) = (px - left, py - up)
  let (i, j) = (astype(left, dtInt32) and side - 1, astype(up, dtInt32) and side - 1)
  let (i2, j2) = (i + 1 and side - 1, j + 1 and side - 1)
  let flat = [reshape(j * side + i, [-1]), reshape(j * side + i2, [-1]), reshape(j2 * side + i, [-1]), reshape(j2 * side + i2, [-1])]
  let weight = [(1.0 - a) * (1.0 - b), a * (1.0 - b), (1.0 - a) * b, a * b]
  for field in fields:
    let row = reshape(field, [-1])
    var sum = weight[0] * reshape(take(row, flat[0]), shape(x))
    for k in 1 .. 3: sum = sum + weight[k] * reshape(take(row, flat[k]), shape(x))
    result.add sum

proc push*(air: var Air; x, y, u, v, width: float) {.raises: ArrayError.} =
  ## A push at a point: strongest there, and gone a little further off.
  let near = exp(-((air.x - x) ^ 2.0 + (air.y - y) ^ 2.0) / (width * width))
  air.u = air.u + near * u
  air.v = air.v + near * v

proc blow*(air: var Air; seconds: float) {.raises: ArrayError.} =
  ## The air, a moment later.
  # it carries itself along: what is here now was a little way back
  let moved = between([air.u, air.v], air.x - air.u * seconds, air.y - air.v * seconds)
  # and what would pile up is taken out, wave by wave
  let (a, b) = (rfftn(moved[0] * air.inside), rfftn(moved[1] * air.inside))
  let pile = (a * air.kx + b * air.ky) / air.far
  let calmer = exp(-air.far * seconds * 0.012) * math.exp(-seconds * 0.55)
  air.u = irfftn((a - pile * air.kx) * calmer)
  air.v = irfftn((b - pile * air.ky) * calmer)

proc speed*(air: Air): float {.raises: ArrayError.} = toFloat(max(maximum(abs(air.u), abs(air.v))))

proc pilesUp*(air: Air): float {.raises: ArrayError.} =
  ## The most air that comes into a square and does not leave, for each second: 0 but for rounding.
  toFloat(max(abs(irfftn(complex(zeros(shape(air.far)), ones(shape(air.far))) * (rfftn(air.u) * air.kx + rfftn(air.v) * air.ky)))))

proc fresh*(n: int; wide, slowest, fastest: float; seed: int): Snow {.raises: ArrayError.} =
  ## Snow that lies on the ground.
  let rng = randomState(seed)
  let depth = rng.uniform(0.0, 1.0, [n])
  let y = ground + depth * (0.5 + glass - 0.012 - ground)
  let half = sqrt(maximum(glass * glass - (y - 0.5) ^ 2.0, 0.0))
  Snow(x: 0.5 + rng.uniform(-1.0, 1.0, [n]) * half, y: y, fall: rng.uniform(slowest, fastest, [n]), rest: y, wide: full([n], wide))

proc carry*(snow: var Snow; air: Air; seconds, weight: float; chance: RandomState = nil) {.raises: ArrayError.} =
  ## The air takes the flakes along and they sink through it; `weight` is 1, and below 0 while the globe is upside down.
  ## With `chance`, each flake flutters a little by itself, more the higher the globe is shaken.
  let wind = between([air.u, air.v], snow.x, snow.y)
  # near its place on the ground a flake is almost out of the wind
  let free = minimum(maximum((snow.rest - snow.y) * 30.0, 0.15), 1.0)
  let share = if weight < 0.0: ones(shape(free)) else: free
  snow.x = snow.x + share * wind[0] * seconds
  snow.y = minimum(snow.y + (share * wind[1] + snow.fall * weight) * seconds, snow.rest)
  if chance != nil:
    let flutter = if weight < 0.0: 1.1 else: 0.22
    snow.x = snow.x + share * chance.normal(0.0, flutter, shape(snow.x)) * seconds
    if weight < 0.0: snow.y = minimum(snow.y + chance.normal(0.0, flutter, shape(snow.y)) * seconds, snow.rest)
  # nothing leaves the glass
  let (dx, dy) = (snow.x - 0.5, snow.y - 0.5)
  let out1 = maximum(hypot(dx, dy) / (glass - snow.wide / 2.0), 1.0)
  snow.x = 0.5 + dx / out1
  snow.y = 0.5 + dy / out1

proc apart*(snow: var Snow; seconds: float) {.raises: ArrayError.} =
  ## Large flakes make room for each other: each pair that is too close moves away.
  if size(snow.x) < 2: return
  let (dx, dy) = (snow.x[_, newaxis] - snow.x, snow.y[_, newaxis] - snow.y)
  let far = hypot(dx, dy) + 0.0001
  let close = maximum((snow.wide[_, newaxis] + snow.wide) * 0.42 - far, 0.0) / far
  snow.x = snow.x + sum(dx * close, axis = 1) * min(1.0, seconds * 6.0)

proc add*(snow: var Snow; x, y, fall, rest, wide: float) {.raises: ArrayError.} =
  ## One more flake.
  snow.x = concat([snow.x, asarray([x])])
  snow.y = concat([snow.y, asarray([y])])
  snow.fall = concat([snow.fall, asarray([fall])])
  snow.rest = concat([snow.rest, asarray([rest])])
  snow.wide = concat([snow.wide, asarray([wide])])

proc dropFirst*(snow: var Snow) {.raises: ArrayError.} =
  ## Forgets the oldest flake.
  snow.x = snow.x[1 .. _]
  snow.y = snow.y[1 .. _]
  snow.fall = snow.fall[1 .. _]
  snow.rest = snow.rest[1 .. _]
  snow.wide = snow.wide[1 .. _]
