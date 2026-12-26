## The referee tests itself, then compares the library with NumPy's values (tools/difftest.nim):
## the promotion table, and every backend through the conformance test, on the three targets.
import std/assertions
import narry
import narry/defaults
import ../tools/difftest

assert selfTest() == 0
let tally = difftest(true)
assert tally.errors == 0
# the promotion table, then every function that has values, on the CPU backend and on the
# tape, writes included (decision 0116). Nothing waits for a candidate on either. A backend the program
# was built with (-d:narryBackends=tally, which can do all the CPU backend can) is compared
# in full. Where an `int` has 32 bits (JavaScript), 45 cases that draw whole numbers from a
# range it cannot hold are not yet answered, on each backend
var added = 0
var half = 0                 # a backend with no 64 bits is asked what it can hold (tests/outside/half.nim)
for backend in Backend:
  assert has(backend, capIndexed)
  if not held(dtFloat64, backend): half = half + 1
  elif backend != bkCpu and backend != bkTape: added = added + 1
var beyondInt = 0
if int64(high(int)) < 4294967296'i64: beyondInt = 45
if half == 0:
  assert tally.compared == 1 + (2 + added) * 182 and tally.withoutCandidate == 0
  assert tally.notYet == beyondInt * (2 + added)
  assert tally.casesCompared == 161 + (2 + added) * 19356 - beyondInt * (2 + added)
  assert tally.lacking == 0
else:
  assert tally.casesCompared >= 161 + (2 + added) * (19356 - beyondInt) + half * 6400 and tally.lacking > 0
assert tally.values > 800000
