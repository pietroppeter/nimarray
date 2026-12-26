## Ways to write the turns of eigh and svd: one at a time, two at once, and in strips of columns; carried: a strip kept in registers. Nanoseconds a number turned.
import narry/compat/rows, std/[math, strformat, strutils]
when defined(js):
  proc now(): float {.importjs: "performance.now()*1e6".}
else:
  import std/monotimes
  proc now(): float = float(getMonoTime().ticks)
{.push checks: off.}
proc turn1(a: Row[float]; xo, yo, n: int; c, s: float) {.inline.} =
  var k = 0
  while k < n:
    let x = a[xo + k]
    let y = a[yo + k]
    a[xo + k] = c * x + s * y
    a[yo + k] = c * y - s * x
    k = k + 1
proc turn2(a: Row[float]; xo, yo, zo, n: int; c, s, d, t: float) {.inline.} =
  var k = 0
  while k < n:
    let x = a[xo + k]
    let y = a[yo + k]
    let z = a[zo + k]
    a[xo + k] = c * x + s * y
    let m = c * y - s * x
    a[yo + k] = d * m + t * z
    a[zo + k] = d * z - t * m
    k = k + 1
proc whole(a: Row[float]; n: int; sweeps: int; c, s: Row[float]) =
  for w in 0 ..< sweeps:
    for i in 0 ..< n - 1: turn1(a, i * n, (i + 1) * n, n, c[w * n + i], s[w * n + i])
proc strips(a: Row[float]; n, sweeps: int; c, s: Row[float]; strip: int) =
  var o = 0
  while o < n:
    let m = min(strip, n - o)
    for w in 0 ..< sweeps:
      for i in 0 ..< n - 1: turn1(a, i * n + o, (i + 1) * n + o, m, c[w * n + i], s[w * n + i])
    o += strip
proc pairs2(a: Row[float]; n, sweeps: int; c, s: Row[float]; strip: int) =
  var o = 0
  while o < n:
    let m = min(strip, n - o)
    for w in 0 ..< sweeps:
      var i = 0
      while i + 1 < n - 1:
        let k = w * n + i
        turn2(a, i * n + o, (i + 1) * n + o, (i + 2) * n + o, m, c[k], s[k], c[k + 1], s[k + 1])
        i += 2
      if i < n - 1: turn1(a, i * n + o, (i + 1) * n + o, m, c[w * n + i], s[w * n + i])
    o += strip
when not defined(js):
  proc carried(a: Row[float]; n, sweeps: int; c, s: Row[float]; L: static int) =
    var o = 0
    while o + L <= n:
      for w in 0 ..< sweeps:
        var t {.noinit.}: array[L, float]
        for l in 0 ..< L: t[l] = a[o + l]
        for i in 0 ..< n - 1:
          let ci = c[w * n + i]
          let si = s[w * n + i]
          let p = i * n + o
          var y {.noinit.}: array[L, float]
          for l in 0 ..< L: y[l] = a[p + n + l]
          for l in 0 ..< L: a[p + l] = ci * t[l] + si * y[l]
          for l in 0 ..< L: t[l] = ci * y[l] - si * t[l]
        for l in 0 ..< L: a[(n - 1) * n + o + l] = t[l]
      o += L
var asked = 0.0
template time(name: string; per: float; body: untyped) =
  var best = Inf
  var spent = 0.0
  while spent < 1e8:
    let t0 = now()
    body
    let t = now() - t0
    spent += t
    best = min(best, t)
  echo name, " ", formatFloat(best / per, ffDecimal, 3)
for n in [32, 200, 504]:
  const sweeps = 16
  var a = newSeq[float](n * n)
  for i in 0 ..< n * n: a[i] = float(i mod 7) - 3.0
  var c, s = newSeq[float](n * sweeps)
  for i in 0 ..< n * sweeps: (c[i], s[i]) = (cos(float(i)), sin(float(i)))
  let r = rowToWrite(a)
  let per = float(n * n * sweeps)
  echo "n ", n
  time("whole", per): whole(r, n, sweeps, rowOf(c), rowOf(s))
  time("pairs whole", per): pairs2(r, n, sweeps, rowOf(c), rowOf(s), n)
  for k in [16, 32, 64, 128]:
    time("strips " & $k, per): strips(r, n, sweeps, rowOf(c), rowOf(s), k)
    time("pairs " & $k, per): pairs2(r, n, sweeps, rowOf(c), rowOf(s), k)
  when not defined(js):
    time("carried 4", per): carried(r, n, sweeps, rowOf(c), rowOf(s), 4)
    time("carried 8", per): carried(r, n, sweeps, rowOf(c), rowOf(s), 8)
  asked += a[5]
if asked == 0.123: echo asked
