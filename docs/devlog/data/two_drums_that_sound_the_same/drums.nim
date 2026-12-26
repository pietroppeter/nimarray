## A drum made of triangles, on a grid. A triangle is folded over its own sides to give a shape, the grid's points inside
## the shape are found with masks, and `table` says how each point is pulled by its neighbours. Its eigenvalues are the
## drum's tones, and its eigenvectors the ways it moves (its modes).
##
## Every coordinate is a whole number, so nothing is rounded before `eigh` starts.
import nimarray

type
  Spot* = object
    ## A place on the grid: column and row.
    i*, j*: int
  Grid* = enum
    squares       ## each point has four neighbours
    leaning       ## rows shifted by half a step: each point has six
  Folds* = array[3, seq[array[2, int]]]
    ## For each side of the triangle, the pairs of copies that are each other's mirror image in that side. A copy that is in
    ## no pair has the drum's edge there. Side 0 is the one opposite corner 0.
  Drum* = object
    grid*: Grid
    folds*: Folds
    triangles*: seq[array[3, Spot]]
    walls*: seq[array[2, Spot]]     ## the sides of the triangles that are the drum's edge
    i*, j*: Array                   ## the points of the grid that can move
    fine*: int                      ## steps of the grid in one unit of length

proc spot*(i, j: int): Spot = Spot(i: i, j: j)
proc `-`(a, b: Spot): Spot = spot(a.i - b.i, a.j - b.j)

proc dot(grid: Grid; a, b: Spot): int =
  ## Twice the dot product of two steps.
  result = 2 * (a.i * b.i + a.j * b.j)
  if grid == leaning: result = result + a.i * b.j + a.j * b.i

proc mirrored(grid: Grid; p, a, b: Spot): Spot =
  ## Where `p` goes when the paper is folded along the line from `a` to `b`.
  let d = b - a
  let (along, whole) = (2 * dot(grid, p - a, d), dot(grid, d, d))
  spot(2 * a.i - p.i + along * d.i div whole, 2 * a.j - p.j + along * d.j div whole)

proc other*(folds: Folds; side, copy: int): int =
  ## The copy on the other side of that side, or the copy itself when the drum ends there.
  result = copy
  for pair in folds[side]:
    if pair[0] == copy: result = pair[1]
    elif pair[1] == copy: result = pair[0]

proc unfold*(grid: Grid; first: array[3, Spot]; folds: Folds; copies: int): seq[array[3, Spot]] {.raises: ArrayError.} =
  ## The copies of the triangle `first`, each folded from one that is already there.
  result = @[]
  var there: seq[bool] = @[]
  for copy in 0 ..< copies:
    result.add first
    there.add copy == 0
  var todo = @[0]
  var k = 0
  while k < todo.len:
    let copy = todo[k]
    for side in 0 .. 2:
      let next = folds.other(side, copy)
      var t = result[copy]
      t[side] = mirrored(grid, t[side], t[(side + 1) mod 3], t[(side + 2) mod 3])
      if next == copy: discard
      elif not there[next]:
        result[next] = t
        there[next] = true
        todo.add next
      else:
        for c in 0 .. 2:
          if result[next][c].i != t[c].i or result[next][c].j != t[c].j: fail("the triangles do not meet")
    k = k + 1

# ---- The points inside

proc leftOf(a, b: Spot; i, j: Array): Array {.raises: ArrayError.} =
  ## For every point: more than 0 on the left of the line from `a` to `b`, 0 on it.
  (b.i - a.i) * (j - a.j) - (b.j - a.j) * (i - a.i)

proc onWalls*(drum: Drum; i, j: Array; times = 1): Array {.raises: ArrayError.} =
  ## Which of the points are on the drum's edge. With `times = 2` the points are counted in half steps.
  result = zeros(shape(i), dtype = dtBool, backend = backend(i))
  for wall in drum.walls:
    let a = spot(times * wall[0].i, times * wall[0].j)
    let b = spot(times * wall[1].i, times * wall[1].j)
    result = result or (leftOf(a, b, i, j) == 0 and
      i >= min(a.i, b.i) and i <= max(a.i, b.i) and j >= min(a.j, b.j) and j <= max(a.j, b.j))

proc inside*(t: array[3, Spot]; i, j: Array): Array {.raises: ArrayError.} =
  ## Which of the points are in a triangle, its sides included.
  let (a, b, c) = (leftOf(t[0], t[1], i, j), leftOf(t[1], t[2], i, j), leftOf(t[2], t[0], i, j))
  (a >= 0 and b >= 0 and c >= 0) or (a <= 0 and b <= 0 and c <= 0)

proc drum*(grid: Grid; first: array[3, Spot]; folds: Folds; copies, fine: int; backend = defaultBackend): Drum {.raises: ArrayError.} =
  result = Drum(grid: grid, folds: folds, triangles: unfold(grid, first, folds, copies), walls: @[],
                i: zeros([0], backend = backend), j: zeros([0], backend = backend), fine: fine)
  var (low, high) = (first[0], first[0])
  for copy in 0 ..< copies:
    let t = result.triangles[copy]
    for side in 0 .. 2:
      if folds.other(side, copy) == copy: result.walls.add [t[(side + 1) mod 3], t[(side + 2) mod 3]]
      low = spot(min(low.i, t[side].i), min(low.j, t[side].j))
      high = spot(max(high.i, t[side].i), max(high.j, t[side].j))
  let i = arange(low.i, high.i + 1, backend = backend)[_, newaxis]
  let j = arange(low.j, high.j + 1, backend = backend)[newaxis, _]
  var moves = zeros([high.i - low.i + 1, high.j - low.j + 1], dtype = dtBool, backend = backend)
  for t in result.triangles: moves = moves or inside(t, i, j)
  moves = moves and not result.onWalls(i, j)
  let at = nonzero(moves)
  result.i = at[0] + low.i
  result.j = at[1] + low.j

proc points*(d: Drum): int {.raises: ArrayError.} = shape(d.i)[0]

# ---- How the points pull each other

proc neighbours*(grid: Grid): seq[Spot] =
  result = @[spot(1, 0), spot(-1, 0), spot(0, 1), spot(0, -1)]
  if grid == leaning:
    result.add spot(1, -1)
    result.add spot(-1, 1)

proc table*(d: Drum): Array {.raises: ArrayError.} =
  ## The drum as a table of whole numbers, a row and a column for each point: how many neighbours a point has on the
  ## diagonal, and -1 for each pair of neighbours. Where the edge passes half way between two points, the point is held twice
  ## as firmly in that direction: 1 more on the diagonal, and no pair.
  let n = d.points
  let one = eye(n, dtype = dtInt64, backend = backend(d.i))
  let (across, up) = (d.i[newaxis, _] - d.i[_, newaxis], d.j[newaxis, _] - d.j[_, newaxis])
  result = zeros([n, n], dtype = dtInt64, backend = backend(d.i))
  for step in neighbours(d.grid):
    let cut = astype(d.onWalls(2 * d.i + step.i, 2 * d.j + step.j, times = 2), dtInt64)[_, newaxis]
    let pair = astype(across == step.i and up == step.j, dtInt64)
    result = result + (1 + cut) * one - (1 - cut) * pair

proc scale*(d: Drum): float =
  ## What turns the eigenvalues of `table` into those of a drum measured in units of length.
  let steps = float(d.fine * d.fine)
  if d.grid == squares: steps else: steps * 2.0 / 3.0

proc tones*(d: Drum): Array {.raises: ArrayError.} =
  ## The eigenvalues, lowest first. A tone's pitch is the square root of its eigenvalue.
  eigvalsh(astype(d.table, dtFloat64)) * d.scale

proc modes*(d: Drum): tuple[eigenvalues, shapes: Array] {.raises: ArrayError.} =
  ## The eigenvalues, and in each column of `shapes` how the points move in that mode.
  let e = eigh(astype(d.table, dtFloat64))
  (eigenvalues: e.eigenvalues * d.scale, shapes: e.eigenvectors)

proc `==`(a, b: Spot): bool = a.i == b.i and a.j == b.j

proc pointAt*(d: Drum; at: Spot): int {.raises: ArrayError.} =
  ## The number of the point at a place of the grid.
  let here = d.i == at.i and d.j == at.j
  if not toBool(any(here)): fail("no point of the drum is there")
  toInt(argmax(astype(here, dtInt64)))
