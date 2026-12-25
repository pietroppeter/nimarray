## Snow in the air: where every flake is, in arrays. One step moves them all, with gusts from Perlin's
## noise. app.nim draws them where this says; the post nimarray 0.1 explains it.
import nimarray

type Snow* = object
  x*, y*: Array             ## where each flake is, in points of the screen
  near*: Array              ## 1 is close to the eye: larger, faster, more solid; 0.3 is far
  own: Array                ## a number that makes each flake swing in its own time
  gusts: Array              ## the random slopes under the noise
  time: float               ## seconds

proc calmAir*(seed: int; backend = defaultBackend): Snow {.raises: ArrayError.} =
  ## No flakes yet, and the wind of a seed.
  let none = zeros(0, backend = backend)
  Snow(x: none, y: none, near: none, own: none, gusts: randomState(seed).uniform(-1.0, 1.0, @[256], backend), time: 0.0)

proc drop*(s: var Snow; x, y, near, own: float) {.raises: ArrayError.} =
  ## One more flake.
  proc longer(a: Array; one: float): Array {.raises: ArrayError.} = concat([a, asarray(@[one], backend = a.backend)])
  s.x = longer(s.x, x)
  s.y = longer(s.y, y)
  s.near = longer(s.near, near)
  s.own = longer(s.own, own)

proc noise(slopes, at: Array): Array {.raises: ArrayError.} =
  ## Perlin's noise along a line: a random slope at every whole number, and a smooth way from one to the next.
  let before = floor(at)
  let t = at - before
  let place = astype(before, dtInt32) % 256
  let ease = t * t * t * (t * (t * 6 - 15) + 10)
  (1 - ease) * slopes[place] * t + ease * slopes[(place + 1) % 256] * (t - 1)

proc swing(s: Snow): Array {.raises: ArrayError.} =
  ## Where each flake is in its own swing, an angle: a turn takes from 2.5 to 5 seconds.
  s.own * 6.28 + s.time * (1.25 + s.own * 1.25)

proc fall*(s: var Snow; seconds: float) {.raises: ArrayError.} =
  ## All the flakes, a moment later.
  s.time = s.time + seconds
  let gust = noise(s.gusts, s.y / 420 + s.time * 0.22)     # flakes at one height feel one wind
  let along = s.near * (gust * 170 + cos(s.swing) * 24)    # the wind, and a swing of its own
  s.x = s.x + along * seconds
  s.y = s.y + s.near * (62 + s.own * 16) * seconds         # down, at a speed that hardly changes

proc tilt*(s: Snow): Array {.raises: ArrayError.} =
  ## How far each flake leans, in degrees: into its swing.
  sin(s.swing) * 38

proc turned*(s: Snow): Array {.raises: ArrayError.} =
  ## How far each flake has turned: some one way, some the other.
  (s.own - 0.5) * s.time * 60

proc keep*(s: var Snow; still: seq[bool]) {.raises: ArrayError.} =
  ## Forgets the flakes that have landed.
  let mask = asarray(still, backend = s.x.backend)
  s.x = s.x[mask]
  s.y = s.y[mask]
  s.near = s.near[mask]
  s.own = s.own[mask]
