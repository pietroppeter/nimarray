## The first program of the post: a formula, and what the GPU was asked for it. `sh tools/gpu.sh r docs/devlog/data/one_kernel_for_a_whole_formula/first.nim`
import narry
from narry/backends/gpu import gpuCounts, gpuTogether

let a = asarray([0.5, 1.0, 1.5], bkGpu)
let b = asarray([2.0, 0.25, 1.0], bkGpu)

for operations in [1, 16]:
  gpuTogether(operations)
  let before = gpuCounts().kernels
  let x = tanh(a * b) + 0.01 * a
  echo x
  echo gpuCounts().kernels - before, " kernels"
