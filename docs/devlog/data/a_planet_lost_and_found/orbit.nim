## The orbit that fits the sightings of Ceres best, with nimarray: where a body on an ellipse is seen from the earth
## (`seenFrom`), and the least squares that moves the ellipse until it is seen where it was (`bestOrbit`).
##
## Lengths are in distances from the earth to the sun, times in days, angles in degrees. An orbit is six numbers: where the
## body is on the evening of 21 January 1801 (three), and how fast it moves (three, in units of the earth's speed). Many orbits are one array, a row each.
import nimarray
import sightings

const
  pi = 3.141592653589793
  gauss = 0.01720209895          ## the angle the earth moves in a day, in radians: Gauss's own constant
  light = 0.0057755183           ## the days that light takes from the sun to the earth
  middle* = 21.0                 ## the day the six numbers are for
  tilt = 23.47                   ## the angle of the earth's axis that Zach used: 23 degrees 28 minutes 12 seconds
  drift = 50.24 / 3600.0 / 365.25   ## how far the zero of all longitudes moves in a day

type Sky* = object
  ## Sightings: when, in which direction, and where the earth was.
  day*, long*, lat*: Array       ## one number for each sighting
  earth*, speed*: Array          ## a row of three for each sighting

proc sine(x: Array): Array {.raises: ArrayError.} = sin(x * (pi / 180.0))
proc cosine(x: Array): Array {.raises: ArrayError.} = cos(x * (pi / 180.0))
proc degrees(x: Array): Array {.raises: ArrayError.} = x * (180.0 / pi)

proc ecliptic*(right, up: Array): tuple[long, lat: Array] {.raises: ArrayError.} =
  ## From the angles a telescope measures, along the equator and up from it, to longitude and latitude, along
  ## the path of the sun and up from it.
  let t = asarray(tilt)
  let (x, y, z) = (cosine(up) * cosine(right), cosine(up) * sine(right), sine(up))
  result = (degrees(atan2(y * cosine(t) + z * sine(t), x)), degrees(asin(z * cosine(t) - y * sine(t))))

proc sky*(day, right, up, sun, far: Array): Sky {.raises: ArrayError.} =
  ## Sightings, from the angles measured and the place of the sun. The earth is where the sun is not.
  let still = (day - middle) * drift              # all longitudes counted from the zero of the same day
  let (long, lat) = ecliptic(right, up)
  let s = sun - still
  let nothing = zerosLike(day)
  result = Sky(day: day, long: long - still, lat: lat,
    earth: stack([-far * cosine(s), -far * sine(s), nothing], axis = 1),
    speed: gauss * stack([sine(s), -cosine(s), nothing], axis = 1))

proc sunAt*(day: Array): tuple[long, far: Array] {.raises: ArrayError.} =
  ## The longitude and distance of the sun on a day of 1801, from a modern formula, good to a hundredth of a degree.
  let t = (day - 13.36 / 360.0 + 2378861.0 - 2451545.0) / 36525.0
  let m = 357.52911 + 35999.05029 * t
  let c = (1.914602 - 0.004817 * t) * sine(m) + 0.019993 * sine(2.0 * m) + 0.000289 * sine(3.0 * m)
  let e = 0.016708634 - 0.000042037 * t
  result = ((280.46646 + 36000.76983 * t + c) % 360.0, (1.0 - e * e) / (1.0 + e * cosine(m + c)))

proc piazzi*(): Sky {.raises: ArrayError.} =
  ## The nineteen nights of January and February 1801.
  let p = printed()
  let parts = asarray([1.0, 1.0 / 60.0, 1.0 / 3600.0])
  sky(asarray(nights, dtFloat64) + p[_, 0 .. 2] ∙ parts / 24.0, p[_, 3 .. 5] ∙ parts, p[_, 6 .. 8] ∙ parts,
      p[_, 9 .. 11] ∙ parts, exp(p[_, 12] * 2.302585092994046))

proc skyOf*(day: Array): Sky {.raises: ArrayError.} =
  ## Days with an earth and no sighting: to ask where something will be.
  let (sun, far) = sunAt(day)
  sky(day, 0.0 * day, 0.0 * day, sun, far)

proc zach*(): Sky {.raises: ArrayError.} =
  ## The morning Ceres was seen again.
  let day = asarray([foundAt])
  let (sun, far) = sunAt(day)
  sky(day, asarray([foundRight]), asarray([foundUp]), sun, far)

# ---- where a body is, and where it is seen

proc size(v: Array): Array {.raises: ArrayError.} = sqrt(sum(v * v, axis = -1, keepdims = true))

proc along*(orbits, days: Array): Array {.raises: ArrayError.} =
  ## Where each body is, `days` after the middle day: an array of orbits by days by 3. `days` has a row for each orbit,
  ## or one row for all.
  let place = orbits[_, 0 .. 2]
  let speed = gauss * orbits[_, 3 .. 5]
  let r = size(place)
  let a = 1.0 / (2.0 / r - sum(speed * speed, axis = 1, keepdims = true) / (gauss * gauss))      # half the length of the ellipse
  let perDay = gauss / (a * sqrt(a))                                                              # Kepler's third law
  let c = 1.0 - r / a
  let s = sum(place * speed, axis = 1, keepdims = true) / (gauss * sqrt(a))
  let mean = perDay * days
  var e = mean                                     # Kepler's equation, by Newton's method
  for turn in 1 .. 8:
    e = e - (e - c * sin(e) + s * (1.0 - cos(e)) - mean) / (1.0 - c * cos(e) + s * sin(e))
  let f = 1.0 - a / r * (1.0 - cos(e))
  let g = days - (e - sin(e)) / perDay
  result = expandDims(f, 2) * expandDims(place, 1) + expandDims(g, 2) * expandDims(speed, 1)

proc seenFrom*(orbits: Array; sky: Sky): tuple[long, lat, far: Array] {.raises: ArrayError.} =
  ## The direction and the distance in which each orbit's body is seen: a row for each orbit, a column for each sighting. What
  ## is seen left the body some minutes ago, and the earth has moved since.
  let days = expandDims(sky.day - middle, 0)
  var line = along(orbits, days) - sky.earth
  for turn in 1 .. 2:
    let late = light * size(line)[_, _, 0]         # how long the light was on its way
    line = along(orbits, days - late) - sky.earth + expandDims(late, 2) * sky.speed
  let far = size(line)[_, _, 0]
  result = (degrees(atan2(line[_, _, 1], line[_, _, 0])), degrees(asin(line[_, _, 2] / far)), far)

# ---- the best of all orbits

type Rule* = enum
  squares      ## the sum of the squares of the misses is least: Legendre's rule, and Gauss's
  sizes        ## the sum of their sizes is least: the rule of Boscovich and Laplace

proc misses*(orbits: Array; sky: Sky; circle = false): Array {.raises: ArrayError.} =
  ## Seen minus computed, in seconds of arc: a row for each orbit, first all the longitudes and then all the latitudes. For
  ## a `circle`, two more that nobody saw: the speed has no part along the line to the sun, and it is the speed of a circle.
  let (long, lat, _) = seenFrom(orbits, sky)
  let across = (sky.long - long + 180.0) % 360.0 - 180.0
  result = 3600.0 * concat([across * cosine(sky.lat), sky.lat - lat], axis = 1)
  if circle:
    let (place, speed) = (orbits[_, 0 .. 2], orbits[_, 3 .. 5])
    let level = sum(place * speed, axis = 1, keepdims = true)
    let round = sum(speed * speed, axis = 1, keepdims = true) * size(place) - 1.0
    result = concat([result, 1e7 * level, 1e7 * round], axis = 1)

proc slopes*(orbit: Array; sky: Sky; circle = false): Array {.raises: ArrayError.} =
  ## How much each miss changes with each of the six numbers: a row for each miss, a column for each number. Twelve orbits
  ## beside this one, computed at once.
  let nudge = 1e-5 * eye(6)
  let m = misses(concat([orbit + nudge, orbit - nudge]), sky, circle)
  result = (m[0 .. 5, _] - m[6 .. 11, _]).T / 2e-5

proc missesOf*(orbit: Array; sky: Sky; circle = false): Array {.raises: ArrayError.} =
  ## The misses of one orbit.
  misses(expandDims(orbit, 0), sky, circle)[0, _]

proc guess*(sky: Sky; reach = 2.8): Array {.raises: ArrayError.} =
  ## Where to begin: a circle around the sun, `reach` times as far as the earth, through the first sighting and the last. The
  ## 2.8 is the empty place in the row of the planets that Bode had pointed at.
  let ends = asarray([0, sky.day.shape[0] - 1])
  let (long, lat) = (take(sky.long, ends), take(sky.lat, ends))
  let earth = take(sky.earth, ends, axis = 0)
  let look = stack([cosine(lat) * cosine(long), cosine(lat) * sine(long), sine(lat)], axis = 1)
  let b = sum(look * earth, axis = 1, keepdims = true)
  let place = earth + look * (sqrt(b * b - sum(earth * earth, axis = 1, keepdims = true) + reach * reach) - b)
  let half = place[0, _] + place[1, _]
  let pole = cross(place[0, _], place[1, _])
  let mid = reach * half / size(half)
  result = concat([mid, cross(pole / size(pole), mid) / (reach * sqrt(asarray(reach)))])

proc bestOrbit*(sky: Sky; start: Array; rule = squares; circle = false; turns = 12): Array {.raises: ArrayError.} =
  ## The orbit whose misses are least. A step pretends that the misses change along straight lines, goes where the sum of the
  ## squares is least, and looks again.
  result = start
  for turn in 1 .. (if rule == squares: turns else: 5 * turns):
    let m = missesOf(result, sky, circle)
    let table = slopes(result, sky, circle)
    var step: Array
    if rule == squares: step = pinv(table) ∙ m
    else:                                          # a square divided by its own root is a size
      let weight = 1.0 / sqrt(maximum(abs(m), 0.01))
      step = pinv(expandDims(weight, 1) * table) ∙ (weight * m)
    result = result - step
    if toFloat(max(abs(step))) < 1e-9: break

# ---- what an orbit says

proc elements*(orbit: Array): tuple[size, stretch, lean, knot, far: float] {.raises: ArrayError.} =
  ## The orbit in the astronomers' numbers: half its length, its eccentricity, its angle to the earth's orbit, the
  ## longitude where it rises through it, and that of the place farthest from the sun, counted along the orbit from there on.
  let (p, v) = (orbit[0 .. 2], orbit[3 .. 5])
  let r = size(p)
  let h = cross(p, v)
  let e = cross(v, h) - p / r
  let pole = h / size(h)
  let knot = atan2(h[0], -h[1])
  let up = stack([cos(knot), sin(knot), zerosLike(knot)])        # an arrow to where it rises
  let turned = atan2(sum(cross(up, -e) * pole), sum(up * -e))    # from there to the farthest place, along the orbit
  result = (toFloat((1.0 / (2.0 / r - sum(v * v)))[0]), toFloat(size(e)[0]), toFloat(degrees(acos(pole[2]))),
    toFloat(degrees(knot) % 360.0), toFloat(degrees(knot + turned) % 360.0))

proc sightOf*(orbit: Array; sky: Sky): tuple[long, lat, far: Array] {.raises: ArrayError.} =
  ## Where one orbit's body is seen, for each day of `sky`.
  let (long, lat, far) = seenFrom(expandDims(orbit, 0), sky)
  result = (long[0, _], lat[0, _], far[0, _])

proc fromElements*(size, stretch, lean, knot, far, mean, day: float): Array {.raises: ArrayError.} =
  ## The other way: the six numbers of an ellipse given as Gauss gave his. `mean` is its mean longitude on `day`.
  let near = far - 180.0
  let anomaly = asarray(mean - near) * (pi / 180.0)
  var e = anomaly
  for turn in 1 .. 20: e = e - (e - stretch * sin(e) - anomaly) / (1.0 - stretch * cos(e))
  let turned = asarray(near - knot)
  # two arrows in the plane of the orbit: to the place nearest to the sun, and a quarter turn on
  let (k, l) = (asarray(knot), asarray(lean))
  let up = stack([cosine(k), sine(k), zerosLike(k)])
  let on = stack([-sine(k) * cosine(l), cosine(k) * cosine(l), sine(l)])
  let first = cosine(turned) * up + sine(turned) * on
  let second = cosine(turned) * on - sine(turned) * up
  let short = sqrt(asarray(1.0 - stretch * stretch))
  let place = size * ((cos(e) - stretch) * first + short * sin(e) * second)
  let speed = (short * cos(e) * second - sin(e) * first) / (sqrt(asarray(size)) * (1.0 - stretch * cos(e)))
  let there = concat([place, speed])
  # from `day` to the middle day, along the ellipse
  let step = 0.01
  let moved = along(expandDims(there, 0), asarray([[middle - day, middle - day - step, middle - day + step]]))[0, _, _]
  result = concat([moved[0, _], (moved[2, _] - moved[1, _]) / (2.0 * step * gauss)])
