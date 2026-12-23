## The referee tests itself, then compares what there is with NumPy's values (tools/difftest.nim).
## There is no array yet: what is compared is Nim's own arithmetic, one number at a time
## (tools/candidates.nim), on the three targets.
import std/assertions
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
assert tally.compared == 22 and tally.withoutCandidate == 1 and tally.values > 10000
