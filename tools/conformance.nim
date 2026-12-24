## The conformance test: one test for every backend (decision 0015). It gives a backend the
## arguments of each case of the referee (reference/values/), calls the library, and compares
## the answer with NumPy's: the dtype, the shape and every value. A backend is in the set when
## it passes, on the targets it supports.
##
## It replaces the referee's candidates: what is compared now is the library, through the one
## array type, once per backend.
when defined(nimony):
  import std/syncio
import nimarray
import referee
import ../reference/values/index

type
  Tally* = object
    functions*, compared*, withoutCandidate*: int
    cases*, casesCompared*, notYet*, lacking*, values*: int
    errors*: int

proc emptyTally*(): Tally =
  result = Tally(functions: 0, compared: 0, withoutCandidate: 0, cases: 0, casesCompared: 0,
                 notYet: 0, lacking: 0, values: 0, errors: 0)

proc toValues(a: RefArray; ok: var bool): Values =
  result = emptyValues(dtypeNamed(a.dtype, ok), a.shape)
  result.f = a.f
  result.i = a.i
  result.u = a.u

proc toRef(v: Values): RefArray =
  result = RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc unaryNamed(function: string; ok: var bool): UnaryOp =
  result = uNegative
  ok = false
  for op in UnaryOp:
    if name(op) == function:
      result = op
      ok = true

proc binaryNamed(function: string; ok: var bool): BinaryOp =
  result = bAdd
  ok = false
  for op in BinaryOp:
    if name(op) == function:
      result = op
      ok = true

include nimarray/compat/canfail

proc intOr(a: RefArg; otherwise: int): int =
  ## An argument that is an integer, or `none`.
  if a.kind == "int": result = a.intValue
  else: result = otherwise

proc compute(c: RefCase; backend: Backend; got: var RefArray; notYet, lacking: var bool): bool {.canFail.} =
  ## Computes a case on a backend. False when the library has no such function (or the case has
  ## arguments it does not read yet); `notYet` when it has the function and not for this dtype;
  ## `lacking` when the backend does not have the capability the function needs.
  result = false
  notYet = false
  lacking = false
  var ok = false
  let views = c.function == "reshape" or c.function == "permute_dims" or c.function == "flip" or
              c.function == "matrix_transpose" or c.function == "broadcast_to" or c.function == "slice"
  if views:
    if not has(backend, capViews):
      lacking = true
      return false
    let v = toValues(arrayArg(c, "x"), ok)
    if not ok: return false
    let x = asarray(v, backend)
    var y = x
    if c.function == "reshape": y = reshape(x, arg(c, "shape").ints)
    elif c.function == "permute_dims": y = permuteDims(x, arg(c, "axes").ints)
    elif c.function == "matrix_transpose": y = matrixTranspose(x)
    elif c.function == "broadcast_to": y = broadcastTo(x, arg(c, "shape").ints)
    elif c.function == "flip":
      let axis = arg(c, "axis")
      if axis.kind == "none": y = flip(x)
      elif axis.kind == "int": y = flip(x, axis.intValue)
      else:
        for a in axis.ints: y = flip(y, a)
    else:
      y = slice(x, arg(c, "axis").intValue, intOr(arg(c, "start"), unset),
                intOr(arg(c, "stop"), unset), intOr(arg(c, "step"), 1))
    got = toRef(values(y))
    result = true
  elif c.args.len == 1 and hasArg(c, "x"):
    let op = unaryNamed(c.function, ok)
    if not ok: return false
    let x = toValues(arrayArg(c, "x"), ok)
    if not ok: return false
    if not supports(op, x.dtype):
      notYet = true
      return false
    got = toRef(values(apply(op, asarray(x, backend))))
    result = true
  elif c.args.len == 2 and hasArg(c, "x1") and hasArg(c, "x2"):
    let op = binaryNamed(c.function, ok)
    if not ok: return false
    let x1 = toValues(arrayArg(c, "x1"), ok)
    if not ok: return false
    let x2 = toValues(arrayArg(c, "x2"), ok)
    if not ok: return false
    let t = promote(x1.dtype, x2.dtype, ok)
    if not ok or not supports(op, t):
      notYet = true
      return false
    got = toRef(values(apply(op, asarray(x1, backend), asarray(x2, backend))))
    result = true

proc answer(c: RefCase; backend: Backend; got: var RefArray; notYet, lacking: var bool;
            failure: var string): bool =
  ## `compute`, with a failure of the library caught: it is an error of the case, with its
  ## message, not the end of the test.
  result = false
  failure = ""
  when failuresCanBeCaught:
    try:
      result = compute(c, backend, got, notYet, lacking)
    except ArrayError as e:
      failure = e.msg
  else:
    result = compute(c, backend, got, notYet, lacking)

proc conformance*(backend: Backend; quiet: bool): Tally =
  ## Runs every case the library can answer on one backend. `quiet` prints only errors.
  result = emptyTally()
  for item in referenceValues():
    if item[0] == "result_type": continue        # not a backend's business: `promotion` below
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
      var notYet = false
      var lacking = false
      var failure = ""
      if answer(c, backend, got, notYet, lacking, failure):
        compared = compared + 1
        let v = compare(c, got)
        result.values = result.values + v.elements
        notSame = notSame + v.notSameBits
        if v.maxUlp > maxUlp: maxUlp = v.maxUlp
        if c.tol > tolerance: tolerance = c.tol
        if not v.ok:
          result.errors = result.errors + 1
          for m in v.messages: echo "ERROR ", name(backend), ": ", m
      elif failure.len > 0:
        result.errors = result.errors + 1
        echo "ERROR ", name(backend), " ", c.function, " ", c.label, ": the library failed: ", failure
      elif notYet: result.notYet = result.notYet + 1
      elif lacking: result.lacking = result.lacking + 1
    result.casesCompared = result.casesCompared + compared
    if compared == 0:
      result.withoutCandidate = result.withoutCandidate + 1
      if not quiet:
        echo "conformance ", name(backend), " ", item[0], ": ", file.cases.len, " cases, nothing to compare yet"
    else:
      result.compared = result.compared + 1
      if notSame > 0 and not quiet:
        echo "conformance ", name(backend), " ", item[0], ": ", notSame, " values are not NumPy's bits, the farthest ",
          (if maxUlp >= farUlp: "far" else: $int(maxUlp) & " ulp"), " away (", tolerance, " allowed)"
  if not quiet:
    echo "conformance ", name(backend), ": ", result.compared, " of ", result.functions, " functions compared, ",
      result.casesCompared, " of ", result.cases, " cases, ", result.notYet, " not yet, ", result.lacking, " need a capability it lacks, ", result.values, " values, ",
      result.errors, " errors"

proc promotion*(quiet: bool): Tally =
  ## The promotion table against NumPy's `result_type`, every pair of dtypes; and the pairs
  ## NumPy answers and nimarray refuses (decision 0012), which have no case.
  result = emptyTally()
  result.functions = 1
  var ok = false
  for item in referenceValues():
    if item[0] != "result_type": continue
    let file = parseReference(item[1])
    for p in file.problems:
      echo "ERROR reference/values/result_type_values.nim: ", p
      result.errors = result.errors + 1
    for c in file.cases:
      result.cases = result.cases + 1
      let a = dtypeNamed(arrayArg(c, "x1").dtype, ok)
      let b = dtypeNamed(arrayArg(c, "x2").dtype, ok)
      let got = promote(a, b, ok)
      result.casesCompared = result.casesCompared + 1
      if not ok or name(got) != c.expected.dtype:
        result.errors = result.errors + 1
        echo "ERROR result_type ", c.label, ": ", (if ok: name(got) else: "refused"), ", NumPy says ", c.expected.dtype
  result.compared = 1
  # the refusals: exactly uint64 with a signed integer, both ways
  var refused = 0
  for a in DType:
    for b in DType:
      discard promote(a, b, ok)
      if not ok:
        refused = refused + 1
        let wanted = (a == dtUint64 and kind(b) == dkSigned) or (b == dtUint64 and kind(a) == dkSigned)
        if not wanted:
          result.errors = result.errors + 1
          echo "ERROR result_type ", name(a), "+", name(b), " is refused"
  if refused != 8 or result.cases + refused != 169:
    result.errors = result.errors + 1
    echo "ERROR result_type: ", result.cases, " cases and ", refused, " refusals do not make 13 x 13 pairs"
  if not quiet:
    echo "promotion: ", result.casesCompared, " pairs of dtypes as NumPy's result_type, ", refused,
      " refused, ", result.errors, " errors"
