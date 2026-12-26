#!/bin/sh
# Compiles narry's library (src/narry/capi.nim) to WebAssembly, from the repository's root:
#   sh build.sh OUT.wasm [more nim flags]      # --passC:-msimd128 for vector instructions
# It needs clang with its linker for WebAssembly, and WASI's C library: on Debian and Ubuntu,
#   apt install clang lld wasi-libc libclang-rt-18-dev-wasm32
set -e
out=$1; shift
exports=$(grep -o '^proc narry_[a-z_]*' src/narry/capi.nim | sed 's/proc /--passL:-Wl,--export=/')
nim c --hints:off --warnings:off --skipProjCfg:on --skipParentCfg:on --path:src -d:danger "$@" \
  --cpu:wasm32 --os:linux --cc:clang --mm:orc --threads:off --exceptions:goto \
  -d:useMalloc -d:noSignalHandler --noMain:on --nimMainPrefix:inside_narry_ --stackTrace:off --lineTrace:off \
  --passC:--target=wasm32-wasi --passL:--target=wasm32-wasi --passL:-mexec-model=reactor \
  $exports --passL:-Wl,--export=malloc,--export=free,--strip-all --nimcache:"$out.cache" -o:"$out" src/narry/capi.nim
