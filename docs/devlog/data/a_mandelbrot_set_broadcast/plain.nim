## The Mandelbrot set with loops over points and no array library: what the post checks
## nimarray against, and times it against.

proc turnsOf*(cr, ci: float; limit: int): int {.inline.} =
  ## How many of the first `limit` turns leave z within 2: it stops at the first that does not.
  var zr = cr
  var zi = ci
  for turn in 0 ..< limit:
    let rr = zr * zr
    let ii = zi * zi
    if not (rr + ii <= 4.0): return turn
    zi = 2.0 * zr * zi + ci
    zr = rr - ii + cr
  limit

proc plainTurns*(cr, ci: seq[float]; limit: int): seq[int] =
  ## Every point, row by row.
  result = @[]
  for y in ci:
    for x in cr: result.add turnsOf(x, y, limit)

proc plainTurnsAll*(cr, ci: seq[float]; limit: int): seq[int] =
  ## The same without stopping: every point does all its turns, as the arrays do.
  result = @[]
  for y in ci:
    for x in cr:
      var zr = x
      var zi = y
      var count = 0
      for turn in 0 ..< limit:
        let rr = zr * zr
        let ii = zi * zi
        if rr + ii <= 4.0: inc count
        zi = 2.0 * zr * zi + y
        zr = rr - ii + x
      result.add count
