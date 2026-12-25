## Twenty ways to lend an array and use it again in the same breath, the attempts that decided how
## operands are reused (decision 0058). It prints the same lines on Nim 2 (--mm:orc, --mm:arc), on
## JavaScript, where nothing is ever reused, and on Nimony. The ones that matter are asserts in
## tests/test_reuse.nim.
import nimarray
when defined(nimony): import std/syncio
include nimarray/compat/canfail
proc second(x, y: Array): string {.canFail.} = $x & " " & $y
proc sumOf(xs: openArray[Array]): string {.canFail.} =
  result = ""
  for x in xs: result.add $x & " "
type Pair = object
  a, b: Array
proc mk(a: Array): Array {.canFail.} = a * a
proc run(a: Array) {.canFail.} =
  block:
    let t = mk(a)
    echo "f(t, t+a)     ", second(t, t + a)
  block:
    let t = mk(a)
    echo "f(t+a, t)     ", second(t + a, t)
  block:
    let t = mk(a)
    echo "max(t, t+a)   ", maximum(t, t + a)
  block:
    let t = mk(a)
    echo "where         ", where(t < 3.0, t, t + 1.0)
  block:
    let t = mk(a)
    echo "t + (t + a)   ", t + (t + a)
  block:
    let t = mk(a)
    echo "(t + a) + t   ", (t + a) + t
  block:
    let t = mk(a)
    echo "openArray     ", sumOf([t, t + a])
  block:
    let t = mk(a)
    let p = Pair(a: t, b: t + a)
    echo "object        ", p.a, " ", p.b
  block:
    let t = mk(a)
    let v = t[0 .. 1]
    echo "view, t+a     ", second(v, t + a)
  block:
    let t = mk(a)
    echo "f(view(t),t+a)", second(t[0 .. 1], t + a)
  block:
    let t = mk(a)
    let v = reshape(t, @[3, 1])
    let e = t + a
    echo "T             ", v, " ", e
  block:
    let p = Pair(a: mk(a), b: mk(a))
    echo "fields        ", second(p.a, p.a + p.b), " ", p.b
  block:
    var p = Pair(a: mk(a), b: mk(a))
    p.a = p.a + p.b
    echo "field =       ", p.a, " ", p.b
  block:
    var x = mk(a)
    let y = x
    x = x + a
    x = x + a
    echo "x twice       ", x, " ", y
  block:
    var x = mk(a)
    x += x + a
    echo "x += x + a    ", x
  block:
    var x = mk(a)
    let w = x
    x += x + a
    echo "same, w       ", x, " ", w
  block:
    var xs = @[mk(a), a + a]
    let first = xs[0]
    xs[0] = xs[0] + xs[1]
    echo "seq           ", first, " ", xs[0], " ", xs[1]
  block:
    let t = mk(a)
    let e = (if toBool(all(t > 0.0)): t + a else: t)
    echo "if            ", e
  block:
    let t = mk(a)
    let r = t.reshape(@[3, 1])
    echo "column        ", r + t
  echo a
try:
  run(asarray(@[1.0, 2.0, 3.0]))
except: echo "FAILED"
