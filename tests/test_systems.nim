## Systems of equations (src/narry/decompositions.nim) on every backend: `solve`, `inv`, `det`, `slogdet` and `cholesky` on the hard
## tables of reference/decompositions/, judged by tools/decompositions.nim; tables large enough to be solved by halves; and what a user
## may count on whatever the numbers are.
import std/assertions
import narry
import narry/defaults
import ../tools/[referee, decompositions]
import answers

when defined(nimony):
  import std/syncio

proc allFinite(c: RefCase; name: string): bool =
  result = true
  for x in arrayArg(c, name).f:
    if x - x != 0.0: result = false

proc answered(c: RefCase; backend: Backend): seq[RefArg] {.raises: ArrayError.} =
  result = @[]
  if c.function == "solve":
    result.add part("out", toRef(values(solve(given(c, "x1", backend), given(c, "x2", backend)))))
    return
  let x = given(c, "x", backend)
  if c.function == "inv": result.add part("out", toRef(values(inv(x))))
  elif c.function == "det": result.add part("out", toRef(values(det(x))))
  elif c.function == "slogdet":
    let d = slogdet(x)
    result.add part("sign", toRef(values(d.sign)))
    result.add part("logabsdet", toRef(values(d.logabsdet)))
  else: result.add part("L", toRef(values(cholesky(x, upper = arg(c, "upper").boolValue))))

proc judged(c: RefCase; backend: Backend): Finding {.raises: ArrayError.} =
  var got: seq[RefArg] = @[]
  when defined(narryStop):
    # a failure stops the program there, so what must fail is not asked
    if answerText(c, "raises") != "" or not allFinite(c, (if c.function == "solve": "x1" else: "x")): return judge(c, @[refused()])
  try:
    got = answered(c, backend)
  except ArrayError:
    got = @[refused()]
  result = judge(c, got)

proc testHardTables(backend: Backend): int =
  result = 0
  for text in decompositionCases():
    let file = parseReference(text)
    let f = file.function
    if f == "solve" or f == "inv" or f == "det" or f == "slogdet" or f == "cholesky":
      for c in file.cases:
        if not heldBy(c, backend): continue
        var found = Finding(ok: false, back: 0.0, square: 0.0, values: 0.0, problems: @[])
        try:
          found = judged(c, backend)
        except ArrayError:
          assert false
        if not found.ok: echo "ERROR " & f & " " & c.label & ": " & found.problems[0]
        assert found.ok
        assert found.back < allowed / 10.0 and found.values < allowed / 10.0
        result = result + 1

proc number(x: Array): float {.raises: ArrayError.} = values(x).f[0]
  ## The one number of an array, also on a backend that is not indexed.
proc biggest(x: Array): float {.raises: ArrayError.} = number(max(abs(x)))

proc testLarge(backend: Backend; n: int; dtype: DType) {.raises: ArrayError.} =
  ## Tables that are cut in halves, with sides that do not divide by two: put back, the answers give what was asked.
  let r = randomState(7 + n)
  var a = astype(r.uniform(-1.0, 1.0, [n, n], backend = backend), dtype)
  var b = astype(r.uniform(-1.0, 1.0, [n, 37], backend = backend), dtype)
  if isComplex(dtype):
    a = a + astype(r.uniform(-1.0, 1.0, [n, n], backend = backend), dtype) * 1'j
    b = b - astype(r.uniform(-1.0, 1.0, [n, 37], backend = backend), dtype) * 1'j
  let rough = if dtype == dtFloat32: 1.0e6 else: 1.0           # how much further off half the digits are
  let small = 1.0e-10 * rough
  let x = solve(a, b)
  assert dtype(x) == dtype and biggest(a ∙ x - b) < small
  let column = solve(a, take(b, asarray(5, backend = backend), axis = 1))
  assert biggest(column - take(x, asarray(5, backend = backend), axis = 1)) < small and ndim(column) == 1
  let back = inv(a)
  assert biggest(back ∙ a - eye(n, dtype = dtype, backend = backend)) < small
  assert biggest(matrixPower(a, -2) ∙ (a ∙ a) - eye(n, dtype = dtype, backend = backend)) < 1.0e-6 * rough
  # the determinant of a product is the product of the determinants, and the inverse has the inverse one
  let d = slogdet(a)
  assert abs(number(d.logabsdet + slogdet(back).logabsdet)) < 1.0e-9 * rough
  assert biggest(d.sign * slogdet(back).sign - 1.0) < 1.0e-9 * rough
  # the table times its conjugate transpose is positive
  let square = a ∙ conj(a.mT) + eye(n, dtype = dtype, backend = backend)
  let l = cholesky(square)
  assert biggest(l ∙ conj(l.mT) - square) < 1.0e-9 * rough and biggest(triu(l, k = 1)) == 0.0
  assert biggest(cholesky(square, upper = true) - conj(l.mT)) == 0.0
  assert abs(number(slogdet(square).logabsdet - 2.0 * sum(log(real(diagonal(l)))))) < 1.0e-9 * rough

proc testRules(backend: Backend) {.raises: ArrayError.} =
  let row = asarray([1.0, 2.0], backend = backend)
  let wide = asarray([[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]], backend = backend)
  let table = asarray([[2.0, 1.0], [1.0, 3.0]], backend = backend)
  assert fails(solve(wide, row)) and fails(solve(row, row)) and fails(inv(wide)) and fails(det(wide)) and fails(slogdet(row)) and fails(cholesky(wide))
  assert fails(solve(table, asarray([1.0, 2.0, 3.0], backend = backend))) and fails(solve(table, asarray(1.0, backend = backend)))
  assert fails(solve(table, reshape(row, [1, 2])))
  assert fails(inv(ones([3, 3], backend = backend))) and fails(matrixPower(ones([2, 2], backend = backend), -1))
  assert fails(cholesky(table - 5.0))
  # whole numbers are taken as the backend's own floats, and a single precision table keeps its dtype
  let whole = asarray([[2, 1], [1, 1]], backend = backend)
  let float = fitted(dtFloat64, backend)
  assert dtype(inv(whole)) == float and dtype(det(whole)) == float and dtype(cholesky(whole)) == float
  assert dtype(solve(whole, asarray([1, 2], backend = backend))) == float
  let single = astype(table, dtFloat32)
  assert dtype(solve(single, astype(row, dtFloat32))) == dtFloat32 and dtype(solve(single, row)) == float
  if held(dtComplex64, backend): assert dtype(slogdet(astype(table, dtComplex64)).logabsdet) == dtFloat32
  assert backend(solve(table, row)) == backend and backend(det(table)) == backend and backend(cholesky(table)) == backend
  # only its half of the table is read
  let half = asarray([[4.0, 99.0], [2.0, 5.0]], backend = backend)
  assert biggest(cholesky(half) - asarray([[2.0, 0.0], [1.0, 2.0]], backend = backend)) == 0.0
  assert biggest(cholesky(half.T, upper = true) - asarray([[2.0, 1.0], [0.0, 2.0]], backend = backend)) == 0.0

for backend in Backend:
  let n = testHardTables(backend)
  assert n == 156 or (n > 5 and not held(dtFloat64, backend))
  try:
    for side in [16, 17, 33, 75]:
      testLarge(backend, side, dtFloat32)
      if not held(dtFloat64, backend): continue
      testLarge(backend, side, dtFloat64)
      testLarge(backend, side, dtComplex128)
    testRules(backend)
  except ArrayError as e:
    echo "ERROR " & e.msg
    assert false
