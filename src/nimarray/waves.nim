## Internal: the fast Fourier transform of many signals, in plain Nim. `fourier.nim` has the functions a program calls; here
## numbers are rows of floats, and nothing is known of arrays.
##
## The transform of a signal of `n` numbers is `n` sums of `n` products. Where `n` is a product of small numbers it is done in
## passes, one for each: Stockham's way, which writes every pass from one buffer to another and leaves the
## answer in order. A length with a long prime in it goes around, as a convolution with a chirp (Bluestein's way), whose length we choose.
##
## Three habits make it quick. The two parts of the numbers stand in two rows, so a loop is on floats. Up to 16 signals go together,
## the first number of each, then the second of each: every inner loop then has at least that many equal steps, which a
## C compiler takes several at a time. And a real signal of even length is folded in half, even places as
## real parts and odd places as imaginary ones.
##
## Everything is in `float64`. A signal gets the same bits alone or among others, because its loop does the same arithmetic.
import std/math
import compat/[rows, failing, handing, contraction]
include compat/canfail

type
  Way* = enum
    ## What goes in, and what comes out.
    wForward     ## complex numbers, to their waves
    wBack        ## waves, to complex numbers; not divided by n
    wReal        ## real numbers, to the first half of their waves
    wRealWhole   ## real numbers, to all of them
    wToReal      ## the first half of the waves of a real signal, to that signal; not divided by n

  Passes = object
    ## A length that is a product of small numbers, laid out: its factors, and the `n` points of the circle
    ## `cos(2πk/n) - i sin(2πk/n)`.
    n: int
    factors: seq[int]
    re, im: seq[float]

  Around = object
    ## What a length with a long prime needs: the chirp `exp(-iπk²/n)`, and the waves of its conjugate, over a longer length.
    n: int
    passes: Passes
    re, im, wre, wim: seq[float]

  Plan* = object
    ## How to transform a signal of `n` numbers: what is worked out once for all the signals of a call.
    n: int
    inPasses: bool
    passes: Passes
    around: Around

const longPrime = 50
  ## A prime longer than this has no pass of its own (measured: the post Fourier transforms).

when not defined(nimony) and (defined(release) or defined(danger)):
  {.push checks: off.}

proc floats(n: int): seq[float] = hand(result, unwritten[float](n))

# ---------------------------------------------------------------------------------------------
# the points of the circle

proc pointAt(k, n: int; re, im: var float) =
  ## The point at `k` of `n` steps around the circle, clockwise. The angle is brought within an eighth of a turn first, where
  ## a sine and a cosine lose nothing: the corners are exactly 0 and 1, and points across from each other agree.
  let eighths = 8 * k
  let eighth = eighths div n
  let over = eighths - eighth * n
  let t = float(if eighth mod 2 == 0: over else: n - over) * PI / float(4 * n)
  let c = cos(t)
  let s = sin(t)
  case eighth
  of 0:
    re = c
    im = 0.0 - s
  of 1:
    re = s
    im = -c
  of 2:
    re = -s
    im = -c
  of 3:
    re = -c
    im = -s
  of 4:
    re = -c
    im = s
  of 5:
    re = -s
    im = c
  of 6:
    re = s
    im = c
  else:
    re = c
    im = s

proc circle(n: int; re, im: var seq[float]) =
  ## All the `n` points. Only an eighth of them, or a half, is computed: the others are the same numbers, mirrored.
  hand(re, floats(n))
  hand(im, floats(n))
  let x = rowToWrite(re)
  let y = rowToWrite(im)
  var a = 0.0
  var b = 0.0
  let eighth = n div 8
  let quarter = n div 4
  let half = n div 2
  let computed = if n mod 8 == 0: eighth else: half
  var k = 0
  while k <= computed and k < n:
    pointAt(k, n, a, b)
    x[k] = a
    y[k] = b
    k = k + 1
  if n mod 8 == 0:
    while k <= quarter:
      x[k] = -y[quarter - k]
      y[k] = -x[quarter - k]
      k = k + 1
    while k <= half:
      x[k] = -x[half - k]
      y[k] = y[half - k]
      k = k + 1
  while k < n:
    x[k] = x[n - k]
    y[k] = -y[n - k]
    k = k + 1

# ---------------------------------------------------------------------------------------------
# one pass
#
# Before a pass of `r` the numbers are `s` interleaved signals of `r m` numbers; after it, `s r` of `m`. For each
# `p` below `m`, the `r` rows at `p`, `p + m`, `p + 2m`, ... are transformed among themselves, and row `k` of the
# answer is turned by `k p` steps of the circle.

when defined(js) or defined(nimony):
  {.pragma: alone.}
else:
  {.pragma: alone, noalias.}       # C's `restrict`: these rows do not overlap
  when defined(gcc) and not defined(clang):
    # gcc asks before a loop whether the rows it writes overlap, and gives up when there are more than ten pairs to ask about
    {.localPassC: "--param vect-max-version-for-alias-checks=64".}

proc two(xr {.alone.}, xi {.alone.}, yr {.alone.}, yi {.alone.}: Row[float]; a, step, b, s: int; wr, wi: float) =
  let a1 = a + step
  let b1 = b + s
  var q = 0
  while q < s:
    let r = xr[a + q] - xr[a1 + q]
    let i = xi[a + q] - xi[a1 + q]
    yr[b + q] = xr[a + q] + xr[a1 + q]
    yi[b + q] = xi[a + q] + xi[a1 + q]
    yr[b1 + q] = r * wr - i * wi
    yi[b1 + q] = r * wi + i * wr
    q = q + 1

proc three(xr {.alone.}, xi {.alone.}, yr {.alone.}, yi {.alone.}: Row[float]; a, step, b, s: int; w1r, w1i, w2r, w2i: float) =
  const h = 0.8660254037844386        # the sine of a third of a turn
  let a1 = a + step
  let a2 = a1 + step
  let b1 = b + s
  let b2 = b1 + s
  var q = 0
  while q < s:
    let tr = xr[a1 + q] + xr[a2 + q]
    let ti = xi[a1 + q] + xi[a2 + q]
    let dr = h * (xr[a1 + q] - xr[a2 + q])
    let di = h * (xi[a1 + q] - xi[a2 + q])
    let mr = xr[a + q] - 0.5 * tr
    let mi = xi[a + q] - 0.5 * ti
    yr[b + q] = xr[a + q] + tr
    yi[b + q] = xi[a + q] + ti
    let r1 = mr + di
    let i1 = mi - dr
    let r2 = mr - di
    let i2 = mi + dr
    yr[b1 + q] = r1 * w1r - i1 * w1i
    yi[b1 + q] = r1 * w1i + i1 * w1r
    yr[b2 + q] = r2 * w2r - i2 * w2i
    yi[b2 + q] = r2 * w2i + i2 * w2r
    q = q + 1

proc four(xr {.alone.}, xi {.alone.}, yr {.alone.}, yi {.alone.}: Row[float]; a, step, b, s: int;
          w1r, w1i, w2r, w2i, w3r, w3i: float) =
  let a1 = a + step
  let a2 = a1 + step
  let a3 = a2 + step
  let b1 = b + s
  let b2 = b1 + s
  let b3 = b2 + s
  var q = 0
  while q < s:
    let pr = xr[a + q] + xr[a2 + q]
    let pi = xi[a + q] + xi[a2 + q]
    let mr = xr[a + q] - xr[a2 + q]
    let mi = xi[a + q] - xi[a2 + q]
    let tr = xr[a1 + q] + xr[a3 + q]
    let ti = xi[a1 + q] + xi[a3 + q]
    let dr = xr[a1 + q] - xr[a3 + q]
    let di = xi[a1 + q] - xi[a3 + q]
    yr[b + q] = pr + tr
    yi[b + q] = pi + ti
    let r1 = mr + di
    let i1 = mi - dr
    let r2 = pr - tr
    let i2 = pi - ti
    let r3 = mr - di
    let i3 = mi + dr
    yr[b1 + q] = r1 * w1r - i1 * w1i
    yi[b1 + q] = r1 * w1i + i1 * w1r
    yr[b2 + q] = r2 * w2r - i2 * w2i
    yi[b2 + q] = r2 * w2i + i2 * w2r
    yr[b3 + q] = r3 * w3r - i3 * w3i
    yi[b3 + q] = r3 * w3i + i3 * w3r
    q = q + 1

proc five(xr {.alone.}, xi {.alone.}, yr {.alone.}, yi {.alone.}: Row[float]; a, step, b, s: int;
          w1r, w1i, w2r, w2i, w3r, w3i, w4r, w4i: float) =
  const c1 = 0.30901699437494745      # the cosines and the sines of one and two fifths of a turn
  const c2 = -0.8090169943749475
  const s1 = 0.9510565162951535
  const s2 = 0.5877852522924731
  let a1 = a + step
  let a2 = a1 + step
  let a3 = a2 + step
  let a4 = a3 + step
  let b1 = b + s
  let b2 = b1 + s
  let b3 = b2 + s
  let b4 = b3 + s
  var q = 0
  while q < s:
    let tr = xr[a1 + q] + xr[a4 + q]
    let ti = xi[a1 + q] + xi[a4 + q]
    let dr = xr[a1 + q] - xr[a4 + q]
    let di = xi[a1 + q] - xi[a4 + q]
    let ur = xr[a2 + q] + xr[a3 + q]
    let ui = xi[a2 + q] + xi[a3 + q]
    let er = xr[a2 + q] - xr[a3 + q]
    let ei = xi[a2 + q] - xi[a3 + q]
    let mr = xr[a + q] + c1 * tr + c2 * ur
    let mi = xi[a + q] + c1 * ti + c2 * ui
    let nr = xr[a + q] + c2 * tr + c1 * ur
    let ni = xi[a + q] + c2 * ti + c1 * ui
    let gr = s1 * dr + s2 * er
    let gi = s1 * di + s2 * ei
    let hr = s2 * dr - s1 * er
    let hi = s2 * di - s1 * ei
    yr[b + q] = xr[a + q] + tr + ur
    yi[b + q] = xi[a + q] + ti + ui
    let r1 = mr + gi
    let i1 = mi - gr
    let r2 = nr + hi
    let i2 = ni - hr
    let r3 = nr - hi
    let i3 = ni + hr
    let r4 = mr - gi
    let i4 = mi + gr
    yr[b1 + q] = r1 * w1r - i1 * w1i
    yi[b1 + q] = r1 * w1i + i1 * w1r
    yr[b2 + q] = r2 * w2r - i2 * w2i
    yi[b2 + q] = r2 * w2i + i2 * w2r
    yr[b3 + q] = r3 * w3r - i3 * w3i
    yi[b3 + q] = r3 * w3i + i3 * w3r
    yr[b4 + q] = r4 * w4r - i4 * w4i
    yi[b4 + q] = r4 * w4i + i4 * w4r
    q = q + 1

proc pairInto(y {.alone.}, x {.alone.}: Row[float]; b, a1, a2, s: int; by, sign: float; first: bool) =
  ## y = by (x1 + sign x2), or y = y + that.
  var q = 0
  if first:
    while q < s:
      y[b + q] = by * (x[a1 + q] + sign * x[a2 + q])
      q = q + 1
  else:
    while q < s:
      y[b + q] = y[b + q] + by * (x[a1 + q] + sign * x[a2 + q])
      q = q + 1

proc copyRow(y {.alone.}, x {.alone.}: Row[float]; b, a, s: int) =
  var q = 0
  while q < s:
    y[b + q] = x[a + q]
    q = q + 1

proc addRow(y {.alone.}, x {.alone.}: Row[float]; b, a, s: int) =
  var q = 0
  while q < s:
    y[b + q] = y[b + q] + x[a + q]
    q = q + 1

proc crossed(yr {.alone.}, yi {.alone.}: Row[float]; b, c, s: int; ur, ui, vr, vi: float) =
  ## The two halves of an odd pass, put together: `b` has the cosines' part and `c` the sines'.
  var q = 0
  while q < s:
    let r1 = yr[b + q] + yi[c + q]
    let i1 = yi[b + q] - yr[c + q]
    let r2 = yr[b + q] - yi[c + q]
    let i2 = yi[b + q] + yr[c + q]
    yr[b + q] = r1 * ur - i1 * ui
    yi[b + q] = r1 * ui + i1 * ur
    yr[c + q] = r2 * vr - i2 * vi
    yi[c + q] = r2 * vi + i2 * vr
    q = q + 1

proc odd(xr, xi, yr, yi, cr, ci: Row[float]; r, a, step, b, s, circle, turn: int) =
  ## A pass of any odd `r`, in about `r²` products: rows `j` and `r - j` go together, because their turns are mirrored.
  ## `circle` is how many steps of the whole circle a turn of `1/r` is, `turn` how many this `p` adds for each row.
  let half = (r - 1) div 2
  var k = 1
  copyRow(yr, xr, b, a, s)
  copyRow(yi, xi, b, a, s)
  while k < r:
    addRow(yr, xr, b, a + k * step, s)
    addRow(yi, xi, b, a + k * step, s)
    k = k + 1
  k = 1
  while k <= half:
    let low = b + k * s
    let high = b + (r - k) * s
    var j = 1
    var at = 0
    while j <= half:
      at = (at + k) mod r
      let c = cr[at * circle]
      let d = -ci[at * circle]
      pairInto(yr, xr, low, a + j * step, a + (r - j) * step, s, c, 1.0, j == 1)
      pairInto(yi, xi, low, a + j * step, a + (r - j) * step, s, c, 1.0, j == 1)
      pairInto(yr, xr, high, a + j * step, a + (r - j) * step, s, d, -1.0, j == 1)
      pairInto(yi, xi, high, a + j * step, a + (r - j) * step, s, d, -1.0, j == 1)
      j = j + 1
    addRow(yr, xr, low, a, s)
    addRow(yi, xi, low, a, s)
    crossed(yr, yi, low, high, s, cr[k * turn], ci[k * turn], cr[(r - k) * turn], ci[(r - k) * turn])
    k = k + 1

proc factored(n: int; factors: var seq[int]): bool =
  ## The factors of `n`, fours first. False when a prime among them is too long for a pass.
  var left = n
  while left mod 4 == 0:
    factors.add 4
    left = left div 4
  var f = 2
  while left > 1 and f <= longPrime:
    while left mod f == 0:
      factors.add f
      left = left div f
    f = f + 1
  result = left == 1

proc passesFor(n: int): Passes {.canFail.} =
  result = Passes(n: n, factors: @[], re: @[], im: @[])
  if not factored(n, result.factors): fail("a Fourier transform of " & $n & " numbers in passes")
  circle(n, result.re, result.im)

proc run(p: Passes; together: int; ar, ai, br, bi: var seq[float]; swapped: bool): bool =
  ## Transforms `together` interleaved signals that are in `a`, with `b` to work in. True when the answer is in `b`. With `swapped`
  ## the two parts change places before and after, which turns the circle the other way: the way back.
  var xr = if swapped: rowToWrite(ai) else: rowToWrite(ar)
  var xi = if swapped: rowToWrite(ar) else: rowToWrite(ai)
  var yr = if swapped: rowToWrite(bi) else: rowToWrite(br)
  var yi = if swapped: rowToWrite(br) else: rowToWrite(bi)
  let cr = rowOf(p.re)
  let ci = rowOf(p.im)
  var s = together
  var stride = 1               # how many steps of the circle of n one step of the signals of this pass is
  var length = p.n
  result = false
  for r in p.factors:
    let m = length div r
    let step = s * m
    var t = 0
    while t < m:
      let a = s * t
      let b = s * r * t
      let w = t * stride
      if r == 4: four(xr, xi, yr, yi, a, step, b, s, cr[w], ci[w], cr[2 * w], ci[2 * w], cr[3 * w], ci[3 * w])
      elif r == 2: two(xr, xi, yr, yi, a, step, b, s, cr[w], ci[w])
      elif r == 3: three(xr, xi, yr, yi, a, step, b, s, cr[w], ci[w], cr[2 * w], ci[2 * w])
      elif r == 5:
        five(xr, xi, yr, yi, a, step, b, s, cr[w], ci[w], cr[2 * w], ci[2 * w], cr[3 * w], ci[3 * w], cr[4 * w], ci[4 * w])
      else: odd(xr, xi, yr, yi, cr, ci, r, a, step, b, s, p.n div r, w)
      t = t + 1
    s = s * r
    stride = stride * r
    length = m
    let tr = xr
    let ti = xi
    xr = yr
    xi = yi
    yr = tr
    yi = ti
    result = not result

# ---------------------------------------------------------------------------------------------
# a length with a long prime in it

proc smooth(n: int): bool =
  var left = n
  for f in [2, 3, 5]:
    while left mod f == 0: left = left div f
  result = left == 1

proc aroundFor(n: int): Around {.canFail.} =
  ## Bluestein's way: `jk` is `(j² + k² - (k - j)²) / 2`, so the transform is a product with a chirp, a convolution with its
  ## conjugate, and a product with the chirp again; and a convolution goes through transforms of any length from `2n - 1` on.
  var long = 2 * n - 1
  while not smooth(long): long = long + 1
  result = Around(n: n, passes: Passes(n: 0, factors: @[], re: @[], im: @[]), re: @[], im: @[], wre: @[], wim: @[])
  hand(result.passes, passesFor(long))
  hand(result.re, floats(n))
  hand(result.im, floats(n))
  hand(result.wre, floats(long))
  hand(result.wim, floats(long))
  let x = rowToWrite(result.re)
  let y = rowToWrite(result.im)
  let u = rowToWrite(result.wre)
  let v = rowToWrite(result.wim)
  var k = 0
  while k < long:
    u[k] = 0.0
    v[k] = 0.0
    k = k + 1
  k = 0
  var a = 0.0
  var b = 0.0
  var square = 0                 # k², around the circle of 2n: as itself it would not fit an int of JavaScript
  while k < n:
    pointAt(square, 2 * n, a, b)
    x[k] = a
    y[k] = b
    u[k] = a
    v[k] = -b
    if k > 0:
      u[long - k] = a
      v[long - k] = -b
    square = (square + 2 * k + 1) mod (2 * n)
    k = k + 1
  var wr = floats(long)
  var wi = floats(long)
  if run(result.passes, 1, result.wre, result.wim, wr, wi, false):
    hand(result.wre, wr)
    hand(result.wim, wi)

proc turned(xr, xi: Row[float]; at, s: int; wr, wi: float) =
  ## `s` numbers from `at` on, each times `wr + i wi`.
  var q = at
  while q < at + s:
    let r = xr[q]
    let i = xi[q]
    xr[q] = r * wr - i * wi
    xi[q] = r * wi + i * wr
    q = q + 1

proc timesRow(p: Around; together: int; ar, ai: var seq[float]; swapped, chirp: bool) =
  ## The numbers in `a`, each times the chirp (and divided by the longer length), or times the waves of its conjugate.
  let xr = if swapped: rowToWrite(ai) else: rowToWrite(ar)
  let xi = if swapped: rowToWrite(ar) else: rowToWrite(ai)
  let by = 1.0 / float(p.passes.n)
  var k = 0
  if chirp:
    while k < p.n:
      turned(xr, xi, k * together, together, p.re[k] * by, p.im[k] * by)
      k = k + 1
    k = k * together
    while k < p.passes.n * together:
      xr[k] = 0.0
      xi[k] = 0.0
      k = k + 1
  else:
    while k < p.passes.n:
      turned(xr, xi, k * together, together, p.wre[k], p.wim[k])
      k = k + 1

proc run(p: Around; together: int; ar, ai, br, bi: var seq[float]; swapped: bool): bool =
  ## The same for a length with a long prime.
  timesRow(p, together, ar, ai, swapped, true)
  result = run(p.passes, together, ar, ai, br, bi, swapped)
  if result:
    timesRow(p, together, br, bi, swapped, false)
    result = not run(p.passes, together, br, bi, ar, ai, not swapped)
  else:
    timesRow(p, together, ar, ai, swapped, false)
    result = run(p.passes, together, ar, ai, br, bi, not swapped)
  # the chirp again, without dividing twice
  var xr = rowToWrite(ar)
  var xi = rowToWrite(ai)
  if result:
    xr = rowToWrite(br)
    xi = rowToWrite(bi)
  if swapped:
    let t = xr
    xr = xi
    xi = t
  var k = 0
  while k < p.n:
    turned(xr, xi, k * together, together, p.re[k], p.im[k])
    k = k + 1

# ---------------------------------------------------------------------------------------------
# many signals

proc planFor(n: int): Plan {.canFail.} =
  result = Plan(n: n, inPasses: false, passes: Passes(n: 0, factors: @[], re: @[], im: @[]),
                around: Around(n: 0, passes: Passes(n: 0, factors: @[], re: @[], im: @[]), re: @[], im: @[], wre: @[], wim: @[]))
  var factors: seq[int] = @[]
  result.inPasses = factored(n, factors)
  if result.inPasses: hand(result.passes, passesFor(n))
  else: hand(result.around, aroundFor(n))

proc run(p: Plan; together: int; ar, ai, br, bi: var seq[float]; swapped: bool): bool =
  if p.inPasses: result = run(p.passes, together, ar, ai, br, bi, swapped)
  else: result = run(p.around, together, ar, ai, br, bi, swapped)

# Signals that follow each other in memory are a whole signal apart, and where that is a power of two their numbers fall on the same
# few places of the processor's cache. So they are read and written four at a time, along their length.

template lanes(s, gap: int; body: untyped) =
  ## `body` for the signals from `q0` to `q1`, a few at a time.
  let few = if gap == 1: s else: 4
  var q0 {.inject.} = 0
  while q0 < s:
    let q1 {.inject.} = min(q0 + few, s)
    body
    q0 = q1

proc gather(x {.alone.}, a {.alone.}: Row[float]; first, step, gap, count, had, s: int) =
  ## `count` real numbers of each of `s` signals, side by side in `a`: number `i` of signal `q` is at `first + i step + q gap`.
  ## Past the `had` numbers there are, zeros.
  let there = min(count, had)
  lanes(s, gap):
    var i = 0
    while i < there:
      let at = first + i * step
      var q = q0
      while q < q1:
        a[i * s + q] = x[at + q * gap]
        q = q + 1
      i = i + 1
  var k = there * s
  while k < count * s:
    a[k] = 0.0
    k = k + 1

proc gather(x {.alone.}, a {.alone.}, b {.alone.}: Row[float]; first, step, gap, count, had, s: int) =
  ## The same for complex numbers: the real parts in `a`, the imaginary ones in `b`.
  let there = min(count, had)
  lanes(s, gap):
    var i = 0
    while i < there:
      let at = 2 * (first + i * step)
      var q = q0
      while q < q1:
        a[i * s + q] = x[at + 2 * q * gap]
        b[i * s + q] = x[at + 2 * q * gap + 1]
        q = q + 1
      i = i + 1
  var k = there * s
  while k < count * s:
    a[k] = 0.0
    b[k] = 0.0
    k = k + 1

proc spread(y {.alone.}, a {.alone.}: Row[float]; first, step, gap, count, s: int; scale: float) =
  ## The way back from `gather`, each number times `scale`. A zero is added so that `-0.0`, which prints as such and means
  ## nothing here, leaves as `0.0`.
  lanes(s, gap):
    var i = 0
    while i < count:
      let at = first + i * step
      var q = q0
      while q < q1:
        y[at + q * gap] = a[i * s + q] * scale + 0.0
        q = q + 1
      i = i + 1

proc spread(y {.alone.}, a {.alone.}, b {.alone.}: Row[float]; first, step, gap, start, count, s: int; scale, mirror: float) =
  ## The same for complex numbers, from number `start` on; the imaginary parts times `mirror` too.
  lanes(s, gap):
    var i = start
    while i < count:
      let at = 2 * (first + i * step)
      var q = q0
      while q < q1:
        y[at + 2 * q * gap] = a[i * s + q] * scale + 0.0
        y[at + 2 * q * gap + 1] = b[i * s + q] * scale * mirror + 0.0
        q = q + 1
      i = i + 1

# A real signal of 2m numbers is folded into m complex ones, the even places and the odd ones. The waves of the two halves
# are then found apart, because the waves of a real signal mirror themselves, and joined as one more pass would.

proc unfold(zr {.alone.}, zi {.alone.}, yr {.alone.}, yi {.alone.}, cr, ci: Row[float]; m, s: int) =
  ## From the `m` waves of the folded signals to the `m + 1` of the real ones.
  var k = 0
  while k <= m:
    let to = k * s
    let at = (if k == m: 0 else: to)
    let across = (if k == 0: 0 else: m - k) * s
    let c = 0.5 * cr[k]
    let d = 0.5 * ci[k]
    var q = 0
    while q < s:
      let dr = zr[at + q] - zr[across + q]
      let di = zi[at + q] + zi[across + q]
      yr[to + q] = 0.5 * (zr[at + q] + zr[across + q]) + (di * c + dr * d)
      yi[to + q] = 0.5 * (zi[at + q] - zi[across + q]) + (di * d - dr * c)
      q = q + 1
    k = k + 1

proc fold(xr {.alone.}, xi {.alone.}, zr {.alone.}, zi {.alone.}, cr, ci: Row[float]; m, s: int) =
  ## The way back, from `m + 1` waves to `m`; both halves come out twice as large.
  var k = 0
  while k < m:
    let c = cr[k]
    let d = ci[k]
    let at = k * s
    let across = (m - k) * s
    var q = 0
    while q < s:
      let dr = xr[at + q] - xr[across + q]
      let di = xi[at + q] + xi[across + q]
      zr[at + q] = (xr[at + q] + xr[across + q]) - (di * c - dr * d)
      zi[at + q] = (xi[at + q] - xi[across + q]) + (dr * c + di * d)
      q = q + 1
    k = k + 1

proc clear(a: Row[float]; first, n: int) =
  var k = first
  while k < first + n:
    a[k] = 0.0
    k = k + 1

proc largestGroup(n: int): int =
  ## How many signals go together: as many as keep the four rows near the processor (measured: the post Fourier transforms).
  result = 16
  while result > 4 and result * n > 16384: result = result div 2

proc transformed*(x: seq[float]; outer, had, inner, n: int; way: Way; scale: float): seq[float] {.canFail.} =
  ## The transform of every signal along one axis. `x` is an array of `outer` by `had` by `inner` numbers, the signals along the
  ## middle; each is cut, or filled with zeros, to what a transform of `n` takes, and the answer is multiplied by `scale`.
  ## A complex number is two floats. For `wToReal`, `n` is the length of the answer.
  let wide = way == wForward or way == wBack or way == wToReal
  let w = if wide: 2 else: 1
  let half = n div 2
  let folded = not (way == wForward or way == wBack) and n mod 2 == 0
  let m = if folded: half else: n                     # the length of the transform that is done
  let made = if way == wReal: half + 1 else: n        # how many numbers each signal of the answer has
  let v = if way == wToReal: 1 else: 2
  if n < 1: fail("a Fourier transform of " & $n & " numbers: it takes one or more")
  if x.len != outer * had * inner * w: fail("a Fourier transform of an array of another size")
  hand(result, floats(outer * made * inner * v))
  let signals = outer * inner
  if signals == 0: return
  var plan = planFor(m)
  let long = if plan.inPasses: m else: plan.around.passes.n
  let most = min(largestGroup(long), (if inner == 1: outer else: inner))
  var cre: seq[float] = @[]
  var cim: seq[float] = @[]
  if folded: circle(n, cre, cim)
  let room = (long + 1) * most
  var ar = floats(room)
  var ai = floats(room)
  var br = floats(room)
  var bi = floats(room)
  let xs = rowOf(x)
  let ys = rowToWrite(result)
  var done = 0
  while done < signals:
    # the next signals: side by side in memory, or one after the other
    var s = 0
    var first = 0
    var gap = 1
    var to = 0
    var toGap = 1
    if inner == 1:
      s = min(most, outer - done)
      first = done * had
      gap = had
      to = done * made
      toGap = made
    else:
      let across = done mod inner
      s = min(most, inner - across)
      first = (done div inner) * had * inner + across
      to = (done div inner) * made * inner + across
    done = done + s
    let pr = rowToWrite(ar)
    let pi = rowToWrite(ai)
    let step = inner

    # ---- in
    if way == wForward or way == wBack: gather(xs, pr, pi, first, step, gap, n, had, s)
    elif way != wToReal:
      if folded:
        gather(xs, pr, first, 2 * step, gap, m, (had + 1) div 2, s)
        gather(xs, pi, first + step, 2 * step, gap, m, had div 2, s)
      else:
        gather(xs, pr, first, step, gap, n, had, s)
        clear(pi, 0, n * s)
    else:
      # the first wave of a real signal is real, and so is the last of an even one: what else they hold is not read
      if folded:
        let hr = rowToWrite(br)
        let hi = rowToWrite(bi)
        gather(xs, hr, hi, first, step, gap, m + 1, had, s)
        clear(hi, 0, s)
        clear(hi, m * s, s)
        fold(hr, hi, pr, pi, rowOf(cre), rowOf(cim), m, s)
      else:
        gather(xs, pr, pi, first, step, gap, half + 1, had, s)
        clear(pi, 0, s)
        var k = 1
        while k <= half:
          var q = 0
          while q < s:
            pr[(n - k) * s + q] = pr[k * s + q]
            pi[(n - k) * s + q] = -pi[k * s + q]
            q = q + 1
          k = k + 1

    # ---- the transform; the answer is in one pair of rows, and the other pair is free
    var zr = pr
    var zi = pi
    var fr = rowToWrite(br)
    var fi = rowToWrite(bi)
    if run(plan, s, ar, ai, br, bi, way == wBack or way == wToReal):
      zr = fr
      zi = fi
      fr = pr
      fi = pi

    # ---- out
    if way == wForward or way == wBack: spread(ys, zr, zi, to, step, toGap, 0, n, s, scale, 1.0)
    elif way == wToReal:
      if folded:
        spread(ys, zr, to, 2 * step, toGap, m, s, scale)
        spread(ys, zi, to + step, 2 * step, toGap, m, s, scale)
      else: spread(ys, zr, to, step, toGap, n, s, scale)
    else:
      if folded:
        unfold(zr, zi, fr, fi, rowOf(cre), rowOf(cim), m, s)
        zr = fr
        zi = fi
      else: clear(zi, 0, s)               # a sum of real numbers
      spread(ys, zr, zi, to, step, toGap, 0, half + 1, s, scale, 1.0)
      # the other half is the same numbers, mirrored
      if way == wRealWhole: spread(ys, zr, zi, to + n * step, -step, toGap, 1, (n + 1) div 2, s, scale, -1.0)
