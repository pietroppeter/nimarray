## difftest: compares nimarray with NumPy's values (reference/values/), on the three targets.
##
##   nim r tools/difftest.nim                    on Nim
##   nim js -d:nodejs -r tools/difftest.nim      on JavaScript
##   sh tools/nimonytest.sh tools/difftest.nim   on Nimony
##
## What is compared is the library, once per backend (tools/conformance.nim), and the promotion
## table. It prints one `ERROR ...` line per problem, one line for each function that is not
## the same bits everywhere, and a summary per backend. tests/test_referee.nim runs it with the other tests, so
## CI runs it on the three. It first tests itself (`selfTest`): a referee that cannot see a
## difference in the last bit is worse than none.
when defined(nimony):
  import std/syncio
import nimarray
import referee, conformance
import ../reference/values/index
export conformance

proc difftest*(quiet: bool): Tally =
  ## The promotion table, then the conformance test on every backend. The tally adds them up.
  result = promotion(quiet)
  for backend in Backend:
    let t = conformance(backend, quiet)
    result.functions = result.functions + t.functions
    result.compared = result.compared + t.compared
    result.withoutCandidate = result.withoutCandidate + t.withoutCandidate
    result.cases = result.cases + t.cases
    result.casesCompared = result.casesCompared + t.casesCompared
    result.notYet = result.notYet + t.notYet
    result.lacking = result.lacking + t.lacking
    result.values = result.values + t.values
    result.errors = result.errors + t.errors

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
  # a number of a transform is measured beside the largest of the answer, not beside itself
  var transform = c
  transform.expected.f = @[1.0, 0.0]
  transform.signal = 2
  off = transform.expected
  off.f[1] = 4.0e-16
  check(compare(transform, off).ok, "a small number near zero passes in a transform", result)
  off.f[1] = 5.0e-16
  check(not compare(transform, off).ok, "a larger one is caught", result)
  transform.expected.f[1] = notANumber()
  check(not compare(transform, off).ok, "a number for a NaN is caught in a transform", result)
  # a tolerance of one unit in the last place lets one through, not two
  var loose = c
  loose.tol = 1
  off = c.expected
  off.f[0] = 0.3
  check(compare(loose, off).ok, "one ulp passes when one is allowed", result)
  off.f[0] = float64FromHex("3fd3333333333332", ok)
  v = compare(loose, off)
  check(not v.ok and v.maxUlp == 2.0, "two ulp are caught when one is allowed", result)
  # a complex number is near another when the two are near, whatever its smaller part says
  let pair = parseReference("nimarray-reference 1\nfunction exp\ncase z\ntol 0\nwhole 2\n" &
    "arg by complex 3ff0000000000000 8000000000000000\n" &
    "out complex128 2 : 3ff0000000000000 3c90000000000000 bff0000000000000 0000000000000000\n")
  check(pair.problems.len == 0 and pair.cases.len == 1 and pair.cases[0].whole == 2 and
        pair.cases[0].args[0].floatValue == 1.0 and sameBits(pair.cases[0].args[0].imagValue, -0.0),
        "complex numbers are read", result)
  if pair.cases.len == 1:
    let z = pair.cases[0]
    check(compare(z, z.expected).ok, "a complex answer passes against itself", result)
    var near = z.expected
    near.f[1] = 0.0
    check(compare(z, near).ok, "a small part far off passes beside a large one", result)
    near.f[1] = 1.0e-15
    check(not compare(z, near).ok, "a number five epsilons away is caught when two are allowed", result)
    near = z.expected
    near.f[3] = -0.0
    check(not compare(z, near).ok, "the sign of a zero part is caught: it says the side of a cut", result)
    var strict = z
    strict.whole = 0
    near = z.expected
    near.f[1] = 0.0
    check(not compare(strict, near).ok, "without the tolerance the same bits are wanted", result)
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
  # a case with several answers, and the distance between two answers of an optimiser
  let fit = parseReference("nimarray-reference 1\nscikit-learn 0\nfunction fit\ncase tiny\narg seed int 1\n" &
    "answer coef float64 2 : 4000000000000000 3ff0000000000000\nanswer steps int64 - : 7\nanswer stop str slope\nend\n")
  check(fit.problems.len == 0 and fit.cases.len == 1 and fit.scikitLearn == "0", "a case with several answers is read", result)
  if fit.cases.len == 1:
    let coef = answer(fit.cases[0], "coef")
    check(coef.f[0] == 2.0 and answer(fit.cases[0], "steps").i[0] == 7'i64, "an answer is found by its name", result)
    check(answerText(fit.cases[0], "stop") == "slope" and answerText(fit.cases[0], "coef") == "", "an answer can be a word", result)
    check(answer(fit.cases[0], "cost").dtype == "", "an answer that is not there is empty", result)
    var other = coef
    check(apart(other, coef) == 0.0, "an answer is no distance from itself", result)
    other.f[1] = 1.5
    check(apart(other, coef) == 0.25, "a half away, where the largest number is two, is a quarter", result)
    other.f[1] = notANumber()
    check(apart(other, coef) == farUlp, "a NaN is far from every answer", result)
    other = coef
    other.shape = @[1, 2]
    check(apart(other, coef) == farUlp, "another shape is far", result)
  check(parseReference("function fit\ncase none\nend\n").problems.len == 1, "a case without an answer is reported", result)
  check(parseReference("function fit\ncase cut\nanswer x int64 - : 1\n").problems.len == 1, "a case without its end is reported", result)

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
