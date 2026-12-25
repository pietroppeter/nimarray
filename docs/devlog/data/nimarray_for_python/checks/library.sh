#!/bin/bash
# Compiles the C ABI (capi.nim) into a shared library: bash library.sh OUT.so [ARRAYMANCER'S src FOLDER]
# With the folder, Arraymancer's matrix product is a backend of it. The gemm_ukernel flags repeat
# Arraymancer's own nim.cfg, which a program that imports it does not read: which of its C files may
# use which instructions of the processor.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd); out=$(realpath "$1")
flags=()
if [ -n "${2:-}" ]; then
  flags=(--path:"$here/arraymancer_backend" --path:"$2" -d:nimarrayBackends=mancer
    --gemm_ukernel_sse.always:-msse --gemm_ukernel_sse2.always:-msse2 --gemm_ukernel_sse4_1.always:-msse4.1
    --gemm_ukernel_avx.always:-mavx --gemm_ukernel_avx_fma.always:"-mavx -mfma"
    --gemm_ukernel_avx2.always:-mavx2 --gemm_ukernel_avx512.always:"-mavx512f -mavx512dq")
fi
nim c --mm:arc -d:useMalloc -d:noSignalHandler -d:release --app:lib --hints:off --warnings:off \
  --path:"$here/../../../../src" "${flags[@]}" --nimcache:"$out.cache" -o:"$out" "$here/capi.nim"
