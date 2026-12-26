## The functions of two arrays with a plain number in place of one, on every backend: each
## compiles with every kind of number the standard allows it, answers what it answers for the
## number as an array, and takes the dtype the number takes beside an operator. The values are the
## referee's business (tests/test_referee.nim).
import std/assertions
import narry
import narry/defaults

include narry/compat/canfail

proc same(a, b: Array): bool {.canFail.} =
  ## The same dtype, shape and numbers.
  result = dtype(a) == dtype(b) and $shape(a) == $shape(b) and toBool(all(equal(a, b)))

template bothSides(f: untyped; x, v: untyped) =
  ## A number on the left and on the right, against the number as an array of the dtype it takes.
  assert same(f(x, v), f(x, asarray(@[v], resultType(x, v), backend(x))))
  assert same(f(v, x), f(asarray(@[v], resultType(x, v), backend(x)), x))

template bothCompared(f: untyped; x, v: untyped) =
  assert same(f(x, v), f(x, asarray(@[v], backend(x)))) and same(f(v, x), f(asarray(@[v], backend(x)), x))
  assert dtype(f(x, v)) == dtBool

proc main() {.canFail.} =
  for here in Backend:
    if not held(dtInt8, here): continue
    let bytes = asarray(@[1, 2, 3], dtInt8, here)
    let floats = asarray(@[0.5, 1.5, 4.0], dtFloat32, here)
    let waves = asarray(@[1 + 2'j, 3 - 1'j], here)
    let mask = asarray(@[true, false], here)

    for x in [bytes, floats]:
      bothSides(add, x, 2); bothSides(add, x, 0.5)
      bothSides(subtract, x, 2); bothSides(subtract, x, 0.5)
      bothSides(multiply, x, 2); bothSides(multiply, x, 0.5)
      bothSides(divide, x, 2); bothSides(divide, x, 0.5)
      bothSides(floorDivide, x, 2); bothSides(floorDivide, x, 0.5)
      bothSides(remainder, x, 2); bothSides(remainder, x, 0.5)
      bothSides(pow, x, 3); bothSides(pow, x, 1.5)
      bothCompared(equal, x, 2); bothCompared(equal, x, 1.5)
      bothCompared(notEqual, x, 2); bothCompared(notEqual, x, 1.5)
      bothCompared(less, x, 2); bothCompared(less, x, 1.5)
      bothCompared(lessEqual, x, 2); bothCompared(lessEqual, x, 1.5)
      bothCompared(greater, x, 2); bothCompared(greater, x, 1.5)
      bothCompared(greaterEqual, x, 2); bothCompared(greaterEqual, x, 1.5)
      # a number too large for the dtype still compares
      assert toBool(all(less(x, 300))) and toBool(all(greater(300, x))) and not toBool(any(equal(x, 300)))
    bothSides(add, waves, 1'j); bothSides(subtract, waves, 1'j); bothSides(multiply, waves, 1'j)
    bothSides(divide, waves, 1'j); bothSides(pow, waves, 1'j)
    assert same(pow(floats, 2), floats * floats) and same(pow(floats, 0.5), sqrt(floats)) and fails(pow(bytes, -1))
    bothCompared(equal, waves, 1 + 2'j); bothCompared(notEqual, waves, 1 + 2'j)

    bothCompared(logicalAnd, mask, true); bothCompared(logicalOr, mask, true); bothCompared(logicalXor, mask, true)
    bothCompared(bitwiseAnd, mask, true); bothCompared(bitwiseOr, mask, true); bothCompared(bitwiseXor, mask, true)
    bothCompared(equal, mask, true); bothCompared(notEqual, mask, true)
    assert same(mask and true, mask) and same(true or mask, equal(mask, mask)) and same(mask xor true, not mask)
    assert same(mask == true, mask) and same(false == mask, not mask)
    bothSides(bitwiseAnd, bytes, 2); bothSides(bitwiseOr, bytes, 2); bothSides(bitwiseXor, bytes, 2)
    bothSides(bitwiseLeftShift, bytes, 2); bothSides(bitwiseRightShift, bytes, 2)

    # what the operators refuse, the functions refuse
    assert fails(add(bytes, 300)) and fails(bitwiseAnd(300, bytes)) and fails(less(waves, 1))
    assert fails(bytes and true) and fails(true or bytes)       # a bool beside whole numbers has no operator
    assert dtype(divide(bytes, 300)) == dtFloat64

    # one number searched, and two bounds of any kinds
    let marks = asarray(@[10, 20, 20, 30], dtInt8, here)
    let order = asarray(@[3, 1, 0, 2], here)
    let mixed = asarray(@[20, 20, 30, 10], dtInt8, here)
    assert toInt(searchsorted(marks, 20)) == 1 and toInt(searchsorted(marks, 20, side = "right")) == 3
    assert toInt(searchsorted(marks, 20.5)) == 3 and toInt(searchsorted(marks, 300)) == 4
    assert toInt(searchsorted(mixed, 20, order)) == 1 and toInt(searchsorted(mixed, 25.0, order, side = "right")) == 3
    assert shape(searchsorted(marks, 20)).len == 0
    let low = asarray(@[1, 2, 2], dtInt8, here)
    assert dtype(clip(bytes, 2, 2.5)) == dtFloat64 and dtype(clip(bytes, 1.5, 2)) == dtFloat64
    assert dtype(clip(bytes, max = 2.5)) == dtFloat64 and dtype(clip(floats, 1, 2.5)) == dtFloat32
    assert dtype(clip(bytes, low, 2)) == dtInt8 and dtype(clip(bytes, low, 2.5)) == dtFloat64
    assert dtype(clip(bytes, 0.5, floats)) == dtFloat32       # the arrays first, then the number
    assert same(clip(bytes, low), bytes) and same(clip(bytes, max = low), minimum(bytes, low))
    assert same(clip(bytes, 2, low), minimum(maximum(bytes, 2), low))

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: assert false, e.msg
else: main()
