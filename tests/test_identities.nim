## Identities on random arrays: what must be equal whatever the numbers are, so nothing has to
## be asked of NumPy and an array can have any size (the post Proofs that run). Whole numbers
## taken from the whole range of a dtype obey them to the last bit, since they wrap around, and
## so do floats and complex numbers that are small whole numbers. Floats that are not do not:
## what is their answer is the referee's question (`tests/test_referee.nim`).
import nimarray, nimarray/compat/failing
import std/assertions
when defined(nimony): import std/syncio
include nimarray/compat/canfail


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

proc everyOther(rng: RandomState; dtype: DType; backend: Backend) {.canFail.} =
  ## A long table with gaps in memory, whose rows do not follow each other: a sum gathers them
  ## 8192 items at a time. Its copy has no gaps.
  let gaps = draw(rng, dtype, @[190, 120], backend)[_, 3 .. 102]
  assert same(sum(gaps), sum(copy(gaps)))
  assert same(sum(gaps, 0), sum(gaps.T, 1))
  assert same(gaps + 1, copy(gaps) + 1)

proc main() {.canFail.} =
  let rng = randomState(1979)
  for backend in Backend:
    for dtype in DType:
      if dtype == dtBool or dtype == dtComplex64: continue
      for n in [0, 1, 2, 9, 130, 1025, 9000]: lists(rng, dtype, n, backend)
      tables(rng, dtype, 2, 3, 4, 5, backend)
      tables(rng, dtype, 1, 0, 3, 2, backend)
      tables(rng, dtype, 30, 70, 33, 9, backend)      # a product goes 64 items of a row at a time
      everyOther(rng, dtype, backend)

when failuresCanBeCaught:
  try: main()
  except ArrayError as e:
    echo e.msg
    assert false
else: main()
