## The guide's examples on operators: arithmetic, broadcasting, comparisons, in place.
import nimarray

let a = asarray(@[1.0, 2.0, 3.0, 4.0])
let b = asarray(@[10.0, 20.0, 30.0, 40.0])

# ---- arithmetic
echo a + b
echo a * b
echo b / a - 1
echo -a * 2 + 0.5

# ---- broadcast
let column = reshape(asarray(@[0, 10, 20]), @[3, 1])
let line = asarray(@[1, 2, 3])
echo column + line
echo shape(column), " + ", shape(line), " = ", shape(column + line)

# ---- compare
echo a > 2
echo a > 1 and a < 4
echo where(a > 2, a, zerosLike(a))
echo countNonzero(a > 2)

# ---- equal
let c = copy(a)
echo a == c
echo toBool(all(a == c))

# ---- in-place
let counts = asarray(@[1, 2, 3])
counts += 1
counts *= counts
echo counts

# ---- floor
let debts = asarray(@[-7, 7])
echo debts // 2
echo debts % 3
