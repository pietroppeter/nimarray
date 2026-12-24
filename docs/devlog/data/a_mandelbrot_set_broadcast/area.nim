## Counts points to measure the set: the share of a window that has not left after more and
## more turns, times the window's area. Prints one line of JSON. Run by measure.sh on C.
import std/[monotimes, times]
import nimarray
import mandelbrot

proc main() {.raises: ArrayError.} =
  let w = window(751, 1001)
  let step = w.width / float(w.columns - 1)
  let start = getMonoTime()
  var line = ""
  for limit in [10, 50, 200, 1000]:
    let inside = turnsOfTheLiving(w, limit) == limit
    let area = toFloat(sum(astype(inside, dtFloat64))) * step * step
    if line.len > 0: line.add ", "
    line.add "{\"limit\": " & $limit & ", \"area\": " & $(float(int(area * 1000 + 0.5)) / 1000) & "}"
  echo "{\"rows\": 751, \"columns\": 1001, \"areas\": [", line, "], \"seconds\": ",
    float((getMonoTime() - start).inMilliseconds) / 1000.0, "}"

try: main()
except ArrayError as e: echo e.msg
