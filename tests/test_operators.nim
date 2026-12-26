## Operators and brackets: what the referee's values do not say. The dtype a number takes
## beside an array, what the in-place operators and the writes through brackets share and
## refuse, that a view through brackets copies nothing, what fails between the brackets, and
## that the brackets are written the same on every backend. The values are the referee's
## business (tests/test_referee.nim).
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc sameInts(a, b: seq[int]): bool =
  result = a.len == b.len
  if result:
    var k = 0
    while k < a.len:
      if a[k] != b[k]: result = false
      k = k + 1

proc main() {.canFail.} =
  for backend in Backend:
    if not held(dtInt8, backend): continue
    let small = asarray(@[1, 2, 3], dtInt8, backend)
    let floats = asarray(@[0.5, 1.5], dtFloat32, backend)
    let bools = asarray(@[true, false], backend)

    # a number beside an array takes the array's dtype
    assert dtype(small + 1) == dtInt8 and dtype(1 + small) == dtInt8 and backend(small + 1) == backend
    assert dtype(small + 0.5) == dtFloat64 and dtype(0.5 * small) == dtFloat64
    assert dtype(floats + 1) == dtFloat32 and dtype(floats * 0.5) == dtFloat32 and dtype(2.0 / floats) == dtFloat32
    assert dtype(bools + 1) == dtInt64 and dtype(bools + 0.5) == dtFloat64
    assert fails(small + 300) and fails(300 * small)             # 300 is not an int8
    assert fails(asarray(@[1], dtUint8, backend) - (-1))         # nor -1 a uint8
    assert dtype(small / 2) == dtFloat64 and dtype(small / small) == dtFloat64      # integers divided: floats
    assert toFloat((small / 300)[2]) == 0.01 and dtype(bools / bools) == dtFloat64  # 300 need not fit an int8
    assert sameInts(shape(small + 1), @[3]) and sameInts(shape(reshape(small, @[3, 1]) * small), @[3, 3])

    # comparisons answer with bools, and a number too large for the dtype still compares
    assert dtype(small == 2) == dtBool and dtype(small < small) == dtBool and dtype(1.5 >= small) == dtBool
    assert sameInts(toInts(astype(small < 300, dtInt64)), @[1, 1, 1])
    assert sameInts(toInts(astype(small != 2, dtInt64)), @[1, 0, 1])
    assert sameInts(toInts(astype(small > 1 and small < 3, dtInt64)), @[0, 1, 0])
    assert sameInts(toInts(astype(not (small > 1) or small == 3, dtInt64)), @[1, 0, 1])
    assert sameInts(toInts(astype(bools xor bools, dtInt64)), @[0, 0])
    # a bool beside an integer is a comparison that ran too early: `a and b == c`
    assert dtype(small and small) == dtInt8 and dtype(bools and bools) == dtBool
    assert fails(small and small == 1) and fails(1 or small == 1) and fails(bools xor 1) and fails(floats and floats)
    assert toBool(all(small == small)) and not toBool(any(small > 3))

    # Python's floor division and remainder, not Nim's div and mod
    assert sameInts(toInts(asarray(@[7, -7], backend = backend) // 2), @[3, -4])
    assert sameInts(toInts(asarray(@[7, -7], backend = backend) % 3), @[1, 2])

    # the matrix product, in parentheses beside another operator
    let m = asarray(@[@[1, 2], @[3, 4]], backend = backend)
    assert sameInts(toInts(m ∙ m), @[7, 10, 15, 22])
    assert sameInts(toInts(m ∙ m + 1), @[8, 11, 16, 23])
    assert sameInts(toInts(m ∙ (m + 1)), @[10, 13, 22, 29])
    assert sameInts(toInts(m ∙ m ∙ m), @[37, 54, 81, 118])        # a chain, from the left
    # as strong as `*`: the product first, on either side of a sum, of a comparison, after a minus
    assert sameInts(toInts(1 + m ∙ m), @[8, 11, 16, 23]) and sameInts(toInts(m ∙ m + m ∙ m), @[14, 20, 30, 44])
    assert sameInts(toInts(astype(m ∙ m == m ∙ m, dtInt64)), @[1, 1, 1, 1])
    assert sameInts(toInts(-m ∙ m), @[-7, -10, -15, -22]) and sameInts(toInts(2 * m ∙ m), @[14, 20, 30, 44])
    assert sameInts(toInts(m.matmul(m)), @[7, 10, 15, 22])
    assert sameInts(toInts(m.T ∙ m), @[10, 14, 14, 20]) and sameInts(toInts(m.T.T), @[1, 2, 3, 4])
    assert sameInts(toInts(m.mT), @[1, 3, 2, 4]) and fails(small.T) and sharesMemory(m.T, m) == has(backend, capViews)
    # a number where a function takes an array
    assert sameInts(toInts(maximum(m, 3)), @[3, 3, 3, 4]) and sameInts(toInts(minimum(2, m)), @[1, 2, 2, 2])
    assert dtype(maximum(small, 2)) == dtInt8 and dtype(maximum(small, 0.5)) == dtFloat64
    assert fails(maximum(small, 300))
    assert sameInts(shape(asarray(0.5, backend = backend)), @[]) and dtype(asarray(3, backend = backend)) == dtInt64
    assert toBool(asarray(true, backend)) and toFloat(asarray(0.5, dtFloat32, backend)) == 0.5
    assert sameInts(toInts((m ∙ m ∙ m) - 1), @[36, 53, 80, 117])

    # the brackets read the same on every backend
    let a = reshape(arange(24, backend = backend), @[2, 3, 4])
    assert backend(a[1]) == backend and sameInts(shape(a[1]), @[3, 4]) and sameInts(shape(a[1, 2]), @[4])
    assert sameInts(shape(a[1, 2, 3]), @[]) and toInt(a[1, 2, 3]) == 23 and toFloat(a[^1, ^1, ^1]) == 23.0
    assert sameInts(shape(a[_, 0 .. 1]), @[2, 2, 4]) and sameInts(shape(a[_, _, 1 .. ^1 | 2]), @[2, 3, 2])
    assert sameInts(toInts(a[0, 0 .. 1, 1 .. 2]), @[1, 2, 5, 6])
    assert sameInts(toInts(a[0, 0 ..< 2, 1 ..< 3]), @[1, 2, 5, 6])
    assert sameInts(toInts(a[0, _, 0]), @[0, 4, 8]) and sameInts(toInts(a[0, 0 .. ^1, 0]), @[0, 4, 8])
    assert sameInts(toInts(a[^1, ^1, ^1 .. 0 | -1]), @[23, 22, 21, 20])
    assert sameInts(toInts(a[0, 0, 1 ..< ^1]), @[1, 2]) and sameInts(toInts(a[0, 0, (0 .. 3) | 3]), @[0, 3])
    assert sameInts(shape(a[newaxis]), @[1, 2, 3, 4]) and sameInts(shape(a[_, newaxis, 0]), @[2, 1, 4])
    assert sameInts(shape(a[1, 2 .. 1]), @[0, 4]) and sameInts(shape(a[0 ..< 0]), @[0, 3, 4])
    assert sameInts(shape(a[0, 0, 0, newaxis, newaxis, newaxis]), @[1, 1, 1])
    # an end left open with `_`: where the walk along the axis starts or stops
    assert sameInts(toInts(a[0, 0, 1 .. _]), @[1, 2, 3]) and sameInts(toInts(a[0, 0, _ .. 1]), @[0, 1])
    assert sameInts(toInts(a[0, 0, _ ..< 1]), @[0]) and sameInts(toInts(a[0, 0, _ ..< ^1]), @[0, 1, 2])
    assert sameInts(toInts(a[0, 0, ^2 .. _]), @[2, 3]) and sameInts(toInts(a[0, 0, _ .. ^3]), @[0, 1])
    assert sameInts(toInts(a[0, 0, _ .. _]), @[0, 1, 2, 3]) and sameInts(toInts(a[0, 0, _.._|2]), @[0, 2])
    assert sameInts(toInts(a[0, 0, 1 .. _ | 2]), @[1, 3]) and sameInts(toInts(a[0, 0, (_ .. 2) | 2]), @[0, 2])
    assert sameInts(toInts(a[0, 0, 2 .. _ | -1]), @[2, 1, 0]) and sameInts(toInts(a[0, 0, _ .. 2 | -1]), @[3, 2])
    assert sameInts(shape(a[2 .. _]), @[0, 3, 4]) and sameInts(shape(a[_ ..< 0]), @[0, 3, 4])
    let two = 2
    assert sameInts(shape(a[_, two .. _, _ ..< two]), @[2, 1, 2])
    assert fails(a[3 .. _]) and fails(a[_ .. 2]) and fails(a[-1 .. _]) and fails(a[_ .. -2]) and fails(a[^3 .. _])
    # what fails: a negative number, an index or a range out of the axis, too many indices
    assert fails(a[-1]) and fails(a[2]) and fails(a[^3]) and fails(a[0, 3]) and fails(a[0, 0, 0, 0])
    assert fails(a[0 .. 2]) and fails(a[0, 1 .. 3]) and fails(a[-1 .. 1]) and fails(a[0 .. -2])
    assert fails(a[_ | 0]) and fails(index(a, [stepped(toIndex(1), 2)]))
    assert fails(toFloat(a[0])) and fails(toInt(asarray(@[1.5], backend = backend)))

  # on the CPU backend a view through brackets copies nothing, and shares
  let a = reshape(arange(12), @[3, 4])
  let column = a[_, 1]
  assert sharesMemory(column, a) and sameInts(strides(column), @[4]) and offset(column) == 1
  assert sameInts(strides(a[_ | -1, 1 .. ^1 | 2]), @[-4, 2]) and offset(a[_ | -1, 1 .. ^1 | 2]) == 9
  assert sharesMemory(a[1, 2], a) and offset(a[^1, ^1]) == 11 and sharesMemory(a[newaxis, 0], a)

  # writing through brackets changes the numbers every name sees
  let b = a
  a[0] = asarray(@[10, 20, 30, 40])
  a[1 .. 2, ^1] = 7
  a[^1, 0] = true
  column[2] = 5                                   # the view writes into `a` too
  assert sameInts(toInts(b), @[10, 20, 30, 40, 4, 5, 6, 7, 1, 5, 10, 7])
  a[_, 0] = a[_, 1]                               # a part of the array into another part
  a[0, 1 .. 3] = a[0, 0 .. 2]                     # that overlaps what it reads
  assert sameInts(toInts(b[0]), @[20, 20, 20, 30]) and sameInts(toInts(b[_, 0]), @[20, 5, 5])
  assert refuses((a[0] = asarray(@[1, 2, 3])))      # a shape that does not fit
  assert refuses((a[0, 0] = 2.5))                   # a float into integers: NumPy would cut it
  assert refuses((a[0] = asarray(@[1.5, 2.5, 3.5, 4.5])))
  assert refuses((a[5] = 1)) and refuses((a[-1] = 1))
  let narrow = zeros(3, dtInt8)
  assert refuses((narrow[0] = 300))
  narrow[_] = asarray(@[1, 2, 3])                 # int64 into int8: converted
  assert dtype(narrow) == dtInt8 and sameInts(toInts(narrow), @[1, 2, 3])

  let open0 = zeros(5, dtInt64)
  open0[3 .. _] = 1
  open0[_ ..< 2] = asarray(@[7, 8])
  open0[_ .. 3 | -1] -= 1
  assert sameInts(toInts(open0), @[7, 8, 0, 0, 0])

  # in place: the numbers change for every name, the dtype and the shape stay
  let c = asarray(@[1, 2, 3], dtInt8)
  let d = c
  c += 1
  c *= asarray(@[2, 2, 2], dtInt64)               # int64 written back as int8, as NumPy
  c[1 .. 2] -= 1
  assert sameInts(toInts(d), @[4, 5, 7]) and dtype(d) == dtInt8
  c //= 2
  c %= 2
  assert sameInts(toInts(d), @[0, 0, 1])
  assert refuses(c += 0.5) and refuses(c /= 2)    # a float cannot be written into integers
  assert refuses(c += asarray(@[@[1, 2, 3], @[4, 5, 6]], dtInt8))   # nor a larger shape
  assert refuses(c += 300)
  let f = asarray(@[1.0, 2.0], dtFloat32)
  f /= 4
  f += asarray(@[1.0, 1.0])                       # float64 written back as float32
  f -= asarray(@[1, 1])
  assert dtype(f) == dtFloat32 and toFloat(f[0]) == 0.25 and toFloat(f[1]) == 0.5
  let u = asarray(@[1, 2], dtUint8)
  assert refuses(u += asarray(@[1, 1], dtInt8))   # uint8 + int8 is int16: not written into uint8

  # a read-only array is not written, through any name, view or operator (decision 0020)
  var locked = arange(4)
  let view = locked[1 .. 2]
  locked.writeable = false
  assert refuses((locked[0] = 9)) and refuses((view[0] = 9)) and refuses(locked += 1) and refuses(view *= 2)
  assert refuses((broadcastTo(arange(3), @[2, 3])[0] = 1))
  assert sameInts(toInts(locked + 1), @[1, 2, 3, 4])

  # a backend that records is read and written with brackets and operators
  let t = asarray(@[1, 2, 3], dtInt64, bkTape)
  assert backend((t + 1)[1 .. ^1]) == bkTape and sameInts(toInts((t + 1)[1 .. ^1] * 2), @[6, 8])
  t += 1
  t[0] = 7
  assert sameInts(toInts(t), @[7, 3, 4])

try:
  main()
except ArrayError as e:
  assert false, e.msg

# what must not compile
when not defined(nimony):
  block:
    let x = asarray(@[@[1.0, 2.0], @[3.0, 4.0]])
    # the characters that look like the matrix product are not operators
    assert not compiles(x · x) and not compiles(x ⋅ x) and not compiles(x • x)
    # nothing to leave out of an end left open
    assert not compiles(x[0 ..< _]) and compiles(x[0 .. _])
    # a comparison of arrays is an array, not a bool, and a lone `_` is nothing outside brackets
    assert not compiles((if x == x: 1 else: 2))
