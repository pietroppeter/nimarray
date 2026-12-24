## The guide's examples on making an array, and on getting Nim's own values back.
import nimarray

# ---- from-seq
echo asarray(@[1, 2, 3])
echo asarray(@[@[1.0, 2.0, 3.0], @[4.0, 5.0, 6.0]])
echo dtype(asarray(@[1, 2, 3], dtUint8))
echo shape(asarray(@[@[@[1, 2]], @[@[3, 4]], @[@[5, 6]]]))

# ---- filled
echo zeros(@[2, 3])
echo ones(3, dtInt64)
echo full(@[2, 2], 7)

# ---- ranges
echo arange(5)
echo arange(2, 11, 3)
echo linspace(0.0, 1.0, 5)

# ---- tables
echo eye(3, dtype = dtInt64)
echo tril(ones(@[3, 3], dtInt64))
let grid = meshgrid([arange(4), arange(3)])
echo grid[0]
echo grid[1]

# ---- reshape
let table = reshape(arange(12), @[3, 4])
echo table
echo shape(table), " ", ndim(table), " ", size(table)

# ---- back
echo toInts(table[0])
echo toRows(asarray(@[@[1.0, 2.0], @[3.0, 4.0]]))
let total: int = toInt(sum(table))
echo total + 1
