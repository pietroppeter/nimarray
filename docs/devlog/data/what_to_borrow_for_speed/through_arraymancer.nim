## Decompositions a program can already borrow: an array on the Arraymancer backend is a tensor, and Arraymancer asks the LAPACK that is installed.
## `sh tools/arraymancer.sh r docs/devlog/data/what_to_borrow_for_speed/through_arraymancer.nim`
import nimarray
import nimarray/backends/arraymancer
import arraymancer/tensor
import arraymancer/linear_algebra
let a = asarray(@[1.6, 0.6, 0.6, 0.9], backend = bkArraymancer).reshape(@[2, 2])
let (values, vectors) = symeig(asTensor(own(a, ArraymancerArray), float64), true)
echo asarray(fromTensor(values)), "\n", asarray(fromTensor(vectors))
