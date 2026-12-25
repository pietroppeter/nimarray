## The regression of the post *Watch a line learn*: a logistic regression that learns by
## gradient descent, one step at a time, written with nimarray. A point is a row of `X`; its
## answer in `y` is 0 (a square) or 1 (a disc).
import nimarray

type Shape* = enum
  straight, curved     ## what the line can be

proc columns*(points: Array; shape: Shape): Array {.raises: ArrayError.} =
  ## The columns a point is judged by: a 1, its two coordinates and, for a line that can
  ## bend, their squares and product.
  let one = ones(points.shape[0])
  let (x, y) = (points[_, 0], points[_, 1])
  result = case shape
    of straight: stack([one, x, y], axis = 1)
    of curved: stack([one, x, y, x * x, x * y, y * y], axis = 1)

proc chance*(X, w: Array): Array {.raises: ArrayError.} =
  ## How sure the weights are that each point is a disc, from 0 to 1.
  result = 1 / (1 + exp(-(X ∙ w)))

proc gradient*(X, y, w: Array): Array {.raises: ArrayError.} =
  ## How the loss changes with each weight.
  result = X.T ∙ (chance(X, w) - y) / X.shape[0]

proc learn*(X, y, w: Array; rate: float): float {.raises: ArrayError.} =
  ## One step of gradient descent: changes `w`, and says how steep it was.
  let g = gradient(X, y, w)
  w -= rate * g
  result = toFloat(max(abs(g)))

proc learned*(X, y, w: Array; rate: float): Array {.raises: ArrayError.} =
  ## The same step for a backend whose arrays are not written to: a new array of weights.
  result = w - rate * gradient(X, y, w)

proc textbookLoss*(X, y, w: Array): float {.raises: ArrayError.} =
  ## The loss as it is usually printed. It breaks when the weights are very sure.
  let p = chance(X, w)
  result = toFloat(-mean(y * log(p) + (1 - y) * log(1 - p)))

proc loss*(X, y, w: Array): float {.raises: ArrayError.} =
  ## The same number, computed without ever taking the logarithm of 0.
  let z = X ∙ w
  result = toFloat(mean(logaddexp(0.0, z) - y * z))
