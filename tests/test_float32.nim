## The elementwise functions in float32, on every backend, within the limits of decision 0117 (tools/judge32.nim): numbers of every
## size, the neighbours of the places where a function goes wrong, and pairs. The referee has NumPy's answers for a few dozen
## numbers of each function; here there are many more, and the right answer is the CPU backend's in float64.
import narry, narry/compat/failing
import ../tools/judge32
import std/assertions
when defined(nimony): import std/syncio
include narry/compat/canfail

proc passes(j: Judgement; limit: float; backend: Backend; op: string): bool =
  ## What is below 1.2e-38 may be 0 on a GPU, and nowhere else.
  let what = name(backend) & " " & op
  result = j.worst <= limit and j.oddWrong == 0 and (j.tinyLost == 0 or computesIn32Bits(backend)) and j.zerosWrong == 0
  if not result: echo what, ": ", j.worst, " units away at ", j.at, " ", j.atToo, "; odd ", j.oddWrong, ", tiny ", j.tinyLost, ", zeros ", j.zerosWrong

proc theJudge() =
  ## The judge says no when it should.
  proc asked(got, want: float): Judgement =
    result = newJudgement()
    result.judge(got, want, 1.0, 1.0)
  let one = unit(1.0)
  let nan = single(0x7fc00000'u32)
  let inf = single(0x7f800000'u32)
  assert one == 1.1920928955078125e-7
  assert single(0x3f800001'u32) == 1.0 + one
  assert asked(1.0 + 3.0 * one, 1.0).worst == 3.0
  assert asked(1.0, 1.0 + one / 2.0).worst == 0.5
  assert asked(-0.0, 0.0).zerosWrong == 1
  assert asked(1.0, nan).oddWrong == 1 and asked(nan, 1.0).oddWrong == 1 and asked(nan, nan).oddWrong == 0
  assert asked(inf, 1.0e39).oddWrong == 0 and asked(inf, 3.0e38).oddWrong == 1
  assert asked(0.0, 1.0e-40).tinyLost == 1 and asked(1.0e-40, 1.0e-40).tinyLost == 0

proc main() {.canFail.} =
  let x = numbers(131101'u32, 60)
  var a, b: seq[float] = @[]
  couples(20_000, a, b)
  assert x.len > 30_000
  var failed = 0                    # all of them are asked before the test stops: a GPU that is not here is seen only in what CI prints
  for backend in Backend:
    if not supports(uExp, dtFloat32): continue
    let xs = asarray(valuesOf(x, dtFloat32), backend)
    for op in UnaryOp:
      if not supports(op, dtFloat32) or resultDType(op, dtFloat32) != dtFloat32: continue
      let got = values(unary(op, xs)).f
      let want = right(op, x)
      var j = newJudgement()
      for i in 0 ..< x.len: j.judge(got[i], want[i], x[i], 1.0)
      if not passes(j, limit(op), backend, name(op)): failed = failed + 1
    let first = asarray(valuesOf(a, dtFloat32), backend)
    let second = asarray(valuesOf(b, dtFloat32), backend)
    for op in BinaryOp:
      if not supports(op, dtFloat32) or resultDType(op, dtFloat32) != dtFloat32: continue
      let got = values(binary(op, first, second)).f
      let want = right(op, a, b)
      var j = newJudgement()
      for i in 0 ..< a.len: j.judge(got[i], want[i], a[i], b[i], isLoose(op))
      if not passes(j, limit(op), backend, name(op)): failed = failed + 1
  assert failed == 0

theJudge()
when failuresCanBeCaught:
  try: main()
  except ArrayError as e:
    echo e.msg
    assert false
else: main()
