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
