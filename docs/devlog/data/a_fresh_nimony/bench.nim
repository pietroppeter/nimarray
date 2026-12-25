## Times what the library does with one array or two, before and after the step Faster loops: a line per case,
## `size name nanoseconds an item`. `bench 10` runs one size; with no argument, all of them.
## `numpy_bench.py` has the same cases, under the same names.
import timing        # the clock of the post *How array loops get fast*
import nimarray
import std/math
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc numbers(n: int; first: float; d: DType): Array {.canFail.} =
  ## 0, 2, 4, ... 12 and again, from `first`.
  var v: seq[float] = @[]
  for i in 0 ..< n: v.add first + float(i mod 7) * 2.0
  result = astype(asarray(v), d)

proc shuffled(n: int): seq[int] =
  ## 0 ..< n in an order without a pattern, the same on every target.
  result = @[]
  for i in 0 ..< n: result.add i
  var seed = 12345
  var i = n - 1
  while i > 0:
    seed = (seed * 1103 + 12289) mod 1048576
    let j = seed mod (i + 1)
    let kept = result[i]
    result[i] = result[j]
    result[j] = kept
    i = i - 1

var kept {.threadvar.}: int            # Nimony has no global that a procedure may change
template put(n: int; name: string; items: int; body: untyped) =
  ## `items` is what the time is divided by.
  let each = nsEach(batchFor(items), (kept += ndim(body)))
  echo n, " ", name, " ", r3(each / float(items))

proc putAdd(w, m: Array): Array {.canFail.} =
  w[m] += 1.0
  result = w
proc putZero(w, m: Array): Array {.canFail.} =
  w[m] = 0.0
  result = w

proc elementwise(n: int) {.canFail.} =
  let a = numbers(n, 1.0, dtFloat64)
  let b = numbers(n, 0.5, dtFloat64)
  let i = numbers(n, 1.0, dtInt64)
  let j = numbers(n, 3.0, dtInt64)
  let p = numbers(n, 1.0, dtUint8)
  let q = numbers(n, 3.0, dtUint8)
  let m = a > b
  put n, "a + b", n, a + b
  put n, "a + 1.0", n, a + 1.0
  put n, "a < b", n, a < b
  put n, "a < 3.0", n, a < 3.0
  put n, "bytes <", n, p < q
  put n, "sqrt", n, sqrt(a)
  put n, "sqrt(a * a)", n, sqrt(a * a)
  put n, "abs", n, abs(a)
  put n, "-a", n, -a
  put n, "floor", n, floor(b)
  put n, "exp", n, exp(b)
  put n, "isnan", n, isnan(a)
  put n, "a // b", n, a // b
  put n, "a % b", n, a % b
  put n, "int64 //", n, i // j
  put n, "int64 and", n, (i and j)
  put n, "bytes and", n, (p and q)
  put n, "bools and", n, (m and m)
  put n, "to float32", n, astype(a, dtFloat32)
  put n, "to int64", n, astype(a, dtInt64)
  put n, "int64 to float64", n, astype(i, dtFloat64)
  put n, "bytes to float64", n, astype(p, dtFloat64)
  put n, "bool to int64", n, astype(m, dtInt64)
  put n, "where", n, where(m, a, b)

proc reductions(n: int) {.canFail.} =
  let a = numbers(n, 1.0, dtFloat64)
  let i = numbers(n, 1.0, dtInt64)
  let p = numbers(n, 1.0, dtUint8)
  put n, "sum", n, sum(a)
  put n, "sum float32", n, sum(astype(a, dtFloat32))
  put n, "sum int64", n, sum(i)
  put n, "sum bytes", n, sum(p)
  put n, "max", n, max(a)
  put n, "any", n, any(a < 0.0)
  put n, "argmax", n, argmax(a)
  put n, "variance", n, variance(a)
  put n, "cumulativeSum", n, cumulativeSum(a)
  put n, "sum but nan", n, sum(where(isnan(a), 0.0, a))
  let tens = reshape(a, @[-1, 10])
  put n, "argmax of tens", n, argmax(tens, axis = 1)
  put n, "sum of tens", n, sum(tens, axis = 1)
  let fives = reshape(a, @[-1, 5])
  put n, "table - column", n, fives - fives[_, 1 .. 1]
  put n, "table - row", n, fives - fives[1]

proc squares(side: int) {.canFail.} =
  let n = side * side
  let s = reshape(numbers(n, 1.0, dtFloat64), @[side, side])
  put side, "sum down", n, sum(s, axis = 0)
  put side, "sum across", n, sum(s, axis = 1)
  put side, "max down", n, max(s, axis = 0)
  put side, "s + s.T", n, s + s.T

proc product(side: int) {.canFail.} =
  let s = reshape(numbers(side * side, 1.0, dtFloat64), @[side, side])
  put side, "matmul", side * side * side, matmul(s, s)

proc picks(n: int) {.canFail.} =
  let a = numbers(n, 1.0, dtFloat64)
  let x = asarray(shuffled(n))
  let m = x % 2 == 0                       # half of the places, with no pattern
  let w = copy(a)
  put n, "a[mask]", n, a[m]
  put n, "w[mask] += 1", n, putAdd(w, m)
  put n, "w[mask] = 0", n, putZero(w, m)
  put n, "nonzero", n, nonzero(m)[0]
  put n, "a[places]", n, a[x]

proc orders(n: int) {.canFail.} =
  let x = astype(asarray(shuffled(n)), dtFloat64)
  let places = argsort(x)
  let few = x // 100.0
  put n, "sort", n, sort(x)
  put n, "argsort", n, argsort(x)
  put n, "searchsorted", n, searchsorted(sort(x), x)
  put n, "uniqueValues", n, uniqueValues(few)
  put n, "uniqueCounts", n, uniqueCounts(few).counts
  put n, "isin", n, isin(x, few)
  put n, "takeAlongAxis", n, takeAlongAxis(x, places)

proc pairsOfFloats(n: int) {.canFail.} =
  let z = complex(numbers(n, 1.0, dtFloat64), numbers(n, 0.5, dtFloat64))
  put n, "complex abs", n, abs(z)
  put n, "complex sum", n, sum(z)
  put n, "complex *", n, z * z
  put n, "complex * and +", n, z * z + z
  put n, "complex /", n, z / z
  put n, "complex exp", n, exp(z)
  put n, "complex sqrt", n, sqrt(z)

proc few() {.canFail.} =
  ## Per call, not per item: what a small array costs beside its numbers.
  let a = reshape(numbers(12, 1.0, dtFloat64), @[3, 4])
  let row = a[0]
  put 1, "a[1]", 1, a[1]
  put 1, "a[1, 2]", 1, a[1, 2]
  put 1, "row[1 .. 2]", 1, row[1 .. 2]
  put 1, "a[_, 1]", 1, a[_, 1]
  put 1, "row + 1.0", 1, row + 1.0
  put 1, "row + row", 1, row + row
  put 1, "a + a", 1, a + a
  put 1, "sum(row)", 1, sum(row)
  put 1, "a.T", 1, a.T
  let each = nsEach(1000, (if item(a, [1, 2]).f > 0.0: kept += 1))
  echo "1 item(a, [1, 2]) ", r3(each)

proc trial(n: int) {.canFail.} =
  let a = numbers(n, 1.0, dtFloat64)
  let f = numbers(n, 1.0, dtFloat32)
  let g = numbers(n, 0.5, dtFloat32)
  put n, "f32 +", n, f + g
  put n, "f32 sum", n, sum(f)
  put n, "f32 exp", n, exp(g)
  put n, "f32 sqrt", n, sqrt(f)
  let wide = numbers(2 * n, 1.0, dtFloat64)
  let v = wide[0 .. _ | 2]
  put n, "strided +", n, v + v
  put n, "strided sum", n, sum(v)
  put n, "strided exp", n, exp(v)
  let t = reshape(a, @[-1, 10])
  put n, "standardise", n, (t - mean(t, axis = 0)) / std(t, axis = 0)
  put n, "softmax", n, exp(t) / sum(exp(t), axis = 1, keepdims = true)
  put n, "a + b * c", n, a + wide[0 ..< n] * a

proc run(n: int) {.canFail.} =
  if n == 1: few()
  else:
    elementwise(n)
    reductions(n)
    picks(n)
    orders(n)
    pairsOfFloats(n)
    trial(n)

proc all() {.canFail.} =
  for n in [1, 10, 1000, 1_000_000]: run(n)
  for side in [1000, 1024]: squares(side)
  for side in [10, 100, 400]: product(side)

when failuresCanBeCaught:
  try: all()
  except ArrayError as e: echo e.msg
else: all()
sure kept > 0
