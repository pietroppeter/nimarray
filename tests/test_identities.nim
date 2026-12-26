## Identities on random arrays: what must be equal whatever the numbers are, so nothing has to
## be asked of NumPy and an array can have any size (the post Proofs that run). Whole numbers
## taken from the whole range of a dtype obey them to the last bit, since they wrap around, and
## so do floats and complex numbers that are small whole numbers. Floats that are not do not:
## what is their answer is the referee's question (`tests/test_referee.nim`).
import narry, narry/compat/failing
import narry/defaults
import std/assertions
when defined(nimony): import std/syncio
include narry/compat/canfail


proc draw(rng: RandomState; dtype: DType; shape: seq[int]; backend: Backend): Array {.canFail.} =
  ## Random numbers: of any size for whole numbers, from -4 to 4 for the others.
  if isdtype(dtype, "integral"):
    let top = 1 shl 30          # an `int` of JavaScript has 32 bits, so three draws make 64
    result = (rng.randint(0, top, shape, backend = backend) shl 40) xor (rng.randint(0, top, shape, backend = backend) shl 20) xor
      rng.randint(0, top, shape, backend = backend)
  else: result = rng.randint(-4, 5, shape, backend = backend)
  result = astype(result, dtype)

proc same(a, b: Array): bool {.canFail.} =
  a.dtype == b.dtype and a.shape == b.shape and toBool(all(a == b))

proc lists(rng: RandomState; dtype: DType; n: int; backend: Backend) {.canFail.} =
  ## Of one axis: the identities of a reduction, a scan, a choice and a sort.
  let v = draw(rng, dtype, @[n], backend)
  let w = draw(rng, dtype, @[n], backend)
  let mask = rng.randint(0, 2, @[n], backend = backend) == 1
  let k = rng.randint(0, n + 1)
  # a list cut in two, by a place and by a mask, and read backwards
  assert same(sum(v), sum(v[0 ..< k]) + sum(v[k .. _]))
  assert same(sum(v), sum(v[mask]) + sum(v[not mask]))
  assert same(sum(v), sum(flip(v)))
  assert same(sum(v + w), sum(astype(v + w, sum(v).dtype)))
  assert same(concat([v[0 ..< k], v[k .. _]]), v)
  assert same(where(mask, v, w), v * astype(mask, dtype) + w * astype(not mask, dtype))
  # a running sum is undone by the differences, and ends with the sum
  let running = cumulativeSum(v, includeInitial = true)
  assert same(diff(running), astype(v, running.dtype))
  assert same(running[n], sum(v))
  # × distributes over +, item by item, on views that walk backwards
  assert same(flip(v) * (flip(w) + v), flip(v * w) + flip(v) * v)
  if dtype != dtComplex128 and n > 0:
    let order = argsort(v)
    assert same(sort(v), v[order])
    assert same(sort(v), sort(v[rng.permutation(n, backend = backend)]))
    assert same(max(v), sort(v)[n - 1]) and same(min(v), sort(v)[0])
    # random numbers seldom have their largest in the last place, where a loop could miss it: sorted ones do
    assert same(max(sort(v)), max(v)) and same(min(flip(sort(v))), min(v))
    let kinds = uniqueInverse(v)
    assert same(kinds.values[kinds.inverseIndices], v)
    if isdtype(dtype, "integral"): assert same(min(v), not max(not v))      # De Morgan's law, on numbers

proc questions(rng: RandomState; dtype: DType; n: int; backend: Backend) {.canFail.} =
  ## Of `any`, `all` and `countNonzero`, which take 128 items at a time and may stop before the end:
  ## the only item that matters is put last, or in a place of its own.
  let mask = rng.randint(0, 2, @[n], backend = backend) == 1
  let k = rng.randint(0, n)
  assert same(countNonzero(mask) + countNonzero(not mask), asarray(n, fitted(dtInt64, backend), backend))
  assert same(countNonzero(mask), countNonzero(mask[0 ..< k]) + countNonzero(mask[k .. _]))
  assert same(countNonzero(mask), countNonzero(flip(mask)))
  assert toInt(countNonzero(ones(@[n], dtype, backend))) == n
  for place in [n - 1, k]:
    let one = astype(arange(n, backend = backend) == place, dtype)          # zeros, and a one there
    assert toBool(any(one)) and toBool(any(flip(one))) and toInt(countNonzero(one)) == 1
    assert not toBool(any(one[0 ..< place])) and not toBool(any(one[place + 1 .. _]))
    assert toBool(all(one)) == (n == 1) and not toBool(all(one == 0)) and toBool(all(one[0 ..< place] == 0))
    let two = stack([one, one * 0], 1)                                    # the same, with gaps
    assert toBool(any(two[_, 0])) and not toBool(any(two[_, 1])) and same(any(two, 0), asarray(@[true, false], backend))

proc made(rng: RandomState; dtype: DType; n: int; backend: Backend) {.canFail.} =
  ## Of what is written in one go: `repeat` and `round`.
  let v = draw(rng, dtype, @[n], backend)
  let thrice = repeat(v, 3)
  assert thrice.shape == @[3 * n] and size(repeat(v, 0)) == 0 and same(repeat(v, 1), v)
  for k in 0 .. 2: assert same(thrice[k .. _ | 3], v)
  let table = stack([v, v + v])
  assert same(repeat(table, 2, 0), stack([v, v, v + v, v + v])) and same(repeat(table, 2, 1), stack([repeat(v, 2), repeat(v + v, 2)]))
  if dtype == dtFloat64 or dtype == dtFloat32:
    let whole = round(v / 2.0)                                            # halves go to the even neighbour
    let left = abs(v - whole * 2.0)
    assert toBool(all((left == 0.0) or ((left == 1.0) and (whole % 2.0 == 0.0))))
    assert same(round(whole), whole)

proc tables(rng: RandomState; dtype: DType; i, j, k, l: int; backend: Backend) {.canFail.} =
  ## Of two axes: the identities of the matrix product, on tables and on views of them.
  let m = draw(rng, dtype, @[i, j], backend)
  let n = draw(rng, dtype, @[j, k], backend)
  let p = draw(rng, dtype, @[k, l], backend)
  let q = draw(rng, dtype, @[k, j], backend).T        # the shape of n, and another order in memory
  assert same((m ∙ n) ∙ p, m ∙ (n ∙ p))
  assert same(m ∙ (n + q), (m ∙ n) + (m ∙ q))
  assert same((m ∙ q).T, q.T ∙ m.T)
  assert same(m ∙ flip(q, 0), flip(m, 1) ∙ q)
  assert same(m ∙ q, astype(sum(m[_, _, newaxis] * q, 1), dtype))
  assert same(sum(sum(m, 0)), sum(m)) and same(sum(sum(m, 1)), sum(m))
  assert same(sum(q), sum(copy(q)))

proc thin(rng: RandomState; dtype: DType; rows, columns, few: int; backend: Backend) {.canFail.} =
  ## A table times a vector, or times a few columns: the loops take eight rows together, then four, then two, and a
  ## table on its side 1024 sums and four columns at a time. Each product is made again in a way that cuts the work
  ## differently: column by column, with the sum of a broadcast, with a copy of the table and with its rows backwards.
  let x = draw(rng, dtype, @[rows, columns], backend)
  let side = draw(rng, dtype, @[columns, rows], backend).T      # the same shape, column after column in memory
  let gaps = draw(rng, dtype, @[rows, 2 * columns + 1], backend)[_, 1 .. _ | 2]
  let w = draw(rng, dtype, @[columns], backend)
  let many = draw(rng, dtype, @[columns, few], backend)
  let g = draw(rng, dtype, @[rows], backend)
  for table in [x, side, gaps]:
    let one = table ∙ w
    assert same(one, astype(sum(table * w, 1), dtype))
    assert same(one, copy(table) ∙ w) and same(flip(one), flip(table, 0) ∙ w)
    assert same(one, flip(table, 1) ∙ flip(w))
    assert same(one, (w ∙ table.T)) and same(one, (table ∙ w[_, newaxis])[_, 0])
    let turned = table.T ∙ g
    assert same(turned, astype(sum(table * g[_, newaxis], 0), dtype))
    assert same(turned, copy(table.T) ∙ g) and same(turned, g ∙ table)
    assert same(turned, flip(table, 0).T ∙ flip(g))
    let several = table ∙ many
    assert same(several, copy(table) ∙ copy(many.T).T)
    for c in 0 ..< few: assert same(several[_, c], table ∙ many[_, c])
    # the table on its side times a few columns is made the other way round, and turned back
    let across = draw(rng, dtype, @[rows, few], backend)
    let back = table.T ∙ across
    assert same(back, copy(table.T) ∙ across) and same(back, (across.T ∙ table).T)
    for c in 0 ..< few: assert same(back[_, c], table.T ∙ across[_, c])
    if rows > 0:
      # each row by itself, where no loop can take rows together
      let k = rng.randint(0, rows)
      assert same(one[k], table[k] ∙ w) and same(several[k], table[k] ∙ many)

proc everyOther(rng: RandomState; dtype: DType; backend: Backend) {.canFail.} =
  ## A long table with gaps in memory, whose rows do not follow each other: a sum gathers them
  ## 8192 items at a time. Its copy has no gaps.
  let gaps = draw(rng, dtype, @[190, 120], backend)[_, 3 .. 102]
  assert same(sum(gaps), sum(copy(gaps)))
  assert same(sum(gaps, 0), sum(gaps.T, 1))
  assert same(gaps + 1, copy(gaps) + 1)

proc wide(rng: RandomState; dtype: DType; n, k, m: int; backend: Backend) {.canFail.} =
  ## A table times a table, which goes in blocks of 256 steps and 96 rows where the processor has wide registers, a
  ## tile of 6 by 8 or of 12 by 16 items at a time. Each product is made again in ways that cut the work
  ## differently: column by column and row by row, which are thin products with loops of their own, the other way
  ## round, with copies, and in two halves of the steps.
  let y = draw(rng, dtype, @[k, m], backend)
  let lying = draw(rng, dtype, @[m, k], backend).T
  for left in [draw(rng, dtype, @[n, k], backend), draw(rng, dtype, @[k, n], backend).T,
               draw(rng, dtype, @[n, 2 * k + 1], backend)[_, 1 .. _ | 2]]:
    for right in [y, lying]:
      let whole = left ∙ right
      assert same(whole, copy(left) ∙ copy(right)) and same(whole, (right.T ∙ left.T).T)
      assert same(flip(whole, 0), flip(left, 0) ∙ right) and same(flip(whole, 1), left ∙ flip(right, 1))
      for c in [0, m div 2, m - 1]: assert same(whole[_, c], left ∙ right[_, c])
      for r in [0, n div 2, n - 1]: assert same(whole[r], left[r] ∙ right)
      let half = k div 2
      assert same(whole, astype(left[_, 0 .. half - 1] ∙ right[0 .. half - 1] + left[_, half .. _] ∙ right[half .. _], dtype))

proc main() {.canFail.} =
  let rng = randomState(1979)
  for backend in Backend:
    for dtype in DType:
      if dtype == dtBool or dtype == dtComplex64 or not held(dtype, backend): continue
      for n in [0, 1, 2, 9, 130, 1025, 9000]: lists(rng, dtype, n, backend)
      for n in [1, 127, 128, 129, 300, 1025]:
        questions(rng, dtype, n, backend)
        made(rng, dtype, n, backend)
      tables(rng, dtype, 2, 3, 4, 5, backend)
      tables(rng, dtype, 1, 0, 3, 2, backend)
      tables(rng, dtype, 30, 70, 33, 9, backend)      # a product goes 64 items of a row at a time
      for rows in [0, 1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 21]: thin(rng, dtype, rows, 5, 3, backend)
      thin(rng, dtype, 37, 0, 2, backend)
      thin(rng, dtype, 1031, 9, 6, backend)           # a table on its side goes 1024 sums at a time
      thin(rng, dtype, 2055, 2, 7, backend)
      thin(rng, dtype, 70, 12, 4, backend)
      # around a tile (6 and 12 rows, 8 and 16 columns), a block of rows (96) and a block of steps (256)
      for shape in [[11, 3, 7], [12, 2, 12], [13, 5, 17], [25, 7, 33], [48, 3, 12], [49, 4, 31], [97, 2, 9]]:
        wide(rng, dtype, shape[0], shape[1], shape[2], backend)
      wide(rng, dtype, 50, 258, 19, backend)
      everyOther(rng, dtype, backend)

when failuresCanBeCaught:
  try: main()
  except ArrayError as e:
    echo e.msg
    assert false
else: main()
