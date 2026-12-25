## A step of the regression, timed: `learn` of learn.nim, `learned` (a new array of weights) and the
## loops of plain.nim, in nanoseconds a step, on 28 points and on 28,000; and `frame`, one drawing of
## the board. Prints JSON. Run by measure.sh, on C and in a browser.
import std/strutils
import nimarray
import learn, points, plain, board
import ../what_does_a_plus_b_times_c_cost/timing

proc main() {.raises: ArrayError.} =
  let p = mixed()
  var rows: seq[string] = @[]
  for times in [1, 1000]:
    let X = tile(columns(p.xy, straight), @[times, 1])
    let y = tile(p.kind, @[times])
    let (flat, answers) = (toFloats(X), toFloats(y))
    var kept = 0.0
    let w = zeros(3)
    let hand = nsEach(1): kept += learn(X, y, w, 1.0)
    var v = zeros(3)
    let fresh = nsEach(1): v = learned(X, y, v, 1.0)
    var u = newSeq[float](3)
    let loops = nsEach(1): kept += plainLearn(flat, answers, u)
    sure kept + toFloat(sum(v)) > 0.0
    rows.add "{\"points\": " & $answers.len & ", \"learn\": " & $int(hand) & ", \"learned\": " & $int(fresh) &
      ", \"loops\": " & $int(loops) & "}"
  var drawn = 0
  let w = asarray(@[0.5, 3.0, 3.2])
  let frame = nsEach(1): drawn += belief(w, straight).len
  sure drawn > 0
  echo "{\"target\": \"nimarray, " & targetName() & "\", \"rows\": [" & rows.join(", ") & "], \"frame\": " & $int(frame) & "}"

try: main()
except ArrayError as e: echo e.msg
