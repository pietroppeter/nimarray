## The guide's examples on views: which arrays share their numbers, and how to stop sharing.
import nimarray

# ---- row
let table = reshape(arange(12), @[3, 4])
let row = table[1]
row[0] = 99
echo table
echo sharesMemory(row, table)

# ---- assign
let same = table
same[0, 0] = -1
echo table[0]

# ---- copy
let mine = copy(table)
mine[0, 0] = 1000
echo table[0, 0], " ", mine[0, 0]
echo sharesMemory(mine, table)

# ---- cheap
let wide = reshape(table, @[2, 6])
echo sharesMemory(wide, table), " ", sharesMemory(table.T, table), " ", sharesMemory(table + 0, table)

# ---- locked
var fixed = asarray(@[1, 2, 3])
fixed.writeable = false
echo refuses((fixed[0] = 5))
echo fixed + 1

# ---- element
let first = table[0, 1]
table[0, 1] = 50
echo first
let kept: int = toInt(table[0, 2])
table[0, 2] = 60
echo kept
