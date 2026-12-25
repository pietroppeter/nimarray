## The guide's examples on the matrix product.
import nimarray

let X = asarray(@[@[1.0, 2.0], @[3.0, 4.0], @[5.0, 6.0]])
let w = asarray(@[0.5, -1.0])

# ---- product
echo X ∙ w
echo X ∙ w + 10
echo X.T ∙ X

# ---- ascii
echo matmul(X, w)
echo X.matmul(w)

# ---- star
echo X * w

# ---- diagonal
let A = X.T ∙ X
echo diagonal(A), " ", trace(A)
diagonal(A) += 0.5
echo A

# ---- norms
echo vectorNorm(w), " ", vectorNorm(w, ord = 1), " ", vectorNorm(w, ord = inf)
echo vectorNorm(X, axis = 1)
echo matrixNorm(X), " ", matrixNorm(X, ord = 1)

# ---- products
echo outer(w, w)
echo cross(asarray(@[1, 0, 0]), asarray(@[0, 1, 0]))
echo matrixPower(asarray(@[@[1, 1], @[1, 0]]), 10)
