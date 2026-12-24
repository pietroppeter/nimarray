## Iverson's one-line programs in nimarray: those of "The APL\360 Terminal System" (Falkoff and
## Iverson, 1967) and of "Notation as a Tool of Thought" (the Turing lecture of 1979). A procedure
## per program, its body the line itself. examples.nim gives them the papers' own arguments, and
## compares what they answer with what the papers print.
import nimarray

# ---- As short as in APL

proc oneTo*(n: int): Array {.raises: ArrayError.} =
  arange(1, n + 1)

proc total*(n: int): Array {.raises: ArrayError.} =
  sum(oneTo(n))

proc triangular*(n: int): Array {.raises: ArrayError.} =
  cumulativeSum(oneTo(n))

proc tetrahedron*(n: int): Array {.raises: ArrayError.} =
  sum(cumulativeSum(oneTo(n)))

proc thereAndBack*(n: int): Array {.raises: ArrayError.} =
  oneTo(n) + flip(oneTo(n))

proc figurate*(n: int): Array {.raises: ArrayError.} =
  cumulativeSum(cumulativeSum(cumulativeSum(ones(n, dtInt64))))

proc factorials*(n: int): Array {.raises: ArrayError.} =
  cumulativeProd(oneTo(n))

proc cost*(p, q: Array): Array {.raises: ArrayError.} =
  sum(p * q)

proc fromExponents*(p, q: Array): Array {.raises: ArrayError.} =
  prod(p ^ q)

proc shortest*(p, q: Array): Array {.raises: ArrayError.} =
  min(p + q)

proc polynomial*(c: Array; x: int): Array {.raises: ArrayError.} =
  sum(c * x ^ arange(c.size))

proc isAssociative*(t: Array): Array {.raises: ArrayError.} =
  all(t[t, _] == t[_, t])

proc multiplesOfFour*(u: Array): Array {.raises: ArrayError.} =
  u[u % 4 == 0]

proc largestFirst*(m: Array): Array {.raises: ArrayError.} =
  m[m[_, 0] == max(m[_, 0]), _]

proc vectorProduct*(v, w: Array): Array {.raises: ArrayError.} =
  roll(v, -1) * roll(w, 1) - roll(v, 1) * roll(w, -1)

proc derivative*(c: Array): Array {.raises: ArrayError.} =
  roll(c * arange(c.size), -1)

# ---- Tables: every item of one beside every item of the other

proc timesTable*(p: Array; n: int): Array {.raises: ArrayError.} =
  p[_, newaxis] * oneTo(n)

proc largerTable*(d: Array): Array {.raises: ArrayError.} =
  maximum(d[_, newaxis], d)

proc hilbert*(n: int): Array {.raises: ArrayError.} =
  1 / (oneTo(n)[_, newaxis] + oneTo(n) - 1)

proc subsets*(n: int): Array {.raises: ArrayError.} =
  arange(1 shl n) shr arange(n - 1, -1, -1)[_, newaxis] and 1

proc sumsOfSubsets*(p: Array): Array {.raises: ArrayError.} =
  p ∙ subsets(p.size)

proc productsOfSubsets*(p: Array): Array {.raises: ArrayError.} =
  prod(p[_, newaxis] ^ subsets(p.size), 0)

proc polynomials*(c, x: Array): Array {.raises: ArrayError.} =
  x[_, newaxis] ^ arange(c.size) ∙ c

proc nub*(a: Array): Array {.raises: ArrayError.} =
  a[sort(uniqueAll(a).indices)]

proc summarize*(a, c: Array): Array {.raises: ArrayError.} =
  astype(nub(a)[_, newaxis] == a, dtInt64) ∙ c

proc coefficients*(r: Array): Array {.raises: ArrayError.} =
  let m = subsets(r.size)
  let table = arange(r.size + 1)[_, newaxis] == sum(1 - m, 0)
  astype(table, r.dtype) ∙ productsOfSubsets(-r)

# ---- Longer, or by another road

proc alternatingSum*(v: Array): Array {.raises: ArrayError.} =
  sum(v[0 .. _ | 2]) - sum(v[1 .. _ | 2])

proc firstOne*(b: Array): Array {.raises: ArrayError.} =
  b * (cumulativeSum(b) == 1)

proc nextRow*(x: Array): Array {.raises: ArrayError.} =
  let zero = zeros(1, x.dtype)
  concat([x, zero]) + concat([zero, x])

proc binomials*(n: int): Array {.raises: ArrayError.} =
  var column = ones(1, dtInt64)
  var columns: seq[Array] = @[]
  for k in 0 ..< n:
    columns.add concat([column, zeros(n - k - 1, dtInt64)])
    column = nextRow(column)
  stack(columns, 1)

proc expansion*(c: Array; y: int): Array {.raises: ArrayError.} =
  let j = arange(c.size)
  binomials(c.size) * y ^ maximum(j - j[_, newaxis], 0) ∙ c

proc rotateRows*(m, by: Array): Array {.raises: ArrayError.} =
  let n = m.shape[1]
  takeAlongAxis(m, (arange(n) + by[_, newaxis]) % n, 1)

proc polynomialProduct*(b, c: Array): Array {.raises: ArrayError.} =
  let longer = concat([c, zeros(b.size - 1, c.dtype)])
  sum(rotateRows(b[_, newaxis] * longer, -arange(b.size)), 0)

proc shortestPaths*(a, b: Array): Array {.raises: ArrayError.} =
  min(a[_, _, newaxis] + b[newaxis, _, _], 1)

# ---- The programs of several lines

proc inverse*(m: Array): Array {.raises: ArrayError.} =
  ## Gauss and Jordan's elimination with pivoting: the program `rec` of the paper of 1967,
  ## line for line. It fails on a matrix that has no inverse, where `rec` prints a sentence.
  let s = m.shape[0]
  if m.ndim != 2 or m.shape[1] != s: fail("inverse: not a square matrix")
  let first = eye(s, 1)[_, 0]
  var p = arange(s)
  var a = concat([asarray(m, dtFloat64), zeros(@[s, 1])], 1)
  for k in countdown(s, 1):
    a[_, s] = first
    let i = toInt(argmax(abs(a[0 .. k - 1, 0])))
    p[@[0, i]] = p[@[i, 0]]
    a[@[0, i], 0 .. s - 1] = a[@[i, 0], 0 .. s - 1]
    if toFloat(abs(a[0, 0]) / max(abs(a))) < 1e-30: fail("no inverse found")
    a[0, _] = a[0, _] / a[0, 0]
    a = a - ((1 - first) * a[_, 0])[_, newaxis] * a[0, _]
    a = roll(a, @[-1, -1], @[0, 1])
    p = roll(p, -1)
  a[_, argsort(p)]

proc step*(z, c: Array): Array {.raises: ArrayError.} =
  polynomials(c, z) / prod(z[_, newaxis] - z + eye(z.size), 1)

proc roots*(c: Array; start: Array; tolerance: float): seq[Array] {.raises: ArrayError.} =
  ## Every guess, from the first to the one that no longer moves.
  result = @[start]
  while true:
    let move = step(result[^1], c)
    if toFloat(max(abs(move))) <= tolerance: return
    result.add result[^1] - move
