## The surveyor: a square sheet of heights, laid on a round plate, with hills made of waves, mountains to the north and a lake.
import narry

const
  tiles* = 72                ## the land is a square of tiles by tiles
  posts* = tiles + 1         ## and its corners are posts by posts

type Land* = object
  x*, y*, z*: Array          ## where each post stands; y goes north and z goes up
  water*: Array              ## the posts that stand in the lake

proc waves*(rng: RandomState; roughness: float): Array {.raises: ArrayError.} =
  ## Random hills: noise, with each wave made smaller the shorter it is.
  let noise = rng.standardNormal([posts, posts])
  let (down, across) = (fftfreq(posts) * float(posts), rfftfreq(posts) * float(posts))
  let pitch = sqrt(down[_, newaxis] ^ 2 + across[newaxis, _] ^ 2)
  let size = where(pitch == 0.0, 0.0, 1.0 / maximum(pitch, 1.0) ^ roughness)
  result = irfftn(rfftn(noise) * size, [0, 1], [posts, posts])
  result = result / std(result)

proc plate*(): (Array, Array) {.raises: ArrayError.} =
  ## The posts of a square sheet, pushed in so that its four edges lie on a circle.
  let side = linspace(-1.0, 1.0, posts)
  let (across, up) = (side[newaxis, _], side[_, newaxis])
  result = (across * sqrt(1.0 - up ^ 2 / 2.0), up * sqrt(1.0 - across ^ 2 / 2.0))

proc rise*(x: Array; low, high: float): Array {.raises: ArrayError.} =
  ## 0 below `low`, 1 above `high`, and a smooth step between them.
  let t = clip((x - low) / (high - low), 0.0, 1.0)
  t * t * (3.0 - 2.0 * t)

proc survey*(rng: RandomState): Land {.raises: ArrayError.} =
  let (x, y) = plate()
  let (hills, crags) = (waves(rng, 2.2), waves(rng, 2.0))
  let north = rise(y + 0.35 * x ^ 2 + 0.10 * hills, 0.28, 0.95)
  let ridges = maximum(1.0 - abs(crags) / 1.6, 0.0)
  let dip = exp(-((x - 0.30) ^ 2 + (y + 0.52) ^ 2) / 0.10)
  var z = 0.045 * hills + 0.62 * north * (0.35 + 0.65 * ridges) - 0.13 * dip
  # the lake fills the lowest tenth of the land
  let level = toFloat(sort(z.reshape([-1]))[posts * posts div 10])
  let water = z <= level
  z = maximum(z, level) - level
  result = Land(x: x, y: y, z: z, water: water)

proc steepness*(land: Land): Array {.raises: ArrayError.} =
  ## How much the land climbs around each post.
  let z = land.z
  var s = zeros([posts, posts])
  s[1 .. ^2, 1 .. ^2] = hypot(z[2 .. ^1, 1 .. ^2] - z[0 .. ^3, 1 .. ^2], z[1 .. ^2, 2 .. ^1] - z[1 .. ^2, 0 .. ^3]) * (float(tiles) / 4.0)
  s
