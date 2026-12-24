## The referee tests itself, then compares the library with NumPy's values (tools/difftest.nim):
## the promotion table, and every backend through the conformance test, on the three targets.
import std/assertions
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
# the promotion table, then every function that has values, on the CPU backend and on the
# tape: nothing waits for a candidate, and no backend lacks what a case needs
assert tally.compared == 1 + 67 + 67 and tally.withoutCandidate == 0 and tally.notYet == 0
assert tally.casesCompared == 161 + 4897 + 4897 and tally.lacking == 0 and tally.values > 137000
