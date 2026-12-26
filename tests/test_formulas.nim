## The formulas of formulas/formulas.nim against NumPy's values (reference/formulas.nim,
## written by tools/formulas.py): every formula that can be written, on every backend, within
## the tolerance its case carries; and every other formula is listed in `notYet`.
import std/assertions
import narry
import narry/defaults
import ../tools/referee
import ../reference/formulas as values
import ../formulas/formulas

include narry/compat/canfail

when defined(nimony):
  import std/syncio

proc toValues(a: RefArray; ok: var bool): Values =
  result = emptyValues(dtypeNamed(a.dtype, ok), a.shape)
  result.f = a.f
  result.i = a.i
  result.u = a.u

proc toRef(v: Values): RefArray =
  result = RefArray(dtype: name(v.dtype), shape: v.shape, f: v.f, i: v.i, u: v.u)

proc waits(name: string): bool =
  result = false
  for entry in notYet:
    if entry[0] == name: result = true

proc main() {.canFail.} =
  let file = parseReference(formulaCases)
  assert file.problems.len == 0
  var written, waiting = 0
  var farthest = 0.0
  var halfFarthest = 0.0
  var halves = 0
  for c in file.cases:
    var first = true
    for backend in Backend:
      if writes(c.label) and not has(backend, capIndexed): continue
      if not held(dtFloat64, backend) and c.label == "one-hot": continue        # the one formula that names float64
      if not held(dtComplex64, backend) and
         (c.label == "low-pass" or c.label == "roots-of-unity" or c.label == "fourier-by-definition"): continue
      var ok = true
      var there = true                       # a formula of complex numbers has nowhere to run on a backend with none
      for a in c.args: there = there and held(fitted(dtypeNamed(a.arr.dtype, ok), backend), backend)
      if not there: continue
      var arguments: seq[Array] = @[]
      for a in c.args:
        var v = toValues(a.arr, ok)
        settled(v, backend)
        arguments.add asarray(v, backend)
      assert ok
      var known = false
      let got = compute(c.label, arguments, known)
      if known and not held(dtFloat64, backend):
        # with half the digits the numbers are the same formula's, and not the same bits
        var ours = toRef(values(got))
        assert name(fitted(dtypeNamed(c.expected.dtype, ok), backend)) == ours.dtype
        ours.dtype = c.expected.dtype
        let far = if isFloatDtype(ours.dtype): apart(ours, c.expected) else: float(not compare(c, ours).ok)
        if defined(showUlps): echo c.label & " " & $far
        halves = halves + 1
        if far > halfFarthest: halfFarthest = far
      elif known:
        let verdict = compare(c, toRef(values(got)))
        if not verdict.ok:
          for m in verdict.messages: echo "ERROR " & m
        if defined(showUlps) and first: echo c.label & " " & $verdict.maxUlp
        assert verdict.ok
        if verdict.maxUlp > farthest: farthest = verdict.maxUlp
        assert not waits(c.label)
        if first: written = written + 1
      else:
        assert waits(c.label)
        if first: waiting = waiting + 1
      first = false
  if halves > 0: echo "formulas in 32 bits: " & $halves & ", " & $halfFarthest & " away at most"
  assert halfFarthest < 1.0e-6
  assert written == 56 and waiting == 1 and notYet.len == waiting

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
