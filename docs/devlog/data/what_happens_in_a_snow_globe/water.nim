## The water of a snow globe, as fifty swirls. A swirl is a field of arrows in a ball of radius 1 that stands still at the glass and
## piles up nowhere; its three parts are polynomials in x, y and z. Linear algebra finds the swirls that die away without changing shape,
## and then the whole water is one number for each: how much of that swirl there is. The idea of moving a fluid with such a
## list is from T. de Witt, C. Lessig and E. Fiume (2012); the ball and the polynomials are ours.
import std/math
import narry except round

const
  within* = 4                ## the highest power in a swirl, before it is made to stop at the glass
  highest* = within + 2      ## and after

type
  Powers* = object
    ## Every product x^a y^b z^c up to a power: a polynomial is a row with a number for each.
    a*, b*, c*: seq[int]
    first*: seq[int]         ## where the products of each power start
  Water* = object
    powers*: Powers
    swirls*: Array           ## (swirl, part, product): the polynomials
    fades*: Array            ## how fast each swirl dies away, for a viscosity of 1
    turned*: Array           ## (swirl, axis): how much of each swirl is in a turn as a whole
    round*: Array            ## (axis, swirl, swirl): what a glass that turns does to the swirls
    carry*: Array            ## (swirl, swirl · swirl): the water carries itself along
    slopes: Array            ## (swirl, 12 · product): the three parts, then how each changes along x, y and z

proc powersTo*(top: int): Powers =
  ## 1, then x, y, z, then x², xy, ...
  result = Powers(a: @[0], b: @[0], c: @[0], first: @[0, 1])
  for power in 1 .. top:
    let stop = result.first[power]
    # x times all of the power before; y times those that have no x, which come last; z times the very last
    for axis in 0 .. 2:
      let start = if axis == 0: result.first[power - 1] elif axis == 1: stop - power else: stop - 1
      for k in start ..< stop:
        result.a.add result.a[k] + (if axis == 0: 1 else: 0)
        result.b.add result.b[k] + (if axis == 1: 1 else: 0)
        result.c.add result.c[k] + (if axis == 2: 1 else: 0)
    result.first.add result.a.len

proc len*(p: Powers): int = p.a.len

proc find(p: Powers; a, b, c: int): int =
  result = -1
  for k in 0 ..< p.len:
    if p.a[k] == a and p.b[k] == b and p.c[k] == c: return k

proc at*(p: Powers; x: Array): Array {.raises: ArrayError.} =
  ## Every product at every point: `x` has a row for each axis, the answer a row for each product.
  let (one, two, three) = (x[0 .. 0, _], x[1 .. 1, _], x[2 .. 2, _])
  var last = ones([1, shape(x)[1]])
  var all = @[last]
  for power in 1 ..< p.first.len - 1:
    last = concat([last * one, last[^power .. _, _] * two, last[^1 .. _, _] * three])
    all.add last
  concat(all)

proc halfGamma(twice: int): float =
  ## The gamma function at twice / 2.
  result = if twice mod 2 == 0: 1.0 else: sqrt(PI)
  var k = if twice mod 2 == 0: 2 else: 1
  while k < twice:
    result = result * float(k) / 2.0
    k += 2

proc overBall*(a, b, c: int): float =
  ## The product x^a y^b z^c added up over the ball: a formula (Folland, 2001).
  if a mod 2 + b mod 2 + c mod 2 > 0: return 0.0
  2.0 * halfGamma(a + 1) * halfGamma(b + 1) * halfGamma(c + 1) / halfGamma(a + b + c + 3) / float(a + b + c + 3)

proc sums(p: Powers): Array {.raises: ArrayError.} =
  ## Each product times each other, added up over the ball.
  var all = newSeq[float](p.len * p.len)
  for i in 0 ..< p.len:
    for j in 0 ..< p.len: all[i * p.len + j] = overBall(p.a[i] + p.a[j], p.b[i] + p.b[j], p.c[i] + p.c[j])
  reshape(asarray(all), [p.len, p.len])

proc slope(p: Powers; axis: int): Array {.raises: ArrayError.} =
  ## The table that turns a polynomial into its slope along an axis: `row ∙ table`.
  var all = newSeq[float](p.len * p.len)
  for k in 0 ..< p.len:
    var e = [p.a[k], p.b[k], p.c[k]]
    if e[axis] == 0: continue
    let times = float(e[axis])
    e[axis] = e[axis] - 1
    all[k * p.len + p.find(e[0], e[1], e[2])] = times
  reshape(asarray(all), [p.len, p.len])

proc candidates(p: Powers): Array {.raises: ArrayError.} =
  ## Fields that stand still at the glass: 1 − x² − y² − z² times one product, in one of the three parts.
  let few = p.first[within + 1]
  var all = newSeq[float](3 * few * 3 * p.len)
  for part in 0 .. 2:
    for k in 0 ..< few:
      let row = (part * few + k) * 3 * p.len + part * p.len
      all[row + k] = 1.0
      all[row + p.find(p.a[k] + 2, p.b[k], p.c[k])] = -1.0
      all[row + p.find(p.a[k], p.b[k] + 2, p.c[k])] = -1.0
      all[row + p.find(p.a[k], p.b[k], p.c[k] + 2)] = -1.0
  reshape(asarray(all), [3 * few, 3, p.len])

proc crossed*(axis: int): Array {.raises: ArrayError.} =
  ## The table of a turn about an axis: `table ∙ v` is the axis times v, as a cross product.
  case axis
  of 0: asarray([[0.0, 0.0, 0.0], [0.0, 0.0, -1.0], [0.0, 1.0, 0.0]])
  of 1: asarray([[0.0, 0.0, 1.0], [0.0, 0.0, 0.0], [-1.0, 0.0, 0.0]])
  else: asarray([[0.0, -1.0, 0.0], [1.0, 0.0, 0.0], [0.0, 0.0, 0.0]])

proc crossed*(turning: Array): Array {.raises: ArrayError.} =
  ## The same for a turn about any axis, as fast as `turning` is long.
  turning[0] * crossed(0) + turning[1] * crossed(1) + turning[2] * crossed(2)

proc inBall*(fields, others, sums: Array): Array {.raises: ArrayError.} =
  ## Each field times each other, arrow by arrow, added up over the ball.
  let (n, m) = (shape(fields)[0], shape(others)[0])
  reshape(fields ∙ sums, [n, -1]) ∙ reshape(others, [m, -1]).T

proc swirlsOf*(p: Powers): tuple[swirls, fades: Array] {.raises: ArrayError.} =
  ## The swirls of a ball, the slowest to die away first.
  let (weight, still) = (sums(p), candidates(p))
  let slopes = [slope(p, 0), slope(p, 1), slope(p, 2)]
  # what piles up in each candidate; the mixtures where nothing does are the last rows of Vh
  let piles = still[_, 0, _] ∙ slopes[0] + still[_, 1, _] ∙ slopes[1] + still[_, 2, _] ∙ slopes[2]
  let (_, s, vh) = svd(piles.T)
  let kept = toInt(sum(astype(s > 1e-9 * s[0], dtInt64)))
  let free = tensordot(vh[kept .. _, _], still, axes = 1)
  # how much each holds, and how much it rubs
  let holds = inBall(free, free, weight)
  var rubs = zeros(shape(holds))
  for d in slopes: rubs = rubs + inBall(free ∙ d, free ∙ d, weight)
  # the mixtures that only shrink
  let back = inv(cholesky(holds))
  let (fades, mix) = eigh(back ∙ rubs ∙ back.T)
  (tensordot(mix.T ∙ back, free, axes = 1), fades)

proc legendre(n: int): tuple[x, w: Array] {.raises: ArrayError.} =
  ## Points and weights that add up a polynomial from −1 to 1 with no error up to the power 2n − 1 (Golub and Welsch, 1969).
  var side = newSeq[float](n * n)
  for k in 1 ..< n:
    let b = float(k) / sqrt(4.0 * float(k * k) - 1.0)
    side[k * n + k - 1] = b
    side[(k - 1) * n + k] = b
  let (x, v) = eigh(reshape(asarray(side), [n, n]))
  (x, 2.0 * v[0, _] * v[0, _])

proc places*(): tuple[x, w: Array] {.raises: ArrayError.} =
  ## Points in the ball and their weights, enough to add up three swirls multiplied together with no error.
  const n = (3 * highest) div 2 + 1
  const about = 3 * highest + 1
  let (s, ws) = legendre(n)
  let (r, wr) = ((s + 1.0) / 2.0, ws / 2.0 * ((s + 1.0) / 2.0) ^ 2.0)
  let turn = arange(about) * (2.0 * PI / float(about))
  let flat = sqrt(1.0 - s * s)
  let ring = reshape(r[_, newaxis] * flat, [n, n, 1])
  let x = stack([broadcastTo(ring * cos(turn), [n, n, about]), broadcastTo(ring * sin(turn), [n, n, about]),
                 broadcastTo(reshape(r[_, newaxis] * s, [n, n, 1]), [n, n, about])], axis = -1)
  let w = broadcastTo(reshape(wr[_, newaxis] * ws, [n, n, 1]) * (2.0 * PI / float(about)), [n, n, about])
  (reshape(x, [-1, 3]).T, reshape(w, [-1]))

proc slopesOf(p: Powers; swirls: Array): Array {.raises: ArrayError.} =
  let m = shape(swirls)[0]
  reshape(concat([swirls, swirls ∙ slope(p, 0), swirls ∙ slope(p, 1), swirls ∙ slope(p, 2)], axis = 1), [m, -1])

proc newWater*(): Water {.raises: ArrayError.} =
  ## Everything but `carry`, which takes longer: `carryOf` makes it, a swirl at a time.
  let p = powersTo(highest)
  let (swirls, fades) = swirlsOf(p)
  let (m, weight) = (shape(swirls)[0], sums(p))
  # a turn as a whole about each axis, as polynomials: only x, y and z
  var whole: seq[Array] = @[]
  var round: seq[Array] = @[]
  for axis in 0 .. 2:
    whole.add concat([zeros([3, 1]), crossed(axis), zeros([3, p.len - 4])], axis = 1)
    # twice the turn times the water, as a cross product
    round.add -2.0 * inBall(swirls, crossed(axis) ∙ swirls, weight)
  Water(powers: p, swirls: swirls, fades: fades, turned: inBall(swirls, stack(whole), weight), round: stack(round),
        carry: zeros([m, m * m]), slopes: slopesOf(p, swirls))

type Carrying* = object
  ## What `carryOf` needs for every swirl.
  arrows, along: Array

proc startCarry*(w: Water): Carrying {.raises: ArrayError.} =
  let m = shape(w.swirls)[0]
  let (x, weight) = places()
  let q = size(weight)
  let here = w.powers.at(x)
  # (part or slope, place, swirl)
  let all = here.T ∙ matrixTranspose(reshape(w.slopes, [m, 12, w.powers.len]).permuteDims([1, 0, 2]))
  Carrying(arrows: all[0 .. 2, _, _] * reshape(weight, [1, q, 1]), along: all)

proc carryOf*(w: var Water; by: Carrying; j: int) {.raises: ArrayError.} =
  ## What the swirl `j` does to each other one when it carries it along, seen as a mixture of swirls.
  let m = shape(w.swirls)[0]
  let q = shape(by.arrows)[1]
  let u = by.along[0 .. 2, _, j .. j]
  # arrow of j times the slopes of each k: (part, place, k)
  let moved = u[0 .. 0, _, _] * by.along[3 .. 5, _, _] + u[1 .. 1, _, _] * by.along[6 .. 8, _, _] + u[2 .. 2, _, _] * by.along[9 .. 11, _, _]
  let table = reshape(by.arrows, [3 * q, m]).T ∙ reshape(moved, [3 * q, m])
  w.carry[_, j * m .. (j + 1) * m - 1] = -table

proc complete*(w: var Water) {.raises: ArrayError.} =
  let by = w.startCarry
  for j in 0 ..< shape(w.swirls)[0]: w.carryOf(by, j)

proc change*(w: Water; much, turning: Array): Array {.raises: ArrayError.} =
  ## How fast each number changes: the water carries itself along, and it is seen from a glass that turns.
  let m = size(much)
  reshape(much ∙ reshape(w.carry, [m, m, m]), [m, m]) ∙ much + tensordot(turning, w.round, axes = 1) ∙ much

proc flow*(w: Water; much, here: Array): tuple[u, slopes: Array] {.raises: ArrayError.} =
  ## The arrows of the water at some points, and how they change around them: `here` is `powers.at(points)`.
  let all = reshape(much ∙ w.slopes, [12, w.powers.len]) ∙ here
  (all[0 .. 2, _], all[3 .. _, _])

proc pushed*(w: Water; here, forces: Array): Array {.raises: ArrayError.} =
  ## What forces at some points add to each number: the same table as in `flow`, the other way round.
  let m = shape(w.swirls)[0]
  reshape(w.swirls, [m, -1]) ∙ reshape(forces ∙ here.T, [-1])

proc after*(w: Water; much, turning: Array; seconds, sticky: float): Array {.raises: ArrayError.} =
  ## The water a moment later, if nothing else touches it. The faster it moves, the smaller the steps.
  let haste = seconds * (2.0 * toFloat(vectorNorm(turning)) + 4.0 * toFloat(vectorNorm(much)))
  let steps = max(1, min(6, int(haste * 2.0) + 1))
  let part = seconds / float(steps)
  let fade = exp(w.fades * (-sticky * part))
  result = much
  for i in 1 .. steps:
    let half = result + w.change(result, turning) * (part / 2.0)
    result = (result + w.change(half, turning) * part) * fade
