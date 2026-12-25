## What was not done, measured: plain loops over seqs, on C, for the post *Every loop over plain rows*.
## Prints one line of JSON.
import std/[math, strutils]
import timing
{.localPassC: "-fno-math-errno -fno-trapping-math".}

const n = 1_000_000

proc roots(z, x: ptr UncheckedArray[float]) {.noinline.} =
  for k in 0 ..< n: z[k] = sqrt(x[k])
proc sums(z, x, y: ptr UncheckedArray[float]) {.noinline.} =
  for k in 0 ..< n: z[k] = x[k] + y[k]
proc lengths(z, x, y: ptr UncheckedArray[float]) {.noinline.} =
  for k in 0 ..< n: z[k] = hypot(x[k], y[k])
proc plainLengths(z, x, y: ptr UncheckedArray[float]) {.noinline.} =
  for k in 0 ..< n: z[k] = sqrt(x[k] * x[k] + y[k] * y[k])

template row(s: seq[float]): untyped = cast[ptr UncheckedArray[float]](addr s[0])

var
  x = newSeq[float](n)
  y = newSeq[float](n)
  kept = newSeq[float](n)
  other = newSeq[float](n)
  seed = 12345'u64
for s in [addr x, addr y]:
  for k in 0 ..< n:
    seed = seed * 6364136223846793005'u64 + 1442695040888963407'u64
    s[][k] = float(seed shr 11) / 9007199254740992.0 * 10.0

var line: seq[string]
template put(name: string; body: untyped) =
  line.add "\"" & name & "\": " & formatFloat(nsEach(1, body) / float(n), ffDecimal, 3)

put "sqrt into new memory":
  var z = newSeqUninit[float](n)
  roots(row z, row x)
put "sqrt over an operand": roots(row kept, row x)
put "sum into new memory":
  var z = newSeqUninit[float](n)
  sums(row z, row x, row y)
put "sum over an operand": sums(row kept, row kept, row y)
put "hypot": lengths(row kept, row x, row y)
put "a root of two squares": plainLengths(row other, row x, row y)
lengths(row kept, row x, row y)
var different = 0
for k in 0 ..< n:
  if kept[k] != other[k]: different.inc
line.add "\"lengths that differ, of a hundred\": " & formatFloat(100.0 * float(different) / float(n), ffDecimal, 1)
echo "{" & line.join(", ") & "}"
