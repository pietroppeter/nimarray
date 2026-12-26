## Times what the slider of the post *A picture in few numbers* does, for measure.sh: taking the bay apart, and adding
## up ten of its parts. Prints one line of JSON, in milliseconds.
import nimarray
import pictures, parts
import ../what_does_a_plus_b_times_c_cost/timing

proc main() =
  let picture = bay()
  let p = takeApart(picture)
  var kept = 0.0
  let apart = nsEach(1): kept += toFloat(takeApart(picture).weights[0])
  let sum = nsEach(20): kept += toFloat(p.first(10)[0, 0])
  sure kept > 0.0
  echo "{\"target\": \"" & targetName() & "\", \"apart\": " & $(apart / 1e6) & ", \"sum\": " & $(sum / 1e6) & "}"
main()
