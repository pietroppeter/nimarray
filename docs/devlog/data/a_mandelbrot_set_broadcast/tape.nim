## What happens when turns pile up on the tape backend without being read: a picture of 5 by
## 7 points, k turns, read once at the end. Prints, for each k, the milliseconds of the whole
## run. A turn uses z several times, and the tape copies the whole tape of an operand each
## time it is used (found by the post *Game of Life on an array*). It stops at the first run
## over half a second. Run once by targets.sh, which writes tape.txt.
import std/[monotimes, times]
import nimarray
import mandelbrot

proc main() {.raises: ArrayError.} =
  let w = window(5, 7)
  var ms = 0.0
  var k = 1
  while ms < 500.0 and k <= 40:
    let start = getMonoTime()
    let t = turns(asarray(values(across(w)), bkTape), asarray(values(down(w)), bkTape), k)
    let total = toInt(sum(t))
    ms = float((getMonoTime() - start).inMicroseconds) / 1000.0
    echo k, " ", total, " ", ms
    inc k

try: main()
except ArrayError as e: echo e.msg
