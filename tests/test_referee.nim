## The referee tests itself, then compares the library with NumPy's values (tools/difftest.nim):
## the promotion table, and every backend through the conformance test, on the three targets.
import std/assertions
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
# the promotion table; 28 functions on the CPU backend and the 22 elementwise ones on the tape,
# which has no views (177 cases need them); `sum` waits for its step
assert tally.compared == 1 + 28 + 22 and tally.withoutCandidate == 1 + 7 and tally.notYet == 0
assert tally.casesCompared == 161 + 632 + 455 and tally.lacking == 177 and tally.values > 39000
