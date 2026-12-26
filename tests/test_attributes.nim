## What an array says of itself: `dtype`, `shape`, `ndim`, `size`, `backend`, and `to`, which takes
## it to another backend. Every array of the referee's files, the arguments and NumPy's answers, is
## made on every backend: it must say the dtype and the shape NumPy wrote, and keep its numbers when
## it moves.
import std/assertions
when defined(nimony):
  import std/syncio
import narry
import narry/defaults
import ../tools/referee
import ../tools/conformance
import ../reference/values/index

include narry/compat/canfail

proc sameNumbers(a, b: Values): bool =
  ## The same bits, so that a NaN is itself and a zero keeps its sign.
  result = a.f.len == b.f.len and a.i == b.i and a.u == b.u
  if result:
    for k in 0 ..< a.f.len:
      if not sameBits(a.f[k], b.f[k]): return false

proc check(want: RefArray): int {.canFail.} =
  ## The array of the file, on each backend and from it to each other one. Answers 1, to be counted.
  var ok = true
  let numbers = toValues(want, ok)
  if not ok: return 0
  var n = 1
  for length in want.shape: n = n * length
  for here in Backend:
    if not held(numbers.dtype, here): continue
    let a = asarray(numbers, here)
    assert backend(a) == here
    assert name(dtype(a)) == want.dtype
    assert shape(a) == want.shape
    assert ndim(a) == want.shape.len
    assert size(a) == n
    for there in Backend:
      if not held(numbers.dtype, there): continue
      let b = to(a, there)
      assert backend(b) == there
      assert dtype(b) == dtype(a) and shape(b) == shape(a)
      assert sameNumbers(values(b), numbers)
  result = 1

proc checkAll(): int {.canFail.} =
  result = 0
  for item in referenceValues():
    let file = parseReference(item[1])
    for c in file.cases:
      for a in c.args:
        if a.kind == "array": result = result + check(a.arr)
      if c.expected.dtype.len > 0: result = result + check(c.expected)

var checked = 0
when failuresCanBeCaught:
  try: checked = checkAll()
  except ArrayError as e:
    echo e.msg
    assert false
else:
  checked = checkAll()
echo "attributes: ", checked, " arrays"
assert checked > 20000
