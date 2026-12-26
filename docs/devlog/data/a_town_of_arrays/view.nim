## The painter: the light of the hour on every face, and the eye that turns around the town. `lit` is asked when the hour or the snow changes,
## `seen` whenever the reader turns the town.
import std/math
import narry except round
import town

type
  Palette* = object
    paints*: Array           ## [paints, 3]: a colour for each `Paint`, from the look of the site
    glow*, mark*: Array      ## [3]: the light of a lamp, and what the second figure paints on the land
    hours*: Array            ## [rows]: the hours the next four are given at
    high*, low*: Array       ## [rows, 3]: the sky above, and near the ground
    dim*, bright*: Array     ## [rows, 3]: the light from everywhere, and the light of the sun or the moon
  Scene* = object            ## what does not change while the town turns
    mesh*: Mesh
    normals*: Array          ## [faces, 3]
    centres*: Array          ## [faces, 3]
    grounds*: int            ## the first faces are the ground
    lots*: Array             ## [faces]: a number between 0 and 1 for each face, that decides who is at home
  Picture* = object
    points*: Array           ## [faces, 4, 2]: where the corners are on the paper
    order*: Array            ## which faces are seen, the far ones first

const
  townHours* = [12.0, 15.0, 16.4, 17.2, 18.5, 21.0]   ## the hours the colours of the sky are given at
  paperWide* = 720.0
  paperHigh* = 560.0

proc rgb*(list: string): Array {.raises: ArrayError.} =
  ## A list of colours, as a page writes them, as a table with a row of red, green and blue for each.
  var v: seq[float] = @[]
  var digit = 0
  for c in list:
    var x = -1
    if c >= '0' and c <= '9': x = ord(c) - ord('0')
    elif c >= 'a' and c <= 'f': x = ord(c) - ord('a') + 10
    elif c >= 'A' and c <= 'F': x = ord(c) - ord('A') + 10
    if x < 0: continue
    if digit mod 2 == 0: v.add float(x) * 16.0
    else: v[v.len - 1] = v[v.len - 1] + float(x)
    inc digit
  (asarray(v) / 255.0).reshape([-1, 3])

proc paletteOf*(paints, glow, mark, high, low, dim, bright: string): Palette {.raises: ArrayError.} =
  Palette(paints: rgb(paints), glow: rgb(glow)[0, _], mark: rgb(mark)[0, _], hours: asarray(townHours),
          high: rgb(high), low: rgb(low), dim: rgb(dim), bright: rgb(bright))

proc sceneOf*(t: Town): Scene {.raises: ArrayError.} =
  let mesh = joined(@[t.ground, t.things])
  let count = shape(mesh.faces)[0]
  let c = take(mesh.corners, mesh.faces.reshape([-1]), 0).reshape([count, 4, 3])
  let across = c[_, 2, _] - c[_, 0, _]
  let up = c[_, 3, _] - c[_, 1, _]
  let n = cross(across, up)
  let long = maximum(vectorNorm(n, 1, keepdims = true), 1e-12)
  Scene(mesh: mesh, normals: n / long, centres: mean(c, 1), grounds: shape(t.ground.faces)[0], lots: randomState(t.seed).randomSample(count))

proc between*(p: Palette; colours: Array; hour: float): Array {.raises: ArrayError.} =
  ## The colour of an hour: a mix of the two rows it falls between.
  let k = max(1, min(toInt(searchsorted(p.hours, hour)), p.hours.size - 1))
  let part = (hour - toFloat(p.hours[k - 1])) / toFloat(p.hours[k] - p.hours[k - 1])
  let w = max(0.0, min(1.0, part))
  colours[k - 1, _] * (1.0 - w) + colours[k, _] * w

proc lantern*(hour: float): float = max(0.0, min(1.0, (hour - 16.2) / 1.0))      ## 0 by day, 1 when the lamps are lit

proc sunAt*(hour: float): array[3, float] =
  ## Where the light comes from: a low winter sun that goes to the west, then a moon in the south-east.
  let (turn, high) =
    if hour < 17.0: (degToRad(-100.0 - 15.0 * (hour - 12.0)), degToRad(27.0 - 1.05 * (hour - 12.0) ^ 2 + 2.0))
    else: (degToRad(-35.0), degToRad(38.0))
  [cos(turn) * cos(high), sin(turn) * cos(high), sin(high)]

proc shade*(top, z: Array; sun: array[3, float]): Array {.raises: ArrayError.} =
  ## How much of the sun is hidden from each post: walk towards the sun, and look for something higher than the ray.
  const far = 44
  let wide = zeros([posts + 2 * far, posts + 2 * far])
  wide[far .. far + posts - 1, far .. far + posts - 1] = top
  let flat = max(1e-6, hypot(sun[0], sun[1]))
  let (east, north, climb) = (sun[0] / flat, sun[1] / flat, sun[2] / flat)
  result = zeros([posts, posts])
  for k in 1 .. far:
    let (r, c) = (int(math.round(north * float(k))), int(math.round(east * float(k))))
    let there = wide[far + r .. far + r + posts - 1, far + c .. far + c + posts - 1]
    let ray = z + float(k) * 2.0 / float(tiles) * climb
    result = maximum(result, clip((there - ray) / 0.02, 0.0, 1.0))
  result = soften(result)

proc corner*(a: Array): Array {.raises: ArrayError.} =
  ## The mean of the four posts of each tile, as one row.
  (0.25 * (a[0 .. ^2, 0 .. ^2] + a[0 .. ^2, 1 .. ^1] + a[1 .. ^1, 0 .. ^2] + a[1 .. ^1, 1 .. ^1])).reshape([-1])

proc glowing*(at, sources: Array; strength: Array): Array {.raises: ArrayError.} =
  ## The light of all the lamps at each place: every place beside every lamp, one over the square of how far they are, added up.
  let apart = at[_, newaxis, _] - sources[newaxis, _, _]
  sum(strength / (sum(apart ^ 2, 2) + 0.0012), 1)

proc colour(p: Palette; which: Paint): Array {.raises: ArrayError.} = p.paints[newaxis, ord(which), _]

proc lit*(t: Town; s: Scene; p: Palette; hour, snowing: float): Array {.raises: ArrayError.} =
  ## The colour of every face, [faces, 3].
  let l = t.land
  let count = shape(s.normals)[0]
  let (sun, night) = (sunAt(hour), lantern(hour))
  # what stands on the land throws a shadow too
  var top = l.z
  let (x, y) = (l.x[newaxis, _, _], l.y[newaxis, _, _])
  let h = t.houses
  let near = hypot(x - h.at[_, 0][_, newaxis, newaxis], y - h.at[_, 1][_, newaxis, newaxis])
  top = maximum(top, l.z + max(1.25 * h.size[_, newaxis, newaxis] * clip((h.size[_, newaxis, newaxis] * 0.75 - near) / 0.012, 0.0, 1.0), 0))
  let f = t.trees
  let trees = hypot(x - f.at[_, 0][_, newaxis, newaxis], y - f.at[_, 1][_, newaxis, newaxis])
  top = maximum(top, l.z + max(clip(1.4 * f.size[_, newaxis, newaxis] - 3.5 * trees, 0.0, 1.0), 0))
  let c = t.nave
  let toChurch = hypot(l.x - c.at[0, 0], l.y - c.at[0, 1])
  top = maximum(top, l.z + 2.0 * c.size[0] * clip((0.95 * c.size[0] - toChurch) / 0.012, 0.0, 1.0))
  let hidden = zeros(count)
  hidden[0 ..< tiles * tiles] = corner(shade(top, l.z, sun))

  # paint: what a face is made of, then snow on whatever looks up
  let up = s.normals[_, 2]
  var paint = take(p.paints, s.mesh.paints, 0)
  let ground = arange(count) < tiles * tiles
  let height = s.centres[_, 2]
  let bare = zeros(count)
  bare[0 ..< tiles * tiles] = 1.0 - rise(up[0 ..< tiles * tiles] - 0.35 * (height[0 ..< tiles * tiles] - 0.25), 0.62, 0.80)
  let (worn, wet) = (zeros(count), zeros(count))
  worn[0 ..< tiles * tiles] = corner(t.trodden)
  wet[0 ..< tiles * tiles] = rise(corner(astype(l.water, dtFloat64)), 0.4, 0.9)
  let land = p.colour(grass) * (1.0 - bare[_, newaxis]) + p.colour(rock) * bare[_, newaxis]
  paint = where(ground[_, newaxis], land, paint)
  let amount = snowing * 1.55 + (if snowing > 0.0: 0.9 else: 0.0) * height
  var cover = clip(amount - 1.55 * (1.0 - up), 0.0, 1.0)
  let glass = (s.mesh.paints == ord(window)) or (s.mesh.paints == ord(lamp)) or (s.mesh.paints == ord(earth))
  cover = where(glass, 0.0, where(s.mesh.paints == ord(needles), 0.62 * cover, cover))[_, newaxis]
  paint = paint * (1.0 - cover) + p.colour(snow) * cover
  let walked = (0.75 * worn)[_, newaxis]
  paint = paint * (1.0 - walked) + p.colour(path) * walked
  let lake = p.colour(water) * (1.0 - snowing) + p.colour(ice) * snowing
  paint = paint * (1.0 - wet[_, newaxis]) + lake * wet[_, newaxis]

  # light: from everywhere, from the sun or the moon, and from the lamps
  let facing = maximum(s.normals ∙ asarray(sun), 0.0) * (1.0 - 0.85 * hidden)
  let around = 0.72 + 0.28 * up
  var light = p.between(p.dim, hour) * around[_, newaxis] + p.between(p.bright, hour) * facing[_, newaxis]
  if night > 0.0:
    let front = t.houses.at + stack([sin(h.angle), -cos(h.angle), full([h.size.size], 0.4)], 1) * (0.9 * h.size[_, newaxis])
    let sources = concat([t.lamps.at + asarray([0.0, 0.0, 0.05]), front], 0)
    let strength = concat([0.0011 * astype(t.lamps.size > 0.0, dtFloat64), 0.0006 * astype(h.size > 0.0, dtFloat64)])
    let glow = minimum(glowing(s.centres, sources, strength), 0.85) * where(ground, 1.0, 0.55)
    light = light + night * glow[_, newaxis] * p.glow
  result = paint * light
  let home = (s.mesh.paints == ord(lamp)) or ((s.mesh.paints == ord(window)) and (s.lots < 0.72))
  result = where(home[_, newaxis], result * (1.0 - night) + p.glow * night * where(s.mesh.paints == ord(lamp), 1.15, 0.98)[_, newaxis], result)
  result = clip(result, 0.0, 1.0)

proc eye*(turned, tilt: float): Array {.raises: ArrayError.} =
  ## Two turns as one table: around the town, then down towards it.
  let (c, s) = (cos(turned), sin(turned))
  let (ct, st) = (cos(tilt), sin(tilt))
  # columns: right on the paper, up on the paper, towards the reader
  asarray([[c, -s, 0.0], [s, c, 0.0], [0.0, 0.0, 1.0]]).T ∙ asarray([[1.0, 0.0, 0.0], [0.0, st, -ct], [0.0, ct, st]])

proc seen*(s: Scene; turned: float; tilt = 0.52): Picture {.raises: ArrayError.} =
  ## Where every corner falls on the paper, and in which order to paint.
  const far = 5.2
  let table = eye(turned, tilt)
  let turnedAll = s.mesh.corners ∙ table
  let scale = 318.0 * far / (far - turnedAll[_, 2])
  let paper = stack([paperWide / 2.0 + turnedAll[_, 0] * scale, 0.57 * paperHigh - turnedAll[_, 1] * scale], 1)
  let count = shape(s.mesh.faces)[0]
  let points = take(paper, s.mesh.faces.reshape([-1]), 0).reshape([count, 4, 2])
  let (a, b) = (points[_, 2, _] - points[_, 0, _], points[_, 3, _] - points[_, 1, _])
  let facing = a[_, 0] * b[_, 1] - a[_, 1] * b[_, 0] < 0.0          # its corners go against the clock: we see its front
  # a thing is as near as the nearest point of its foot, so the tiles it stands on come before it
  let near = s.mesh.middle ∙ table[_, 2] + s.mesh.reach + where(s.mesh.reach > 0.0, 0.035, 0.0) + 1e-5 * astype(s.mesh.turns, dtFloat64)
  let order = argsort(near)
  Picture(points: points, order: order[facing[order]])

proc marked*(colours, much: Array; p: Palette): Array {.raises: ArrayError.} =
  ## The same colours, with a number for each post (0 to 1) painted over the land.
  let w = (0.85 * corner(much))[_, newaxis]
  result = copy(colours)
  result[0 ..< tiles * tiles, _] = colours[0 ..< tiles * tiles, _] * (1.0 - w) + p.mark * w
