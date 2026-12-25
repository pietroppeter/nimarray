## The Arraymancer backend (`src/nimarray/backends/arraymancer.nim`), beside the suite: an array and a tensor on the
## same numbers, both ways, and an array the program made with Arraymancer. `nim.cfg` here has the flags.
import std/math
import nimarray
import nimarray/backends/arraymancer
import arraymancer/tensor
include nimarray/compat/canfail

template fails(expression: untyped): bool =
  var stopped = false
  try: discard expression
  except ArrayError: stopped = true
  stopped

# a tensor becomes an array, and back, without a copy
var t = [[1.0, 2.0, 3.0], [4.0, 5.0, 6.0]].toTensor()
let a = asarray(fromTensor(t))
doAssert a.backend == bkArraymancer and a.dtype == dtFloat64 and a.shape == @[2, 3]
t[1, 2] = 60.0
doAssert toFloat(a[1, 2]) == 60.0
a[0, 0] = 10.0
doAssert t[0, 0] == 10.0
let back = asTensor(own(a, ArraymancerArray), float64)
doAssert back.get_data_ptr == t.get_data_ptr
doAssert fails(asTensor(own(a, ArraymancerArray), int64))

# a view on either side is a view on the other
let turned = asTensor(own(a.T, ArraymancerArray), float64)
doAssert turned.shape[0] == 3 and turned[2, 1] == 60.0
doAssert turned.get_data_ptr == t.get_data_ptr

# the same function on both backends, with the same bits
proc spread(x: Array): Array {.canFail.} =
  let centred = x - mean(x, axis = 0, keepdims = true)
  sqrt(mean(centred ^ 2, axis = 0)) + exp(-abs(centred)).sum(axis = 0)

let ours = asarray(@[1.5, -2.0, 3.25, 0.1, 5.0, 6.5], backend = bkCpu).reshape(@[3, 2])
doAssert $spread(ours) == $spread(ours.to(bkArraymancer))

# the product: views, a stack of matrices, a vector, a dtype that goes another way
proc products(m: Array): string {.canFail.} =
  let turned = m.mT
  let first = m[0, _, _]
  $(m ∙ turned) & $(turned[_, 1 .. 2, _] ∙ m) & $(first ∙ first[1, _]) & $(first[1, _] ∙ first[1, _])

for dtype in [dtFloat32, dtFloat64, dtInt64]:
  let m = arange(24.0).reshape(@[2, 3, 4]).astype(dtype)
  doAssert products(m) == products(m.to(bkArraymancer))

# large enough for Arraymancer's own product, on a stack of matrices and on views of every kind
for dtype in [dtFloat32, dtFloat64]:
  let m = (arange(4000.0) % 7.0).reshape(@[2, 40, 50]).astype(dtype)
  let there = m.to(bkArraymancer)
  doAssert $sum(m ∙ m.mT, axis = 2) == $sum(there ∙ there.mT, axis = 2)
  doAssert $sum(m[0, _, _].T ∙ m, axis = 2) == $sum(there[0, _, _].T ∙ there, axis = 2)
  let (part, same) = (flip(m)[_, 0 .. 39 | 1, 0 .. 49 | 2], flip(there)[_, 0 .. 39 | 1, 0 .. 49 | 2])
  doAssert $sum(part ∙ part.mT, axis = 2) == $sum(same ∙ same.mT, axis = 2)

echo "ok: the Arraymancer backend"
