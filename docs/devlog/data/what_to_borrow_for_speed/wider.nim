## `eigh` once more, in plain Nim and with nothing borrowed: the same mirrors and the same walk as `eigen.nim` of the plan, in an order that
## reads memory less. Written for the post *What to borrow for speed* to see what is slow in ours before asking who is faster. A
## trial, not the library's `eigh`. Three changes:
##   1. the mirrors: half of the table, and the next mirror is multiplied while the last one is being applied (one walk, not three);
##   2. the vectors get their mirrors 32 at a time, as a matrix product (product.nim, of the post on the product);
##   3. the turns of the walk are written down and done later, on strips of 16 columns that stay in the cache.
## The loops are compiled three times, for registers of 2, 4 and 8 floats, and the program asks the processor which to use.
import std/[math, monotimes, times, algorithm, sequtils, strutils, os]
import nimarray/compat/rows
import ../the_plan_for_linear_algebra/eigen
import ../a_product_that_fits_the_cache/product
when defined(amd64): import ../a_product_that_fits_the_cache/lanes

{.push checks: off.}

type Floats = ptr UncheckedArray[float]

const
  avx2 = "__attribute__((target(\"avx2\"))) $# $#$#"
  avx512 = "__attribute__((target(\"avx512f,prefer-vector-width=512\"))) $# $#$#"
  Strip* {.intdefine.} = 16

# ---- the loops, each written once

template walkLoop(row, u, p, next, into: Floats; ui, pi, ni: float; upto: int): float =
  ## Row i of the lower half: take the last mirror off, and multiply by the next one, both ways of the symmetric table.
  var total = 0.0
  var t {.noinit.}: array[8, float]
  for l in 0 ..< 8: t[l] = 0.0
  var j = 0
  while j + 8 <= upto:
    for l in 0 ..< 8:
      let x = row[j + l] - (ui * p[j + l] + pi * u[j + l])
      row[j + l] = x
      t[l] = t[l] + x * next[j + l]
      into[j + l] = into[j + l] + x * ni
    j = j + 8
  while j < upto:
    let x = row[j] - (ui * p[j] + pi * u[j])
    row[j] = x
    total = total + x * next[j]
    into[j] = into[j] + x * ni
    j = j + 1
  for l in 0 ..< 8: total = total + t[l]
  total

{.emit: """/*INCLUDESECTION*/
#define REGISTER(name, n) typedef double name __attribute__((vector_size(8 * n))); \
  typedef double name##Lent __attribute__((vector_size(8 * n), aligned(8), may_alias));
REGISTER(By2, 2)
REGISTER(By4, 4)
REGISTER(By8, 8)
#define takeBy2(p) (*(By2Lent*)(p))
#define takeBy4(p) (*(By4Lent*)(p))
#define takeBy8(p) (*(By8Lent*)(p))
#define putBy2(p, v) *(By2Lent*)(p) = v
#define putBy4(p, v) *(By4Lent*)(p) = v
#define putBy8(p, v) *(By8Lent*)(p) = v
#define sumOf(a, x, b, y) ((a) * (x) + (b) * (y))
#define lessOf(a, x, b, y) ((a) * (x) - (b) * (y))
""".}
type
  By2 {.importc, nodecl, bycopy.} = object
  By4 {.importc, nodecl, bycopy.} = object
  By8 {.importc, nodecl, bycopy.} = object
proc takeBy2(p: ptr float): By2 {.importc, nodecl.}
proc takeBy4(p: ptr float): By4 {.importc, nodecl.}
proc takeBy8(p: ptr float): By8 {.importc, nodecl.}
proc putBy2(p: ptr float; v: By2) {.importc, nodecl.}
proc putBy4(p: ptr float; v: By4) {.importc, nodecl.}
proc putBy8(p: ptr float; v: By8) {.importc, nodecl.}
proc sumOf[V](a: float; x: V; b: float; y: V): V {.importc: "sumOf", nodecl.}
proc lessOf[V](a: float; x: V; b: float; y: V): V {.importc: "lessOf", nodecl.}

template turnLoop(strip, c, s: Floats; first, last: int; V, take, put, turned, left: untyped; lanes: int) =
  ## The turns of one sweep, last down to first, on one strip: rows i and i + 1. The row between two turns stays in registers.
  const parts = Strip div lanes
  var y {.noinit.}: array[parts, V]
  for l in 0 ..< parts: y[l] = take(addr strip[(last + 1) * Strip + l * lanes])
  var i = last
  while i >= first:
    let ci = c[i]
    let si = s[i]
    for l in 0 ..< parts:
      let x = take(addr strip[i * Strip + l * lanes])
      put(addr strip[(i + 1) * Strip + l * lanes], turned(si, x, ci, y[l]))
      y[l] = left(ci, x, si, y[l])
    i = i - 1
  for l in 0 ..< parts: put(addr strip[first * Strip + l * lanes], y[l])

proc walk2(row, u, p, next, into: Floats; ui, pi, ni: float; upto: int): float = walkLoop(row, u, p, next, into, ui, pi, ni, upto)
proc turn2(strip, c, s: Floats; first, last: int) = turnLoop(strip, c, s, first, last, By2, takeBy2, putBy2, sumOf, lessOf, 2)
when defined(amd64):
  proc walk4(row, u, p, next, into: Floats; ui, pi, ni: float; upto: int): float {.codegenDecl: avx2.} = walkLoop(row, u, p, next, into, ui, pi, ni, upto)
  proc walk8(row, u, p, next, into: Floats; ui, pi, ni: float; upto: int): float {.codegenDecl: avx512.} = walkLoop(row, u, p, next, into, ui, pi, ni, upto)
  proc turn4(strip, c, s: Floats; first, last: int) {.codegenDecl: avx2.} = turnLoop(strip, c, s, first, last, By4, takeBy4, putBy4, sumOf, lessOf, 4)
  proc turn8(strip, c, s: Floats; first, last: int) {.codegenDecl: avx512.} = turnLoop(strip, c, s, first, last, By8, takeBy8, putBy8, sumOf, lessOf, 8)
  let widest = (if runs(hasEight): 8 elif runs(hasFour): 4 else: 2)
else:
  let widest = 2
var width* = widest

proc walk(row, u, p, next, into: Floats; ui, pi, ni: float; upto: int): float {.inline.} =
  when defined(amd64):
    if width == 8: return walk8(row, u, p, next, into, ui, pi, ni, upto)
    if width == 4: return walk4(row, u, p, next, into, ui, pi, ni, upto)
  walk2(row, u, p, next, into, ui, pi, ni, upto)
proc turn(strip, c, s: Floats; first, last: int) {.inline.} =
  when defined(amd64):
    if width == 8: turn8(strip, c, s, first, last); return
    if width == 4: turn4(strip, c, s, first, last); return
  turn2(strip, c, s, first, last)
proc times(n, k, m: int; x, y: var seq[float]; z: var seq[float]) =
  when defined(amd64):
    if width == 8: blocksOfEight(n, k, m, rowOf(x), rowOf(y), rowToWrite(z)); return
    if width == 4: blocksOfFour(n, k, m, rowOf(x), rowOf(y), rowToWrite(z)); return
  plainBlocks(n, k, m, rowOf(x), rowOf(y), rowToWrite(z))

template f(s: seq[float]; at = 0): Floats = cast[Floats](unsafeAddr s[at])

var spent*: array[3, float]       ## milliseconds in the mirrors, in the vectors' mirrors and in the walk
proc clock(): float = float(getMonoTime().ticks) / 1e6

proc wider*(table: Square): (seq[float], Square) =
  let n = table.n
  var a = table.at
  var d, e = newSeq[float](n)
  var mirrors = newSeq[float](n * n)        # row k: the mirror of step k, u with 2 / (u u) in `size`
  var size = newSeq[float](n)
  var start = clock()
  # ---- 1. mirrors. Works from the last row up, so that what is left is the first rows of the lower half
  var u, p, next, into = newSeq[float](n)   # the mirror to take off, its product; the next one, and its product so far
  var ready = false
  for k in countdown(n - 1, 1):
    # row k of what is left, with the last mirror taken off it
    let row = f(a, k * n)
    if ready:
      for j in 0 .. k: row[j] = row[j] - (u[k] * p[j] + p[k] * u[j])
    d[k] = row[k]
    var norm = 0.0
    for j in 0 ..< k: norm = norm + row[j] * row[j]
    norm = sqrt(norm)
    if k == 1 or norm == 0.0:
      e[k - 1] = row[k - 1]
      if k > 1:                                 # nothing to mirror: only take the last one off
        for j in 0 ..< n: next[j] = 0.0
        size[k] = 0.0
        for j in 0 ..< n: into[j] = 0.0
        if ready:
          for i in 0 ..< k: discard walk(f(a, i * n), f(u), f(p), f(next), f(into), u[i], p[i], 0.0, i + 1)
        ready = false
        continue
      if ready: a[0] = a[0] - 2.0 * u[0] * p[0]
      break
    let alpha = if row[k - 1] > 0.0: -norm else: norm
    e[k - 1] = alpha
    let m = f(mirrors, k * n)
    for j in 0 ..< k: next[j] = row[j]
    next[k - 1] = next[k - 1] - alpha
    var uu = 0.0
    for j in 0 ..< k: uu = uu + next[j] * next[j]
    for j in 0 ..< k: m[j] = next[j]
    size[k] = 2.0 / uu
    for j in 0 ..< k: into[j] = 0.0
    for i in 0 ..< k:
      let r = f(a, i * n)
      let (ui, pi) = if ready: (u[i], p[i]) else: (0.0, 0.0)
      let total = walk(r, f(u), f(p), f(next), f(into), ui, pi, next[i], i)
      let x = r[i] - 2.0 * ui * pi
      r[i] = x
      into[i] = into[i] + total + x * next[i]
    var both = 0.0
    for j in 0 ..< k: both = both + next[j] * into[j]
    both = both * size[k] * size[k] * 0.5
    for j in 0 ..< k: into[j] = into[j] * size[k] - both * next[j]
    swap(u, next)
    swap(p, into)
    ready = true
  d[0] = a[0]
  spent[0] += clock() - start
  start = clock()
  # ---- 2. the vectors: q is the product of the mirrors, done 32 at a time. Row k of q is the image of axis k
  const Group = 32
  var q = newSeq[float](n * n)
  for i in 0 ..< n: q[i * n + i] = 1.0
  var k = 2
  while k < n:
    # mirrors k ..< k + many touch the first k + many - 1 rows and columns
    let many = min(Group, n - k)
    let side = k + many - 1
    var v = newSeq[float](many * side)
    for g in 0 ..< many:
      for j in 0 ..< k + g: v[g * side + j] = mirrors[(k + g) * n + j]
    # H1 H2 .. = 1 - v' t v, with t a triangle
    var t = newSeq[float](many * many)
    for g in 0 ..< many:
      let tau = size[k + g]
      t[g * many + g] = tau
      if tau == 0.0: continue
      var w = newSeq[float](g)
      for h in 0 ..< g:
        for j in 0 ..< k + h: w[h] = w[h] + v[h * side + j] * v[g * side + j]
      for h in 0 ..< g:
        var s = 0.0
        for i in h ..< g: s = s + t[h * many + i] * w[i]
        t[h * many + g] = -tau * s
    # q = q (1 - v' t v), q being the first k - 1 rows and columns so far, and ones after them
    var old = newSeq[float](side * side)
    for i in 0 ..< side:
      for j in 0 ..< side: old[i * side + j] = q[i * n + j]
    var qv, qvt = newSeq[float](side * many)
    var whole = newSeq[float](side * side)
    var vt = newSeq[float](side * many)
    for i in 0 ..< many:
      for j in 0 ..< side: vt[j * many + i] = v[i * side + j]
    times(side, side, many, old, vt, qv)
    times(side, many, many, qv, t, qvt)
    times(side, many, side, qvt, v, whole)
    for i in 0 ..< side:
      for j in 0 ..< side: q[i * n + j] = old[i * side + j] - whole[i * side + j]
    k = k + many
  spent[1] += clock() - start
  start = clock()
  # ---- 3. the walk. Turns are written down, and done on strips of the vectors
  let strips = (n + Strip - 1) div Strip
  var z = newSeq[float](strips * n * Strip)
  for b in 0 ..< strips:
    for i in 0 ..< n:
      for l in 0 ..< min(Strip, n - b * Strip): z[(b * n + i) * Strip + l] = q[i * n + b * Strip + l]
  const Sweeps = 64
  var cs, ss = newSeq[float](Sweeps * n)
  var firsts, lasts: array[Sweeps, int]
  var kept = 0
  template flush() =
    for b in 0 ..< strips:
      for w in 0 ..< kept: turn(f(z, b * n * Strip), f(cs, w * n), f(ss, w * n), firsts[w], lasts[w])
    kept = 0
  for l in 0 ..< n:
    var turns = 0
    while true:
      var m = l
      while m < n - 1:
        let around = abs(d[m]) + abs(d[m + 1])
        if abs(e[m]) <= 2.3e-16 * around: break
        inc m
      if m == l: break
      inc turns
      doAssert turns < 60
      var g = (d[l + 1] - d[l]) / (2.0 * e[l])
      var r = hypot(g, 1.0)
      g = d[m] - d[l] + e[l] / (g + (if g < 0.0: -r else: r))
      var (s, c, shift) = (1.0, 1.0, 0.0)
      var stopped = false
      firsts[kept] = l
      lasts[kept] = m - 1
      for i in countdown(m - 1, l):
        let f = s * e[i]
        let b = c * e[i]
        r = hypot(f, g)
        e[i + 1] = r
        if r == 0.0:
          d[i + 1] -= shift
          e[m] = 0.0
          stopped = true
          firsts[kept] = i + 1
          break
        s = f / r
        c = g / r
        g = d[i + 1] - shift
        r = (d[i] - g) * s + 2.0 * c * b
        shift = s * r
        d[i + 1] = g + shift
        g = c * r - b
        cs[kept * n + i] = c
        ss[kept * n + i] = s
      if firsts[kept] <= lasts[kept]: inc kept
      if kept == Sweeps: flush()
      if stopped: continue
      d[l] -= shift
      e[l] = g
      e[m] = 0.0
  flush()
  for b in 0 ..< strips:
    for i in 0 ..< n:
      for l in 0 ..< min(Strip, n - b * Strip): q[i * n + b * Strip + l] = z[(b * n + i) * Strip + l]
  spent[2] += clock() - start
  (d, Square(n: n, at: q))
{.pop.}

proc wrong*(a: Square; answer: (seq[float], Square)): (float, float) =
  ## How far the parts are from giving the table back, and the vectors from right angles. Row k is a vector.
  let n = a.n
  let (d, v) = answer
  for i in 0 ..< n:
    for j in 0 ..< n:
      var s, t = 0.0
      for k in 0 ..< n:
        s += v.at[k * n + i] * d[k] * v.at[k * n + j]
        t += v.at[i * n + k] * v.at[j * n + k]
      result[0] = max(result[0], abs(s - a.at[i * n + j]))
      result[1] = max(result[1], abs(t - (if i == j: 1.0 else: 0.0)))

when isMainModule:
  ## `wider 50 200`: for each side and each width of register, a line `side width milliseconds mirrors vectors walk`, the fastest run.
  for x in commandLineParams():
    let n = parseInt(x)
    let a = sample(n)
    if n <= 500:
      let (back, square) = wrong(a, wider(a))
      doAssert back < 1e-12 and square < 1e-12
    for w in [0, 2, 4, 8]:                       # 0 is the plan's version
      if w > widest: continue
      width = w
      var best = Inf
      var parts: array[3, float]
      var total = 0.0
      var runs = 0
      while runs < 3 or (total < 300 and runs < 1000):
        spent = [0.0, 0.0, 0.0]
        let start = clock()
        discard (if w == 0: householder(a) else: wider(a))
        let took = clock() - start
        total += took
        inc runs
        if took < best: (best, parts) = (took, spent)
      echo n, " ", w, " ", formatFloat(best, ffDecimal, 5), " ", parts.mapIt(formatFloat(it, ffDecimal, 5)).join(" ")
