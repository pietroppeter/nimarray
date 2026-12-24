## Prints the bits of 100,000 draws of each kind from randomState(0), one hexadecimal float a
## line under a line with the kind's name: what measure.py compares with NumPy's, on each target.
##
## From the root of the repository, with D this folder:
##
##     nim r -d:release --path:src --path:tools $D/bits.nim > c.txt
##     nim js -d:nodejs -d:release --path:src --path:tools -o:/tmp/bits.js -r $D/bits.nim > js.txt
##     (cd $D && nimony c -r --path:$PWD/../../../../src --path:$PWD/../../../../tools bits.nim) > nimony.txt
when defined(nimony):
  import std/syncio
import nimarray
import referee

include nimarray/compat/canfail

const n = 100000

proc show(name: string; a: Array) {.canFail.} =
  echo name
  for x in values(a).f: echo hexOfFloat(x, false)

proc main() {.canFail.} =
  show("random_sample", randomState(0).randomSample(n))
  show("uniform", randomState(0).uniform(-3.0, 7.5, n))
  show("standard_normal", randomState(0).standardNormal(n))
  show("normal", randomState(0).normal(10.0, 0.5, n))
  show("exponential", randomState(0).exponential(1.0, n))

when failuresCanBeCaught:
  try: main()
  except ArrayError as e: echo e.msg
else:
  main()
