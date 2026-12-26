## Casts, the limits of a dtype, what the library says of itself, and `$` of an array, which is
## the same text on Nim, on Nimony and on JavaScript. NumPy's values for the first three are the
## referee's (tests/test_referee.nim); here is what NumPy has no answer for, and the text.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc casts() {.canFail.} =
  # a float loses its fraction; out of the range it becomes the nearest end, a NaN 0 (decision 0047)
  let x = asarray(@[0.0, 1.9, -1.9, 127.9, 128.0, -128.9, -129.0, 3.0e9, -3.0e9, 1.0e19, -1.0e19, 1.0e300, inf, -inf, nan])
  for backend in Backend:
    if not held(dtInt64, backend): continue
    for source in [dtFloat64, dtFloat32]:
      let y = astype(to(x, backend), source)
      assert $astype(y, dtInt8) == "[0, 1, -1, 127, 127, -128, -128, 127, -128, 127, -128, 127, 127, -128, 0]"
      assert $astype(y, dtUint8) == "[0, 1, 0, 127, 128, 0, 0, 255, 0, 255, 0, 255, 255, 0, 0]"
      assert $astype(y, dtUint16) == "[0, 1, 0, 127, 128, 0, 0, 65535, 0, 65535, 0, 65535, 65535, 0, 0]"
      assert $astype(y, dtInt32) == "[0, 1, -1, 127, 128, -128, -129, 2147483647, -2147483648, 2147483647, " &
        "-2147483648, 2147483647, 2147483647, -2147483648, 0]"
      assert $astype(y, dtUint32) == "[0, 1, 0, 127, 128, 0, 0, 3000000000, 0, 4294967295, 0, 4294967295, 4294967295, 0, 0]"
      assert $astype(y[7 .. 14], dtInt64) == "[3000000000, -3000000000, 9223372036854775807, -9223372036854775808, " &
        "9223372036854775807, 9223372036854775807, -9223372036854775808, 0]"
      let large = $astype(y[9 .. 14], dtUint64)
      let top = "0, 18446744073709551615, 18446744073709551615, 0, 0]"
      assert large == "[" & (if source == dtFloat64: "10000000000000000000, " else: "9999999980506447872, ") & top
      # as a bool, everything that is not zero is true, a NaN too
      assert toInt(sum(astype(y, dtBool))) == 14
  # what canCast calls safe comes back the same
  for a in arrayNamespaceInfo().dtypes:
    for b in arrayNamespaceInfo().dtypes:
      if canCast(a, b):
        let y = astype(asarray(@[0, 1, 1, 0]), a)
        var there = astype(y, b)
        if isComplex(b) and not isComplex(a): there = real(there)     # the way back is asked for (decision 0052)
        assert toBool(all(astype(there, a) == y))

proc limits() {.canFail.} =
  # the limits are what the numbers of the library do
  for d in [dtFloat32, dtFloat64]:
    let info = finfo(d)
    let one = ones(1, d)
    assert toFloat((one + info.eps)[0]) > 1.0
    assert toFloat((one + info.eps / 2.0)[0]) == 1.0
    assert not toBool(isfinite(asarray(info.max, d) * 2.0))
    assert finfo(zeros(3, d)).max == info.max
  assert finfo(dtComplex128).dtype == dtFloat64
  assert fails(finfo(dtInt8)) and fails(finfo(dtBool)) and fails(iinfo(dtFloat64)) and fails(iinfo(dtBool))
  for d in arrayNamespaceInfo().dtypes("integral"):
    let info = iinfo(d)
    # one more than the largest wraps around to the smallest
    let top = filled(d, @[], info.max)
    assert toBool(top + 1 == filled(d, @[], info.min))
    assert iinfo(top).bits == bits(d)

proc types() {.canFail.} =
  let a = asarray(@[1, 2], dtInt8)
  let x = asarray(@[0.5], dtFloat32)
  assert resultType(a, x) == dtFloat32 and resultType(a, dtInt32) == dtInt32 and resultType(dtInt32, x) == dtFloat64
  assert resultType(a, 1) == dtype(a + 1) and resultType(a, 0.5) == dtype(a + 0.5) and resultType(x, 0.5) == dtype(x + 0.5)
  assert resultType(a, true) == dtInt8 and resultType(x, 1) == dtFloat32
  assert resultType([a, asarray(@[1], dtUint16), x]) == dtFloat32
  # a float beside them gives a uint64 and a signed integer a dtype
  assert resultType([dtUint64, dtInt8, dtFloat32]) == dtFloat64
  assert fails(resultType([dtUint64, dtInt8])) and fails(resultType([dtUint64, dtBool, dtInt64]))
  assert canCast(a, dtInt16) and not canCast(a, dtUint8) and not canCast(dtInt64, dtUint64)

proc folds() {.canFail.} =
  let small = asarray(@[100, 100, 100], dtInt8)
  assert dtype(sum(small, dtInt8)) == dtInt8 and toInt(sum(small, dtInt8)) == 44
  assert shape(sum(ones(@[100, 100]), dtFloat32, keepdims = true)) == @[1, 1]
  assert toFloat(sum(ones(@[100, 100]), dtFloat32)) == 10000.0

proc indices() {.canFail.} =
  let a = asarray(@[30, 10, 20])
  let order = argsort(a)
  assert toInt(a[order[0]]) == 10
  a[order[2]] = 7
  assert $a == "[7, 10, 20]"
  assert $a[order] == "[10, 20, 7]" and fails(a[asarray(1.0)]) and fails(a[asarray(-1)])

proc inspection() {.canFail.} =
  let info = arrayNamespaceInfo()
  assert info.defaultDevice == backend(zeros(1)) and info.devices.len == ord(high(Backend)) + 1
  let d = info.defaultDtypes
  assert dtype(zeros(1)) == d.realFloating and dtype(asarray(@[1])) == d.integral and dtype(argsort(zeros(2))) == d.indexing
  assert info.dtypes.len == 13 and info.dtypes("complex floating").len == 2 and fails(info.dtypes("number"))
  # every dtype it lists can be held, and no other
  for t in DType:
    var listed = false
    for u in info.dtypes:
      if u == t: listed = true
    if listed: assert dtype(zeros(1, t)) == t
    else: assert fails(zeros(1, t))
  assert ndim(ones(@[2, 2, 2, 2, 2, 2, 2, 2])) == 8 and info.capabilities.maxDimensions == -1
  assert e > 2.718281828459 and e < 2.718281828460

proc text() {.canFail.} =
  # each target's own `$` parts from the others below 0.000001 and from 1e+17 on
  assert $asarray(@[1.0e-6, 1.25e-7, 1.0e-7, 9.9e-8, 1.0e-8, 1.5e-10]) ==
    "[0.000001, 0.000000125, 0.0000001, 9.9e-8, 1e-8, 1.5e-10]"
  assert $asarray(@[1.0e15, 1.0e16, 99999999999999980.0, 1.0e17, 123456789012345680.0, 1.5e20, 1.0e21, 1.0e22]) ==
    "[1000000000000000.0, 10000000000000000.0, 99999999999999980.0, 1e+17, 1.2345678901234568e+17, 1.5e+20, 1e+21, 1e+22]"
  assert $asarray(@[0.0, -0.0, 1.0, -1.5, 100.0, 0.1, 120.25, 1.0 / 3.0, nan, inf, -inf]) ==
    "[0.0, -0.0, 1.0, -1.5, 100.0, 0.1, 120.25, 0.3333333333333333, nan, inf, -inf]"
  assert $asarray(@[finfo(dtFloat64).max, finfo(dtFloat64).smallestNormal, 5.0e-324, -1.0e-7]) ==
    "[1.7976931348623157e+308, 2.2250738585072014e-308, 5e-324, -0.0000001]"
  assert $asarray(@[0.1, 1.0e-7], dtFloat32) == "[0.10000000149011612, 0.00000010000000116860974]"
  assert $scalar(1.0e20) == "1e+20"
  # twenty thousand floats of every size, one after the other: a checksum of their text, which
  # is the same number on the three targets
  var seed = 1'i64            # a JavaScript `int` is too short for the product
  var sum = 0
  var k = 0
  while k < 20000:
    seed = (seed * 16807'i64) mod 2147483647'i64
    var x = float(seed)
    seed = (seed * 16807'i64) mod 2147483647'i64
    x = x + float(seed) / 2147483648.0
    var twos = int(seed mod 140'i64) - 90
    while twos > 0:
      x = x * 2.0
      twos = twos - 1
    while twos < 0:
      x = x / 2.0
      twos = twos + 1
    for c in $scalar(x): sum = (sum * 31 + ord(c)) mod 1000003
    k = k + 1
  assert sum == 281898, $sum

proc main() {.canFail.} =
  casts()
  limits()
  types()
  folds()
  indices()
  inspection()
  text()

try:
  main()
except ArrayError as e:
  assert false, e.msg
