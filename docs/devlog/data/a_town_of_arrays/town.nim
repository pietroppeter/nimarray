## The town: who does what, in order. Everything is drawn from one seed, and ends as one list of corners and one list of faces.
import narry
import land, paths, shapes

export land, paths, shapes

type
  Things* = object           ## copies of one shape, each with its place, its size and the way it looks
    at*: Array               ## [things, 3]
    size*, angle*: Array     ## [things]
  Mesh* = object
    corners*: Array          ## [corners, 3]
    faces*: Array            ## [faces, 4]: which corners
    paints*, turns*: Array   ## [faces]
    middle*: Array           ## [faces, 3]: the middle of the thing a face belongs to
    reach*: Array            ## [faces]: how far that thing goes from its middle
  Town* = object
    seed*: int
    land*: Land
    wish*: Array             ## how much people would like to live at each post, before anybody came
    church*: int             ## the post of the church; `homes` are the posts of the houses
    homes*: Array
    walks*: Walks
    trodden*: Array          ## 0 for fresh snow, 1 for a path
    nave*, houses*, trees*, lamps*: Things
    kinds*: seq[int]         ## which pattern each house has
    ground*: Mesh
    things*: Mesh

const
  houseSize = 0.062
  churchSize = 0.074

proc away(land: Land; post: int): Array {.raises: ArrayError.} =
  ## How far every post is from this one.
  let (x, y) = (land.x.reshape([-1]), land.y.reshape([-1]))
  hypot(land.x - x[post], land.y - y[post])

type Settled* = object
  wish*, homes*: Array
  church*: int

proc settle*(l: Land; rng: RandomState; families: int): Settled {.raises: ArrayError.} =
  ## The council: a place is good when it is flat, dry and near the middle. Families come one at a time, and nobody builds on a neighbour.
  let shore = soften(soften(soften(astype(l.water, dtFloat64))))
  let far = (l.x + 0.10) ^ 2 + (l.y + 0.05) ^ 2
  var wish = where(shore > 0.01, 0.0, exp(-6.0 * steepness(l)) * exp(-far / 0.16))
  wish = where(hypot(l.x, l.y) > 0.80, 0.0, wish)
  let church = toInt(argmax(wish * exp(-far / 0.02)))
  var free = where(away(l, church) < 0.21, 0.0, wish)
  var homes: seq[int] = @[]
  for family in 1 .. families:
    let total = sum(free)
    if toFloat(total) < 1e-6: break
    let post = rng.choice(posts * posts, p = (free / total).reshape([-1]))
    homes.add post
    free = where(away(l, post) < 0.125, 0.0, free)
  Settled(wish: wish, homes: asarray(homes), church: church)

proc levelled*(l: Land; s: Settled): Land {.raises: ArrayError.} =
  ## The digger: the land under each house becomes flat, at the height of its middle.
  let built = concat([asarray([s.church]), s.homes])
  let (x, y, z) = (take(l.x.reshape([-1]), built), take(l.y.reshape([-1]), built), take(l.z.reshape([-1]), built))
  let far = hypot(l.x[newaxis, _, _] - x[_, newaxis, newaxis], l.y[newaxis, _, _] - y[_, newaxis, newaxis])
  let wide = where(arange(built.size) == 0, 0.12, 0.055)[_, newaxis, newaxis]
  let mine = argmin(far - wide, 0).reshape([-1])        # the house each post is nearest to
  let much = 1.0 - rise(min(far - wide, 0), 0.0, 0.06)
  Land(x: l.x, y: l.y, z: l.z + much * (take(z, mine).reshape([posts, posts]) - l.z), water: l.water)

proc copies*(s: Shape; t: Things): Mesh {.raises: ArrayError.} =
  ## The builder: all the copies of a shape in one matrix product, a turn for each.
  let many = t.size.size
  var flat: seq[float] = @[]
  for c in s.corners:
    for v in c: flat.add v
  let corners = asarray(flat).reshape([-1, 3])
  let (c, s1, o, i) = (cos(t.angle), sin(t.angle), zeros(many), ones(many))
  let turn = stack([stack([c, s1, o], 1), stack([-s1, c, o], 1), stack([o, o, i], 1)], 1)     # [many, 3, 3]
  let placed = (corners[newaxis, _, _] * t.size[_, newaxis, newaxis]) ∙ turn + t.at[_, newaxis, _]
  var ids: seq[int] = @[]
  for f in s.faces:
    for v in f: ids.add v
  var (paints, turns) = (newSeq[int](), newSeq[int]())
  for p in s.paints: paints.add ord(p)
  for p in s.turns: turns.add p
  let nf = s.faces.len
  let faces = asarray(ids).reshape([1, nf, 4]) + (arange(many) * s.corners.len)[_, newaxis, newaxis]
  let whose = repeat(arange(many), nf)
  let wide = toFloat(max(hypot(corners[_, 0], corners[_, 1])))
  result = Mesh(corners: placed.reshape([-1, 3]), faces: faces.reshape([-1, 4]), paints: tile(asarray(paints), many), turns: tile(asarray(turns), many),
                middle: take(t.at, whose, 0), reach: take(t.size, whose) * wide)

proc joined*(parts: seq[Mesh]): Mesh {.raises: ArrayError.} =
  ## Several meshes as one: the faces of each count its corners from where they now start.
  var (c, f, p, t, m, r) = (newSeq[Array](), newSeq[Array](), newSeq[Array](), newSeq[Array](), newSeq[Array](), newSeq[Array]())
  var start = 0
  for q in parts:
    c.add q.corners
    f.add q.faces + start
    p.add q.paints
    t.add q.turns
    m.add q.middle
    r.add q.reach
    start = start + shape(q.corners)[0]
  Mesh(corners: concat(c, 0), faces: concat(f, 0), paints: concat(p, 0), turns: concat(t, 0), middle: concat(m, 0), reach: concat(r, 0))

proc groundMesh*(l: Land): Mesh {.raises: ArrayError.} =
  ## Every tile is a face with four posts, and a wall goes down from the edge of the plate.
  let id = arange(posts * posts).reshape([posts, posts])
  let sheet = stack([l.x, l.y, l.z], 2).reshape([-1, 3])
  let tops = stack([id[0 .. ^2, 0 .. ^2], id[0 .. ^2, 1 .. ^1], id[1 .. ^1, 1 .. ^1], id[1 .. ^1, 0 .. ^2]], 2).reshape([-1, 4])
  let rim = concat([id[0, _], id[1 .. ^1, ^1], flip(id[^1, 0 .. ^2]), flip(id[1 .. ^2, 0])])
  let foot = take(sheet, rim, 0) * asarray([0.94, 0.94, 0.0]) + asarray([0.0, 0.0, -0.17])
  let n = rim.size
  let (here, there) = (arange(n), roll(arange(n), -1))
  let walls = stack([posts * posts + here, posts * posts + there, take(rim, there), take(rim, here)], 1)
  let corners = concat([sheet, foot], 0)
  let faces = concat([tops, walls], 0)
  let count = shape(faces)[0]
  let middle = mean(take(corners, faces.reshape([-1]), 0).reshape([count, 4, 3]), 1)
  let paints = where(arange(count) < tiles * tiles, ord(Paint.snow), ord(Paint.earth))
  Mesh(corners: corners, faces: faces, paints: paints, turns: zeros(count, dtInt64), middle: middle, reach: zeros(count))

proc spot(l: Land; at: Array): Array {.raises: ArrayError.} =
  stack([take(l.x.reshape([-1]), at), take(l.y.reshape([-1]), at), take(l.z.reshape([-1]), at)], 1)

proc plant*(l: Land; s: Settled; trodden: Array; rng: RandomState; many: int): Things {.raises: ArrayError.} =
  ## The forester: firs like company, a slope, and nobody's doorstep.
  var taken = (away(l, s.church) < 0.19) or l.water or (hypot(l.x, l.y) > 0.95) or (l.z > 0.40) or (soften(trodden) > 0.03)
  for h in toInts(s.homes): taken = taken or (away(l, h) < 0.085)
  let company = exp(1.6 * waves(rng, 1.4)) * (0.15 + rise(steepness(l), 0.1, 0.9))
  let p = where(taken, 0.0, company).reshape([-1])
  let at = rng.choice(posts * posts, [many], replace = false, p = p / sum(p))
  let place = spot(l, at) + rng.uniform(-0.009, 0.009, [many, 3]) * asarray([1.0, 1.0, 0.0])
  Things(at: place, size: rng.uniform(0.055, 0.105, many), angle: rng.uniform(0.0, 6.28, many))

proc light*(l: Land; s: Settled; trodden: Array; many: int): Things {.raises: ArrayError.} =
  ## The lamplighter: a lamp beside the busiest place, then the next one that is not yet near a lamp.
  var busy = where(away(l, s.church) < 0.15, 0.0, trodden)
  for h in toInts(s.homes): busy = where(away(l, h) < 0.06, 0.0, busy)
  var at: seq[int] = @[]
  for k in 1 .. many:
    let post = toInt(argmax(busy))
    if toFloat(max(busy)) < 0.2: break
    at.add post
    busy = where(away(l, post) < 0.17, 0.0, busy)
  Things(at: spot(l, asarray(at)) + asarray([0.018, 0.018, 0.0]), size: full([at.len], 0.052), angle: zeros(at.len))

proc furnish*(kinds: seq[int]; nave, h, trees, lamps: Things): Mesh {.raises: ArrayError.} =
  ## Every thing at its place, as one mesh.
  var parts: seq[Mesh] = @[]
  let patterns = [house(plaster, tiled, 1), house(ochre, slate, 2), house(brick, slate, 1), house(timber, slate, 1), house(plaster, slate, 2)]
  for k in 0 ..< 5:
    let mine = asarray(kinds) == k
    if toInt(sum(mine)) == 0: continue
    parts.add copies(patterns[k], Things(at: h.at[nonzero(mine)[0], _], size: h.size[mine], angle: h.angle[mine]))
  parts.add copies(church(), nave)
  parts.add copies(fir(), trees)
  parts.add copies(lantern(), lamps)
  joined(parts)

proc buildTown*(seed: int; families = 24; firs = 190): Town {.raises: ArrayError.} =
  let rng = randomState(seed)
  let wild = survey(rng)
  let s = settle(wild, rng, families)
  let land = levelled(wild, s)
  var blocked = zeros([posts, posts], dtBool)
  for h in toInts(s.homes): blocked = blocked or (away(land, h) < 0.05)
  let walked = walks(land, blocked, s.church)
  let passed = tread(walked, s.homes)
  let trodden = clip(soften(where(passed > 0.0, minimum(1.0 + passed / 6.0, 2.0), 0.0)) * 1.7, 0.0, 1.0)
  # a house looks at where its path goes
  let many = s.homes.size
  var ahead = s.homes
  for k in 1 .. 5: ahead = take(walked.next, ahead)
  let way = spot(land, ahead) - spot(land, s.homes)
  let looks = atan2(way[_, 1], way[_, 0]) + 1.5707963267948966      # the door is to the south
  let houses = Things(at: spot(land, s.homes), size: houseSize * rng.uniform(0.88, 1.12, many), angle: looks)
  let kinds = toInts(rng.randint(0, 5, many))
  let nave = Things(at: spot(land, asarray([s.church])), size: asarray([churchSize]), angle: asarray([-0.45]))
  let trees = plant(land, s, trodden, rng, firs)
  let lamps = light(land, s, trodden, 16)
  Town(seed: seed, land: land, wish: s.wish, church: s.church, homes: s.homes, walks: walked, trodden: trodden, nave: nave, houses: houses,
       trees: trees, lamps: lamps, kinds: kinds, ground: groundMesh(land), things: furnish(kinds, nave, houses, trees, lamps))
