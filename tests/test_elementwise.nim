## The rest of the elementwise functions: what the referee's values do not say. The dtypes
## each function takes and gives, what fails and when, how the new operators group beside the
## others, and that nothing changes its arguments. The values are the referee's business
## (tests/test_referee.nim), on every backend.
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc same(a: Array; b: seq[int]): bool {.canFail.} =
  ## Whether an array holds these whole numbers.
  let x = toFloats(a)
  result = x.len == b.len
  if result:
    var k = 0
    while k < x.len:
      if x[k] != float(b[k]): result = false
      k = k + 1

proc main() {.canFail.} =
  for backend in Backend:
    if not held(dtInt8, backend): continue
    let ints = asarray(@[1, 2, 3], dtInt8, backend)
    let floats = asarray(@[1.0, 2.0, 3.0], dtFloat32, backend)
    let bools = asarray(@[true, false, true], backend)

    # the dtype of the answer is the array's; a question answers with bools
    assert dtype(tan(floats)) == dtFloat32 and dtype(square(ints)) == dtInt8 and dtype(sign(ints)) == dtInt8
    assert dtype(floor(ints)) == dtInt8 and dtype(reciprocal(floats)) == dtFloat32 and dtype(+floats) == dtFloat32
    assert dtype(isinf(ints)) == dtBool and dtype(signbit(floats)) == dtBool
    assert dtype(atan2(floats, 1)) == dtFloat32 and dtype(hypot(0.5, floats)) == dtFloat32
    assert backend(tan(floats)) == backend and backend(floats ^ 2) == backend
    # functions of floats refuse integers, as `sqrt` does; numbers refuse bools; bits refuse floats
    assert fails(tan(ints)) and fails(reciprocal(ints)) and fails(signbit(ints)) and fails(hypot(ints, ints))
    assert fails(+bools) and fails(square(bools)) and fails(sign(bools)) and fails(pow(bools, bools))
    assert fails(bitwiseInvert(floats)) and fails(floats shl 1) and fails(bools shl bools)

    # a power
    assert dtype(ints ^ 2) == dtInt8 and dtype(ints ^ 2.0) == dtFloat64 and dtype(floats ^ 2) == dtFloat32
    assert dtype(2 ^ ints) == dtInt8 and dtype(0.5 ^ ints) == dtFloat64 and dtype(bools ^ 3) == dtInt64
    assert fails(values(ints ^ -1)) and fails(values(2 ^ (ints - 2))) and fails(ints ^ 300)
    assert same(2 ^ (ints - 1), @[1, 2, 4]) and same(asarray(@[2, 4], backend = backend) ^ -1.0 * 4, @[2, 1])
    # it goes before a product, and a chain is read from the right, as in Python
    assert same(2 * floats ^ 2, @[2, 8, 18]) and same(ints ^ 2 * ints, @[1, 8, 27]) and same(1 + ints ^ 2, @[2, 5, 10])
    assert same(asarray(@[2], backend = backend) ^ asarray(@[1, 2], backend = backend) ^ 3, @[2, 256])
    # a minus in front goes first, as for Nim's numbers and not as in Python
    assert same(-floats ^ 2, @[1, 4, 9]) and same(-(floats ^ 2), @[-1, -4, -9]) and same(0 - floats ^ 2, @[-1, -4, -9])

    # the words for bits: `shl` is as strong as `*`, `and` is weaker than a comparison
    assert same(1 + ints shl 1, @[3, 5, 7]) and same((1 + ints) shl 1, @[4, 6, 8]) and same(1 shl ints, @[2, 4, 8])
    assert same(ints and 1, @[1, 0, 1]) and same(not ints, @[-2, -3, -4]) and same(ints or 4, @[5, 6, 7])
    assert same(astype((ints and 1) == 1, dtInt64), @[1, 0, 1]) and same(ints xor ints, @[0, 0, 0])
    assert dtype(ints and asarray(@[1, 1, 1], dtInt64, backend)) == dtInt64 and fails(ints and 300)
    # nothing above changed its arguments
    assert same(ints, @[1, 2, 3]) and same(floats, @[1, 2, 3])

  # `positive` is an array of its own
  let a = asarray(@[1, 2, 3])
  assert not sharesMemory(+a, a) and not sharesMemory(floor(a), a) and not sharesMemory(a ^ 1, a)

  # the answer lies in memory as the argument does, as `sqrt`'s (tests/test_orders.nim compares
  # that with NumPy): seen on a transposed array
  let across = reshape(asarray(@[1.0, 2.0, 3.0, 4.0, 5.0, 6.0]), @[2, 3]).T
  assert strides(sqrt(across)) == @[1, 3]
  for y in [+across, across ^ 2, across ^ 3, sinh(across), sign(across), signbit(across), hypot(across, across),
            across // 2, nextafter(across, 9)]: assert strides(y) == @[1, 3]
  let intsAcross = asarray(@[@[1, 2, 3], @[4, 5, 6]]).T
  for y in [+intsAcross, floor(intsAcross), intsAcross ^ 2, intsAcross / 2, not intsAcross, intsAcross and 1,
            intsAcross shl 1, sign(intsAcross)]: assert strides(y) == @[1, 3]
  assert toBool(all(floor(intsAcross) == intsAcross)) and toBool(all(+across == across))

  # a power in place keeps the dtype, or refuses
  let view = a[1 .. 2]
  view ^= 2
  assert same(a, @[1, 4, 9])
  a ^= asarray(@[3, 2, 1])
  assert same(a, @[1, 16, 9])
  assert refuses(a ^= 0.5) and refuses(a ^= -1) and refuses(a /= 2)
  inPlace(bBitwiseAnd, a, asarray(@[1]))
  assert same(a, @[1, 0, 1])

try:
  main()
except ArrayError as e:
  assert false, e.msg
