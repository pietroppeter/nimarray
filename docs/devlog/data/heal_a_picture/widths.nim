## How long a hole takes to settle: a square hole of `side` by `side` pixels in a grey wall
## where nothing is missing around it, filled with black, turned until the pixel furthest from
## the wall is a hundredth of what it was. Prints JSON, with what the theory says: the pattern
## that fades slowest is one arch across the hole each way, and a turn multiplies it by
## cos(pi / (side + 1)). Also how far a hole still is from its rest when a turn moves no pixel
## by more than half a grey. A hole all of one grey holds 16 / pi^2 of that arch. Run once by measure.sh.
import std/[math, strutils]
import nimarray
import heal

proc main() {.raises: ArrayError.} =
  var rows: seq[string] = @[]
  for side in [5, 10, 20, 40, 80]:
    let wall = ones(@[side + 2, side + 2])
    let hole = zeros(@[side + 2, side + 2], dtBool)
    hole[1 .. side, 1 .. side] = true
    let at = places(hole)
    let p = where(hole, 0.0, wall)
    var turns = 0
    var off = 1.0
    var offWhenSlow = -1.0
    while off > 0.01:
      let moved = settle(p, at)
      inc turns
      off = 1.0 - toFloat(min(p))
      if offWhenSlow < 0.0 and moved < 0.5 / 255.0: offWhenSlow = off * 255.0
    let factor = cos(PI / float(side + 1))
    rows.add "{\"side\": " & $side & ", \"turns\": " & $turns & ", \"theory\": " & $int(ceil(ln(0.01 * PI * PI / 16.0) / ln(factor))) &
      ", \"greys_off_when_slow\": " & formatFloat(offWhenSlow, ffDecimal, 1) & "}"
  echo "[" & rows.join(", ") & "]"

main()
