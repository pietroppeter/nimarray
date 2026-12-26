## Does the time of `max(z, axis = 1)` depend on the numbers? Rows of ten in a random order, and the same rows sorted, so that
## every number is larger than the one before and a processor can guess each answer. Prints a line each:
## `name|nanoseconds a number`. Built by hand on nimarray before the step and after it: the numbers are in guess.txt.
import timing
import nimarray

let z = randomState(3).randn([1800, 10])
let ordered = sort(z, axis = 1)
var kept = 0
for (name, table) in [("random", z), ("sorted", ordered)]:
  echo name, "|", r3(nsEach(1, (kept += ndim(max(table, axis = 1)))) / 18000.0)
if kept == -1: echo kept
