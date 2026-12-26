#!/bin/sh
# Counts what the post says about the sources, from shallow clones of the repositories in a folder:
#   sh counts.sh /tmp/src > counts.json
# (ndarray, stdlib, tfjs, numpy-ts cloned there under those names). It also notes the commit of each clone.
src=$1
kernels() { grep -rh "KernelConfig = {" $src/tfjs/tfjs-backend-$1/src/kernels --include=*.ts | wc -l; }
commit() { echo "\"$1\": \"$(git -C $src/$1 rev-parse --short HEAD) of $(git -C $src/$1 log -1 --format=%ad --date=short)\""; }
cat <<JSON
{
  "about": "What counts.sh counted in the sources the post read, and the commit of each",
  "ndarrayLines": $(wc -l < $src/ndarray/ndarray.js),
  "stdlibUnaryLoops": $(ls $src/stdlib/lib/node_modules/@stdlib/ndarray/base/unary/lib | grep -c -E "^[0-9]+d|^nd"),
  "tfjsKernels": {"cpu": $(kernels cpu), "webgl": $(kernels webgl), "wasm": $(kernels wasm), "webgpu": $(kernels webgpu)},
  "numpyTsFunctions": "$(grep -o '[0-9]* of [0-9]* NumPy functions' $src/numpy-ts/README.md | head -1)",
  "numpyTsDtypes": $(sed -n '/^export const DTYPES = \[/,/^\] as const/p' $src/numpy-ts/src/common/dtype.ts | grep -c "'"),
  "commits": {
    $(commit ndarray), $(commit cwise), $(commit cwise-compiler), $(commit ndarray-ops), $(commit numjs),
    $(commit d4c-numjs), $(commit numpy-ts), $(commit stdlib), $(commit mathjs), $(commit matrix), $(commit tfjs), $(commit jax-js)
  }
}
JSON
