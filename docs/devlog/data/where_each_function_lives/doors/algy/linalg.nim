## A sketch of our SciPy's linear algebra: a door to what narry has, and what narry lacks.
import narry
export narry.solve, narry.inv, narry.det, narry.eigh, narry.eigvalsh, narry.svd, narry.qr, narry.cholesky, narry.solveTriangular

proc eigh*(a, b: Array): tuple[eigenvalues, eigenvectors: Array] {.raises: ArrayError.} =
  ## The same name with a second table, as SciPy has it: `a ∙ v = b ∙ v * w`.
  let L = cholesky(b)
  let half = solveTriangular(L, a)                       # L⁻¹ a
  let e = eigh(solveTriangular(L, half.T).T)             # L⁻¹ a L⁻ᵀ, which narry's eigh takes
  (e.eigenvalues, solveTriangular(L, e.eigenvectors, trans = 1))
