## Small floors drawn tile by tile, for the post How snow crystals grow: each tile is a shape with words in it, and
## `lean` says how the floor is seen. At 1 it is the floor of hexagons, each row half a tile to the right of the one
## above; at 0 it is the array, rows and columns of squares; between the two it is on its way. The page draws the
## floors with this when it is built, and app.nim moves them with the same procedures in the reader's browser.
## No colours here: classes, and docs/theme.nim has their rules (`.floor`).
import std/[math, strutils]
import nimarray
import hexgrid, reiter

type
  Tile* = object
    row*, col*: int        ## counted from the middle tile of the floor
    class*: string         ## what the tile is, for its colour
    words*: string         ## what is written in it
    ghost*: bool           ## a tile that is shown only when the floor is seen as the array

const squash = 1.0 - sqrt(3.0) / 2.0     ## how much lower a row of hexagons is than a row of squares

func d1(x: float): string = formatFloat(x, ffDecimal, 1)

func centre*(row, col: int; pitch, lean: float): tuple[x, y: float] =
  ## Where the middle of a tile is: the column, plus half a tile for every row when the rows lean.
  ((float(col) + lean * float(row) / 2.0) * pitch, float(row) * pitch * (1.0 - lean * squash))

func corners*(pitch, lean: float): string =
  ## The six corners of a tile around its middle. A square has six too: the middles of its top and bottom sides count.
  let half = pitch / 2.0 - 0.6
  let tip = half * (1.0 + lean * (2.0 / sqrt(3.0) - 1.0))        # the top and the bottom rise to a point
  let shoulder = half * (1.0 - lean * (1.0 - 1.0 / sqrt(3.0)))   # the corners at the sides come down
  for (x, y) in [(0.0, -tip), (half, -shoulder), (half, shoulder), (0.0, tip), (-half, shoulder), (-half, -shoulder)]:
    result.add d1(x) & "," & d1(y) & " "

func place*(row, col: int; pitch, lean: float): string =
  let (x, y) = centre(row, col, pitch, lean)
  "translate(" & d1(x) & " " & d1(y) & ")"

func tilesSvg*(tiles: openArray[Tile]; pitch, lean: float): string =
  ## The tiles of one floor, around its middle.
  let shape = corners(pitch, lean)
  for t in tiles:
    result.add "<g class=\"tile " & t.class & (if t.ghost: " tile-ghost" else: "") & "\" data-r=\"" & $t.row & "\" data-c=\"" & $t.col &
      "\" transform=\"" & place(t.row, t.col, pitch, lean) & "\"" & (if t.ghost: " opacity=\"" & d1(1.0 - lean) & "\"" else: "") &
      "><polygon points=\"" & shape & "\"/>" & (if t.words.len > 0: "<text y=\"3.5\" text-anchor=\"middle\">" & t.words & "</text>" else: "") & "</g>"

func floorSvg*(parts: openArray[(string, seq[Tile])]; pitch: float; edge: int; label: string; lean = 1.0; leans: openArray[float] = []): string =
  ## Floors one under the other, each with a title over it. Each has room for the array, which is the taller of the two views.
  ## With `leans`, each floor has a lean of its own and the drawing stays as it is (`still`): no button moves it.
  let tall = float(2 * edge + 1) * pitch + 30.0
  result = "<svg class=\"floor" & (if leans.len > 0: " still" else: "") & "\" viewBox=\"0 0 340 " & d1(float(parts.len) * tall) & "\" role=\"img\" aria-label=\"" & label &
    "\" data-pitch=\"" & d1(pitch) & "\">"
  for i, (title, tiles) in parts:
    let top = float(i) * tall
    if title.len > 0: result.add "<text class=\"floor-title\" x=\"170\" y=\"" & d1(top + 14) & "\" text-anchor=\"middle\">" & title & "</text>"
    result.add "<g transform=\"translate(170 " & d1(top + 22 + (tall - 30) / 2) & ")\">" & tilesSvg(tiles, pitch, if leans.len > 0: leans[i] else: lean) & "</g>"
  result.add "</svg>"

# ---- a tile and its six neighbours

func wrapped(x, edge: int): int =
  ## A row or a column that left the floor comes back on the other side, as `roll` does.
  let side = 2 * edge + 1
  ((x + edge) mod side + side) mod side - edge

func neighbourTiles*(edge, row, col: int): seq[Tile] =
  ## A whole floor, with the tile at (row, col) and its six neighbours marked. A tile says where it is in the array:
  ## its row and its column, counted from 0 as an array counts.
  const six = [(0, 1), (0, -1), (1, 0), (-1, 0), (1, -1), (-1, 1)]
  for r in -edge .. edge:
    for c in -edge .. edge:
      var class = "tile-air"
      if r == row and c == col: class = "tile-ice"
      for (dr, dc) in six:
        if wrapped(row + dr, edge) == r and wrapped(col + dc, edge) == c: class = "tile-near"
      result.add Tile(row: r, col: c, class: class, words: $(r + edge) & "," & $(c + edge))

# ---- a floor of Reiter's model, number by number

func amount(x: float): string =
  ## An amount of water, short enough for a tile: .40, and 1.0 from 1 on.
  if x >= 0.995: formatFloat(x, ffDecimal, 1) else: formatFloat(x, ffDecimal, 2)[1 .. ^1]

proc waterTiles*(r: Reiter): seq[Tile] {.raises: ArrayError.} =
  ## The tiles of a small floor of Reiter's model, each with its water: ice, the tiles that touch ice, and free air.
  ## The corners of the array, which are not part of the six-sided floor, are ghosts.
  let side = 2 * r.edge + 1
  let water = toFloats(r.water.reshape([-1]))
  let frozen = r.ice
  let touching = toInts(astype(neighbours(frozen) > 0, dtInt64).reshape([-1]))
  let far = toInts(r.far.reshape([-1]))
  for i in 0 ..< side * side:
    let class = if water[i] >= 1.0: "tile-ice" elif touching[i] > 0: "tile-near" else: "tile-air"
    if far[i] <= r.edge: result.add Tile(row: i div side - r.edge, col: i mod side - r.edge, class: class, words: amount(water[i]))
    else: result.add Tile(row: i div side - r.edge, col: i mod side - r.edge, class: "tile-air", ghost: true)

proc after*(steps: int; sigma = 0.0; seed = 1; edge = 4; beta = 0.6; gamma = 0.001): Reiter {.raises: ArrayError.} =
  ## A small floor of Reiter's model after some steps.
  result = reiter(beta, gamma, edge = edge, sigma = sigma, seed = seed)
  for i in 1 .. steps: result.grow()
