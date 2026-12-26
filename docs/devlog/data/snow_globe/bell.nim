## A snow crystal as a bell. Its ice becomes a few hundred tiles, each tied to its neighbours by a spring; `eigh` finds the ways such
## a net can swing, each with a pitch of its own. A hit at a tile starts them all, some more and some less.
import narry
import ../narry_0_1/flake

const
  rate* = 22050              ## samples in a second
  seconds* = 2.6
  heard* = 24                ## the tones that are played, from the lowest
  scale = 5200.0             ## hertz for a tile on springs of strength 1: our choice, so that crystals ring where bells do

type Bell* = object
  row*, col*: Array          ## the tiles, counted from the middle
  shapes*: Array             ## a column for each tone: how far each tile swings
  pitch*: Array              ## hertz

proc coarse(f: Flake; every: int): Array {.raises: ArrayError.} =
  ## Every third tile, ice where at least three of it and its six neighbours are.
  let ice = astype(f.water >= 1.0, dtFloat64)
  let filled = ice + around(ice)
  filled[0 .. ^1 | every, 0 .. ^1 | every] >= 3.0

proc bellOf*(f: Flake; every = 3): Bell {.raises: ArrayError.} =
  let ice = coarse(f, every)
  let at = nonzero(ice)
  let middle = shape(ice)[0] div 2
  let (row, col) = (at[0] - middle, at[1] - middle)
  let (dr, dc) = (row[_, newaxis] - row, col[_, newaxis] - col)
  # two tiles touch when they are one step apart in the hexagonal grid
  let tied = astype((abs(dr) + abs(dc) + abs(dr + dc)) == 2, dtFloat64)
  let net = eye(size(row)) * sum(tied, axis = 1) - tied
  let d = eigh(net)
  # a tone of pitch 0 is a loose piece that drifts: it makes no sound
  let still = toInt(sum(astype(d.eigenvalues < 1e-9, dtInt64)))
  Bell(row: row, col: col, shapes: d.eigenvectors[_, still ..< still + heard], pitch: scale * sqrt(d.eigenvalues[still ..< still + heard]))

proc fading(pitch: Array): Array {.raises: ArrayError.} = 1.1 + pitch / 700.0

proc hit*(b: Bell; tile: int): Array {.raises: ArrayError.} =
  ## The sound of the crystal hit at a tile, between -1 and 1.
  let t = (arange(int(float(rate) * seconds)) / float(rate))[_, newaxis]
  let waves = sin(2.0 * 3.141592653589793 * b.pitch * t) * exp(-fading(b.pitch) * t)
  let sound = matmul(waves, b.shapes[tile, _] ^ 2.0 / sqrt(b.pitch))
  sound / max(abs(sound)) * 0.8

proc swing*(b: Bell; tile: int; t, slower: float): Array {.raises: ArrayError.} =
  ## How far each tile is from its place, `t` seconds after the hit, drawn `slower` times slower than it moves.
  matmul(b.shapes, b.shapes[tile, _] * cos(2.0 * 3.141592653589793 * b.pitch / slower * t) * exp(-fading(b.pitch) * 0.6 * t))
