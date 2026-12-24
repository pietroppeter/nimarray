## The referee tests itself, then compares the library with NumPy's values (tools/difftest.nim):
## the promotion table, and every backend through the conformance test, on the three targets.
import std/assertions
import nimarray
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
# the promotion table, then every function that has values, on the CPU backend and on the
# tape. Nothing waits for a candidate on the CPU backend; the tape lacks one capability, being
# written to, so the 9 functions that write (the brackets written, the in-place operators)
# and their 227 cases are compared on the CPU backend only. A backend the program was built
# with (-d:nimarrayBackends=tally, which can do all the CPU backend can) is compared in full
var added = 0
for backend in Backend:
  if backend != bkCpu and backend != bkTape:
    assert has(backend, capIndexed)
    added = added + 1
assert tally.compared == 1 + 113 + 104 + added * 113 and tally.withoutCandidate == 9 and tally.notYet == 0
assert tally.casesCompared == 161 + 6698 + 6471 + added * 6698 and tally.lacking == 227 and tally.values > 167000
