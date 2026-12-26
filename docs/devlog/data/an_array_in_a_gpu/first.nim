## The program of the post's first section: `sh tools/gpu.sh c -d:danger -r docs/devlog/data/an_array_in_a_gpu/first.nim`
import narry
from narry/backends/gpu import gpuName, gpuCounts

echo gpuName()
let x = linspace(0.0, 1.0, 10_000_000, backend = bkGpu)
let y = sqrt(mean(sin(x) ^ 2))
echo gpuCounts()
echo y
echo gpuCounts()
echo sqrt(mean(sin(x.to(bkCpu)) ^ 2))
