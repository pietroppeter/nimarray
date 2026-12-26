## Checks the pictures of narry against a plain loop that does what the shader does, a pixel at a time, on every formula that
## has a short text and on the waves. targets.sh runs it on the three targets.
from std/math import nil
when defined(nimony): import std/syncio
import narry
import waves

proc one(x, y, time: float; many: int): float =
  ## `waves` of waves.wgsl, in Nim: one pixel.
  result = 0.0
  for k in 0 ..< many:
    let angle = math.PI * float(k) / float(many)
    result = result + math.cos(x * math.cos(angle) + y * math.sin(angle) + time)
  result = result / float(many)

proc main() {.raises: ArrayError.} =
  const (rows, columns) = (40, 60)
  let (x, y) = (across(rows, columns), up(rows, columns))
  var far = 0.0
  var asked = 0
  for many in 1 .. 7:
    for time in [0.0, 1.5]:
      let v = toFloats(waves(20.0 * x, 20.0 * y, time, many))
      for r in 0 ..< rows:
        for c in 0 ..< columns:
          # the place of a pixel is its middle, as a shader receives it
          let (px, py) = (float(c) + 0.5, float(r) + 0.5)
          let sx = (2.0 * px - float(columns)) / float(rows)
          let sy = (float(rows) - 2.0 * py) / float(rows)
          far = max(far, abs(v[r * columns + c] - one(20.0 * sx, 20.0 * sy, time, many)))
          inc asked
  if far < 1e-14: echo asked, " pixels, all the same as one at a time to 14 digits"
  else: echo "ERROR a pixel is off by ", far

try: main()
except: echo "ERROR an array failed"
