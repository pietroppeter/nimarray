## A program that uses the backend from outside, tally (tests/outside/): built by run.sh with
## --path:tests/outside -d:nimarrayBackends=tally, on Nim, on JavaScript and on Nimony.
when defined(nimony):
  import std/syncio
import nimarray
import tally

for backend in Backend:
  echo backend, " is ", name(backend), ", indexed: ", has(backend, capIndexed)

let t = asarray(@[1.0, 2.0, 3.0], dtFloat64, bkTally)
let m = mean(t * 2)
echo $m, " on ", backend(m)
echo "t took ", own(t, TallyArray).asked, " requests, t * 2 took ", own(t * 2, TallyArray).asked,
  ", mean(t * 2) took ", own(m, TallyArray).asked
