## Norman Packard's snowflakes (1984, printed in 1986): a tile is ice or air, and air turns to ice when the number of its
## neighbours that are ice is in a list. Ice stays ice. Nothing else: no water, no weather.
import nimarray
import hexgrid

type Rule* = array[1 .. 6, bool]    ## for each number of icy neighbours, whether the tile freezes

func rule*(counts: openArray[int]): Rule =
  ## The rule that freezes a tile with any of these numbers of icy neighbours: `rule([1])`, `rule([1, 3, 5])`.
  result = [false, false, false, false, false, false]
  for n in counts: result[n] = true

func name*(r: Rule): string =
  ## The numbers of a rule in a row: "135".
  result = ""
  for n in 1 .. 6:
    if r[n]: result.add $n

proc freezes*(r: Rule; backend = defaultBackend): Array {.raises: ArrayError.} =
  ## The rule as seven bools: item n says whether a tile with n icy neighbours freezes.
  var list = @[false]
  for n in 1 .. 6: list.add r[n]
  result = asarray(list, backend = backend)

proc grow*(ice: Array; r: Rule): Array {.raises: ArrayError.} =
  ## One step: every tile looks at its neighbours at the same time.
  result = ice or freezes(r, backend(ice))[neighbours(ice)]

proc grown*(r: Rule; edge: int; steps = -1; backend = defaultBackend): Array {.raises: ArrayError.} =
  ## The crystal of a rule after `steps` steps, or when it gets near the edge of the floor.
  let far = tilesFromMiddle(edge, backend)
  result = seed(edge, backend)
  var step = 0
  while step != steps and reach(result, far) < edge - 2:
    result = grow(result, r)
    inc step
