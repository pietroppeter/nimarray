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
# written to, so the cases that write (the brackets written, the in-place operators, the shuffle),
# 1296 of them, are compared on the CPU backend only, but for one value through a mask, which
# the tape records (decision 0048): 5 functions are left with no case for it. A backend the program
# was built with (-d:nimarrayBackends=tally, which can do all the CPU backend can) is compared
# in full. Where an `int` has 32 bits (JavaScript), 45 cases that draw whole numbers from a
# range it cannot hold are not yet answered, on each backend
var added = 0
for backend in Backend:
  if backend != bkCpu and backend != bkTape:
    assert has(backend, capIndexed)
    added = added + 1
var beyondInt = 0
if int64(high(int)) < 4294967296'i64: beyondInt = 45
assert tally.compared == 1 + 158 + 153 + added * 158 and tally.withoutCandidate == 5
assert tally.notYet == beyondInt * (2 + added)
assert tally.casesCompared == 161 + 14067 + 12771 + added * 14067 - beyondInt * (2 + added)
assert tally.lacking == 1296 and tally.values > 460000
