## The roots of a polynomial as the eigenvalues of a table, written with nimarray as a user would, for the post *Roots that fly*.
import nimarray

proc coefficients*(roots: Array): Array {.raises: ArrayError.} =
  ## Multiplies out (x - r₁)(x - r₂)…: the coefficients, the highest power first.
  result = ones([1])
  for k in 0 ..< roots.shape[0]:
    result = concat([result, zeros([1])]) - roots[k] * concat([zeros([1]), result])

proc companion*(c: Array): Array {.raises: ArrayError.} =
  ## The table whose eigenvalues are the roots: minus the coefficients in its first row, and under it ones, each a step to the left
  ## of the diagonal.
  let n = c.shape[0] - 1
  concat([expandDims(-c[1 .. _] / c[0], 0), eye(n - 1, n, like = c)])

proc balanced*(table: Array): Array {.raises: ArrayError.} =
  ## The same eigenvalues in a table of tamer numbers. Column `i` is multiplied by a power of two and row `i` divided by it,
  ## until the two are about as large. A power of two costs no digit. A toy after Osborne, and Parlett and Reinsch.
  result = copy(table)
  let n = table.shape[0]
  var moved = true
  while moved:
    moved = false
    for i in 0 ..< n:
      let own = abs(toFloat(result[i, i]))
      let column = toFloat(sum(abs(result[_, i]))) - own
      let row = toFloat(sum(abs(result[i]))) - own
      if column > 0.0 and row > 0.0:
        let by = toFloat(2.0 ^ round(log2(asarray(row / column)) / 2.0))
        if column * by + row / by < 0.95 * (column + row):
          result[_, i] *= by
          result[i] /= by
          moved = true

proc rootsOf*(c: Array): Array {.raises: ArrayError.} =
  ## The roots of the polynomial with coefficients `c`: complex numbers, in no order.
  eigvals(balanced(companion(c)))

proc nudged*(c: Array; place: int; by: float): Array {.raises: ArrayError.} =
  ## The coefficients with `by` added to one of them.
  result = copy(c)
  result[place] += by

proc speeds*(roots: Array; power: int): Array {.raises: ArrayError.} =
  ## How fast each root starts to move when the coefficient of x to the `power` grows: minus r^power over the product of its
  ## distances from the others. The ones on the diagonal keep a root out of its own product.
  let n = roots.shape[0]
  let apart = expandDims(roots, 1) - roots + eye(n)
  -(roots ^ float(power)) / prod(apart, axis = 1)

proc evenTable*(roots: Array): Array {.raises: ArrayError.} =
  ## A symmetric table with these eigenvalues: the roots on a diagonal, seen in a mirror from both sides. The mirror is I - 2vvᵀ, with
  ## a `v` that has a part in every direction.
  let n = roots.shape[0]
  let v = expandDims(sqrt(arange(1, n + 1) / (float(n * (n + 1)) / 2.0)), 1)
  let mirror = eye(n) - 2.0 * (v ∙ v.T)
  (mirror * roots) ∙ mirror

proc nudgedTable*(table: Array; by: float): Array {.raises: ArrayError.} =
  ## The table with `by` added in one place, and in its twin across the diagonal, so that it stays symmetric.
  result = copy(table)
  result[0, 1] += by
  result[1, 0] += by
