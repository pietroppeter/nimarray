## Times one picture of five waves, 360 by 240 pixels, on one core: narry, which adds a wave to all the pixels before the next, and a
## plain loop that finishes a pixel before the next, as a shader does. measure.sh writes measured.txt.
import std/[monotimes, times, algorithm, math, strformat]
import narry
import waves

const (rows, columns, many) = (240, 360, 5)

template typical(body: untyped): float =
  ## Milliseconds of the middle one of 31 runs.
  var took: seq[float]
  for i {.inject.} in 0 ..< 31:
    let t = getMonoTime()
    body
    took.add float(inNanoseconds(getMonoTime() - t)) / 1e6
  took.sort
  took[15]

var sum = 0.0
let arrays = typical:
  let (x, y) = (across(rows, columns), up(rows, columns))
  sum += toFloat(waves(20.0 * x, 20.0 * y, float(i), many)[0, 0])
var picture = newSeq[float](rows * columns)
let pixels = typical:
  var cosines, sines: array[many, float]
  for k in 0 ..< many: (cosines[k], sines[k]) = (cos(PI * float(k) / float(many)), sin(PI * float(k) / float(many)))
  for r in 0 ..< rows:
    for c in 0 ..< columns:
      let x = 20.0 * (2.0 * (float(c) + 0.5) - float(columns)) / float(rows)
      let y = 20.0 * (float(rows) - 2.0 * (float(r) + 0.5)) / float(rows)
      var total = 0.0
      for k in 0 ..< many: total += cos(x * cosines[k] + y * sines[k] + float(i))
      picture[r * columns + c] = total / float(many)
  sum += picture[7]
doAssert sum == sum
echo &"{arrays:.2f} | {pixels:.2f}"
