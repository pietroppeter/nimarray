## Times `a + b` on ten float64, and nothing else, for the post *The price of a small array*:
## the same program is compiled with several versions of nimarray and several options, by Nim
## for C and for a browser, and by Nimony. Prints the nanoseconds of one addition, the fastest of
## fifty rounds. Run by measure.py.
import std/[monotimes, times]
import nimarray
when defined(nimony):
  import std/syncio   # Nimony's `echo` and `quit` live here
  {.pragma: mayFail, raises: ArrayError.}
else:
  {.pragma: mayFail.}

proc run() {.mayFail.} =
  let a = asarray(@[1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0])
  let b = asarray(@[2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0])
  const batch = 20_000
  var fastest = 1e30
  var c = a
  for round in 0 ..< 50:
    let start = getMonoTime()
    for again in 0 ..< batch: c = a + b
    let each = float((getMonoTime() - start).inNanoseconds) / float(batch)
    if each < fastest: fastest = each
  if toFloats(c)[9] != 21.0: quit("a wrong sum")
  echo int(fastest * 100.0 + 0.5)       # hundredths, the same text on the three targets

try: run()
except ArrayError: quit("an addition failed")
