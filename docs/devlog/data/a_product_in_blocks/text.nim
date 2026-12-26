## Prints the kernel of a block, as narry writes it for float32.
import narry/dtypes, narry/backends/gpu/kernels
echo blockKernel(dtFloat32, 4, 4)
