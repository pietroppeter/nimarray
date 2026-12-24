## The CPU backend's arrays are ways to read a buffer (decisions 0014, 0020 and 0021): what
## shares, what copies, what is read-only, and that nothing of it changes a value. The strides
## are NumPy's on 1720 chains of views (reference/chains.nim); the values of each function are
## the referee's business (tests/test_referee.nim).
import std/assertions
import nimarray
import nimarray/kernels
import ../reference/chains

include nimarray/compat/canfail

proc sameValues(a, b: Values): bool =
  result = a.dtype == b.dtype and sameShape(a.shape, b.shape) and a.f.len == b.f.len and
           a.i.len == b.i.len and a.u.len == b.u.len
  if result:
    for k in 0 ..< a.f.len:
      if a.f[k] != b.f[k] and (a.f[k] == a.f[k] or b.f[k] == b.f[k]): result = false    # a NaN is a NaN
    for k in 0 ..< a.i.len:
      if a.i[k] != b.i[k]: result = false
    for k in 0 ..< a.u.len:
      if a.u[k] != b.u[k]: result = false

# ---- reading reference/chains.nim, with what the three targets share

proc splitOn(s: string; sep: char): seq[string] =
  result = @[]
  var word = ""
  for ch in s:
    if ch == sep:
      result.add word
      word = ""
    else: word.add ch
  result.add word

proc trimmed(s: string): string =
  var first = 0
  var last = s.len - 1
  while first <= last and s[first] == ' ': first = first + 1
  while last >= first and s[last] == ' ': last = last - 1
  result = ""
  var k = first
  while k <= last:
    result.add s[k]
    k = k + 1

proc number(s: string): int =
  result = 0
  var negative = false
  for ch in s:
    if ch == '-': negative = true
    else: result = result * 10 + (ord(ch) - ord('0'))
  if negative: result = -result

proc numbers(s: string): seq[int] =
  result = @[]
  for word in splitOn(trimmed(s), ' '):
    if word.len > 0: result.add number(word)

proc sameInts(a, b: seq[int]): bool = sameShape(a, b)

proc step(a: Array; op: string): Array {.canFail.} =
  ## One operation of a chain, as tools/chains.py names them.
  result = a
  let words = splitOn(op, ' ')
  if words[0] == "reshape":
    var shape: seq[int] = @[]
    for k in 1 ..< words.len: shape.add number(words[k])
    result = reshape(a, shape)
  elif op == "T":
    var axes: seq[int] = @[]
    for k in 0 ..< ndim(a): axes.add ndim(a) - 1 - k
    result = permuteDims(a, axes)
  elif op == "copy": result = copy(a)
  elif op == "new0": result = a[newaxis]                       # np.expand_dims(a, 0)
  elif op == "pick0": result = a[1]                            # a[1]: one item, the axis goes
  elif op == "pick1": result = a[_, 1]                         # a[:, 1]
  else:
    let axis = ord(op[op.len - 1]) - ord('0')
    if op[0] == 's': result = slice(a, axis, step = 2)          # step0: a[::2]
    elif op[0] == 'r': result = slice(a, axis, step = -1)       # rev0: a[::-1]
    else: result = slice(a, axis, start = 1)                    # tail0: a[1:]

proc throughBrackets(chain: string): bool =
  ## Whether a chain takes one item (`pick`) or adds an axis (`new`).
  result = false
  for k in 0 ..< chain.len - 1:
    if (chain[k] == 'p' and chain[k + 1] == 'i') or (chain[k] == 'n' and chain[k + 1] == 'e'): result = true

proc sameStrides(got, wanted, shape: seq[int]; lenient: bool): bool =
  ## The same strides. After `a[1]` or `a[newaxis]` an axis of one item is not compared: the
  ## library makes both with a reshape, which gives such an axis the stride a reshape gives,
  ## where NumPy keeps the one it had. Nothing steps along an axis of one item, so no item is
  ## read elsewhere: the offset, the sharing and the items are still compared.
  result = got.len == wanted.len
  if result:
    for k in 0 ..< got.len:
      if got[k] != wanted[k] and not (lenient and shape[k] == 1): result = false

proc chains(): int {.canFail.} =
  ## Every chain of reference/chains.nim on the CPU backend: NumPy's shape, strides, offset,
  ## sharing and items. Returns how many were compared.
  result = 0
  let start = asarray(@[0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11])
  for line in splitOn(viewChains, '\n'):
    let parts = splitOn(line, '|')
    if parts.len != 6: continue
    var a = start
    for op in splitOn(parts[0], ';'): a = step(a, trimmed(op))
    assert sameInts(shape(a), numbers(parts[1])), "shape after " & parts[0]
    assert sameStrides(strides(a), numbers(parts[2]), shape(a), throughBrackets(parts[0])), "strides after " & parts[0]
    assert offset(a) == number(trimmed(parts[3])), "offset after " & parts[0]
    assert sharesMemory(a, start) == (trimmed(parts[4]) == "shared"), "sharing after " & parts[0]
    assert sameInts(toInts(a), numbers(parts[5])), "items after " & parts[0]
    result = result + 1

proc main() {.canFail.} =
  assert chains() == 1720

  # assignment shares, a view shares, a copy does not (decision 0014)
  let a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
  var b = a
  setItem(b, @[0, 0], scalar(10))
  assert toInt(item(a, @[0, 0])) == 10
  var column = slice(a, 1, 2)                       # a[:, 2:]
  assert sameShape(shape(column), @[2, 1]) and sharesMemory(column, a)
  setItem(column, @[1, 0], scalar(60))
  assert toInt(item(a, @[1, 2])) == 60 and toInt(item(a, @[-1, -1])) == 60
  var apart = copy(a)
  setItem(apart, @[0, 0], scalar(0))
  assert toInt(item(a, @[0, 0])) == 10 and not sharesMemory(apart, a)
  # a function never changes its inputs, and its answer shares nothing with them
  let sum = a + a
  assert not sharesMemory(sum, a) and toInt(item(a, @[0, 1])) == 2
  # astype copies unless told not to; promotion inside a function does not copy
  assert not sharesMemory(astype(a, dtInt64), a) and sharesMemory(astype(a, dtInt64, copy = false), a)

  # reshape: a view when it can, a copy when it cannot; `copy` says which is wanted
  let t = matrixTranspose(a)
  assert sharesMemory(t, a) and sameInts(strides(t), @[1, 3])
  assert sharesMemory(reshape(a, @[3, 2]), a) and sharesMemory(reshape(a, @[-1]), a)
  assert not sharesMemory(reshape(t, @[6]), a)
  assert not sharesMemory(reshape(a, @[6], copy = true), a)
  assert sharesMemory(reshape(a, @[6], copy = false), a)
  assert fails(reshape(t, @[6], copy = false))
  assert fails(reshape(a, @[4, 2])) and fails(reshape(a, @[-1, -1])) and fails(reshape(a, @[4, -1]))

  # read-only: the mark is on the numbers, through every name and view, for good (0020)
  var locked = asarray(@[1.0, 2.0, 3.0])
  var other = locked                                # made before the mark
  var view = slice(locked, 0, 1)                    # made before the mark
  assert locked.writeable and other.writeable and view.writeable
  locked.writeable = false
  assert not locked.writeable and not other.writeable and not view.writeable
  assert refuses(setItem(other, @[0], scalar(9.0))) and refuses(setItem(view, @[0], scalar(9.0)))
  var later = reshape(locked, @[3, 1])              # made after the mark
  assert refuses(setItem(later, @[0, 0], scalar(9.0)))
  assert toFloat(item(locked, @[0])) == 1.0
  var again = locked
  assert refuses((again.writeable = true))
  var unlocked = copy(locked)
  assert unlocked.writeable
  setItem(unlocked, @[0], scalar(9.0))
  assert toFloat(item(unlocked, @[0])) == 9.0 and toFloat(item(locked, @[0])) == 1.0
  # reading a read-only array, and computing with it, is as before
  assert toFloat(item(locked + locked, @[2])) == 6.0
  # a broadcast view is read-only by itself, its source is not
  var source = asarray(@[1, 2, 3])
  var wide = broadcastTo(source, @[2, 3])
  assert sameInts(strides(wide), @[0, 1]) and not wide.writeable and source.writeable
  assert refuses(setItem(wide, @[0, 0], scalar(5)))
  setItem(source, @[0], scalar(5))
  assert toInt(item(wide, @[1, 0])) == 5
  assert fails(broadcastTo(source, @[2, 4])) and fails(broadcastTo(source, @[3]) + asarray(@[1, 2]))

  # a scalar: one element, without a seq; written with the array's dtype
  var small = asarray(@[1, 2, 3], dtUint8)
  assert item(small, @[1]).dtype == dtUint8 and toInt(item(small, @[1])) == 2
  setItem(small, @[1], scalar(200))
  assert toInt(item(small, @[1])) == 200
  assert refuses(setItem(small, @[1], scalar(300))) and refuses(setItem(small, @[1], scalar(-1)))
  assert refuses(setItem(small, @[1], scalar(1.5))) and fails(item(small, @[3])) and fails(item(small, @[-4]))
  assert fails(item(small, @[0, 0]))
  var singles = asarray(@[0.0], dtFloat32)
  setItem(singles, @[0], scalar(0.1))
  assert toFloat(item(singles, @[0])) == toSingle(0.1)
  setItem(singles, @[0], scalar(3))                 # an integer into a float array
  assert toFloat(item(singles, @[0])) == 3.0

  # from seqs and back, in one call each
  let table = asarray(@[@[1.5, 2.5], @[3.5, 4.5], @[5.5, 6.5]])
  assert sameShape(shape(table), @[3, 2]) and ndim(table) == 2 and size(table) == 6
  assert toFloats(table)[5] == 6.5 and toRows(table)[2][0] == 5.5 and toRows(table).len == 3
  assert fails(asarray(@[@[1.0, 2.0], @[3.0]]))
  assert toBools(asarray(@[@[true, false]]))[0] and fails(toInts(table)) and fails(toBools(table))

  # an array with no axis, and one with no item
  let zero = reshape(asarray(@[7.0]), @[])
  assert ndim(zero) == 0 and size(zero) == 1 and toFloat(item(zero, @[])) == 7.0
  assert sameShape(shape(zero + table), @[3, 2]) and toFloats(zero + table)[0] == 8.5
  let empty = asarray(newSeq[float](0))
  assert size(empty + empty) == 0 and size(reshape(empty, @[0, 3])) == 0
  assert sameShape(shape(reshape(empty, @[2, 0]) + zero), @[2, 0])

  # every loop of the backend reads through strides: an operation on a view is the operation
  # on a copy of it, for every dtype; and a conversion is the kernels' on its values
  let base = asarray(@[@[3, -7, 0, 1], @[8, 2, -1, 5], @[-4, 6, 9, -2]])
  for d in DType:
    if kind(d) == dkComplex: continue
    let x = astype(base, d)
    let views = @[matrixTranspose(x), slice(x, 1, step = -1), slice(x, 0, step = 2),
                  slice(slice(x, 1, 1, 3), 0, step = -2), broadcastTo(slice(x, 0, 1, 2), @[3, 4])]
    for v in views:
      assert not (sameInts(strides(v), @[4, 1]) and offset(v) == 0)
      let c = copy(v)
      assert sameInts(strides(c), rowStrides(shape(c))) and offset(c) == 0
      assert sameValues(values(v), values(c))
      for op in UnaryOp:
        if supports(op, d):
          assert sameValues(values(apply(op, v)), values(apply(op, c))), name(op) & " " & name(d)
      for op in BinaryOp:
        if supports(op, d):
          var w = slice(v, 1, step = -1)             # a second view, read the other way
          if op == bPow and kind(d) == dkSigned: w = abs(w)     # no negative power of an integer
          assert sameValues(values(apply(op, v, w)), values(apply(op, c, copy(w)))), name(op) & " " & name(d)
      for to in DType:
        if kind(to) == dkComplex: continue
        if kind(d) == dkFloat and kind(to) != dkFloat and to != dtBool: assert fails(astype(v, to))
        else: assert sameValues(values(astype(v, to)), castValues(values(v), to)), name(d) & " to " & name(to)

try:
  main()
except ArrayError as e:
  assert false, e.msg

# an index is any list of integers: a literal in brackets makes no seq
block:
  proc brackets() {.canFail.} =
    var a = asarray(@[@[1, 2, 3], @[4, 5, 6]])
    assert toInt(item(a, [1, 2])) == 6 and toInt(item(a, @[1, 2])) == 6
    setItem(a, [0, 0], scalar(9))
    assert toInt(item(a, [0, 0])) == 9
  try:
    brackets()
  except ArrayError as e:
    assert false, e.msg
