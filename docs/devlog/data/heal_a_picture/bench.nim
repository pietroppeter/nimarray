## One turn of the healing, timed: nanoseconds for each missing pixel, on a square picture with
## a round hole in the middle. `settle` reads and writes the hole only, `whole` computes the
## whole picture and keeps the hole, `close` is a turn of the closing, `loops` is `settle` with
## loops. `pairs` reads the hole at a list of rows and one of columns, `take` at one list of places
## in the picture as one long row. Prints JSON. Run by measure.sh, on C and in a browser.
import std/strutils
import nimarray
import heal, scene, plain
import ../what_does_a_plus_b_times_c_cost/timing

proc main() {.raises: ArrayError.} =
  var rows: seq[string] = @[]
  for side in [100, 1000]:
    let shape = @[side, side]
    let slope = (expandDims(arange(side), 1) + arange(side)) / float(2 * side)
    let hole = disc(float(side) / 2.0, float(side) / 2.0, float(side) / 10.0, shape)
    let n = float(toInt(sum(hole)))
    let damaged = lose(slope, hole)
    let at = places(hole)
    let p = where(hole, 0.5, slope)
    var q = toFloats(p)
    let missing = plainPlaces(toFloats(damaged))
    var next = newSeq[float](missing.len)
    var kept = 0.0
    let hand = nsEach(1): kept += settle(p, at)
    let whole = nsEach(1): kept += toFloat(settleWhole(p, hole)[0, 0])
    let closing = nsEach(1): kept += toFloat(close(damaged)[0, 0])
    let loops = nsEach(1): kept += plainSettle(q, missing, next, side, side)
    let pairs = nsEach(1): kept += toFloat(p.pointsAt(at.r, at.c)[0])
    let line = reshape(p, @[-1])
    let flat = at.r * side + at.c
    let taken = nsEach(1): kept += toFloat(take(line, flat)[0])
    sure kept >= 0.0
    rows.add "{\"side\": " & $side & ", \"missing\": " & $int(n) & ", \"settle\": " & r2(hand / n) & ", \"whole\": " &
      r2(whole / n) & ", \"close\": " & r2(closing / n) & ", \"loops\": " & r2(loops / n) &
      ", \"pairs\": " & r2(pairs / n) & ", \"take\": " & r2(taken / n) & "}"
  echo "{\"target\": \"nimarray, " & targetName() & "\", \"rows\": [" & rows.join(", ") & "]}"

try: main()
except ArrayError as e: echo e.msg
