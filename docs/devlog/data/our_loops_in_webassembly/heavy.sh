#!/bin/sh
# Compiles heavy.nim to a WebAssembly file of its own: sh heavy.sh OUT.wasm (clang and its linker for WebAssembly, no C library)
set -e
here=$(dirname "$0")
nim c --hints:off --warnings:off --skipProjCfg:on --skipParentCfg:on -d:danger --cpu:wasm32 --os:any --cc:clang --mm:arc --threads:off \
  -d:useMalloc -d:noSignalHandler --exceptions:goto --noMain:on --stackTrace:off --passC:"--target=wasm32-wasi -msimd128 -mbulk-memory" \
  --passL:"--target=wasm32-wasi -nostdlib -Wl,--no-entry,--export=product,--export=sorted,--export=numbersAt,--strip-all,--gc-sections,--allow-undefined" \
  --nimcache:"$1.cache" -o:"$1" "$here/heavy.nim"
