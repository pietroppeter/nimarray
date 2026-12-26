## The pictures of the post *A picture in few numbers*, drawn with nimarray, each an array of 72
## rows and 96 columns where 0 is black and 1 is white. The bay is the drawing of the post *Heal a
## picture*, borrowed from its folder.
import nimarray
import ../heal_a_picture/scene

export scene.rows, scene.columns

proc bay*(): Array {.raises: ArrayError.} =
  ## The drawing: a bay in the evening.
  scene()

proc mosaic*(): Array {.raises: ArrayError.} =
  ## A floor of small square tiles, 2 pixels wide: diamonds in frames, with a border around them. The
  ## same twelve tiles come back over and over, along both sides.
  let y = expandDims(arange(rows), 1) // 2
  let x = arange(columns) // 2
  let (across, down) = (abs(x % 12 - 6), abs(y % 12 - 6))       # tiles from the middle of a diamond
  let far = across + down
  result = where(far <= 1, 0.05, where(far <= 3, 0.95, where(far <= 5, 0.35, 0.85)))
  result = where((across == 6) or (down == 6), 0.15, result)
  let edge = minimum(minimum(y, 35 - y), minimum(x, 47 - x))    # tiles from the nearest side
  result = where(edge < 3, where(edge == 1, 0.95, 0.15), result)

proc plaid*(): Array {.raises: ArrayError.} =
  ## A woven cloth: the same stripes along both sides, and a pixel is half of one thread and half of the other.
  proc threads(n: int): Array {.raises: ArrayError.} =
    let at = abs(arange(n) % 32 - 16)
    where(at < 2, 0.95, where(at < 7, 0.1, where(at < 9, 0.7, 0.4)))
  (expandDims(threads(rows), 1) + threads(columns)) / 2.0

proc noise*(seed = 23): Array {.raises: ArrayError.} =
  ## Every pixel any grey, whatever its neighbours are.
  randomState(seed).randomSample([rows, columns])

const grain* = 0.15     ## the spread of the noise laid over the bay

proc noisyBay*(seed = 23): Array {.raises: ArrayError.} =
  ## The bay as a poor camera sees it in the dark: each pixel is off by a number drawn from a bell curve.
  bay() + grain * randomState(seed).standardNormal([rows, columns])

proc bar*(degrees: float): Array {.raises: ArrayError.} =
  ## A white bar on black, 48 pixels by 16, turned about its middle.
  let y = expandDims(arange(rows), 1) - 35.5
  let x = arange(columns) - 47.5
  let turn = asarray(degrees * 3.141592653589793 / 180.0)
  let (c, s) = (cos(turn), sin(turn))
  let along = c * x + s * y
  let beside = c * y - s * x
  where((abs(along) < 24.0) and (abs(beside) < 8.0), 1.0, 0.0)
