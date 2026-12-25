## How long the tape takes for one signal, longer and longer: `n milliseconds`, one line each.
## Every turn of `fourier` uses its array four times, and the tape copies what it has recorded
## at each use. targets.sh writes what this prints to tape.txt.
import std/monotimes
import nimarray
import sound

var n = 2
while n <= 64:
  let start = getMonoTime()
  discard toComplexes(fourier(reshape(asarray(arange(n, dtype = dtFloat64), backend = bkTape), @[1, n])))
  let took = float(getMonoTime().ticks - start.ticks) / 1e6
  echo n, " ", took
  flushFile(stdout)
  if took > 2000: break
  n = 2 * n
