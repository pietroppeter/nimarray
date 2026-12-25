## Counts what the formulas of formulas/formulas.nim cost, on NumPy's own inputs (reference/formulas.nim),
## for the post *A plugin that knows arrays*: how many arrays each makes, and, with the plugin, how many
## of its expressions ran in one loop. Prints a line a formula: its name, the arrays, the
## loops, the expressions that had to go step by step, the bits of its answer, to compare builds,
## how many operations each loop did, and why the others were not loops.
## build.sh adds the counter `arraysMade` to a copy of the library.
import nimarray
import nimarray/backends/cpu
import referee
import formulas_values
import formulas
when defined(counted): import nimarray/onepass
when defined(nimony): import std/syncio
include nimarray/compat/canfail

proc bitsOf(v: Values): string =
  ## A checksum of every number of the answer: the same text for the same bits.
  var sum = 14695981039346656037'u64
  for x in v.f: sum = (sum xor cast[uint64](x)) * 1099511628211'u64
  for x in v.i: sum = (sum xor cast[uint64](x)) * 1099511628211'u64
  for x in v.u: sum = (sum xor x) * 1099511628211'u64
  result = $sum

proc main() {.canFail.} =
  let file = parseReference(formulaCases)
  for c in file.cases:
    var ok = true
    var x: seq[Array] = @[]
    for a in c.args:
      var v = emptyValues(dtypeNamed(a.arr.dtype, ok), a.arr.shape)
      v.f = a.arr.f
      v.i = a.arr.i
      v.u = a.arr.u
      x.add asarray(v, bkCpu)
    var known = false
    let before = arraysMade
    when defined(counted):
      let loops = joinedLoops
      let steps = stepByStep
      whyNot = ""
      sizes = ""
    let got = compute(c.label, x, known)
    if known:
      when defined(counted):
        echo c.label, " ", arraysMade - before, " ", joinedLoops - loops, " ", stepByStep - steps, " ", bitsOf(values(got)), " ", sizes, "- ", whyNot
      else:
        echo c.label, " ", arraysMade - before, " 0 0 ", bitsOf(values(got))

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo "ERROR ", e.msg
else: main()
