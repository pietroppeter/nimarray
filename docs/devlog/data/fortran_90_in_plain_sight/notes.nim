## The examples of the Fortran 90 standard in nimarray, a procedure for each: `examples.f90` has
## the same in Fortran, under the same names, and the tables of the post show the two bodies.
## Positions start from 0 here and from 1 in Fortran.
import nimarray

# ---- The same line

proc fourier*(a, x: Array): Array {.raises: ArrayError.} =
  sum(a * cos(x))

proc horner*(r, x: Array): Array {.raises: ArrayError.} =
  r[_, 0] + x[2] * (r[_, 1] + x[2] * (r[_, 2] + x[2] * r[_, 3]))

proc sumOfProducts*(c: Array): Array {.raises: ArrayError.} =
  sum(prod(c, 0))

proc productOfSums*(c: Array): Array {.raises: ArrayError.} =
  prod(sum(c, 1))

proc residuals*(x: Array): Array {.raises: ArrayError.} =
  sum((x - sum(x) / x.size) ^ 2)

proc factorial*(n: int): Array {.raises: ArrayError.} =
  prod(arange(2, n + 1))

proc largestRow*(r: Array): Array {.raises: ArrayError.} =
  max(sum(abs(r), 1))

proc timesMatrix*(p, q: Array): Array {.raises: ArrayError.} =
  p ∙ q

proc topScores*(t: Array): Array {.raises: ArrayError.} =
  max(t, 1)

proc howManyAbove*(t: Array): Array {.raises: ArrayError.} =
  countNonzero(t > sum(t) / t.size)

proc oneAllAbove*(above: Array): Array {.raises: ArrayError.} =
  any(all(above, 1))

proc chosen*(ts, fs, mask: Array): Array {.raises: ArrayError.} =
  where(mask, ts, fs)

proc gathered*(g: Array): Array {.raises: ArrayError.} =
  g[g != 0]

proc backwards*(b: Array): Array {.raises: ArrayError.} =
  b[8 .. 0 | -2]

proc shifted*(v: Array): Array {.raises: ArrayError.} =
  roll(v, -2)

# ---- Another road

proc smallTerms*(a, x: Array): Array {.raises: ArrayError.} =
  sum((a * cos(x))[abs(a) < 0.01])

proc positives*(h: Array): Array {.raises: ArrayError.} =
  sum(h[h > 0])

proc lowestAbove*(t, above: Array): Array {.raises: ArrayError.} =
  min(t[above])

proc logarithms*(a, y: Array) {.raises: ArrayError.} =
  y[a > 0] = log(a[a > 0])

proc whereLargest*(l: Array): Array {.raises: ArrayError.} =
  let k = argmax(where(l < 6, l, min(l)))
  stack([k // l.shape[1], k % l.shape[1]])

proc shiftedEach*(m, shift: Array): Array {.raises: ArrayError.} =
  takeAlongAxis(m, (arange(3) + shift[_, newaxis]) % 3, 1)

proc shiftedOff*(v: Array): Array {.raises: ArrayError.} =
  concat([full(@[2], 99), v[0 .. ^3]])

proc gatheredPadded*(g, vector: Array): Array {.raises: ArrayError.} =
  let found = g[g != 0]
  concat([found, vector[found.size .. _]])

proc scattered*(v, s, e: Array): Array {.raises: ArrayError.} =
  result = copy(e)
  result.T[s.T] = v

proc copies*(a: Array): Array {.raises: ArrayError.} =
  broadcastTo(a, @[3, 3])

proc padded*(v: Array): Array {.raises: ArrayError.} =
  concat([v, zeros(2, dtInt64)]).reshape(@[2, 4])

proc byColumns*(v: Array): Array {.raises: ArrayError.} =
  v.reshape(@[3, 2]).T

proc rowsAndColumns*(z, u, w: Array): Array {.raises: ArrayError.} =
  z[u[_, newaxis], w]
