## The decompositions of the library (src/narry/decompositions.nim) on the hard tables of reference/decompositions/,
## on every backend: `qr`, `eigh` and `svd` are judged by what a decomposition must satisfy (tools/decompositions.nim, decision
## 0092); `matrixRank` is NumPy's number and `pinv` NumPy's table, which have one right answer; `eigvalsh` and `svdvals` are
## the values of `eigh` and `svd`, to the bit.
import std/assertions
import narry
import narry/defaults
import ../tools/[referee, decompositions]
import answers


when defined(nimony):
  import std/syncio

proc allFinite(c: RefCase): bool =
  result = true
  for x in arrayArg(c, "x").f:
    if x - x != 0.0: result = false

proc answered(c: RefCase; backend: Backend): seq[RefArg] {.raises: ArrayError.} =
  ## The library's parts for a case, by the standard's names.
  let x = given(c, "x", backend)
  result = @[]
  if c.function == "eigh":
    let e = eigh(x)
    result.add part("eigenvalues", toRef(values(e.eigenvalues)))
    result.add part("eigenvectors", toRef(values(e.eigenvectors)))
    assert apart(toRef(values(eigvalsh(x))), toRef(values(e.eigenvalues))) == 0.0 or not allFinite(c)
  elif c.function == "svd":
    let d = svd(x, fullMatrices = arg(c, "full_matrices").boolValue)
    result.add part("U", toRef(values(d.U)))
    result.add part("S", toRef(values(d.S)))
    result.add part("Vh", toRef(values(d.Vh)))
    assert apart(toRef(values(svdvals(x))), toRef(values(d.S))) == 0.0
  elif c.function == "eig":
    let e = eig(x)
    result.add part("eigenvalues", toRef(values(e.eigenvalues)))
    result.add part("eigenvectors", toRef(values(e.eigenvectors)))
    # the same walk without the vectors: the same bits
    let alone = toRef(values(eigvals(x)))
    assert alone.f == toRef(values(e.eigenvalues)).f and alone.dtype == name(dtype(e.eigenvalues))
  else:
    let d = qr(x, mode = arg(c, "mode").str)
    result.add part("Q", toRef(values(d.Q)))
    result.add part("R", toRef(values(d.R)))

proc judged(c: RefCase; backend: Backend): Finding {.raises: ArrayError.} =
  var got: seq[RefArg] = @[]
  when defined(narryStop):
    # a failure stops the program there, so what must fail is not asked
    if (c.function == "svd" or c.function == "eig") and not allFinite(c): return judge(c, @[refused()])
  try:
    got = answered(c, backend)
  except ArrayError:
    got = @[refused()]
  result = judge(c, got)

proc testDecompositions(backend: Backend): int =
  ## How many cases were judged; every one must pass, and stay well inside the limit.
  result = 0
  for text in decompositionCases():
    let file = parseReference(text)
    if file.function == "eigh" or file.function == "svd" or file.function == "qr" or file.function == "eig":
      for c in file.cases:
        if not heldBy(c, backend) or (c.function == "eig" and not held(dtComplex64, backend)): continue
        var found = Finding(ok: false, back: 0.0, square: 0.0, values: 0.0, problems: @[])
        try:
          found = judged(c, backend)
        except ArrayError:
          assert false
        if not found.ok: echo "ERROR " & c.function & " " & c.label & ": " & found.problems[0]
        assert found.ok
        assert found.back < allowed / 5.0 and found.square < allowed / 5.0 and found.values < allowed / 5.0
        result = result + 1

proc testSingleAnswers(backend: Backend): int {.raises: ArrayError.} =
  result = 0
  for text in singleAnswerCases():
    let file = parseReference(text)
    assert file.problems.len == 0
    for c in file.cases:
      if not heldBy(c, backend): continue
      let x = given(c, "x", backend)
      let want = answer(c, "out")
      if file.function == "matrix_rank":
        let got = if hasArg(c, "rtol"): matrixRank(x, rtol = arg(c, "rtol").floatValue) else: matrixRank(x)
        let r = toRef(values(got))
        if r.i != want.i or r.shape != want.shape: echo "ERROR matrix_rank " & c.label
        assert r.i == want.i and r.shape == want.shape and r.dtype == name(fitted(dtInt64, backend))
      else:
        let got = if hasArg(c, "rtol"): pinv(x, rtol = arg(c, "rtol").floatValue) else: pinv(x)
        var r = toRef(values(got))
        var w = want
        # `apart` is for real numbers: a complex table is compared as its parts
        if isComplexDtype(w.dtype):
          r.dtype = "float64"
          w.dtype = "float64"
          r.shape.add 2
          w.shape.add 2
        elif w.dtype == "float32":
          r.dtype = "float64"
          w.dtype = "float64"
        let d = if w.f.len == 0 and r.shape == w.shape: 0.0 else: apart(r, w)
        let limit = if isSingle(want.dtype): 1.0e-4 else: 1.0e-11
        if not (d <= limit): echo "ERROR pinv " & c.label & ": " & $d & " away"
        assert d <= limit
      result = result + 1

proc testRefusals(backend: Backend) {.raises: ArrayError.} =
  let row = asarray(@[1.0, 2.0], backend = backend)
  let wide = asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]], backend = backend)
  assert fails(qr(row)) and fails(svd(row)) and fails(eigh(row)) and fails(pinv(row)) and fails(matrixRank(row))
  assert fails(eigh(wide)) and fails(eigvalsh(wide)) and fails(eig(wide)) and fails(eigvals(wide)) and fails(eig(row))
  if held(dtComplex128, backend): assert dtype(eigvals(wide.T ∙ wide)) == dtComplex128 and dtype(eig(astype(wide.T ∙ wide, dtFloat32)).eigenvectors) == dtComplex64
  assert fails(qr(wide, mode = "full"))
  # whole numbers are taken as the backend's own floats: float64, as NumPy takes them, where there is one
  let float = fitted(dtFloat64, backend)
  let whole = asarray(@[@[2, 1], @[1, 2]], backend = backend)
  assert dtype(eigvalsh(whole)) == float and dtype(qr(whole).Q) == float and dtype(svdvals(whole)) == float
  assert backend(svd(wide).U) == backend and backend(eigh(whole).eigenvectors) == backend

for backend in Backend:
  let n = testDecompositions(backend)
  assert n == 152 or (n > 5 and not held(dtFloat64, backend))
  try:
    let single = testSingleAnswers(backend)
    assert single == 44 or not held(dtFloat64, backend)
    testRefusals(backend)
  except ArrayError as e:
    echo "ERROR " & e.msg
    assert false
