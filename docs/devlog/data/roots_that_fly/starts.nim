## Where the roots start, in the post *Roots that fly*: four sets of twenty, and what happens to each for a change of a given size.
import nimarray
import roots

type Start* = enum
  oneToTwenty, centred, circle, evenly

proc startingRoots*(start: Start): seq[float] {.raises: ArrayError.} =
  ## The twenty places, as pairs of a real and an imaginary part.
  let k = arange(1, 21) * 1.0
  let flat = case start
    of oneToTwenty, evenly: stack([k, zeros([20])], axis = 1)
    of centred: stack([k - 10.5, zeros([20])], axis = 1)
    of circle: stack([cos(k * pi / 10.0), sin(k * pi / 10.0)], axis = 1)
  toFloats(flat)

proc startingCoefficients*(start: Start): Array {.raises: ArrayError.} =
  ## The polynomial with those roots. On the circle it is x²⁰ - 1, which nobody needs to multiply out.
  case start
  of oneToTwenty, evenly: coefficients(arange(1, 21) * 1.0)
  of centred: coefficients(arange(1, 21) - 10.5)
  of circle: concat([ones([1]), zeros([19]), -ones([1])])

proc flown*(start: Start; by: float): seq[float] {.raises: ArrayError.} =
  ## Where the twenty are after a change of `by`: in the coefficient of x¹⁹, or for `evenly` in one place of a symmetric table.
  if start == evenly: values(eigvals(nudgedTable(evenTable(arange(1, 21) * 1.0), by))).f
  else: values(rootsOf(nudged(startingCoefficients(start), 1, by))).f

proc farthest*(now, before: seq[float]): float {.raises: ArrayError.} =
  ## How far the root farthest from every starting place is from the nearest one.
  let a = reshape(asarray(now), [-1, 1, 2])
  let b = reshape(asarray(before), [1, -1, 2])
  toFloat(max(min(sqrt(sum((a - b) ^ 2.0, axis = 2)), axis = 1)))
