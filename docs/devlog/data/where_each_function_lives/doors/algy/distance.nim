## A sketch of our SciPy's distances.
import narry

proc cdist*(x, y: Array): Array {.raises: ArrayError.} =
  ## The distance of every row of `x` from every row of `y`: subtract first, then square.
  let apart = expandDims(x, axis = 1) - expandDims(y, axis = 0)
  sqrt(sum(apart * apart, axis = -1))
