## What the globe does when nobody is looking: runs it and writes study.json, from which the post takes its numbers and draws its pictures.
##   nim r -d:release --path:src docs/devlog/data/what_happens_in_a_snow_globe/study.nim
import std/[algorithm, json, math, monotimes, os, times]
import narry except round
import water, heap, globe, hand
import first_globe as old

proc few(a: Array; digits = 4): JsonNode =
  result = newJArray()
  for v in toFloats(reshape(a, [-1])): result.add %round(v, digits)

let filled = block:
  var w = newWater()
  w.complete()
  w

proc made(many: int): Globe =
  var glass = usual()
  glass.many = many
  result = newGlobe(glass)
  result.water = filled

proc rest(g: var Globe; seconds: float) =
  for i in 1 .. int(seconds / step): g.move(asarray([0.0, -1.0, 0.0]))

proc high(x: Array): float =
  ## How high the snow is in the mean, from 0 at the lowest point of the ball to 1 at the highest.
  (toFloat(mean(x[1, _])) + 1.0) / 2.0

proc done(settled: Globe; what: Gesture; small: float; seconds: float): JsonNode =
  ## What a gesture does to the water and to the snow, step by step.
  var g = settled
  g.small = small
  var hand = upright()
  var (speeds, heights) = (newJArray(), newJArray())
  var top = 0.0
  for i in 0 ..< int(seconds / step):
    let t = float(i) * step
    let (pushed, turning) = if t < lasts[what]: moving(what, t) else: (zeros(3), zeros(3))
    let felt = hand.feels(pushed, turning, step)
    g.turn(felt.turning)
    g.move(felt.pull)
    let up = high(hand.held ∙ g.x)
    speeds.add %round(g.speed, 4)
    heights.add %round(up, 4)
    if t >= lasts[what]: top = max(top, up)
  %*{"speeds": speeds, "heights": heights, "top": round(top, 4)}

proc tilted(degrees: float): Array =
  let a = degToRad(degrees)
  asarray([-math.sin(a), -math.cos(a), 0.0])

let started = getMonoTime()
var settled = made(1600)
settled.rest(25.0)

var gestures = newJObject()
for what in Gesture:
  gestures[$what] = done(settled, what, unseen, 12.0)
  gestures[$what]["topWithoutEddies"] = done(settled, what, 0.0, 6.0)["top"]

# a heap on glass that is tilted, a little more each time; where the snow is, seen from the front, in the glass
var heaps = newJArray()
block:
  var g = settled
  heaps.add %*{"tilt": 0, "x": few(g.x[0, _], 3), "y": few(g.x[1, _], 3)}
  for degrees in [15.0, 45.0]:
    g = settled
    # tilted slowly, in two seconds, then left alone for ten
    for i in 1 .. int(12.0 / step): g.move(tilted(degrees * min(1.0, float(i) * step / 2.0)))
    heaps.add %*{"tilt": int(degrees), "x": few(g.x[0, _], 3), "y": few(g.x[1, _], 3)}

# the way of one flake: the first globe and this one, half a second after a shake, sixty pictures a second
var ways = newJObject()
block:
  let rng = randomState(5)
  var air = old.stillAir()
  for k in 0 .. 2: air.push(0.3 + 0.2 * float(k), 0.5, 0.25 - 0.2 * float(k), -0.2, 0.12)
  var snow = old.fresh(200, 0.008, 0.05, 0.16, 3)
  snow.y = full([200], 0.35)
  snow.x = rng.uniform(0.3, 0.7, [200])
  var xs, ys: seq[float]
  var jumps = newSeq[seq[float]](2)
  var (px, py, vx, vy) = (snow.x, snow.y, zeros(200), zeros(200))
  for i in 0 ..< 150:
    air.blow(1.0 / 60.0)
    snow.carry(air, 1.0 / 60.0, 1.0, rng)
    # its box is a little wider than its globe: both ways in radii of the globe
    let (nx, ny) = ((snow.x - px) * 60.0 / old.glass, (snow.y - py) * 60.0 / old.glass)
    if i > 1: jumps[0].add toFloat(mean(hypot(nx - vx, ny - vy)) / mean(hypot(nx, ny)))
    (px, py, vx, vy) = (snow.x, snow.y, nx, ny)
    xs.add round(toFloat(snow.x[7]) / old.glass, 4)
    ys.add round(toFloat(snow.y[7]) / old.glass, 4)
  ways["first"] = %*{"x": xs, "y": ys}
  var g = settled
  var hand = upright()
  for i in 0 ..< int((lasts[shake] + 0.5) / step):
    let t = float(i) * step
    let (pushed, turning) = if t < lasts[shake]: moving(shake, t) else: (zeros(3), zeros(3))
    let felt = hand.feels(pushed, turning, step)
    g.turn(felt.turning)
    g.move(felt.pull)
  # a flake that is in the middle of the storm
  let best = toInt(argmin(vectorNorm(g.x - asarray([0.0, 0.35, 0.0])[_, newaxis], axis = 0)))
  xs.setLen(0)
  ys.setLen(0)
  let free = g.x[1, _] > -0.4
  var (last, speed) = (g.x, zeros(shape(g.x)))
  # the screen shows the middle between two steps too
  for i in 0 ..< 75:
    g.move(tilted(0.0))
    for part in [0.5, 1.0]:
      let here = last + (g.x - last) * part
      xs.add round(toFloat(here[0, best]), 4)
      ys.add round(-toFloat(here[1, best]), 4)
    let now = (g.x - last) / step
    if i > 0:
      let among = astype(free, dtFloat64)
      # between two pictures of the same step nothing changes: half of the change of a step, in the mean
      jumps[1].add toFloat(sum(vectorNorm((now - speed)[0 .. 1, _], axis = 0) * among) / sum(vectorNorm(now[0 .. 1, _], axis = 0) * among)) / 2.0
    (last, speed) = (g.x, now)
  ways["this"] = %*{"x": xs, "y": ys}
  for k, name in ["first", "this"]:
    var all = jumps[k]
    all.sort()
    ways[name]["jump"] = %round(all[all.len div 2], 4)

let at = currentSourcePath().parentDir / "study.json"
writeFile(at, $(%*{"about": "What the globe did in study.nim, step by step: 30 steps a second, lengths in radii of the globe.",
  "gestures": gestures, "heaps": heaps, "ways": ways}) & "\n")
for what in Gesture:
  echo what, ": top ", gestures[$what]["top"], ", without eddies ", gestures[$what]["topWithoutEddies"]
echo "at rest ", high(settled.x), "; jumps ", ways["first"]["jump"], " ", ways["this"]["jump"], "; all ", (getMonoTime() - started).inSeconds, " s"
