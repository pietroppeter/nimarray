## The formulas of formulas/formulas.nim against NumPy's values (reference/formulas.nim,
## written by tools/formulas.py): every formula that can be written, on every backend, within
## the tolerance its case carries; and every other formula is listed in `notYet`.
import std/assertions
import nimarray
import ../tools/referee
import ../reference/formulas as values
import ../formulas/formulas

include nimarray/compat/canfail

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
  for c in file.cases:
    var first = true
    for backend in Backend:
      if writes(c.label) and not has(backend, capIndexed): continue   # the tape is not written to
      var ok = true
      var arguments: seq[Array] = @[]
      for a in c.args:
        arguments.add asarray(toValues(a.arr, ok), backend)
      assert ok
      var known = false
      let got = compute(c.label, arguments, known)
      if known:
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
  assert written == 51 and waiting == 2 and notYet.len == waiting

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
