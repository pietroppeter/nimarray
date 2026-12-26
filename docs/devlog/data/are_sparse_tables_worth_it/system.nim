## The photograph of system.py smoothed with narry: conjugate gradients, with the table written as four slices, so it never exists. Run as system <the folder>.
## Prints: rows, columns, seconds, steps, and the largest distance from SciPy's answer.
import std/[monotimes, os, strutils, math]
import narry

proc smooth(p: Array; strength = 5.0; rtol = 1e-8): (Array, int) {.raises: ArrayError.} =
  let down = strength / (1.0 + ((p[1 .. _, _] - p[0 .. ^2, _]) / 0.05) ^ 2)      # how strongly each point holds the one below it
  let right = strength / (1.0 + ((p[_, 1 .. _] - p[_, 0 .. ^2]) / 0.05) ^ 2)     # and the one on its right
  proc times(x: Array): Array {.raises: ArrayError.} =
    ## The table times `x`
    result = copy(x)
    let d = down * (x[1 .. _, _] - x[0 .. ^2, _])
    result[1 .. _, _] += d
    result[0 .. ^2, _] -= d
    let r = right * (x[_, 1 .. _] - x[_, 0 .. ^2])
    result[_, 1 .. _] += r
    result[_, 0 .. ^2] -= r
  var x = zeros(shape(p))
  var left = copy(p)                 # what is still wrong
  var way = copy(p)
  var size = toFloat(sum(left * left))
  let enough = size * rtol * rtol
  var steps = 0
  while size > enough:
    let moved = times(way)
    let far = size / toFloat(sum(way * moved))
    x += far * way
    left -= far * moved
    let next = toFloat(sum(left * left))
    way = left + (next / size) * way
    size = next
    inc steps
  (x, steps)

proc read(name: string): Array =
  let s = readFile(paramStr(1) / name)
  var v = newSeq[float](s.len div 8)
  copyMem(addr v[0], unsafeAddr s[0], s.len)
  reshape(asarray(v), [427, 640])
let photo = read("photo.bin")
var best = Inf
var answer: (Array, int)
for round in 1 .. 5:
  let start = getMonoTime().ticks
  answer = smooth(photo)
  best = min(best, float(getMonoTime().ticks - start) / 1e9)
echo "427 640 ", formatFloat(best, ffDecimal, 4), " ", answer[1], " ", formatFloat(toFloat(max(abs(answer[0] - read("smooth.bin")))), ffScientific, 1)
