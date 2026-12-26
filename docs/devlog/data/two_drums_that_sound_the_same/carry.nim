## The proof that two drums have the same tones, as a table: each triangle of the second drum gets a few triangles of the first, added or
## taken away, so that every way the first drum can move becomes a way the second can. This is the *transplantation*
## of Buser, Conway, Doyle and Semmler, who found the signs by hand.
import nimarray
import drums

type Signs* = seq[seq[int]]   ## a row for each triangle of the second drum, a column for each of the first: 1, -1 or 0

proc signs*(a, b: Folds; copies, start: int): Signs {.raises: ArrayError.} =
  ## Starts with one triangle of the first drum in triangle 0 of the second, and adds what each side asks for until nothing is missing.
  ## Over an edge of the drum a movement goes on as its own mirror image with the opposite sign.
  result = @[]
  for t in 0 ..< copies:
    var row: seq[int] = @[]
    for s in 0 ..< copies: row.add 0
    result.add row
  var todo = @[[0, start, 1]]
  var k = 0
  while k < todo.len:
    let (t, s, sign) = (todo[k][0], todo[k][1], todo[k][2])
    k = k + 1
    if result[t][s] == sign: continue
    if result[t][s] != 0: fail("a triangle is wanted with both signs")
    result[t][s] = sign
    for side in 0 .. 2:
      let (nextT, nextS) = (b.other(side, t), a.other(side, s))
      # the first drum ends here: its movement goes on upside down. The second ends here: it must be upside down
      let flips = (nextS == s) != (nextT == t)
      todo.add [nextT, nextS, (if flips: -sign else: sign)]

proc area(a, b, c: Spot): int = (b.i - a.i) * (c.j - a.j) - (b.j - a.j) * (c.i - a.i)

proc carry*(a, b: Drum; signs: Signs): Array {.raises: ArrayError.} =
  ## The same for the points: a row for each point of `b`, a column for each point of `a`. `carry ∙ movement of a` is a movement of `b`.
  let (bi, bj) = (toInts(b.i), toInts(b.j))
  result = zeros([b.points, a.points], dtype = dtInt64, backend = backend(a.i))
  var done: seq[bool] = @[]
  for p in bi: done.add false
  for t in 0 ..< b.triangles.len:
    let u = b.triangles[t]
    let here = toBools(inside(u, b.i, b.j))
    for p in 0 ..< bi.len:
      if not here[p] or done[p]: continue
      done[p] = true
      let at = spot(bi[p], bj[p])
      # how near each corner of the triangle the point is, in whole numbers that add up to `whole`
      let whole = area(u[0], u[1], u[2])
      let near = [area(at, u[1], u[2]), area(u[0], at, u[2]), area(u[0], u[1], at)]
      for s in 0 ..< a.triangles.len:
        if signs[t][s] == 0: continue
        let v = a.triangles[s]
        let (i, j) = ((near[0] * v[0].i + near[1] * v[1].i + near[2] * v[2].i) div whole,
                      (near[0] * v[0].j + near[1] * v[1].j + near[2] * v[2].j) div whole)
        let same = a.i == i and a.j == j
        result[p, _] = result[p, _] + signs[t][s] * astype(same, dtInt64)
