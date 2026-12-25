## Clifford Reiter's model (2005), with his three numbers: every tile holds an amount of water, a tile with 1 or more is
## ice, and the tiles that are ice or touch ice are receptive. Receptive tiles keep their water and get `gamma` more at
## every step; the water of the other tiles spreads to their neighbours, as fast as `alpha` says. The air starts with
## `beta` everywhere, and a circle around the floor is kept at `beta`.
## With `sigma` above 0 the air is also noisy, which is not in his model: at every step the water of each tile of free
## air is nudged up or down by that share, on the toss of a coin, as Gravner and Griffeath do with the vapour of theirs.
import nimarray
import hexgrid

type
  Reiter* = object
    alpha*, beta*, gamma*: float
    sigma*: float              ## the noise: how much of its water a tile of free air gains or loses at a step
    dice: RandomState          ## what tosses the coins of the noise
    water*: Array              ## the water in each tile: 1 or more is ice
    far*: Array                ## how many tiles each one is from the middle
    outside: Array             ## bools: the tiles kept at `beta`, a circle around the floor
    edge*, steps*: int

proc ice*(r: Reiter): Array {.raises: ArrayError.} = r.water >= 1.0

proc reiter*(beta, gamma: float; alpha = 1.0; edge = 60; backend = defaultBackend; sigma = 0.0; seed = 1): Reiter {.raises: ArrayError.} =
  ## One tile of ice in the middle of air that holds `beta` of water. `seed` says which coins the noise tosses.
  let far = tilesFromMiddle(edge, backend)
  let side = 2 * edge + 1
  let row = arange(side, backend = backend).reshape([side, 1]) - edge
  let col = arange(side, backend = backend).reshape([1, side]) - edge
  result = Reiter(alpha: alpha, beta: beta, gamma: gamma, far: far, edge: edge, steps: 0,
                  sigma: sigma, dice: randomState(seed),
                  outside: row * row + row * col + col * col >= edge * edge,     # the distance on the floor, squared
                  water: where(far == 0, 1.0, full(shape(far), beta, backend = backend)))

proc grow*(r: var Reiter) {.raises: ArrayError.} =
  ## One step of the model.
  let frozen = r.ice
  let receptive = frozen or neighbours(frozen) > 0
  let kept = where(receptive, r.water + r.gamma, 0.0)        # what does not move, with the water from outside the plane
  var moving = where(receptive, 0.0, r.water)                 # what spreads
  if r.sigma > 0:                                             # the noise: a coin for every tile, a little more or a little less
    let heads = r.dice.randomSample(shape(r.water), backend(r.water)) < 0.5
    moving = moving * where(heads, 1.0 + r.sigma, 1.0 - r.sigma)
  let spread = moving + (around(moving) / 6.0 - moving) * (r.alpha / 2.0)
  r.water = where(r.outside, r.beta, kept + spread)
  inc r.steps

proc done*(r: Reiter): bool {.raises: ArrayError.} =
  ## Whether the ice is near the edge of the floor.
  reach(r.ice, r.far) >= r.edge - 6

proc grown*(beta, gamma: float; alpha = 1.0; edge = 60; most = 20000; backend = defaultBackend; sigma = 0.0; seed = 1): Reiter {.raises: ArrayError.} =
  ## The crystal of three numbers, grown until it is near the edge of the floor.
  result = reiter(beta, gamma, alpha, edge, backend, sigma, seed)
  while result.steps < most:
    for i in 1 .. 10: result.grow()
    if result.done: break
