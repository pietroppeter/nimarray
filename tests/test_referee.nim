## The referee tests itself, then compares the library with NumPy's values (tools/difftest.nim):
## the promotion table, and every backend through the conformance test, on the three targets.
import std/assertions
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
# the promotion table, and 22 functions on each of the two backends; `sum` waits for its step
assert tally.compared == 1 + 2 * 22 and tally.withoutCandidate == 2 and tally.notYet == 0
assert tally.casesCompared == 161 + 2 * 165 and tally.values > 30000
