## `oneLoop()` changes no bit of an answer (decision 0062): the same formulas in a module that asks for it and
## in one that does not, and the collection of formulas on NumPy's inputs. On Nim 2 and in a browser the line does
## nothing, and the two are the same program.
##
## With -d:nimarrayCountLoops, on Nimony, it also counts the formulas that ran as one loop: without it, a plugin that
## joins nothing would pass.
import std/assertions
import nimarray
import one_loop/asked
import one_loop/plain
import one_loop/asked_formulas
import ../formulas/formulas
import ../reference/formulas as values
import ../tools/referee
when defined(nimony):
  import std/syncio
when defined(nimony) and defined(nimarrayCountLoops) and not defined(nimarrayLibrary):
  from nimarray/compat/onepass import joinedLoops, stepByStep

include nimarray/compat/canfail

proc same(x, y: float): bool =
  ## The same bits, but for which NaN it is.
  if x != x: result = y != y
  elif x == 0.0: result = y == 0.0 and 1.0 / x == 1.0 / y
  else: result = x == y

proc same(x, y: Array): bool {.canFail.} =
  let v = values(x)
  let w = values(y)
  result = dtype(x) == dtype(y) and shape(x) == shape(y) and v.i == w.i and v.u == w.u and v.f.len == w.f.len
  if result:
    for k in 0 ..< v.f.len:
      if not same(v.f[k], w.f[k]): return false

proc main() {.canFail.} =
  let one = asked.answers()
  let steps = plain.answers()
  assert one.len == steps.len and one.len > 100
  for k in 0 ..< one.len: assert same(one[k], steps[k])
  assert asked.failure() == plain.failure()

  var compared = 0
  for c in parseReference(formulaCases).cases:
    var ok = true
    var x: seq[Array] = @[]
    var y: seq[Array] = @[]             # a formula may write into its arguments
    for a in c.args:
      var v = emptyValues(dtypeNamed(a.arr.dtype, ok), a.arr.shape)
      v.f = a.arr.f
      v.i = a.arr.i
      v.u = a.arr.u
      x.add asarray(v, bkCpu)
      y.add asarray(v, bkCpu)
    var known = false
    let joined = asked_formulas.compute(c.label, x, known)
    if known:
      let expected = formulas.compute(c.label, y, known)
      assert same(joined, expected)
      compared = compared + 1
  assert compared >= 55
  when defined(nimony) and defined(nimarrayCountLoops) and not defined(nimarrayLibrary):
    echo "one loop: ", joinedLoops, " formulas, step by step: ", stepByStep
    assert joinedLoops >= 50

try: main()
except ArrayError as e:
  echo "ERROR " & e.msg
  assert false
