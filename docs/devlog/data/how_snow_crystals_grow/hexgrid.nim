## A floor of six-sided tiles kept in a square array, for every model of the post How snow crystals grow: a tile's six
## neighbours, and how far each tile is from the middle. Rows lean, so the neighbours of (row, col) are the two beside it,
## the two under and over it, and (row + 1, col - 1) and (row - 1, col + 1).
import nimarray

proc around*(x: Array): Array {.raises: ArrayError.} =
  ## The sum of the six neighbours of every tile. The floor has no edge: it goes around, as `roll` does.
  result = roll(x, 1, 0) + roll(x, -1, 0) + roll(x, 1, 1) + roll(x, -1, 1) +
           roll(roll(x, 1, 0), -1, 1) + roll(roll(x, -1, 0), 1, 1)

proc neighbours*(ice: Array): Array {.raises: ArrayError.} =
  ## How many of its six neighbours are ice, for every tile.
  result = around(astype(ice, dtInt64))

proc tilesFromMiddle*(edge: int; backend = defaultBackend): Array {.raises: ArrayError.} =
  ## For a floor of 2 * edge + 1 tiles a side: how many tiles each one is from the middle one.
  let side = 2 * edge + 1
  let row = arange(side, backend = backend).reshape([side, 1]) - edge
  let col = arange(side, backend = backend).reshape([1, side]) - edge
  result = (abs(row) + abs(col) + abs(row + col)) // 2

proc seed*(edge: int; backend = defaultBackend): Array {.raises: ArrayError.} =
  ## One tile of ice in the middle of the floor, as bools.
  result = tilesFromMiddle(edge, backend) == 0

proc reach*(ice, far: Array): int {.raises: ArrayError.} =
  ## How many tiles from the middle the ice has got.
  result = toInt(max(where(ice, far, 0)))
