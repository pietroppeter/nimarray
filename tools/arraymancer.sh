#!/bin/sh
# Nim with the Arraymancer backend (decision 0084): fetches Arraymancer the first time, then runs `nim` with the
# flags the backend needs and the arguments it is given.
#   sh tools/arraymancer.sh r tests/all.nim        # the whole suite, every test on this backend too
#   sh tools/arraymancer.sh r tests/arraymancer/test_arraymancer.nim
#   sh tools/arraymancer.sh c -d:danger -d:openmp my_program.nim    # as fast as it gets, on every core
# Nim 2 on C only. No BLAS is needed: Arraymancer's own matrix product is plain Nim.
set -e
here=$(cd "$(dirname "$0")/.." && pwd)
deps="$here/deps/arraymancer"

# Three repositories at a commit each, into deps/arraymancer (not committed)
fetch() {
  dir="$deps/$1"
  if [ "$(git -C "$dir" rev-parse HEAD 2>/dev/null)" != "$3" ]; then
    echo "fetching $1" >&2
    mkdir -p "$dir"
    git -C "$dir" init -q
    git -C "$dir" fetch -q --depth 1 "$2" "$3"
    git -C "$dir" checkout -q FETCH_HEAD
  fi
}
fetch Arraymancer https://github.com/mratsim/Arraymancer 544515d3f66d213d4044cf1de7d8582eb0c656da   # 0.7.33
fetch nimblas https://github.com/SciNim/nimblas 93ffdd705496990983eefa0507d52f6a6c533ca7
fetch nimlapack https://github.com/SciNim/nimlapack 231430b3d2156f5cbe8fe16bb8967cd9a93964c5

command=$1
shift
# LASER_MAXRANK: a tensor has 6 axes at most, and `tile` in the referee's cases asks for 8.
# gemm_ukernel_*: a file of Arraymancer's product for each family of vector instructions, and the flag its C needs.
# They are in Arraymancer's own nim.cfg, which a program that uses Arraymancer does not read.
exec nim "$command" "--path:$deps/Arraymancer/src" "--path:$deps/nimblas" "--path:$deps/nimlapack" \
  "--path:$here/src" "--path:$here/tests/arraymancer" -d:nimarrayBackends=arraymancer -d:LASER_MAXRANK=8 \
  --gemm_ukernel_sse.always:-msse --gemm_ukernel_sse2.always:-msse2 --gemm_ukernel_sse4_1.always:-msse4.1 \
  --gemm_ukernel_avx.always:-mavx "--gemm_ukernel_avx_fma.always:-mavx -mfma" --gemm_ukernel_avx2.always:-mavx2 \
  "--gemm_ukernel_avx512.always:-mavx512f -mavx512dq" "$@"
