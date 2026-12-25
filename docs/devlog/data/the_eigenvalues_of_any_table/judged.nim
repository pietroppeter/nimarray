## Every hard table of reference/decompositions/eig.nim through the library's eig, and what the judge says of each answer.
import nimarray
import ../../../../tools/[referee, decompositions, conformance]

type Judged* = object
  label*: string
  found*: Finding
  refused*: bool          ## the library failed, which is right for a table NumPy refuses

proc toRef(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc judgedAll*(): seq[Judged] =
  ## One line for each case of `eig`.
  result = @[]
  for text in decompositionCases():
    let file = parseReference(text)
    if file.function == "eig":
      for c in file.cases:
        var got: seq[RefArg] = @[]
        var failed = false
        try:
          var ok = true
          let e = eig(asarray(toValues(arrayArg(c, "x"), ok)))
          got.add part("eigenvalues", toRef(values(e.eigenvalues)))
          got.add part("eigenvectors", toRef(values(e.eigenvectors)))
        except ArrayError:
          got = @[refused()]
          failed = true
        result.add Judged(label: c.label, found: judge(c, got), refused: failed)
