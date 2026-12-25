## Every hard table of reference/decompositions/ through the library's qr, eigh and svd, and what the judge says of each answer.
import nimarray
import ../../../../tools/[referee, decompositions, conformance]

include nimarray/compat/canfail

type Judged* = object
  function*, label*: string
  found*: Finding
  refused*: bool          ## the library failed, which is right for a table NumPy refuses

proc toRef(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc answered(c: RefCase): seq[RefArg] {.canFail.} =
  var ok = true
  let x = asarray(toValues(arrayArg(c, "x"), ok))
  result = @[]
  if c.function == "eigh":
    let e = eigh(x)
    result.add part("eigenvalues", toRef(values(e.eigenvalues)))
    result.add part("eigenvectors", toRef(values(e.eigenvectors)))
  elif c.function == "svd":
    let d = svd(x, fullMatrices = arg(c, "full_matrices").boolValue)
    result.add part("U", toRef(values(d.U)))
    result.add part("S", toRef(values(d.S)))
    result.add part("Vh", toRef(values(d.Vh)))
  else:
    let d = qr(x, mode = arg(c, "mode").str)
    result.add part("Q", toRef(values(d.Q)))
    result.add part("R", toRef(values(d.R)))

proc judgedAll*(): seq[Judged] =
  ## One line for each case of `qr`, `eigh` and `svd`.
  result = @[]
  for text in decompositionCases():
    let file = parseReference(text)
    if file.function == "eigh" or file.function == "svd" or file.function == "qr":
      for c in file.cases:
        var got: seq[RefArg] = @[]
        var failed = false
        try:
          got = answered(c)
        except ArrayError:
          got = @[refused()]
          failed = true
        result.add Judged(function: c.function, label: c.label, found: judge(c, got), refused: failed)
