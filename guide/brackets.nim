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

# ---- outside
echo fails(table[-1])
echo fails(table[0 .. 3])

# ---- write
let board = zeros(@[3, 4], dtInt64)
board[0] = arange(4)
board[1 .. 2, ^1] = 7
board[2, 0] += 100
echo board
