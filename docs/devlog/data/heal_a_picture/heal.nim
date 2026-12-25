## The healing of the post *Heal a picture*, written with nimarray and without a loop over
## pixels. A picture is an array of floats, and a missing pixel is a NaN. The same file runs on
## Nim, with `nim js` and on Nimony, and it is the code of the picture that heals in the page.
import nimarray

proc around*(a: Array): Array {.raises: ArrayError.} =
  ## For every item, the sum of the four beside it: above, below, left and right. Past the
  ## edge there is nothing to add.
  result = zeros(a.shape)
  result[1 .. _, _] += a[0 .. ^2, _]
  result[0 .. ^2, _] += a[1 .. _, _]
  result[_, 1 .. _] += a[_, 0 .. ^2]
  result[_, 0 .. ^2] += a[_, 1 .. _]

proc close*(p: Array): Array {.raises: ArrayError.} =
  ## One turn: every missing pixel with a neighbour that is there becomes the mean of those
  ## that are there. The others wait.
  let there = not isnan(p)
  let count = around(there)
  let total = around(where(there, p, 0.0))
  let edge = not there and (count > 0.0)
  result = copy(p)
  result[edge] = total[edge] / count[edge]

type Places* = object
  ## The pixels that were missing, as lists of rows and columns, and where their neighbours
  ## are. Past the edge a pixel stands in for the neighbour it does not have.
  r*, c*, up*, down*, left*, right*: Array

proc places*(hole: Array): Places {.raises: ArrayError.} =
  let at = nonzero(hole)
  let (r, c) = (at[0], at[1])
  Places(r: r, c: c,
         up: maximum(r - 1, 0), down: minimum(r + 1, hole.shape[0] - 1),
         left: maximum(c - 1, 0), right: minimum(c + 1, hole.shape[1] - 1))

proc settle*(p: Array; at: Places): float {.raises: ArrayError.} =
  ## One turn after the holes have closed: every pixel that was missing becomes the mean of
  ## its four neighbours, all at once. It writes into `p`, and says how far the pixel that
  ## moved most has moved.
  let next = (p.pointsAt(at.up, at.c) + p.pointsAt(at.down, at.c) + p.pointsAt(at.r, at.left) +
    p.pointsAt(at.r, at.right)) / 4.0
  result = toFloat(max(abs(next - p.pointsAt(at.r, at.c))))
  p.setPointsAt(at.r, at.c, next)

type Healed* = object
  closed*, settled*: Array     ## the picture after each of the two parts
  closing*, settling*: int     ## how many turns each part took

proc heal*(damaged: Array; still = 1e-4): Healed {.raises: ArrayError.} =
  ## Closes the holes, then lets what was filled settle until no pixel moves by more than
  ## `still` in a turn. At least one pixel must be there.
  var closed = damaged
  var closing = 0
  while toBool(any(isnan(closed))):
    closed = close(closed)
    inc closing
  let settled = copy(closed)
  let at = places(isnan(damaged))
  var settling = 0
  if size(at.r) > 0:
    while settle(settled, at) > still: inc settling
  Healed(closed: closed, settled: settled, closing: closing, settling: settling)

# ---- the same turns, written another way: the post times them, or runs them on the tape

proc settleWhole*(p, hole: Array): Array {.raises: ArrayError.} =
  ## A turn that makes the mean of the neighbours of every pixel, and keeps it in the hole.
  where(hole, around(p) / around(ones(p.shape)), p)

proc aroundJoined(a: Array): Array {.raises: ArrayError.} =
  ## `around` without a write, for a backend whose arrays cannot be written to: a row or a
  ## column of zeros is joined on where there is nothing to add.
  let row = zeros(@[1, a.shape[1]], backend = a.backend)
  let column = zeros(@[a.shape[0], 1], backend = a.backend)
  concat([row, a[0 .. ^2, _]], 0) + concat([a[1 .. _, _], row], 0) +
    concat([column, a[_, 0 .. ^2]], 1) + concat([a[_, 1 .. _], column], 1)

proc closeJoined*(p: Array): Array {.raises: ArrayError.} =
  ## `close` without a write.
  let there = not isnan(p)
  let count = aroundJoined(where(there, 1.0, zeros(p.shape, backend = p.backend)))
  let total = aroundJoined(where(there, p, 0.0))
  where(not there and (count > 0.0), total / maximum(count, 1.0), p)
