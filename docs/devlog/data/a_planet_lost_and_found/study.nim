## The questions the post asks of the orbit, each a small procedure: Gauss's own ellipse, the orbit with one wild sighting,
## the orbits of sightings that shook another way, and what the lean of the orbit is good for.
import nimarray
import orbit, sightings

proc gaussFourth*(): Array {.raises: ArrayError.} =
  ## The ellipse Gauss gave last in the *Monatliche Correspondenz* of December 1801, page 647, for noon of the last day of 1800, in Palermo.
  fromElements(size = toFloat(exp(asarray(0.4420527 * 2.302585092994046))), stretch = 0.0825017,
    lean = 10.0 + 36.0 / 60.0 + 57.0 / 3600.0, knot = 81.0 + 44.0 / 3600.0, far = 326.0 + 27.0 / 60.0 + 38.0 / 3600.0,
    mean = 77.0 + 36.0 / 60.0 + 34.0 / 3600.0, day = 0.0)

proc offBy*(orbit: Array): tuple[along, up: float] {.raises: ArrayError.} =
  ## How far the orbit's place on 7 December is from where Zach found it, in degrees: along the ecliptic, and up from it.
  let there = zach()
  let s = sightOf(orbit, there)
  result = (toFloat(((s.long - there.long + 180.0) % 360.0 - 180.0)[0]), toFloat((s.lat - there.lat)[0]))

proc withWild*(sky: Sky; seconds: float): Sky {.raises: ArrayError.} =
  ## The same sightings, the last one that much too far north.
  let last = asarray(arange(days) == days - 1, dtFloat64)
  result = sky
  result.lat = sky.lat + seconds / 3600.0 * last

proc shaken*(sky: Sky; best: Array; times: int): tuple[long, lat: seq[float]] {.raises: ArrayError.} =
  ## Where the body would have been looked for, had the errors fallen another way: `times` tables made from the best orbit and
  ## errors as large as Piazzi's, each fitted again.
  result = (newSeq[float](), newSeq[float]())
  let r = randomState(1801)
  let m = missesOf(best, sky)
  let noise = sqrt(sum(m * m) / float(2 * days - 6)) / 3600.0
  let s = sightOf(best, sky)
  let there = zach()
  for i in 1 .. times:
    var other = sky
    other.long = s.long + noise * r.standardNormal([days]) / cos(s.lat * (3.141592653589793 / 180.0))
    other.lat = s.lat + noise * r.standardNormal([days])
    let d = sightOf(bestOrbit(other, best, turns = 5), there)
    result.long.add toFloat(d.long[0] % 360.0)
    result.lat.add toFloat(d.lat[0])

proc leaning*(orbit: Array; by: float): Array {.raises: ArrayError.} =
  ## The same orbit, turned about the line where it crosses the earth's, `by` degrees.
  let knot = asarray(elements(orbit).knot * (3.141592653589793 / 180.0))
  let axis = stack([cos(knot), sin(knot), zerosLike(knot)])
  let angle = asarray(by * (3.141592653589793 / 180.0))
  let v = reshape(orbit, [2, 3])
  let turn = v * cos(angle) + cross(broadcastTo(axis, [2, 3]), v) * sin(angle) + outer(v ∙ axis, axis) * (1.0 - cos(angle))
  result = reshape(turn, [6])

proc unsure*(orbit: Array; sky: Sky; noise: float): float {.raises: ArrayError.} =
  ## How unsure the longitude of 7 December is, in degrees, for errors of `noise` seconds in each sighting. The slopes say how the
  ## orbit moves with each sighting, and how December moves with the orbit.
  let orbitFrom = pinv(slopes(orbit, sky), rtol = 1e-13)
  let nudge = 1e-5 * eye(6)
  let (long, _, _) = seenFrom(concat([orbit + nudge, orbit - nudge]), zach())
  let decemberFrom = (long[0 .. 5, 0] - long[6 .. 11, 0]) / 2e-5
  result = noise * toFloat(vectorNorm(decemberFrom ∙ orbitFrom))

proc withModernSun*(): Sky {.raises: ArrayError.} =
  ## Piazzi's nights again, with the place of the sun from a modern formula in place of the tables of 1801.
  let p = printed()
  let parts = asarray([1.0, 1.0 / 60.0, 1.0 / 3600.0])
  let day = asarray(nights, dtFloat64) + p[_, 0 .. 2] ∙ parts / 24.0
  let (sun, far) = sunAt(day)
  result = sky(day, p[_, 3 .. 5] ∙ parts, p[_, 6 .. 8] ∙ parts, sun, far)
