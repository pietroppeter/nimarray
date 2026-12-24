## The guide's first program: two lists of numbers, one line of arithmetic.
import nimarray

# ---- hello
let prices = asarray(@[1.5, 0.5, 2.25])
let bought = asarray(@[3, 10, 2])
echo prices * bought
echo sum(prices * bought)

# ---- facts
echo shape(prices), " ", dtype(prices), " ", backend(prices)
echo ndim(prices), " ", size(prices)
