## Draws the drums as SVG: their triangles, the points of a small grid, and how they move. No colours here: classes, and
## docs/theme.nim has their rules (`.drum`).
import std/[strutils, math]
import nimarray
import drums, carry

const wide* = 340.0       ## the width of a drawing, about a phone's

type
  Placed* = object
    ## A drum and its place in a drawing.
    drum*: Drum
    x*, y*, unit*: float
  Stage* = object
    ## Drums side by side at one scale, in rows.
    drums*: seq[Placed]
    cell*, tall*: float      ## the width of a column, the height of a row (words included)
    columns*: int

func d1*(x: float): string = formatFloat(x, ffDecimal, 1)
func d2(x: float): string = formatFloat(x, ffDecimal, 2)

func flat(grid: Grid; i, j: float): (float, float) =
  if grid == squares: (i, -j) else: (i + j / 2, -j * sqrt(3.0) / 2)

func at*(p: Placed; i, j: float): (float, float) =
  ## Where a place of the grid is in the drawing.
  let (x, y) = flat(p.drum.grid, i, j)
  (p.x + x * p.unit, p.y + y * p.unit)

func box(d: Drum): array[4, float] =
  result = [1e9, 1e9, -1e9, -1e9]
  for t in d.triangles:
    for c in t:
      let (x, y) = flat(d.grid, float(c.i), float(c.j))
      result = [min(result[0], x), min(result[1], y), max(result[2], x), max(result[3], y)]

func stage*(drums: openArray[Drum]; columns: int; words = 20.0): Stage =
  result = Stage(cell: wide / float(columns), columns: columns)
  var (w, h) = (0.0, 0.0)
  for d in drums:
    let b = d.box
    w = max(w, b[2] - b[0])
    h = max(h, b[3] - b[1])
  let unit = (result.cell - 10) / w
  result.tall = h * unit + words + 6
  for k, d in drums:
    let b = d.box
    let left = float(k mod columns) * result.cell + (result.cell - (b[2] - b[0]) * unit) / 2
    let top = float(k div columns) * result.tall + words + (h - (b[3] - b[1])) * unit / 2
    result.drums.add Placed(drum: d, x: left - b[0] * unit, y: top - b[1] * unit, unit: unit)

func outline*(p: Placed): string =
  ## The edge of the drum as one closed path: its walls, put end to end.
  var left = p.drum.walls
  var here = left[0][1]
  var path = @[left[0][0], here]
  left.delete 0
  while left.len > 0:
    var k = 0
    while k < left.len and left[k][0] != here and left[k][1] != here: inc k
    if k == left.len: break
    here = if left[k][0] == here: left[k][1] else: left[k][0]
    path.add here
    left.delete k
  for k, c in path:
    let (x, y) = p.at(float(c.i), float(c.j))
    result.add (if k == 0: "M" else: "L") & d1(x) & " " & d1(y)
  result.add "Z"

func edge*(p: Placed): string = "<path class=\"drum-edge\" d=\"" & p.outline & "\"/>"
func skin*(p: Placed): string = "<path class=\"drum-skin\" d=\"" & p.outline & "\"/>"

func label*(x, y: float; words: string; class = "drum-name"): string =
  "<text class=\"" & class & "\" x=\"" & d1(x) & "\" y=\"" & d1(y) & "\" text-anchor=\"middle\">" & words & "</text>"

func title*(s: Stage; k: int; words: string): string =
  label((float(k mod s.columns) + 0.5) * s.cell, float(k div s.columns) * s.tall + 12, words)

func whole*(s: Stage; inside, says: string; more = 0.0): string =
  let rows = (s.drums.len + s.columns - 1) div s.columns
  "<svg class=\"drum\" viewBox=\"0 0 340 " & d1(float(rows) * s.tall + more) & "\" role=\"img\" aria-label=\"" & says & "\">" & inside & "</svg>"

func folds(p: Placed): string =
  ## The sides along which the paper was folded: the triangles' sides that are not the edge.
  for t in p.drum.triangles:
    let (a, b, c) = (p.at(float(t[0].i), float(t[0].j)), p.at(float(t[1].i), float(t[1].j)), p.at(float(t[2].i), float(t[2].j)))
    result.add "M" & d1(a[0]) & " " & d1(a[1]) & "L" & d1(b[0]) & " " & d1(b[1]) & "L" & d1(c[0]) & " " & d1(c[1]) & "Z"
  result = "<path class=\"drum-fold\" d=\"" & result & "\"/>"

func middle(p: Placed; t: array[3, Spot]): (float, float) =
  p.at(float(t[0].i + t[1].i + t[2].i) / 3, float(t[0].j + t[1].j + t[2].j) / 3)

func triangles*(a, b: Drum; names: openArray[string]; numbers = true): string =
  ## Two drums and the triangles they are folded from, each with its number.
  let s = stage([a, b], 2)
  for k, p in s.drums:
    result.add s.title(k, names[k]) & p.skin & p.folds & p.edge
    if numbers:
      for n, t in p.drum.triangles:
        let (x, y) = p.middle(t)
        result.add label(x, y + 4, $(n + 1), "drum-number")
  result = s.whole(result, names[0] & " and " & names[1] & ", made of triangles")

func folding*(d: Drum): string =
  ## How a drum is folded: its first triangle with a letter for each side, then a picture for each fold, with the new triangle in colour
  ## and the side it was folded over drawn thick, and last the drum.
  let s = stage([d, d, d, d, d, d, d, d, d], 3)
  # the first triangle, large, and its sides
  let (corners, size) = ([(26.0, s.tall - 24), (26.0 + s.tall - 58, s.tall - 24), (26.0, 34.0)], (s.tall - 58) / 2)
  result = s.title(0, "The triangle") & "<path class=\"drum-edge\" d=\"M" & d1(corners[0][0]) & " " & d1(corners[0][1]) & "L" & d1(corners[1][0]) & " " &
    d1(corners[1][1]) & "L" & d1(corners[2][0]) & " " & d1(corners[2][1]) & "Z\"/>" &
    label(26 + size + 9, s.tall - 24 - size - 4, "a", "drum-number") & label(15, s.tall - 20 - size, "b", "drum-number") &
    label(26 + size, s.tall - 8, "c", "drum-number")
  # the order in which `unfold` finds the triangles
  var found = @[(copy: 0, parent: 0, side: -1)]
  var there = @[0]
  var k = 0
  while k < there.len:
    for side in 0 .. 2:
      let next = d.folds.other(side, there[k])
      if next notin there:
        found.add (copy: next, parent: there[k], side: side)
        there.add next
    inc k
  for n in 0 .. found.len:
    let p = s.drums[n + 1]
    if n == found.len:
      result.add s.title(n + 1, "Drum A") & p.skin & p.folds & p.edge
      break
    result.add s.title(n + 1, if n == 0: "Start: 1" else: $(found[n].parent + 1) & " over " & "abc"[found[n].side] & ": " & $(found[n].copy + 1))
    for m in 0 .. n:
      let t = d.triangles[found[m].copy]
      var path = ""
      for c, corner in t:
        let (x, y) = p.at(float(corner.i), float(corner.j))
        path.add (if c == 0: "M" else: "L") & d1(x) & " " & d1(y)
      result.add "<path class=\"" & (if m == n: "drum-new" else: "drum-old") & "\" d=\"" & path & "Z\"/>"
    if n > 0:
      let t = d.triangles[found[n].copy]
      let (a, b) = (t[(found[n].side + 1) mod 3], t[(found[n].side + 2) mod 3])
      let (from1, to1) = (p.at(float(a.i), float(a.j)), p.at(float(b.i), float(b.j)))
      result.add "<path class=\"drum-pull\" d=\"M" & d1(from1[0]) & " " & d1(from1[1]) & "L" & d1(to1[0]) & " " & d1(to1[1]) & "\"/>"
    for m in 0 .. n:
      let (x, y) = p.middle(d.triangles[found[m].copy])
      result.add label(x, y + 4, $(found[m].copy + 1), "drum-sum")
  result = s.whole(result, "Drum A, folded from one triangle in six folds")

func sums*(b: Drum; name: string; signs: Signs): string =
  ## The second drum alone: each triangle says which triangles of the first it is made of.
  let s = stage([b], 1)
  let p = s.drums[0]
  result = s.title(0, name) & p.skin & p.folds & p.edge
  for n, t in b.triangles:
    let (x, y) = p.middle(t)
    var words = ""
    for sign in [1, -1]:                         # what is added first, then what is taken away
      for m, there in signs[n]:
        if there == sign: words.add (if sign < 0: "−" elif words.len > 0: "+" else: "") & $(m + 1)
    result.add label(x, y + 4, words, "drum-number")
  result = s.whole(result, name & ", each triangle a sum of triangles of the other drum")

proc netting*(a, b: Drum; names: openArray[string]): string {.raises: ArrayError.} =
  ## Two drums on a coarse grid: the points that can move, numbered, and the pairs that pull each other.
  let s = stage([a, b], 2)
  for k, p in s.drums:
    result.add s.title(k, names[k]) & p.skin
    let (i, j) = (toInts(p.drum.i), toInts(p.drum.j))
    for m in 0 ..< i.len:
      for n in 0 ..< m:
        if abs(i[m] - i[n]) + abs(j[m] - j[n]) == 1:
          let (a, b) = (p.at(float(i[m]), float(j[m])), p.at(float(i[n]), float(j[n])))
          result.add "<path class=\"drum-pull\" d=\"M" & d1(a[0]) & " " & d1(a[1]) & "L" & d1(b[0]) & " " & d1(b[1]) & "\"/>"
    result.add p.edge
    for m in 0 ..< i.len:
      let (x, y) = p.at(float(i[m]), float(j[m]))
      result.add "<rect class=\"drum-point\" x=\"" & d1(x - 10) & "\" y=\"" & d1(y - 10) & "\" width=\"20\" height=\"20\" rx=\"3\"/>" &
        label(x, y + 4, $m, "drum-index")
  result = s.whole(result, "The two drums on a grid of " & $a.points & " points each")

# ---- Movement

func tile(p: Placed; i, j: int): string =
  ## The tile around a point: a square, or a hexagon on the leaning grid.
  let (x, y) = p.at(float(i), float(j))
  if p.drum.grid == squares:
    let u = p.unit
    result = "M" & d2(x - u / 2) & " " & d2(y - u / 2) & "h" & d2(u) & "v" & d2(u) & "h" & d2(-u) & "z"
  else:
    let r = p.unit / sqrt(3.0)
    for k in 0 .. 5:
      let turn = PI / 6 + PI / 3 * float(k)
      result.add (if k == 0: "M" else: "L") & d2(x + r * cos(turn)) & " " & d2(y + r * sin(turn))
    result.add "z"

var clips = 0      ## each drawing that is cut to the drum's edge needs a name of its own

proc cut(p: Placed; inside: string): string =
  inc clips
  let id = "drum-clip-" & $clips
  "<clipPath id=\"" & id & "\"><path d=\"" & p.outline & "\"/></clipPath><g clip-path=\"url(#" & id & ")\">" & inside & "</g>"

proc moved*(p: Placed; heights: openArray[float]): string {.raises: ArrayError.} =
  ## The drum with every tile the darker the farther it is from rest, in one colour above and in another below.
  let (i, j) = (toInts(p.drum.i), toInts(p.drum.j))
  var most = 0.0
  for h in heights: most = max(most, abs(h))
  var paths: array[2, array[6, string]]
  for n, h in heights:
    let level = int(round(5 * abs(h) / most))
    if level > 0: paths[ord(h < 0)][level].add p.tile(i[n], j[n])
  var inside = ""
  for side in 0 .. 1:
    for level in 1 .. 5:
      if paths[side][level].len > 0:
        inside.add "<path class=\"" & ["drum-up", "drum-down"][side] & "\" fill-opacity=\"" & d2(0.19 * float(level)) & "\" d=\"" & paths[side][level] & "\"/>"
  p.skin & p.cut(inside) & p.edge

proc tiles*(p: Placed): string {.raises: ArrayError.} =
  ## The drum at rest, with a tile for each point that a script can colour.
  let (i, j) = (toInts(p.drum.i), toInts(p.drum.j))
  var inside = ""
  for n in 0 ..< i.len: inside.add "<path class=\"drum-tile\" d=\"" & p.tile(i[n], j[n]) & "\"/>"
  p.skin & p.cut(inside) & p.edge

proc modeSheet*(a, b: Drum; x, y: Array; which: openArray[int]; words: openArray[string]): string {.raises: ArrayError.} =
  ## The same modes of two drums, the first drum's in the first row. `x` and `y` hold a mode in each column.
  var all: seq[Drum]
  for d in [a, b]:
    for n in which: all.add d
  let s = stage(all, which.len, 16)
  for k, p in s.drums:
    let n = k mod which.len
    var h = (if k < which.len: x else: y)[_, which[n]]
    if toFloat(max(h)) < -toFloat(min(h)): h = -h        # a mode upside down is the same mode: the higher side is up
    result.add s.title(k, words[k]) & p.moved(toFloats(h))
  result = s.whole(result, "Modes of the two drums, one drum in each row")
