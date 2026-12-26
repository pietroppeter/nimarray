## The ray tracer of the post *Rays through a glass ball*, written with narry. A table holds all the rays, one to a column, and every
## procedure here does one thing to the whole table: there is no loop over rays. The same file runs on Nim, with `nim js` and on Nimony, and
## on every backend and both dtypes of floats: what the first array is, all the others are. It is the code of the figures too.
from std/math import sin, cos
import narry

# ---- Vectors. A table of vectors has three rows, all the x, all the y, all the z, and a column for each ray. A table of numbers
# has one row, so the two broadcast.

const rayIsARow {.booldefine.} = false
  ## The same program on the tables turned over, a row for each ray, to measure what that costs: `-d:rayIsARow`.
const xyz = (if rayIsARow: 1 else: 0)      ## the axis along which a vector's three numbers lie

type
  Rays* = object
    ## Where each ray starts, and which way it goes: two tables, the directions one long.
    start*, way*: Array

  Ball* = object
    x*, y*, z*, radius*: float
    red*, green*, blue*: float     ## the colour, for a ball that is not of glass

  Scene* = object
    glass*: Ball
    index*: float                  ## how much the glass bends the light: 1 is air, 1.33 water, 1.5 glass, 2.4 diamond
    inside*: int                   ## how many times light may bounce inside the glass before we stop following it
    balls*: seq[Ball]
    sun*: array[3, float]          ## the direction towards the sun, one long

proc vector*(x, y, z: float; like: Array): Array {.raises: ArrayError.} =
  ## One vector, to compute with a whole table.
  reshape(asarray([x, y, z], like = like), (if rayIsARow: [1, 3] else: [3, 1]))

proc dot*(a, b: Array): Array {.raises: ArrayError.} =
  ## The scalar product of each vector of `a` with its fellow in `b`.
  sum(a * b, axis = xyz, keepdims = true)

proc part*(a: Array; k: int): Array {.raises: ArrayError.} =
  ## The k-th number of each vector.
  if rayIsARow: a[_, k .. k] else: a[k .. k, _]

proc unit*(a: Array): Array {.raises: ArrayError.} =
  ## Each vector, made one long.
  a / sqrt(dot(a, a))

proc centre(b: Ball; like: Array): Array {.raises: ArrayError.} = vector(b.x, b.y, b.z, like)

# ---- Where a ray meets something

const never = 1e6              ## farther than anything in the scene
const tiny = 1e-3              ## nearer than this, a ray is still on the surface it starts from

proc distance*(rays: Rays; ball: Ball): Array {.raises: ArrayError.} =
  ## How far along each ray the ball is, and `never` where the ray misses it.
  let to = centre(ball, rays.start) - rays.start      # from the start of the ray to the centre
  let along = dot(to, rays.way)                       # how far the ray goes until it is nearest to the centre
  let miss = to - along * rays.way                    # from there to the centre
  let half = ball.radius * ball.radius - dot(miss, miss)   # half the piece of the ray inside the ball, squared
  let near = along - sqrt(maximum(half, 0.0))
  where((half > 0.0) and (near > tiny), near, never)

proc shadow(points: Array; scene: Scene): Array {.raises: ArrayError.} =
  ## How much of the sun reaches each point: all of it, none behind a ball, and some behind the glass.
  let sun = Rays(start: points, way: vector(scene.sun[0], scene.sun[1], scene.sun[2], points))
  result = where(distance(sun, scene.glass) < never, 0.55, 1.0)
  for ball in scene.balls:
    result = where(distance(sun, ball) < never, 0.0, result)

proc sky*(way: Array; scene: Scene): Array {.raises: ArrayError.} =
  ## The colour of the sky in each direction: pale at the horizon, blue above, and the sun.
  let up = sqrt(clip(part(way, 1), 0.0, 1.0))
  var glow = maximum(dot(way, vector(scene.sun[0], scene.sun[1], scene.sun[2], way)), 0.0)
  for k in 1 .. 8: glow = glow * glow                 # to the power 256: a small bright disc
  (1.0 - up) * vector(0.86, 0.90, 0.95, way) + up * vector(0.18, 0.38, 0.72, way) + glow * vector(1.0, 0.9, 0.7, way)

proc colours*(rays: Rays; scene: Scene): Array {.raises: ArrayError.} =
  ## The colour each ray brings back, in a world without the glass: the floor, the balls and the sky.
  let down = part(rays.way, 1)
  # the floor is where the height is 0: only a ray that goes down gets there
  let falls = down < -1e-4
  var far = where(falls, -part(rays.start, 1) / where(falls, down, -1.0), never)
  far = where(far > tiny, far, never)
  let flat = rays.start + far * rays.way
  let tile = (floor(part(flat, 0)) + floor(part(flat, 2))) % 2.0
  var colour = where(tile < 0.5, vector(0.80, 0.25, 0.20, far), vector(0.93, 0.86, 0.66, far))
  var normal = vector(0.0, 1.0, 0.0, far)
  for ball in scene.balls:
    let there = distance(rays, ball)
    let nearer = there < far
    far = where(nearer, there, far)
    colour = where(nearer, vector(ball.red, ball.green, ball.blue, far), colour)
    normal = where(nearer, (rays.start + there * rays.way - centre(ball, far)) / ball.radius, normal)
  let points = rays.start + far * rays.way
  let facing = maximum(dot(normal, vector(scene.sun[0], scene.sun[1], scene.sun[2], far)), 0.0)
  let light = 0.35 + 0.75 * facing * shadow(points + tiny * normal, scene)
  let haze = exp(-0.035 * sqrt(dot(points, points)))  # what is far fades into the sky
  where(far < never, haze * light * colour + (1.0 - haze) * vector(0.86, 0.90, 0.95, far), sky(rays.way, scene))

# ---- The glass

type Meeting* = object
  ## What happens to light that meets the ball of glass, for each ray.
  mirrored*: Rays              ## the part that bounces off the outside
  share*: Array                ## how large that part is, from 0 to 1
  through*: seq[Rays]          ## the part that goes in: how it comes out at once, after one bounce inside, after two

proc meet*(rays: Rays; far: Array; ball: Ball; index: float; inside = 1): Meeting {.raises: ArrayError.} =
  ## Bends every ray at the surface of the ball, `far` along each, and again where it comes out.
  let c = centre(ball, far)
  var point = rays.start + far * rays.way
  var normal = (point - c) / ball.radius
  let cosOut = -dot(rays.way, normal)                 # how squarely the ray meets the surface: 1 straight on, 0 at the rim
  # Snell: the sine of the angle becomes `index` times smaller in the glass
  let cosIn = sqrt(1.0 - (1.0 - cosOut * cosOut) / (index * index))
  # Fresnel: the share that is mirrored, the mean of the two ways light can swing
  let across = (cosOut - index * cosIn) / (cosOut + index * cosIn)
  let upright = (index * cosOut - cosIn) / (index * cosOut + cosIn)
  result = Meeting(mirrored: Rays(start: point, way: rays.way + 2.0 * cosOut * normal),
                   share: (across * across + upright * upright) / 2.0, through: @[])
  var way = rays.way / index + (cosOut / index - cosIn) * normal
  for bounce in 0 .. inside:
    # across the ball. A ball is round, so the ray meets the other side at the angle it left this one
    point = point + 2.0 * ball.radius * cosIn * way
    normal = (point - c) / ball.radius
    result.through.add Rays(start: point, way: index * way + (cosOut - index * cosIn) * normal)
    way = way - 2.0 * cosIn * normal                  # what stays inside

proc seenInGlass*(rays: Rays; far: Array; scene: Scene): Array {.raises: ArrayError.} =
  ## The colour of rays that meet the glass: what is mirrored on it, and what is seen through it.
  let m = meet(rays, far, scene.glass, scene.index, scene.inside)
  result = m.share * colours(m.mirrored, scene)
  var left = 1.0 - m.share                            # the light that is in the ball
  for k in 0 ..< m.through.len:
    # at each side a share stays in; the last time we let all of it out, so that no light is lost
    let out0 = if k < m.through.len - 1: left * (1.0 - m.share) else: left
    result = result + out0 * colours(m.through[k], scene)
    left = left * m.share

# ---- The picture

type Way* = enum
  everyRay        ## every ray is bent as if it met the glass, and `where` keeps the answers that count
  onlyThose       ## a mask picks the rays that meet the glass, into smaller tables

proc only(a, mask: Array): Array {.raises: ArrayError.} =
  ## The rays of a table where the mask is true.
  if rayIsARow: a[mask, _] else: a[_, mask]

proc trace*(rays: Rays; scene: Scene; way = onlyThose): Array {.raises: ArrayError.} =
  ## The colour of every ray.
  let far = distance(rays, scene.glass)
  var meets = far < never
  for ball in scene.balls:                            # a ball may stand before the glass
    meets = meets and (far < distance(rays, ball))
  case way
  of everyRay:
    # a ray that misses is sent to the middle of the ball, so that no number on the way is absurd
    let c = centre(scene.glass, far)
    let safe = Rays(start: where(meets, rays.start, c - 2.0 * scene.glass.radius * rays.way), way: rays.way)
    result = where(meets, seenInGlass(safe, where(meets, far, scene.glass.radius), scene), colours(rays, scene))
  of onlyThose:
    result = colours(rays, scene)
    let mask = reshape(meets, [-1])
    if toBool(any(mask)):
      let few = Rays(start: only(rays.start, mask), way: only(rays.way, mask))
      let seen = seenInGlass(few, only(far, mask), scene)
      if rayIsARow: result[mask, _] = seen
      else: result[_, mask] = seen

type Camera* = object
  ## An eye that goes around the ball of glass and looks at it.
  turn*, height*, away*: float   ## the angle around the ball, in radians, how high the eye is, and how far
  wide*: float                   ## how wide the view is, a unit away from the eye

proc eye*(camera: Camera; scene: Scene; rows, columns: int; like: Array; first, last: int): Rays {.raises: ArrayError.} =
  ## A ray for each pixel, from the eye through the middle of the pixel, for the rows of the picture from `first` until before
  ## `last`. `like` gives the dtype and the backend.
  let origin = vector(scene.glass.x + camera.away * sin(camera.turn), camera.height, scene.glass.z - camera.away * cos(camera.turn), like)
  let ahead = unit(centre(scene.glass, like) - origin)
  let (ax, az) = (part(ahead, 0), part(ahead, 2))
  let right = unit(concat([az, zerosLike(ax), -ax], axis = xyz))
  let (rx, rz) = (part(right, 0), part(right, 2))
  let ay = part(ahead, 1)
  let up = concat([ay * rz, az * rx - ax * rz, -(ay * rx)], axis = xyz)    # ahead × right
  let step = camera.wide / float(columns)
  let x = (arange(columns, like = like) + (0.5 - float(columns) / 2.0)) * step
  let y = (float(rows) / 2.0 - 0.5 - arange(first, last, like = like)) * step
  let rays = (last - first) * columns
  let flat = if rayIsARow: [rays, 1] else: [1, rays]
  let across = reshape(broadcastTo(x, [last - first, columns]), flat)
  let above = reshape(broadcastTo(expandDims(y, 1), [last - first, columns]), flat)
  let way = unit(ahead + across * right + above * up)
  Rays(start: broadcastTo(origin, shape(way)), way: way)

proc picture*(camera: Camera; scene: Scene; rows, columns: int; like: Array; finer = 1; way = onlyThose; first = 0; last = -1): Array {.raises: ArrayError.} =
  ## The picture: rows, columns, and red, green and blue from 0 to 1. `finer` squared rays share each pixel, which softens the edges.
  ## With `first` and `last`, only those rows.
  let stop = if last < 0: rows else: last
  let high = stop - first
  let rays = eye(camera, scene, rows * finer, columns * finer, like, first * finer, stop * finer)
  var c = trace(rays, scene, way)
  if not rayIsARow: c = c.T
  if finer > 1: c = mean(reshape(c, [high, finer, columns, finer, 3]), axis = [1, 3])
  else: c = reshape(c, [high, columns, 3])
  sqrt(clip(c, 0.0, 1.0))                             # a screen wants the root of the light (gamma 2, as in the book)

# ---- The scene of the post

proc scene*(index = 1.5; inside = 1): Scene =
  ## A ball of glass over a chequered floor, three balls behind it and one before.
  Scene(glass: Ball(x: 0.0, y: 1.1, z: 0.0, radius: 1.0), index: index, inside: inside,
    balls: @[Ball(x: -2.1, y: 0.8, z: 3.4, radius: 0.8, red: 0.12, green: 0.40, blue: 0.75),
             Ball(x: 0.3, y: 1.3, z: 5.2, radius: 1.3, red: 0.95, green: 0.70, blue: 0.12),
             Ball(x: 2.4, y: 0.6, z: 2.6, radius: 0.6, red: 0.15, green: 0.60, blue: 0.35),
             Ball(x: 1.5, y: 0.35, z: -1.3, radius: 0.35, red: 0.55, green: 0.25, blue: 0.60)],
    sun: [-0.48, 0.80, -0.36])

proc camera*(turn = 0.0; height = 1.6; away = 5.0; wide = 0.95): Camera =
  Camera(turn: turn, height: height, away: away, wide: wide)
