## The timing of the step: what a call costs before and after the set of backends was opened.
## Adds two arrays of 4 float64 (the call itself is most of the time), and sums an array of
## 1000 (the loop is). Prints nanoseconds per call, the fastest of 7 rounds, as JSON.
## measure.sh builds it against the library before the step and after it.
when defined(nimony):
  import std/syncio
import std/[monotimes, times]
import nimarray

proc small(backend: Backend): float =
  let x = asarray(@[1.0, 2.0, 3.0, 4.0], dtFloat64, backend)
  var acc = x
  var best = 1e18
  for round in 0 ..< 7:
    let t = getMonoTime()
    for i in 0 ..< 200_000:
      acc = add(x, x)
    best = min(best, float((getMonoTime() - t).inNanoseconds) / 2e5)
  discard acc
  best

proc large(backend: Backend): float =
  let x = astype(arange(0, 1000, 1, dtInt64, backend), dtFloat64)
  var acc = x
  var best = 1e18
  for round in 0 ..< 7:
    let t = getMonoTime()
    for i in 0 ..< 20_000:
      acc = sum(x)
    best = min(best, float((getMonoTime() - t).inNanoseconds) / 2e4)
  discard acc
  best

var line = "{"
for backend in Backend:
  if line.len > 1: line.add ", "
  line.add "\"" & name(backend) & "\": {\"add4\": " & $small(backend) & ", \"sum1000\": " & $large(backend) & "}"
echo line & "}"
