## A sketch of our SciPy's distances: a plain loop over the numbers.
import std/math
import narry

proc cdist*(x, y: Array): Array {.raises: ArrayError.} =
  ## The distance of every row of `x` from every row of `y`: subtract first, then square.
  let a = values(x).f
  let b = values(y).f
  let n = shape(x)[0]
  let m = shape(y)[0]
  let columns = shape(x)[1]
  var apart = newSeq[float](n * m)
  for i in 0 ..< n:
    for j in 0 ..< m:
      var total = 0.0
      for k in 0 ..< columns:
        let d = a[i * columns + k] - b[j * columns + k]
        total += d * d
      apart[i * m + j] = sqrt(total)
  reshape(asarray(apart, backend(x)), [n, m])
