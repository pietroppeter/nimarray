## The points of the post *Watch a line learn*: three sets to start from, drawn with NumPy's
## random numbers, so that oracle.py can draw the same. Coordinates go from -1 to 1.
import nimarray

type Points* = object
  xy*: Array       ## a row for each point: across, up
  kind*: Array     ## 0 for a square, 1 for a disc

const each = 14    ## points of a kind

proc two(squares, discs: Array): Points {.raises: ArrayError.} =
  Points(xy: clip(concat([squares, discs]), -0.95, 0.95),
         kind: concat([zeros(squares.shape[0]), ones(discs.shape[0])]))

proc cloud(rng: RandomState; across, up, wide: float): Array {.raises: ArrayError.} =
  result = asarray(@[across, up]) + wide * standardNormal(rng, @[each, 2])

proc mixed*(): Points {.raises: ArrayError.} =
  ## Two clouds that overlap: no line can part them.
  let rng = randomState(3)
  let squares = cloud(rng, -0.3, -0.2, 0.34)
  two(squares, cloud(rng, 0.3, 0.25, 0.34))

proc apart*(): Points {.raises: ArrayError.} =
  ## Two clouds with a street between them.
  let rng = randomState(8)
  let squares = cloud(rng, -0.5, 0.1, 0.19)
  two(squares, cloud(rng, 0.45, -0.1, 0.19))

proc ring*(): Points {.raises: ArrayError.} =
  ## Discs in the middle and squares around them: a straight line is no use here.
  let rng = randomState(5)
  let turn = 2 * pi * arange(each) / each
  let far = uniform(rng, 0.66, 0.9, each)
  let squares = stack([far * cos(turn), far * sin(turn)], axis = 1)
  two(squares, cloud(rng, 0.0, 0.0, 0.2))
