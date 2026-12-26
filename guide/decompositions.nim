## The guide's examples on decompositions: a table as a product of simpler ones.
import nimarray

template tidy(x: Array): Array = round(x * 1000.0) / 1000.0 + 0.0

let A = asarray(@[@[3.0, 0.0], @[4.0, 5.0], @[0.0, 0.0]])
let S = asarray(@[@[2.0, 1.0], @[1.0, 2.0]])

# ---- svd
let d = svd(A, fullMatrices = false)
echo tidy(d.S)
echo tidy((d.U * d.S) ∙ d.Vh)

# ---- eigh
let e = eigh(S)
echo tidy(e.eigenvalues)
echo tidy(S ∙ e.eigenvectors - e.eigenvectors * e.eigenvalues)

# ---- signs
echo tidy(abs(e.eigenvectors))

# ---- cholesky
echo tidy(cholesky(S)), " ", tidy(cholesky(S) ∙ cholesky(S).T)

# ---- qr
let (Q, R) = qr(A)
echo tidy(abs(R))
echo tidy(Q.T ∙ Q)

# ---- rank
echo matrixRank(A), " ", tidy(svdvals(A))
echo tidy(pinv(A) ∙ A)

# ---- eig
let turn = asarray(@[@[0.0, -1.0], @[1.0, 0.0]])
let g = eig(turn)
echo tidy(sort(imag(g.eigenvalues))), " ", name(dtype(g.eigenvalues))
echo tidy(abs(astype(turn, dtComplex128) ∙ g.eigenvectors - g.eigenvectors * g.eigenvalues))
