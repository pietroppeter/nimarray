## nimarray's side of accuracy.py: the transform of a signal of each length, printed in full. The signals are drawn from the same
## seed on both sides, so they are the same numbers. Run by accuracy.py.
import nimarray

proc main() {.raises: ArrayError.} =
  let r = randomState(2)
  var lengths: seq[int] = @[]
  for n in 1 .. 256: lengths.add n
  for n in [499, 512, 1000, 1009, 1024]: lengths.add n
  for n in lengths:
    let re = r.uniform(-1.0, 1.0, [n])
    let im = r.uniform(-1.0, 1.0, [n])
    let there = values(fft(complex(re, im)))
    let half = values(rfft(re))
    var line = $n
    for x in there.f: line.add " " & $x
    for x in half.f: line.add " " & $x
    echo line

try: main()
except ArrayError as e: echo e.msg
