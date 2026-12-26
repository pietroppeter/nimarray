## Internal: systems of equations, on one table of numbers, in plain Nim. `decompositions.nim` has the functions a program calls;
## here a table is a `Grid` of `factors.nim`, rows of floats, and everything is done in its place.
##
## A table is made a triangle by Gauss's elimination, with the largest number of a column brought up before it is divided
## by (`triangles`), or, when it is symmetric and positive, by Cholesky's half of the work (`halves`). A triangle is then solved a row at a
## time. Each of these cuts its table in two and calls itself on the halves, until 16 columns are left: what stands between the
## halves is always a product and a subtraction, and a large product is the library's own matrix product, on the CPU
## backend. So nearly all the work of a large table is done by the fastest loop there is.
##
## Real and complex tables share the code: `w` is how many floats a number takes. A product of complex tables is one product of real ones
## (`minusProduct`). Who calls has divided the table by a power of two, so that its largest number is near one.
import std/math
import compat/[rows, failing, handing]
import dtypes, values, backend, functions, factors
include compat/canfail

when not defined(nimony) and (defined(release) or defined(danger)):
  {.push checks: off.}                 # as in `factors.nim`: the tests run every hard table with the checks on

const few = 16
  ## A table of up to this many columns is not cut in two.
const fromProduct = 20_000
  ## From this many multiplications on, a product is worth the copies that hand it to the backend.

type
  Place = object
    ## Where a block of a table starts: the row of floats it lies in, the place of its first float, and how many floats further
    ## its next row is.
    x: Row[float]
    o, s: int

proc at(p: Place; r, c, w: int): Place {.inline.} =
  ## The block that starts `r` rows down and `c` columns to the right.
  hand(result, Place(x: p.x, o: p.o + r * p.s + c * w, s: p.s))

proc whole(a: var Grid): Place =
  hand(result, Place(x: rowToWrite(a.at), o: 0, s: a.cols * a.w))

proc over(re, im: var float; pr, pi: float; w: int) {.inline.} =
  ## A number divided by another, `pr + pi i`: by its larger part first, so that no square of a small number is asked for.
  if w == 1: re = re / pr
  elif abs(pr) >= abs(pi):
    let t = pi / pr
    let d = pr + pi * t
    let a = (re + im * t) / d
    im = (im - re * t) / d
    re = a
  else:
    let t = pr / pi
    let d = pr * t + pi
    let a = (re * t + im) / d
    im = (im * t - re) / d
    re = a

proc rowOver(b: Place; r, m: int; p: Place; c, w: int) =
  ## Row `r` of `b`, `m` numbers, divided by the number `c` of the diagonal of `p`.
  let q = p.o + c * p.s + c * w
  let pr = p.x[q]
  let start = b.o + r * b.s
  var k = start
  if w == 1:
    while k < start + m:
      b.x[k] = b.x[k] / pr
      k = k + 1
  else:
    let pi = p.x[q + 1]
    while k < start + 2 * m:
      var re = b.x[k]
      var im = b.x[k + 1]
      over(re, im, pr, pi, w)
      b.x[k] = re
      b.x[k + 1] = im
      k = k + 2

proc minusProduct(z, x, y: Place; rows, steps, cols, w: int) {.canFail.} =
  ## z = z - x y, where `x` has `steps` columns and `y` as many rows.
  ##
  ## A complex product is a real one with more numbers: a row of `x` stays as it lies, real part and imaginary part in turn, and every row
  ## of `y` becomes two, itself and itself times i. The row of the answer is then real and imaginary parts in turn as well.
  if rows == 0 or steps == 0 or cols == 0: return
  if rows * steps * cols * w * w < fromProduct:
    var r = 0
    while r < rows:
      var k = 0
      while k < steps:
        let q = x.o + r * x.s + k * w
        addTimes(z.x, z.o + r * z.s, y.x, y.o + k * y.s, cols * w, w, -x.x[q], (if w == 2: -x.x[q + 1] else: 0.0))
        k = k + 1
      r = r + 1
    return
  let inner = steps * w
  let wide = cols * w
  var left = emptyValues(dtFloat64, @[rows, inner])
  hand(left.f, unwritten[float](rows * inner))
  var right = emptyValues(dtFloat64, @[inner, wide])
  hand(right.f, unwritten[float](inner * wide))
  let a = rowToWrite(left.f)
  let b = rowToWrite(right.f)
  var r = 0
  while r < rows:
    let source = x.o + r * x.s
    var c = 0
    while c < inner:
      a[r * inner + c] = x.x[source + c]
      c = c + 1
    r = r + 1
  var k = 0
  while k < steps:
    let source = y.o + k * y.s
    let to = k * w * wide
    var c = 0
    while c < wide:
      b[to + c] = y.x[source + c]
      c = c + 1
    if w == 2:
      c = 0
      while c < wide:
        b[to + wide + c] = -y.x[source + c + 1]
        b[to + wide + c + 1] = y.x[source + c]
        c = c + 2
    k = k + 1
  var made = emptyValues(dtFloat64, @[])
  hand(made, values(matmul(asarray(left, bkCpu), asarray(right, bkCpu))))
  let p = rowOf(made.f)
  r = 0
  while r < rows:
    let to = z.o + r * z.s
    var c = 0
    while c < wide:
      z.x[to + c] = z.x[to + c] - p[r * wide + c]
      c = c + 1
    r = r + 1

# ---------------------------------------------------------------------------------------------
# triangles

proc downOne(l, b: Place; n, w: int; ones: bool) =
  ## `down` for one column, whose numbers follow each other: each is what is left when the known ones are taken away.
  var r = 0
  while r < n:
    var re = 0.0
    var im = 0.0
    along(l.x, l.o + r * l.s, b.x, b.o, r * w, w, false, re, im)
    b.x[b.o + r * w] = b.x[b.o + r * w] - re
    if w == 2: b.x[b.o + r * w + 1] = b.x[b.o + r * w + 1] - im
    if not ones: rowOver(b, r, 1, l, r, w)
    r = r + 1

proc down(l, b: Place; n, m, w: int; ones: bool) {.canFail.} =
  ## Solves L X = B in the place of B, `n` rows and `m` columns, for a triangle L with nothing above its diagonal. With `ones` the diagonal
  ## is taken as ones, whatever is written there.
  if m == 1 and b.s == w: downOne(l, b, n, w, ones)
  elif n <= few:
    var r = 0
    while r < n:
      var k = 0
      while k < r:
        let q = l.o + r * l.s + k * w
        addTimes(b.x, b.o + r * b.s, b.x, b.o + k * b.s, m * w, w, -l.x[q], (if w == 2: -l.x[q + 1] else: 0.0))
        k = k + 1
      if not ones: rowOver(b, r, m, l, r, w)
      r = r + 1
  else:
    let h = n div 2
    down(l, b, h, m, w, ones)
    minusProduct(at(b, h, 0, w), at(l, h, 0, w), b, n - h, h, m, w)
    down(at(l, h, h, w), at(b, h, 0, w), n - h, m, w, ones)

proc up(u, b: Place; n, m, w: int; ones: bool) {.canFail.} =
  ## Solves U X = B in the place of B, for a triangle U with nothing under its diagonal: from the last row to the first. `ones` as in `down`.
  if n <= few or (m == 1 and b.s == w):
    var r = n - 1
    while r >= 0:
      if m == 1 and b.s == w:
        var re = 0.0
        var im = 0.0
        along(u.x, u.o + r * u.s + (r + 1) * w, b.x, b.o + (r + 1) * w, (n - r - 1) * w, w, false, re, im)
        b.x[b.o + r * w] = b.x[b.o + r * w] - re
        if w == 2: b.x[b.o + r * w + 1] = b.x[b.o + r * w + 1] - im
      else:
        var k = r + 1
        while k < n:
          let q = u.o + r * u.s + k * w
          addTimes(b.x, b.o + r * b.s, b.x, b.o + k * b.s, m * w, w, -u.x[q], (if w == 2: -u.x[q + 1] else: 0.0))
          k = k + 1
      if not ones: rowOver(b, r, m, u, r, w)
      r = r - 1
  else:
    let h = n div 2
    up(at(u, h, h, w), at(b, h, 0, w), n - h, m, w, ones)
    minusProduct(b, at(u, 0, h, w), at(b, h, 0, w), h, n - h, m, w)
    up(u, b, h, m, w, ones)

proc substituted*(t, b: var Grid; lower, ones: bool) {.canFail.} =
  ## The X for which T X = B, in the place of B, for a triangle T: only its `lower` half is read, or only its upper one. `T` is not changed.
  let p = whole(t)
  let z = whole(b)
  if lower: down(p, z, b.rows, b.cols, b.w, ones)
  else: up(p, z, b.rows, b.cols, b.w, ones)

# ---------------------------------------------------------------------------------------------
# elimination

type
  Triangles* = object
    ## A table as the product of two triangles, once its rows are in another order. Both lie in `t`: on and above its diagonal the
    ## upper one, below it the lower one, whose diagonal is ones and is not written. Row `k` was row `order[k]`.
    t*: Grid
    order*: seq[int]
    odd*: bool        ## whether the rows were swapped an odd number of times
    broken*: bool     ## whether a column had nothing left to divide by: the table has no inverse

proc eliminate(a: Place; n, first, width, w: int; order: var seq[int]; odd: var bool): bool {.canFail.} =
  ## Columns `first ..< first + width`, from row `first` down; the rows are swapped whole. False when there is nothing to divide by.
  let stop = first + width
  if width <= few:
    var c = first
    while c < stop:
      var best = c
      var most = -1.0
      var r = c
      while r < n:
        let q = a.o + r * a.s + c * w
        let size = if w == 1: abs(a.x[q]) else: abs(a.x[q]) + abs(a.x[q + 1])
        if size > most or size != size:
          most = size
          best = r
          if size != size: break
        r = r + 1
      if most == 0.0: return false
      if best != c:
        var k = 0
        while k < a.s:
          let held = a.x[a.o + c * a.s + k]
          a.x[a.o + c * a.s + k] = a.x[a.o + best * a.s + k]
          a.x[a.o + best * a.s + k] = held
          k = k + 1
        let held = order[c]
        order[c] = order[best]
        order[best] = held
        odd = not odd
      let p = a.o + c * a.s + c * w
      let pr = a.x[p]
      let pi = if w == 2: a.x[p + 1] else: 0.0
      let rest = (stop - c - 1) * w
      r = c + 1
      while r < n:
        let q = a.o + r * a.s + c * w
        var re = a.x[q]
        var im = if w == 2: a.x[q + 1] else: 0.0
        if re != 0.0 or im != 0.0:
          over(re, im, pr, pi, w)
          a.x[q] = re
          if w == 2: a.x[q + 1] = im
          addTimes(a.x, q + w, a.x, p + w, rest, w, -re, -im)
        r = r + 1
      c = c + 1
    return true
  let h = width div 2
  if not eliminate(a, n, first, h, w, order, odd): return false
  let mid = first + h
  let right = at(a, first, mid, w)
  down(at(a, first, first, w), right, h, stop - mid, w, true)
  minusProduct(at(a, mid, mid, w), at(a, mid, first, w), right, n - mid, h, stop - mid, w)
  result = eliminate(a, n, mid, stop - mid, w, order, odd)

proc triangles*(a: Grid): Triangles {.canFail.} =
  ## The two triangles of a square table.
  result = Triangles(t: Grid(rows: 0, cols: 0, w: a.w, at: @[]), order: @[], odd: false, broken: false)
  hand(result.t, copied(a))
  var k = 0
  while k < a.rows:
    result.order.add k
    k = k + 1
  let p = whole(result.t)
  var odd = false
  result.broken = not eliminate(p, a.rows, 0, a.rows, a.w, result.order, odd)
  result.odd = odd

proc solved*(f: var Triangles; b: Grid): Grid {.canFail.} =
  ## The X for which the table times X is `b`.
  let m = b.cols
  let w = b.w
  hand(result, newGrid(b.rows, m, w))
  let y = rowToWrite(result.at)
  let x = rowOf(b.at)
  var r = 0
  while r < b.rows:
    let source = f.order[r] * m * w
    var k = 0
    while k < m * w:
      y[r * m * w + k] = x[source + k]
      k = k + 1
    r = r + 1
  let t = whole(f.t)
  let z = whole(result)
  down(t, z, b.rows, m, w, true)
  up(t, z, b.rows, m, w, false)

proc determinant*(f: Triangles; re, im: var float; power: var int) =
  ## The product of the diagonal, as `re + im i` times two to the `power`: the parts stay near one, so that no product is
  ## infinite, or nothing, on its way.
  re = 1.0
  im = 0.0
  power = 0
  if f.broken:
    re = 0.0
    return
  if f.odd: re = -1.0
  let n = f.t.rows
  let w = f.t.w
  var k = 0
  while k < n:
    let q = (k * n + k) * w
    var pr = f.t.at[q]
    var pi = if w == 2: f.t.at[q + 1] else: 0.0
    var top = max(abs(pr), abs(pi))
    if top - top != 0.0 or top == 0.0:       # a NaN or an infinity in the table
      re = re * pr
      im = im + pi
      return
    while top >= 1.5:
      top = top * 0.5
      pr = pr * 0.5
      pi = pi * 0.5
      power = power + 1
    while top < 0.75:
      top = top * 2.0
      pr = pr * 2.0
      pi = pi * 2.0
      power = power - 1
    if w == 1: re = re * pr
    else:
      let held = re * pr - im * pi
      im = re * pi + im * pr
      re = held
    top = max(abs(re), abs(im))
    while top >= 1.5:
      top = top * 0.5
      re = re * 0.5
      im = im * 0.5
      power = power + 1
    while top < 0.75:
      top = top * 2.0
      re = re * 2.0
      im = im * 2.0
      power = power - 1
    k = k + 1

# ---------------------------------------------------------------------------------------------
# a symmetric table, by half the work

proc turnedPart(l: Place; rows, cols, w: int): Grid =
  ## A block with its rows for columns, and each number's conjugate.
  hand(result, newGrid(cols, rows, w))
  let y = rowToWrite(result.at)
  var r = 0
  while r < rows:
    var c = 0
    while c < cols:
      let p = l.o + r * l.s + c * w
      let q = (c * rows + r) * w
      y[q] = l.x[p]
      if w == 2: y[q + 1] = -l.x[p + 1]
      c = c + 1
    r = r + 1

proc halve(a: Place; n, w: int): bool {.canFail.} =
  ## The lower half of a table becomes the L of L Lᴴ. False when the table is not positive.
  if n <= few:
    var r = 0
    while r < n:
      let row = a.o + r * a.s
      var c = 0
      while c <= r:
        var re = 0.0
        var im = 0.0
        along(a.x, a.o + c * a.s, a.x, row, c * w, w, true, re, im)
        let left = a.x[row + c * w] - re
        if c == r:
          if not (left > 0.0) or left == Inf: return false
          a.x[row + c * w] = sqrt(left)
          if w == 2: a.x[row + c * w + 1] = 0.0
        else:
          let d = a.x[a.o + c * a.s + c * w]
          a.x[row + c * w] = left / d
          if w == 2: a.x[row + c * w + 1] = (a.x[row + c * w + 1] - im) / d
        c = c + 1
      r = r + 1
    return true
  let h = n div 2
  if not halve(a, h, w): return false
  # the block under the first half is the X of X Lᴴ = B. On its side that is L Xᴴ = Bᴴ, which goes along rows, and Xᴴ is
  # what the subtraction wants
  let below = at(a, h, 0, w)
  var t = newGrid(0, 0, w)
  hand(t, turnedPart(below, n - h, h, w))
  let turned = whole(t)
  down(a, turned, h, n - h, w, false)
  var c = 0
  while c < h:
    var r = 0
    while r < n - h:
      let p = below.o + r * below.s + c * w
      let q = (c * (n - h) + r) * w
      a.x[p] = turned.x[q]
      if w == 2: a.x[p + 1] = -turned.x[q + 1]
      r = r + 1
    c = c + 1
  # only the lower half is wanted: a strip of columns at a time, each from its diagonal down
  const strip = 64
  c = 0
  while c < n - h:
    let many = min(strip, n - h - c)
    minusProduct(at(a, h + c, h + c, w), at(a, h + c, 0, w), at(turned, 0, c, w), n - h - c, h, many, w)
    c = c + many
  result = halve(at(a, h, h, w), n - h, w)

proc halved*(a: var Grid): bool {.canFail.} =
  ## The lower half of `a` becomes the triangle L for which L Lᴴ is the table, and the rest zeros. False when there is none.
  if not halve(whole(a), a.rows, a.w): return false
  let x = rowToWrite(a.at)
  var r = 0
  while r < a.rows:
    var k = (r * a.cols + r + 1) * a.w
    while k < (r + 1) * a.cols * a.w:
      x[k] = 0.0
      k = k + 1
    r = r + 1
  result = true

when not defined(nimony) and (defined(release) or defined(danger)):
  {.pop.}
