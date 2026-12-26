## port-part-of: SRC/zhetd2.f, SRC/zlarfg.f, SRC/dsteqr.f, SRC/zgebd2.f, SRC/zgeqr2.f, SRC/dbdsqr.f, SRC/dlas2.f (LAPACK 3.12.0)
## Internal: the decompositions of one table of numbers, in plain Nim. `decompositions.nim` has the functions
## a program calls; here a table is a `Grid`, rows of floats, and an answer is made of grids and lists.
##
## The methods are LAPACK's plain ones, without its blocks: mirrors (Householder's) turn a table into
## one with two or three diagonals, and turns of two axes at a time (Givens') remove what is left beside the main one. What differs is the way
## the numbers lie. LAPACK walks down columns; here every loop walks along a row, so a
## list of vectors is kept as rows and turned over at the end.
##
## Real and complex tables share the code: `w` is how many floats a number takes. The turns are real in both
## cases, so they do not ask. Who calls has divided the table by a power of two, so that its largest number is near one, and
## knows that all of them are finite.
import std/math
import compat/[rows, failing, handing]
include compat/canfail

type
  Grid* = object
    ## A table, row after row. A number takes `w` floats: 1 when real, 2 when complex.
    rows*, cols*, w*: int
    at*: seq[float]

  Mirrors* = object
    ## The mirrors that turned a table into a simpler one, in the order they were used: mirror `k` is `1 - tau v vᴴ`, where `v` is row `k` of
    ## `v`, zero before `first + k`. `re` and `im` are the parts of each tau.
    v*: Grid
    first*: int
    re*, im*: seq[float]

const eps = 2.220446049250313e-16

# The indices here follow from a table's sides, and the tests run every hard table with the checks on. A release build leaves them
# out: on JavaScript each one is a call, and the loops took three times as long.
when not defined(nimony) and (defined(release) or defined(danger)):
  {.push checks: off.}

# On JavaScript an array that Nim copies is one whose numbers an engine keeps as objects, and a loop over it takes six times as long. So
# nothing here is assigned from a call: it is handed on (`hand`), and a table is copied by `copied`.

proc floats(n: int): seq[float] =
  ## `n` zeros, in an array that an engine keeps as plain floats.
  hand(result, unwritten[float](n))
  let r = rowToWrite(result)
  var k = 0
  while k < n:
    r[k] = 0.0
    k = k + 1

proc newGrid*(rows, cols, w: int): Grid =
  ## A table of zeros.
  result = Grid(rows: asPlace(rows), cols: asPlace(cols), w: asPlace(w), at: @[])
  hand(result.at, floats(rows * cols * w))

proc onesDown*(rows, cols, w: int): Grid =
  ## Ones on the diagonal.
  hand(result, newGrid(rows, cols, w))
  var k = 0
  while k < rows and k < cols:
    result.at[(k * cols + k) * w] = 1.0
    k = k + 1

proc copied*(a: Grid): Grid =
  ## Another table with the same numbers.
  result = Grid(rows: a.rows, cols: a.cols, w: a.w, at: @[])
  let n = a.rows * a.cols * a.w
  hand(result.at, unwritten[float](n))
  let x = rowOf(a.at)
  let y = rowToWrite(result.at)
  var k = 0
  while k < n:
    y[k] = x[k]
    k = k + 1

proc give(dest: var Grid; source: Grid) =
  ## `dest = source` without a copy of the numbers, also where `dest` is a `var` parameter.
  dest.rows = source.rows
  dest.cols = source.cols
  dest.w = source.w
  hand(dest.at, source.at)

proc turnedOver*(a: Grid; conjugate: bool): Grid =
  ## Rows for columns; with `conjugate`, each number's conjugate too.
  hand(result, newGrid(a.cols, a.rows, a.w))
  let x = rowOf(a.at)
  let y = rowToWrite(result.at)
  let sign = if conjugate: -1.0 else: 1.0
  var i = 0
  while i < a.rows:
    var j = 0
    if a.w == 1:
      while j < a.cols:
        y[j * a.rows + i] = x[i * a.cols + j]
        j = j + 1
    else:
      while j < a.cols:
        let p = 2 * (i * a.cols + j)
        let q = 2 * (j * a.rows + i)
        y[q] = x[p]
        y[q + 1] = sign * x[p + 1]
        j = j + 1
    i = i + 1

proc conjugate(a: var Grid) =
  if a.w == 2:
    var k = 1
    while k < a.at.len:
      a.at[k] = -a.at[k]
      k = k + 2

# ---------------------------------------------------------------------------------------------
# four loops along rows: `n` counts floats, not numbers

proc addTimes*(y: Row[float]; yo: int; x: Row[float]; xo, n, w: int; re, im: float) {.inline.} =
  ## y = y + a x, for a number a = re + im i.
  let yo = asPlace(yo)
  let xo = asPlace(xo)
  let n = asPlace(n)
  let w = asPlace(w)
  var k = 0
  if w == 1:
    while k < n:
      y[yo + k] = y[yo + k] + re * x[xo + k]
      k = k + 1
  else:
    while k < n:
      let p = x[xo + k]
      let q = x[xo + k + 1]
      y[yo + k] = y[yo + k] + (re * p - im * q)
      y[yo + k + 1] = y[yo + k + 1] + (re * q + im * p)
      k = k + 2

proc along*(x: Row[float]; xo: int; y: Row[float]; yo, n, w: int; conjugate: bool; re, im: var float) {.inline.} =
  ## The sum of the products of `x` (its conjugate, when asked) and `y`.
  let xo = asPlace(xo)
  let yo = asPlace(yo)
  let n = asPlace(n)
  let w = asPlace(w)
  var k = 0
  if w == 1:
    var a = 0.0
    var b = 0.0
    var c = 0.0
    var d = 0.0
    while k + 3 < n:            # four sums at once: a processor adds them side by side
      a = a + x[xo + k] * y[yo + k]
      b = b + x[xo + k + 1] * y[yo + k + 1]
      c = c + x[xo + k + 2] * y[yo + k + 2]
      d = d + x[xo + k + 3] * y[yo + k + 3]
      k = k + 4
    while k < n:
      a = a + x[xo + k] * y[yo + k]
      k = k + 1
    re = (a + b) + (c + d)
    im = 0.0
  else:
    var rr = 0.0
    var ii = 0.0
    var ri = 0.0
    var ir = 0.0
    while k < n:
      rr = rr + x[xo + k] * y[yo + k]
      ii = ii + x[xo + k + 1] * y[yo + k + 1]
      ri = ri + x[xo + k] * y[yo + k + 1]
      ir = ir + x[xo + k + 1] * y[yo + k]
      k = k + 2
    if conjugate:
      re = rr + ii
      im = ri - ir
    else:
      re = rr - ii
      im = ri + ir

proc turn(a: Row[float]; xo, yo, n: int; c, s: float) {.inline.} =
  ## Turns two rows towards each other: x = c x + s y, y = c y - s x.
  let xo = asPlace(xo)
  let yo = asPlace(yo)
  let n = asPlace(n)
  var k = 0
  while k < n:
    let x = a[xo + k]
    let y = a[yo + k]
    a[xo + k] = c * x + s * y
    a[yo + k] = c * y - s * x
    k = k + 1

proc turnFor(f, g: float; c, s, r: var float) {.inline.} =
  ## The turn that takes (f, g) to (r, 0). It divides by the larger of the two before it squares.
  if g == 0.0:
    c = 1.0
    s = 0.0
    r = f
  elif f == 0.0:
    c = 0.0
    s = 1.0
    r = g
  else:
    let top = max(abs(f), abs(g))
    let x = f / top
    let y = g / top
    let d = sqrt(x * x + y * y)
    c = x / d
    s = y / d
    r = d * top

# ---------------------------------------------------------------------------------------------
# mirrors

proc newMirrors(count, length, first, w: int): Mirrors =
  result = Mirrors(v: Grid(rows: 0, cols: 0, w: w, at: @[]), first: first, re: @[], im: @[])
  hand(result.v, newGrid(count, length, w))
  hand(result.re, floats(count))
  hand(result.im, floats(count))

proc give(dest: var Mirrors; source: Mirrors) =
  give(dest.v, source.v)
  dest.first = source.first
  hand(dest.re, source.re)
  hand(dest.im, source.im)

proc aim(m: var Mirrors; k: int): float =
  ## Row `k` of `m.v` holds a vector x. Makes it the mirror whose conjugate transpose takes x to (beta, 0, 0, ...), and gives beta,
  ## a real number of the sign that loses no digits: the other one than x's first.
  let w = m.v.w
  let n = m.v.cols
  let v = rowToWrite(m.v.at)
  let start = (k * n + m.first + k) * w
  let stop = (k + 1) * n * w
  if start >= stop: return 0.0
  var top = 0.0
  var j = start
  while j < stop:
    top = max(top, abs(v[j]))
    j = j + 1
  # the square of a very small number is nothing: such a vector is looked at closer
  let closer = top < 1.0e-140 and top > 0.0
  if closer:
    j = start
    while j < stop:
      v[j] = v[j] * 1.0e200
      j = j + 1
  var rest = 0.0
  j = start + w
  while j < stop:
    rest = rest + v[j] * v[j]
    j = j + 1
  let re = v[start]
  let im = if w == 2: v[start + 1] else: 0.0
  if rest == 0.0 and im == 0.0:
    result = re
  else:
    let size = sqrt(re * re + im * im + rest)
    result = if re >= 0.0: -size else: size
    m.re[k] = (result - re) / result
    m.im[k] = -im / result
    # v = x / (re + im i - beta), with a one in front
    let dr = re - result
    let d = dr * dr + im * im
    j = start + w
    if w == 1:
      while j < stop:
        v[j] = v[j] / dr
        j = j + 1
    else:
      while j < stop:
        let p = v[j]
        let q = v[j + 1]
        v[j] = (p * dr + q * im) / d
        v[j + 1] = (q * dr - p * im) / d
        j = j + 2
  v[start] = 1.0
  if w == 2: v[start + 1] = 0.0
  if closer: result = result / 1.0e200

proc reflect(m: Mirrors; k: int; a: var Grid; fromCol: int; conjugate: bool; work: var seq[float]) =
  ## Mirror `k` on the columns of `a` from `fromCol` on: a = a - tau v (vᴴ a), with the conjugate of tau when asked.
  let re = m.re[k]
  let im = if conjugate: -m.im[k] else: m.im[k]
  if re == 0.0 and im == 0.0: return
  let w = a.w
  let n = (a.cols - fromCol) * w
  let x = rowToWrite(a.at)
  let v = rowOf(m.v.at)
  let t = rowToWrite(work)
  var j = 0
  while j < n:
    t[j] = 0.0
    j = j + 1
  var i = m.first + k
  while i < a.rows:
    let p = (k * m.v.cols + i) * w
    addTimes(t, 0, x, (i * a.cols + fromCol) * w, n, w, v[p], (if w == 2: -v[p + 1] else: 0.0))
    i = i + 1
  i = m.first + k
  while i < a.rows:
    let p = (k * m.v.cols + i) * w
    let vr = v[p]
    let vi = if w == 2: v[p + 1] else: 0.0
    addTimes(x, (i * a.cols + fromCol) * w, t, 0, n, w, -(re * vr - im * vi), -(re * vi + im * vr))
    i = i + 1

proc reflectAll(m: Mirrors; a: var Grid; corner: bool) =
  ## The product of all the mirrors, times `a`. `corner` says that `a` is the identity but for the block that a
  ## mirror and the ones after it touch, so the columns before it can be left alone.
  var work: seq[float] = @[]
  hand(work, unwritten[float](a.cols * a.w))
  var k = m.v.rows - 1
  while k >= 0:
    reflect(m, k, a, (if corner: min(m.first + k, a.cols) else: 0), false, work)
    k = k - 1

# ---------------------------------------------------------------------------------------------
# QR

proc triangle(a: var Grid): Mirrors =
  ## Mirrors that take every column of `a` to its part above the diagonal. `a` becomes R.
  let count = min(a.rows, a.cols)
  let w = a.w
  hand(result, newMirrors(count, a.rows, 0, w))
  var work: seq[float] = @[]
  hand(work, unwritten[float](a.cols * w))
  var k = 0
  while k < count:
    var i = k
    while i < a.rows:
      var p = 0
      while p < w:
        result.v.at[(k * a.rows + i) * w + p] = a.at[(i * a.cols + k) * w + p]
        p = p + 1
      i = i + 1
    let beta = aim(result, k)
    reflect(result, k, a, k + 1, true, work)
    i = k
    while i < a.rows:
      var p = 0
      while p < w:
        a.at[(i * a.cols + k) * w + p] = 0.0
        p = p + 1
      i = i + 1
    a.at[(k * a.cols + k) * w] = beta
    k = k + 1

proc firstRows(a: Grid; count: int): Grid =
  hand(result, newGrid(count, a.cols, a.w))
  var k = 0
  while k < result.at.len:
    result.at[k] = a.at[k]
    k = k + 1

proc qrOf*(a: Grid; complete: bool; q, r: var Grid) =
  ## Q and R: `q` has as many columns as the smaller side of `a`, or, when `complete`, as many as its rows.
  var left = Grid(rows: 0, cols: 0, w: a.w, at: @[])
  give(left, copied(a))
  var mirrors = Mirrors(v: Grid(rows: 0, cols: 0, w: 1, at: @[]), first: 0, re: @[], im: @[])
  give(mirrors, triangle(left))
  let inner = if complete: a.rows else: min(a.rows, a.cols)
  give(q, onesDown(a.rows, inner, a.w))
  reflectAll(mirrors, q, true)
  give(r, firstRows(left, inner))

# ---------------------------------------------------------------------------------------------
# eigenvalues of a symmetric table

proc threeDiagonals(a: var Grid; d, e: var seq[float]): Mirrors =
  ## Mirrors, used on both sides, that leave `a` with three diagonals, all real: `d` in the middle, `e` beside it. Only the lower half is
  ## read, and written over.
  let n = a.rows
  let w = a.w
  hand(result, newMirrors(max(n - 1, 0), n, 1, w))
  var x: seq[float] = @[]
  hand(x, floats(n * w))
  let g = rowToWrite(a.at)
  let v = rowOf(result.v.at)
  let y = rowToWrite(x)
  var vc: seq[float] = @[]     # the conjugates of v and of y
  hand(vc, floats(n * w))
  var yc: seq[float] = @[]
  hand(yc, floats(n * w))
  let cv = rowToWrite(vc)
  let cy = rowToWrite(yc)
  var k = 0
  while k + 1 < n:
    d[k] = g[(k * n + k) * w]
    let from1 = k + 1
    let vo = k * n * w
    var i = from1
    while i < n:
      var p = 0
      while p < w:
        result.v.at[vo + i * w + p] = g[(i * n + k) * w + p]
        p = p + 1
      i = i + 1
    e[k] = aim(result, k)
    let tr = result.re[k]
    let ti = result.im[k]
    if tr != 0.0 or ti != 0.0:
      # y = tau a v, from the lower half: each row serves for itself and for the column it mirrors
      i = from1 * w
      while i < n * w:
        y[i] = 0.0
        cv[i] = v[vo + i]
        i = i + 1
      if w == 2:
        i = from1
        while i < n:
          cv[2 * i + 1] = -cv[2 * i + 1]
          i = i + 1
      i = from1
      while i < n:
        let row = (i * n + from1) * w
        let count = (i - from1) * w
        var sr = 0.0
        var si = 0.0
        along(g, row, v, vo + from1 * w, count, w, false, sr, si)
        let vr = v[vo + i * w]
        let vi = if w == 2: v[vo + i * w + 1] else: 0.0
        let middle = g[(i * n + i) * w]
        y[i * w] = y[i * w] + sr + middle * vr
        if w == 1:
          addTimes(y, from1, g, row, count, 1, vr, 0.0)
        else:
          y[2 * i + 1] = y[2 * i + 1] + si + middle * vi
          var j = 0
          while j < count:              # the conjugate of the row, times v[i]
            let p = g[row + j]
            let q = g[row + j + 1]
            y[2 * from1 + j] = y[2 * from1 + j] + (vr * p + vi * q)
            y[2 * from1 + j + 1] = y[2 * from1 + j + 1] + (vi * p - vr * q)
            j = j + 2
        i = i + 1
      i = from1 * w
      if w == 1:
        while i < n:
          y[i] = tr * y[i]
          i = i + 1
      else:
        while i < 2 * n:
          let p = y[i]
          let q = y[i + 1]
          y[i] = tr * p - ti * q
          y[i + 1] = tr * q + ti * p
          i = i + 2
      # y = y - tau (yᴴ v) v / 2
      var sr = 0.0
      var si = 0.0
      along(y, from1 * w, v, vo + from1 * w, (n - from1) * w, w, true, sr, si)
      addTimes(y, from1 * w, v, vo + from1 * w, (n - from1) * w, w, -0.5 * (tr * sr - ti * si), -0.5 * (tr * si + ti * sr))
      i = from1 * w
      while i < n * w:
        cy[i] = y[i]
        i = i + 1
      if w == 2:
        i = from1
        while i < n:
          cy[2 * i + 1] = -cy[2 * i + 1]
          i = i + 1
      # a = a - v yᴴ - y vᴴ, the lower half
      i = from1
      while i < n:
        let row = (i * n + from1) * w
        let count = (i - from1 + 1) * w
        if w == 1:
          let p = v[vo + i]
          let q = y[i]
          var j = 0
          while j < count:
            g[row + j] = g[row + j] - (p * y[from1 + j] + q * v[vo + from1 + j])
            j = j + 1
        else:
          addTimes(g, row, cy, from1 * 2, count, 2, -v[vo + 2 * i], -v[vo + 2 * i + 1])
          addTimes(g, row, cv, from1 * 2, count, 2, -y[2 * i], -y[2 * i + 1])
        i = i + 1
    k = k + 1
  if n > 0: d[n - 1] = g[((n - 1) * n + n - 1) * w]

proc largestOf(d, e: seq[float]): float =
  result = 0.0
  for x in d: result = max(result, abs(x))
  for x in e: result = max(result, abs(x))

proc walkEigenvalues(d, e: var seq[float]; z: var Grid; vectors: bool) {.canFail.} =
  ## Turns, from the bottom of each block to its top, until nothing is left beside the diagonal: the QL method with implicit shifts.
  ## The rows of `z` turn with them.
  let n = d.len
  let width = z.cols * z.w
  let nothing = eps * largestOf(d, e) * 0.125
  let rowsOfZ = rowToWrite(z.at)
  var left = 60 * n
  var l = 0
  while l < n:
    var m = l
    while m < n - 1:
      let size = abs(e[m])
      if size <= nothing or size <= eps * (abs(d[m]) + abs(d[m + 1])): break
      m = m + 1
    if m < n - 1: e[m] = 0.0
    if m == l:
      l = l + 1
    else:
      if left == 0: fail("the eigenvalues of a table were not found: its turns did not settle")
      left = left - 1
      var g = (d[l + 1] - d[l]) / (2.0 * e[l])
      let far = abs(g) > 1.0e8              # then the square of g hides the one
      let root = if far: abs(g) else: sqrt(g * g + 1.0)
      g = d[m] - d[l] + e[l] / (if g >= 0.0: g + root else: g - root)
      var s = 1.0
      var c = 1.0
      var p = 0.0
      var i = m - 1
      while i >= l:
        let f = s * e[i]
        let b = c * e[i]
        var r = 0.0
        turnFor(g, f, c, s, r)
        if i != m - 1: e[i + 1] = r
        g = d[i + 1] - p
        r = (d[i] - g) * s + 2.0 * c * b
        p = s * r
        d[i + 1] = g + p
        g = c * r - b
        if vectors: turn(rowsOfZ, (i + 1) * width, i * width, width, c, s)
        i = i - 1
      d[l] = d[l] - p
      e[l] = g

proc inOrder(d: seq[float]; falling: bool): seq[int] =
  ## The places of the values, smallest first or largest first; equal ones stay as they are.
  result = @[]
  var k = 0
  while k < d.len:
    result.add k
    k = k + 1
  # by halves, merged: Nimony and Nim sort the same way, and nothing is compared twice
  var spare = result
  var width = 1
  while width < d.len:
    var start = 0
    while start < d.len:
      let middle = min(start + width, d.len)
      let stop = min(start + 2 * width, d.len)
      var a = start
      var b = middle
      var to = start
      while to < stop:
        var first = b >= stop
        if not first and a < middle:
          let x = d[result[a]]
          let y = d[result[b]]
          first = if falling: x >= y else: x <= y
        if first:
          spare[to] = result[a]
          a = a + 1
        else:
          spare[to] = result[b]
          b = b + 1
        to = to + 1
      start = stop
    result = spare
    width = 2 * width

proc rowsInOrder(a: Grid; order: seq[int]): Grid =
  ## The rows that `order` names, then the ones after them as they are.
  hand(result, newGrid(a.rows, a.cols, a.w))
  let width = a.cols * a.w
  let x = rowOf(a.at)
  let y = rowToWrite(result.at)
  var i = 0
  while i < a.rows:
    let source = if i < order.len: order[i] else: i
    var j = 0
    while j < width:
      y[i * width + j] = x[source * width + j]
      j = j + 1
    i = i + 1

proc eighOf*(a: Grid; vectors: bool; values: var seq[float]; v: var Grid) {.canFail.} =
  ## The eigenvalues of a symmetric table, the smallest first, and its eigenvectors in the columns of `v`. It reads
  ## the lower half.
  let n = a.rows
  var left = Grid(rows: 0, cols: 0, w: a.w, at: @[])
  give(left, copied(a))
  var d: seq[float] = @[]
  hand(d, floats(n))
  var e: seq[float] = @[]
  hand(e, floats(n))
  var mirrors = Mirrors(v: Grid(rows: 0, cols: 0, w: 1, at: @[]), first: 0, re: @[], im: @[])
  give(mirrors, threeDiagonals(left, d, e))
  var z = Grid(rows: 0, cols: 0, w: 1, at: @[])
  give(z, newGrid(0, 0, a.w))
  if vectors:
    var q = Grid(rows: 0, cols: 0, w: 1, at: @[])
    give(q, onesDown(n, n, a.w))
    reflectAll(mirrors, q, true)
    give(z, turnedOver(q, false))
  walkEigenvalues(d, e, z, vectors)
  let order = inOrder(d, false)
  values = @[]
  for k in order: values.add d[k]
  if vectors: give(v, turnedOver(rowsInOrder(z, order), false))

# ---------------------------------------------------------------------------------------------
# singular values

proc twoDiagonals(a: var Grid; d, e: var seq[float]; right: var Mirrors): Mirrors =
  ## Mirrors on the left and on the right in turn, that leave a table with no fewer rows than columns with two diagonals, both real.
  let m = a.rows
  let n = a.cols
  let w = a.w
  hand(result, newMirrors(n, m, 0, w))
  give(right, newMirrors(max(n - 1, 0), n, 1, w))
  var work: seq[float] = @[]
  hand(work, unwritten[float](n * w))
  let g = rowToWrite(a.at)
  var k = 0
  while k < n:
    var i = k
    while i < m:
      var p = 0
      while p < w:
        result.v.at[(k * m + i) * w + p] = g[(i * n + k) * w + p]
        p = p + 1
      i = i + 1
    d[k] = aim(result, k)
    reflect(result, k, a, k + 1, true, work)
    if k + 1 < n:
      var j = k + 1
      while j < n:                       # the conjugate of the row
        right.v.at[(k * n + j) * w] = g[(k * n + j) * w]
        if w == 2: right.v.at[(k * n + j) * w + 1] = -g[(k * n + j) * w + 1]
        j = j + 1
      e[k] = aim(right, k)
      let tr = right.re[k]
      let ti = right.im[k]
      if tr != 0.0 or ti != 0.0:         # a = a - tau (a u) uᴴ, row by row
        let u = rowOf(right.v.at)
        let uo = (k * n + k + 1) * w
        let count = (n - k - 1) * w
        i = k + 1
        while i < m:
          let row = (i * n + k + 1) * w
          var sr = 0.0
          var si = 0.0
          along(g, row, u, uo, count, w, false, sr, si)
          let cr = -(tr * sr - ti * si)
          let ci = -(tr * si + ti * sr)
          if w == 1: addTimes(g, row, u, uo, count, 1, cr, 0.0)
          else:
            j = 0
            while j < count:
              let p = u[uo + j]
              let q = -u[uo + j + 1]
              g[row + j] = g[row + j] + (cr * p - ci * q)
              g[row + j + 1] = g[row + j + 1] + (cr * q + ci * p)
              j = j + 2
          i = i + 1
    k = k + 1

proc smallestOfTwo(f, g, h: float): float =
  ## The smaller singular value of the table [[f, g], [0, h]].
  let small = min(abs(f), abs(h))
  let large = max(abs(f), abs(h))
  let beside = abs(g)
  if small == 0.0: return 0.0
  if beside < large:
    let s = 1.0 + small / large
    let t = (large - small) / large
    let u = (beside / large) * (beside / large)
    result = small * (2.0 / (sqrt(s * s + u) + sqrt(t * t + u)))
  else:
    let u = large / beside
    if u == 0.0: return small * large / beside
    let s = (1.0 + small / large) * u
    let t = ((large - small) / large) * u
    result = 2.0 * (small / (sqrt(1.0 + s * s) + sqrt(1.0 + t * t))) * u

proc gone(d, e: seq[float]; k: int; nothing: float): bool {.inline.} =
  ## Whether the number beside the diagonal after place `k` is nothing: beside the whole table, or beside its two neighbours.
  abs(e[k]) <= nothing or abs(e[k]) <= 2.0 * eps * (abs(d[k]) + abs(d[k + 1]))

proc walkSingularValues(d, e: var seq[float]; ut, vh: var Grid; vectors: bool) {.canFail.} =
  ## Turns, on the right and on the left, from the top of each block to its bottom, until the second diagonal is gone. A shift near the smallest value makes the
  ## last number beside the diagonal vanish fast; when that value is nothing the walk goes without one, which also
  ## mends a zero on the diagonal.
  let n = d.len
  let uWidth = ut.cols * ut.w
  let vWidth = vh.cols * vh.w
  let u = rowToWrite(ut.at)
  let v = rowToWrite(vh.at)
  let nothing = eps * largestOf(d, e) * 0.125
  var left = 60 * n
  var m = n - 1
  while m > 0:
    if gone(d, e, m - 1, nothing):
      e[m - 1] = 0.0
      m = m - 1
      continue
    var l = m - 1
    while l > 0 and not gone(d, e, l - 1, nothing): l = l - 1
    if l > 0: e[l - 1] = 0.0
    if left == 0: fail("the singular values of a table were not found: its turns did not settle")
    left = left - 1
    var shift = smallestOfTwo(d[m - 1], e[m - 1], d[m])
    let first = abs(d[l])
    if first == 0.0 or (shift / first) * (shift / first) < eps: shift = 0.0
    var c = 1.0
    var s = 0.0
    var r = 0.0
    if shift == 0.0:
      var oldC = 1.0
      var oldS = 0.0
      var i = l
      while i < m:
        turnFor(d[i] * c, e[i], c, s, r)
        if i > l: e[i - 1] = oldS * r
        let below = d[i + 1] * s
        if vectors: turn(v, i * vWidth, (i + 1) * vWidth, vWidth, c, s)
        var now = 0.0
        turnFor(oldC * r, below, oldC, oldS, now)
        d[i] = now
        if vectors: turn(u, i * uWidth, (i + 1) * uWidth, uWidth, oldC, oldS)
        i = i + 1
      let h = d[m] * c
      d[m] = h * oldC
      e[m - 1] = h * oldS
    else:
      var f = (first - shift) * ((if d[l] >= 0.0: 1.0 else: -1.0) + shift / d[l])
      var g = e[l]
      var i = l
      while i < m:
        turnFor(f, g, c, s, r)
        if i > l: e[i - 1] = r
        f = c * d[i] + s * e[i]
        e[i] = c * e[i] - s * d[i]
        g = s * d[i + 1]
        d[i + 1] = c * d[i + 1]
        if vectors: turn(v, i * vWidth, (i + 1) * vWidth, vWidth, c, s)
        turnFor(f, g, c, s, r)
        d[i] = r
        f = c * e[i] + s * d[i + 1]
        d[i + 1] = c * d[i + 1] - s * e[i]
        if i < m - 1:
          g = s * e[i + 1]
          e[i + 1] = c * e[i + 1]
        if vectors: turn(u, i * uWidth, (i + 1) * uWidth, uWidth, c, s)
        i = i + 1
      e[m - 1] = f
  var k = 0
  while k < n:
    if d[k] < 0.0:
      d[k] = -d[k]
      if vectors:
        var j = k * vWidth
        while j < (k + 1) * vWidth:
          v[j] = -v[j]
          j = j + 1
    k = k + 1

proc tallSvd(a: Grid; vectors, full: bool; values: var seq[float]; ut, vh: var Grid) {.canFail.} =
  ## For a table with no fewer rows than columns. `ut` has the left vectors in its rows.
  let m = a.rows
  let n = a.cols
  let w = a.w
  var left = Grid(rows: 0, cols: 0, w: a.w, at: @[])
  give(left, copied(a))
  var d: seq[float] = @[]
  hand(d, floats(n))
  var e: seq[float] = @[]
  # a much taller table is made square first, by a QR: its mirrors are cheaper
  hand(e, floats(n))
  let first = 3 * m >= 5 * n
  var outer = Mirrors(v: Grid(rows: 0, cols: 0, w: 1, at: @[]), first: 0, re: @[], im: @[])
  give(outer, newMirrors(0, m, 0, w))
  if first:
    give(outer, triangle(left))
    give(left, firstRows(left, n))
  var right = Mirrors(v: Grid(rows: 0, cols: 0, w: 1, at: @[]), first: 0, re: @[], im: @[])
  give(right, newMirrors(0, n, 1, w))
  var inner = Mirrors(v: Grid(rows: 0, cols: 0, w: 1, at: @[]), first: 0, re: @[], im: @[])
  give(inner, twoDiagonals(left, d, e, right))
  give(ut, newGrid(0, 0, w))
  give(vh, newGrid(0, 0, w))
  if vectors:
    var u = Grid(rows: 0, cols: 0, w: 1, at: @[])
    give(u, onesDown(m, (if full: m else: n), w))
    if first:
      var square = Grid(rows: 0, cols: 0, w: 1, at: @[])
      give(square, onesDown(n, n, w))
      reflectAll(inner, square, true)
      var i = 0
      while i < n:
        var j = 0
        while j < n * w:
          u.at[i * u.cols * w + j] = square.at[i * n * w + j]
          j = j + 1
        i = i + 1
      reflectAll(outer, u, false)
    else: reflectAll(inner, u, true)
    give(ut, turnedOver(u, false))
    var q = Grid(rows: 0, cols: 0, w: 1, at: @[])
    give(q, onesDown(n, n, w))
    reflectAll(right, q, true)
    give(vh, turnedOver(q, true))
  walkSingularValues(d, e, ut, vh, vectors)
  let order = inOrder(d, true)
  values = @[]
  for k in order: values.add d[k]
  if vectors:
    give(ut, rowsInOrder(ut, order))
    give(vh, rowsInOrder(vh, order))

proc svdOf*(a: Grid; vectors, full: bool; values: var seq[float]; u, vh: var Grid) {.canFail.} =
  ## The singular values, the largest first; the left vectors in the columns of `u`, the right ones, conjugated, in the rows of `vh`.
  var ut = Grid(rows: 0, cols: 0, w: 1, at: @[])
  give(ut, newGrid(0, 0, a.w))
  if a.rows >= a.cols:
    tallSvd(a, vectors, full, values, ut, vh)
  else:
    # the table turned over has the same values, and its left and right vectors change places
    var right = Grid(rows: 0, cols: 0, w: 1, at: @[])
    give(right, newGrid(0, 0, a.w))
    tallSvd(turnedOver(a, true), vectors, full, values, right, ut)
    conjugate(right)
    conjugate(ut)
    give(vh, right)
  if vectors: give(u, turnedOver(ut, false))

when not defined(nimony) and (defined(release) or defined(danger)):
  {.pop.}
