## An operator may write its answer over an operand that nobody can look at again (decisions
## 0054 and 0058), and `+=` writes over its left side as it computes. What can go wrong is a
## wrong number and no error, so each case here is an attempt to be overwritten: another name,
## a view, a field, an item of a seq, the other argument of the same call. The numbers have to be
## those of a library that always makes a new array, on the three targets.
import nimarray, nimarray/compat/cpubackend, nimarray/ops
import nimarray/compat/[owners, rows, wrapping]
import std/assertions
when defined(nimony): import std/syncio
include nimarray/compat/canfail

type
  Pair = object
    a, b: Array

proc same(x: Array; numbers: openArray[float]): bool {.canFail.} =
  let v = values(astype(x, dtFloat64)).f
  result = v.len == numbers.len
  var k = 0
  while result and k < v.len:
    if v[k] != numbers[k]: result = false
    k = k + 1

proc both(x, y: Array; xs, ys: openArray[float]): bool {.canFail.} =
  result = same(x, xs) and same(y, ys)
proc three(x: Array; y: Array; z: Array): Array {.canFail.} = x * 100.0 + y * 10.0 + z
proc keep(x: Array): Array = x
proc square2(x: Array): Array {.canFail.} = x * x
proc addTo(x: Array; y: Array): Array {.canFail.} = x + y
proc step(x: var Array; y: Array) {.canFail.} = x = x + y
proc all3(xs: openArray[Array]): seq[float] {.canFail.} =
  result = @[]
  for x in xs: result.add toFloat(item(x, [0]))

const
  t0 = [1.0, 4.0, 9.0]          # a * a
  ta = [2.0, 6.0, 12.0]         # a * a + a

proc named(a: Array) {.canFail.} =
  ## An operand with a name keeps its numbers.
  block:
    let t = a * a
    let e = t + a
    assert both(e, t, ta, t0)
  block:                                        # a second name
    let t = a * a
    let u = t
    let e = t + a
    assert both(e, u, ta, t0)
  block:                                        # the second name is the operand
    let t = a * a
    let u = t
    let e = u + a
    assert both(e, t, ta, t0)
  block:                                        # the same array twice
    let t = a * a
    assert same(t + t, [2.0, 8.0, 18.0]) and same(t, t0)
  block:                                        # a variable that takes its own answer
    var x = a * a
    let y = x
    x = x + a
    x = x + a
    assert both(x, y, [3.0, 8.0, 15.0], t0)
  block:
    var x = a * a
    let y = x
    step(x, a)
    assert both(x, y, ta, t0)
  block:                                        # a procedure that hands it back
    let t = a * a
    let e = keep(t) + a
    assert both(e, t, ta, t0)
  block:
    let t = a * a
    assert same(addTo(t, a), ta) and same(t, t0)

proc lentTwice(a: Array) {.canFail.} =
  ## The array is lent to a call whose other argument computes with it: what a `sink` operator
  ## gets wrong on Nim 2.
  block:
    let t = a * a
    assert both(t, t + a, t0, ta)
  block:
    let t = a * a
    assert both(t + a, t, ta, t0)
  block:
    let t = a * a
    assert same(maximum(t, t + a), ta)
  block:
    let t = a * a
    assert same(minimum(t, t + a), t0)
  block:
    let t = a * a
    assert same(where(t < 3.0, t, t + 1.0), [1.0, 5.0, 10.0])
  block:
    let t = a * a
    assert same(three(t, t + a, t), [121.0, 464.0, 1029.0])
  block:
    let t = a * a
    assert same(t + (t + a), [3.0, 10.0, 21.0])
  block:
    let t = a * a
    assert same((t + a) + t, [3.0, 10.0, 21.0])
  block:
    let t = a * a
    assert same((t + a) - (t - a), [2.0, 4.0, 6.0])
  block:
    let t = a * a
    let firsts = all3([t, t + a, t])
    assert firsts[0] == 1.0 and firsts[1] == 2.0 and firsts[2] == 1.0
  block:
    let t = a * a
    let p = Pair(a: t, b: t + a)
    assert both(p.a, p.b, t0, ta)

proc viewed(a: Array) {.canFail.} =
  ## Another array reads the same numbers.
  block:
    let t = a * a
    let v = t[0 .. 1]
    let e = t + a
    assert both(e, v, ta, [1.0, 4.0])
  block:
    let t = a * a
    assert both(t[0 .. 1], t + a, [1.0, 4.0], ta)
  block:                                        # the operand is a view with no name
    let t = a * a
    let e = t[_] + a
    assert both(e, t, ta, t0)
  block:
    let t = a * a
    let e = reshape(t, @[3, 1]) + 1.0
    assert both(e, t, [2.0, 5.0, 10.0], t0)
  block:                                        # a view of an array that is gone
    let e = (a * a)[1 .. 2] + 1.0
    assert same(e, [5.0, 10.0]) and offset(e) == 0 and strides(e)[0] == 1
  block:                                        # both sides of a sum, one a stretched view
    let t = a * a
    let e = reshape(t, @[3, 1]) + t
    assert same(e, [2.0, 5.0, 10.0, 5.0, 8.0, 13.0, 10.0, 13.0, 18.0]) and same(t, t0)

proc kept(a: Array) {.canFail.} =
  ## The array lives in something else.
  block:
    let p = Pair(a: a * a, b: a + a)
    let e = p.a + p.b
    assert same(e, [3.0, 8.0, 15.0]) and both(p.a, p.b, t0, [2.0, 4.0, 6.0])
  block:
    var p = Pair(a: a * a, b: a + a)
    let old = p.a
    p.a = p.a + p.b
    assert both(p.a, old, [3.0, 8.0, 15.0], t0)
  block:
    var xs = @[a * a, a + a]
    let first = xs[0]
    xs[0] = xs[0] + xs[1]
    assert both(xs[0], first, [3.0, 8.0, 15.0], t0)
  block:
    let xs = @[a * a, a + a]
    for x in xs:
      let e = x + a
      assert same(e - a - x, [0.0, 0.0, 0.0])
    assert both(xs[0], xs[1], t0, [2.0, 4.0, 6.0])
  block:
    let t = a * a
    let e = (if toBool(all(t > 0.0)): t else: t + a) + a
    assert both(e, t, ta, t0)

when not defined(nimony):
  # What Nim 2 gives without a copy although it is written as a call
  type Model = object
    w: Array
  proc weights(m: Model): lent Array = m.w
  proc changing(m: var Model): var Array = m.w
  proc `[]`(m: Model; i: int): lent Array = m.w
  template inside(m: Model): Array = m.w
  proc sumOf[T](x, y: T): T = x + y
  type Adds = concept
    proc `+`(a, b: Self): Self
  proc twice[T: Adds](x: T): T = x + x

  proc lentByACall(a: Array) =
    var m = Model(w: a * a)
    assert same(weights(m) + a, ta) and same(m.w, t0)
    assert same(m.weights + 1.0, [2.0, 5.0, 10.0]) and same(m.w, t0)
    assert same(changing(m) + a, ta) and same(m.w, t0)
    assert same(m[0] + a, ta) and same(m.w, t0)
    assert same(inside(m) + a, ta) and same(m.w, t0)
    assert same((addr m.w)[] + a, ta) and same(m.w, t0)
    let closed = proc (): Array = m.w
    assert same(closed() + a, ta) and same(m.w, t0)
    assert same(sumOf(m.w, a), ta) and same(sumOf(a * a, m.w), [2.0, 8.0, 18.0]) and same(m.w, t0)
    assert same(twice(m.w), [2.0, 8.0, 18.0]) and same(m.w, t0)
    # an operator is still a procedure: it can be handed on
    let plus: proc (x, y: Array): Array {.nimcall.} = `+`
    assert same(plus(m.w, a), ta) and same(m.w, t0)

proc refused(a: Array) {.canFail.} =
  ## A failure leaves everything as it was, also the variable that was to take the answer.
  if failuresCanBeCaught:
    var x = a * a
    let wrong = asarray(@[1.0, 2.0])
    assert refuses((x = x + wrong)) and same(x, t0)
    assert refuses(step(x, wrong)) and same(x, t0)
    assert refuses((x += wrong)) and same(x, t0)
    let n = asarray(@[2, 3])
    assert refuses((n ^= asarray(@[1, -1]))) and same(n, [2.0, 3.0])
    var locked = a * a
    locked.writeable = false
    assert refuses((locked += a)) and same(locked, t0)
    assert refuses((n += asarray(@[0.5, 0.5]))) and same(n, [2.0, 3.0])
    assert refuses((n += ones(@[2, 2], dtInt64))) and same(n, [2.0, 3.0])
  proc lockedOf(a: Array): Array {.canFail.} =
    result = a * a
    result.writeable = false
  let e = lockedOf(a) + a                       # a new array, and not a read-only one
  assert same(e, ta) and writeable(e)

proc theSameArray(a: Array) {.canFail.} =
  ## What an answer looks like does not say whether it was written over an operand: its order in
  ## memory, which a later sum adds in, is the one a new array has.
  let m = reshape(arange(6, dtype = dtFloat64), @[2, 3])
  assert strides(m + m * m) == @[3, 1]
  assert strides(m.T + m.T * m.T) == @[1, 3]
  # an operand that lies in another order than the answer's: NumPy's order wins
  assert strides(m.T * m.T + reshape(arange(6, dtype = dtFloat64), @[3, 2])) ==
         strides(add(m.T * m.T, reshape(arange(6, dtype = dtFloat64), @[3, 2])))
  assert shape(m * m + ones(@[2, 2, 3])) == @[2, 2, 3]          # the answer is larger than the operand
  assert same((a + a) * ones(@[1, 1]), [2.0, 4.0, 6.0])
  assert dtype(astype(a, dtFloat32) * asarray(2.0, dtFloat32) + a) == dtFloat64
  assert same(1 - a * a, [0.0, -3.0, -8.0]) and same(18 / (a * a), [18.0, 4.5, 2.0])
  assert same(a * 6 / (a * a) - a, [5.0, 1.0, -1.0])
  assert same(asarray(@[1, 2, 3]) * 2 / 4, [0.5, 1.0, 1.5])
  assert same(asarray(@[1, 2]) * 2 + asarray(@[0.5, 0.25]), [2.5, 4.25])

proc inPlaceOnes(a: Array) {.canFail.} =
  ## `+=` writes as it computes, so what it reads must not be what it has already written.
  block:                                        # shifted by one, both ways
    let x = arange(6, dtype = dtFloat64)
    x[1 .. _] += x[_ .. ^2]
    assert same(x, [0.0, 1.0, 3.0, 5.0, 7.0, 9.0])
  block:
    let x = arange(6, dtype = dtFloat64)
    x[_ .. ^2] += x[1 .. _]
    assert same(x, [1.0, 3.0, 5.0, 7.0, 9.0, 5.0])
  block:                                        # read backwards
    let x = arange(4, dtype = dtFloat64)
    x += flip(x)
    assert same(x, [3.0, 3.0, 3.0, 3.0])
  block:                                        # a matrix and its transpose
    let m = reshape(arange(9, dtype = dtFloat64), @[3, 3])
    m += m.T
    assert same(m, [0.0, 4.0, 8.0, 4.0, 8.0, 12.0, 8.0, 12.0, 16.0])
  block:                                        # one of its own rows, stretched
    let m = reshape(arange(4, dtype = dtFloat64), @[2, 2])
    m += m[0]
    assert same(m, [0.0, 2.0, 2.0, 4.0])
  block:                                        # one of its own items
    let x = asarray(@[2.0, 3.0, 4.0])
    x *= x[0]
    assert same(x, [4.0, 6.0, 8.0])
  block:                                        # itself
    let x = a * a
    let y = x
    x *= x
    x -= x / 2
    assert both(x, y, [0.5, 8.0, 40.5], [0.5, 8.0, 40.5])
  block:                                        # a view, and nothing beside it
    let m = zeros(@[3, 3], dtInt16)
    m[_, 1] += asarray(@[1, 2, 3], dtInt16)
    m[2] -= 1
    assert same(m, [0.0, 1.0, 0.0, 0.0, 2.0, 0.0, -1.0, 2.0, -1.0])
  block:                                        # narrower numbers on the right, a wider answer
    let x = asarray(@[1.5, 2.5])
    x += asarray(@[1, 2], dtInt8)
    x /= 2
    assert same(x, [1.25, 2.25])
  block:                                        # integers wrap around in place too
    let x = asarray(@[250, 3], dtUint8)
    x += 10
    let y = asarray(@[127, -128], dtInt8)
    y -= asarray(@[-1, 1], dtInt8)
    assert same(x, [4.0, 13.0]) and same(y, [-128.0, 127.0])

proc widths() {.canFail.} =
  ## Integers at their own width, at the ends of their range.
  for d in [dtInt8, dtInt16, dtInt32, dtInt64, dtUint8, dtUint16, dtUint32, dtUint64]:
    let ends = concat([filled(d, @[1], iinfo(d).min), filled(d, @[1], iinfo(d).max)])
    let one = ones(@[2], d)
    let round = ends + one - one
    assert toBool(all(round == ends))
    assert toBool(all((ends + one)[1] == ends[0])) and toBool(all((ends - one)[0] == ends[1]))
    assert toBool(all(ends * ends == ends * ends * one * one))
  assert plus(127'i8, 1'i8) == -128'i8 and minus(-32768'i16, 1'i16) == 32767'i16
  assert times(2147483647'i32, 2147483647'i32) == 1'i32 and times(-128'i8, -128'i8) == 0'i8
  assert times(4294967295'u32, 4294967295'u32) == 1'u32 and times(65535'u16, 65535'u16) == 1'u16

proc isOver(a: Array) {.canFail.} =
  ## And it does happen, where owners are counted: the backend says where the answer went.
  var place = onNew
  proc run(x, y: CpuArray; first, second: bool; place: var Place): Array {.canFail.} =
    asarray(binaryOver(bSubtract, x, y, first, second, place))
  let e = run(copy(own(a, CpuArray)), own(a, CpuArray), true, false, place)
  assert same(e, [0.0, 0.0, 0.0]) and (place == onFirst) == ownersAreCounted
  let f = run(own(a, CpuArray), copy(own(a, CpuArray)), false, true, place)
  assert same(f, [0.0, 0.0, 0.0]) and (place == onSecond) == ownersAreCounted
  # a view of numbers that somebody else holds is refused, whatever the caller says
  let t = a * a
  let g = run(slice(own(t, CpuArray), 0, 0, unset, 1), own(a, CpuArray), true, false, place)
  assert place == onNew and both(g, t, [0.0, 2.0, 6.0], t0)

when ownersAreCounted:
  proc seen(x: sink Array; at: var seq[int]): Array {.canFail.} =
    ## Hands the array on, and notes where it is.
    at.add cast[int](own(x, CpuArray))
    result = x

  proc everyTime(a: Array) {.canFail.} =
    ## In a chain every operation writes over the one before, not every other one: the operand
    ## is given away, so nobody holds it when the next operation asks.
    var at: seq[int] = @[]
    let e = seen(seen(seen(seen(seen(a * a, at) + a, at) * a, at) - 1.0, at) * 2.0, at) + a
    assert at.len == 5 and same(e, [3.0, 24.0, 73.0])
    for k in 1 ..< at.len: assert at[k] == at[0]
    assert cast[int](own(e, CpuArray)) == at[0]

proc runsOfThree() {.canFail.} =
  ## Short runs, strides that are not one, and a scalar on either side: where the check of a
  ## run's two ends is made.
  let m = reshape(arange(24, dtype = dtInt32), @[2, 3, 4])
  let odd = m[_, ^1 .. 0 | -2, 1 .. _ | 2]
  assert same(odd + odd, [18.0, 22.0, 2.0, 6.0, 42.0, 46.0, 26.0, 30.0])
  assert same((odd + 1) * odd, [90.0, 132.0, 2.0, 12.0, 462.0, 552.0, 182.0, 240.0])
  odd -= odd
  assert toFloat(sum(m)) == 180.0
  assert staysInside(4, 3, 4, -1) and not staysInside(4, 3, 5, -1) and not staysInside(4, 1, 4, 1)
  assert staysInside(0, 0, 0, 1) and not staysInside(0, 0, 1, 0)
  let none = zeros(@[0, 3])
  none += none
  assert size(none + none * none) == 0

proc says(x: Array; text: string): bool {.canFail.} = $values(x) == text

proc complexOnes() {.canFail.} =
  ## The parts of a complex array are views of its numbers, one float in two.
  let z = complex(asarray(@[1.0, 2.0, 3.0]), asarray(@[10.0, 20.0, 30.0]))
  let one = complex(asarray(@[1.0]), asarray(@[5.0]))
  block:                                        # a part of an array that has a name
    let t = z + z
    let e = real(t) + real(z)
    let f = imag(t) - 1.0
    assert says(e, "[3.0, 6.0, 9.0]") and says(f, "[19.0, 39.0, 59.0]")
    assert same(real(t), [2.0, 4.0, 6.0]) and same(imag(t), [20.0, 40.0, 60.0])
  block:                                        # parts of one that has none, both in a sum
    assert says(real(z + z) + imag(z + z), "[22.0, 44.0, 66.0]")
    assert says(real(one + one) * 3.0, "[6.0]") and same(imag(one), [5.0])
    assert says(maximum(real(z), real(z) + imag(z)), "[11.0, 22.0, 33.0]")
  block:                                        # a complex sum, lent and used again
    let t = z + z
    let e = t + z * 2.0 - t
    assert same(real(e), [2.0, 4.0, 6.0]) and same(imag(t), [20.0, 40.0, 60.0])
  block:                                        # over a complex operand, and not over a named one
    let t = z * z
    let e = z * z + z - t
    let f = t + z * z
    assert says(real(e), "[1.0, 2.0, 3.0]") and says(imag(e), "[10.0, 20.0, 30.0]")
    assert same(real(t), [-99.0, -396.0, -891.0]) and same(real(f), [-198.0, -792.0, -1782.0])
    var place = onNew
    discard binaryOver(bAdd, copy(own(z, CpuArray)), own(z, CpuArray), true, false, place)
    assert (place == onFirst) == ownersAreCounted
    discard binaryOver(bAdd, own(real(z), CpuArray), own(real(z), CpuArray), true, true, place)
    assert place == onNew
  block:                                        # in place: over the whole, over one part
    let t = copy(z)
    let u = t
    t += z
    t -= 1.0
    assert same(real(u), [1.0, 3.0, 5.0]) and same(imag(u), [20.0, 40.0, 60.0])
    var re = real(t)
    re += imag(t)                               # the other half of the same numbers
    assert same(real(u), [21.0, 43.0, 65.0]) and same(imag(u), [20.0, 40.0, 60.0])
    var im = imag(t)
    im *= 0.5
    assert same(real(u), [21.0, 43.0, 65.0]) and same(imag(u), [10.0, 20.0, 30.0])
    t[1 .. 2] += t[0 .. 1]                      # numbers it is about to write
    assert same(real(u), [21.0, 64.0, 108.0]) and same(imag(u), [10.0, 30.0, 50.0])
  assert same(real(z), [1.0, 2.0, 3.0]) and same(imag(z), [10.0, 20.0, 30.0])

proc run() {.canFail.} =
  let a = asarray(@[1.0, 2.0, 3.0])
  named(a)
  lentTwice(a)
  viewed(a)
  kept(a)
  when not defined(nimony): lentByACall(a)
  refused(a)
  theSameArray(a)
  inPlaceOnes(a)
  widths()
  isOver(a)
  when ownersAreCounted: everyTime(a)
  runsOfThree()
  complexOnes()
  assert same(a, [1.0, 2.0, 3.0])

when failuresCanBeCaught:
  try: run()
  except ArrayError as e:
    echo e.msg
    assert false
else: run()
