## difftest: compares nimarray with NumPy's values (reference/values/), on the three targets.
##
##   nim r tools/difftest.nim                    on Nim
##   nim js -d:nodejs -r tools/difftest.nim      on JavaScript
##   sh tools/nimonytest.sh tools/difftest.nim   on Nimony
##
## It prints one `ERROR ...` line per problem, one line for each function that is not the same
## bits everywhere, and a summary last. tests/test_referee.nim runs it with the other tests, so
## CI runs it on the three. It first tests itself (`selfTest`): a referee that cannot see a
## difference in the last bit is worse than none.
when defined(nimony):
  import std/syncio
import referee, candidates
import ../reference/values/index

type
  Tally* = object
    functions*, compared*, withoutCandidate*: int
    cases*, casesCompared*, values*: int
    errors*: int

proc difftest*(quiet: bool): Tally =
  ## Runs every case of reference/values/ that has a candidate. `quiet` prints only errors.
  result = Tally(functions: 0, compared: 0, withoutCandidate: 0, cases: 0, casesCompared: 0,
                 values: 0, errors: 0)
  for item in referenceValues():
    let file = parseReference(item[1])
    result.functions = result.functions + 1
    for p in file.problems:
      echo "ERROR reference/values/", item[0], "_values.nim: ", p
      result.errors = result.errors + 1
    var compared = 0
    var notSame = 0
    var maxUlp = 0.0
    var tolerance = 0
    for c in file.cases:
      result.cases = result.cases + 1
      var got = RefArray(dtype: "", shape: @[], f: @[], i: @[], u: @[])
      if candidate(c, got):
        compared = compared + 1
        let v = compare(c, got)
        result.values = result.values + v.elements
        notSame = notSame + v.notSameBits
        if v.maxUlp > maxUlp: maxUlp = v.maxUlp
        if c.tol > tolerance: tolerance = c.tol
        if not v.ok:
          result.errors = result.errors + 1
          for m in v.messages: echo "ERROR ", m
    result.casesCompared = result.casesCompared + compared
    if compared == 0:
      result.withoutCandidate = result.withoutCandidate + 1
      if not quiet: echo "difftest ", item[0], ": ", file.cases.len, " cases, nothing to compare yet"
    else:
      result.compared = result.compared + 1
      if notSame > 0 and not quiet:
        echo "difftest ", item[0], ": ", notSame, " values are not NumPy's bits, the farthest ",
          (if maxUlp >= farUlp: "far" else: $int(maxUlp) & " ulp"), " away (", tolerance, " allowed)"
  if not quiet:
    echo "difftest: ", result.compared, " of ", result.functions, " functions compared, ",
      result.casesCompared, " of ", result.cases, " cases, ", result.values, " values, ",
      result.errors, " errors"

proc check(condition: bool; what: string; failures: var int) =
  if not condition:
    echo "ERROR self test: ", what
    failures = failures + 1

proc selfTest*(): int =
  ## The referee, refereed: each line is a difference it must see, or a sameness it must not
  ## mistake for one. Returns how many it got wrong.
  result = 0
  var ok = false
  # the smallest example of a file
  let text = "nimarray-reference 1\nnumpy 0\nfunction add\n" &
    "case tiny\ntol 0\nin x1 float64 2 : 3fb999999999999a 0000000000000000\n" &
    "in x2 float64 2 : 3fc999999999999a 0000000000000000\n" &
    "out float64 2 : 3fd3333333333334 0000000000000000\n"
  let file = parseReference(text)
  check(file.problems.len == 0 and file.cases.len == 1, "the smallest file is read", result)
  if file.cases.len != 1: return
  let c = file.cases[0]
  check(c.expected.f[0] == 0.1 + 0.2, "0.1 + 0.2 is read exactly", result)
  check(compare(c, c.expected).ok, "NumPy's own answer passes", result)

  # one bit off: 0.3 is the float just below 0.1 + 0.2
  var off = c.expected
  off.f[0] = 0.3
  var v = compare(c, off)
  check(not v.ok and v.differing == 1 and v.maxUlp == 1.0, "a value one bit away is caught", result)
  # minus zero is not zero
  off = c.expected
  off.f[1] = -0.0
  check(not compare(c, off).ok, "minus zero for zero is caught", result)
  # a NaN is a NaN
  var nans = c
  nans.expected.f[0] = notANumber()
  off = nans.expected
  check(compare(nans, off).ok, "a NaN for a NaN passes", result)
  off.f[0] = infinity()
  check(not compare(nans, off).ok, "an infinity for a NaN is caught", result)
  # the dtype and the shape count
  off = c.expected
  off.dtype = "float32"
  check(not compare(c, off).ok, "another dtype is caught", result)
  off = c.expected
  off.shape = @[2, 1]
  check(not compare(c, off).ok, "another shape is caught", result)
  # a tolerance of one unit in the last place lets one through, not two
  var loose = c
  loose.tol = 1
  off = c.expected
  off.f[0] = 0.3
  check(compare(loose, off).ok, "one ulp passes when one is allowed", result)
  off.f[0] = float64FromHex("3fd3333333333332", ok)
  v = compare(loose, off)
  check(not v.ok and v.maxUlp == 2.0, "two ulp are caught when one is allowed", result)
  # integers
  let ints = parseReference("nimarray-reference 1\nfunction add\ncase i\ntol 0\n" &
    "out int64 2 : 9223372036854775807 -9223372036854775808\n")
  check(ints.cases.len == 1 and ints.cases[0].expected.i[0] == high(int64) and
        ints.cases[0].expected.i[1] == low(int64), "the ends of int64 are read", result)
  if ints.cases.len == 1:
    var offInt = ints.cases[0].expected
    offInt.i[0] = offInt.i[0] - 1'i64
    check(not compare(ints.cases[0], offInt).ok, "an integer one away is caught", result)
  let uints = parseReference("nimarray-reference 1\nfunction add\ncase u\ntol 0\n" &
    "out uint64 1 : 18446744073709551615\n")
  check(uints.cases.len == 1 and uints.cases[0].expected.u[0] == high(uint64),
        "the end of uint64 is read", result)
  # a line the reader does not know is a problem, not a silence
  check(parseReference(text & "surprise 1\n").problems.len == 1, "an unknown line is reported", result)
  check(parseReference(text & "case broken\nout float64 2 : 0000000000000000\n").problems.len == 1,
        "a wrong number of elements is reported", result)

  # distances along the floats
  check(ulpDistance(1.0, float64FromHex("3fefffffffffffff", ok), false) == 1.0,
        "the float before 1.0 is one away, across an exponent", result)
  check(ulpDistance(float64FromHex("0010000000000000", ok), float64FromHex("000fffffffffffff", ok), false) == 1.0,
        "the largest subnormal is one away from the smallest normal", result)
  check(ulpDistance(float64FromHex("0000000000000001", ok), float64FromHex("8000000000000001", ok), false) == 2.0,
        "the smallest floats on each side of zero are two apart", result)
  check(ulpDistance(1.0, 2.0, false) >= 1.0e15 and ulpDistance(1.0, 4.0, false) == farUlp, "far is far", result)
  check(ulpDistance(float32FromHex("3f800000", ok), float32FromHex("3f800001", ok), true) == 1.0,
        "float32 has its own ulp", result)

  # every float of the files survives being written and read again
  var floats = 0
  for item in referenceValues():
    for rc in parseReference(item[1]).cases:
      if isFloatDtype(rc.expected.dtype):
        let single = isSingle(rc.expected.dtype)
        for x in rc.expected.f:
          let h = hexOfFloat(x, single)
          let back = if single: float32FromHex(h, ok) else: float64FromHex(h, ok)
          floats = floats + 1
          if not sameBits(back, x):
            check(false, "the float " & h & " survives a round trip", result)
  check(floats > 1000, "the files hold floats", result)

when isMainModule:
  let wrong = selfTest()
  if wrong == 0: echo "difftest: the self test passes"
  let tally = difftest(false)
  if wrong + tally.errors > 0: quit(1)
