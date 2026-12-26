## What can be heard after all: the area of a drum and the length of its edge, from its tones alone. Mark Kac's sum (1966): let every tone
## cool, exp(-eigenvalue * t). For a small t the sum is area / (4 pi t) - edge / (8 sqrt(pi t)) + a number that belongs to the corners.
import nimarray

const pi = 3.141592653589793

proc heard*(tones: Array): Array {.raises: ArrayError.} =
  ## The area, the length of the edge and the number of the corners that fit the sum best.
  let t = linspace(0.15, 0.5, 20)
  let warmth = sum(exp(-t[_, newaxis] * tones), axis = 1)
  let parts = stack([1.0 / (4.0 * pi * t), -1.0 / (8.0 * sqrt(pi * t)), ones(20)], axis = 1)
  matmul(pinv(parts * t[_, newaxis]), warmth * t)
