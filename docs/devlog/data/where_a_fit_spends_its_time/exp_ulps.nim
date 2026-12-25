## How far the two other `exp` of lent.nim are from the C library's, in units in the last place, on a million numbers from -30 to
## 30 and a million from -700 to 700: the largest, and how many differ. Printed as JSON. Built as borrowed.nim is.
import nimarray, nimarray/random, nimarray/ops
import nimarray/backends/cpu {.all.}
import lent except exponential
from lent import exponential

proc distance(a, b: float): int64 = abs(cast[int64](a) - cast[int64](b))

var parts = ""
for (name, way) in [("ours", plainNimExp), ("libmvec", libmvec)]:
  var (worst, off) = (0'i64, 0)
  for reach in [30.0, 700.0]:
    let x = own(randomState(7).uniform(-reach, reach, @[1_000_000]), CpuArray)
    lent.exponential = ownExp
    let theirs = values(lentUnary(uExp, x)).f
    lent.exponential = way
    let got = values(lentUnary(uExp, x)).f
    for i in 0 ..< got.len:
      let d = distance(got[i], theirs[i])
      worst = max(worst, d)
      if d > 0: inc off
  if parts.len > 0: parts.add ", "
  parts.add "\"" & name & "\": {\"largest\": " & $worst & ", \"different\": " & $(float(off) / 2e6) & "}"
echo "{", parts, "}"
