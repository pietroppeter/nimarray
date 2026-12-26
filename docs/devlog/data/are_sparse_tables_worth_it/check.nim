## The three tables of this post beside each other on a small one, on every target: the products must be the full table's, and the regression must learn the same.
import narry
import table, positions, regression
when defined(nimony): import std/syncio
proc check() {.raises: ArrayError.} =
  let rng = randomState(3)
  let codes = randint(rng, 0, 4, [30, 3]) + asarray([0, 4, 8])      # three categories of four kinds, so twelve columns
  let full = astype(any(expandDims(codes, axis = 2) == arange(12), axis = 1), dtFloat64)
  let v = values(codes).i
  var places: seq[int32] = @[]
  for i in 0 ..< 90: places.add int32(v[i])
  let few = sparse(full)
  let ones = OneHot(rows: 30, cols: 12, categories: 3, places: places)
  let w = randomSample(rng, [12, 2])
  let r = randomSample(rng, [2, 30])
  echo "table ∙ w: ", toBool(all(abs(few ∙ w - full ∙ w) < 1e-12)), " ", toBool(all(abs(ones ∙ w - full ∙ w) < 1e-12)), " ", toBool(all(withFunctions(codes, w) == ones ∙ w))
  echo "r ∙ table: ", toBool(all(abs(r ∙ few - r ∙ full) < 1e-12)), " ", toBool(all(abs(r ∙ ones - r ∙ full) < 1e-12))
  let y = astype(codes[_, 0] > 1, dtInt64)
  let settings = logisticRegression(alpha = 0.1)
  let (a, b, c) = (settings.fit(full, y), settings.fit(few, y), settings.fit(ones, y))
  echo "learnt:    ", toBool(all(abs(a.coef - b.coef) < 1e-9)), " ", toBool(all(abs(a.coef - c.coef) < 1e-9)), " in ", a.nIter, " ", b.nIter, " ", c.nIter, " steps"
try: check()
except ArrayError: echo "failed"
