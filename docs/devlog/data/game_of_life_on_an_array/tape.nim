## What happens when generations pile up on the tape backend without being read: a glider
## on a board of 8 by 8, stepped k times with `stepJoined`, and read once at the end.
## Prints, for each k: k, the cells alive at the end, and the milliseconds of the whole run.
## A generation uses the board before it many times (eight views, the cells themselves, the
## counts twice), and the tape copies the whole tape of an operand each time it is used: the
## run of k generations costs many times the run of k - 1. It stops at the first run over
## half a second; the next one would not fit in memory. Run once by targets.sh, which
## writes tape.txt; the post reads that file.
import std/[monotimes, times]
import nimarray
import life

proc main() {.raises: ArrayError.} =
  var b = board(6, 6)
  place(b, glider, 0, 0)
  var k = 1
  var ms = 0.0
  while ms < 500.0 and k <= 8:
    let start = getMonoTime()
    var t = asarray(values(b), bkTape)
    for generation in 1 .. k: t = stepJoined(t)
    let alive = toInt(sum(t))
    ms = float((getMonoTime() - start).inMicroseconds) / 1000.0
    echo k, " ", alive, " ", ms
    k = k + 1

try: main()
except ArrayError as e: echo e.msg
