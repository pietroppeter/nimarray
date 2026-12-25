## Picking half of a million items with a mask without a pattern, and with one that repeats: a processor guesses
## which way a test will go, and only the first makes it guess wrong. The same as masks.py.
import std/monotimes
import nimarray

const n = 1_000_000
let rng = randomState(1)
let a = rng.uniform(0.5, 2.0, n)
let without = rng.uniform(-1.0, 1.0, n) > 0.0
let repeats = arange(n) % 2 == 0

proc time(name: string; m: Array) =
  var fastest = high(int64)
  var kept = 0
  for round in 0 ..< 15:
    let start = getMonoTime()
    kept += size(a[m])
    fastest = min(fastest, ticks(getMonoTime()) - ticks(start))
  doAssert kept > 0
  echo name, " | ", float(fastest) / float(n)

time("no pattern", without)
time("a pattern", repeats)
