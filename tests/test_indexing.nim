## An array between the brackets (decision 0048), beyond the values, which the referee compares
## with NumPy's: what is a copy, what is written, what is refused, and that no write is lost.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

type Box = object
  a: Array

var asked {.threadvar.}: int

proc counted(m: Array): Array =
  asked = asked + 1
  result = m

proc reading() {.canFail.} =
  for backend in Backend:
    let a = asarray(@[4, -1, 7, -3], backend = backend)
    assert $a[a < 0] == "[-1, -3]" and $a[@[2, 0, 0]] == "[7, 4, 4]" and $a[[3, 1]] == "[-3, -1]"
    assert dtype(a[a < 0]) == fitted(dtInt64, backend) and backend(a[a < 0]) == backend and backend(a[@[0]]) == backend
    let empty = a[a > 100]
    assert shape(empty) == @[0] and shape(a[newSeq[int](0)]) == @[0]
    let m = reshape(arange(24, backend = backend), @[2, 3, 4])
    # each speaks of its own axis, and the new axis stays there
    assert shape(m[_, @[0, 2]]) == @[2, 2, 4] and shape(m[_, _, m[0, 0] > 0]) == @[2, 3, 3]
    assert shape(m[…, @[0]]) == @[2, 3, 1] and shape(m[m > 5]) == @[18]
    assert $m[…, 0] == $m[_, _, 0] and $m[0, …] == $m[0] and $m[ellipsis, 1, 2] == $m[_, 1, 2] and $m[…] == $m
    # side by side they go in pairs, and a block is one after the other
    assert $m.pointsAt(0, @[0, 2], @[1, -1]) == "[1, 11]" and $m[0][@[0, 2]][_, @[1, -1]] == "[[1, 3], [9, 11]]"
    # an array of one integer with no axes is that integer
    assert $a[argsort(a)[0]] == "-3"
    # what is refused: a mask of another length, another dtype, a position out of its axis
    # also when the pair would fall inside the array, two ellipses, an axis kept in between
    assert fails(a[asarray(@[true, false], backend = backend)]) and fails(a[asarray(@[1.0], backend = backend)])
    assert fails(values(a[@[4]])) and fails(values(a[@[-5]]))
    assert fails(values(m.pointsAt(0, @[0], @[4]))) and fails(values(m.pointsAt(0, @[0], @[-5])))
    assert fails(m[…, …]) and fails(m[0, _, @[0, 1]]) and fails(m.pointsAt(@[0, 1], _, @[0, 1]))
    assert fails(m.pointsAt(@[0, 1], …, @[0, 1])) and fails(m.pointsAt(@[0, 1], newaxis, @[0, 1]))
    assert fails(m.pointsAt(_, asarray(@[true, false, true], backend = backend), @[0, 1]))
    # the two requests behind the brackets: a mask goes to the backend as it is
    let t = asarray(@[true, false, true], backend = backend)
    assert $takeWhere(m[0], t, 0) == "[[0, 1, 2, 3], [8, 9, 10, 11]]" and $takeWhere(m[0] * 2, t, -2) == $(m[0][t] * 2)
    assert fails(take(m[0], t, 0)) and fails(takeWhere(m[0], t, 1)) and fails(takeWhere(m[0], a, 0))
    assert fails(takeWhere(m, m > 5, 0)) and $takeWhere(m[1, 0], m[1, 0] < 0, 0) == "[]"
    assert $pick(m[1], 1, 2) == "[14, 18, 22]" and $pick(m[1], -1, 0) == "[12, 16, 20]" and shape(pick(a, 0, 1)).len == 0
    assert fails(pick(m, 0, 2)) and fails(pick(m, 0, -1)) and fails(pick(m, 3, 0))
    # two arrays in plain brackets could mean pairs or a block: they fail, and the two have names
    assert fails(m[@[0, 1], @[0, 1]]) and fails(m[0, @[0], @[0]]) and fails(m[@[0], _, @[0]])
    assert fails(m[_, m[0, _, 0] > 0, @[0, 1]])
    assert $m[0].blockAt(@[0, 2], @[1, -1]) == "[[1, 3], [9, 11]]" and shape(m.blockAt(@[0, 1, 1], _, @[0, 3])) == @[3, 3, 2]
    assert $m.blockAt(@[1], _, @[0, 3]) == $m[@[1]][_, _, @[0, 3]] and $m.blockAt(@[1, 0], 2, @[3]) == "[[23], [11]]"
    assert $m[0].blockAt(m[0, _, 0] > 0, @[0]) == "[[4], [8]]" and shape(m.blockAt(…, @[0, 1], @[2])) == @[2, 2, 1]
    assert $m[0].blockAt(reshape(asarray(@[0, 1], backend = backend), @[2, 1]), @[3]) == "[[[3]], [[7]]]"
    assert fails(values(m[0].blockAt(@[3], @[0]))) and fails(m.blockAt(m[_, _, 0] > 0, @[0]))
    assert fails(m[0].blockAt(asarray(@[true], backend = backend), @[0]))
    assert fails(m[0, 0, 0, @[0]]) and fails(m[0, 0, 0, 0, …]) and fails(a[@[0] | 2])

proc writing() {.canFail.} =
  # what an array picks is a copy
  let a = arange(6)
  let few = a[a > 3]
  few[_] = 100
  assert not sharesMemory(a, a[@[0, 1]]) and $a == "[0, 1, 2, 3, 4, 5]"
  # a write changes the numbers that every name sees, and a view's too
  let b = a
  let tail = a[3 .. _]
  a[a > 3] = 0
  assert $b == "[0, 1, 2, 3, 0, 0]" and $tail == "[3, 0, 0]"
  tail[tail == 0] = asarray(@[7, 8])
  assert $a == "[0, 1, 2, 3, 7, 8]"
  a[@[0, 0]] = asarray(@[1, 2])                   # named twice: the last one stays
  assert $a == "[2, 1, 2, 3, 7, 8]"
  # what is read is read before anything is written
  a[@[0, 1, 2, 3, 4, 5]] = a[_ | -1]
  assert $a == "[8, 7, 3, 2, 1, 2]"
  a[a > a[3]] = a[0]
  assert $a == "[8, 8, 8, 2, 1, 2]"
  a[_ ..< 3][@[0, 1]] = a[3 .. 4]
  assert $a == "[2, 1, 8, 2, 1, 2]"
  let flags = asarray(@[true, false, true])
  flags[flags] = false
  assert not toBool(any(flags))
  # a transposed array, whose items are not in reading order in memory
  let m = reshape(arange(6), @[2, 3])
  m.T[m.T > 3] = 0
  m.T[@[0]] = asarray(@[9, 8])
  assert $m == "[[9, 1, 2], [8, 0, 0]]"
  # what is refused leaves the array as it was
  assert refuses((a[a > 1] = asarray(@[1, 2]))) and refuses((a[a > 1] = 0.5)) and refuses((a[@[6]] = 1))
  assert refuses((a[@[0, 1]] = asarray(@[1, 2, 3]))) and refuses((a[asarray(@[1.5])] = 1))
  assert $a == "[2, 1, 8, 2, 1, 2]"
  var locked = arange(3)
  locked.writeable = false
  assert refuses((locked[locked > 0] = 1)) and refuses((locked[@[0]] = 1)) and refuses(locked[locked > 0] += 1)
  assert refuses((broadcastTo(arange(3), @[2, 3])[@[0]] = 1))

proc add1[T](a, m: Array; by: T): T {.canFail.} =
  a[m] += 1
  result = by

template bump(x, y: untyped) = x[x > y] += y

proc updating() {.canFail.} =
  # the trap: what a mask reads is a copy, and `a[m] += x` must change `a` all the same
  let a = arange(6)
  let b = a
  a[a > 3] += 10
  assert $b == "[0, 1, 2, 3, 14, 15]"
  a[@[0, 0, 1]] += 1                              # named twice, changed once
  assert $b == "[1, 2, 2, 3, 14, 15]"
  a[a > 3] -= asarray(@[4, 5])
  a[a > 3] //= 2
  a[a == 5] *= 3
  a[(a == 15)] %= 4
  a[a == 3] ^= 2
  assert $b == "[1, 2, 2, 9, 9, 9]"
  let f = asarray(@[1.0, -2.0, 3.0])
  f[f < 0] /= 4
  f[f < 0] += 0.25
  assert $f == "[1.0, -0.25, 3.0]"
  # with the array in a field, in a view, in parentheses, behind a template or a generic
  let box = Box(a: arange(4))
  box.a[box.a > 2] += 1
  (box.a[0 .. 1]) += 5
  (box.a[@[1]]) += 5
  assert $box.a == "[5, 11, 2, 4]"
  bump(box.a, 4)
  assert add1(box.a, box.a < 3, 7) == 7 and $box.a == "[9, 15, 3, 4]"
  let m = reshape(arange(12), @[3, 4])
  m[1][m[1] > 5] += 100
  m.T[@[0]] += 1
  m[…, 0 .. 1][_, @[1]] *= 2
  assert $m == "[[1, 2, 2, 3], [5, 10, 106, 107], [9, 18, 10, 11]]"
  # two lists of positions: written by name, and refused in plain brackets
  let g = zeros(@[3, 3], dtInt64)
  g.setPointsAt(@[0, 1, 2], @[0, 1, 2], asarray(@[1, 2, 3]))
  g.setBlockAt(@[0, 2], @[1, 2], 5)
  assert $g == "[[1, 5, 5], [0, 2, 0], [0, 5, 5]]"
  g.pointsAt(@[0, 1], @[0, 1]) += 10
  g.blockAt(@[1, 2], @[0, 2]) *= 2
  g[0 .. 1].blockAt(@[1], @[0, 1]) -= 1
  assert $g == "[[11, 5, 5], [-1, 11, 0], [0, 5, 10]]"
  assert refuses((g[@[0, 1], @[0, 1]] = 0)) and refuses(g[@[0, 1], @[0, 1]] += 1)
  assert refuses((g.pointsAt(@[0], @[0])[0] = 1)) and refuses(g.blockAt(@[0], @[0]).T += 1)
  assert refuses(g[@[0, 1]].setPointsAt(@[0], @[0], 1)) and $g[0] == "[11, 5, 5]"
  # the mask is worked out once
  asked = 0
  m[counted(m > 100)] -= 100
  assert asked == 1 and $m[1] == "[5, 10, 6, 7]"
  # a copy on the way to the numbers: the write would be lost, so it fails
  assert refuses((m[m > 5][0] = 1)) and refuses(m[m > 5][0] += 1) and refuses(m[@[0, 1]][0, _] += 1)
  assert refuses(m[@[0, 1]].T += 1) and refuses((m[@[0, 1]].T[0] = 1)) and refuses(reshape(m[@[0]], @[2, 2]) += 1)
  assert refuses((m[@[0, 1]][@[0]] = 1)) and refuses(squeeze(m[@[0]], 0) += 1)
  assert refuses(moveaxis(m[@[0, 1]], 0, 1) += 1) and refuses(asarray(m[@[0]]) += 1)
  assert refuses(astype(m[@[0]], dtInt64, copy = false) += 1) and refuses(to(m[@[0]], bkCpu) += 1)
  moveaxis(m, 0, 1)[0] += 1
  asarray(m)[_, 0] -= 1
  # the dtype stays, as for a whole array
  assert refuses(a[a > 3] += 0.5) and refuses(a[a > 3] += asarray(@[1, 2])) and refuses(f[f > 0] += asarray(@[@[1.0, 1.0]]))
  # a copy with a name of its own is an array like any other
  let few = m[m > 9]
  few += 1
  assert $few == "[11, 19, 11, 12]" and $m[1] == "[5, 10, 6, 7]"

proc recording() {.canFail.} =
  # a write is recorded, and every name of the array and every part of it sees it
  let t = asarray(@[1.0, -2.0, 3.0], backend = bkTape)
  let same = t
  t[t < 0] = 0
  assert $same == "[1.0, 0.0, 3.0]"
  t[t > 0] *= 2
  t[t > 5] -= 1
  t[t == 0] ^= 0
  assert $same == "[2.0, 1.0, 5.0]"
  let table = reshape(arange(6, backend = bkTape), @[2, 3], copy = true)
  table[_, asarray(@[true, false, true])] = 9
  assert $table == "[[9, 1, 9], [9, 4, 9]]"
  t[@[0]] = 4.0
  t[t > 1] = asarray(@[2.0, 5.0], backend = bkTape)
  t[0] -= 1.0
  t[@[0, 1]] += 1
  assert $same == "[2.0, 2.0, 5.0]"
  # a part sees a write into its array, and a write into a part is a write into the array;
  # what was computed before the write stays as it was
  let before = t[0 .. 1]
  let sum1 = sum(t)
  before[before > 0] = 3
  assert $t == "[3.0, 3.0, 5.0]" and toFloat(sum(before)) == 6.0
  t[t > 1] = 1
  assert $before == "[1.0, 1.0]" and $(before + 1) == "[2.0, 2.0]" and toFloat(item(before[0], [])) == 1.0
  assert toFloat(sum1) == 9.0 and $t[0 .. 1] == "[1.0, 1.0]"
  # a copy is an array of its own, and a read-only array is not written
  let apart = copy(t)
  t[t > 0] = 7
  assert $apart == "[1.0, 1.0, 1.0]" and $t == "[7.0, 7.0, 7.0]"
  var locked = asarray(@[1, 2], backend = bkTape)
  locked.writeable = false
  assert refuses((locked[locked > 1] = 0)) and $locked == "[1, 2]"
  assert has(bkCpu, capMasked) and has(bkTape, capMasked) and arrayNamespaceInfo().capabilities.booleanIndexing

try:
  reading()
  writing()
  updating()
  recording()
except ArrayError as e:
  assert false, e.msg

# what must not compile
when not defined(nimony):
  block:
    let a = arange(4)
    assert not compiles(a[1.5]) and not compiles(a[true]) and compiles(a[a > 1])
    # statements in front of the brackets would run twice
    assert not compiles((discard a; a[a > 1]) += 1)
