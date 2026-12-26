## Every hard table of reference/decompositions/ for `solve`, `inv`, `det`, `slogdet` and `cholesky`, through the library, and what the judge says of each answer
## and of NumPy's.
import nimarray
import ../../../../tools/[referee, decompositions, conformance]

type Judged* = object
  function*, label*: string
  found*, numpys*: Finding
  refused*: bool          ## the library failed
  numpyRefused*: bool     ## NumPy failed

proc toRef(v: Values): RefArray =
  RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc judgedAll*(): seq[Judged] =
  result = @[]
  for text in decompositionCases():
    let file = parseReference(text)
    if file.function notin ["solve", "inv", "det", "slogdet", "cholesky"]: continue
    for c in file.cases:
      var got: seq[RefArg] = @[]
      var ok = true
      template given(name: string): Array = asarray(toValues(arrayArg(c, name), ok))
      try:
        case file.function
        of "solve": got.add part("out", toRef(values(solve(given("x1"), given("x2")))))
        of "inv": got.add part("out", toRef(values(inv(given("x")))))
        of "det": got.add part("out", toRef(values(det(given("x")))))
        of "slogdet":
          let d = slogdet(given("x"))
          got.add part("sign", toRef(values(d.sign)))
          got.add part("logabsdet", toRef(values(d.logabsdet)))
        else: got.add part("L", toRef(values(cholesky(given("x"), upper = arg(c, "upper").boolValue))))
      except ArrayError:
        got = @[refused()]
      let no = answerText(c, "raises") != ""
      result.add Judged(function: file.function, label: c.label, found: judge(c, got), refused: got[0].kind == "str",
                        numpys: judge(c, (if no: @[refused()] else: c.answers)), numpyRefused: no)
