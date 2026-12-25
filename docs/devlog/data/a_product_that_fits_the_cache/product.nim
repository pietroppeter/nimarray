## The matrix product of two tables of floats, from the definition to the way of Goto, BLIS and Mamy Ratsimbazafy's
## Laser, one idea at a time. Written for this post in plain Nim, and compiled by Nim 2, by Nimony and for JavaScript.
## The ideas are theirs, the lines are ours: nothing is copied from Laser.
##
## `x` is n by k, `y` is k by m and the answer `z` is n by m; in each, the rows lie one after the other. Every way adds
## the products of an item in the same order, the first to the last, so all of them give the same bits.
import nimarray/compat/rows

const
  Deep* {.intdefine.} = 256  ## how many steps of `k` go in a block
  High* {.intdefine.} = 96   ## how many rows of `x` go in a block

when not defined(nimony):
  {.push checks: off.}

proc byColumns*(n, k, m: int; x, y, z: Row[float]) =
  ## The definition: each item is a row of `x` times a column of `y`.
  for r in 0 ..< n:
    for c in 0 ..< m:
      var sum = 0.0
      for i in 0 ..< k:
        sum = sum + x[r * k + i] * y[i * m + c]
      z[r * m + c] = sum

proc byRows*(n, k, m: int; x, y, z: Row[float]) =
  ## The same three loops, the last two exchanged: `y` is read along its rows.
  for at in 0 ..< n * m: z[at] = 0.0
  for r in 0 ..< n:
    for i in 0 ..< k:
      let a = x[r * k + i]
      for c in 0 ..< m:
        z[r * m + c] = z[r * m + c] + a * y[i * m + c]

# ---- blocks, and copies in the order in which they are read

proc packLeft*(x: Row[float]; at, k, rows, steps, tall: int; into: Row[float]) {.inline.} =
  ## Copies a block of `x` in slices of `tall` rows. In a slice, the numbers of one step lie together.
  var to = 0
  var r = 0
  while r < rows:
    for i in 0 ..< steps:
      for t in 0 ..< tall:
        into[to] = (if r + t < rows: x[at + (r + t) * k + i] else: 0.0)
        to = to + 1
    r = r + tall

proc packRight*(y: Row[float]; at, m, steps, wide: int; into: Row[float]) {.inline.} =
  ## Copies `steps` rows of `y` in slices of `wide` columns. In a slice, the numbers of one step lie together.
  var to = 0
  var c = 0
  while c < m:
    for i in 0 ..< steps:
      for t in 0 ..< wide:
        into[to] = (if c + t < m: y[at + i * m + c + t] else: 0.0)
        to = to + 1
    c = c + wide

type Kernel* = concept
  ## A small product: `steps` steps for one tile of the answer, added to what `z` has there. The first number of `x` is
  ## at `xAt`, the next row of it `xDown` further and the next step `xStep` further; the same for `y` and `z`.
  proc kernel(which: Self; steps: int; x: Row[float]; xAt, xDown, xStep: int; y: Row[float]; yAt, yStep: int;
              z: Row[float]; zAt, zDown: int)

proc inBlocks*[K: Kernel](which: K; tall, wide, n, k, m: int; x, y, z: Row[float]) {.inline.} =
  ## The whole product, around a kernel that makes `tall` by `wide` items of the answer at a time.
  mixin kernel
  for at in 0 ..< n * m: z[at] = 0.0
  var left = unwritten[float]((min(High, n) + tall) * min(Deep, k))
  var right = unwritten[float]((m + wide) * min(Deep, k))
  var spare = newSeq[float](tall * wide)
  let xs = rowToWrite(left)
  let ys = rowToWrite(right)
  let edge = rowToWrite(spare)
  var i = 0
  while i < k:                                              # a block of steps
    let steps = min(Deep, k - i)
    packRight(y, i * m, m, steps, wide, ys)
    var r = 0
    while r < n:                                            # a block of rows of x
      let rows = min(High div tall * tall, n - r)
      packLeft(x, r * k + i, k, rows, steps, tall, xs)
      var c = 0
      while c < m:                                          # a slice of y
        var q = 0
        while q < rows:                                     # a slice of x: one tile of the answer
          let at = (r + q) * m + c
          if q + tall <= rows and c + wide <= m:
            kernel(which, steps, xs, q * steps, 1, tall, ys, c * steps, wide, z, at, m)
          else:
            # a tile that hangs over the edge is made aside, and the part inside is copied
            for a in 0 ..< min(tall, rows - q):
              for b in 0 ..< min(wide, m - c): edge[a * wide + b] = z[at + a * m + b]
            kernel(which, steps, xs, q * steps, 1, tall, ys, c * steps, wide, edge, 0, wide)
            for a in 0 ..< min(tall, rows - q):
              for b in 0 ..< min(wide, m - c): z[at + a * m + b] = edge[a * wide + b]
          q = q + tall
        c = c + wide
      r = r + High div tall * tall
    i = i + Deep

proc inPlace*[K: Kernel](which: K; tall, wide, deep, high, n, k, m: int; x, y, z: Row[float]) {.inline.} =
  ## The same without the copies: the kernel reads `x` and `y` where they lie. For the comparison only.
  mixin kernel
  for at in 0 ..< n * m: z[at] = 0.0
  let nTiles = n - n mod tall
  let mTiles = m - m mod wide
  var i = 0
  while i < k:
    let steps = min(deep, k - i)
    var r = 0
    while r < nTiles:
      let rows = min(high div tall * tall, nTiles - r)
      var c = 0
      while c < mTiles:
        var q = r
        while q < r + rows:
          kernel(which, steps, x, q * k + i, k, 1, y, i * m + c, m, z, q * m + c, m)
          q = q + tall
        c = c + wide
      r = r + rows
    for r in 0 ..< n:                                       # what no tile covers
      for s in i ..< i + steps:
        let a = x[r * k + s]
        for c in (if r < nTiles: mTiles else: 0) ..< m: z[r * m + c] = z[r * m + c] + a * y[s * m + c]
    i = i + deep

# ---- the kernel in plain Nim

const
  Tall* {.intdefine.} = 4    ## rows of the answer made at once
  Wide* {.intdefine.} = 8    ## columns of the answer made at once

type Plain* = object    ## the kernel written in loops, for the C compiler to make fast

proc kernel*(which: Plain; steps: int; x: Row[float]; xAt, xDown, xStep: int; y: Row[float]; yAt, yStep: int;
             z: Row[float]; zAt, zDown: int) {.inline.} =
  ## A tile of the answer is taken out of `z`, stays in the processor's registers for all the steps,
  ## and is put back. `xDown` is the way to the next row of `x`, `xStep` and `yStep` to the next step.
  var t {.noinit.}: array[Tall, array[Wide, float]]
  for r in 0 ..< Tall:
    for c in 0 ..< Wide: t[r][c] = z[zAt + r * zDown + c]
  var i = xAt
  var j = yAt
  for step in 0 ..< steps:
    for r in 0 ..< Tall:
      let a = x[i + r * xDown]
      for c in 0 ..< Wide: t[r][c] = t[r][c] + a * y[j + c]
    i = i + xStep
    j = j + yStep
  for r in 0 ..< Tall:
    for c in 0 ..< Wide: z[zAt + r * zDown + c] = t[r][c]

proc plainBlocks*(n, k, m: int; x, y, z: Row[float]) = inBlocks(Plain(), Tall, Wide, n, k, m, x, y, z)

when not defined(nimony):
  {.pop.}
