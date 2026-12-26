## The guide's examples on the standard's functions: along an axis, element by element, joining.
import nimarray

let table = reshape(arange(12), [3, 4])

# ---- reduce
echo sum(table)
echo sum(table, axis = 0)
echo sum(table, axis = 1)
echo max(table, axis = 1), " ", mean(table)

# ---- spread
let heights = asarray([2.0, 4.0, 4.0, 4.0, 5.0, 5.0, 7.0, 9.0])
echo variance(heights), " ", std(heights)
echo variance(heights, correction = 1)

# ---- where-is
let guesses = asarray([[0.1, 0.7, 0.2], [0.5, 0.0, 0.5]])
echo argmax(guesses, axis = 1), " ", argmin(guesses, axis = 1)
echo argmax(guesses)

# ---- keepdims
let rowTotals = sum(table, axis = 1, keepdims = true)
echo shape(rowTotals)
echo table - min(table, axis = 1, keepdims = true)

# ---- methods
echo table.sum(axis = 0).cumulativeSum

# ---- elementwise
let x = asarray([-1.5, 0.25, 4.0])
echo abs(x), " ", sqrt(abs(x))
echo clip(x, 0.0, 1.0), " ", round(x)
echo clip(x, max = 1), " ", remainder(x, 1)

# ---- join
let top = asarray([1, 2, 3])
let bottom = asarray([4, 5, 6])
echo concat([top, bottom])
echo stack([top, bottom])

# ---- arrange
let scores = asarray([30, 10, 20, 10])
echo sort(scores), " ", argsort(scores)
echo uniqueValues(scores), " ", take(scores, [0, 2])

# ---- choose
let marks = asarray([[4, 9, 6], [8, 5, 7]])
echo where(marks < 6, 0, marks)
echo sum(where(marks < 6, 0, marks), axis = 0)      # a total per column, of the good marks only
let best = argmax(marks, axis = 1, keepdims = true)
echo best
echo takeAlongAxis(marks, best, axis = 1)

# ---- sets
let votes = asarray([3, 1, 3, 2, 3, 1])
let (options, counts) = uniqueCounts(votes)
echo options, " ", counts
echo isin(votes, asarray([1, 2]))

# ---- move
let week = arange(7)
echo roll(week, 2), " ", roll(week, -1)
echo tile(asarray([1, 0]), 3)
echo diff(asarray([3, 4, 8, 9]), prepend = asarray(0))
