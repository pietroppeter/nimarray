## The questions put to the candidates: what check.nim compares with SciPy, bench.nim times and the post shows.
import nimarray

include nimarray/compat/canfail

proc cubic*(x: Array; args: seq[Array]): Array {.canFail.} =
  result = x * x * x - 2 * x - args[0]

proc kepler*(E: Array; args: seq[Array]): Array {.canFail.} =
  result = E - args[1] * sin(E) - args[0]

proc threeBodies*(t: float; y: Array): Array {.canFail.} =
  let place = reshape(y[0 ..< 6], @[3, 2])
  let speed = y[6 .. _]
  let apart = place[newaxis, _, _] - place[_, newaxis, _]
  let r2 = sum(apart * apart, axis = 2) + eye(3)
  let pull = sum(apart / (r2 * sqrt(r2))[_, _, newaxis], axis = 1)
  result = concat([speed, reshape(pull, @[6])])

proc eight*(): Array {.canFail.} =
  ## Where the three bodies start, then how fast: the numbers Carles Simó found for the eight.
  result = asarray(@[0.97000436, -0.24308753, -0.97000436, 0.24308753, 0.0, 0.0,
                     0.466203685, 0.43236573, 0.466203685, 0.43236573, -0.93240737, -0.86473146])

proc foxes*(t: float; y: Array): Array {.canFail.} =
  ## Rabbits and foxes (Lotka and Volterra).
  result = stack([1.5 * y[0] - y[0] * y[1], y[0] * y[1] - 3.0 * y[1]])

proc swings*(t: float; y: Array): Array {.canFail.} =
  ## Many swings, each on its own: half of `y` is how far, half how fast.
  let n = size(y) div 2
  result = concat([y[n .. _], -sin(y[0 ..< n])])
