## The guide's examples on systems of equations.
import nimarray

template tidy(x: Array): Array = round(x * 1000.0) / 1000.0 + 0.0

# ---- solve
let orders = asarray([[2.0, 1.0], [1.0, 3.0]])     # coffees and cakes, an order in each row
let bills = asarray([7.0, 11.0])
let prices = solve(orders, bills)
echo tidy(prices), " ", tidy(orders ∙ prices)

# ---- many
let days = asarray([[7.0, 8.0], [11.0, 9.0]])      # the bills of two days, a day in each column
echo tidy(solve(orders, days))

# ---- fit
let hours = asarray([1.0, 2.0, 3.0, 4.0])
let score = asarray([3.1, 4.9, 7.2, 8.8])
let X = stack([ones(4), hours], axis = 1)          # a column of ones, for where the line starts
echo tidy(solve(X.T ∙ X, X.T ∙ score))

# ---- det
echo tidy(inv(orders)), " ", tidy(det(orders))
let small = slogdet(eye(400) * 0.1)
echo det(eye(400) * 0.1), " ", small.sign, " ", tidy(small.logabsdet)

# ---- factor
let L = cholesky(orders)                           # once
for bill in [[7.0, 11.0], [8.0, 9.0], [5.0, 5.0]]:
  echo tidy(choSolve(L, asarray(bill)))            # for each new bill
