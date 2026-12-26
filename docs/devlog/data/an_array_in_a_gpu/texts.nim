## Prints two kernels as the GPU gets them: `nim r docs/devlog/data/an_array_in_a_gpu/texts.nim`
import narry/[dtypes, ops]
import narry/backends/gpu/kernels
echo itemKernel(formula(bAdd, dtFloat32), [dtFloat32, dtFloat32], dtFloat32, true, false)
echo "// ===="
echo itemKernel(formula(uTanh, dtFloat32), [dtFloat32], dtFloat32, true, false)
echo "// ===="
echo foldKernel(rSum, dtFloat32, dtFloat32)
