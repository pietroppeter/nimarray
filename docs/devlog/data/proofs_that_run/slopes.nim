## How far each line of the proof of section 4.9 is from the true slope, in floats, as the
## two points come closer. The true slopes are in exact.json (exact.py).
import nimarray
import proofs

const steps* = [1.0, 1e-1, 1e-2, 1e-3, 1e-4, 1e-5, 1e-6, 1e-7, 1e-8, 1e-9, 1e-10, 1e-11, 1e-12, 1e-13, 1e-14, 1e-15]
  ## The distances `y` between the two points.

proc slopeErrors*(exact: seq[seq[float]]): seq[seq[float]] {.raises: ArrayError.} =
  ## For each line of the proof and each distance, the largest relative error over the points.
  let rng = randomState(1979)
  let c = rng.uniform(0.5, 1.5, 4)
  let x = rng.uniform(0.5, 1.5, 100)
  result = @[]
  for k in 0 ..< steps.len:
    let lines = secant(c, x, asarray(steps[k]))
    let truth = asarray(exact[k])
    for l in 0 ..< lines.len:
      if k == 0: result.add newSeq[float](0)
      result[l].add toFloat(max(abs(lines[l].value - truth) / truth))
