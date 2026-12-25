## The guide's examples on reading and writing an array with brackets.
import nimarray

let table = reshape(arange(12), @[3, 4])

# ---- one
echo table[1]
echo table[1, 2]
echo table[^1, ^1]

# ---- ranges
echo table[0 .. 1]
echo table[0 ..< 2]
echo table[1 .. ^1, 1 .. 2]

# ---- open
echo table[1 .. _]
echo table[_ ..< 2, _ .. ^3]

# ---- whole
echo table[_, 0]
echo table[_, 0 .. ^1 | 2]
echo table[^1 .. 0 | -1, 0]

# ---- newaxis
echo shape(table[_, 0])
echo shape(table[_, 0][_, newaxis])

# ---- pairs
let prices = asarray(@[2, 3, 5])
let hours = arange(1, 6)
echo prices[_, newaxis] * hours
echo maximum(prices[_, newaxis], hours)

# ---- outside
echo fails(table[-1])
echo fails(table[0 .. 3])

# ---- ellipsis
let cube = reshape(arange(24), @[2, 3, 4])
echo cube[…, 0]
echo cube[ellipsis, 0]

# ---- mask
let z = asarray(@[1.5, -2.0, 3.0, -0.5])
echo z > 0
echo z[z > 0]
echo table[_, asarray(@[true, false, false, true])]

# ---- positions
echo z[argsort(z)]
echo table[@[2, 0]]

# ---- two-lists
echo table.pointsAt(@[0, 1, 2], @[3, 0, 1])
echo table.blockAt(@[2, 0], @[3, 0])
echo fails(table[@[0, 1, 2], @[3, 0, 1]])

# ---- write-mask
let relu = copy(z)
relu[relu < 0] = 0
echo relu
echo where(z < 0, 0, z)

# ---- update-mask
let gains = copy(z)
gains[gains < 0] *= 10
gains[@[0, 2]] += 100
echo gains

# ---- write-two-lists
let seats = zeros(@[3, 4], dtInt64)
seats.setPointsAt(@[0, 1, 2], @[3, 0, 1], asarray(@[7, 8, 9]))
seats.setBlockAt(@[0, 2], @[0, 1], 1)
seats.blockAt(@[1, 2], @[2, 3]) += 5
echo seats

# ---- write
let board = zeros(@[3, 4], dtInt64)
board[0] = arange(4)
board[1 .. 2, ^1] = 7
board[2, 0] += 100
echo board
