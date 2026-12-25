## The picture of the post *Heal a picture*: a bay in the evening, drawn with nimarray from a
## column of heights and a row of places. 0 is black and 1 is white. It has the three things
## a healing meets: a sky that changes slowly, edges, and a pattern (the stripes of the
## lighthouse and of the water). Beside it, ways to lose pixels.
import nimarray

const
  rows* = 72
  columns* = 96

proc scene*(): Array {.raises: ArrayError.} =
  ## The bay, shape (rows, columns).
  let y = expandDims(arange(rows), 1) + 0.0
  let x = arange(columns) + 0.0
  # the sky is lighter near the horizon, and lighter around the sun
  let far = sqrt((x - 27.0) ^ 2 + (y - 23.0) ^ 2)
  result = 0.34 + 0.38 * y / 48.0 + 0.16 * exp(-far / 14.0)
  result = where(far < 9.5, 1.0, result)
  # two rows of hills
  let distant = 40.0 - 6.0 * sin(x / 11.0 + 0.6) - 2.5 * sin(x / 4.7)
  result = where(y > distant, 0.47 + 0.004 * (y - 30.0), result)
  let near = 47.0 - 9.0 * exp(-(((x - 88.0) / 17.0) ^ 2)) - 5.0 * exp(-(((x - 6.0) / 9.0) ^ 2))
  result = where(y > near, 0.22, result)
  # the water: waves that get wider as they come closer
  let depth = y - 48.0
  let waves = 0.58 + 0.16 * sin(26.0 * log(maximum(depth, 0.0) + 7.0) + 0.7 * sin(x / 6.0))
  result = where(depth >= 0.0, waves, result)
  # the lighthouse on its rock, with stripes, and its lamp
  let stripes = where(floor(y / 4.0) % 2.0 == 0.0, 0.97, 0.12)
  let half = 3.4 + (y - 14.0) * 0.055
  result = where(abs(x - 72.5) < half and y >= 14.0 and y < 48.0, stripes, result)
  result = where(abs(x - 72.5) < 2.6 and y >= 9.0 and y < 14.0, 0.99, result)
  result = where(abs(x - 72.5) < 4.0 and y >= 7.0 and y < 9.0, 0.08, result)
  let rock = ((x - 73.0) / 15.0) ^ 2 + ((y - 50.0) / 5.0) ^ 2
  result = where(rock < 1.0, 0.14, result)

proc disc*(row, column, radius: float; shape = @[rows, columns]): Array {.raises: ArrayError.} =
  ## A mask, true inside a disc.
  let y = expandDims(arange(shape[0]), 1) + 0.0
  let x = arange(shape[1]) + 0.0
  (x - column) ^ 2 + (y - row) ^ 2 <= radius * radius

proc scratch*(): Array {.raises: ArrayError.} =
  ## A mask: two scratches across the whole picture, as from a nail.
  let y = expandDims(arange(rows), 1) + 0.0
  let x = arange(columns) + 0.0
  let first = abs(y - 12.0 - 0.55 * x - 2.0 * sin(x / 7.0)) < 1.6
  let second = abs(y - 60.0 + 0.48 * x + 1.5 * sin(x / 5.0)) < 1.1
  first or second

proc grains*(share: float; seed: int): Array {.raises: ArrayError.} =
  ## A mask: each pixel is lost with this chance, whatever happens to the others.
  let rng = randomState(seed)
  rng.randomSample(@[rows, columns]) < share

proc lose*(p, mask: Array): Array {.raises: ArrayError.} =
  ## The picture with the pixels of the mask missing.
  where(mask, NaN, p)

proc offBy*(p, truth, hole: Array): float {.raises: ArrayError.} =
  ## How far the healed pixels are from the ones that were lost, on average, in greys of 256.
  toFloat(mean(abs(p[hole] - truth[hole]))) * 255.0
