## A sketch of our SciPy's linear algebra: a door to what narry has, and what narry lacks.
import narry
export narry.solve, narry.inv, narry.det, narry.eigh, narry.eigvalsh, narry.svd, narry.qr, narry.cholesky, narry.solveTriangular

proc nullSpace*(a: Array): Array {.raises: ArrayError.} =
  ## The directions that `a` turns into nothing, one in each column.
  let rank = toInt(matrixRank(a))
  svd(a).Vh[rank .. _].T
