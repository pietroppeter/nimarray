## The dtypes and their promotion (decisions 0011 and 0012). Every pair is compared with NumPy
## by the referee (tests/test_referee.nim); here are the rules a reader can check by eye.
import std/assertions
import nimarray

include nimarray/compat/canfail

# On Nimony a procedure that can fail says so, and a call to it sits in a `try`: so the test
# is a procedure, called once at the end.
proc main() {.canFail.} =
  var ok = false
  assert name(dtFloat32) == "float32"
  assert dtypeNamed("uint16", ok) == dtUint16 and ok
  discard dtypeNamed("float16", ok)
  assert not ok

  # the standard's table
  assert resultType(dtInt8, dtInt32) == dtInt32
  assert resultType(dtUint8, dtInt8) == dtInt16
  assert resultType(dtUint32, dtInt8) == dtInt64
  assert resultType(dtFloat32, dtFloat64) == dtFloat64
  assert resultType(dtFloat64, dtComplex64) == dtComplex128
  # where the standard is silent, NumPy decides
  assert resultType(dtBool, dtInt8) == dtInt8
  assert resultType(dtInt16, dtFloat32) == dtFloat32
  assert resultType(dtInt32, dtFloat32) == dtFloat64
  assert resultType(dtUint64, dtFloat32) == dtFloat64
  # except uint64 with a signed integer, which is refused: `promote` says so, `resultType` fails
  discard promote(dtUint64, dtInt8, ok)
  assert not ok
  discard promote(dtInt64, dtUint64, ok)
  assert not ok
  assert fails(resultType(dtUint64, dtInt64))
  # promotion does not depend on the order
  for a in DType:
    for b in DType:
      var okAB = false
      var okBA = false
      let ab = promote(a, b, okAB)
      let ba = promote(b, a, okBA)
      assert okAB == okBA
      if okAB: assert ab == ba

try:
  main()
except ArrayError as e:
  assert false, e.msg
