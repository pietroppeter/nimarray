#!/bin/sh
# Builds a wheel nimlang's way in a folder of its own: sh nimlang_way/build.sh OUT [ZIG TARGET]
# DOOR=capi puts the C ABI (capi.nim) and ctypes in the wheel; without it, the module made with nimpy.
# Needs uv. Without a target it builds for this machine; with one, for another:
#   aarch64-linux-gnu.2.17  x86_64-linux-musl  aarch64-macos  x86_64-macos  x86_64-windows-gnu
set -eu
here=$(cd "$(dirname "$0")/.." && pwd); mkdir -p "$1"; out=$(cd "$1" && pwd)
export NIMARRAY_SRC=$(cd "$here/../../../../src" && pwd) NIMLANG_TARGET="${2:-}"
[ -n "$NIMLANG_TARGET" ] || unset NIMLANG_TARGET
work=$(mktemp -d); trap 'rm -rf "$work"' EXIT
export NIMARRAY_CACHE="$work/nimcache"
door="${DOOR:-nimpy_door}"
cp "$here/nimlang_way/config.nims" "$work"
sed "s/nimpy_door/$door/g" "$here/nimlang_way/pyproject.toml" > "$work/pyproject.toml"
[ ! -f "$here/nimlang_way/nimlang.lock" ] || cp "$here/nimlang_way/nimlang.lock" "$work"
mkdir -p "$work/src/nimarray"
cp "$here/python/src/nimarray/__init__.py" "$here/$door.nim" "$here/door.nim" "$work/src/nimarray"
[ "$door" != capi ] || cp "$here/python/src/nimarray/_ctypes_door.py" "$work/src/nimarray"
cd "$work" && uv build -q --wheel --out-dir "$out"
[ -f "$here/nimlang_way/nimlang.lock" ] || cp nimlang.lock "$here/nimlang_way/nimlang.lock"
