## The ray tracer of the post *Rays through a glass ball* as most people would write it: a loop for each ray, a vector of
## three fields, and no array library. It is what the post checks narry against, and times it against.
import std/math
from tracer import Ball, Scene, Camera

type
  Vec* = object
    x*, y*, z*: float

const never = 1e6
const tiny = 1e-3

func vec(x, y, z: float): Vec {.inline.} = Vec(x: x, y: y, z: z)
func `+`(a, b: Vec): Vec {.inline.} = Vec(x: a.x + b.x, y: a.y + b.y, z: a.z + b.z)
func `-`(a, b: Vec): Vec {.inline.} = Vec(x: a.x - b.x, y: a.y - b.y, z: a.z - b.z)
func `*`(k: float; a: Vec): Vec {.inline.} = Vec(x: k * a.x, y: k * a.y, z: k * a.z)
func dot(a, b: Vec): float {.inline.} = a.x * b.x + a.y * b.y + a.z * b.z
func unit(a: Vec): Vec {.inline.} = (1.0 / sqrt(dot(a, a))) * a
func centre(b: Ball): Vec {.inline.} = vec(b.x, b.y, b.z)

func distance(start, way: Vec; ball: Ball): float {.inline.} =
  let to = centre(ball) - start
  let along = dot(to, way)
  let miss = to - along * way
  let half = ball.radius * ball.radius - dot(miss, miss)
  if half <= 0.0: return never
  let near = along - sqrt(half)
  if near > tiny: near else: never

func shadow(point: Vec; scene: Scene): float {.inline.} =
  let sun = vec(scene.sun[0], scene.sun[1], scene.sun[2])
  for ball in scene.balls:
    if distance(point, sun, ball) < never: return 0.0      # one ball is enough: the others are not asked
  if distance(point, sun, scene.glass) < never: 0.55 else: 1.0

func sky(way: Vec; scene: Scene): Vec {.inline.} =
  let up = sqrt(clamp(way.y, 0.0, 1.0))
  var glow = max(dot(way, vec(scene.sun[0], scene.sun[1], scene.sun[2])), 0.0)
  for k in 1 .. 8: glow = glow * glow
  (1.0 - up) * vec(0.86, 0.90, 0.95) + up * vec(0.18, 0.38, 0.72) + glow * vec(1.0, 0.9, 0.7)

func colour(start, way: Vec; scene: Scene): Vec =
  var far = never
  if way.y < -1e-4:
    far = -start.y / way.y
    if not (far > tiny): far = never
  var hit = -1
  for k in 0 ..< scene.balls.len:
    let there = distance(start, way, scene.balls[k])
    if there < far:
      far = there
      hit = k
  if far >= never: return sky(way, scene)
  let point = start + far * way
  var paint, normal: Vec
  if hit < 0:
    let odd = (int(floor(point.x)) + int(floor(point.z))) and 1
    paint = if odd == 0: vec(0.80, 0.25, 0.20) else: vec(0.93, 0.86, 0.66)
    normal = vec(0.0, 1.0, 0.0)
  else:
    let b = scene.balls[hit]
    paint = vec(b.red, b.green, b.blue)
    normal = (1.0 / b.radius) * (point - centre(b))
  let facing = max(dot(normal, vec(scene.sun[0], scene.sun[1], scene.sun[2])), 0.0)
  var light = 0.35
  if facing > 0.0: light += 0.75 * facing * shadow(point + tiny * normal, scene)
  let haze = exp(-0.035 * sqrt(dot(point, point)))
  (haze * light) * paint + (1.0 - haze) * vec(0.86, 0.90, 0.95)

func traced*(start, way: Vec; scene: Scene): Vec =
  ## The colour of one ray.
  let far = distance(start, way, scene.glass)
  if far >= never: return colour(start, way, scene)
  for ball in scene.balls:
    if distance(start, way, ball) <= far: return colour(start, way, scene)
  let c = centre(scene.glass)
  let r = scene.glass.radius
  let index = scene.index
  var point = start + far * way
  var normal = (1.0 / r) * (point - c)
  let cosOut = -dot(way, normal)
  let cosIn = sqrt(1.0 - (1.0 - cosOut * cosOut) / (index * index))
  let across = (cosOut - index * cosIn) / (cosOut + index * cosIn)
  let upright = (index * cosOut - cosIn) / (index * cosOut + cosIn)
  let share = (across * across + upright * upright) / 2.0
  result = share * colour(point, way + (2.0 * cosOut) * normal, scene)
  var left = 1.0 - share
  var inner = (1.0 / index) * way + (cosOut / index - cosIn) * normal
  for bounce in 0 .. scene.inside:
    point = point + (2.0 * r * cosIn) * inner
    normal = (1.0 / r) * (point - c)
    let leaves = if bounce < scene.inside: left * (1.0 - share) else: left
    result = result + leaves * colour(point, index * inner + (cosOut - index * cosIn) * normal, scene)
    inner = inner - (2.0 * cosIn) * normal
    left = left * share

proc plainPicture*(camera: Camera; scene: Scene; rows, columns: int; first = 0; last = -1): seq[float] =
  ## The picture, three numbers for each pixel, row by row. `first` and `last` are rows, for a thread that does a part.
  let stop = if last < 0: rows else: last
  result = newSeq[float]((stop - first) * columns * 3)
  let origin: Vec = vec(scene.glass.x + camera.away * sin(camera.turn), camera.height, scene.glass.z - camera.away * cos(camera.turn))
  let ahead: Vec = unit(centre(scene.glass) - origin)
  let right: Vec = unit(Vec(x: ahead.z, y: 0.0, z: -ahead.x))
  let up = Vec(x: ahead.y * right.z, y: ahead.z * right.x - ahead.x * right.z, z: -(ahead.y * right.x))
  let step = camera.wide / float(columns)
  var at = 0
  for i in first ..< stop:
    let y = (float(rows) / 2.0 - 0.5 - float(i)) * step
    for j in 0 ..< columns:
      let x = (float(j) + (0.5 - float(columns) / 2.0)) * step
      let way: Vec = unit(ahead + x * right + y * up)
      let c: Vec = traced(origin, way, scene)
      result[at] = sqrt(clamp(c.x, 0.0, 1.0))
      result[at + 1] = sqrt(clamp(c.y, 0.0, 1.0))
      result[at + 2] = sqrt(clamp(c.z, 0.0, 1.0))
      at += 3
